#!/bin/bash

set -euo pipefail

if [[ -v SERVER_PASSWORD_FILE && -f "$SERVER_PASSWORD_FILE" ]]; then
    export SERVER_PASSWORD=$(cat "$SERVER_PASSWORD_FILE")
fi

if [[ -v ADMIN_PASSWORD_FILE && -f "$ADMIN_PASSWORD_FILE" ]]; then
    export ADMIN_PASSWORD=$(cat "$ADMIN_PASSWORD_FILE")
fi

if [[ ! -v SERVER_PASSWORD ]]; then
    printf "Please set a password using SERVER_PASSWORD, this is not safe !"
    exit 1
elif [[ -z "$SERVER_PASSWORD" ]]; then
    printf "An empty string is not a valid server password !"
    exit 1
fi

# Launch Xvfb display server
/usr/bin/Xvfb :99 -screen 0 1024x768x16 >/dev/null 2>&1 &

# Fix server directory permissions
printf "\n===== Taking ownership of the server directory =====\n"
chown -R steam:steam /opt/abiotic-server
printf "Ownership fixed\n"

exec gosu steam "$@"