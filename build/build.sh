#!/bin/bash

set -a
source local.env
docker build                                   \
  --build-arg IMAGE_VERSION=$IMAGE_VERSION     \
  --build-arg SSH_PUB_KEYFILE=$SSH_PUBKEY_FILE \
  --build-arg USER_NAME=$USER_NAME             \
  --build-arg USER_PASSWORD=$USER_PASSWORD     \
  -t $SSH_SERVER_IMAGE                         \
  .