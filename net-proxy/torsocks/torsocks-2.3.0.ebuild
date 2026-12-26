# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools

DESCRIPTION="Use most socks-friendly applications with Tor"
HOMEPAGE="https://github.com/dgoulet/torsocks"
SRC_URI="https://api.github.com/repos/dgoulet/torsocks/tarball/refs/tags/v2.3.0 -> torsocks-2.3.0-cec4a73.tar.gz"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="*"
IUSE="static-libs"

post_src_unpack() {
	mv dgoulet-torsocks-* ${S}
}


src_prepare() {
	# Disable tests requiring network access.
	local test
	for test in dns fd_passing getpeername; do
	  grep -qF "	test_${test} \\" tests/Makefile.am || \
	    die "network test ${test} not found in tests/Makefile.am"
	  sed -i -e "/^	test_${test} \\\\\$/d" tests/Makefile.am || \
	    die "failed to disable network test ${test}"
	done
	 default
	eautoreconf
}

src_configure() {
	econf $(use_enable static-libs static)
}

src_install() {
	default
	 find "${ED}" -type f -name '*.la' -delete || die
}



# vim: filetype=ebuild
