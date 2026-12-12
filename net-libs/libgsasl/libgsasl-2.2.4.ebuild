# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools

DESCRIPTION="The GNU SASL library"
HOMEPAGE="https://www.gnu.org/software/gsasl/"
SRC_URI="https://ftp.gnu.org/gnu/gsasl/gsasl-2.2.4.tar.gz -> gsasl-2.2.4.tar.gz"
LICENSE="GPL-3 LGPL-2.1+"
SLOT="0"
KEYWORDS="*"
IUSE="gcrypt idn kerberos nls ntlm static-libs"
BDEPEND="nls? ( sys-devel/gettext )
	
"
RDEPEND="gcrypt? ( dev-libs/libgcrypt:0 )
	idn? ( net-dns/libidn )
	kerberos? ( virtual/krb5 )
	ntlm? ( net-libs/libntlm )
	!net-misc/gsasl
	
"
DEPEND="${RDEPEND}
"
S="${WORKDIR}/gsasl-2.2.4"
src_configure() {
	local krb5_impl="--with-gssapi-impl=no"
	if use kerberos; then
		if has_version app-crypt/mit-krb5; then
			krb5_impl="--with-gssapi-impl=mit"
		else
			krb5_impl="--with-gssapi-impl=heimdal"
		fi
	fi
	local myeconfargs=(
		# 2.2.4 enables non-fatal compiler warnings by default; these two
		# are the upstream-documented opt-outs (also used by Gentoo).
		--disable-gcc-warnings
		--disable-valgrind-tests
		$(use_enable kerberos gssapi)
		$(use_enable kerberos gs2)
		${krb5_impl}
		$(use_with gcrypt libgcrypt)
		$(use_with idn stringprep)
		$(use_enable nls)
		$(use_enable ntlm)
		$(use_enable static-libs static)
	)
	econf "${myeconfargs[@]}"
}
src_install() {
	default
	if ! use static-libs; then
		find "${ED}" -name '*.la' -delete || die
	fi
}


# vim: filetype=ebuild
