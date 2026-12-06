function cfg = config()
%CONFIG  All parameters of the simulation pipeline in one place.
%
%   cfg = config() returns a struct with default parameters. To try
%   something out, either change a value here, or override a single field
%   in orchestrator.m after calling config(), e.g.
%       cfg = config();
%       cfg.noise.snr_db = 20;
%
%   Units are SI (metres, seconds, m/s, kg/m^3) unless stated otherwise.

%% Domain and grids
% The same physical square is discretised twice:
%   - a fine grid for the forward simulation ("reality"),
%   - a coarser grid for the reconstruction.
% Using different grids avoids the "inverse crime" (simulating and
% inverting with the same discrete model, which looks too good).
cfg.domain.size = 10e-3;        % side length of the square domain [m]
cfg.grid.dx_sim = 25e-6;        % grid spacing for simulation [m]  -> 400 x 400
cfg.grid.dx_rec = 50e-6;        % grid spacing for reconstruction [m] -> 200 x 200
cfg.grid.cfl    = 0.3;          % CFL number, sets the time step dt = cfl*dx/c
cfg.grid.t_end  = [];           % simulated time [s]; [] = k-Wave default (domain diagonal / c)

%% Medium (homogeneous, lossless for now; built by src/make_medium.m)
% Later: heterogeneities such as air bubbles are added in make_medium as
% sound-speed / density maps for the SIMULATION only. The reconstruction
% keeps assuming a homogeneous medium, just like on real lab data.
cfg.medium.sound_speed     = 1500;   % true speed of sound used in the simulation [m/s]
cfg.medium.sound_speed_rec = 1500;   % speed of sound ASSUMED by the reconstruction [m/s]
                                     % (set it differently to study model mismatch)
cfg.medium.density         = 1000;   % [kg/m^3]

%% Ground-truth image -> initial pressure p0
cfg.image.file    = fullfile('images', 'vessels.png');  % or 'point.png'
cfg.image.size    = 6e-3;    % physical size of the image's longer side [m]
                             % (must fit inside the sensor circle)
cfg.image.invert  = false;   % true for images with dark structures on a white background
cfg.image.p0_max  = 1;       % peak initial pressure [Pa] (amplitude only scales everything)
cfg.image.smooth  = true;    % smooth p0 with k-Wave's smooth() to reduce ringing at sharp edges

%% Sensors
% The main setup is a HALF circle with num_sensors evenly spaced detectors
% (both end points included). As a reference, a FULL circle with the same
% sensor spacing is reconstructed too: it has 2*(num_sensors-1) detectors
% and contains every half-circle detector, so the half circle is exactly
% the "top half" of the full circle and only one forward simulation is needed.
cfg.sensor.radius       = 4.5e-3;  % radius of the detection circle [m]
cfg.sensor.num_sensors  = 64;      % detectors on the half circle
cfg.sensor.rotation     = 0;       % rotation around the centre [rad]; 0 = arc on the top side
cfg.sensor.compare_full = true;    % also reconstruct with the full-circle reference

%% Measurement noise
cfg.noise.snr_db = 40;       % SNR in dB relative to the peak signal; Inf = no noise

%% Reconstruction
cfg.recon.positivity = true; % clip negative values (p0 is physically >= 0)

%% Simulation / output options
cfg.sim.plot      = false;      % show k-Wave's live plot during simulation (slow)
cfg.sim.use_gpu   = true;       % run k-Wave on the GPU if available (see src/setup_compute.m)
                                % (cfg.sim.data_cast is then set automatically)
cfg.output.save   = true;       % save figures and metrics
cfg.output.dir    = 'results';  % a time-stamped subfolder is created per run
end
