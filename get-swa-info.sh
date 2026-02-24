#!/bin/bash
set -a
source local.env

usage() {
  echo "Usage: $0 [ status | log ] [ agent [ -f ]] | [ server [ -f ]]"
  exit 1
}

case $1 in
  status)
	OP="systemctl status"
	;;
  log)
	OP="journalctl -u"
	;;
  *)
	usage
	;;
esac

case $2 in
  agent)
	SWA_CONTAINER_NAME=$SWA_AGENT_HOSTNAME
	SWA_SERVICE="swa-agent"
	;;
  server)
	SWA_CONTAINER_NAME=$SWA_SERVER_HOSTNAME
	SWA_SERVICE="swa-server"
	;;
  *)
	usage
	;;
esac

set -x
$DOCKER exec -it $SWA_CONTAINER_NAME bash -c "$OP $SWA_SERVICE $3"
