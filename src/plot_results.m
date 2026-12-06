function fig = plot_results(kgrid_rec, p0_true, results, cfg)
%PLOT_RESULTS  Ground truth and one reconstruction per sensor setup, with metrics.
%
%   results is a struct array with fields name, mask, sensor_data, p0_rec, metrics.

n   = numel(results);
fig = figure('Name', 'Reconstructions', 'Color', 'w', 'Position', [100 100 330*(n+1) 650]);
x_mm = kgrid_rec.x_vec * 1e3;
y_mm = kgrid_rec.y_vec * 1e3;
clim = [0, max(p0_true(:))];

% Row 1: images, sensors drawn as white dots
subplot(2, n+1, 1);
imagesc(y_mm, x_mm, p0_true, clim); axis image; colormap(gray);
title('Ground truth p_0'); xlabel('y [mm]'); ylabel('x [mm]');

for i = 1:n
    subplot(2, n+1, i+1);
    imagesc(y_mm, x_mm, results(i).p0_rec, clim); axis image; hold on;
    plot(results(i).mask(2,:)*1e3, results(i).mask(1,:)*1e3, 'r.', 'MarkerSize', 8);
    m = results(i).metrics;
    title({sprintf('TR: %s (%d sensors)', results(i).name, size(results(i).mask, 2)), ...
           sprintf('PSNR %.1f dB, SSIM %.2f', m.psnr, m.ssim)});
    xlabel('y [mm]');
end

% Row 2: sensor data (sinogram) per setup
subplot(2, n+1, n+2);
plot(y_mm, p0_true(round(end/2), :), 'k', 'LineWidth', 1.5); hold on;
for i = 1:n
    plot(y_mm, results(i).p0_rec(round(end/2), :));
end
legend(['truth', {results.name}], 'Location', 'best');
title('Profile through centre row'); xlabel('y [mm]'); axis tight;

for i = 1:n
    subplot(2, n+1, n+2+i);
    imagesc(kgrid_rec.t_array*1e6, 1:size(results(i).sensor_data, 1), results(i).sensor_data);
    title(sprintf('Sensor data: %s', results(i).name));
    xlabel('time [\mus]'); ylabel('sensor index');
end
end
