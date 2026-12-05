# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit toolchain-funcs

DESCRIPTION="X.509 and CMS (PKCS#7) library"
HOMEPAGE="https://www.gnupg.org/related_software/libksba"
SRC_URI="https://gnupg.org/ftp/gcrypt/libksba/libksba-1.9.1.tar.bz2 -> libksba-1.9.1.tar.bz2"
LICENSE="LGPL-3+ GPL-2+ GPL-3"
SLOT="0"
KEYWORDS="*"
BDEPEND="sys-devel/bison
	
"
RDEPEND="dev-libs/libgpg-error
	
"
DEPEND="${RDEPEND}
"
src_configure() {
	export CC_FOR_BUILD="$(tc-getBUILD_CC)"

	local myeconfargs=(
		--disable-static

		GPG_ERROR_CONFIG="/usr/bin/gpg-error-config"
		LIBGCRYPT_CONFIG="/usr/bin/libgcrypt-config"
	)

	econf "${myeconfargs[@]}"
}
src_install() {
	default

	# People need to use ksba-config for --cflags and --libs
	find "${ED}" -type f -name '*.la' -delete || die
}


# vim: filetype=ebuild
