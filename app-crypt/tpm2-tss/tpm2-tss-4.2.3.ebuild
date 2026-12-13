# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools flag-o-matic tmpfiles udev user

DESCRIPTION="TCG Trusted Platform Module 2.0 Software Stack"
HOMEPAGE="https://github.com/tpm2-software/tpm2-tss"
SRC_URI="https://api.github.com/repos/tpm2-software/tpm2-tss/tarball/4.2.3 -> tpm2-tss-4.2.3-b2d9cc9.tar.gz"
LICENSE="BSD-2"
SLOT="0"
KEYWORDS="*"
IUSE="doc +fapi +openssl mbedtls"
REQUIRED_USE="^^ ( mbedtls openssl ) fapi? ( openssl !mbedtls )"
BDEPEND="sys-apps/acl
	virtual/pkgconfig
	doc? ( app-doc/doxygen )
	
"
RDEPEND="fapi? ( dev-libs/json-c:=
	  >=net-misc/curl-7.80.0
	  sys-apps/util-linux )
	mbedtls? ( net-libs/mbedtls:= )
	openssl? ( dev-libs/openssl:= )
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv tpm2-software-tpm2-tss-* ${S}
}
pkg_setup() {
	enewgroup tss 59
	enewuser tss 59 -1 /dev/null tss
}
src_prepare() {
	default
	eautoreconf
}
src_configure() {
	# upstream CI never builds with LTO; keep the release build safe
	filter-lto
	econf \
		--localstatedir=/var \
		$(use_enable doc doxygen-doc) \
		$(use_enable fapi) \
		--disable-policy \
		--disable-static \
		--disable-tcti-libtpms \
		--disable-defaultflags \
		--disable-weakcrypto \
		--with-crypto="$(usex mbedtls mbed ossl)" \
		--with-runstatedir=/run \
		--with-udevrulesdir="$(get_udevdir)/rules.d" \
		--with-udevrulesprefix=60- \
		--with-sysusersdir="/usr/lib/sysusers.d" \
		--with-tmpfilesdir="/usr/lib/tmpfiles.d"
}
src_install() {
	default
	# no static archives
	find "${ED}" -name '*.la' -delete || die
}
pkg_postinst() {
	einfo "runtime needs a kernel built with CONFIG_TCG_TPM and a TPM device node; the build host kernel is irrelevant"
	tmpfiles_process tpm2-tss-fapi.conf
	udev_reload
}
pkg_postrm() {
	udev_reload
}


# vim: filetype=ebuild
