function p0 = load_p0(filename, kgrid, img_cfg)
%LOAD_P0  Turn an image file into an initial pressure distribution on a k-Wave grid.
%
%   p0 = load_p0(filename, kgrid, img_cfg)
%
%   Steps:
%     1. read the image (any format imread supports: PNG, JPG, TIFF, ...)
%     2. convert to one grayscale channel in [0, 1]
%        (colour images are converted with the usual luminance weights;
%        the alpha channel of a PNG, if present, is used as a mask)
%     3. optionally invert (for dark structures on a light background)
%     4. resample so the longer image side is img_cfg.size metres long,
%        keeping the aspect ratio, and place it in the centre of the grid
%     5. scale to the peak pressure img_cfg.p0_max and optionally smooth
%
%   Inputs
%     filename : path to the image
%     kgrid    : kWaveGrid object (only Nx, Ny, dx, dy are used)
%     img_cfg  : struct with fields size, invert, p0_max, smooth (see config.m)
%
%   Output
%     p0       : Nx x Ny matrix, non-negative, max value img_cfg.p0_max
%
%   Needs the Image Processing Toolbox (im2double, rgb2gray, imresize).

%% 1. Read
[img, map, alpha] = imread(filename);
if ~isempty(map)                       % indexed image -> RGB
    img = ind2rgb(img, map);
end
img = im2double(img);

%% 2. Grayscale in [0, 1]
if size(img, 3) == 3
    img = rgb2gray(img);               % luminance: 0.2989 R + 0.5870 G + 0.1140 B
elseif size(img, 3) > 1
    img = img(:,:,1);
end
if ~isempty(alpha)                     % transparent pixels count as background
    img = img .* im2double(alpha);
end

%% 3. Invert if needed
if img_cfg.invert
    img = 1 - img;
end

%% 4. Resample to the grid spacing and centre in the grid
[h, w] = size(img);
scale  = img_cfg.size / max(h, w);     % metres per image pixel
n_rows = round(h * scale / kgrid.dx);  % image size in grid points
n_cols = round(w * scale / kgrid.dy);
if n_rows > kgrid.Nx || n_cols > kgrid.Ny
    error('load_p0: image (%g m) does not fit in the grid.', img_cfg.size);
end

% imresize low-pass filters automatically when shrinking (antialiasing)
small = imresize(img, [n_rows, n_cols], 'bicubic');
small = min(max(small, 0), 1);         % bicubic can overshoot slightly

p0 = zeros(kgrid.Nx, kgrid.Ny);
r0 = floor((kgrid.Nx - n_rows) / 2);
c0 = floor((kgrid.Ny - n_cols) / 2);
p0(r0 + (1:n_rows), c0 + (1:n_cols)) = small;

%% 5. Scale and smooth
p0 = max(p0, 0);                       % pressure source must be non-negative
if img_cfg.smooth
    p0 = smooth(p0, true);             % k-Wave: Blackman window in k-space, keeps max value
    p0 = max(p0, 0);
end
if max(p0(:)) > 0
    p0 = p0 / max(p0(:)) * img_cfg.p0_max;
end
end
