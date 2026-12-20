#!/usr/bin/env bash
set -euo pipefail

EWW_CFG="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
exec eww --config "$EWW_CFG" update "$@"
