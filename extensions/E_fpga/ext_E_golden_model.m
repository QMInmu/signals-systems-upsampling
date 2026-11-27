% 方向 E：MATLAB 黄金模型与仿真测试数据。
% 1) 核对整数算法与工程的 zebra_3x_bilinear.png 逐像素一致；
% 2) 核对“乘 7282 再右移 16 位”等于四舍五入除以 9；
% 3) 生成 data/ 下的 hex 测试数据，每行一个两位十六进制像素，按行扫描。

scriptDir = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(scriptDir));
dataDir = fullfile(scriptDir, 'data');
if ~exist(dataDir, 'dir')
    mkdir(dataDir);
end

%% 1. 整数模型与工程结果比对
I = double(imread(fullfile(root, 'zebra.jpg')));
ref = double(imread(fullfile(root, 'results', 'zebra_3x_bilinear.png')));
[Y, U, V] = upsample3x_integer(I);
fprintf('Vertical stage max %d (%d bits), horizontal stage max %d (%d bits)\n', ...
    max(U(:)), ceil(log2(max(U(:))+1)), max(V(:)), ceil(log2(max(V(:))+1)));
mismatch = nnz(Y ~= ref);
fprintf('Integer model vs project PNG: %d of %d pixels differ\n', mismatch, numel(ref));
assert(mismatch == 0, '整数模型与工程结果不一致。');

%% 2. 除以 9 的硬件写法
S = 0:2295;
assert(all(floor((S + 4)*7282 / 2^16) == floor((S + 4)/9)), '乘常数除以 9 不精确。');
fprintf('(v + 4) * 7282 >> 16 equals round(v / 9) for v = 0..2295\n');

%% 3. 测试数据：4×5 小图（含 0 和 255）与整幅斑马图
small = [0 255 10 200 37; 128 64 255 0 90; 17 250 3 77 160; 255 0 128 255 1];
write_hex(fullfile(dataDir, 'small_in.hex'), small);
write_hex(fullfile(dataDir, 'small_out_expected.hex'), upsample3x_integer(small));
write_hex(fullfile(dataDir, 'zebra_in.hex'), I);
write_hex(fullfile(dataDir, 'zebra_out_expected.hex'), Y);
fprintf('Test vectors written to %s\n', dataDir);

function [Y, U, V] = upsample3x_integer(I)
% 硬件算法的逐位模型：竖直阶段 u = (3-r)a + r b，水平阶段 v = (3-s)u + s u'，
% 输出 floor((v + 4) / 9)。最后一行、一列复制边界（b = a）。
[H, W] = size(I);
U = zeros(3*H, W);
for i = 0:H-1
    a = I(i+1, :);
    b = I(min(i+2, H), :);
    for r = 0:2
        U(3*i+r+1, :) = (3-r)*a + r*b;
    end
end
V = zeros(3*H, 3*W);
for j = 0:W-1
    a = U(:, j+1);
    b = U(:, min(j+2, W));
    for s = 0:2
        V(:, 3*j+s+1) = (3-s)*a + s*b;
    end
end
Y = floor((V + 4) / 9);
end

function write_hex(path, A)
% 按行扫描写出，每行一个像素。
fid = fopen(path, 'w');
assert(fid >= 0, '无法写入 %s', path);
fprintf(fid, '%02x\n', A.');
fclose(fid);
end
