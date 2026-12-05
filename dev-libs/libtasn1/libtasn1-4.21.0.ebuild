# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7

DESCRIPTION="ASN.1 library"
HOMEPAGE="https://www.gnu.org/software/libtasn1/"
SRC_URI="https://ftp.gnu.org/gnu/libtasn1/libtasn1-4.21.0.tar.gz -> libtasn1-4.21.0.tar.gz"
LICENSE="LGPL-2.1+"
SLOT="0"
KEYWORDS="*"
DOCS=(
	AUTHORS
	ChangeLog
	NEWS
	README.md
	THANKS
)
BDEPEND="sys-apps/help2man
	virtual/yacc
	
"
src_configure() {
	# -fanalyzer is upstream static analysis; it only slows the build down
	export gl_cv_warn_c__fanalyzer=no

	econf --disable-static
}
src_install() {
	default
	# no static archives
	find "${ED}" -type f -name '*.la' -delete || die
}


# vim: filetype=ebuild
