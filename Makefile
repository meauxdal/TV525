# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026 Elle Ball

V ?= verilator
TV_FILTER_ENABLE ?= 0
TV_BASE_HEX ?= 2180000
TV_SOURCE_WIDTH ?= 0
TV_SOURCE_HEIGHT ?= 0
TV_OBJ = obj_$(PROFILE)_$(TV_FILTER_ENABLE)_$(TV_BASE_HEX)_$(TV_SOURCE_WIDTH)_$(TV_SOURCE_HEIGHT)
PROFILE ?= rtl
ifeq ($(PROFILE),adaptive)
ADAPTIVE = 1
else ifeq ($(PROFILE),rtl)
ADAPTIVE = 0
else
$(error PROFILE must be rtl or adaptive)
endif
TV_RTL = $(addprefix rtl/,$(file <common.f)) $(PROFILE)/tv_deflicker.sv
TV_FLAGS = --Wall -Wno-PINCONNECTEMPTY --top-module tv525_pipeline \
           -GFILTER_ENABLE=$(TV_FILTER_ENABLE) "-GBASE_WORD=28'h$(TV_BASE_HEX)" \
           -GSOURCE_WIDTH=$(TV_SOURCE_WIDTH) -GSOURCE_HEIGHT=$(TV_SOURCE_HEIGHT)

.PHONY: check lint
lint:
	$(V) --lint-only $(TV_FLAGS) $(TV_RTL)
check: lint
	$(V) --cc --exe --build -j 4 $(TV_FLAGS) --Mdir $(TV_OBJ) \
	    -o tb_tv525_pipeline -CFLAGS "-std=c++17 -O2 -DADAPTIVE=$(ADAPTIVE) -DTV_FILTER_ENABLE=$(TV_FILTER_ENABLE) -DTV_BASE_WORD=0x$(TV_BASE_HEX) -DTV_SOURCE_WIDTH=$(TV_SOURCE_WIDTH) -DTV_SOURCE_HEIGHT=$(TV_SOURCE_HEIGHT)" \
	    $(TV_RTL) tests/tb_tv525_pipeline.cpp
	./$(TV_OBJ)/tb_tv525_pipeline
