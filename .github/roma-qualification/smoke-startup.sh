#!/usr/bin/env bash
set -euo pipefail

server=$(realpath "$1")
login_binary=$(realpath "$2")
scratch=$(mktemp -d "${TEST_TMPDIR:-${RUNNER_TEMP:-/tmp}}/ssh-tui-smoke.XXXXXX")
server_pid=
cleanup() {
  if [[ -n "$server_pid" ]]; then
    kill "$server_pid" 2>/dev/null || true
    wait "$server_pid" 2>/dev/null || true
  fi
  rm -rf -- "$scratch"
}
trap cleanup EXIT

unset GITHUB_USERS
if "$server" --listen 127.0.0.1:0 --host-key "$scratch/host" \
    --authorized-keys "$scratch/missing" --login-binary "$login_binary" \
    >"$scratch/negative.log" 2>&1; then
  echo "Server started without authorized keys" >&2
  exit 1
fi
grep -Fq 'no authorized_keys file' "$scratch/negative.log"

ssh-keygen -q -t ed25519 -N '' -f "$scratch/client"
port=$(python3 - <<'PY'
import socket

with socket.socket() as listener:
    listener.bind(("127.0.0.1", 0))
    print(listener.getsockname()[1])
PY
)
"$server" --listen "127.0.0.1:$port" --host-key "$scratch/host" \
  --authorized-keys "$scratch/client.pub" --login-binary "$login_binary" \
  >"$scratch/startup.log" 2>&1 &
server_pid=$!
for attempt in {1..15}; do
  if ! kill -0 "$server_pid" 2>/dev/null; then
    cat "$scratch/startup.log" >&2
    exit 1
  fi
  if ssh-keyscan -T 1 -p "$port" -t ed25519 127.0.0.1 >"$scratch/host.pub" 2>/dev/null &&
    grep -Fq ' ssh-ed25519 ' "$scratch/host.pub"; then
    exit 0
  fi
  sleep 1
done
cat "$scratch/startup.log" >&2
echo "Server did not present an SSH host key on its loopback port" >&2
exit 1
