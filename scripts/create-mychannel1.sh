#!/bin/bash
# imports  
. envVar.sh
    
CHANNEL_NAME=mychannel1;
createChannel(){

      setGlobals org1 1
      osnadmin channel join --channelID ${CHANNEL_NAME} \
      --config-block ../channel-artifacts/mychannel1.block -o localhost:7053 \
      --ca-file $ORDERER_CA \
      --client-cert $ORDERER1_ADMIN_TLS_SIGN_CERT \
      --client-key $ORDERER1_ADMIN_TLS_PRIVATE_KEY 

      setGlobals org1 1
      osnadmin channel join --channelID ${CHANNEL_NAME} \
      --config-block ../channel-artifacts/mychannel1.block -o localhost:8053 \
      --ca-file $ORDERER_CA \
      --client-cert $ORDERER2_ADMIN_TLS_SIGN_CERT \
      --client-key $ORDERER2_ADMIN_TLS_PRIVATE_KEY 

      setGlobals org1 1
      osnadmin channel join --channelID ${CHANNEL_NAME} \
      --config-block ../channel-artifacts/mychannel1.block -o localhost:9053 \
      --ca-file $ORDERER_CA \
      --client-cert $ORDERER3_ADMIN_TLS_SIGN_CERT \
      --client-key $ORDERER3_ADMIN_TLS_PRIVATE_KEY 
}

createChannel
sleep 3
joinChannel(){

        setGlobals org1 1
        peer channel join -b ../channel-artifacts/mychannel1.block

        setGlobals org1 2
        peer channel join -b ../channel-artifacts/mychannel1.block

        setGlobals org2 1
        peer channel join -b ../channel-artifacts/mychannel1.block

        setGlobals org2 2
        peer channel join -b ../channel-artifacts/mychannel1.block
}

joinChannel
