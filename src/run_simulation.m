function sensor_data = run_simulation(kgrid, medium, p0, sensor_mask, cfg)
%RUN_SIMULATION  Forward photoacoustic problem: p0 -> sensor time series.
%
%   sensor_data = run_simulation(kgrid, medium, p0, sensor_mask, cfg)
%   returns a (num_sensors x Nt) matrix of the pressure at each detector,
%   with measurement noise added according to cfg.noise.snr_db.
%   medium comes from make_medium(..., 'sim') and may be heterogeneous.

source.p0   = p0;
sensor.mask = sensor_mask;

% PMLInside = false puts the absorbing layer OUTSIDE the domain, so sensors
% near the edge are not damped. Smooth = false because p0 was already
% smoothed in load_p0 (the ground truth equals what is simulated).
sensor_data = kspaceFirstOrder2D(kgrid, medium, source, sensor, ...
    'PMLInside', false, 'Smooth', false, ...
    'PlotSim', cfg.sim.plot, 'DataCast', cfg.sim.data_cast);
sensor_data = double(gather(sensor_data));

% Additive white Gaussian noise, SNR relative to the peak signal
if isfinite(cfg.noise.snr_db)
    sensor_data = addNoise(sensor_data, cfg.noise.snr_db, 'peak');
end
end
