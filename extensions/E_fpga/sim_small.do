# 用 4×5 小图调试：在 E_fpga 文件夹里运行 vsim -c -do sim_small.do
vlib work
vlog rtl/upsample3x.v tb/tb_upsample3x.v
vsim -c work.tb_upsample3x -GIMG_W=5 -GIMG_H=4 -GIN_FILE=data/small_in.hex -GEXP_FILE=data/small_out_expected.hex -GOUT_FILE=data/sim_out_small.hex -GTIMEOUT=2000
run -all
quit -f
