#!/usr/bin/env bash
# =====================================================================
# Anvil HR — Generate Android release keystore (Linux/Mac)
# =====================================================================
set -euo pipefail

KEYSTORE_PATH="${HOME}/anvil-release.keystore"
ALIAS="anvil"
VALIDITY=10000

if [[ -f "${KEYSTORE_PATH}" ]]; then
    echo "[!] Keystore already exists at: ${KEYSTORE_PATH}"
    echo "    Refusing to overwrite. Delete it first if you really want a new one."
    exit 1
fi

echo "Generating keystore at: ${KEYSTORE_PATH}"
echo "You'll be prompted for store password, key password, and identity info."
echo

keytool -genkey -v \
    -keystore "${KEYSTORE_PATH}" \
    -keyalg RSA -keysize 2048 \
    -validity ${VALIDITY} \
    -alias ${ALIAS}

cat <<EOF

=====================================================================
✅ Keystore generated.

Create android/key.properties with:

  storePassword=<the password you typed>
  keyPassword=<same or different>
  keyAlias=${ALIAS}
  storeFile=${KEYSTORE_PATH}

Then run: flutter build appbundle --release
Output: build/app/outputs/bundle/release/app-release.aab
=====================================================================
EOF
