# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026 Elle Ball

set tv525_list [open [file join $::quartus(qip_path) common.f] r]
foreach file [read $tv525_list] {
    set_global_assignment -name SYSTEMVERILOG_FILE [file join $::quartus(qip_path) rtl $file]
}
close $tv525_list
unset tv525_list
