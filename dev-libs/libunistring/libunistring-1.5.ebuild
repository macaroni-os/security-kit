# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7

DESCRIPTION="Library for manipulating Unicode and C strings according to Unicode standard"
HOMEPAGE="https://www.gnu.org/software/libunistring/"
SRC_URI="https://ftp.gnu.org/gnu/libunistring/libunistring-1.5.tar.gz -> libunistring-1.5.tar.gz"
LICENSE="LGPL-3 GPL-3"
SLOT="0"
KEYWORDS="*"
DOCS=(
	AUTHORS
	ChangeLog
	NEWS
	README
	THANKS
)
src_configure() {
	econf --disable-static
}
src_install() {
	default
	# no static archives
	find "${ED}" -type f -name '*.la' -delete || die
}


# vim: filetype=ebuild
