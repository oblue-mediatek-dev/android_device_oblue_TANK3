#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/oblue/TANK3

# Inherit generic_ramdisk product configuration
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)

# Enable project quotas and casefolding for emulated storage without sdcardfs
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Setup dalvik vm configs
$(call inherit-product, frameworks/native/build/phone-xhdpi-4096-dalvik-heap.mk)

# Kernel
# device/oblue/TANK3-kernels/Android.bp declares the prebuilt Image.gz as the
# uwu_kernel module "kernel". Installing it is what puts $(PRODUCT_OUT)/kernel in
# place for boot.img and vendor_boot.img.
PRODUCT_PACKAGES += \
    kernel

# A/B
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_vendor=true \
    POSTINSTALL_PATH_vendor=bin/checkpoint_gc \
    FILESYSTEM_TYPE_vendor=erofs \
    POSTINSTALL_OPTIONAL_vendor=true

PRODUCT_PACKAGES += \
    checkpoint_gc \
    otapreopt_script

PRODUCT_PACKAGES += \
    create_pl_dev \
    create_pl_dev.recovery

# AEE
# MediaTek AEE is dead weight here: none of its daemons are shipped, so the dump
# path libaedv drives cannot exist and nothing ever creates /data/vendor/aee_exp.
# hardware/mediatek provides no-op stubs covering every symbol the shipped
# consumers resolve. A single cc_library_shared gives both ABIs (MultilibBoth is
# the Soong default and TARGET_2ND_ARCH is arm), which the 32-bit
# hwcomposer.mtk_common and libdpframework blobs still need.
PRODUCT_PACKAGES += \
    libaedv \
    libladder

# Audio
PRODUCT_PACKAGES += \
    libaecsw \
    libagc1sw \
    libagc2sw \
    libbassboostsw \
    libbundleaidl \
    libdownmixaidl \
    libdynamicsprocessingaidl \
    libequalizersw \
    libextensioneffect \
    libhapticgeneratoraidl \
    libloudnessenhanceraidl \
    libnssw \
    libpreprocessingaidl \
    libpresetreverbsw \
    libreverbaidl \
    libspatializersw \
    libvirtualizersw \
    libvisualizeraidl \
    libvolumesw

# The audio HAL itself stays a prebuilt on this device, so nothing links the
# MediaTek AIDL interface library and pulls it in on its own. Both
# android.hardware.audio.service-aidl.mediatek and
# vendor.mediatek.hardware.audio-impl.so have it in their DT_NEEDED lists.
PRODUCT_PACKAGES += \
    vendor.mediatek.hardware.audio-V1-ndk

# Stock config, byte for byte. It names the MediaTek preprocessing libraries
# (libaecsw_mtk and friends) that live in vendor/lib64/soundfx, so those are
# shipped as blobs alongside it rather than built from source.
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/audio/audio_effects_config.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects_config.xml

# Bluetooth
PRODUCT_PACKAGES += \
    android.hardware.bluetooth.prebuilt.xml

# Boot
PRODUCT_PACKAGES += \
    android.hardware.boot-service.mediatek \
    android.hardware.boot-service.mediatek_recovery

# Chipinfo
PRODUCT_PACKAGES += \
    chipinfo

# Display
# The stock vendor/build.prop carries ro.sf.lcd_density=480 on line 197 and
# nothing in this tree set it, so the property was missing from the build and
# the framework had to fall back to its own default. The panel is 1080x2460 at
# 6.79", which works out to 396 dpi, but the ODM validated the whole UI stack
# against 480 and every vendor overlay is authored for it, so the stock value is
# the one to ship.
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sf.lcd_density=480

# DRM
PRODUCT_PACKAGES += \
    android.hardware.drm-service-lazy.clearkey

# Dynamic Partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_BUILD_SUPER_PARTITION := false

# Fingerprint
PRODUCT_PACKAGES += \
    android.hardware.fingerprint.prebuilt.xml

# GNSS
PRODUCT_PACKAGES += \
    android.hardware.location.gps.prebuilt.xml

# Health
PRODUCT_PACKAGES += \
    android.hardware.health-service.mediatek \
    android.hardware.health-service.mediatek-recovery

# Keymint
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.keystore.app_attest_key.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.keystore.app_attest_key.xml \
    frameworks/native/data/etc/android.software.device_id_attestation.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.device_id_attestation.xml

# NFC
PRODUCT_PACKAGES += \
    NfcNci \
    Tag \
    android.hardware.nfc.ese.prebuilt.xml \
    android.hardware.nfc.hce.prebuilt.xml \
    android.hardware.nfc.hcef.prebuilt.xml \
    android.hardware.nfc.prebuilt.xml \
    android.hardware.nfc.uicc.prebuilt.xml

# Overlay
PRODUCT_PACKAGES += \
    FrameworksResOverlay \
    LineageSettingsOverlay

# Media
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/media/media_codecs.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs.xml \
    $(DEVICE_PATH)/configs/media/media_codecs_c2.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_c2.xml \
    $(DEVICE_PATH)/configs/media/media_codecs_performance.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_performance.xml \
    $(DEVICE_PATH)/configs/media/media_profiles_V1_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_V1_0.xml \
    $(DEVICE_PATH)/configs/media/mtk_platform_codecs_config.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mtk_platform_codecs_config.xml

# Platform
TARGET_BOARD_PLATFORM := mt6895

# Properties
# The stock vendor/build.prop pins 229 persist.log.tag.* entries, 218 of them
# at the info level and 11 at debug, and this tree ships none, so every
# MediaTek tag would run at the default level. The common list covers 222 of
# the stock ones; the seven it lacks are C2K, RmmNtn and SimultaneousCalling
# tags, none of whose libraries are in this vendor partition.
include hardware/mediatek/configs/properties/vendor_logtag.mk

# Radio
ENABLE_VENDOR_RIL_SERVICE := true

# A16 QPR2 dropped com.android.internal.telephony.metrics.TelephonyMetrics from
# telephony-common, but the stock IMS stack resolves it eagerly: the ImsRILAdapter
# and MwiRIL constructors call TelephonyMetrics.getInstance(). Keep the stub on the
# boot classpath. Nothing to inherit on lineage-23.0 and lineage-23.1, where the
# class is still part of telephony-common.
$(call inherit-product-if-exists, hardware/lineage/compat/frameworks/compat.mk)

# libsink was linked against a libaudioclient that still exported the AudioTrack
# constructor before opPackageName was appended to it. hardware/lineage/compat
# provides that exact mangled name and forwards to the current constructor, so
# put it on the blob's DT_NEEDED list rather than let libimsma fail to load.
PRODUCT_PACKAGES += \
    libaudioclient_shim

# MediaTek overlays
# mssi.mk gates MssiCarrierConfigOverlay, the telephony overlays and the 5G one
# on ENABLE_VENDOR_RIL_SERVICE, and the Wi-Fi ones on TARGET_BOARD_PLATFORM.
# Inherit it only after both are known, otherwise the empty values read as "not
# in the exclusion list" and it picks the wrong set.
$(call inherit-product-if-exists, hardware/mediatek/overlay/mssi.mk)

# Ramdisk
PRODUCT_PACKAGES += \
    fstab.enableswap \
    fstab.mt6895 \
    fstab.mt6895.vendor_ramdisk \
    ueventd.mt6895.rc

# Recovery
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/init/init.recovery.mt6895.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6895.rc

# Rootdir
PRODUCT_PACKAGES += \
    android.hardware.tetheroffload-service.rc \
    init.agui.rc \
    init.cgroup.rc \
    init.connectivity.common.rc \
    init.connectivity.rc \
    init.media_c2.rc \
    init.modem.rc \
    init.mt6895.rc \
    init.mt6895.usb.rc \
    init.mtkgki.rc \
    init.project.rc \
    init.sensor_2_0.rc \
    init_conninfra.rc

# Modules
PRODUCT_PACKAGES += \
    init.insmod.sh

# Shipping API level
BOARD_SHIPPING_API_LEVEL := 31
PRODUCT_SHIPPING_API_LEVEL := 33

# SPL
BOOT_SECURITY_PATCH := 2026-09-05
VENDOR_SECURITY_PATCH := $(BOOT_SECURITY_PATCH)

# Sensors
PRODUCT_COPY_FILES += \
    $(DEVICE_PATH)/configs/sensors/hals.conf:$(TARGET_COPY_OUT_VENDOR)/etc/sensors/hals.conf

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(DEVICE_PATH) \
    hardware/mediatek

# Verified Boot
PRODUCT_PACKAGES += \
    android.software.verified_boot.prebuilt.xml

# USB
# The gadget rc comes from hardware/mediatek now, and that copy runs the gadget
# in configfs mode 2, where this service composes the functions.
PRODUCT_PACKAGES += \
    android.hardware.usb.gadget-service.mediatek

# Vibrator
# The regulator-vibrator driver here only exposes state, duration and activate;
# there is no vmax or vmax_max node. VIBRATOR_SUPPORTS_EFFECTS makes the HAL look
# for those two in its constructor and, when they are missing, it never sets
# mVibratorStrengthSupported, so getCapabilities() can advertise
# CAP_AMPLITUDE_CONTROL at random and setAmplitude() then writes an indeterminate
# intensity to a path that does not exist, which fails the vibration that asked
# for it. Leave the flag off.
PRODUCT_PACKAGES += \
    android.hardware.vibrator-service.mediatek

# VNDK
PRODUCT_PACKAGES += \
    vndservicemanager

# Wi-Fi
$(call soong_config_set_bool,mediatek_wifi_hal,use_pre_baklava_qpr0_struct,true)

PRODUCT_PACKAGES += \
    android.hardware.wifi-service \
    hostapd \
    libwifi-hal-wrapper \
    wlan_assistant \
    wpa_supplicant \
    wpa_supplicant.conf

# Inherit the proprietary files
$(call inherit-product, vendor/oblue/TANK3/TANK3-vendor.mk)
