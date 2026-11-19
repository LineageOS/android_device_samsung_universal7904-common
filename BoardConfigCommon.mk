COMMON_PATH := device/samsung/universal7904-common

BOARD_VENDOR := samsung

# Platform
TARGET_BOARD_PLATFORM := universal7904
TARGET_SOC := exynos7904
TARGET_BOOTLOADER_BOARD_NAME := exynos7904
TARGET_NO_BOOTLOADER := true
TARGET_NO_RADIOIMAGE := true

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a53

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a53

# Must come before hwc.mk, which reads it into the HWC build
BOARD_MINIMUM_DISPLAY_BRIGHTNESS := 1

# Exynos 7904 platform config (dropped from hardware/samsung_slsi-linaro/config
# together with the 4.4 kernels, this device now runs 5.10)
TARGET_LINUX_KERNEL_VERSION := 5.10
TARGET_SOC_BASE := exynos7885

BOARD_USES_EXYNOS_GRALLOC_VERSION := 3
BOARD_USES_ALIGN_RESTRICTION := true
BOARD_MFC_CHROMA_VALIGN := 32
BOARD_USES_EXYNOS_DATASPACE_FEATURE := true

# Samsung OpenMAX Video
BOARD_USE_DMA_BUF := true
BOARD_USE_NON_CACHED_GRAPHICBUFFER := true
BOARD_USE_GSC_RGB_ENCODER := true
BOARD_USE_CSC_HW := true
BOARD_USE_S3D_SUPPORT := false
BOARD_USE_DEINTERLACING_SUPPORT := true
BOARD_USE_HEVCENC_SUPPORT := true
BOARD_USE_HEVC_HWIP := false
BOARD_USE_VP9DEC_SUPPORT := true
BOARD_USE_VP9ENC_SUPPORT := false
BOARD_USE_WFDENC_SUPPORT := false
BOARD_USE_CUSTOM_COMPONENT_SUPPORT := true
BOARD_USE_VIDEO_EXT_FOR_WFD_HDCP := true
BOARD_USE_SINGLE_PLANE_IN_DRM := true
BOARD_USE_WA_ION_BUF_REF := true

# HWComposer
BOARD_HWC_VERSION := hwc3
TARGET_USES_HWC2 := true
HWC_SKIP_VALIDATE := true
BOARD_USES_HWC_SERVICES := false

# Scaler
BOARD_USES_LEGACY_LIBSCALER := true
BOARD_USES_DEFAULT_CSC_HW_SCALER := true
BOARD_DEFAULT_CSC_HW_SCALER := 4
BOARD_USES_SCALER_M2M1SHOT := true
BOARD_HAS_SCALER_ALIGN_RESTRICTION := true

# LIBHWJPEG
TARGET_USES_UNIVERSAL_LIBHWJPEG := true

# Acryl
BOARD_LIBACRYL_DEFAULT_COMPOSITOR := fimg2d_8895
BOARD_LIBACRYL_DEFAULT_SCALER := mscl_9810

# Must come after TARGET_ARCH, hwc.mk checks it to pick 64-bit DECON addresses
include hardware/samsung_slsi-linaro/config/BoardConfigCommon.mk

# Gralloc: HEVC encoder chroma alignment
$(call soong_config_set,arm_gralloc,MFC_CHROMA_VALIGN,$(BOARD_MFC_CHROMA_VALIGN))

# Gralloc: allow mapper 2.x
$(call soong_config_set_bool,libui,legacy_gralloc,true)

# libexynoscamera3 inlines libhwjpeg accessors built with the Samsung
# 17-plane V4L2 UAPI
$(call soong_config_set_bool,libhwjpeg,HWJPEG_SAMSUNG_LEGACY_V4L2,true)

# AVB (only needed for signing)
BOARD_AVB_ENABLE := false

# Camera
ifeq ($(TARGET_DEVICE),a40)
$(call soong_config_set,samsungCameraVars,extra_ids,50)
endif
$(call soong_config_set_bool,samsungCameraVars,usage_64bit,true)

# libcsc defaults to scaler instance 1 (/dev/m2m1shot_scaler1); only scaler0 exists
$(call soong_config_set,libcsc,DEFAULT_CSC_HW,4)

# Display
TARGET_SCREEN_DENSITY := 420

# Filesystem
TARGET_USERIMAGES_USE_EXT4 := true
TARGET_USERIMAGES_USE_F2FS := true
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4

# Kernel
BOARD_KERNEL_IMAGE_NAME := Image
BOARD_KERNEL_BASE := 0x10000000
BOARD_KERNEL_PAGESIZE := 2048
BOARD_MKBOOTIMG_ARGS := --kernel_offset 0x00008000 --ramdisk_offset 0x01000000 --tags_offset 0x00000100
TARGET_KERNEL_SOURCE := kernel/samsung/universal7904
TARGET_KERNEL_ADDITIONAL_FLAGS := CROSS_COMPILE=aarch64-linux-gnu-

# The 5.10 kernel leaves too little room in RECOVERY for an lz4/gzip ramdisk
BOARD_RAMDISK_USE_XZ := true

# HIDL
DEVICE_MANIFEST_FILE := $(COMMON_PATH)/manifest.xml
DEVICE_MATRIX_FILE := $(COMMON_PATH)/compatibility_matrix.xml
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE := \
    $(COMMON_PATH)/device_compatibility_matrix.xml

ifeq ($(filter teegris, $(BOARD_SEPOLICY_TEE_FLAVOR)),)
DEVICE_MANIFEST_FILE += $(COMMON_PATH)/manifest_mobicore.xml
endif

ODM_MANIFEST_SKUS += NFC
ODM_MANIFEST_NFC_FILES := $(COMMON_PATH)/manifest_nfc.xml

# Metadata
BOARD_USES_METADATA_PARTITION := true

# Partitions
BOARD_FLASH_BLOCK_SIZE := 131072

# Properties
BOARD_PROPERTY_OVERRIDES_SPLIT_ENABLED := true
TARGET_PRODUCT_PROP += $(COMMON_PATH)/product.prop
TARGET_VENDOR_PROP += $(COMMON_PATH)/vendor.prop

# Recovery
BOARD_HAS_DOWNLOAD_MODE := true

# RIL
ENABLE_VENDOR_RIL_SERVICE := true

# Sepolicy
ifneq ($(LINEAGE_BUILD),)
include device/lineage/sepolicy/exynos/sepolicy.mk
include device/lineage/sepolicy/libion/sepolicy.mk
endif
include device/samsung_slsi/sepolicy/sepolicy.mk
BOARD_VENDOR_SEPOLICY_DIRS += $(COMMON_PATH)/sepolicy/vendor
ifeq ($(filter teegris, $(BOARD_SEPOLICY_TEE_FLAVOR)),)
BOARD_VENDOR_SEPOLICY_DIRS += $(COMMON_PATH)/sepolicy/mobicore
endif

# UFFD GC
OVERRIDE_ENABLE_UFFD_GC := false

# Vendor
TARGET_COPY_OUT_VENDOR := vendor

# Vibrator
$(call soong_config_set_bool,samsungVibratorVars,duration_amplitude,true)

# VNDK
BOARD_VNDK_VERSION := current

# Wifi
BOARD_WLAN_DEVICE                := slsi
WPA_SUPPLICANT_VERSION           := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER      := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_HOSTAPD_DRIVER             := NL80211
BOARD_HOSTAPD_PRIVATE_LIB        := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
WIFI_HIDL_FEATURE_DUAL_INTERFACE := true
WIFI_HIDL_UNIFIED_SUPPLICANT_SERVICE_RC_ENTRY := true
