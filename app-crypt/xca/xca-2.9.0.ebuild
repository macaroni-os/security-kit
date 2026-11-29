# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit cmake xdg-utils

DESCRIPTION="A GUI to OpenSSL, RSA public keys, certificates, signing requests etc"
HOMEPAGE="https://hohnstaedt.de/xca/"
SRC_URI="https://github.com/chris2511/xca/releases/download/RELEASE.2.9.0/xca-2.9.0.tar.gz -> xca-2.9.0.tar.gz"
LICENSE="BSD"
SLOT="0"
KEYWORDS="*"
IUSE="doc"
BDEPEND="doc? ( dev-python/sphinx )
"
RDEPEND="dev-libs/openssl:=
	dev-qt/qtbase:6[gui,sql,sqlite]
	dev-qt/qttools:6[assistant]
	
"
DEPEND="${RDEPEND}
	dev-qt/qttools:6[linguist]
	
"
src_configure() {
	local mycmakeargs=(
		-DQTFIXEDVERSION=Qt6
	)
	# The sphinx docs are automagic upstream (find_program SPHINX) and
	# the in-app QtHelp manual is only generated when sphinx-build is
	# found, so pin the choice through the doc USE instead of host
	# state; strings ending in -NOTFOUND are false in cmake if().
	use doc || mycmakeargs+=( -DSPHINX=SPHINX-NOTFOUND )
	cmake_src_configure
}
src_install() {
	cmake_src_install
	# console mode is selected by argv[0] (lib/arguments.cpp:318)
	dosym xca /usr/bin/xca-console
}
pkg_postinst() {
	xdg_icon_cache_update
	xdg_desktop_database_update
	xdg_mimeinfo_database_update
}
pkg_postrm() {
	xdg_icon_cache_update
	xdg_desktop_database_update
	xdg_mimeinfo_database_update
}


# vim: filetype=ebuild
