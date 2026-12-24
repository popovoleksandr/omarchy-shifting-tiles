#!/bin/bash
# Installs the Shifting Tiles screensaver into this Omarchy setup.
exec "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/bin/omarchy-shifting-tiles" setup "$@"
