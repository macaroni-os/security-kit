# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
PYTHON_COMPAT=( python3+ )
inherit autotools ltprune pam python-single-r1

DESCRIPTION="Library for password quality checking and generating random passwords"
HOMEPAGE="https://github.com/libpwquality/libpwquality"
SRC_URI="https://api.github.com/repos/libpwquality/libpwquality/tarball/libpwquality-1.4.5 -> libpwquality-1.4.5-5490e96.tar.gz"
LICENSE="|| ( BSD GPL-2 )"
SLOT="0"
KEYWORDS="*"
IUSE="pam python static-libs"
REQUIRED_USE="python? ( ${PYTHON_REQUIRED_USE} )"
BDEPEND="sys-devel/gettext
	virtual/pkgconfig
	
"
RDEPEND="sys-libs/cracklib:=[static-libs(+)?]
	pam? ( sys-libs/pam )
	python? ( ${PYTHON_DEPS} )
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv libpwquality-libpwquality-* ${S}
}
pkg_setup() {
	use python && python-single-r1_pkg_setup
}
src_prepare() {
	default
	eautoreconf
}
src_configure() {
	local myeconfargs=(
		--libdir=/usr/$(get_libdir)
		$(use_enable pam)
		--with-securedir=$(getpam_mod_dir)
		$(use_enable python python-bindings)
		$(use_enable static-libs static)
	)
	if use python; then
		myeconfargs+=(
			--with-python-binary="${PYTHON}"
			--with-pythonsitedir="$(python_get_sitedir)"
		)
	fi
	econf "${myeconfargs[@]}"
}
src_install() {
	default
	prune_libtool_files --modules
}


# vim: filetype=ebuild
