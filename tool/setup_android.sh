#!/usr/bin/env bash
# Создаёт android/ через flutter create и подкладывает наш манифест и MainActivity.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ ! -d android ]; then
  TMP="$(mktemp -d)"
  flutter create --platforms=android --org com.aurora --project-name aurora_player "$TMP/scaffold"
  cp -r "$TMP/scaffold/android" ./android
  rm -rf "$TMP"
fi

# Убираем сгенерированную MainActivity (любой пакет) и кладём свою.
rm -rf android/app/src/main/kotlin android/app/src/main/java
mkdir -p android/app/src/main/kotlin/com/aurora/aurora_player
cp -f android_overlay/MainActivity.kt android/app/src/main/kotlin/com/aurora/aurora_player/MainActivity.kt
cp -f android_overlay/AndroidManifest.xml android/app/src/main/AndroidManifest.xml

# Пакет должен совпадать с namespace из flutter create.
grep -rn "com.aurora.aurora_player" android/app/build.gradle* >/dev/null || {
  echo "ВНИМАНИЕ: applicationId/namespace отличается от com.aurora.aurora_player"; exit 1; }
echo "android/ готов"
