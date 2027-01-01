#!/usr/bin/env bash
set -euo pipefail

checkStatus() {
  local attempts=5
  while [[ "$attempts" -gt 0 ]]; do
    sleep 0.5
    echo -n " check ${attempts} ... "
    if nc -vz -w 1 127.0.0.1 1883 >/dev/null 2>&1 && \
       nc -vz -w 1 127.0.0.1 12470 >/dev/null 2>&1 && \
       nc -vz -w 1 127.0.0.1 22 >/dev/null 2>&1; then
      echo "OK"
      return 0
    fi
    attempts=$((attempts - 1))
  done
  echo "Timeout waiting for services"
  return 1
}

main() {
  mosquitto -v -d -c /etc/mosquitto/conf.d/listen.conf
  /etc/init.d/ssh start

  checkStatus

  mosquitto_pub -d -h 127.0.0.1 -p 1883 \
    -t "topic/start" -m "message broker started"

  exec npm start
}

main
