#!/bin/bash

set -euo pipefail

# Initialize Wine prefix every start to be safe (idempotent)
printf "\n===== Bootstraping Wine environment =====\n"
if ! winetricks -q vcrun2022 > /opt/abiotic-server/bootstrap.log 2>&1; then
    printf "Unable to bootstrap Wine environment, please check 'bootstrap.log' for further details."
    exit 1
else
    printf "Wine bootstraped\n"
fi

printf "\n===== Updating AbioticFactor headless server =====\n"
/usr/games/steamcmd \
  +@sSteamCmdForcePlatformType windows \
  +force_install_dir /opt/abiotic-server \
  +login anonymous \
  +app_update 2857200 \
  +quit

printf "\n===== Starting Abiotic Factor server =====\n"
wine64 /opt/abiotic-server/AbioticFactorServer.exe \
    -log \
    -oldconsole \
    -useperfthreads \
    -MaxServerPlayers=4 \
    -Port=7777 -QueryPort=27015 \
    -ServerPassword="$SERVER_PASSWORD" \
    -AdminPassword="${ADMIN_PASSWORD:-change-me}" \
    -SteamServerName="${SERVER_NAME:-BreakingBad}" \
    -WorldSaveName="Cascade" &

SERVER_PID=$!

stop_server() {
    printf "\n===== Received signal to gracefully shutdown =====\n"
    printf "Saving world and shutting down...\n"

    xdotool key ctrl+c
    wait "$SERVER_PID"

    printf "Server stopped gracefully.\n"
    exit 0
}
trap 'stop_server' SIGTERM

kill_server() {
    printf "\n===== Received signal to force shutdown =====\n"

    xdotool key ctrl+c
    wait "$SERVER_PID"

    printf "Server stopped.\n"
    exit 0
}
trap 'kill_server' SIGKILL

wait "$SERVER_PID"