'use strict';

const { Contract } = require('fabric-contract-api');

class EVaultDocument extends Contract {

    // ─────────────────────────────────────────────────────────────────────────
    // Helper — deterministic timestamp from transaction proposal
    // Same value on ALL endorsing peers → no endorsement mismatch
    // ─────────────────────────────────────────────────────────────────────────
    _getTxTimestamp(ctx) {
        const txTimestamp  = ctx.stub.getTxTimestamp();
        const milliseconds = (txTimestamp.seconds.toInt() * 1000) +
                             Math.floor(txTimestamp.nanos / 1000000);
        return new Date(milliseconds).toISOString();
    }

    // =========================================================================
    // ── NEW: Document Hash Functions ──────────────────────────────────────────
    // =========================================================================

    // ─────────────────────────────────────────────────────────────────────────
    // saveDocumentHash
    //
    // Stores the document hash and metadata on the ledger.
    // The actual file lives in IPFS — blockchain only proves integrity.
    //
    // Key: DOC_<documentId>
    //
    // Args: ssoId, documentId, documentType, documentName,
    //       hash, ipfsCid, departmentId, departmentName
    // ─────────────────────────────────────────────────────────────────────────
    async saveDocumentHash(
        ctx,
        ssoId,
        documentId,
        documentType,
        documentName,
        hash,
        ipfsCid,
        departmentId,
        departmentName
    ) {
        console.info('============= START : Save Document Hash ===========');
        console.info(`documentId=${documentId}, ssoId=${ssoId}, type=${documentType}`);

        const key      = `DOC_${documentId}`;
        const document = {
            ssoId,
            documentId,
            documentType,
            documentName,
            hash,           // SHA-256 of the file
            ipfsCid,        // IPFS content identifier
            departmentId,
            departmentName,
            timestamp: this._getTxTimestamp(ctx),
            docType:   'document',
        };

        await ctx.stub.putState(key, Buffer.from(JSON.stringify(document)));
        console.info(`Document saved with key: ${key}`);
        console.info('============= END : Save Document Hash ===========');

        return JSON.stringify(document);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // getDocumentHash
    //
    // Retrieves a document record from the ledger by documentId.
    // Used for integrity verification.
    //
    // Args: documentId
    // ─────────────────────────────────────────────────────────────────────────
    async getDocumentHash(ctx, documentId) {
        console.info('============= START : Get Document Hash ===========');

        const key           = `DOC_${documentId}`;
        const documentBytes = await ctx.stub.getState(key);

        if (!documentBytes || documentBytes.length === 0) {
            throw new Error(`Document ${documentId} does not exist on the ledger`);
        }

        console.info('============= END : Get Document Hash ===========');
        return documentBytes.toString();
    }

    // ─────────────────────────────────────────────────────────────────────────
    // getDocumentsBySsoId
    //
    // Returns all document records on the ledger for a given citizen SSO ID.
    // Useful for a citizen to see what has been uploaded for them.
    //
    // Args: ssoId
    // ─────────────────────────────────────────────────────────────────────────
    async getDocumentsBySsoId(ctx, ssoId) {
        console.info('============= START : Get Documents by SSO ID ===========');

        const iterator = await ctx.stub.getQueryResult(JSON.stringify({
            selector: { docType: 'document', ssoId },
        }));

        const results = await this._collectIterator(iterator);
        console.info(`Found ${results.length} documents for ssoId: ${ssoId}`);
        console.info('============= END : Get Documents by SSO ID ===========');

        return JSON.stringify(results);
    }

    // =========================================================================
    // ── UPDATED: Document Consent Functions (department-initiated) ────────────
    //
    // Flow:
    //   1. Department calls createDocumentConsentRequest → status = REQUESTED
    //   2. Citizen calls updateConsentStatus(consentId, 'APPROVE') → GRANTED
    //      OR citizen calls updateConsentStatus(consentId, 'REJECT')  → REJECTED
    //   3. Citizen can later call updateConsentStatus(consentId, 'REVOKE') → REVOKED
    //   4. Periodic expiry job calls expireConsents → EXPIRED
    // =========================================================================

    // ─────────────────────────────────────────────────────────────────────────
    // createDocumentConsentRequest
    //
    // Department raises a consent request for a specific document.
    // Consent starts in REQUESTED state — citizen must approve.
    //
    // Key: CONSENT_<consentId>
    //
    // Args: consentId, citizenSsoId, documentId, documentType,
    //       departmentId, departmentName, purpose, validUntil
    // ─────────────────────────────────────────────────────────────────────────
    async createDocumentConsentRequest(
        ctx,
        consentId,
        citizenSsoId,
        documentId,
        documentType,
        departmentId,
        departmentName,
        purpose,
        validUntil
    ) {
        console.info('============= START : Create Document Consent Request ===========');
        console.info(`consentId=${consentId}, ssoId=${citizenSsoId}, documentId=${documentId}`);

        // Ensure document exists on ledger before creating a consent for it
        const docKey   = `DOC_${documentId}`;
        const docBytes = await ctx.stub.getState(docKey);
        if (!docBytes || docBytes.length === 0) {
            throw new Error(`Document ${documentId} does not exist on the ledger. Upload it first.`);
        }

        // Prevent duplicate consent requests for the same document+department
        const existing = await this._findConsentByDocumentAndDepartment(
            ctx, documentId, departmentId
        );
        if (existing && (existing.status === 'REQUESTED' || existing.status === 'GRANTED')) {
            throw new Error(
                `An active consent (${existing.consentId}) already exists for this ` +
                `document and department (status: ${existing.status})`
            );
        }

        const txTimestamp = this._getTxTimestamp(ctx);
        const key         = `CONSENT_${consentId}`;
        const consent     = {
            consentId,
            citizenSsoId,
            documentId,
            documentType,
            departmentId,
            departmentName,
            purpose,
            status:    'REQUESTED',    // ← starts as REQUESTED, not GRANTED
            validFrom: txTimestamp,
            validUntil,
            createdAt: txTimestamp,
            docType:   'consent',
        };

        await ctx.stub.putState(key, Buffer.from(JSON.stringify(consent)));
        console.info(`Consent request saved with key: ${key}`);
        console.info('============= END : Create Document Consent Request ===========');

        return JSON.stringify(consent);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // updateConsentStatus
    //
    // Unified status transition function (reused from original contract).
    //
    // Supported actions and resulting statuses:
    //   'APPROVE' → GRANTED   (citizen approves a REQUESTED consent)
    //   'REJECT'  → REJECTED  (citizen rejects a REQUESTED consent)
    //   'REVOKE'  → REVOKED   (citizen revokes a GRANTED consent)
    //   'EXPIRE'  → EXPIRED   (system / expireConsents job)
    //
    // Args: consentId, action
    // ─────────────────────────────────────────────────────────────────────────
    async updateConsentStatus(ctx, consentId, action) {
        console.info('============= START : Update Consent Status ===========');
        console.info(`consentId=${consentId}, action=${action}`);

        const key          = `CONSENT_${consentId}`;
        const consentBytes = await ctx.stub.getState(key);

        if (!consentBytes || consentBytes.length === 0) {
            throw new Error(`Consent ${consentId} does not exist`);
        }

        const consent = JSON.parse(consentBytes.toString());

        // Map action → new status
        const actionUpper = action.toUpperCase();
        const statusMap   = {
            APPROVE: 'GRANTED',
            REJECT:  'REJECTED',
            REVOKE:  'REVOKED',
            EXPIRE:  'EXPIRED',
        };

        const newStatus = statusMap[actionUpper] || actionUpper;

        // Validate state transitions
        const validTransitions = {
            REQUESTED: ['GRANTED', 'REJECTED'],
            GRANTED:   ['REVOKED', 'EXPIRED'],
        };

        const allowed = validTransitions[consent.status];
        if (allowed && !allowed.includes(newStatus)) {
            throw new Error(
                `Invalid transition: ${consent.status} → ${newStatus}. ` +
                `Allowed from ${consent.status}: ${allowed.join(', ')}`
            );
        }

        consent.status    = newStatus;
        consent.updatedAt = this._getTxTimestamp(ctx);

        await ctx.stub.putState(key, Buffer.from(JSON.stringify(consent)));
        console.info(`Consent status updated: ${consentId} → ${newStatus}`);
        console.info('============= END : Update Consent Status ===========');

        return JSON.stringify(consent);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // getConsentsByUserId
    //
    // Returns all consents (any status) for a citizen's SSO ID.
    // Used by citizens to see all consent requests addressed to them.
    //
    // Args: ssoId
    // ─────────────────────────────────────────────────────────────────────────
    async getConsentsByUserId(ctx, ssoId) {
        const iterator = await ctx.stub.getQueryResult(JSON.stringify({
            selector: { docType: 'consent', citizenSsoId: ssoId },
        }));

        const results = await this._collectIterator(iterator);
        console.info(`Found ${results.length} consents for ssoId: ${ssoId}`);

        return JSON.stringify(results);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // getConsentsByDepartment
    //
    // Returns all consents raised by a department (any status).
    //
    // Args: departmentId
    // ─────────────────────────────────────────────────────────────────────────
    async getConsentsByDepartment(ctx, departmentId) {
        const iterator = await ctx.stub.getQueryResult(JSON.stringify({
            selector: { docType: 'consent', departmentId },
        }));

        const results = await this._collectIterator(iterator);
        console.info(`Found ${results.length} consents for department: ${departmentId}`);

        return JSON.stringify(results);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // getConsentsByDocumentId
    //
    // Returns all consents for a specific document (useful for audit trail).
    //
    // Args: documentId
    // ─────────────────────────────────────────────────────────────────────────
    async getConsentsByDocumentId(ctx, documentId) {
        const iterator = await ctx.stub.getQueryResult(JSON.stringify({
            selector: { docType: 'consent', documentId },
        }));

        const results = await this._collectIterator(iterator);
        console.info(`Found ${results.length} consents for documentId: ${documentId}`);

        return JSON.stringify(results);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // getConsentById
    // Args: consentId
    // ─────────────────────────────────────────────────────────────────────────
    async getConsentById(ctx, consentId) {
        const key          = `CONSENT_${consentId}`;
        const consentBytes = await ctx.stub.getState(key);

        if (!consentBytes || consentBytes.length === 0) {
            throw new Error(`Consent ${consentId} does not exist`);
        }

        return consentBytes.toString();
    }

    // ─────────────────────────────────────────────────────────────────────────
    // queryRecordsByType
    // Args: docType  ("certificate" | "document" | "linkage" | "consent")
    // ─────────────────────────────────────────────────────────────────────────
    async queryRecordsByType(ctx, docType) {
        const iterator = await ctx.stub.getQueryResult(JSON.stringify({
            selector: { docType },
        }));

        const results = await this._collectIterator(iterator);
        console.info(`Found ${results.length} records of type: ${docType}`);

        return JSON.stringify(results);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // expireConsents
    //
    // Scans ALL consents not already in a terminal state (EXPIRED, REVOKED,
    // REJECTED) and marks them EXPIRED if now > validUntil.
    // No args required.
    // ─────────────────────────────────────────────────────────────────────────
    async expireConsents(ctx) {
        console.info('============= START : Expire Consents ===========');

        const now = new Date(this._getTxTimestamp(ctx));

        const iterator = await ctx.stub.getQueryResult(JSON.stringify({
            selector: {
                docType: 'consent',
                status: { $nin: ['EXPIRED', 'REVOKED', 'REJECTED'] },
            },
        }));

        const expired = [];
        const skipped = [];

        let result = await iterator.next();
        while (!result.done) {
            if (result.value && result.value.value.toString()) {
                const consent    = JSON.parse(result.value.value.toString());
                const validUntil = new Date(consent.validUntil);

                if (now > validUntil) {
                    consent.status    = 'EXPIRED';
                    consent.updatedAt = now.toISOString();

                    const key = `CONSENT_${consent.consentId}`;
                    await ctx.stub.putState(key, Buffer.from(JSON.stringify(consent)));

                    console.info(`Expired consent: ${consent.consentId}`);
                    expired.push(consent.consentId);
                } else {
                    skipped.push(consent.consentId);
                }
            }
            result = await iterator.next();
        }

        await iterator.close();

        const summary = {
            expiredCount: expired.length,
            expiredIds:   expired,
            skippedCount: skipped.length,
        };

        console.info(`Done — expired: ${expired.length}, still active: ${skipped.length}`);
        console.info('============= END : Expire Consents ===========');

        return JSON.stringify(summary);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Private helper — find an existing consent for a document+department combo
    // Used in createDocumentConsentRequest to prevent duplicate active consents.
    // ─────────────────────────────────────────────────────────────────────────
    async _findConsentByDocumentAndDepartment(ctx, documentId, departmentId) {
        const iterator = await ctx.stub.getQueryResult(JSON.stringify({
            selector: { docType: 'consent', documentId, departmentId },
        }));

        const results = await this._collectIterator(iterator);

        // Return the most recent active one if any
        return results.find(
            (c) => c.status === 'REQUESTED' || c.status === 'GRANTED'
        ) || null;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Private helper — drain an iterator into an array and close it
    // ─────────────────────────────────────────────────────────────────────────
    async _collectIterator(iterator) {
        const results = [];

        let result = await iterator.next();
        while (!result.done) {
            if (result.value && result.value.value.toString()) {
                results.push(JSON.parse(result.value.value.toString()));
            }
            result = await iterator.next();
        }

        await iterator.close();
        return results;
    }
}

module.exports = EVaultDocument;