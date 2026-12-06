# Nightly from master

The nightly is kept away from the versioned builds

```bash
NIGHTLY="$HOME/tmp/nightly"
```

## Script to run the Nightly

Running the script `run-nightly.sh` ensures your day2day DT configuration is not touched as it does this:

```bash
# a few checks and then this is executed

"$INSTALL_PREFIX/bin/darktable" --configdir "$NIGHTLY/config"
```

## Build in vm

On Dec 6, 2026 I got this using the `install_in_vm.sh` script:

```bash
darktable 5.7.0+2548~g65cb327a15 [linux x64 sse2 reldebinfo]
Copyright (C) 2012-2026 Johannes Hanika and other contributors.

Compile options:
  Exiv2                  -> 0.28.8
  Lensfun                -> 0.3.4
  OpenMP                 -> ENABLED
  OpenCL                 -> ENABLED
  OpenCV                 -> ENABLED  - HDR bracket auto-alignment is available
  Lua                    -> ENABLED  - API version 9.8.0
  Colord                 -> ENABLED
  Wayland color mgmt     -> ENABLED
  gPhoto2                -> ENABLED  - Camera tethering is available
  OSMGpsMap              -> ENABLED  - Map view is available
  GMIC                   -> ENABLED  - Compressed LUTs are supported
  GraphicsMagick         -> ENABLED
  ImageMagick            -> DISABLED
  libavif                -> ENABLED
  libheif                -> ENABLED
  libjxl                 -> ENABLED
  LibRaw                 -> ENABLED  - Version 0.23.0-Snapshot202611
  OpenJPEG               -> ENABLED
  OpenEXR                -> ENABLED
  WebP                   -> ENABLED
  AI                     -> ENABLED

See https://www.darktable.org/resources/ for detailed documentation.
See https://github.com/darktable-org/darktable/issues/new/choose to report bugs.
```
