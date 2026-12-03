#!/usr/bin/env bash
# CP-02 (HU-14)
hostname; date '+%F %T %Z'; chronyc sources; chronyc tracking | grep -E "Reference ID|System time|Last offset"
