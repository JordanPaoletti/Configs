#!/usr/bin/env bash
# Temporarily open/close a port in the NixOS firewall (iptables backend).
#
# Rules are inserted into the `nixos-fw` chain at runtime, so they do NOT
# survive a reboot, `nixos-rebuild switch`, or `systemctl restart firewall`.
# For a permanent change use networking.firewall.allowed{TCP,UDP}Ports.
#
# Usage: jp_port.sh <open|close|status> [port] [tcp|udp]

set -euo pipefail

CHAIN="nixos-fw"
TARGET="nixos-fw-accept"

usage() {
  cat <<EOF
Usage: $(basename "$0") <open|close|status> [port] [tcp|udp]

  open   <port> [proto]   Allow inbound traffic on port (default proto: tcp)
  close  <port> [proto]   Remove a rule previously added with 'open'
  status [port]           Show rules this script manages (optionally for one port)

Rules are temporary: cleared on reboot or firewall reload.
EOF
}

die() { echo "error: $*" >&2; exit 1; }

# Run the given iptables-style command for IPv4 and (if available) IPv6.
for_each_family() {
  local cmd
  for cmd in iptables ip6tables; do
    command -v "$cmd" >/dev/null 2>&1 || continue
    sudo "$cmd" -n -L "$CHAIN" >/dev/null 2>&1 || continue
    "$@" "$cmd"
  done
}

validate_port() {
  [[ "$1" =~ ^[0-9]+$ ]] && (( $1 >= 1 && $1 <= 65535 )) \
    || die "invalid port '$1' (must be 1-65535)"
}

validate_proto() {
  [[ "$1" == "tcp" || "$1" == "udp" ]] || die "invalid protocol '$1' (tcp|udp)"
}

do_open() {
  local cmd="$1"
  if sudo "$cmd" -C "$CHAIN" -p "$PROTO" --dport "$PORT" -j "$TARGET" 2>/dev/null; then
    echo "[$cmd] $PROTO/$PORT already open"
  else
    sudo "$cmd" -I "$CHAIN" -p "$PROTO" --dport "$PORT" -j "$TARGET"
    echo "[$cmd] opened $PROTO/$PORT"
  fi
}

do_close() {
  local cmd="$1" removed=0
  while sudo "$cmd" -C "$CHAIN" -p "$PROTO" --dport "$PORT" -j "$TARGET" 2>/dev/null; do
    sudo "$cmd" -D "$CHAIN" -p "$PROTO" --dport "$PORT" -j "$TARGET"
    removed=1
  done
  if (( removed )); then
    echo "[$cmd] closed $PROTO/$PORT"
  else
    echo "[$cmd] no rule for $PROTO/$PORT"
  fi
}

do_status() {
  local cmd="$1"
  echo "[$cmd] $CHAIN rules -> $TARGET:"
  sudo "$cmd" -S "$CHAIN" \
    | grep -E -- "-j $TARGET\$" \
    | grep -E -- "--dport [0-9]+" \
    | { if [[ -n "${PORT:-}" ]]; then grep -E -- "--dport $PORT( |\$)"; else cat; fi; } \
    | sed 's/^/  /' || echo "  (none)"
}

ACTION="${1:-}"
PORT="${2:-}"
PROTO="${3:-tcp}"

case "$ACTION" in
  open|close)
    [[ -n "$PORT" ]] || { usage; exit 1; }
    validate_port "$PORT"
    validate_proto "$PROTO"
    for_each_family "do_$ACTION"
    ;;
  status)
    [[ -z "$PORT" ]] || validate_port "$PORT"
    for_each_family do_status
    ;;
  -h|--help|help)
    usage
    ;;
  *)
    usage
    exit 1
    ;;
esac
