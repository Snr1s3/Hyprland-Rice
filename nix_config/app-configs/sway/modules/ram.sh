#!/usr/bin/env bash
set -euo pipefail

free -b | awk '/^Mem:/ { printf "RAM %.1f/%.1f GB\n", $3 / 1073741824, $2 / 1073741824; found = 1 }
	END { if (!found) print "RAM --" }'
