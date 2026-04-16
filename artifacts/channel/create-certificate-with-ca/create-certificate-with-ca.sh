#!/bin/bash
echo "Hello, this is a shell script created with Node.js!"


    CreateCertificatesFororg1() {
  
    echo
    echo "Enroll the CA admin"
    echo
    mkdir -p ../crypto-config/peerOrganizations/org1.com/
    export FABRIC_CA_CLIENT_HOME=${PWD}/../crypto-config/peerOrganizations/org1.com/
  
  
     
    fabric-ca-client enroll -u https://admin:adminpw@localhost:7054 --caname ca.org1.com --tls.certfiles ${PWD}/fabric-ca/org1/tls-cert.pem
     
  
    echo 'NodeOUs:
    Enable: true
    ClientOUIdentifier:
      Certificate: cacerts/localhost-7054-ca-org1-com.pem
      OrganizationalUnitIdentifier: client
    PeerOUIdentifier:
      Certificate: cacerts/localhost-7054-ca-org1-com.pem
      OrganizationalUnitIdentifier: peer
    AdminOUIdentifier:
      Certificate: cacerts/localhost-7054-ca-org1-com.pem
      OrganizationalUnitIdentifier: admin
    OrdererOUIdentifier:
      Certificate: cacerts/localhost-7054-ca-org1-com.pem
      OrganizationalUnitIdentifier: orderer' >${PWD}/../crypto-config/peerOrganizations/org1.com/msp/config.yaml
  
    echo
    echo "Register user"
    echo
    fabric-ca-client register --caname ca.org1.com --id.name user1 --id.secret user1pw --id.type client --tls.certfiles ${PWD}/fabric-ca/org1/tls-cert.pem
  
    echo
    echo "Register the org admin"
    echo
    fabric-ca-client register --caname ca.org1.com --id.name org1admin --id.secret org1adminpw --id.type admin --tls.certfiles ${PWD}/fabric-ca/org1/tls-cert.pem
  
    mkdir -p ../crypto-config/peerOrganizations/org1.com/peers
  
  
  
  
    


      echo
      echo "Register peer1"
      echo
      fabric-ca-client register --caname ca.org1.com --id.name peer1 --id.secret peer1pw --id.type peer --tls.certfiles ${PWD}/fabric-ca/org1/tls-cert.pem
    
      
      echo
      echo "## Generate the peer1 msp"
      echo
      fabric-ca-client enroll -u https://peer1:peer1pw@localhost:7054 --caname ca.org1.com -M ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/msp --csr.hosts peer1.org1.com --tls.certfiles ${PWD}/fabric-ca/org1/tls-cert.pem

      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/msp/config.yaml ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/msp/config.yaml


      
      echo
      echo "## Generate the peer1-tls certificates"
      echo
      fabric-ca-client enroll -u https://peer1:peer1pw@localhost:7054 --caname ca.org1.com -M ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/tls --enrollment.profile tls --csr.hosts peer1.org1.com --csr.hosts localhost --tls.certfiles ${PWD}/fabric-ca/org1/tls-cert.pem
  
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/tls/ca.crt
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/tls/signcerts/* ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/tls/server.crt
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/tls/keystore/* ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/tls/server.key
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org1.com/msp/tlscacerts
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org1.com/msp/tlscacerts/ca.crt
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org1.com/tlsca
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org1.com/tlsca/tlsca.org1.com-cert.pem
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org1.com/ca
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer1.org1.com/msp/cacerts/* ${PWD}/../crypto-config/peerOrganizations/org1.com/ca/ca.org1.com-cert.pem
  
      # --------------------------------------------------------------------------------------------------
  
      mkdir -p ../crypto-config/peerOrganizations/org1.com/users
      mkdir -p ../crypto-config/peerOrganizations/org1.com/users/User1@org1.com
  
      


      echo
      echo "Register peer2"
      echo
      fabric-ca-client register --caname ca.org1.com --id.name peer2 --id.secret peer2pw --id.type peer --tls.certfiles ${PWD}/fabric-ca/org1/tls-cert.pem
    
      
      echo
      echo "## Generate the peer2 msp"
      echo
      fabric-ca-client enroll -u https://peer2:peer2pw@localhost:7054 --caname ca.org1.com -M ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/msp --csr.hosts peer2.org1.com --tls.certfiles ${PWD}/fabric-ca/org1/tls-cert.pem

      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/msp/config.yaml ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/msp/config.yaml


      
      echo
      echo "## Generate the peer2-tls certificates"
      echo
      fabric-ca-client enroll -u https://peer2:peer2pw@localhost:7054 --caname ca.org1.com -M ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/tls --enrollment.profile tls --csr.hosts peer2.org1.com --csr.hosts localhost --tls.certfiles ${PWD}/fabric-ca/org1/tls-cert.pem
  
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/tls/ca.crt
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/tls/signcerts/* ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/tls/server.crt
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/tls/keystore/* ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/tls/server.key
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org1.com/msp/tlscacerts
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org1.com/msp/tlscacerts/ca.crt
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org1.com/tlsca
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org1.com/tlsca/tlsca.org1.com-cert.pem
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org1.com/ca
      cp ${PWD}/../crypto-config/peerOrganizations/org1.com/peers/peer2.org1.com/msp/cacerts/* ${PWD}/../crypto-config/peerOrganizations/org1.com/ca/ca.org1.com-cert.pem
  
      # --------------------------------------------------------------------------------------------------
  
      mkdir -p ../crypto-config/peerOrganizations/org1.com/users
      mkdir -p ../crypto-config/peerOrganizations/org1.com/users/User1@org1.com
  
      


  
    mkdir -p ../crypto-config/peerOrganizations/org1.com/users
    mkdir -p ../crypto-config/peerOrganizations/org1.com/users/User1@org1.com
  
    echo
    echo "## Generate the user msp"
    echo
    fabric-ca-client enroll -u https://user1:user1pw@localhost:7054 --caname ca.org1.com -M ${PWD}/../crypto-config/peerOrganizations/org1.com/users/User1@org1.com/msp --tls.certfiles ${PWD}/fabric-ca/org1/tls-cert.pem
    cp ${PWD}/../crypto-config/peerOrganizations/org1.com/users/User1@org1.com/msp/keystore/* ${PWD}/../crypto-config/peerOrganizations/org1.com/users/User1@org1.com/msp/keystore/priv_sk
    mkdir -p ../crypto-config/peerOrganizations/org1.com/users/Admin@org1.com
  
    echo
    echo "## Generate the org admin msp"
    echo
    fabric-ca-client enroll -u https://org1admin:org1adminpw@localhost:7054 --caname ca.org1.com -M ${PWD}/../crypto-config/peerOrganizations/org1.com/users/Admin@org1.com/msp --tls.certfiles ${PWD}/fabric-ca/org1/tls-cert.pem
    cp ${PWD}/../crypto-config/peerOrganizations/org1.com/users/Admin@org1.com/msp/keystore/* ${PWD}/../crypto-config/peerOrganizations/org1.com/users/Admin@org1.com/msp/keystore/priv_sk
    cp ${PWD}/../crypto-config/peerOrganizations/org1.com/msp/config.yaml ${PWD}/../crypto-config/peerOrganizations/org1.com/users/Admin@org1.com/msp/config.yaml
  
    
}

    CreateCertificatesFororg2() {
  
    echo
    echo "Enroll the CA admin"
    echo
    mkdir -p ../crypto-config/peerOrganizations/org2.com/
    export FABRIC_CA_CLIENT_HOME=${PWD}/../crypto-config/peerOrganizations/org2.com/
  
  
     
    fabric-ca-client enroll -u https://admin:adminpw@localhost:8054 --caname ca.org2.com --tls.certfiles ${PWD}/fabric-ca/org2/tls-cert.pem
     
  
    echo 'NodeOUs:
    Enable: true
    ClientOUIdentifier:
      Certificate: cacerts/localhost-8054-ca-org2-com.pem
      OrganizationalUnitIdentifier: client
    PeerOUIdentifier:
      Certificate: cacerts/localhost-8054-ca-org2-com.pem
      OrganizationalUnitIdentifier: peer
    AdminOUIdentifier:
      Certificate: cacerts/localhost-8054-ca-org2-com.pem
      OrganizationalUnitIdentifier: admin
    OrdererOUIdentifier:
      Certificate: cacerts/localhost-8054-ca-org2-com.pem
      OrganizationalUnitIdentifier: orderer' >${PWD}/../crypto-config/peerOrganizations/org2.com/msp/config.yaml
  
    echo
    echo "Register user"
    echo
    fabric-ca-client register --caname ca.org2.com --id.name user1 --id.secret user1pw --id.type client --tls.certfiles ${PWD}/fabric-ca/org2/tls-cert.pem
  
    echo
    echo "Register the org admin"
    echo
    fabric-ca-client register --caname ca.org2.com --id.name org2admin --id.secret org2adminpw --id.type admin --tls.certfiles ${PWD}/fabric-ca/org2/tls-cert.pem
  
    mkdir -p ../crypto-config/peerOrganizations/org2.com/peers
  
  
  
  
    


      echo
      echo "Register peer1"
      echo
      fabric-ca-client register --caname ca.org2.com --id.name peer1 --id.secret peer1pw --id.type peer --tls.certfiles ${PWD}/fabric-ca/org2/tls-cert.pem
    
      
      echo
      echo "## Generate the peer1 msp"
      echo
      fabric-ca-client enroll -u https://peer1:peer1pw@localhost:8054 --caname ca.org2.com -M ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/msp --csr.hosts peer1.org2.com --tls.certfiles ${PWD}/fabric-ca/org2/tls-cert.pem

      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/msp/config.yaml ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/msp/config.yaml


      
      echo
      echo "## Generate the peer1-tls certificates"
      echo
      fabric-ca-client enroll -u https://peer1:peer1pw@localhost:8054 --caname ca.org2.com -M ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/tls --enrollment.profile tls --csr.hosts peer1.org2.com --csr.hosts localhost --tls.certfiles ${PWD}/fabric-ca/org2/tls-cert.pem
  
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/tls/ca.crt
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/tls/signcerts/* ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/tls/server.crt
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/tls/keystore/* ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/tls/server.key
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org2.com/msp/tlscacerts
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org2.com/msp/tlscacerts/ca.crt
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org2.com/tlsca
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org2.com/tlsca/tlsca.org2.com-cert.pem
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org2.com/ca
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer1.org2.com/msp/cacerts/* ${PWD}/../crypto-config/peerOrganizations/org2.com/ca/ca.org2.com-cert.pem
  
      # --------------------------------------------------------------------------------------------------
  
      mkdir -p ../crypto-config/peerOrganizations/org2.com/users
      mkdir -p ../crypto-config/peerOrganizations/org2.com/users/User1@org2.com
  
      


      echo
      echo "Register peer2"
      echo
      fabric-ca-client register --caname ca.org2.com --id.name peer2 --id.secret peer2pw --id.type peer --tls.certfiles ${PWD}/fabric-ca/org2/tls-cert.pem
    
      
      echo
      echo "## Generate the peer2 msp"
      echo
      fabric-ca-client enroll -u https://peer2:peer2pw@localhost:8054 --caname ca.org2.com -M ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/msp --csr.hosts peer2.org2.com --tls.certfiles ${PWD}/fabric-ca/org2/tls-cert.pem

      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/msp/config.yaml ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/msp/config.yaml


      
      echo
      echo "## Generate the peer2-tls certificates"
      echo
      fabric-ca-client enroll -u https://peer2:peer2pw@localhost:8054 --caname ca.org2.com -M ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/tls --enrollment.profile tls --csr.hosts peer2.org2.com --csr.hosts localhost --tls.certfiles ${PWD}/fabric-ca/org2/tls-cert.pem
  
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/tls/ca.crt
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/tls/signcerts/* ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/tls/server.crt
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/tls/keystore/* ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/tls/server.key
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org2.com/msp/tlscacerts
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org2.com/msp/tlscacerts/ca.crt
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org2.com/tlsca
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/tls/tlscacerts/* ${PWD}/../crypto-config/peerOrganizations/org2.com/tlsca/tlsca.org2.com-cert.pem
  
      mkdir ${PWD}/../crypto-config/peerOrganizations/org2.com/ca
      cp ${PWD}/../crypto-config/peerOrganizations/org2.com/peers/peer2.org2.com/msp/cacerts/* ${PWD}/../crypto-config/peerOrganizations/org2.com/ca/ca.org2.com-cert.pem
  
      # --------------------------------------------------------------------------------------------------
  
      mkdir -p ../crypto-config/peerOrganizations/org2.com/users
      mkdir -p ../crypto-config/peerOrganizations/org2.com/users/User1@org2.com
  
      


  
    mkdir -p ../crypto-config/peerOrganizations/org2.com/users
    mkdir -p ../crypto-config/peerOrganizations/org2.com/users/User1@org2.com
  
    echo
    echo "## Generate the user msp"
    echo
    fabric-ca-client enroll -u https://user1:user1pw@localhost:8054 --caname ca.org2.com -M ${PWD}/../crypto-config/peerOrganizations/org2.com/users/User1@org2.com/msp --tls.certfiles ${PWD}/fabric-ca/org2/tls-cert.pem
    cp ${PWD}/../crypto-config/peerOrganizations/org2.com/users/User1@org2.com/msp/keystore/* ${PWD}/../crypto-config/peerOrganizations/org2.com/users/User1@org2.com/msp/keystore/priv_sk
    mkdir -p ../crypto-config/peerOrganizations/org2.com/users/Admin@org2.com
  
    echo
    echo "## Generate the org admin msp"
    echo
    fabric-ca-client enroll -u https://org2admin:org2adminpw@localhost:8054 --caname ca.org2.com -M ${PWD}/../crypto-config/peerOrganizations/org2.com/users/Admin@org2.com/msp --tls.certfiles ${PWD}/fabric-ca/org2/tls-cert.pem
    cp ${PWD}/../crypto-config/peerOrganizations/org2.com/users/Admin@org2.com/msp/keystore/* ${PWD}/../crypto-config/peerOrganizations/org2.com/users/Admin@org2.com/msp/keystore/priv_sk
    cp ${PWD}/../crypto-config/peerOrganizations/org2.com/msp/config.yaml ${PWD}/../crypto-config/peerOrganizations/org2.com/users/Admin@org2.com/msp/config.yaml
  
    
}

    CreateCertificatesFororderer() {

    echo
    echo "Enroll the CA admin"
    echo
    mkdir -p ../crypto-config/ordererOrganizations/orderer.com/
    export FABRIC_CA_CLIENT_HOME=${PWD}/../crypto-config/ordererOrganizations/orderer.com/

    fabric-ca-client enroll -u https://admin:adminpw@localhost:9054 --caname ca.orderer.com --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
  
    echo 'NodeOUs:
    Enable: true
    ClientOUIdentifier:
      Certificate: cacerts/localhost-9054-ca-orderer-com.pem
      OrganizationalUnitIdentifier: client
    PeerOUIdentifier:
      Certificate: cacerts/localhost-9054-ca-orderer-com.pem
      OrganizationalUnitIdentifier: peer
    AdminOUIdentifier:
      Certificate: cacerts/localhost-9054-ca-orderer-com.pem
      OrganizationalUnitIdentifier: admin
    OrdererOUIdentifier:
      Certificate: cacerts/localhost-9054-ca-orderer-com.pem
      OrganizationalUnitIdentifier: orderer' >${PWD}/../crypto-config/ordererOrganizations/orderer.com/msp/config.yaml
  
    echo
    echo "Register the org admin"
    echo
    fabric-ca-client register --caname ca.orderer.com --id.name ordereradmin --id.secret ordereradminpw --id.type admin --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
  
    mkdir -p ../crypto-config/ordererOrganizations/orderer.com/orderers
  
  
    

      echo
      echo "Register orderer1"
      echo
       
      fabric-ca-client register --caname ca.orderer.com --id.name orderer1 --id.secret orderer1pw --id.type orderer --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
       
      # ---------------------------------------------------------------------------
      #  orderer

      mkdir -p ../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com

      echo
      echo "## Generate the  orderer1 msp"
      echo
      
      fabric-ca-client enroll -u https://orderer1:orderer1pw@localhost:9054 --caname ca.orderer.com -M ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/msp --csr.hosts orderer1.com --csr.hosts localhost --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
      

      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/msp/config.yaml ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/msp/config.yaml

      echo
      echo "## Generate the orderer1-tls certificates"
      echo
      
      fabric-ca-client enroll -u https://orderer1:orderer1pw@localhost:9054 --caname ca.orderer.com -M ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/tls --enrollment.profile tls --csr.hosts orderer1.com --csr.hosts localhost --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
      

      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/tls/tlscacerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/tls/ca.crt
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/tls/signcerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/tls/server.crt
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/tls/keystore/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/tls/server.key

      mkdir ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/msp/tlscacerts
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/tls/tlscacerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/msp/tlscacerts/tlsca.orderer.com-cert.pem

      mkdir ${PWD}/../crypto-config/ordererOrganizations/orderer.com/msp/tlscacerts
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer1.com/tls/tlscacerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/msp/tlscacerts/tlsca.orderer.com-cert.pem

      


      echo
      echo "Register orderer2"
      echo
       
      fabric-ca-client register --caname ca.orderer.com --id.name orderer2 --id.secret orderer2pw --id.type orderer --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
       
      # ---------------------------------------------------------------------------
      #  orderer

      mkdir -p ../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com

      echo
      echo "## Generate the  orderer2 msp"
      echo
      
      fabric-ca-client enroll -u https://orderer2:orderer2pw@localhost:9054 --caname ca.orderer.com -M ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/msp --csr.hosts orderer2.com --csr.hosts localhost --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
      

      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/msp/config.yaml ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/msp/config.yaml

      echo
      echo "## Generate the orderer2-tls certificates"
      echo
      
      fabric-ca-client enroll -u https://orderer2:orderer2pw@localhost:9054 --caname ca.orderer.com -M ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/tls --enrollment.profile tls --csr.hosts orderer2.com --csr.hosts localhost --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
      

      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/tls/tlscacerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/tls/ca.crt
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/tls/signcerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/tls/server.crt
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/tls/keystore/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/tls/server.key

      mkdir ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/msp/tlscacerts
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/tls/tlscacerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/msp/tlscacerts/tlsca.orderer.com-cert.pem

      mkdir ${PWD}/../crypto-config/ordererOrganizations/orderer.com/msp/tlscacerts
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer2.com/tls/tlscacerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/msp/tlscacerts/tlsca.orderer.com-cert.pem

      


      echo
      echo "Register orderer3"
      echo
       
      fabric-ca-client register --caname ca.orderer.com --id.name orderer3 --id.secret orderer3pw --id.type orderer --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
       
      # ---------------------------------------------------------------------------
      #  orderer

      mkdir -p ../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com

      echo
      echo "## Generate the  orderer3 msp"
      echo
      
      fabric-ca-client enroll -u https://orderer3:orderer3pw@localhost:9054 --caname ca.orderer.com -M ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/msp --csr.hosts orderer3.com --csr.hosts localhost --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
      

      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/msp/config.yaml ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/msp/config.yaml

      echo
      echo "## Generate the orderer3-tls certificates"
      echo
      
      fabric-ca-client enroll -u https://orderer3:orderer3pw@localhost:9054 --caname ca.orderer.com -M ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/tls --enrollment.profile tls --csr.hosts orderer3.com --csr.hosts localhost --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
      

      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/tls/tlscacerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/tls/ca.crt
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/tls/signcerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/tls/server.crt
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/tls/keystore/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/tls/server.key

      mkdir ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/msp/tlscacerts
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/tls/tlscacerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/msp/tlscacerts/tlsca.orderer.com-cert.pem

      mkdir ${PWD}/../crypto-config/ordererOrganizations/orderer.com/msp/tlscacerts
      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/orderers/orderer3.com/tls/tlscacerts/* ${PWD}/../crypto-config/ordererOrganizations/orderer.com/msp/tlscacerts/tlsca.orderer.com-cert.pem

      


      mkdir -p ../crypto-config/ordererOrganizations/orderer.com/users
      mkdir -p ../crypto-config/ordererOrganizations/orderer.com/users/Admin@orderer.com

      echo
      echo "## Generate the admin msp"
      echo
      
      fabric-ca-client enroll -u https://ordereradmin:ordereradminpw@localhost:9054 --caname ca.orderer.com -M ${PWD}/../crypto-config/ordererOrganizations/orderer.com/users/Admin@orderer.com/msp --tls.certfiles ${PWD}/fabric-ca/orderer/tls-cert.pem
      

      cp ${PWD}/../crypto-config/ordererOrganizations/orderer.com/msp/config.yaml ${PWD}/../crypto-config/ordererOrganizations/orderer.com/users/Admin@orderer.com/msp/config.yaml

        
}
 



  createConnectionProfile() {
    cd ../../../../api/connection-profiles && ./generate-ccp.sh

    cp connection-org1-caliper.json ../../blockchain/artifacts/channel/crypto-config/peerOrganizations/org1.com/
  } 
  
  
CreateCertificatesFororg1
CreateCertificatesFororg2
CreateCertificatesFororderer

createConnectionProfile