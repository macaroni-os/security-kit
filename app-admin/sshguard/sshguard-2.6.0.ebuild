# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit systemd

DESCRIPTION="protects hosts from brute-force attacks against ssh"
HOMEPAGE="https://www.sshguard.net/"
SRC_URI="https://downloads.sourceforge.net/sshguard/sshguard-2.6.0.tar.gz -> sshguard-2.6.0.tar.gz"
LICENSE="BSD"
SLOT="0"
KEYWORDS="*"
DOCS=(
	CHANGELOG.rst
	CONTRIBUTING.rst
	README.rst
	examples/net.sshguard.plist
	examples/whitelistfile.example
)
IUSE="systemd"
RDEPEND="virtual/logger
"
DEPEND="sys-devel/flex ${RDEPEND}
"
src_prepare() {
	default
	# Upstream points the backend examples at /usr/local/libexec while
	# the ebuild installs the backends in /usr/libexec.
	sed -i "s|/usr/local/libexec/|/usr/libexec/|g" examples/sshguard.conf.sample || die
}

src_install() {
	default

	if use systemd ; then
		systemd_dounit "${FILESDIR}/sshguard.service"
	else
		newinitd "${FILESDIR}/sshguard.initd-r2" sshguard
	fi

	newconfd "${FILESDIR}/sshguard.confd" sshguard

	insinto /etc
	newins examples/sshguard.conf.sample sshguard.conf
}


# vim: filetype=ebuild
