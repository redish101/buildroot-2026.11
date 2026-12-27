################################################################################
#
# renux-clock
#
################################################################################

RENUX_CLOCK_VERSION = 1.0.0
RENUX_CLOCK_SITE = $(BR2_EXTERNAL_RENUX_PATH)/package/renux-clock/src
RENUX_CLOCK_SITE_METHOD = local
RENUX_CLOCK_LICENSE = MIT
RENUX_CLOCK_LICENSE_FILES = LICENSE
RENUX_CLOCK_DEPENDENCIES = qt6base qt6wayland
RENUX_CLOCK_CONF_OPTS = -DCMAKE_BUILD_TYPE=Release

$(eval $(cmake-package))
