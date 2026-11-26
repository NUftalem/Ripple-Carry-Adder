# Recreates the Vivado project for the 6-bit Ripple Carry Adder.
# Usage (from the repo root):
#   vivado -mode batch -source scripts/create_project.tcl
# Then open vivado_project/ripple_carry_adder.xpr in Vivado.

set root [file normalize [file join [file dirname [info script]] ..]]

create_project ripple_carry_adder [file join $root vivado_project] -part xc7a100tcsg324-1 -force

# Design sources
add_files [glob [file join $root src *.vhd]]

# Constraints (Nexys A7-100T)
add_files -fileset constrs_1 [file join $root constraints nexys_a7.xdc]

# Testbench
add_files -fileset sim_1 [file join $root tb tb_ripple_carry_adder.vhd]

set_property top top_level [current_fileset]
set_property top tb_ripple_carry_adder [get_filesets sim_1]

update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "Project created: [file join $root vivado_project ripple_carry_adder.xpr]"
