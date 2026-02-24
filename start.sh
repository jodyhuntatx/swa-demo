#!/bin/bash

set -a
source local.env

#################
main() {
  ./stop.sh
  build_image
  servers_up
  control_plane_init
  swa_install
  ./get-swa-info.sh status server
  ./get-swa-info.sh status agent
}

build_image() {
  pushd build >/dev/null 2>&1
    $DOCKER build                                   \
      --build-arg IMAGE_VERSION=$IMAGE_VERSION     \
      --build-arg SSH_PUB_KEYFILE=$SSH_PUBKEY_FILE \
      --build-arg USER_NAME=$USER_NAME             \
      --build-arg USER_PASSWORD=$USER_PASSWORD     \
      -t $SSH_SERVER_IMAGE                         \
      .
  popd
}

servers_up() {
  $DOCKER run -itd --privileged \
    --name=$SWA_SERVER_HOSTNAME \
    --hostname=$SWA_SERVER_HOSTNAME \
    -p $SWA_SERVER_PORT:22 \
    --restart unless-stopped \
    $SSH_SERVER_IMAGE \
    /usr/sbin/init

  $DOCKER run -itd --privileged \
    --name=$SWA_AGENT_HOSTNAME \
    --hostname=$SWA_AGENT_HOSTNAME \
    -p $SWA_AGENT_PORT:22 \
    --restart unless-stopped \
    $SSH_SERVER_IMAGE \
    /usr/sbin/init

  $DOCKER network create demonet || true
  $DOCKER network connect demonet $SWA_SERVER_HOSTNAME
  $DOCKER network connect demonet $SWA_AGENT_HOSTNAME

  sleep 2
  ssh -i $SSH_PRIVKEY_FILE -p $SWA_SERVER_PORT $USER_NAME@$SWA_SERVER_HOSTNAME \
    "echo; echo 'SWA Server is up on port $SWA_SERVER_PORT!'; echo"
  ssh -i $SSH_PRIVKEY_FILE -p $SWA_AGENT_PORT $USER_NAME@$SWA_AGENT_HOSTNAME \
    "echo; echo 'SWA Agent is up on port $SWA_AGENT_PORT!'; echo"
}

control_plane_init() {
  pushd $SWA_DIR/terraform/secure-workload-access
    terraform init
    terraform plan
    terraform apply -auto-approve && terraform output -json > terraform_outputs.json
  popd >/dev/null 2>&1
}

swa_install() {
  # copy config files to SWA install directories
  cp config/swa_agents.yml config/swa_servers.yml $SWA_DIR/ansible/group_vars/
  cp config/hosts.yml $SWA_DIR/ansible/inventory/

  # copy binaries to install staging directory
  cp config/swa-agent config/swa-server $SWA_DIR/binaries/

  # Run local ansible playbook
  pushd $SWA_DIR
    ansible-playbook -i ansible/inventory/hosts.yml ansible/deploy-swa.yml
  popd >/dev/null 2>&1
}

main "$@"
