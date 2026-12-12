#!/bin/sh
set -eu
cd "$(dirname "$0")"
umask 077
mkdir -p site
if [ "${1:-demo}" = "internal" ]; then
  if [ "${KAH_INTERNAL_APPROVED:-}" != "yes" ]; then
    echo "Internal mode requires documented approval and tested HTTPS/authentication. Remain in demo mode."
    exit 1
  fi
  sed 's/name="kah-environment" content="demo"/name="kah-environment" content="internal"/' ../index.html > site/index.html
else
  cp ../index.html site/index.html
fi
echo "Prepared site. Check configuration and authentication before use."
