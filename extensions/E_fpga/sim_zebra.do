# 整幅斑马图：在 E_fpga 文件夹里运行 vsim -c -do sim_zebra.do
vlib work
vlog rtl/upsample3x.v tb/tb_upsample3x.v
vsim -c work.tb_upsample3x
run -all
quit -f
