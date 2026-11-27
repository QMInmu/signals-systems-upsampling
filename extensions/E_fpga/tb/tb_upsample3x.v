// 方向 E 测试平台：从 hex 文件送入像素，逐个比对输出，统计不同的像素数和时钟周期。
// 输出写进 OUT_FILE，可用 ext_E_check_sim_output.m 转回图像。
`timescale 1ns / 1ps

module tb_upsample3x;

    parameter IMG_W        = 212;
    parameter IMG_H        = 216;
    parameter IN_FILE      = "data/zebra_in.hex";
    parameter EXP_FILE     = "data/zebra_out_expected.hex";
    parameter OUT_FILE     = "data/sim_out.hex";
    parameter RANDOM_READY = 0;        // 1：输出端随机反压，用来检查握手
    parameter TIMEOUT      = 200000;   // 连续这么多个周期没有任何传输就判为卡死

    localparam N_IN  = IMG_W * IMG_H;
    localparam N_OUT = 9 * N_IN;

    reg clk = 1'b0;
    always #5 clk = ~clk;              // 100 MHz

    reg rst_n = 1'b0;
    reg [7:0] in_mem  [0:N_IN-1];
    reg [7:0] exp_mem [0:N_OUT-1];

    integer in_idx  = 0;
    integer out_idx = 0;
    integer errors  = 0;
    integer idle    = 0;
    integer cycles  = 0;
    integer fout;

    wire       in_valid = rst_n && (in_idx < N_IN);
    wire [7:0] in_data  = (in_idx < N_IN) ? in_mem[in_idx] : 8'd0;
    wire       in_ready;
    wire [7:0] out_data;
    wire       out_valid;
    reg        out_ready = 1'b1;

    upsample3x #(.IMG_W(IMG_W), .IMG_H(IMG_H)) dut (
        .clk(clk), .rst_n(rst_n),
        .in_data(in_data), .in_valid(in_valid), .in_ready(in_ready),
        .out_data(out_data), .out_valid(out_valid), .out_ready(out_ready)
    );

    initial begin
        $readmemh(IN_FILE, in_mem);
        $readmemh(EXP_FILE, exp_mem);
        fout = $fopen(OUT_FILE, "w");
        repeat (5) @(posedge clk);
        rst_n <= 1'b1;
    end

    always @(posedge clk) begin
        if (rst_n) begin
            cycles = cycles + 1;
            if (in_valid && in_ready)
                in_idx <= in_idx + 1;       // 非阻塞：模块在本时钟沿采到的仍是当前像素
            if (out_valid && out_ready) begin
                $fdisplay(fout, "%h", out_data);
                if (out_data !== exp_mem[out_idx]) begin
                    if (errors < 10)
                        $display("Mismatch at row %0d, col %0d: got %0d, expected %0d",
                                 out_idx / (3*IMG_W), out_idx % (3*IMG_W), out_data, exp_mem[out_idx]);
                    errors = errors + 1;
                end
                out_idx = out_idx + 1;
            end
            if ((in_valid && in_ready) || (out_valid && out_ready))
                idle = 0;
            else
                idle = idle + 1;
            if (out_idx == N_OUT) begin
                $display("DONE: %0d output pixels, %0d mismatches, %0d cycles", N_OUT, errors, cycles);
                $fclose(fout);
                $finish;
            end
            if (idle >= TIMEOUT) begin
                $display("TIMEOUT: no transfer for %0d cycles; inputs sent %0d of %0d, outputs %0d of %0d, mismatches %0d",
                         TIMEOUT, in_idx, N_IN, out_idx, N_OUT, errors);
                $fclose(fout);
                $finish;
            end
            if (RANDOM_READY)
                out_ready <= $random;
        end
    end

endmodule
