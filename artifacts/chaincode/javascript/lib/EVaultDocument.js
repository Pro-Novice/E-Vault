'use strict';

const { Contract } = require('fabric-contract-api');

class EVaultDocument extends Contract {

    // ─────────────────────────────────────────────────────────────────────────
    // Helper — deterministic timestamp from transaction proposal
    // Same value on ALL endorsing peers → no endorsement mismatch
    // ─────────────────────────────────────────────────────────────────────────
    _getTxTimestamp(ctx) {
        const txTimestamp = ctx.stub.getTxTimestamp();
        const milliseconds = (txTimestamp.seconds.toInt() * 1000) +
            Math.floor(txTimestamp.nanos / 1000000);
        return new Date(milliseconds).toISOString();
    }

    /**
     * Saves a certificate document hash to the ledger.
     *
     * @async
     * @param {Object} ctx - The transaction context.
     * @param {string} fileId - The unique identifier for the file.
     * @param {string} base64EncodeDocHash - The base64 encoded document hash.
     * @param {string} metadataHash - The metadata hash for the document.
     * @param {string} finalHash - The final computed hash for the document.
     * @returns {Promise<string>} The saved document as a JSON string.
     */
    async saveCeritificateHash(
        ctx,
        fileId,
        base64EncodeDocHash,
        metadataHash,
        finalHash
    ) {

        console.info('============= START : Save Certificate Hash ===========');

        const txId = ctx.stub.getTxID();
        const key = `CERITIFICATE_${fileId}`;

        const document = {
            fileId,
            base64EncodeDocHash,
            metadataHash,
            finalHash,
            txId,
            timestamp: this._getTxTimestamp(ctx),
            docType: 'certificate',
        };

        await ctx.stub.putState(key, Buffer.from(JSON.stringify(document)));

        console.info(`Document saved with key: ${key} and transaction ID: ${txId}`);
        console.info('============= END : Save Document Hash ===========');

        return JSON.stringify(document);
    }


    /**
     * Retrieves the stored certificate bytes for a given file identifier from the ledger and returns them as a string.
     *
     * @async
     * @param {Object} ctx - The transaction context provided by the Hyperledger Fabric chaincode (must expose ctx.stub.getState).
     * @param {string} fileId - The identifier of the certificate to retrieve.
     * @returns {Promise<string>} The certificate bytes converted to a UTF-8 string.
     * @throws {Error} If the certificate does not exist on the ledger (getState returns null or an empty Buffer).
     */
    async getCertificateHash(ctx, fileId) {
        console.info('============= START : Get Document Hash ===========');

        const key = `CERITIFICATE_${fileId}`;
        const documentBytes = await ctx.stub.getState(key);
        console.info('============= END : Get Document Hash ===========');
        return documentBytes.toString();
    }
}

module.exports = EVaultDocument;
