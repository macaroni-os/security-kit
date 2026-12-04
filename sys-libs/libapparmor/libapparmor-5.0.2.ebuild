# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
PYTHON_COMPAT=( python3+ )
DISTUTILS_OPTIONAL=1
GENTOO_DEPEND_ON_PERL="no"
inherit autotools distutils-r1 perl-functions

DESCRIPTION="Library to support AppArmor userspace utilities"
HOMEPAGE="https://gitlab.com/apparmor/apparmor"
SRC_URI="https://gitlab.com/apparmor/apparmor/-/archive/v5.0.2/apparmor-v5.0.2.tar.bz2 -> libapparmor-5.0.2.tar.bz2"
LICENSE="GPL-2 LGPL-2.1"
SLOT="0"
KEYWORDS="*"
IUSE="doc +perl +python"
REQUIRED_USE="${PYTHON_REQUIRED_USE}"
BDEPEND="sys-devel/autoconf-archive
	sys-devel/bison
	sys-devel/flex
	virtual/pkgconfig
	doc? ( dev-lang/perl )
	perl? ( dev-lang/swig )
	python? ( dev-lang/swig )
	
"
RDEPEND="perl? ( dev-lang/perl:= )
	python? ( ${PYTHON_DEPS} )
	
"
DEPEND="${RDEPEND}
"
S="${WORKDIR}/apparmor-v5.0.2/libraries/libapparmor"
src_prepare() {
	# drop bundled macros; configure.ac sincludes them silently and the
	# needed AC_PYTHON_DEVEL comes from autoconf-archive
	rm -r m4 || die "failed to remove bundled macros"
	default
	eautoreconf
	if use python ; then
		distutils-r1_src_prepare
	fi
}
src_configure() {
	econf \
		--disable-static \
		$(use_with perl) \
		$(use_with python)
}
src_compile() {
	emake -C src
	emake -C include
	if use doc ; then
		emake -C doc
	fi
	if use perl ; then
		emake -C swig/perl
	fi
	if use python ; then
		pushd swig/python > /dev/null || die
		emake libapparmor_wrap.c
		distutils-r1_src_compile
		popd > /dev/null || die
	fi
}
src_install() {
	emake DESTDIR="${D}" -C src install
	emake DESTDIR="${D}" -C include install
	if use doc ; then
		emake DESTDIR="${D}" -C doc install
	fi
	if use perl ; then
		emake DESTDIR="${D}" -C swig/perl install
		perl_set_version
		insinto "${VENDOR_ARCH}"
		doins swig/perl/LibAppArmor.pm
		perl_delete_localpod
		perl_fix_packlist
	fi
	if use python ; then
		pushd swig/python > /dev/null || die
		distutils-r1_src_install
		python_moduleinto LibAppArmor
		python_foreach_impl python_domodule LibAppArmor.py
		popd > /dev/null || die
	fi
	dodoc AUTHORS ChangeLog NEWS README
	# no static archives
	find "${ED}" -type f -name '*.la' -delete || die
}


# vim: filetype=ebuild
