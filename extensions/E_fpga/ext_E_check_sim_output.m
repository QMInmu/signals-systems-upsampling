% 方向 E：把仿真输出 data/sim_out.hex 转回图像，并与期望结果比对。
% 先运行 ext_E_golden_model.m 和 ModelSim 仿真（sim_zebra.do）。

scriptDir = fileparts(mfilename('fullpath'));
root = fileparts(fileparts(scriptDir));
dataDir = fullfile(scriptDir, 'data');
outDir = fullfile(root, 'results', 'ext_E');
if ~exist(outDir, 'dir')
    mkdir(outDir);
end
imgH = 216;                                     % 输入尺寸；跑小图时改成 4 和 5
imgW = 212;
expectedFile = fullfile(dataDir, 'zebra_out_expected.hex');
simFile = fullfile(dataDir, 'sim_out.hex');

expected = read_hex(expectedFile, 3*imgH, 3*imgW);
got = read_hex(simFile, 3*imgH, 3*imgW);
bad = find(got ~= expected);
fprintf('Simulation output: %d of %d pixels differ\n', numel(bad), numel(expected));
if ~isempty(bad)
    [r, c] = ind2sub(size(expected), bad(1));
    fprintf('First difference at row %d, column %d: got %d, expected %d\n', r, c, got(bad(1)), expected(bad(1)));
end
imwrite(uint8(got), fullfile(outDir, 'sim_output.png'));
fprintf('Image written to %s\n', fullfile(outDir, 'sim_output.png'));

function A = read_hex(path, h, w)
% 读回按行扫描的 hex 文件；像素不够时补 NaN，便于看出仿真提前结束。
fid = fopen(path, 'r');
assert(fid >= 0, '找不到 %s', path);
v = fscanf(fid, '%x');
fclose(fid);
if numel(v) < h*w
    warning('%s 只有 %d 个像素，应为 %d。', path, numel(v), h*w);
    v(end+1:h*w) = NaN;
end
A = reshape(v(1:h*w), w, h).';
end
