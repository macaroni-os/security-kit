# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit toolchain-funcs

DESCRIPTION="The GNU Privacy Guard, a GPL OpenPGP implementation"
HOMEPAGE="https://gnupg.org/"
SRC_URI="https://gnupg.org/ftp/gcrypt/gnupg/gnupg-2.4.9.tar.bz2 -> gnupg-2.4.9.tar.bz2"
LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="*"
DOCS=(
	ChangeLog
	NEWS
	README
	THANKS
	TODO
	VERSION
	doc/FAQ
	doc/DETAILS
	doc/HACKING
	doc/TRANSLATE
	doc/OpenPGP
	doc/KEYSERVER
)
IUSE="bzip2 doc ldap nls readline selinux +smartcard ssl +tofu tpm tools usb user-socket wks-server"
# Commons depends
CDEPEND="dev-libs/libassuan
	dev-libs/libgcrypt
	dev-libs/libgpg-error
	dev-libs/libksba
	dev-libs/npth
	sys-libs/zlib
	bzip2? ( app-arch/bzip2 )
	ldap? ( net-nds/openldap:= )
	readline? ( sys-libs/readline:0= )
	smartcard? ( usb? ( virtual/libusb:1 ) )
	tofu? ( >=dev-db/sqlite-3.27 )
	tpm? ( >=app-crypt/tpm2-tss-2.4.0:= )
	ssl? ( >=net-libs/gnutls-3.2:0= )
	
"
BDEPEND="virtual/pkgconfig
	doc? ( sys-apps/texinfo )
	nls? ( sys-devel/gettext )
	
"
RDEPEND="${CDEPEND}
	app-crypt/pinentry
	nls? ( virtual/libintl )
	selinux? ( sec-policy/selinux-gpg )
	wks-server? ( virtual/mta )
	
"
DEPEND="${CDEPEND}
"
src_configure() {
	local myconf=(
		$(use_enable bzip2)
		$(use_enable nls)
		$(use_enable smartcard scdaemon)
		$(use_enable ssl gnutls)
		$(use_enable tofu)
		$(use_enable tofu keyboxd)
		$(use_enable tofu sqlite)
		$(usex tpm '--with-tss=intel' '--disable-tpm2d')
		$(use smartcard && use_enable usb ccid-driver || echo '--disable-ccid-driver')
		$(use_enable wks-server wks-tools)
		$(use_with ldap)
		$(use_with readline)

		# Hardcode the mailprog: autodetection at build time breaks
		# 'gpg-wks-client --send' when no MTA exists during the build.
		--with-mailprog=/usr/libexec/sendmail
		--disable-ntbtls
		--enable-gpgsm
		--enable-large-secmem

		CC_FOR_BUILD="$(tc-getBUILD_CC)"
		GPG_ERROR_CONFIG="/usr/bin/gpg-error-config"
		KSBA_CONFIG="/usr/bin/ksba-config"
		LIBASSUAN_CONFIG="/usr/bin/libassuan-config"
		LIBGCRYPT_CONFIG="/usr/bin/libgcrypt-config"
		NPTH_CONFIG="/usr/bin/npth-config"

		$("${S}/configure" --help | grep -o -- '--without-.*-prefix')
	)
	if use user-socket ; then
		myconf+=( --enable-run-gnupg-user-socket )
	fi
	# glib picks up clang's internal stdint.h without this
	if tc-is-clang ; then
		export gl_cv_absolute_stdint_h="/usr/include/stdint.h"
	fi
	econf "${myconf[@]}"
}
src_compile() {
	default
	if use doc ; then
		emake -C doc html
	fi
}
src_install() {
	default
	if use tools ; then
		dobin tools/convert-from-106 tools/gpg-check-pattern
		dobin tools/gpgconf tools/gpgsplit tools/lspgpot
		dobin tools/mail-signed-keys tools/make-dns-cert
	fi
	dosym gpg /usr/bin/gpg2
	dosym gpgv /usr/bin/gpgv2
	echo ".so man1/gpg.1" > "${ED}/usr/share/man/man1/gpg2.1" || die
	echo ".so man1/gpgv.1" > "${ED}/usr/share/man/man1/gpgv2.1" || die
	dodir /etc/env.d
	echo "CONFIG_PROTECT=/usr/share/gnupg/qualified.txt" >> "${ED}/etc/env.d/30gnupg" || die
	if use doc ; then
		dodoc doc/gnupg.html/* doc/*.png
	fi
}


# vim: filetype=ebuild
