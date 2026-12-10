#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only
set -euo pipefail
cd "$(dirname "$0")/.."
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT
swiftc -warnings-as-errors -module-cache-path "$tmp/cache" App/Aura125GestureState.swift Tools/Aura125GestureSmoke.swift -o "$tmp/aura125"
"$tmp/aura125"
swiftc -warnings-as-errors -module-cache-path "$tmp/cache" App/Aura125CanvasStartup.swift Tools/Aura125CanvasSmoke.swift -o "$tmp/aura125-canvas"
"$tmp/aura125-canvas"
