#!/bin/bash
set -euo pipefail
# Auto-run script: detects hostname and runs corresponding script
HOST=$(hostname | tr '[:upper:]' '[:lower:]')
SCRIPTDIR="$(cd "$(dirname "$0")" && pwd)"
echo "[run] hostname detected: $HOST"
case "$HOST" in
  isp*)
    bash "$SCRIPTDIR/isp.sh"
    ;;
  hq-rtr*|hq-rtr.*)
    bash "$SCRIPTDIR/hq-rtr.sh"
    ;;
  br-rtr*|br-rtr.*)
    bash "$SCRIPTDIR/br-rtr.sh"
    ;;
  hq-srv*|hq-srv.*)
    bash "$SCRIPTDIR/hq-srv.sh"
    ;;
  br-srv*|br-srv.*)
    bash "$SCRIPTDIR/br-srv.sh"
    ;;
  hq-cli*|hq-cli.*)
    bash "$SCRIPTDIR/hq-cli.sh"
    ;;
  *)
    echo "Unknown hostname: $HOST"
    echo "You can run a script manually, e.g. bash $SCRIPTDIR/hq-rtr.sh"
    ;;
esac


