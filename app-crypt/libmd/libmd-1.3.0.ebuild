# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7

DESCRIPTION="Message Digest functions from BSD systems"
HOMEPAGE="https://www.hadrons.org/software/libmd/"
SRC_URI="https://archive.hadrons.org/software/libmd/libmd-1.3.0.tar.xz -> libmd-1.3.0.tar.xz"
LICENSE="|| ( BSD BSD-2 ISC BEER-WARE public-domain )"
SLOT="0"
KEYWORDS="*"
DOCS=(
	ChangeLog
	README
)
IUSE="static-libs"
src_install() {
	default
	use static-libs || find "${ED}" -type f -name "*.a" -delete || die
	find "${ED}" -type f -name "*.la" -delete || die
	insinto /usr/$(get_libdir)/pkgconfig/
	doins src/libmd.pc
}


# vim: filetype=ebuild
