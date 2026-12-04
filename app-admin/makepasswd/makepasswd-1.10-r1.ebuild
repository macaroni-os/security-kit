# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7

DESCRIPTION="Random password generator"
HOMEPAGE="https://packages.debian.org/stable/admin/makepasswd"
SRC_URI="http://ftp.debian.org/debian/pool/main/m/makepasswd/makepasswd_1.10.orig.tar.gz -> makepasswd_1.10.orig.tar.gz"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="*"
DOCS=(
	README
	CHANGES
)
RDEPEND="dev-lang/perl
"
src_install() {
	dobin makepasswd
	doman makepasswd.1
	einstalldocs


# vim: filetype=ebuild
