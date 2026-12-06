%% First tryout of k-wave
% Tobias Robert Eeksman - 08.11.2026

clear all
close all
clc

%% Setup
% kgrid (pixel grid and time)
Nx = 128; % number of grid points in the x (row) direction
Ny = 128; % number of grid points in the y (column) direction
dx = 50e-6; % grid point spacing in the x direction [m]
dy = 50e-6; % grid point spacing in the y direction [m]
kgrid = kWaveGrid(Nx, dx, Ny, dy);


% medium (acoustic properties, environment)
medium.sound_speed = 1480 * ones(Nx,Ny); % constant medium
medium.density = 1040;

% source (initial pressure, true picture)
disc1_x_pos = 75; % [grid points]
disc1_y_pos = 50; % [grid points]
disc1_radius = 10; % [grid points]
disc1_mag = 3; % [Pa]
disc1 = disc1_mag*makeDisc(Nx, Ny, disc1_x_pos, disc1_y_pos, disc1_radius);

disc2_x_pos = 30; % [grid points]
disc2_y_pos = 90; % [grid points]
disc2_radius = 3; % [grid points]
disc2_mag = 5; % [Pa]
disc2 = disc2_mag*makeDisc(Nx, Ny, disc2_x_pos, disc2_y_pos, disc2_radius);

source.p0 = disc1 + disc2;

% sensor (transducer positions)
sensor_radius = 2.5e-3; % [m]
num_sensor_points = 32;
sensor.mask = makeCartCircle(sensor_radius, num_sensor_points);



%% run simulation
sensor_data = kspaceFirstOrder2D(kgrid, medium, source, sensor);

%% Reconstruction (Time Reversal)
% 1. Remove the original source (since we are trying to calculate it)
source = rmfield(source, 'p0');

% 2. Feed the recorded sensor data back in as a time-reversal source
sensor.time_reversal_boundary_data = sensor_data;

% 3. Run the simulation backward to reconstruct the initial pressure
p0_recon = kspaceFirstOrder2D(kgrid, medium, source, sensor);

% 4. Visualize the result
figure;
imagesc(p0_recon);
colormap(getColorMap);
title('Time Reversal Reconstruction (Baseline)');
axis image;