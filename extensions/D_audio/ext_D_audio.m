% 方向 D：一维音频上采样与扫频验证。
% 已给出：handel 音乐片段的三种 3 倍上采样、WAV 文件、频谱，以及单个频率点的测量示例。
% 待完成：见下面的 TODO，以及 extensions/README.md 的方向 D 一节。

scriptDir = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(scriptDir));
addpath(root, scriptDir);
outDir = fullfile(root, 'results', 'ext_D');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end
playAudio = false;                              % 在自己电脑上改成 true 可直接播放
L = 3;

%% 1. 读入 MATLAB 自带的音乐片段（8192 Hz）
s = load('handel');
x = s.y(:).';
Fs = s.Fs;
N = numel(x);

%% 2. 三种 3 倍上采样，输出采样率 3*Fs
w = zeros(1, L*N);
w(1:L:end) = x;                                 % 只插零（乘 L 补回幅值）
yz = L*w;
y0 = conv(w, ones(1, L));                       % 零阶保持：每个样本复制 L 次
y0 = y0(1:L*N);
[y1, n1] = linear_upsample_1d(x, L);            % 一阶保持：工程的一维函数
y1 = y1(n1 >= 0 & n1 < L*N);
names = {'zero_insert', 'zero_order_hold', 'linear'};
labels = {'只插零', '零阶保持', '一阶保持（线性插值）'};
signals = {yz, y0, y1};
for k = 1:3
    v = signals{k} / max(abs(signals{k}));      % 归一化，避免写 WAV 时削顶
    audiowrite(fullfile(outDir, ['handel_' names{k} '.wav']), v, L*Fs);
    if playAudio
        sound(v, L*Fs);
        pause(numel(v)/(L*Fs) + 0.5);
    end
end

%% 3. 频谱
fig = figure('Color', 'w', 'Position', [100 100 900 700]);
for k = 1:3
    v = signals{k};
    Y = abs(fft(v));
    fHz = (0:numel(v)-1) * (L*Fs) / numel(v);
    half = fHz <= L*Fs/2;
    subplot(3, 1, k);
    plot(fHz(half)/1000, 20*log10(Y(half) + eps), 'LineWidth', 0.6);
    grid on; xlim([0 L*Fs/2/1000]); ylim([-20 80]);
    xline(Fs/2/1000, 'k--');
    ylabel('幅度 (dB)'); title(labels{k}, 'FontWeight', 'normal');
end
xlabel('频率 (kHz)，虚线为原采样率的一半');
save_figure(fig, outDir, 'handel_spectra');

%% 4. 单频测量示例：输入 cos(w0 n)，测输出里的基带和镜像幅度
w0 = 0.3*pi;                                    % 原采样率下的数字频率
n = 0:4095;
xc = cos(w0*n);
[yc, nc] = linear_upsample_1d(xc, L);
yc = yc(nc >= 0 & nc < L*numel(n));
f1 = 1 - abs(-(L-1):(L-1))/L;
Ftheory = @(w) abs(f1 * exp(-1j*(-(L-1):(L-1))'*w)) / L;   % 理论增益 |F|/L
targets = [w0/L, 2*pi/L - w0/L, 2*pi/L + w0/L];            % 基带、两个镜像
measured = arrayfun(@(wt) tone_amplitude(yc, wt), targets);
theory = arrayfun(Ftheory, targets);
fprintf('w0 = %.2f*pi: measured %s, theory %s\n', w0/pi, mat2str(measured, 4), mat2str(theory, 4));
% TODO: 对一系列 w0（例如 0.05*pi 到 0.95*pi）重复上面的测量，零阶保持也做一遍
%       （零阶保持的理论增益为 |sin(3w/2)/sin(w/2)|/3），把实测点叠在理论曲线上。

fprintf('Direction D starter finished. Results in %s\n', outDir);

function a = tone_amplitude(y, w)
% 用 Hann 窗估计 y 中频率为 w（弧度/样本）的余弦分量的幅度。
win = 0.5 - 0.5*cos(2*pi*(0:numel(y)-1)/(numel(y)-1));
a = 2*abs(sum(y .* win .* exp(-1j*w*(0:numel(y)-1)))) / sum(win);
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
