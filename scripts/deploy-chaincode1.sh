#!/bin/bash
        # imports  
        . envVar.sh
    
        CHANNEL_NAME=mychannel1
        CC_RUNTIME_LANGUAGE="node"
        VERSION="1"
        SEQUENCE=1
        CC_SRC_PATH="../artifacts/chaincode/javascript"
        CC_NAME=chaincode1 

      presetup() {
    echo Installing npm packages ...
    pushd ../artifacts/chaincode/javascript
    npm install
    popd
    echo Finished installing npm dependencies
}

    packageChaincode() {
      rm -rf ${CC_NAME}.tar.gz
      setGlobals org1 1
      peer lifecycle chaincode package ${CC_NAME}.tar.gz \
          --path ${CC_SRC_PATH} --lang ${CC_RUNTIME_LANGUAGE} \
          --label ${CC_NAME}_${VERSION}
      echo "===================== Chaincode is packaged ===================== "
    }

installChaincode() {

        setGlobals org1 1
        peer lifecycle chaincode install ${CC_NAME}.tar.gz

        setGlobals org1 2
        peer lifecycle chaincode install ${CC_NAME}.tar.gz

        setGlobals org2 1
        peer lifecycle chaincode install ${CC_NAME}.tar.gz

        setGlobals org2 2
        peer lifecycle chaincode install ${CC_NAME}.tar.gz
}

        queryInstalled() {
          setGlobals org1 1
          peer lifecycle chaincode queryinstalled >&log.txt
          cat log.txt
          PACKAGE_ID=$(sed -n "/${CC_NAME}_${VERSION}/{s/^Package ID: //; s/, Label:.*$//; p;}" log.txt)
          echo PackageID is ${PACKAGE_ID}
          echo "===================== Query installed successful on peer0.org1 on channel ===================== "
        }
        

      approveFororg1() {
        setGlobals org1 1
        set -x
        peer lifecycle chaincode approveformyorg -o localhost:7050 \
            --ordererTLSHostnameOverride orderer1.com --tls \
            --cafile $ORDERER_CA --channelID ${CHANNEL_NAME} \
            --name ${CC_NAME} --version ${VERSION} \
            --package-id ${PACKAGE_ID} \
            --sequence ${SEQUENCE}
        set +x
    
        echo "===================== chaincode approved from org 1 ===================== "
    
           }
      

      approveFororg2() {
        setGlobals org2 1
        set -x
        peer lifecycle chaincode approveformyorg -o localhost:7050 \
            --ordererTLSHostnameOverride orderer1.com --tls \
            --cafile $ORDERER_CA --channelID ${CHANNEL_NAME} \
            --name ${CC_NAME} --version ${VERSION} \
            --package-id ${PACKAGE_ID} \
            --sequence ${SEQUENCE}
        set +x
    
        echo "===================== chaincode approved from org 1 ===================== "
    
           }
      

        checkCommitReadyness() {
          setGlobals  org1 1
          peer lifecycle chaincode checkcommitreadiness \
              --channelID ${CHANNEL_NAME} --name ${CC_NAME} --version ${VERSION} \
              --sequence ${SEQUENCE} --output json
          echo "===================== checking commit readyness from org 1 ===================== "
      }
    

    commitChaincodeDefination() {
      setGlobals org1 1
      peer lifecycle chaincode commit -o localhost:7050 --ordererTLSHostnameOverride orderer1.com \
          --tls $CORE_PEER_TLS_ENABLED --cafile $ORDERER_CA \
          --channelID ${CHANNEL_NAME} --name ${CC_NAME} \
          --version ${VERSION} --sequence ${SEQUENCE} \
          --peerAddresses localhost:7051 --tlsRootCertFiles $org1_CA \
        --peerAddresses localhost:8051 --tlsRootCertFiles $org1_CA \
        --peerAddresses localhost:9051 --tlsRootCertFiles $org2_CA \
        --peerAddresses localhost:10051 --tlsRootCertFiles $org2_CA \
        
  }
    

    chaincodeInvoke() {
      setGlobals org1 1
  
      # Create Car
      peer chaincode invoke -o localhost:7050 \
          --ordererTLSHostnameOverride orderer1.com \
          --tls $CORE_PEER_TLS_ENABLED \
          --cafile $ORDERER_CA \
          -C ${CHANNEL_NAME} -n ${CC_NAME}  \
          -c '{"function": "CreateAsset","Args":["{\"id\":\"6\", \"test\":\"updated data\"}"]}' \
          --peerAddresses localhost:7051 --tlsRootCertFiles $org1_CA \
        --peerAddresses localhost:8051 --tlsRootCertFiles $org1_CA \
        --peerAddresses localhost:9051 --tlsRootCertFiles $org2_CA \
        --peerAddresses localhost:10051 --tlsRootCertFiles $org2_CA \
        
          
  }
    

  chaincodeQuery() {
    setGlobals org1 1
    peer chaincode query -C ${CHANNEL_NAME} -n ${CC_NAME} -c '{"function": "getAssetByID","Args":["6"]}'
}
    
presetup
packageChaincode
installChaincode
queryInstalled
approveFororg1
approveFororg2
checkCommitReadyness
commitChaincodeDefination
# chaincodeInvoke
# sleep 3
# chaincodeQuery
