# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
QA_CONFIG_IMPL_DECL_SKIP=( MIN alignof static_assert )

DESCRIPTION="A secure communications library implementing the SSL, TLS and DTLS protocols"
HOMEPAGE="https://www.gnutls.org/"
SRC_URI="https://www.gnupg.org/ftp/gcrypt/gnutls/v3.8/gnutls-3.8.14.tar.xz -> gnutls-3.8.14.tar.xz"
LICENSE="GPL-3 LGPL-2.1+"
SLOT="0"
KEYWORDS="*"
DOCS=(
	README.md
	doc/certtool.cfg
)
IUSE="brotli +cxx dane doc +idn nls +openssl +pkcs11 sslv2 sslv3 static-libs +tls-heartbeat tools zlib zstd"
BDEPEND="virtual/pkgconfig
	doc? ( dev-util/gtk-doc-am dev-util/gtk-doc )
	nls? ( sys-devel/gettext )
	
"
RDEPEND="dev-libs/libtasn1:=
	dev-libs/libunistring:=
	dev-libs/nettle:=[gmp]
	dev-libs/gmp:=
	brotli? ( app-arch/brotli:= )
	dane? ( net-dns/unbound:= )
	nls? ( virtual/libintl:= )
	pkcs11? ( app-crypt/p11-kit )
	idn? ( net-dns/libidn2:= )
	zlib? ( sys-libs/zlib )
	zstd? ( app-arch/zstd:= )
	
"
DEPEND="${RDEPEND}
"
src_prepare() {
	default

	# certificate and self-test timestamps must not depend on the
	# build host timezone
	export TZ=UTC

	if use doc ; then
		HTML_DOCS+=( doc/gnutls.html )
	fi
}
src_configure() {
	LINGUAS="${LINGUAS//en/en@boldquot en@quot}"

	# -fanalyzer is upstream static analysis; it only slows the build down
	export gl_cv_warn_c__fanalyzer=no

	local myeconfargs=(
		--disable-valgrind-tests
		$(use_enable doc gtk-doc)
		$(use_enable doc)
		--disable-tests
		--without-tpm
		--without-tpm2
		--disable-rpath
		--with-default-trust-store-file=/etc/ssl/certs/ca-certificates.crt
		--with-unbound-root-key-file=/etc/dnssec/root-anchors.txt
		$(use_enable tools)
		$(use_enable cxx)
		$(use_enable dane libdane)
		$(use_enable nls)
		$(use_enable openssl openssl-compatibility)
		$(use_enable sslv2 ssl2-support)
		$(use_enable sslv3 ssl3-support)
		$(use_enable static-libs static)
		$(use_enable tls-heartbeat heartbeat-support)
		$(use_with brotli)
		$(use_with idn)
		$(use_with pkcs11 p11-kit)
		$(use_with zlib)
		$(use_with zstd)
		$("${S}/configure" --help | grep -o -- '--without-.*-prefix')
	)

	ECONF_SOURCE="${S}" econf "${myeconfargs[@]}"
}
src_install() {
	default

	# no static archives
	find "${ED}" -type f -name '*.la' -delete || die
}


# vim: filetype=ebuild
