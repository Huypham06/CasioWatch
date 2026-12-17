# ModelSim / QuestaSim compilation and simulation script
if {[file exists work]} {
    vdel -lib work -all
}
vlib work

vlog -sv \
    design_paramters.sv \
    frequency_divider.sv \
    item_counter.sv \
    day_per_month_cal.sv \
    controller.sv \
    bin_dec_convert.sv \
    display_7_seg.sv \
    casio_watch_top.sv \
    testbench.sv

vsim -voptargs=+acc work.CASIO_WATCH_TB
run -all
