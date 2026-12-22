#!/usr/bin/env bash
set -euo pipefail

# Run every discovered flow in the Maestro workspace.
maestro test .maestro
