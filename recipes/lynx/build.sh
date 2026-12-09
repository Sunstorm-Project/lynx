PKG_CODE="SSTlynx"
VERSION="2.9.2"
URL="https://invisible-mirror.net/archives/lynx/tarballs/lynx2.9.2.tar.gz"
SHA256="99f8f28f860094c533100d1cedf058c27fb242ce25e991e2d5f30ece4457a3bf"

build_lynx() {
    banner "Building: lynx ${VERSION}"
    local dest="${STAGING}/lynx"
    rm -rf "$dest" "${WORK}/lynx2.9.2"

    ensure_deps lynx

    download "${URL}" "${SOURCES}/lynx2.9.2.tar.gz"
    verify_sha256 "${SOURCES}/lynx2.9.2.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/lynx2.9.2.tar.gz"

    # lynx's HTUtils.h does `#include "ssl.h"` expecting -I to point at
    # openssl's include dir directly.  --with-ssl= accepts the OpenSSL
    # prefix (so configure adds $prefix/include/openssl to -I paths).
    # Give it our sysroot's OpenSSL install prefix + the openssl/ subdir
    # explicitly via CPPFLAGS so the bare "ssl.h" include resolves.
    # Include the Solaris libintl declarations before Lynx defines its
    # non-NLS gettext macro, which would expand inside the system header.
    std_cross_build lynx "${WORK}/lynx2.9.2" "$dest" \
        --with-ssl="${SYSROOT}${PREFIX}" \
        --without-libidn \
        --with-screen=ncurses \
        --disable-nls \
        CPPFLAGS="${COMMON_CPPFLAGS} -I${SYSROOT}${PREFIX}/include/openssl -include libintl.h"

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/lynx"
}
