# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
PYTHON_COMPAT=( python3+ )
inherit distutils-r1 autotools libtool

DESCRIPTION="Python bindings for the cracklib password checking library"
HOMEPAGE="https://github.com/cracklib/cracklib/"
SRC_URI="https://github.com/cracklib/cracklib/releases/download/v2.10.4/cracklib-2.10.4.tar.gz -> cracklib-2.10.4.tar.gz"
LICENSE="LGPL-2.1"
SLOT="0"
KEYWORDS="*"
PATCHES=(
	"${FILESDIR}/cracklib-python-localedir.patch"
)
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
RDEPEND="${PYTHON_DEPS}
	~sys-libs/cracklib-2.10.4
	
"
DEPEND="${RDEPEND}
"
S="${WORKDIR}/cracklib-2.10.4"
src_prepare() {
	default
	elibtoolize
}

src_configure() {
	# Configure the top-level project once: this generates config.h,
	# python/setup.py and the build directories. The extension is
	# built by distutils, not by automake (--without-python).
	local myeconfargs=(
		--with-default-dict='/usr/lib/cracklib_dict'
		--without-python
	)
	ECONF_SOURCE="${S}" econf "${myeconfargs[@]}"
}

src_compile() {
	# Build the bundled libcrack locally: python/setup.py links the
	# extension against lib/libcrack.la. The installed library from
	# sys-libs/cracklib is what the module loads at runtime.
	emake -C lib
	pushd python > /dev/null || die
	distutils-r1_src_compile
	popd > /dev/null || die
}

src_install() {
	# Install only the Python module: the library, binaries,
	# headers and word lists belong to sys-libs/cracklib.
	pushd python > /dev/null || die
	distutils-r1_src_install
	popd > /dev/null || die
}


# vim: filetype=ebuild
