# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit toolchain-funcs

DESCRIPTION="Console utility and library for computing and verifying file hash sums"
HOMEPAGE="https://rhash.sourceforge.net/"
SRC_URI="https://api.github.com/repos/rhash/RHash/tarball/refs/tags/v1.4.6 -> rhash-1.4.6-6562de3.tar.gz"
LICENSE="0BSD"
SLOT="0"
KEYWORDS="*"
IUSE="debug nls ssl static-libs"
BDEPEND="nls? ( sys-devel/gettext )
	
"
RDEPEND="ssl? ( dev-libs/openssl:0= )
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv rhash-RHash-* ${S}
}


src_configure() {
	local myconf=(
	  --target="${CHOST}"
	  --cc="$(tc-getCC)"
	  --ar="$(tc-getAR)"
	  --extra-cflags="${CFLAGS}"
	  --extra-ldflags="${LDFLAGS}"
	  --prefix=/usr
	  --libdir=/usr/$(get_libdir)
	  --sysconfdir=/etc
	  --disable-openssl-runtime
	  --disable-static
	  --enable-lib-shared
	  $(use_enable debug)
	  $(use_enable nls gettext)
	  $(use_enable ssl openssl)
	  $(use_enable static-libs lib-static)
	)
	./configure "${myconf[@]}" || die "configure failed"
}

src_install() {
	# -j1 needed due to race condition.
	emake DESTDIR="${D}" -j1 \
	  install{,-lib-headers,-pkg-config} \
	  $(use nls && echo install-gmo) \
	  install-lib-so-link
}



# vim: filetype=ebuild
