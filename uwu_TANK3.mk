#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from device makefile.
$(call inherit-product, device/oblue/TANK3/device.mk)

# Inherit some common lineageOS stuff.
UWU_DEVICE_TYPE := phone
UWU_SUPPORTS_TELEPHONY := true
UWU_MAINTAINER := 莫名其妙2333
$(call inherit-product, vendor/uwu/config/common.mk)

PRODUCT_DEVICE := TANK3
PRODUCT_NAME := uwu_TANK3
PRODUCT_BRAND := 8849
PRODUCT_MODEL := TANK 3
PRODUCT_MANUFACTURER := OBLUE

PRODUCT_GMS_CLIENTID_BASE := android-agold

# Stock names itself TANK3 on every partition, not uwu_TANK3, and the vendor
# side reads that back through ro.product.<part>.name. sysprop.mk fills the field
# from ${DeviceProduct:-$(TARGET_PRODUCT)}, which is where PRODUCT_NAME lands.
PRODUCT_BUILD_PROP_OVERRIDES += \
    DeviceProduct=TANK3 \
    BuildDesc="TANK3-user 16 BP2A.250605.031.A3 V01.00.02 release-keys" \
    BuildFingerprint=8849/TANK3/TANK3:16/BP2A.250605.031.A3/V01.00.02:user/release-keys
