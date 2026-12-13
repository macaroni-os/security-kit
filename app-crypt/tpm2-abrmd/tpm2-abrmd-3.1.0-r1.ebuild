# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit autotools flag-o-matic systemd user

DESCRIPTION="TPM2 Access Broker & Resource Manager"
HOMEPAGE="https://github.com/tpm2-software/tpm2-abrmd"
SRC_URI="https://api.github.com/repos/tpm2-software/tpm2-abrmd/tarball/3.1.0 -> tpm2-abrmd-3.1.0-4e8ca09.tar.gz"
LICENSE="BSD"
SLOT="0"
KEYWORDS="*"
IUSE="systemd"
BDEPEND="virtual/pkgconfig
	dev-util/gdbus-codegen
	
"
RDEPEND="sys-apps/dbus
	dev-libs/glib:=
	app-crypt/tpm2-tss:=
	
"
DEPEND="${RDEPEND}
"

post_src_unpack() {
	mv tpm2-software-tpm2-abrmd-* ${S}
}
src_prepare() {
	default
	eautoreconf
}
pkg_setup() {
	enewgroup tss 59
	enewuser tss 59 -1 /dev/null tss
}
src_configure() {
	# upstream CI never builds with LTO; keep the release build safe
	filter-lto
	econf \
		--disable-static \
		--disable-defaultflags \
		--with-dbuspolicydir="/etc/dbus-1/system.d" \
		--with-systemdpresetdir="$(systemd_get_systemunitdir)/../system-preset" \
		--with-systemdpresetdisable \
		--with-systemdsystemunitdir="$(systemd_get_systemunitdir)"
}
src_install() {
	default
	# no static archives
	find "${ED}" -name '*.la' -delete || die
	# conf.d is the common configuration source for both init systems: the
	# OpenRC script and our unit read the same TPM2_ABRMD_ARGS, so it is
	# installed either way.
	newconfd "${FILESDIR}"/tpm2-abrmd.confd tpm2-abrmd
	if use systemd ; then
		# replaces the unit the build installs from dist/tpm2-abrmd.service.in:
		# upstream's content plus EnvironmentFile=-/etc/conf.d/tpm2-abrmd, so the
		# service reads the same configuration file as the OpenRC script
		systemd_dounit "${FILESDIR}"/tpm2-abrmd.service
	else
		newinitd "${FILESDIR}"/tpm2-abrmd.initd tpm2-abrmd
	fi
}
pkg_postinst() {
	einfo "As of tpm2-abrmd 3.0.0, users must be in the tss group"
	einfo "to access the TPM"
}


# vim: filetype=ebuild
