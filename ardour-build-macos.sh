#!/bin/bash

# This script was last tested on 2026-12-03, with:
# - macOS 27.2.1
# - Ardour 9.11

set -e

if [ -e /opt/ardbrew ]; then
    echo "/opt/ardbrew already exists. You probably don't want this." >&1
    exit 1
fi

HOMEBREW_PREFIX="$(brew --prefix || true)"
if [ -n "$HOMEBREW_PREFIX" ]; then
    # Remove existing Homebrew prefix from the current environment
    PATH="$(echo "$PATH" | tr ':' '\n' | grep -v "^$HOMEBREW_PREFIX/" | tr '\n' ':')"
    HOMEBREW_PREFIX=
    HOMEBREW_CELLAR=
    HOMEBREW_REPOSITORY=
    export HOMEBREW_PREFIX
    export HOMEBREW_CELLAR
    export HOMEBREW_REPOSITORY
    export PATH
fi

# Create a new, fresh Homebrew prefix
env CI=1 /bin/bash -c \
    "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
    -- --path=/opt/ardbrew
eval "$(/opt/ardbrew/bin/brew shellenv bash)"

brew install -y \
    aubio boost fftw jack jpeg libarchive liblo libusb libwebsockets lilv \
    lrdf pangomm@2.46 pkgconfig rubberband taglib vamp-plugin-sdk

brew link --force jpeg libarchive

mkdir -p "$HOMEBREW_PREFIX/var/run/ardbuild"
pushd "$HOMEBREW_PREFIX/var/run/ardbuild"

# Download Ardour
# TODO: Download Ardour here
git clone git://git.ardour.org/ardour/ardour.git
cd ardour
git checkout 9.11

# Crude workaround for "aliases are not supported on darwin"
echo > libs/tk/ydk/gdkaliasdef.c
echo > libs/tk/ydk/ydk/gdkalias.h
echo > libs/tk/ytk/gtkaliasdef.c
echo > libs/tk/ytk/ytk/gtkalias.h

# Workarounds for package building
patch -p1 <<'EOF'
--- a/tools/osx_packaging/osx_build
+++ b/tools/osx_packaging/osx_build
@@ -2,6 +2,10 @@
 
 set -e
 
+function xcrun() {
+    :
+}
+
 # script for pulling together a MacOSX app bundle.
 
 GTKSTACK_ROOT=$HOME/gtk/inst
@@ -520,6 +524,8 @@ for nsslib in $nsslibs; do
 	cp $GTKSTACK_ROOT/lib/$nsslib $Frameworks/ 2>/dev/null || true
 done
 
+cp "$HOMEBREW_PREFIX"/lib/libbrotlicommon.1.dylib $Frameworks/ 2>/dev/null || true
+
 # TODO check if this is still needed, even when building on 10.5
 if file $BUILD_ROOT/gtk2_ardour/ardour-$release_version | grep -q ppc; then
 STDCPP='|libstdc\+\+'
EOF

env LDFLAGS="-L$HOMEBREW_PREFIX/lib" CPPFLAGS="-I$HOMEBREW_PREFIX/include" \
    python3 ./waf configure \
        --arm64 --strict --ptformat --libjack=weak --optimize
python3 ./waf
python3 ./waf i18n
cd tools/osx_packaging
# Fake credentials for signing and notarizing, to self-sign the package
env APPLE_DEVELOPER_ID_FOR_APPLICATION=- ALTOOL_PASSWORD=placeholder \
    ./osx_build --public

popd
mv "$HOMEBREW_PREFIX/var/run/ardbuild/ardour/tools/osx_packaging"/*.dmg .
rm -rf "$HOMEBREW_PREFIX" || sudo rm -rf "$HOMEBREW_PREFIX"
