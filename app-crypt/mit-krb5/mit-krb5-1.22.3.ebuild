# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
PYTHON_COMPAT=( python3+ )
inherit autotools python-any-r1 systemd toolchain-funcs

DESCRIPTION="MIT Kerberos V"
HOMEPAGE="https://web.mit.edu/kerberos/www/"
SRC_URI="https://web.mit.edu/kerberos/dist/krb5/1.22/krb5-1.22.3.tar.gz -> krb5-1.22.3.tar.gz"
LICENSE="openafs-krb5-a BSD MIT OPENLDAP BSD-2 HPND BSD-4 ISC RSA CC-BY-SA-3.0 || ( BSD-2 GPL-2+ )"
SLOT="0"
KEYWORDS="*"
PATCHES=(
	"${FILESDIR}/mit-krb5-1.12_warn_cflags.patch"
	"${FILESDIR}/mit-krb5_dont_create_rundir.patch"
	"${FILESDIR}/mit-krb5-1.18.2-krb5-config.patch"
)
IUSE="cpu_flags_x86_aes doc +keyutils lmdb nls openldap +pkinit selinux +threads systemd xinetd"
BDEPEND="${PYTHON_DEPS}
	virtual/yacc
	cpu_flags_x86_aes? (
	  amd64? ( dev-lang/yasm )
	  x86? ( dev-lang/yasm )
	)
	
"
RDEPEND="sys-fs/e2fsprogs
	|| ( dev-libs/libverto[libev] dev-libs/libverto[libevent] )
	keyutils? ( sys-apps/keyutils:= )
	lmdb? ( dev-db/lmdb:= )
	nls? ( sys-devel/gettext )
	openldap? ( net-nds/openldap:= )
	pkinit? ( dev-libs/openssl:0= )
	selinux? ( sec-policy/selinux-kerberos )
	xinetd? ( sys-apps/xinetd )
	
"
DEPEND="${RDEPEND}
"
S="${WORKDIR}/krb5-1.22.3/src"
src_prepare() {
	default

	# Make sure we always use the system copies.
	rm -rf util/{et,ss,verto}
	sed -i 's:^[[:space:]]*util/verto$::' configure.ac || die

	eautoreconf
}
src_configure() {
	ECONF_SOURCE="${S}" \
	AR="$(tc-getAR)" \
	WARN_CFLAGS="set" \
	econf \
		$(use_with openldap ldap) \
		$(use_enable nls) \
		$(use_enable pkinit) \
		$(use_enable threads thread-support) \
		$(use_with lmdb) \
		$(use_with keyutils) \
		--without-hesiod \
		--enable-shared \
		--with-system-et \
		--with-system-ss \
		--enable-dns-for-realm \
		--enable-kdc-lookaside-cache \
		--with-system-verto \
		--disable-rpath
}
src_compile() {
	emake -j1
}
src_install() {
	emake \
		DESTDIR="${D}" \
		EXAMPLEDIR="/usr/share/doc/mit-krb5-1.22.3/examples" \
		install

	keepdir /var/lib/krb5kdc

	cd .. || die
	dodoc README

	if use doc ; then
		dodoc -r doc/html
		docinto pdf
		dodoc doc/pdf/*.pdf
	fi

	if use systemd ; then
		systemd_dounit "${FILESDIR}"/krb5kdc.service
		systemd_dounit "${FILESDIR}"/kadmind.service
		systemd_dounit "${FILESDIR}"/kpropd.service
	else
		newinitd "${FILESDIR}"/mit-krb5kdc.initd-r2 mit-krb5kdc
		newinitd "${FILESDIR}"/mit-krb5kadmind.initd-r2 mit-krb5kadmind
		newinitd "${FILESDIR}"/mit-krb5kpropd.initd-r2 mit-krb5kpropd
	fi
	newconfd "${FILESDIR}"/mit-krb5kadmind.confd mit-krb5kadmind
	newconfd "${FILESDIR}"/mit-krb5kdc.confd mit-krb5kdc
	newconfd "${FILESDIR}"/mit-krb5kpropd.confd mit-krb5kpropd

	insinto /etc
	newins "${ED}/usr/share/doc/mit-krb5-1.22.3/examples/krb5.conf" krb5.conf.example
	insinto /var/lib/krb5kdc
	newins "${ED}/usr/share/doc/mit-krb5-1.22.3/examples/kdc.conf" kdc.conf.example

	if use openldap ; then
		insinto /etc/openldap/schema
		doins "${S}/plugins/kdb/ldap/libkdb_ldap/kerberos.schema"
	fi

	if use xinetd ; then
		insinto /etc/xinetd.d
		newins "${FILESDIR}/kpropd.xinetd" kpropd
	fi
}


# vim: filetype=ebuild
