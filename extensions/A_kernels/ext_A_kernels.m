% 方向 A：插值核设计与比较。
% 已给出：零阶、一阶保持两个核的频率响应和 PSNR 评估框架。
% 待完成：见下面的 TODO，以及 extensions/README.md 的方向 A 一节。

scriptDir = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(scriptDir));
addpath(root, scriptDir);
outDir = fullfile(root, 'results', 'ext_A');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end
L = 3;
I = double(imread(fullfile(root, 'zebra.jpg')));
[H, W] = size(I);

%% 1. 候选核：奇数长度、中心对应 n = 0 的行向量
kernels = struct('name', {}, 'f', {});
kernels(end+1) = struct('name', '零阶保持', 'f', ones(1, L));               % 居中的门，即最近邻
kernels(end+1) = struct('name', '一阶保持', 'f', 1 - abs(-(L-1):(L-1))/L);  % 工程用的三角形核
% TODO: 二阶保持：三个门序列卷积再除以 L^2（L = 3 时为 [1 3 6 7 6 3 1]/9）
% TODO: 三次卷积核（Keys，a = -0.5）：在 t = n/L 处取样，n = -(2L-1):(2L-1)
% TODO: Lanczos 核：sinc(t)·sinc(t/a)，|t| < a，在 t = n/L 处取样，记得核的系数和应为 L
% 新核加进上面的列表即可，后面的频率响应和 PSNR 会自动包含它。

%% 2. 先确认通用函数对三角形核的结果与工程一致
Yref = bilinear_upsample_conv(I, L);
Ytri = upsample_with_kernel(I, L, kernels(2).f);
assert(max(abs(Ytri(:) - Yref(:))) < 1e-9, 'upsample_with_kernel 与工程结果不一致。');

%% 3. 各核的频率响应（除以 L 归一化，与理想低通比较）
omega = linspace(-pi, pi, 2001);
fig = figure('Color', 'w', 'Position', [100 100 900 420]);
hold on;
for k = 1:numel(kernels)
    f = kernels(k).f;
    nf = (-(numel(f)-1)/2):((numel(f)-1)/2);
    Fw = f * exp(-1j*nf(:)*omega);
    plot(omega/pi, abs(Fw)/L, 'LineWidth', 1.8);
end
plot(omega/pi, double(abs(omega) < pi/L), 'k--', 'LineWidth', 1.2);
grid on; box on; xlim([-1 1]); ylim([0 1.2]);
xlabel('\omega / \pi'); ylabel('|F(e^{j\omega})| / L');
legend([{kernels.name}, {'理想低通'}], 'Location', 'northeast');
save_figure(fig, outDir, 'frequency_response');

%% 4. 隔点抽取再放大、与原图比较的 PSNR
roiRows = 85:125;                               % 与主程序相同的条纹区
roiCols = 75:115;
D = I(1:L:end, 1:L:end);
psnrAll = zeros(numel(kernels), 1);
psnrRoi = psnrAll;
for k = 1:numel(kernels)
    Yk = upsample_with_kernel(D, L, kernels(k).f);
    Yk = Yk(1:H, 1:W);
    psnrAll(k) = psnr255(Yk, I);
    psnrRoi(k) = psnr255(Yk(roiRows, roiCols), I(roiRows, roiCols));
end
T = table(string({kernels.name})', psnrAll, psnrRoi, ...
    'VariableNames', {'kernel', 'psnr_db', 'psnr_roi_db'});
disp(T);
writetable(T, fullfile(outDir, 'psnr.csv'));

%% 5. TODO：边缘过冲与振铃
% 对每个核放大原图，截取条纹区（例如上面的 roiRows、roiCols 放大 L 倍后的范围），
% 并排显示；统计裁剪到 0～255 之前小于 0 或大于 255 的像素个数和最大超出量。

fprintf('Direction A starter finished. Results in %s\n', outDir);

function v = psnr255(A, B)
% 以 255 为峰值的 PSNR，单位 dB。
v = 10*log10(255^2 / mean((A(:) - B(:)).^2));
end

function save_figure(fig, outDir, name)
if isprop(fig, 'Theme')
    fig.Theme = 'light';                        % 深色主题下导出的图看不清
end
set(findall(fig, 'Type', 'axes'), 'Color', 'w', 'XColor', 'k', 'YColor', 'k');
set(findall(fig, 'Type', 'text'), 'Color', 'k');
set(findall(fig, 'Type', 'axes'), 'FontName', 'Microsoft YaHei', 'FontSize', 11);
set(findall(fig, 'Type', 'legend'), 'FontName', 'Microsoft YaHei');
exportgraphics(fig, fullfile(outDir, [name '.png']), 'Resolution', 160, 'BackgroundColor', 'white');
close(fig);
end
