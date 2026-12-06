# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools

DESCRIPTION="The utility to manipulate machines owner keys which managed in shim"
HOMEPAGE="https://github.com/lcp/mokutil"
SRC_URI="https://api.github.com/repos/lcp/mokutil/tarball/refs/tags/0.7.3 -> mokutil-0.7.3-9ddb02f.tar.gz"
LICENSE="GPL-3"
SLOT="0"
KEYWORDS="*"
BDEPEND="virtual/pkgconfig
"
RDEPEND="dev-libs/openssl:=
	sys-apps/keyutils:=
	sys-libs/efivar:=
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv lcp-mokutil-* ${S}
}


src_prepare() {
	default
	eautoreconf
}



# vim: filetype=ebuild
