# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit meson fcaps

DESCRIPTION="Linux-PAM (Pluggable Authentication Modules)"
HOMEPAGE="https://github.com/linux-pam/linux-pam"
SRC_URI="https://github.com/linux-pam/linux-pam/releases/download/v1.7.4/Linux-PAM-1.7.4.tar.xz -> pam-1.7.4.tar.xz"
LICENSE="|| ( BSD GPL-2 )"
SLOT="0"
KEYWORDS="*"
IUSE="audit debug minimal mktemp nis nls +nullok pam_krb5 pam_radius pam_ssh passwdqc +pie +cracklib securetty selinux +sha512"
BDEPEND="app-arch/xz-utils
	app-text/docbook-xsl-ns-stylesheets
	dev-libs/libxslt
	sys-devel/flex
	virtual/pkgconfig
	|| ( sys-devel/bison dev-util/byacc )
	nls? ( sys-devel/gettext )
	
"
RDEPEND="audit? ( sys-process/audit )
	nis? ( net-libs/libnsl net-libs/libtirpc )
	nls? ( virtual/libintl )
	selinux? ( sys-libs/libselinux )
	cracklib? ( dev-libs/libpwquality )
	sys-libs/libxcrypt
	>=app-admin/macaronictl-0.12.0
	!sys-auth/openpam
	!sys-auth/pam_userdb
	
"
DEPEND="${RDEPEND}
"
PDEPEND="cracklib? ( sys-auth/pam_pwquality )
	mktemp? ( sys-auth/pam_mktemp )
	pam_krb5? ( sys-auth/pam_krb5 )
	pam_radius? ( sys-auth/pam_radius )
	passwdqc? ( sys-auth/pam_passwdqc )
	
"
S="${WORKDIR}/Linux-PAM-1.7.4"
src_configure() {
	# docbook5 validation and the index browser are not packaged in the
	# tree; the XSL NS stylesheets still generate the man pages.
	cat > "${T}/meson.native.ini" <<-EOF
	[binaries]
	xmlcatalog='true'
	xmllint='true'
	elinks='true'
	w3m='true'
	EOF

	local emesonargs=(
		--native-file "${T}/meson.native.ini"
		-Daudit=$(usex audit enabled disabled)
		-Dnis=$(usex nis enabled disabled)
		-Di18n=$(usex nls enabled disabled)
		-Dselinux=$(usex selinux enabled disabled)
		-Dpam-debug=$(usex debug true false)
		-Db_pie=$(usex pie true false)
		-Ddocs=enabled
		-Disadir='.'
		-Dxml-catalog=/etc/xml/catalog
		-Dsbindir=/sbin
		-Dsecuredir=/$(get_libdir)/security
		-Ddocdir=/usr/share/doc/pam-1.7.4
		-Dhtmldir=/usr/share/doc/pam-1.7.4/html
		-Dpdfdir=/usr/share/doc/pam-1.7.4/pdf
		-Dvendordir=/usr/share/pam
		-Dpam_unix=enabled
		-Dpam_lastlog=enabled
		-Deconf=disabled
		-Dpam_userdb=disabled
		-Dexamples=false
	)
	meson_src_configure
}

src_install() {
	meson_src_install
	# pam_faillock tallies in RUNSTATEDIR/faillock (/run/faillock).
	insinto /usr/lib/tmpfiles.d
	printf 'd /run/faillock 0755 root root\n' > "${T}/sys-libs-pam.conf"
	doins "${T}/sys-libs-pam.conf"
}

pkg_postinst() {
	ewarn "Some software with pre-loaded PAM libraries might experience"
	ewarn "warnings or failures related to missing symbols and/or versions"
	ewarn "after any update. While unfortunate this is a limit of the"
	ewarn "implementation of PAM and the software, and it requires you to"
	ewarn "restart the software manually after the update."
	ewarn ""
	ewarn "You can get a list of such software running a command like"
	ewarn "  lsof / | egrep -i 'del.*libpam\\.so'"
	ewarn ""
	ewarn "Alternatively, simply reboot your system."

	# The pam_unix module needs to check the password of the user which
	# requires read access to /etc/shadow only.
	fcaps cap_dac_override sbin/unix_chkpwd

	local pam_use=""
	local flag
	for flag in debug minimal mktemp nullok pam_krb5 pam_radius pam_ssh passwdqc securetty selinux sha512 ; do
		if use "${flag}" ; then
			pam_use+="${flag},"
		else
			pam_use+="-${flag},"
		fi
	done
	# cracklib is the deprecated pambase name for the pwquality check.
	if use cracklib ; then
		pam_use+="pwquality,"
	else
		pam_use+="-pwquality,"
	fi
	pam_use="${pam_use%,}"

	ebegin "Generating the PAM configuration files"
	"${EROOT}"/usr/bin/macaronictl pam apply --rootfs "${ROOT}" \
		--pam-templates-dir "${EROOT}"/usr/share/macaroni/pam/templates \
		--use "${pam_use}"
	eend $?
}


# vim: filetype=ebuild
