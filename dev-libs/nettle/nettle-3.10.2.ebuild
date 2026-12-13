# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools toolchain-funcs

DESCRIPTION="Low-level cryptographic library"
HOMEPAGE="http://www.lysator.liu.se/~nisse/nettle/"
SRC_URI="https://ftp.gnu.org/gnu/nettle/nettle-3.10.2.tar.gz -> nettle-3.10.2.tar.gz"
LICENSE="|| ( LGPL-3 LGPL-2.1 )"
SLOT="0/8-6"
KEYWORDS="*"
IUSE="+asm cpu_flags_arm_neon +gmp cpu_flags_x86_aes cpu_flags_x86_sha static-libs"
RDEPEND="gmp? ( dev-libs/gmp:0 )
	
"
DEPEND="${RDEPEND}
"
src_prepare() {
	default

	sed -e '/CFLAGS=/s: -ggdb3::' \
		-i configure.ac || die

	eautoreconf
}
src_configure() {
	local myeconfargs=(
		CC_FOR_BUILD="$(tc-getBUILD_CC)"
		$(tc-is-static-only && echo --disable-shared)
		$(use_enable asm assembler)
		$(use_enable gmp public-key)
		$(use_enable static-libs static)
		$(use_enable cpu_flags_x86_aes x86-aesni)
		$(use_enable cpu_flags_x86_sha x86-sha-ni)
		$(use_enable cpu_flags_arm_neon arm-neon)
		--disable-fat
		# --disable-openssl bug #427526
		--disable-openssl
		--libdir="${EPREFIX}"/usr/$(get_libdir)
	)
	ECONF_SOURCE="${S}" econf "${myeconfargs[@]}"
}


# vim: filetype=ebuild
