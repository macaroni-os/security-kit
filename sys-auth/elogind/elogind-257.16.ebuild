# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
PYTHON_COMPAT=( python3+ )
inherit meson pam udev python-any-r1 xdg-utils

DESCRIPTION="The systemd project's logind, extracted to a standalone package"
HOMEPAGE="https://github.com/elogind/elogind"
SRC_URI="https://api.github.com/repos/elogind/elogind/tarball/refs/tags/v257.16 -> elogind-257.16-1b62c6d.tar.gz"
LICENSE="GPL-2.0"
SLOT="0"
KEYWORDS="*"
PATCHES=(
	"${FILESDIR}/elogind-257.16-nodocs.patch"
)
IUSE="+acl audit cgroup-hybrid debug doc +efi +pam +policykit +varlink
nss userdb static-libs
"
REQUIRED_USE="userdb? ( varlink )
nss? ( userdb )
"
BDEPEND="app-text/docbook-xml-dtd:4.2
	app-text/docbook-xml-dtd:4.5
	app-text/docbook-xsl-stylesheets
	dev-util/gperf
	dev-util/intltool
	virtual/pkgconfig
	
"
RDEPEND="audit? ( sys-process/audit )
	sys-apps/util-linux
	sys-libs/libcap
	virtual/libudev:=
	acl? ( sys-apps/acl )
	pam? ( sys-libs/pam )
	!sys-apps/systemd
	
"
DEPEND="${RDEPEND}
"
PDEPEND="sys-apps/dbus
	policykit? ( sys-auth/polkit )
	
"

post_src_unpack() {
	mv elogind-elogind-* ${S}
}
src_prepare() {
	default
	xdg_environment_reset

	sed -e "s/#RemoveIPC=yes/RemoveIPC=no/" \
		-i src/login/logind.conf.in || die

}
src_configure() {
	if use cgroup-hybrid; then
		cgroupmode="hybrid"
	else
		cgroupmode="unified"
	fi

	python_setup

	EMESON_BUILDTYPE="$(usex debug debug release)"

	local emesonargs=(
		-Ddocdir="/usr/share/doc/elogind-257.16"
		-Dhtmldir="/usr/share/doc/elogind-257.16/html"
		-Dudevrulesdir="$(get_udevdir)"/rules.d
		--libexecdir="lib/elogind"
		--localstatedir=/var
		-Dbashcompletiondir="/usr/share/bash-completion/completions"
		-Dman=auto
		-Dsmack=true
		-Dpolkit=$(usex policykit enabled disabled)
		-Dvarlink=$(usex varlink true false)
		-Duserdb=$(usex userdb true false)
		-Dnss-elogind=$(usex nss true false)
		-Defi=$(usex efi true false)
		-Dstatic-libelogind=$(usex static-libs pic false)
		-Dcgroup-controller=openrc
		-Ddefault-hierarchy=${cgroupmode}
		-Ddefault-kill-user-processes=false
		-Dacl=$(usex acl enabled disabled)
		-Daudit=$(usex audit enabled disabled)
		-Dhtml=$(usex doc auto disabled)
		-Dpam=$(usex pam enabled disabled)
		-Dpamlibdir="$(getpam_mod_dir)"
		-Dselinux=disabled
		-Dtests=false
		-Dutmp=true
		-Dmode=release
		-Dhalt-path="/sbin/halt"
		-Dkexec-path="/usr/sbin/kexec"
		-Dnologin-path="/sbin/nologin"
		-Dpoweroff-path="/sbin/poweroff"
		-Dreboot-path="/sbin/reboot"
	)

	meson_src_configure
}
src_install() {
	meson_src_install
	keepdir /var/lib/elogind
	newinitd "${FILESDIR}"/elogind.init-r1 elogind
	newconfd "${FILESDIR}"/elogind.conf elogind
	if use userdb; then
		newinitd "${FILESDIR}"/elogind-userdbd.init \
			elogind-userdbd
	fi
}
pkg_postinst() {
	udev_reload
	local file files
	# find custom hooks excluding known (nvidia-drivers, sys-power/tlp)
	if [[ -d "${EROOT}"/$(get_libdir)/elogind/system-sleep ]]; then
		readarray -t files < <(find "${EROOT}"/$(get_libdir)/elogind/system-sleep/ \
			-type f \( -not -iname ".keep_dir" -a \
				-not -iname "nvidia" -a \
				-not -iname "49-tlp-sleep" \) || die)
	fi
	if [[ ${#files[@]} -gt 0 ]]; then
		ewarn "*** Custom hooks in obsolete path detected ***"
		for file in "${files[@]}"; do
			ewarn "    ${file}"
		done
		ewarn "Move these custom hooks to ${EROOT}/etc/elogind/system-sleep/ instead."
	fi
}
pkg_postrm() {
	udev_reload
}


# vim: filetype=ebuild
