################################################################################
#
# librsvg
#
################################################################################

LIBRSVG_VERSION_MAJOR = 2.50
LIBRSVG_VERSION = $(LIBRSVG_VERSION_MAJOR).9
LIBRSVG_SITE = https://download.gnome.org/sources/librsvg/$(LIBRSVG_VERSION_MAJOR)
LIBRSVG_SOURCE = librsvg-$(LIBRSVG_VERSION).tar.xz
LIBRSVG_INSTALL_STAGING = YES
LIBRSVG_CONF_ENV = \
	LIBS=$(TARGET_NLS_LIBS) \
	CARGO_HOME=$(BR_CARGO_HOME) \
	RUST_TARGET=$(RUSTC_TARGET_NAME)
LIBRSVG_MAKE_ENV = \
	CARGO_HOME=$(BR_CARGO_HOME) \
	CARGO_TARGET_$(call UPPERCASE,$(RUSTC_TARGET_NAME))_LINKER=$(TARGET_CROSS)gcc
HOST_LIBRSVG_CONF_ENV = CARGO_HOME=$(BR_CARGO_HOME)
HOST_LIBRSVG_MAKE_ENV = CARGO_HOME=$(BR_CARGO_HOME)
LIBRSVG_CONF_OPTS = --enable-pixbuf-loader --disable-tools
LIBRSVG_PIXBUF_BINARY_DIR = /usr/lib/gdk-pixbuf-2.0/2.10.0
LIBRSVG_PIXBUF_LOADER_DIR = $(LIBRSVG_PIXBUF_BINARY_DIR)/loaders
LIBRSVG_PIXBUF_INSTALL_OPTS = \
	gdk_pixbuf_binarydir=$(LIBRSVG_PIXBUF_BINARY_DIR) \
	gdk_pixbuf_moduledir=$(LIBRSVG_PIXBUF_LOADER_DIR)
LIBRSVG_INSTALL_STAGING_OPTS = DESTDIR=$(STAGING_DIR) $(LIBRSVG_PIXBUF_INSTALL_OPTS) install
LIBRSVG_INSTALL_TARGET_OPTS = DESTDIR=$(TARGET_DIR) $(LIBRSVG_PIXBUF_INSTALL_OPTS) install
HOST_LIBRSVG_CONF_OPTS = --enable-introspection=no
LIBRSVG_DEPENDENCIES = cairo host-gdk-pixbuf gdk-pixbuf host-rustc libglib2 libxml2 pango \
	$(TARGET_NLS_DEPENDENCIES)
HOST_LIBRSVG_DEPENDENCIES = host-cairo host-gdk-pixbuf host-libglib2 host-libxml2 host-pango host-rustc
LIBRSVG_LICENSE = LGPL-2.1+
LIBRSVG_LICENSE_FILES = COPYING.LIB
LIBRSVG_CPE_ID_VENDOR = gnome
# We're patching gdk-pixbuf-loader/Makefile.am
LIBRSVG_AUTORECONF = YES

ifeq ($(BR2_PACKAGE_GOBJECT_INTROSPECTION),y)
LIBRSVG_CONF_OPTS += --enable-introspection
LIBRSVG_DEPENDENCIES += gobject-introspection
else
LIBRSVG_CONF_OPTS += --disable-introspection
endif

$(eval $(autotools-package))
$(eval $(host-autotools-package))
