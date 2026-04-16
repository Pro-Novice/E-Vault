#!/bin/bash
  echo "Hello, this is a shell script created with Node.js!"
  

    echo Creating artifacts for  mychannel1
    CHANNEL_NAME=mychannel1
    configtxgen -profile mychannel1 -configPath . -channelID $CHANNEL_NAME  -outputBlock ../../channel-artifacts/$CHANNEL_NAME.block

    