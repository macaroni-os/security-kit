# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools bash-completion-r1 flag-o-matic

DESCRIPTION="Tools for the TPM 2.0 TSS"
HOMEPAGE="https://github.com/tpm2-software/tpm2-tools"
SRC_URI="https://api.github.com/repos/tpm2-software/tpm2-tools/tarball/5.8 -> tpm2-tools-5.8-bc25f71.tar.gz"
LICENSE="BSD"
SLOT="0"
KEYWORDS="*"
IUSE="+fapi"
BDEPEND="virtual/pkgconfig
	sys-devel/autoconf-archive
	
"
RDEPEND=">=app-crypt/tpm2-tss-3.0.1:=[fapi?]
	dev-libs/openssl:=
	net-misc/curl
	sys-libs/efivar:=
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv tpm2-software-tpm2-tools-* ${S}
}
src_prepare() {
	default
	eautoreconf
}
src_configure() {
	# upstream CI never builds with LTO; keep the release build safe
	filter-lto
	econf \
		$(use_enable fapi) \
		--with-bashcompdir=$(get_bashcompdir) \
		--enable-hardening
}
src_install() {
	default
	mv "${ED}"/$(get_bashcompdir)/tpm2{_completion.bash,} || die
	local utils=( "${ED}"/usr/bin/tpm2_* )
	bashcomp_alias tpm2 "${utils[@]##*/}"
}


# vim: filetype=ebuild
