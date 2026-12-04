# SPDX-License-Identifier: GPL-2.0-only
ccflags-y += -I$(srctree)/include/linux -I$(srctree)/include/linux/drm

XIAOMI_KEYBOARD_DIR = ./xiaomi_keyboard_driver
obj-$(CONFIG_KEYBOARD_XIAOMI_NANOSIC) += xiaomi_keyboard_driver.o
xiaomi_keyboard_driver-y := \
	$(XIAOMI_KEYBOARD_DIR)/xiaomi_keyboard.o \
	$(XIAOMI_KEYBOARD_DIR)/xiaomi_keypad_sysfs.o \
	$(XIAOMI_KEYBOARD_DIR)/xiaomi_keypad.o \
	$(XIAOMI_KEYBOARD_DIR)/xiaomi_touchpad_sysfs.o \
	$(XIAOMI_KEYBOARD_DIR)/xiaomi_touchpad.o \
	$(XIAOMI_KEYBOARD_DIR)/xiaomi_keyboard_evdev.o

NANOSIC_DIR = ./nanosic_driver
obj-$(CONFIG_KEYBOARD_XIAOMI_NANOSIC) += nanosic_driver.o
nanosic_driver-y := \
	$(NANOSIC_DIR)/nano_chardev.o \
	$(NANOSIC_DIR)/nano_sysfs.o \
	$(NANOSIC_DIR)/nano_workqueue.o \
	$(NANOSIC_DIR)/nano_driver.o \
	$(NANOSIC_DIR)/nano_i2c.o \
	$(NANOSIC_DIR)/nano_input.o \
	$(NANOSIC_DIR)/nano_timer.o \
	$(NANOSIC_DIR)/nano_gpio.o \
	$(NANOSIC_DIR)/nano_cache.o \
	$(NANOSIC_DIR)/nano_firmware.o \
	$(NANOSIC_DIR)/nano_pm.o \
	$(NANOSIC_DIR)/nano_regulator.o
