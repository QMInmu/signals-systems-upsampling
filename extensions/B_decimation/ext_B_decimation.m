% 方向 B：抽取、混叠与非整数倍缩放。
% 已给出：直接隔点抽取（不加预滤波），以及原图和抽取结果的二维幅度谱。
% 待完成：见下面的 TODO，以及 extensions/README.md 的方向 B 一节。

scriptDir = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(scriptDir));
addpath(root, scriptDir);
outDir = fullfile(root, 'results', 'ext_B');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end
I = double(imread(fullfile(root, 'zebra.jpg')));
M = 3;                                          % 抽取倍数

%% 1. 直接隔点抽取
D0 = I(1:M:end, 1:M:end);

%% 2. TODO：先低通再抽取
% 设计截止约为 pi/M、系数和为 1 的低通核 h，例如三角形核 (1 - abs(n)/M)/M，
% 或加窗截断的 sinc；二维用 h(:) 和 h 各卷积一次，图外复制边界，再隔点抽取。
D1 = [];                                        % 预滤波后抽取的结果放这里

%% 3. 图像与二维幅度谱
fig = figure('Color', 'w', 'Position', [100 100 1100 720]);
subplot(2, 2, 1); imagesc(I, [0 255]); axis image off; title(sprintf('原图 %d×%d', size(I, 1), size(I, 2)));
subplot(2, 2, 2); imagesc(D0, [0 255]); axis image off; title(sprintf('直接隔 %d 点抽取 %d×%d', M, size(D0, 1), size(D0, 2)));
subplot(2, 2, 3); show_spectrum(I); title('原图的幅度谱（dB）');
subplot(2, 2, 4); show_spectrum(D0); title('抽取后的幅度谱（dB）');
colormap(fig, gray(256));
save_figure(fig, outDir, 'decimation_no_prefilter');
% TODO: D1 完成后，加一组“先低通再抽取”的图和谱，并放大条纹密集处（腿、颈）对比。

%% 4. TODO：L/M 倍缩放
% 新建 resample_rational.m：先插零 L 倍，用增益为 L、截止为 min(pi/L, pi/M) 的低通核
% 做两次方向卷积，再每隔 M 取一个。1.5 倍取 L = 3、M = 2，216×212 变成 324×318。

%% 5. TODO：用加了预滤波的抽取重做报告第 8 章的 PSNR 实验，和原来的结果对比。

fprintf('Direction B starter finished. Results in %s\n', outDir);

function show_spectrum(A)
% 去掉直流后的二维幅度谱，横纵坐标为 omega/pi。
S = 20*log10(abs(fftshift(fft2(A - mean(A(:))))) + 1);
[h, w] = size(A);
wx = (-floor(w/2):ceil(w/2)-1) / (w/2);
wy = (-floor(h/2):ceil(h/2)-1) / (h/2);
imagesc(wx, wy, S); axis image;
xlabel('\omega_x / \pi'); ylabel('\omega_y / \pi');
colorbar;
end

function save_figure(fig, outDir, name)
if isprop(fig, 'Theme')
    fig.Theme = 'light';                        % 深色主题下导出的图看不清
end
set(findall(fig, 'Type', 'axes'), 'Color', 'w', 'XColor', 'k', 'YColor', 'k');
set(findall(fig, 'Type', 'text'), 'Color', 'k');
set(findall(fig, 'Type', 'axes'), 'FontName', 'Microsoft YaHei', 'FontSize', 11);
set(findall(fig, 'Type', 'text'), 'FontName', 'Microsoft YaHei');
exportgraphics(fig, fullfile(outDir, [name '.png']), 'Resolution', 160, 'BackgroundColor', 'white');
close(fig);
end
