# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit linux-mod

DESCRIPTION="Linux Kernel Runtime Guard"
HOMEPAGE="https://lkrg.org"
SRC_URI="https://api.github.com/repos/lkrg-org/lkrg/tarball/refs/tags/v1.0.1 -> lkrg-1.0.1-e18822f.tar.gz"
LICENSE="GPL-2"
SLOT="0"
KEYWORDS="*"

post_src_unpack() {
	mv lkrg-org-lkrg-* ${S}
}


MODULE_NAMES="lkrg(misc:${S}:${S})"

pkg_setup() {
	linux-mod_pkg_setup
	BUILD_PARAMS="P_KVER=${KV_FULL} P_KERNEL=${KERNEL_DIR}"
	BUILD_TARGETS="all"
}

pkg_preinst() {
	linux-mod_pkg_preinst
	doinitd "${S}/scripts/bootup/openrc/lkrg"
	insinto /etc/sysctl.d
	newins "${S}/scripts/bootup/lkrg.conf" 01-lkrg.conf
}

pkg_postinst() {
	linux-mod_pkg_postinst
	elog "It is recommended that before you setup LKRG to be started on bootup,"
	elog "you manually test loading the LKRG module into the kernel without making the setup permanent:"
	elog "    /etc/init.d/lkrg start"
	elog
	ewarn "In production environments there are strict requirements for secure"
	ewarn "loading and unloading LKRG module from the kernel. This requirements are already handled by the init script."
	ewarn "To take advantage of the init script consider adding lkrg to the boot runlevel:"
	ewarn "    rc-update add lkrg boot"
	einfo "LKRG requires the following options in the running kernel:"
	einfo "HAVE_KRETPROBES, KALLSYMS_ALL, KPROBES and JUMP_LABEL enabled,"
	einfo "MODULE_UNLOAD enabled, PREEMPT_RT disabled and STACKTRACE enabled."
	einfo "These options belong to the kernel that loads LKRG, not to the kernel used to build it."
}



# vim: filetype=ebuild
