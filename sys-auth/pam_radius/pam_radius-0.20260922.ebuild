# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit pam

DESCRIPTION="PAM module for RADIUS authentication"
HOMEPAGE="https://github.com/FreeRADIUS/pam_radius"
SRC_URI="https://github.com/FreeRADIUS/pam_radius/archive/36cf87d0d35f6e943b7038b196a768ce2d39eb7b.tar.gz -> pam_radius-0.20260922.tar.gz"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="*"
RDEPEND="sys-libs/pam
	
"
DEPEND="${RDEPEND}
"
S="${WORKDIR}/pam_radius-36cf87d0d35f6e943b7038b196a768ce2d39eb7b"
src_configure() {
	econf --disable-developer
}
src_install() {
	dopammod pam_radius_auth.so
	# The file contains the RADIUS shared secrets: root only.
	insopts -m0600
	insinto /etc
	doins pam_radius_auth.conf
	dodoc README.md INSTALL USAGE Changelog
}


# vim: filetype=ebuild
