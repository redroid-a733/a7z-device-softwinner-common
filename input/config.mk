#ir kl
LOCAL_MODULE_PATH := $(shell dirname $(lastword $(MAKEFILE_LIST)))
CONFIG_AW_SUPPORT_IR ?= false
ifeq ($(CONFIG_AW_SUPPORT_IR), true)
PRODUCT_COPY_FILES += \
    $(LOCAL_MODULE_PATH)/sunxi-ir.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/sunxi-ir.kl \
    $(LOCAL_MODULE_PATH)/init.ir.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.ir.rc
endif

$(call inherit-product-if-exists, vendor/aw/public/package/mouse_mode/mouse_mode.mk)
$(call inherit-product-if-exists, vendor/aw/public/framework/gpio/gpio.mk)
