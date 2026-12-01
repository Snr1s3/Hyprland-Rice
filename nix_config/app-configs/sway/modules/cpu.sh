#!/usr/bin/env bash
set -euo pipefail

LC_ALL=C top -bn1 | awk -F'[, ]+' '
	/Cpu\(s\)/ {
		for (i = 1; i <= NF; i++) {
			if ($i == "id") {
				printf "CPU %.0f%%\n", 100 - $(i - 1)
				found = 1
				exit
			}
		}
	}
	END {
		if (!found) print "CPU --"
	}
'
