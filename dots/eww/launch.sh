#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

pkill -x waybar 2>/dev/null || true
pkill -x eww 2>/dev/null || true
sleep 0.2

eww --config "$DIR" daemon
eww --config "$DIR" open bar
