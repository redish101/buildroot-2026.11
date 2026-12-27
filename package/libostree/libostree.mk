################################################################################
#
# libostree
#
################################################################################

LIBOSTREE_VERSION = 2026.7
LIBOSTREE_SOURCE = libostree-$(LIBOSTREE_VERSION).tar.xz
LIBOSTREE_SITE = https://github.com/ostreedev/ostree/releases/download/v$(LIBOSTREE_VERSION)

LIBOSTREE_LICENSE = LGPL-2.0+
LIBOSTREE_LICENSE_FILES = COPYING
LIBOSTREE_DEPENDENCIES = \
	e2fsprogs \
	host-bison \
	host-pkgconf \
	libarchive \
	libcap \
	libglib2 \
	libgpg-error \
	libgpgme \
	systemd \
	util-linux \
	xz \
	zlib
LIBOSTREE_INSTALL_STAGING = YES

LIBOSTREE_CONF_ENV = \
	GPG_ERROR_CONFIG=$(STAGING_DIR)/usr/bin/gpg-error-config
LIBOSTREE_CONF_OPTS += \
	--without-composefs \
	--without-avahi \
	--without-curl \
	--with-crypto=glib \
	--without-ed25519-libsodium \
	--without-ed25519-openssl \
	--with-gpgme \
	--with-gpgme-prefix=$(STAGING_DIR)/usr \
	--with-libarchive \
	--with-libmount \
	--with-libsystemd \
	--disable-rofiles-fuse \
	--without-dracut \
	--disable-gtk-doc \
	--disable-gtk-doc-html \
	--disable-gtk-doc-pdf \
	--disable-man \
	--disable-otmpfile

ifeq ($(BR2_PACKAGE_LIBSOUP3),y)
LIBOSTREE_DEPENDENCIES += libsoup3
LIBOSTREE_CONF_OPTS += --with-soup3
else
LIBOSTREE_CONF_OPTS += --without-soup3
endif

ifeq ($(BR2_PACKAGE_GOBJECT_INTROSPECTION),y)
LIBOSTREE_DEPENDENCIES += gobject-introspection
LIBOSTREE_CONF_OPTS += --enable-introspection
LIBOSTREE_MAKE_OPTS = INTROSPECTION_SCANNER_ENV=
else
LIBOSTREE_CONF_OPTS += --disable-introspection
endif

ifeq ($(BR2_PACKAGE_LIBSELINUX),y)
LIBOSTREE_CONF_OPTS += --with-selinux
LIBOSTREE_DEPENDENCIES += libselinux
else
LIBOSTREE_CONF_OPTS += --without-selinux
endif


$(eval $(autotools-package))
