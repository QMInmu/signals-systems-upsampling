% 生成学习指南和中期汇报用的教学插图，结果写入 docs/figures。
% 依赖工程根目录的 linear_upsample_1d.m，只需要基础 MATLAB。

docsDir = fileparts(mfilename('fullpath'));
rootDir = fileparts(docsDir);
addpath(rootDir);
figDir = fullfile(docsDir, 'figures');
if ~exist(figDir, 'dir')
    mkdir(figDir);
end
orange = [0.76 0.25 0.05];                    % 一阶保持（线性插值）
blue = [0.15 0.39 0.66];                      % 零阶保持（最近邻）
neutral = [0.45 0.45 0.45];                      % 理想低通、参考线

%% 1. 卷积就是移位核的叠加
L = 3;
x = [3 5 2 2.5];
[y, n] = linear_upsample_1d(x, L);
fig = figure('Color', 'w', 'Position', [100 100 1000 420]);
hold on;
for k = 0:numel(x)-1
    hTri = plot(L*k + [-L 0 L], x(k+1)*[0 1 0], '-', 'Color', [0.65 0.65 0.65], 'LineWidth', 1.3);
end
hY = stem(n, y, 'filled', 'Color', orange, 'LineWidth', 1.6, 'MarkerSize', 6);
hX = plot(L*(0:numel(x)-1), x, 'o', 'Color', blue, 'MarkerSize', 11, 'LineWidth', 1.8);
grid on; box on;
xlim([-3.5 12.5]); ylim([0 5.8]); xticks(-3:12);
xlabel('n'); ylabel('幅值');
legend([hTri hY hX], {'每个样本产生的 x[k]f[n-3k]', '叠加结果 y[n]', '原样本 x[k]（位于 n=3k）'}, 'Location', 'northeast');
save_guide_figure(fig, figDir, 'g1_superposition');

%% 2. 三角形核等于两个门序列的卷积
g = ones(1, 3);                               % rect_2[n]，n=-1,0,1
gg = conv(g, g);                              % n=-2..2
fig = figure('Color', 'w', 'Position', [100 100 1100 330]);
panels = {[0 0 g 0 0], [0 gg 0], [0 gg 0]/3};
titles = {'门序列 rect_2[n]', 'rect_2[n] * rect_2[n]', 'f[n] = (rect_2 * rect_2)[n] / 3'};
for k = 1:3
    subplot(1, 3, k);
    stem(-3:3, panels{k}, 'filled', 'Color', orange, 'LineWidth', 1.6, 'MarkerSize', 6);
    grid on; xlim([-3.5 3.5]); xticks(-3:3);
    ylim([0 max(panels{k})*1.2]);
    xlabel('n'); title(titles{k}, 'FontWeight', 'normal');
end
save_guide_figure(fig, figDir, 'g2_gate_convolution');

%% 3. 频域：插零产生镜像，插值核抑制镜像
a = 0.6;
nx = -60:60;
xs = a.^abs(nx);                              % 低频为主的演示序列，X(e^jw) 有解析式
omega = linspace(-pi, pi, 2001);
dtft = @(v, idx) v * exp(-1j*idx(:)*omega);
X = dtft(xs, nx);
ws = zeros(1, L*(numel(nx)-1)+1);
ws(1:L:end) = xs;
nw = L*nx(1):L*nx(end);
W = dtft(ws, nw);
f = 1 - abs(-(L-1):(L-1))/L;
h0 = ones(1, L);                              % 零阶保持：每个样本复制 L 次
Hideal = L*(abs(omega) < pi/L);
H0 = dtft(h0, 0:L-1);
F1 = dtft(f, -(L-1):(L-1));
Y1 = W .* F1;
Y0 = W .* H0;
fig = figure('Color', 'w', 'Position', [100 100 1150 640]);
subplot(2, 2, 1);
plot(omega/pi, abs(X), 'Color', neutral, 'LineWidth', 1.8);
grid on; xlim([-1 1]); ylim([0 4.6]);
xlabel('\omega / \pi'); ylabel('|X(e^{j\omega})|');
title('(a) 原序列的频谱', 'FontWeight', 'normal');
subplot(2, 2, 2);
hold on;
patch([-1 -1/3 -1/3 -1], [0 0 4.6 4.6], [0.97 0.89 0.85], 'EdgeColor', 'none');
patch([1/3 1 1 1/3], [0 0 4.6 4.6], [0.97 0.89 0.85], 'EdgeColor', 'none');
plot(omega/pi, abs(W), 'Color', neutral, 'LineWidth', 1.8);
text(2/3, 4.25, '镜像', 'HorizontalAlignment', 'center', 'Color', orange);
text(-2/3, 4.25, '镜像', 'HorizontalAlignment', 'center', 'Color', orange);
grid on; box on; xlim([-1 1]); ylim([0 4.6]);
xlabel('\omega / \pi'); ylabel('|W(e^{j\omega})| = |X(e^{j3\omega})|');
title('(b) 插零后：频谱压缩，出现镜像', 'FontWeight', 'normal');
subplot(2, 2, 3);
plot(omega/pi, Hideal/L, '--', 'Color', neutral, 'LineWidth', 1.8); hold on;
plot(omega/pi, abs(H0)/L, 'Color', blue, 'LineWidth', 1.8);
plot(omega/pi, abs(F1)/L, 'Color', orange, 'LineWidth', 2.2);
grid on; xlim([-1 1]); ylim([0 1.6]);
xlabel('\omega / \pi'); ylabel('|H(e^{j\omega})| / 3');
legend('理想低通', '零阶保持（最近邻）', '一阶保持（线性插值）', 'Location', 'north');
title('(c) 三种插值滤波器的幅频特性', 'FontWeight', 'normal');
subplot(2, 2, 4);
plot(omega/pi, Hideal.*abs(W), '--', 'Color', neutral, 'LineWidth', 1.8); hold on;
plot(omega/pi, abs(Y0), 'Color', blue, 'LineWidth', 1.4);
plot(omega/pi, abs(Y1), 'Color', orange, 'LineWidth', 2.2);
grid on; xlim([-1 1]); ylim([0 2.6]);
text(-0.96, 2.3, {'中心峰值约 12', '纵轴已放大'}, 'Color', [0.3 0.3 0.3]);
xlabel('\omega / \pi'); ylabel('|Y(e^{j\omega})|');
legend('理想低通输出', '零阶保持输出', '一阶保持输出', 'Location', 'northeast');
title('(d) 滤波后：镜像被压低，但没有完全消除', 'FontWeight', 'normal');
save_guide_figure(fig, figDir, 'g3_frequency_domain', 13);

%% 4. 二维：插零后满是黑点，两次方向卷积依次填满
I = double(imread(fullfile(rootDir, 'zebra.jpg')));
r0 = 95; c0 = 85; m = 16;                     % 条纹区内 16×16 的小块
P = I(r0-1:r0+m, c0-1:c0+m);                  % 四周各多取一个样本，代替复制边界
Z = zeros(L*(m+1)+1);
Z(1:L:end, 1:L:end) = P;
T1 = conv2(Z, f(:), 'same');
T2 = conv2(T1, f(:).', 'same');
keep = L + (1:L*m);
fig = figure('Color', 'w', 'Position', [100 100 1200 340]);
blocks = {P(2:end-1, 2:end-1), Z(keep, keep), T1(keep, keep), T2(keep, keep)};
titles = {'原图局部 16×16', '行列各插两个零 48×48', '竖直方向卷积后', '再水平方向卷积后'};
for k = 1:4
    subplot(1, 4, k);
    imagesc(blocks{k}, [0 255]); axis image off;
    title(titles{k}, 'FontWeight', 'normal');
end
colormap(fig, gray(256));
save_guide_figure(fig, figDir, 'g4_separable_steps');

fprintf('Guide figures written to %s\n', figDir);

function save_guide_figure(fig, figDir, name, fontSize)
% 白底黑字、中文字体，导出 200 dpi PNG。
if nargin < 4
    fontSize = 11;
end
if isprop(fig, 'Theme')
    fig.Theme = 'light';
end
set(findall(fig, 'Type', 'axes'), 'Color', 'w', 'XColor', 'k', 'YColor', 'k', ...
    'FontName', 'Microsoft YaHei', 'FontSize', fontSize);
set(findall(fig, 'Type', 'text'), 'FontName', 'Microsoft YaHei');
set(findall(fig, 'Type', 'legend'), 'FontName', 'Microsoft YaHei', 'Color', 'w', ...
    'TextColor', 'k', 'EdgeColor', [0.3 0.3 0.3]);
exportgraphics(fig, fullfile(figDir, [name '.png']), 'Resolution', 200, 'BackgroundColor', 'white');
close(fig);
end
