# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools

DESCRIPTION="New GNU Portable Threads Library"
HOMEPAGE="https://gnupg.org/software/npth/index.html"
SRC_URI="https://gnupg.org/ftp/gcrypt/npth/npth-1.8.tar.bz2 -> npth-1.8.tar.bz2"
LICENSE="LGPL-2.1+"
SLOT="0"
KEYWORDS="*"
src_prepare() {
	default
	eautoreconf
}
src_configure() {
	# tests are built by default upstream; keep them out of the build.
	# npth >= 1.7 installs npth-config only on request; app-crypt/gnupg
	# still calls configure with NPTH_CONFIG=/usr/bin/npth-config.
	econf --disable-static --disable-tests --enable-install-npth-config
}
src_install() {
	default
	# no static archives
	find "${ED}" -name '*.la' -delete || die
}


# vim: filetype=ebuild
