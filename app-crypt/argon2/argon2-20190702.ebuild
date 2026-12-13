# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit toolchain-funcs

DESCRIPTION="Password hashing software that won the Password Hashing Competition (PHC)"
HOMEPAGE="https://github.com/P-H-C/phc-winner-argon2"
SRC_URI="https://api.github.com/repos/P-H-C/phc-winner-argon2/tarball/20190702 -> argon2-20190702-62358ba.tar.gz"
LICENSE="|| ( Apache-2.0 CC0-1.0 )"
SLOT="0"
KEYWORDS="*"
DOCS=(
	argon2-specs.pdf
	CHANGELOG.md
	README.md
)
IUSE="static-libs"

post_src_unpack() {
	mv P-H-C-phc-winner-argon2-* ${S}
}
src_prepare() {
	default
	if ! use static-libs; then
		sed -i -e 's/LIBRARIES = \$(LIB_SH) \$(LIB_ST)/LIBRARIES = \$(LIB_SH)/' Makefile || die "sed failed!"
	fi
	sed -i -e 's/-O3 //' -e 's/-g //' -e "s/-march=\$(OPTTARGET) /${CFLAGS} /" -e 's/CFLAGS += -march=\$(OPTTARGET)//' Makefile || die "sed failed!"

	tc-export CC
}
src_compile() {
	# Makefile LIBRARY_REL defaults to lib/x86_64-linux-gnu on Linux-x86_64
	# and ARGON2_VERSION to ZERO; both feed the generated libargon2.pc.
	emake ARGON2_VERSION="20190702" LIBRARY_REL="$(get_libdir)"
}
src_install() {
	emake DESTDIR="${ED}" ARGON2_VERSION="20190702" LIBRARY_REL="$(get_libdir)" install
	einstalldocs
	doman man/argon2.1
}


# vim: filetype=ebuild
