#!/bin/sh
# Entrypoint for the kometa container: runs Kometa once at each time in
# KOMETA_TIMES (HH:MM, pipe-separated, container TZ).
#
# Kometa writes missing defaults back into its config.yml, so it can't use the
# read-only repo file directly. Before every run this copies the repo's
# config.yml (mounted at /repo) into the writable /config, so git stays the
# source of truth and config changes apply on the next run without
# recreating the container.
set -u

times=${KOMETA_TIMES:-04:00}

run() {
  cp /repo/config.yml /config/config.yml || return
  /.venv/bin/python3 /kometa.py --run
}

if [ "${KOMETA_RUN_ON_START:-false}" = true ]; then
  run
fi

while :; do
  now=$(date +%s)
  next=
  for t in $(echo "$times" | tr '|' ' '); do
    s=$(date -d "today $t" +%s) || exit 1
    if [ "$s" -le "$now" ]; then s=$(date -d "tomorrow $t" +%s); fi
    if [ -z "$next" ] || [ "$s" -lt "$next" ]; then next=$s; fi
  done
  echo "Next Kometa run: $(date -d "@$next")"
  sleep $((next - now))
  run
done
