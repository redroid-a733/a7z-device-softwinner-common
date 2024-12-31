# This is a core makefile that should be included at the begginning of the product makefile
# It provides the whole target arch info. Product makefile must define TARGET_ARCH correctly
# And then include this makefile immediately
include device/softwinner/common/config/vendorcommand.mk

ifeq ($(TARGET_ARCH),arm)
    # This is a 32bit only device
    TARGET_ARCH_VARIANT := armv7-a-neon
    TARGET_CPU_VARIANT := generic
    TARGET_CPU_ABI := armeabi-v7a
    TARGET_CPU_ABI2 := armeabi
    TARGET_SUPPORTS_32_BIT_APPS := true
else
    ifeq ($(TARGET_ARCH),arm64)
        # Target primary abi is arm64
        TARGET_ARCH := arm64
        TARGET_ARCH_VARIANT := armv8-a
        TARGET_CPU_VARIANT := generic
        TARGET_CPU_ABI := arm64-v8a
        TARGET_CPU_ABI2 :=
        ifeq ($(TARGET_2ND_ARCH),arm)
            # This is a 64/32 bit compatible device
            TARGET_2ND_ARCH_VARIANT := armv8-a
            TARGET_2ND_CPU_ABI := armeabi-v7a
            TARGET_2ND_CPU_ABI2 := armeabi
            TARGET_2ND_CPU_VARIANT := generic
            include $(SRC_TARGET_DIR)/product/core_64_bit.mk
        else
            ifeq ($(TARGET_2ND_ARCH),)
                # This is a 64bit only device
                include $(SRC_TARGET_DIR)/product/core_64_bit_only.mk
            else
                $(error Unkown TARGET_2ND_ARCH: $(TARGET_2ND_ARCH))
            endif
        endif
    else
        $(error Unkown TARGET_ARCH: $(TARGET_ARCH))
    endif
endif
