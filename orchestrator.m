%% ORCHESTRATOR  Main script: image -> p0 -> k-Wave simulation -> reconstruction -> metrics
%
% Run this file. All parameters live in config.m; override single values
% below for quick experiments. Every step is a function in src/.

clear; close all; clc;
root = fileparts(mfilename('fullpath'));
addpath(fullfile(root, 'src'));
cd(root);

%% 1. Parameters
cfg = config();
% Quick overrides for experiments, e.g.:
% cfg.image.file = fullfile('images', 'point.png');
% cfg.noise.snr_db = Inf;
% cfg.sensor.num_sensors = 16;
cfg = setup_compute(cfg);   % GPU or CPU

%% 2. Grids (fine for simulation, coarse for reconstruction, same time axis)
[kgrid_sim, kgrid_rec] = make_grids(cfg);
fprintf('Simulation grid %d x %d, reconstruction grid %d x %d, %d time steps (dt = %.2f ns)\n', ...
    kgrid_sim.Nx, kgrid_sim.Ny, kgrid_rec.Nx, kgrid_rec.Ny, kgrid_sim.Nt, kgrid_sim.dt*1e9);

%% 3. Ground truth: the same image sampled on both grids
p0_sim  = load_p0(cfg.image.file, kgrid_sim, cfg.image);   % used to generate data
p0_true = load_p0(cfg.image.file, kgrid_rec, cfg.image);   % used to evaluate reconstructions

%% 4. Media and sensors
medium_sim = make_medium(kgrid_sim, cfg, 'sim');   % "reality" (may get bubbles later)
medium_rec = make_medium(kgrid_rec, cfg, 'rec');   % what the reconstruction assumes
[mask_all, setups] = make_sensor(cfg.sensor);      % all detectors + which ones each setup uses

%% 5. One forward simulation with all detectors (half circle is a subset)
fprintf('\n=== Forward simulation, %d detectors ===\n', size(mask_all, 2));
data_all = run_simulation(kgrid_sim, medium_sim, p0_sim, mask_all, cfg);

%% 6. Reconstruct and evaluate each setup
results = struct('name', {}, 'mask', {}, 'sensor_data', {}, 'p0_rec', {}, 'metrics', {});
for i = 1:numel(setups)
    idx         = setups(i).idx;
    mask        = mask_all(:, idx);
    sensor_data = data_all(idx, :);
    fprintf('\n=== Reconstruction %d/%d: %s, %d sensors ===\n', i, numel(setups), ...
        setups(i).name, numel(idx));

    p0_rec  = recon_time_reversal(kgrid_rec, medium_rec, mask, sensor_data, cfg);
    metrics = evaluate_recon(p0_true, p0_rec);

    results(i) = struct('name', setups(i).name, 'mask', mask, ...
        'sensor_data', sensor_data, 'p0_rec', p0_rec, 'metrics', metrics);
    fprintf('RMSE %.4f | PSNR %.2f dB | SSIM %.3f | corr %.3f\n', ...
        metrics.rmse, metrics.psnr, metrics.ssim, metrics.corr);
end

%% 7. Plot and save
fig = plot_results(kgrid_rec, p0_true, results, cfg);

if cfg.output.save
    out_dir = fullfile(cfg.output.dir, char(datetime('now', 'Format', 'yyyy-MM-dd_HHmmss')));
    mkdir(out_dir);
    saveas(fig, fullfile(out_dir, 'reconstructions.png'));
    save(fullfile(out_dir, 'results.mat'), 'cfg', 'results', 'p0_true');
    fprintf('\nSaved to %s\n', out_dir);
end
