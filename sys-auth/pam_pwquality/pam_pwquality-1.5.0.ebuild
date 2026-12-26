# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools pam

DESCRIPTION="PAM module for password quality checking"
HOMEPAGE="https://github.com/libpwquality/libpwquality"
SRC_URI="https://api.github.com/repos/libpwquality/libpwquality/tarball/libpwquality-1.5.0 -> pam_pwquality-1.5.0-f4ba75e.tar.gz"
LICENSE="|| ( BSD GPL-2 )"
SLOT="0"
KEYWORDS="*"
BDEPEND="sys-devel/gettext
	virtual/pkgconfig
	
"
RDEPEND="dev-libs/libpwquality
	sys-libs/pam
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv libpwquality-libpwquality-* ${S}
}
src_prepare() {
	default
	eautoreconf
}
src_configure() {
	econf \
		--libdir=/usr/$(get_libdir) \
		--enable-pam \
		--with-securedir=$(getpam_mod_dir) \
		--disable-python-bindings \
		--disable-static
}
src_install() {
	dopammod src/.libs/pam_pwquality.so
	doman doc/man/pam_pwquality.8
}


# vim: filetype=ebuild
