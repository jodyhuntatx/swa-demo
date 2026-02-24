#!/bin/bash

set -a
source local.env

ssh -i $SSH_PRIVKEY_FILE -p $SWA_AGENT_PORT $USER_NAME@$SWA_AGENT_HOSTNAME \
"/opt/swa/bin/swa-agent api fetch jwt --audience test \
    --socketPath /run/swa-agent/api.sock"