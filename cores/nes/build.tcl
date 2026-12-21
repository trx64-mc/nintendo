# SPDX-License-Identifier: GPL-3.0-or-later
# The flat build of this core: mono/build_mono.tcl with the build variant below. tools/build_core.sh runs it in build/nes/stage/host, with TRX_BUILD
# (the output folder) and TRX_STOP set; every file it reads comes from the stage (stage.toml, this folder).
foreach v {TRX_FEATURES TRX_DEFS} { if {[info exists ::env($v)]} { unset ::env($v) } }
set ::env(TRX_FEATURES) {jtag}
set ::env(TRX_DEFS) {NO_NET NO_C64VIDEO}
source ../cores/nes/mono/build_mono.tcl
if {[file exists $::env(TRX_BUILD)/nes_mono.bit]} { file rename -force $::env(TRX_BUILD)/nes_mono.bit $::env(TRX_BUILD)/nes.bit }
