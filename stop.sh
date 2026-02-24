#!/bin/bash

set -a
source local.env

# stop/delete containers & network
$DOCKER stop $SWA_SERVER_HOSTNAME && $DOCKER rm $SWA_SERVER_HOSTNAME
$DOCKER stop $SWA_AGENT_HOSTNAME  && $DOCKER rm $SWA_AGENT_HOSTNAME
$DOCKER network rm demonet || true

# remove container entries in ssh known_hosts
cat ~/.ssh/known_hosts | grep -v $SWA_SERVER_HOSTNAME > ~/.ssh/known_hosts
cat ~/.ssh/known_hosts | grep -v $SWA_AGENT_HOSTNAME > ~/.ssh/known_hosts

# destroy control plane config
pushd $SWA_DIR/terraform/secure-workload-access
  terraform destroy
popd
