# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit libtool usr-ldscript

DESCRIPTION="Password Checking Library"
HOMEPAGE="https://github.com/cracklib/cracklib/"
SRC_URI="
https://github.com/cracklib/cracklib/releases/download/v2.10.4/cracklib-2.10.4.tar.gz -> cracklib-2.10.4.tar.gz
https://github.com/cracklib/cracklib/releases/download/v2.10.4/cracklib-words-2.10.4.gz -> cracklib-words-2.10.4.gz"
LICENSE="LGPL-2.1"
SLOT="0"
KEYWORDS="*"
IUSE="nls python static-libs zlib"
BDEPEND="nls? ( sys-devel/gettext )
	
"
RDEPEND="zlib? ( sys-libs/zlib:= )
	
"
DEPEND="${RDEPEND}
	nls? ( virtual/libintl )
	
"
PDEPEND="python? ( sys-libs/cracklib-python )
	
"
src_prepare() {
	default
	elibtoolize
}

src_configure() {
	local myeconfargs=(
		--with-default-dict='/usr/lib/cracklib_dict'
		# The Python module is built by distutils, not by automake.
		--without-python
		$(use_enable nls)
		$(use_enable static-libs static)
	)
	export ac_cv_header_zlib_h=$(usex zlib)
	export ac_cv_search_gzopen=$(usex zlib -lz no)
	ECONF_SOURCE="${S}" econf "${myeconfargs[@]}"
}

src_compile() {
	default
	# Drop the few word-list entries longer than 40 characters.
	sed -i -e '/^.\{40\}./d' "${WORKDIR}/cracklib-words-2.10.4" || die
}

src_install() {
	default
	gen_usr_ldscript -a crack
	einstalldocs
	find "${ED}" -type f -name "*.la" -delete || die
	# Drop upstream's bundled word lists: the dictionary is packed
	# from /usr/share/dict (cracklib-small + cracklib-words) into
	# /usr/lib/cracklib_dict by pkg_postinst below.
	rm -r "${ED}"/usr/share/cracklib || die

	insinto /usr/share/dict
	doins dicts/cracklib-small
	newins "${WORKDIR}/cracklib-words-2.10.4" cracklib-words
}

pkg_postinst() {
	ebegin "Regenerating cracklib dictionary"
	"${EROOT}"/usr/sbin/cracklib-format "${EROOT}"/usr/share/dict/* | "${EROOT}"/usr/sbin/cracklib-packer "${ROOT}"/usr/lib/cracklib_dict
	eend $?
}


# vim: filetype=ebuild
