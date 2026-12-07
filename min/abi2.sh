#!/bin/bash
set -uo pipefail

s=arm/pil21/src/picolisp.so.s
min/sites.sh "$s" _Ctty read
min/sites.sh "$s" _Sync write
min/sites.sh "$s" stdRead gStrlen
min/sites.sh "$s" stdRead strlen
