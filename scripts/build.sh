#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
mkdir -p "$root/evidence" "$root/artifacts" "$root/.maven-home"
export HOME="$root/.maven-home"
export MAVEN_CONFIG="$HOME/.m2"
mkdir -p "$MAVEN_CONFIG"
# An isolated user home also works with a numeric container UID.
export MAVEN_OPTS="-Duser.home=$HOME"
cd "$root/project"
{
  git rev-parse HEAD
  git status --short
  java -version
  javac -version
  mvn -version
  git --version
} 2>&1 | tee "$root/evidence/build-baseline.txt"
mvn -B -ntp -Dmaven.repo.local="$MAVEN_CONFIG/repository" \
  -pl org.eclipse.paho.mqttv5.client -am -DskipTests ${MAVEN_EXTRA_ARGS:-} package \
  2>&1 | tee "$root/evidence/maven-build.log"
shopt -s nullglob
jars=(org.eclipse.paho.mqttv5.client/target/*.jar)
(( ${#jars[@]} > 0 )) || { echo 'ERROR: no JAR produced' >&2; exit 1; }
cp -- "${jars[@]}" "$root/artifacts/"
cd "$root/artifacts"
sha256sum -- *.jar > "$root/evidence/sha256.txt"
