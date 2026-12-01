#!/usr/bin/env bash
set -euo pipefail

free -b | awk '/^Mem:/ { printf "RAM %.1f%%\n", ($3 / $2) * 100; found = 1 }
	END { if (!found) print "RAM --" }'
