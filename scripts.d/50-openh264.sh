#!/bin/bash

SCRIPT_REPO="https://github.com/cisco/openh264.git"
SCRIPT_COMMIT="1bca62311e447fd9c39fc93de2c4b96cd5ce971c"

ffbuild_enabled() {
    # Disabled for VCC's redistribution-compliance build: this build
    # statically compiles OpenH264 from source rather than using Cisco's
    # own prebuilt binary module, and Cisco's public MPEG LA
    # patent-licensing-fee absorption is specifically conditioned on
    # using that separately-downloaded Cisco binary, not a self-compiled
    # source build (confirmed from the Debian openh264 copyright file's
    # stated conditions and corroborating public reporting on Cisco's
    # 2013 announcement). This feature (the libopenh264 encoder; native
    # H.264 decoding is unaffected) isn't used by the product this build
    # is for.
    return -1
}

ffbuild_dockerbuild() {
    local myconf=(
        PREFIX="$FFBUILD_PREFIX"
        INCLUDE_PREFIX="$FFBUILD_PREFIX"/include/wels
        BUILDTYPE=Release
        DEBUGSYMBOLS=False
        LIBDIR_NAME=lib
        CC="$CC"
        CXX="$CXX"
        AR="$AR"
    )

    if [[ $TARGET == win32 ]]; then
        myconf+=(
            OS=mingw_nt
            ARCH=i686
        )
    elif [[ $TARGET == win64 ]]; then
        myconf+=(
            OS=mingw_nt
            ARCH=x86_64
        )
    elif [[ $TARGET == winarm64 ]]; then
        myconf+=(
            OS=mingw_nt
            ARCH=aarch64
        )
    elif [[ $TARGET == linux64 ]]; then
        myconf+=(
            OS=linux
            ARCH=x86_64
        )
    elif [[ $TARGET == linuxarm64 ]]; then
        myconf+=(
            OS=linux
            ARCH=aarch64
        )
    else
        echo "Unknown target"
        return -1
    fi

    make -j$(nproc) "${myconf[@]}" install-static DESTDIR="$FFBUILD_DESTDIR"
}

ffbuild_configure() {
    echo --enable-libopenh264
}

ffbuild_unconfigure() {
    echo --disable-libopenh264
}
