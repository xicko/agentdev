#!/bin/sh

while IFS='=' read -r key value || [ -n "$key" ]; do
    case "$key" in
        version)     VERSION="$value" ;;
        versionCode) VERSION_CODE="$value" ;;
    esac
done < module.prop

# start clean so a rebuild can't leave stale entries in the zip
rm -f ./agentdev-"$VERSION"-"$VERSION_CODE".zip

zip -r9 ./agentdev-"$VERSION"-"$VERSION_CODE".zip . \
    -x "*.DS_Store" -x "__MACOSX*" -x "*.git*" -x "zip.sh" -x ".gitignore" -x "*.zip" \
    -x "README.md" -x "LICENSE" -x "agents.md" -x "instructions.sample.md"
