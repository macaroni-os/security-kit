# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
PYTHON_COMPAT=( python3+ )
CONFIG_CHECK="~AUDIT"
inherit autotools toolchain-funcs python-single-r1 linux-info systemd usr-ldscript

DESCRIPTION="Userspace utilities for storing and processing auditing records"
HOMEPAGE="https://people.redhat.com/sgrubb/audit/"
SRC_URI="https://api.github.com/repos/linux-audit/audit-userspace/tarball/v4.2.2 -> audit-4.2.2-6926b5a.tar.gz"
LICENSE="GPL-2+ LGPL-2.1+"
SLOT="0"
KEYWORDS="*"
IUSE="gssapi ldap python static-libs systemd"
REQUIRED_USE="python? ( ${PYTHON_REQUIRED_USE} )"
BDEPEND="python? ( dev-lang/swig )
	
"
RDEPEND="gssapi? ( virtual/krb5 )
	ldap? ( net-nds/openldap )
	python? ( ${PYTHON_DEPS} )
	sys-libs/libcap-ng
	
"
DEPEND="${RDEPEND}
	>=sys-kernel/linux-headers-2.6.34
	
"

post_src_unpack() {
	mv linux-audit-audit-userspace-* ${S}
}


src_prepare() {
	# audisp-remote is moved to /usr/sbin in src_install
	sed -i \
	  -e "s,/sbin/audisp-remote,/usr/sbin/audisp-remote," \
	  audisp/plugins/remote/au-remote.conf || die
	# Disable installing sample rules so they can be installed as docs.
	echo -e '%:\n\t:' | tee rules/Makefile.{am,in} >/dev/null || die
	default
	eautoreconf
}
src_configure() {
	tc-export_build_env BUILD_{CC,CPP}
	local -x CC_FOR_BUILD="${BUILD_CC}"
	local -x CPP_FOR_BUILD="${BUILD_CPP}"
	# explicit: linux-info shadows the python-single-r1 pkg_setup
	python_setup
	local -a myeconfargs=(
	  --sbindir=/sbin
	  $(use_enable gssapi gssapi-krb5)
	  $(use_enable ldap zos-remote)
	  $(use_enable static-libs static)
	  --without-golang
	  $(use_with python python3)
	)
	econf "${myeconfargs[@]}"
}
src_install() {
	emake DESTDIR="${D}" initdir="$(systemd_get_systemunitdir)" install
	if use python ; then
	  python_setup
	  python_optimize
	fi
	# Things like shadow use this so we need to be in /
	gen_usr_ldscript -a audit auparse
	dodoc AUTHORS ChangeLog README* THANKS
	docinto contrib
	dodoc contrib/avc_snap
	docinto contrib/plugin
	dodoc contrib/plugin/*
	docinto rules
	dodoc rules/*rules
	newinitd "${FILESDIR}"/auditd-init.d-2.4.3 auditd
	newconfd "${FILESDIR}"/auditd-conf.d-2.1.3 auditd
	if [ -f "${ED}"/sbin/audisp-remote ] ; then
	  dodir /usr/sbin
	  mv "${ED}"/{sbin,usr/sbin}/audisp-remote || die
	fi
	insinto /etc/audit
	newins "${FILESDIR}"/audit.rules-2.1.3 audit.rules
	doins "${FILESDIR}"/audit.rules.stop*
	# audit logs go here
	keepdir /var/log/audit
	find "${ED}" -type f -name '*.la' -delete || die
	lockdown_perms "${ED}"
	use systemd || rm -rf "${ED}"/lib/systemd
}
pkg_postinst() {
	lockdown_perms "${EROOT}"
}
lockdown_perms() {
	# Upstream wants these to have restrictive perms.
	# Should not || die as not all paths may exist.
	local basedir="${1}"
	chmod 0750 "${basedir}"/sbin/au{ditctl,ditd,report,search,trace} 2>/dev/null
	chmod 0750 "${basedir}"/var/log/audit 2>/dev/null
	chmod 0640 "${basedir}"/etc/audit/{auditd.conf,audit*.rules*} 2>/dev/null
}



# vim: filetype=ebuild
