#! /bin/bash

source envvars

cd "${NIGHTLY}"  || exit 1

if [[ ! -e "$NIGHTLY/config" ]]; then
    mkdir "$NIGHTLY/config"  || exit 1
fi

if [[ ! -e  "$INSTALL_PREFIX/bin/darktable" ]]; then
    echo "darktable binary not found, exiting"
    exit 1
fi

"$INSTALL_PREFIX/bin/darktable" --configdir "$NIGHTLY/config"
