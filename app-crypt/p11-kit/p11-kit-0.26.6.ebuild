# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools

DESCRIPTION="Provides a standard configuration setup for installing PKCS#11"
HOMEPAGE="https://p11-glue.github.io/p11-glue/p11-kit.html https://github.com/p11-glue/p11-kit"
SRC_URI="https://api.github.com/repos/p11-glue/p11-kit/tarball/0.26.6 -> p11-kit-0.26.6-f9813f9.tar.gz"
LICENSE="MIT"
SLOT="0"
KEYWORDS="*"
IUSE="+asn1 debug doc +libffi +trust"
REQUIRED_USE="trust? ( asn1 )"
BDEPEND="virtual/pkgconfig
	doc? ( dev-util/gtk-doc )
	
"
RDEPEND="asn1? ( dev-libs/libtasn1 )
	libffi? ( dev-libs/libffi )
	trust? ( app-misc/ca-certificates )
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv p11-glue-p11-kit-* ${S}
}
src_prepare() {
	default
	eautoreconf
}
src_configure() {
	# the trust module reads the system CA bundle
	ECONF_SOURCE="${S}" econf \
		$(use_enable trust trust-module) \
		$(use_with trust trust-paths /etc/ssl/certs/ca-certificates.crt) \
		$(use_enable debug) \
		$(use_enable doc) \
		$(use_with libffi) \
		$(use_with asn1 libtasn1)
}
src_install() {
	default
	einstalldocs

	# no libtool archives; pkcs11 modules are dlopened by path
	find "${ED}" -name '*.la' -delete || die
}


# vim: filetype=ebuild
