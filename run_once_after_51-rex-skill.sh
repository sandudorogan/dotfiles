#!/bin/bash

set -euo pipefail

command -v rex >/dev/null || exit 0
rex skill setup --session-naming
