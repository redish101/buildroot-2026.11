################################################################################
#
# RENUX Buildroot external
#
################################################################################

include $(sort $(wildcard $(BR2_EXTERNAL_RENUX_PATH)/package/*/*.mk))

# Mark the El Torito EFI boot image as a GPT basic-data partition so that
# UEFI firmware can boot the dd'ed ISO from a USB stick.
ROOTFS_ISO9660_OPTS += -isohybrid-gpt-basdat -V RENUX_X86_64
# Give the generated image a recognisable, stable name.
ROOTFS_ISO9660_IMAGE_NAME = renux-x86_64.iso
