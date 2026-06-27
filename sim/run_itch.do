vlib work

set UVM_HOME C:/intelFPGA/20.1/modelsim_ase/verilog_src/uvm-1.2

vlog -sv -work work +incdir+$UVM_HOME/src $UVM_HOME/src/uvm_pkg.sv
vlog -sv -work work +incdir+$UVM_HOME/src +incdir+../tb ../rtl/itch_pkg.sv
vlog -sv -work work +incdir+$UVM_HOME/src +incdir+../tb ../rtl/itch_parser_top.sv
vlog -sv -work work +incdir+$UVM_HOME/src +incdir+../tb ../tb/itch_if.sv
vlog -sv -work work +incdir+$UVM_HOME/src +incdir+../tb ../tb/itch_tb_pkg.sv
vlog -sv -work work +incdir+$UVM_HOME/src +incdir+../tb ../tb/tests/tb_top.sv

if {[info exists TEST_NAME]} {
    vsim -sv_lib ../sim/uvm_dpi work.tb_top +UVM_TESTNAME=$TEST_NAME +UVM_VERBOSITY=UVM_LOW
} else {
    vsim -sv_lib ../sim/uvm_dpi work.tb_top +UVM_TESTNAME=itch_base_test +UVM_VERBOSITY=UVM_LOW
}

run -all
