# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools udev user systemd

DESCRIPTION="An open-source TCG Software Stack (TSS) v1.1 implementation"
HOMEPAGE="http://trousers.sf.net"
SRC_URI="https://sourceforge.net/projects/trousers/files/trousers/0.3.15/trousers-0.3.15.tar.gz/download -> trousers-0.3.15.tar.gz"
LICENSE="CPL-1.0 GPL-2"
SLOT="0"
KEYWORDS="*"
PATCHES=(
	"${FILESDIR}/trousers-0.3.13-nouseradd.patch"
	"${FILESDIR}/trousers-0.3.14-Makefile.am-Mark-tddl.a-nodist.patch"
)
DOCS=(
	AUTHORS
	ChangeLog
	NICETOHAVES
	README
	TODO
)
IUSE="doc systemd"
BDEPEND="virtual/pkgconfig
"
RDEPEND="dev-libs/glib:2
	dev-libs/openssl:0=
	
"
DEPEND="${RDEPEND}
"
pkg_setup() {
	enewgroup tss 59
	enewuser tss 59 -1 /dev/null tss
}

src_prepare() {
	default
	eautoreconf
}

src_configure() {
	econf --with-gui=openssl
}

src_install() {
	default
	find "${ED}" -name '*.la' -delete || die

	keepdir /var/lib/tpm
	fowners tss:tss /var/lib/tpm
	use doc && dodoc doc/*

	if use systemd ; then
		systemd_dounit "${FILESDIR}"/tcsd.service
	else
		newinitd "${FILESDIR}"/tcsd.initd tcsd
	fi
	newconfd "${FILESDIR}"/tcsd.confd tcsd
	udev_dorules "${FILESDIR}"/61-trousers.rules
}

pkg_postinst() {
	einfo "tcsd requires a kernel built with CONFIG_TCG_TPM (and a TPM device node); the build host kernel is irrelevant."
	elog "If you have problems starting tcsd, please check permissions and"
	elog "ownership on /dev/tpm* and /var/lib/tpm/system.data"
}


# vim: filetype=ebuild
