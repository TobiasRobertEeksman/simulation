function p0_rec = recon_time_reversal(kgrid, medium, sensor_mask, sensor_data, cfg)
%RECON_TIME_REVERSAL  Baseline reconstruction by time reversal.
%
%   The recorded signals are played back into the medium in reversed time
%   order at the sensor positions (as a Dirichlet boundary condition).
%   The wave field then refocuses at t = 0 onto the initial pressure.
%   Exact only for a closed detection surface with dense sampling; with a
%   half circle or few sensors it gives limited-view / streak artefacts.
%   medium comes from make_medium(..., 'rec').

source = struct();                       % no source; the data drives the field
sensor.mask = sensor_mask;
sensor.time_reversal_boundary_data = sensor_data;

p0_rec = kspaceFirstOrder2D(kgrid, medium, source, sensor, ...
    'PMLInside', false, 'Smooth', false, ...
    'PlotSim', cfg.sim.plot, 'DataCast', cfg.sim.data_cast);
p0_rec = double(gather(p0_rec));

if cfg.recon.positivity
    p0_rec = max(p0_rec, 0);
end
end
