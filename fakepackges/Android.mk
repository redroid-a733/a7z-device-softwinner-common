LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)

LOCAL_MODULE := aw-fake-package
LOCAL_MODULE_STEM := fakepackages
LOCAL_MODULE_CLASS := EXECUTABLES
LOCAL_SRC_FILES := empty_file

LOCAL_REQUIRED_MODULES :=

$(foreach e,$(CONFIG_AW_FAKE_PACKAGES),\
    $(eval LOCAL_REQUIRED_MODULES += $(e)) \
)

include $(BUILD_PREBUILT)
