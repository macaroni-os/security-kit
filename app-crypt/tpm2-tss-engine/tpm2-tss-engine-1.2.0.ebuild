# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools bash-completion-r1

DESCRIPTION="OpenSSL Engine for TPM2 devices"
HOMEPAGE="https://github.com/tpm2-software/tpm2-tss-engine"
SRC_URI="https://api.github.com/repos/tpm2-software/tpm2-tss-engine/tarball/1.2.0 -> tpm2-tss-engine-1.2.0-dcc5477.tar.gz"
LICENSE="BSD"
SLOT="0"
KEYWORDS="*"
BDEPEND="sys-devel/autoconf-archive
	virtual/pkgconfig
	
"
RDEPEND="app-crypt/tpm2-tss:=
	dev-libs/openssl:=
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv tpm2-software-tpm2-tss-engine-* ${S}
}
src_prepare() {
	default
	eautoreconf
}
src_configure() {
	# --disable-defaultflags: keep upstream from overriding CFLAGS
	econf \
		--disable-defaultflags \
		--disable-static \
		--with-completionsdir="$(get_bashcompdir)"
}
src_install() {
	default
	# no static archives
	find "${ED}" -name '*.la' -delete || die
	dobashcomp bash-completion/*
}


# vim: filetype=ebuild
