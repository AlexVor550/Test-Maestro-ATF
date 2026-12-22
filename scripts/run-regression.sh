#!/usr/bin/env bash
set -euo pipefail

# Run from the repository root with an emulator/device connected and the app installed.
maestro test --include-tags=regression .maestro
