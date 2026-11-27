// 方向 E：3 倍双线性上采样（整数权重，最后除以 9）。
//
// 接口：输入是按行扫描的 IMG_H×IMG_W 个 8 位像素，输出是按行扫描的
// (3*IMG_H)×(3*IMG_W) 个 8 位像素，两侧都用 valid/ready 握手，
// valid 和 ready 同时为 1 的时钟沿传送一个像素。
//
// 算法（与 ext_E_golden_model.m 逐位一致）：
//   竖直阶段：上下两行像素 a、b，u = (3-r)*a + r*b，r = 0,1,2，10 位
//   水平阶段：左右相邻的 u、u'，v = (3-s)*u + s*u'，s = 0,1,2，12 位
//   输出：(v + 4) * 7282 >> 16，等于 v / 9 四舍五入
//   最后一行、一列令 b = a（复制边界）
// 乘 2、乘 3 用移位和加法即可，不需要通用乘法器。
//
// 建议先做基础版：整幅输入存进块 RAM，存满后每个时钟输出一个像素；
// 再改成两行行缓存加流水线的进阶版。

module upsample3x #(
    parameter IMG_W = 212,
    parameter IMG_H = 216
) (
    input  wire       clk,
    input  wire       rst_n,
    // 输入像素流
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    // 输出像素流
    output wire [7:0] out_data,
    output wire       out_valid,
    input  wire       out_ready
);

    // TODO: 在这里实现上采样。骨架暂时不接收也不输出像素，测试平台会报超时。
    assign in_ready  = 1'b0;
    assign out_data  = 8'd0;
    assign out_valid = 1'b0;

endmodule
