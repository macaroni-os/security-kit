# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools

DESCRIPTION="PKCS#11 helper library"
HOMEPAGE="https://github.com/OpenSC/pkcs11-helper"
SRC_URI="https://api.github.com/repos/OpenSC/pkcs11-helper/tarball/pkcs11-helper-1.31.0 -> pkcs11-helper-1.31.0-286b441.tar.gz"
LICENSE="|| ( BSD GPL-2 )"
SLOT="0"
KEYWORDS="*"
IUSE="doc gnutls nss static-libs"
BDEPEND="virtual/pkgconfig
	doc? ( app-doc/doxygen )
	
"
RDEPEND="dev-libs/openssl:0=
	gnutls? ( net-libs/gnutls )
	nss? ( dev-libs/nss )
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv OpenSC-pkcs11-helper-* ${S}
}
src_prepare() {
	default
	eautoreconf
}
src_configure() {
	econf \
		--disable-crypto-engine-polarssl \
		--disable-crypto-engine-mbedtls \
		$(use_enable doc) \
		$(use_enable gnutls crypto-engine-gnutls) \
		$(use_enable nss crypto-engine-nss) \
		$(use_enable static-libs static)
}
src_install() {
	default
	find "${D}" -name '*.la' -delete || die
}


# vim: filetype=ebuild
