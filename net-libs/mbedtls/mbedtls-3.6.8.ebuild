# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit cmake

DESCRIPTION="Cryptographic library for embedded systems"
HOMEPAGE="https://mbed-tls.readthedocs.io/ https://github.com/Mbed-TLS/mbedtls"
SRC_URI="https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-3.6.8/mbedtls-3.6.8.tar.bz2 -> mbedtls-3.6.8.tar.bz2"
LICENSE="Apache-2.0 GPL-2+"
SLOT="0"
KEYWORDS="*"
IUSE="cpu_flags_x86_sse2 doc programs -static-libs threads"
BDEPEND="doc? ( app-doc/doxygen media-gfx/graphviz )
	
"
enable_mbedtls_option() {
	# config header renamed to mbedtls_config.h in 3.0
	sed -i -e "s://#define ${1}:#define ${1}:" \
		include/mbedtls/mbedtls_config.h || die
}
src_prepare() {
	cmake_src_prepare

	if use cpu_flags_x86_sse2 ; then
		enable_mbedtls_option MBEDTLS_HAVE_SSE2
	fi
	if use threads ; then
		enable_mbedtls_option MBEDTLS_THREADING_C
		enable_mbedtls_option MBEDTLS_THREADING_PTHREAD
	fi
}
src_configure() {
	local mycmakeargs=(
		-DENABLE_PROGRAMS=$(usex programs ON OFF)
		-DUSE_STATIC_MBEDTLS_LIBRARY=$(usex static-libs)
		-DENABLE_TESTING=OFF
		-DUSE_SHARED_MBEDTLS_LIBRARY=ON
		-DINSTALL_MBEDTLS_HEADERS=ON
		-DLIB_INSTALL_DIR="/usr/$(get_libdir)"
	)

	cmake_src_configure
}
src_compile() {
	cmake_src_compile

	if use doc ; then
		# graphviz (doxygen dot graphs) refreshes the fontconfig
		# cache; keep the sandbox happy (kde-kit kdsoap precedent)
		addpredict /usr/share/fonts
		emake -C "${S}" apidoc
	fi
}
src_install() {
	cmake_src_install

	if use doc ; then
		HTML_DOCS=( "${S}/apidoc" )
	fi

	einstalldocs

	if use programs ; then
		# avoid file collisions with sys-apps/coreutils
		local p e
		for p in "${ED%/}"/usr/bin/* ; do
			if [[ -x "${p}" && ! -d "${p}" ]] ; then
				mv "${p}" "${ED%/}"/usr/bin/mbedtls_${p##*/} || die
			fi
		done
		for e in aes hash pkey ssl test ; do
			docinto "${e}"
			dodoc programs/"${e}"/*.c
			dodoc programs/"${e}"/*.txt
		done
	fi
}


# vim: filetype=ebuild
