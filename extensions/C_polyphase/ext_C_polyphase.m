% 方向 C：快速实现——多相结构。
% 和方向 E 的算法相同，C 用软件实现，E 用硬件实现；可以只做 C，也可以一个人把 C 和 E 一起做。
% 已给出：现有实现（插零 + 两次 conv2）在不同图像尺寸下的耗时测量，以及新实现的一致性检查。
% 待完成：见下面的 TODO，以及 extensions/README.md 的方向 C 一节。

scriptDir = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(scriptDir));
addpath(root, scriptDir);
outDir = fullfile(root, 'results', 'ext_C');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end
L = 3;
I0 = double(imread(fullfile(root, 'zebra.jpg')));

%% 1. TODO：新建 upsample3x_polyphase.m，函数形式 Y = upsample3x_polyphase(I)
% 按输出位置分组直接计算，不再插零（L = 3）：
%   y[3k]   = x[k]
%   y[3k+1] = (2/3)x[k] + (1/3)x[k+1]
%   y[3k+2] = (1/3)x[k] + (2/3)x[k+1]
% 先对每一列做一遍得到 3H×W，再对每一行做一遍得到 3H×3W；最后一行、一列令 x[k+1] = x[k]。
% 用矩阵运算一次算完一整组（例如 Y(2:3:end, :) = (2*A + B)/3），不要逐像素循环。
hasPoly = exist('upsample3x_polyphase', 'file') == 2;

%% 2. 一致性检查：新实现必须与工程结果相同
if hasPoly
    Yref = bilinear_upsample_conv(I0, L);
    Yp = upsample3x_polyphase(I0);
    err = max(abs(Yp(:) - Yref(:)));
    fprintf('Polyphase vs project on zebra: max abs difference %.3g\n', err);
    assert(err < 1e-9, '多相实现与工程结果不一致。');
    rng(1);
    for trial = 1:5                             % 随机尺寸，包括单行、单列
        A = 255*rand(randi([1 40]), randi([1 40]));
        d = bilinear_upsample_conv(A, L) - upsample3x_polyphase(A);
        assert(max(abs(d(:))) < 1e-9, '随机图像 %d 不一致。', trial);
    end
    fprintf('Random-size checks passed.\n');
else
    fprintf('upsample3x_polyphase.m 还没写，先只测现有实现的耗时。\n');
end

%% 3. 耗时随图像尺寸的变化（把斑马图平铺成 N×N 的输入）
sizes = [128 256 512 1024];
tConv = zeros(numel(sizes), 1);
tPoly = nan(numel(sizes), 1);
for k = 1:numel(sizes)
    N = sizes(k);
    A = repmat(I0, ceil(N/size(I0, 1)), ceil(N/size(I0, 2)));
    A = A(1:N, 1:N);
    tConv(k) = timeit(@() bilinear_upsample_conv(A, L));
    if hasPoly
        tPoly(k) = timeit(@() upsample3x_polyphase(A));
    end
end
T = table(sizes(:), tConv, tPoly, 'VariableNames', {'input_size', 'conv2_seconds', 'polyphase_seconds'});
disp(T);
writetable(T, fullfile(outDir, 'timing.csv'));
fig = figure('Color', 'w', 'Position', [100 100 700 450]);
loglog(sizes.^2, tConv, 'o-', 'LineWidth', 1.8);
hold on;
if hasPoly
    loglog(sizes.^2, tPoly, 's-', 'LineWidth', 1.8);
end
grid on;
xlabel('输入像素数'); ylabel('单次耗时 (s)');
legend([{'插零 + 两次 conv2'}, repmat({'多相实现'}, 1, hasPoly)], 'Location', 'northwest');
save_figure(fig, outDir, 'timing');

%% 4. TODO：运算量分析
% 现有实现在约 9 倍大的插零网格上做两次 5 点卷积，每个输出像素约 10 次乘法；
% 多相实现平均不到 2 次。把理论比值和实测耗时比值放在一起，解释两者的差距。

%% 5. 选做 TODO：用 FFT 实现卷积（Lec5-2 §5.1 时域卷积对应频域相乘），
% 比较核越来越长时 conv2 和 FFT 卷积的耗时，说明 FFT 在什么情况下更快。

fprintf('Direction C starter finished. Results in %s\n', outDir);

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
