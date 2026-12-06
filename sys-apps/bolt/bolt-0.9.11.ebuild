# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit meson systemd udev

DESCRIPTION="Userspace system daemon to enable security levels for Thunderbolt 3"
HOMEPAGE="https://gitlab.freedesktop.org/bolt/bolt"
SRC_URI="https://gitlab.freedesktop.org/bolt/bolt/-/archive/0.9.11/bolt-0.9.11.tar.bz2 -> bolt-0.9.11.tar.bz2"
LICENSE="LGPL-2.1"
SLOT="0"
KEYWORDS="*"
IUSE="doc systemd"
BDEPEND="doc? ( app-text/asciidoc )
	virtual/pkgconfig
	
"
RDEPEND="dev-libs/glib:2
	virtual/libudev
	virtual/udev
	sys-auth/polkit[introspection]
	systemd? ( sys-apps/systemd )
	
"
DEPEND="${RDEPEND}
"
src_configure() {
	local emesonargs=(
		-Dman=$(usex doc true false)
		--sysconfdir=/etc
		--localstatedir=/var
		--sharedstatedir=/var/lib
	)
	meson_src_configure
}
src_install() {
	meson_src_install
	if ! use systemd ; then
		# Upstream installs bolt.service whenever systemd.pc is found: drop it so that
		# exactly one init system is installed.
		rm -f "${ED}"/usr/lib/systemd/system/${PN}.service \
			"${ED}"/lib/systemd/system/${PN}.service || die
		newinitd "${FILESDIR}"/${PN}.openrc boltd
	fi
	keepdir /var/lib/boltd
}
pkg_postinst() {
	udev_reload
	elog "boltd requires a kernel with CONFIG_USB4 (CONFIG_THUNDERBOLT on kernels < 5.6) and CONFIG_HOTPLUG_PCI."
	elog "These options must be enabled in the kernel running boltd; the build host kernel is irrelevant."
}
pkg_postrm() {
	udev_reload
}


# vim: filetype=ebuild
