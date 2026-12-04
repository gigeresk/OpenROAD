# estimate_parasitic_net on the dbModNet that get_nets returns for a leaf
# output pin in the hierarchical flow estimates the pin's flat net.
source "helpers.tcl"
read_lef Nangate45/Nangate45.lef
read_liberty Nangate45/Nangate45_typ.lib
read_verilog estimate_parasitic_net_hier.v
link_design -hier top
initialize_floorplan -die_area {0 0 100 100} -core_area {10 10 90 90} \
  -site FreePDK45_38x28_10R_NP_162NW_34O
make_tracks
place_pins -hor_layers metal3 -ver_layers metal2
set block [ord::get_db_block]
foreach {name x y} {u1/u_inv 20 20 u_buf 70 70} {
  set inst [$block findInst $name]
  $inst setLocation [ord::microns_to_dbu $x] [ord::microns_to_dbu $y]
  $inst setPlacementStatus PLACED
}
set_wire_rc -resistance 0.0001 -capacitance 0.0002
estimate_parasitics -placement

set mod_net [get_nets -of_objects [get_pins u1/u_inv/ZN]]
puts "[get_full_name $mod_net] is flat: [expr { [sta::sta_to_db_net $mod_net] ne {NULL} }]"
set_debug_level EST estimate_parasitics 1
est::estimate_parasitic_net $mod_net
set_debug_level EST estimate_parasitics 0
report_net -digits 3 w
