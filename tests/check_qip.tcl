# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026 Elle Ball

# Exercise the source lists without loading Quartus.
set ::quartus(qip_path) [file dirname [file dirname [file normalize [info script]]]]
proc set_global_assignment {flag kind path} {
    if {$flag ne "-name" || $kind ne "SYSTEMVERILOG_FILE" || ![file isfile $path]} {
        error "Invalid assignment $flag $kind $path"
    }
    lappend ::sources $path
}
foreach {qip variant} {tv525.qip rtl tv525_adaptive.qip adaptive} {
    set sources {}
    source [file join $::quartus(qip_path) $qip]
    if {[llength [lsort -unique $sources]] != 9 || [llength $sources] != 9 ||
        [lsearch -exact $sources [file join $::quartus(qip_path) $variant tv_deflicker.sv]] < 0} {
        error "Unexpected sources for $qip"
    }
    puts "PASS $qip"
}
