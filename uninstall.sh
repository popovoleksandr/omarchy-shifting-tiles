#!/bin/bash
# Removes the Shifting Tiles screensaver from this Omarchy setup (keeps settings).
exec "$(dirname -- "$(readlink -f -- "${BASH_SOURCE[0]}")")/bin/omarchy-shifting-tiles" unsetup "$@"
