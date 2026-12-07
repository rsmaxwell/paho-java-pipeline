#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
{
  java -version
  javac -version
  cd "$root/artifacts"
  sha256sum -c "$root/evidence/sha256.txt"
  shopt -s nullglob
  found=0
  for jarfile in *.jar; do
    jar tf "$jarfile" > "$root/evidence/$jarfile.contents.txt"
    if grep -Fxq 'org/eclipse/paho/mqttv5/client/MqttAsyncClient.class' "$root/evidence/$jarfile.contents.txt"; then
      javap -classpath "$jarfile" org.eclipse.paho.mqttv5.client.MqttAsyncClient
      found=1
    fi
  done
  test "$found" -eq 1
  echo 'Java 21 class inspection passed (not a runtime regression test).'
} 2>&1 | tee "$root/evidence/java21-verification.log"
