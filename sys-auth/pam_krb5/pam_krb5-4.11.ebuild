# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools

DESCRIPTION="Kerberos V PAM Authentication Module"
HOMEPAGE="https://www.eyrie.org/~eagle/software/pam-krb5/"
SRC_URI="https://api.github.com/repos/rra/pam-krb5/tarball/refs/tags/upstream/4.11 -> pam_krb5-4.11-6d47741.tar.gz"
LICENSE="|| ( BSD-2 GPL-2 )"
SLOT="0"
KEYWORDS="*"
RDEPEND="sys-libs/pam
	virtual/krb5
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv rra-pam-krb5-* ${S}
}
src_configure() {
	econf --libdir=/$(get_libdir)
}
src_install() {
	emake DESTDIR="${D}" install
	dodoc NEWS README TODO
	rm "${D}/$(get_libdir)/security/pam_krb5.la" || die
}


# vim: filetype=ebuild
