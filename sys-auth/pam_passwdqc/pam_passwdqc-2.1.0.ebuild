# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
QA_FLAGS_IGNORED="lib*/security/pam_passwdqc.so usr/lib*/libpasswdqc.so.1"
inherit pam toolchain-funcs

DESCRIPTION="Password strength checking library (and PAM module)"
HOMEPAGE="https://www.openwall.com/passwdqc/"
SRC_URI="https://api.github.com/repos/openwall/passwdqc/tarball/refs/tags/v2.1.0 -> pam_passwdqc-2.1.0-c9ba2ea.tar.gz"
LICENSE="Openwall BSD public-domain"
SLOT="0"
KEYWORDS="*"
RDEPEND="sys-libs/pam
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv openwall-passwdqc-* ${S}
}
src_prepare() {
	default
	sed -i \
		-e 's:`uname -s`:Linux:' \
		-e 's:-fPIE.*::' \
		-e 's:-Wl,-z,relro.*::' \
		Makefile || die
	printf '%s\n' \
		'min=disabled,24,11,8,7' \
		'max=72' \
		'passphrase=3' \
		'match=4' \
		'similar=deny' \
		'random=47' \
		'enforce=none' \
		'retry=3' \
		> passwdqc.conf
}
_emake() {
	emake \
		SHARED_LIBDIR="/usr/$(get_libdir)" \
		DEVEL_LIBDIR="/usr/$(get_libdir)" \
		SECUREDIR="$(getpam_mod_dir)" \
		CONFDIR="/etc/security" \
		CFLAGS="${CFLAGS} ${CPPFLAGS}" \
		LDFLAGS="${LDFLAGS}" \
		CC="$(tc-getCC)" \
		LD="$(tc-getCC)" \
		"$@"
}
src_compile() {
	_emake all
}
src_install() {
	_emake DESTDIR="${ED}" install_lib install_pam install_utils
	dodoc README PLATFORMS INTERNALS
}


# vim: filetype=ebuild
