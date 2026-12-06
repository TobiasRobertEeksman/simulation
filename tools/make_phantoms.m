%% MAKE_PHANTOMS  Generate the test images in images/ (run once; results are deterministic).
%
%   images/point.png   : a single small blob in the centre (point-spread test)
%   images/vessels.png : a branching vessel-like tree with varying width and intensity
%
% Images are 512 x 512, white structures (high absorption) on black.

root    = fileparts(fileparts(mfilename('fullpath')));
img_dir = fullfile(root, 'images');
if ~exist(img_dir, 'dir'); mkdir(img_dir); end

N = 512;
[X, Y] = meshgrid(1:N, 1:N);

%% Point: Gaussian blob, FWHM about 2 % of the image width
c     = (N + 1) / 2;
sigma = 0.02*N / 2.355;
point = exp(-((X - c).^2 + (Y - c).^2) / (2*sigma^2));
imwrite(point, fullfile(img_dir, 'point.png'));

%% Vessels: random branching tree (fixed seed)
rng(7);
vessels = zeros(N);
% stack of branches still to grow: [x, y, angle, width, intensity, depth]
stack = [N/2, N*0.95, -pi/2, 9, 1.0, 0];
step  = 2;                                   % pixels per growth step
while ~isempty(stack)
    b = stack(end, :); stack(end, :) = [];
    x = b(1); y = b(2); a = b(3); w = b(4); I = b(5); d = b(6);
    len = (0.35 + 0.25*rand) * N * 0.8^d;    % branch length shrinks with depth
    for s = 1:round(len / step)
        a = a + 0.12*randn;                  % wiggle the direction
        x = x + step*cos(a);  y = y + step*sin(a);
        if x < 1 || x > N || y < 1 || y > N; break; end
        % draw a disc of radius w, only in a local window (fast)
        r  = ceil(w) + 1;
        ix = max(1, floor(x-r)):min(N, ceil(x+r));
        iy = max(1, floor(y-r)):min(N, ceil(y+r));
        disc = ((X(iy, ix) - x).^2 + (Y(iy, ix) - y).^2) <= w^2;
        vessels(iy, ix) = max(vessels(iy, ix), I * disc);
        % occasionally spawn a side branch
        if d < 4 && rand < 0.02
            side = sign(randn) * (0.5 + 0.4*rand);
            stack(end+1, :) = [x, y, a + side, max(1.5, 0.65*w), 0.85*I, d+1]; %#ok<SAGROW>
        end
    end
    % split at the end of the branch
    if d < 4 && w > 2
        stack(end+1, :) = [x, y, a + 0.5, 0.7*w, 0.9*I, d+1]; %#ok<SAGROW>
        stack(end+1, :) = [x, y, a - 0.5, 0.7*w, 0.9*I, d+1]; %#ok<SAGROW>
    end
end
% light blur against jagged edges
[u, v] = meshgrid(-3:3);
k = exp(-(u.^2 + v.^2) / 2); k = k / sum(k(:));
vessels = conv2(vessels, k, 'same');
vessels = vessels / max(vessels(:));
imwrite(vessels, fullfile(img_dir, 'vessels.png'));

fprintf('Wrote point.png and vessels.png to %s\n', img_dir);
