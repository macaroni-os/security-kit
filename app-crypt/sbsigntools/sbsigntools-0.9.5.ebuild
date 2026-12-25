# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools

DESCRIPTION="Utilities for signing and verifying files for UEFI Secure Boot"
HOMEPAGE="https://git.kernel.org/pub/scm/linux/kernel/git/jejb/sbsigntools.git/"
SRC_URI="
https://git.kernel.org/pub/scm/linux/kernel/git/jejb/sbsigntools.git/snapshot/sbsigntools-0.9.5.tar.gz -> sbsigntools-0.9.5.tar.gz
https://dev.gentoo.org/~tamiko/distfiles/sbsigntool-0.8-ccan.tar.gz -> sbsigntool-0.8-ccan.tar.gz"
LICENSE="GPL-3 LGPL-3 LGPL-2.1 CC0-1.0"
SLOT="0"
KEYWORDS="*"
PATCHES=(
	"${FILESDIR}/sbsigntools-0.9.4-no-werror.patch"
)
RDEPEND="dev-libs/openssl:0=
	sys-apps/util-linux
	
"
DEPEND="${RDEPEND}
	sys-apps/help2man
	sys-boot/gnu-efi
	sys-libs/binutils-libs
	virtual/pkgconfig
	
"
src_prepare() {
	mv "${WORKDIR}"/lib/ccan "${S}"/lib || die "mv failed"
	rmdir "${WORKDIR}"/lib || die "rmdir failed"

	# configure.ac derives EFI_ARCH from uname(1); pin the Macaroni
	# architecture mapping explicitly.
	local iarch
	case ${ARCH} in
		amd64) iarch=x86_64 ;;
		arm64) iarch=aarch64 ;;
		ia64)  iarch=ia64 ;;
		riscv) iarch=riscv64 ;;
		x86)   iarch=ia32 ;;
		*)     die "unsupported architecture: ${ARCH}" ;;
	esac
	sed -i "/^EFI_ARCH=/s:=.*:=${iarch}:" configure.ac || die

	default
	eautoreconf
}


# vim: filetype=ebuild
