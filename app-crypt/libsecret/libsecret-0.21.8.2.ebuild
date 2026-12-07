# Distributed under the terms of the GNU General Public License v2
# Autogen by MARK Devkit

EAPI=7
inherit bash-completion-r1 meson vala

DESCRIPTION="A GObject-based library for accessing the Secret Service API of the freedesktop.org project, a cross-desktop effort to access passwords, tokens and other types of secrets."
HOMEPAGE="https://wiki.gnome.org/Projects/Libsecret"
SRC_URI="https://download.gnome.org/sources/libsecret/0.21/libsecret-0.21.8.2.tar.xz -> libsecret-0.21.8.2.tar.xz"
LICENSE="LGPL-2.1+"
SLOT="0"
KEYWORDS="*"
IUSE="bash-completion +crypt +gnome-keyring gtk-doc +introspection tpm +vala"
REQUIRED_USE="gtk-doc? ( crypt ) vala? ( introspection )"
BDEPEND=">=sys-devel/gettext-0.19.8
	virtual/pkgconfig
	gtk-doc? ( >=dev-util/gi-docgen-2021.7 )
	introspection? ( >=dev-libs/gobject-introspection-1.29 )
	vala? ( $(vala_depend) )
	
"
RDEPEND=">=dev-libs/glib-2.44.0
	crypt? ( >=dev-libs/libgcrypt-1.2.2 )
	bash-completion? ( app-shells/bash-completion )
	tpm? ( >=app-crypt/tpm2-tss-3.0.3 )
	
"
DEPEND="${RDEPEND}
"
PDEPEND="gnome-keyring? ( gnome-base/gnome-keyring )
"
src_prepare() {
	# this portage's default does not dispatch the vala eclass'
	# exported src_prepare, so vala_src_prepare must stay explicit
	use vala && vala_src_prepare
	default

	# gi-docgen runs graphviz, whose fontconfig refresh rewrites the
	# system font cache and trips the sandbox (kdsoap precedent)
	export FC_CACHEDIR="${T}/fontconfig"
	addpredict /usr/share/fonts
}
src_configure() {
	local emesonargs=(
		$(meson_feature bash-completion bash_completion)
		-Dbashcompdir="$(get_bashcompdir)"
		# crypto is a combo of libgcrypt/gnutls/disabled
		# (meson_options.txt); USE=-crypt must not link libgcrypt
		-Dcrypto="$(usex crypt libgcrypt disabled)"
		$(meson_use gtk-doc gtk_doc)
		$(meson_use introspection)
		$(meson_use tpm tpm2)
		$(meson_use vala vapi)
	)
	meson_src_configure
}


# vim: filetype=ebuild
