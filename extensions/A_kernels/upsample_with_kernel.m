function Y = upsample_with_kernel(I, L, f)
%UPSAMPLE_WITH_KERNEL 插零后用任意对称核做两次方向卷积（方向 A 用）。
% f 为奇数长度、关于中心对称的一维核，中心对应 n = 0；插值核的系数和一般为 L。
% 坐标约定与 bilinear_upsample_conv 相同：Y(L*i+1, L*j+1) 对应 I(i+1, j+1)，
% 输出 (L*H)×(L*W)，图外复制边界。f = 1-abs(-(L-1):(L-1))/L 时与它结果相同。

validateattributes(I, {'numeric', 'logical'}, {'real', 'finite', 'nonempty'}, mfilename, 'I');
validateattributes(L, {'numeric'}, {'scalar', 'integer', 'positive'}, mfilename, 'L');
validateattributes(f, {'numeric'}, {'vector', 'real', 'finite'}, mfilename, 'f');
assert(mod(numel(f), 2) == 1, '核长度必须为奇数，中心对应 n = 0。');
I = double(I);
f = f(:).';
[H, W, C] = size(I);
K = (numel(f) - 1) / 2;                % 核的半长度
p = ceil(K / L) + 1;                   % 每侧复制的样本数，保证核覆盖的范围内都有数据
rows = [ones(1, p), 1:H, H*ones(1, p)];
cols = [ones(1, p), 1:W, W*ones(1, p)];
keepR = L*p + (1:L*H);                 % 扩展后第 p+1 个样本是原图第 1 个像素
keepC = L*p + (1:L*W);
Y = zeros(L*H, L*W, C);
for c = 1:C
    P = I(rows, cols, c);
    Z = zeros(L*(size(P, 1)-1)+1, L*(size(P, 2)-1)+1);
    Z(1:L:end, 1:L:end) = P;           % 行列插零
    T = conv2(Z, f(:), 'same');        % 竖直方向
    T = conv2(T, f, 'same');           % 水平方向
    Y(:, :, c) = T(keepR, keepC);
end
end
