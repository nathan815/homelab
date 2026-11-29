#!/bin/sh
# Entrypoint for the kometa container.
#
#   run.sh                    scheduler: run Kometa at each time in KOMETA_TIMES
#                             (HH:MM, pipe-separated, container TZ)
#   run.sh now [kometa args]  one run right away, then exit, e.g.
#                             run.sh now --run-libraries "Nateflix Movies"
#
# Kometa writes missing defaults back into its config.yml, so it can't use the
# read-only repo file directly. Before every run this copies the repo's
# config.yml (mounted at /repo) into the writable /config, so git stays the
# source of truth and config changes apply on the next run without
# recreating the container.
#
# Runs hold a lock, so a scheduled run and a manual one never overlap: if a run
# is already going, the new one is skipped.
set -u

times=${KOMETA_TIMES:-04:00}
lock=/config/.run.lock

run() (
  exec 9>"$lock"
  if ! flock -n 9; then
    echo "A Kometa run is already in progress; skipping this one"
    exit 0
  fi
  cp /repo/config.yml /config/config.yml || exit 1
  /.venv/bin/python3 /kometa.py --run "$@"
)

if [ "${1:-}" = now ]; then
  shift
  run "$@"
  exit
fi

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
