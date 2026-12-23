#!/bin/sh
token="$HOME/.garminconnect/garmin_tokens.json"

# Only one try per start. Garmin blocks repeated sign-ins, and each one can send
# a two-factor code.
[ -f "$token" ] || python login.py

while true; do
  if [ -f "$token" ]; then
    # Without the password, so a rejected token does not cause more sign-ins.
    env -u GARMIN_CONNECT_USERNAME -u GARMIN_CONNECT_PASSWORD \
      python garmin_grafana/garmin_fetch.py
  else
    echo "Not signed in to Garmin. Run login.py, see the monitoring guide."
  fi
  sleep 300
done
