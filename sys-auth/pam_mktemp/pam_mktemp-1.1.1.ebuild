# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit pam toolchain-funcs

DESCRIPTION="Create per-user private temporary directories during login"
HOMEPAGE="https://www.openwall.com/pam/"
SRC_URI="https://www.openwall.com/pam/modules/pam_mktemp/pam_mktemp-1.1.1.tar.gz -> pam_mktemp-1.1.1.tar.gz"
LICENSE="BSD-2"
SLOT="0"
KEYWORDS="*"
PATCHES=(
	"${FILESDIR}/pam_mktemp-1.1.1-e2fsprogs-libs.patch"
)
IUSE="+prevent-removal"
RDEPEND="sys-libs/pam
	
"
DEPEND="${RDEPEND}
	prevent-removal? ( sys-kernel/linux-headers )
	
"
src_compile() {
	emake \
		CC="$(tc-getCC)" \
		CFLAGS="${CFLAGS} -fPIC" \
		LDFLAGS="${LDFLAGS} --shared -Wl,--version-script,\$(MAP)" \
		USE_SELINUX=0 \
		USE_APPEND_FL=$(use prevent-removal && echo 1 || echo 0)
}
src_install() {
	dopammod pam_mktemp.so
	dodoc README
}


# vim: filetype=ebuild
