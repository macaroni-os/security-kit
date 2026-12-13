# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit meson systemd user

DESCRIPTION="Realtime Policy and Watchdog Daemon"
HOMEPAGE="https://gitlab.freedesktop.org/pipewire/rtkit"
SRC_URI="https://gitlab.freedesktop.org/pipewire/rtkit/-/archive/v0.14/rtkit-v0.14.tar.bz2 -> rtkit-0.14.tar.bz2"
LICENSE="GPL-3 MIT"
SLOT="0"
KEYWORDS="*"
IUSE="systemd"
BDEPEND="app-editors/vim-core
	
"
RDEPEND="sys-apps/dbus
	sys-auth/polkit
	sys-libs/libcap
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv rtkit-* ${S}
}


pkg_setup() {
	enewgroup rtkit 133
	enewuser rtkit 133 -1 /dev/null rtkit
}
src_configure() {
	local emesonargs=(
	  # sd_notify only (rtkit-daemon.c:1690); no package in the tree
	  # ships libsystemd.pc, so +systemd takes it when pkg-config finds
	  # it instead of forcing it
	  -Dlibsystemd="$(usex systemd auto disabled)"
	  -Dinstalled_tests=false
	  -Dsystemd_systemunitdir="$(systemd_get_systemunitdir)"
	)
	meson_src_configure
}
src_install() {
	meson_src_install
	if use systemd ; then
	  # systemd only reads /usr/lib/sysusers.d; meson takes the dir from
	  # systemd.pc when installed and falls back to libdir (=/usr/lib64,
	  # never read by systemd) otherwise; install at the vendor path
	  insinto /usr/lib/sysusers.d
	  newins rtkit.sysusers rtkit.conf
	  find "${ED}" -path '*/sysusers.d/rtkit.conf' ! -path "${ED}/usr/lib/sysusers.d/*" -delete || die
	else
	  # meson installs both unconditionally and upstream ships no init
	  # script; without the USE the daemon is still D-Bus activated
	  find "${ED}" -name 'rtkit-daemon.service' -delete || die
	  find "${ED}" -path '*/sysusers.d/rtkit.conf' -delete || die
	fi
}



# vim: filetype=ebuild
