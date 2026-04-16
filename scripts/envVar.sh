#!/bin/bash
# imports  



export FABRIC_CFG_PATH=${PWD}/../../blockchain/artifacts/channel/config

export CORE_PEER_TLS_ENABLED=true
export ORDERER_CA=${PWD}/../artifacts/channel/crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/msp/tlscacerts/tlsca.orderer.com-cert.pem

    export ORDERER1_ADMIN_TLS_SIGN_CERT=${PWD}/../artifacts/channel/crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/tls/server.crt
    export ORDERER1_ADMIN_TLS_PRIVATE_KEY=${PWD}/../artifacts/channel/crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/tls/server.key

    export ORDERER2_ADMIN_TLS_SIGN_CERT=${PWD}/../artifacts/channel/crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/tls/server.crt
    export ORDERER2_ADMIN_TLS_PRIVATE_KEY=${PWD}/../artifacts/channel/crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/tls/server.key

    export ORDERER3_ADMIN_TLS_SIGN_CERT=${PWD}/../artifacts/channel/crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/tls/server.crt
    export ORDERER3_ADMIN_TLS_PRIVATE_KEY=${PWD}/../artifacts/channel/crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/tls/server.key
    export org1_CA=${PWD}/../artifacts/channel/crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/tls/ca.crt
    export org2_CA=${PWD}/../artifacts/channel/crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/tls/ca.crt


C_RESET='\033[0m'
C_RED='\033[0;31m'
C_GREEN='\033[0;32m'
C_BLUE='\033[0;34m'
C_YELLOW='\033[1;33m'
# println echos string
function println() {
  echo -e "$1"
}

# errorln echos i red color
function errorln() {
  println "${C_RED}${1}${C_RESET}"
}

# successln echos in green color
function successln() {
  println "${C_GREEN}${1}${C_RESET}"
}

# infoln echos in blue color
function infoln() {
  println "${C_BLUE}${1}${C_RESET}"
}

# warnln echos in yellow color
function warnln() {
  println "${C_YELLOW}${1}${C_RESET}"
}

# fatalln echos in red color and exits with fail status
function fatalln() {
  errorln "$1"
  exit 1
}



  # Set environment variables for the peer org
setGlobals() {
  local USING_ORG=""
  local OVERRIDE_PEER=""
  if [ -z "$OVERRIDE_ORG" ]; then
    USING_ORG=$1
    USING_PEER=$2
  else
    USING_ORG="${OVERRIDE_ORG}"
  fi
  if [ -z "$OVERRIDE_PEER" ]; then
  USING_PEER=$2
  else
    USING_PEER="${OVERRIDE_PEER}"
  fi
  

  case $USING_ORG in
        org1)
          export CORE_PEER_LOCALMSPID="org1MSP"
          export CORE_PEER_TLS_ROOTCERT_FILE=$org1_CA
          export CORE_PEER_MSPCONFIGPATH=${PWD}/../artifacts/channel/crypto-config/peerOrganizations/org1.com/users/Admin@org1.com/msp

          case $USING_PEER in
              1)
                export CORE_PEER_ADDRESS=localhost:7051 ;;
              2)
                export CORE_PEER_ADDRESS=localhost:8051 ;;
            default)
              export CORE_PEER_ADDRESS=localhost:7051  ;;
            *)
              errorln "Peer number $USING_PEER is invalid, using default peer 1"
              export CORE_PEER_ADDRESS=localhost:7051 ;;
          esac ;;
        org2)
          export CORE_PEER_LOCALMSPID="org2MSP"
          export CORE_PEER_TLS_ROOTCERT_FILE=$org2_CA
          export CORE_PEER_MSPCONFIGPATH=${PWD}/../artifacts/channel/crypto-config/peerOrganizations/org2.com/users/Admin@org2.com/msp

          case $USING_PEER in
              1)
                export CORE_PEER_ADDRESS=localhost:9051 ;;
              2)
                export CORE_PEER_ADDRESS=localhost:10051 ;;
            default)
              export CORE_PEER_ADDRESS=localhost:9051  ;;
            *)
              errorln "Peer number $USING_PEER is invalid, using default peer 1"
              export CORE_PEER_ADDRESS=localhost:9051 ;;
          esac ;;
          esac
}