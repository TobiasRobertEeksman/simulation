function [mask, setups] = make_sensor(sensor_cfg)
%MAKE_SENSOR  Detector positions and the sensor setups that use them.
%
%   [mask, setups] = make_sensor(sensor_cfg)
%
%   mask   : 2 x M matrix of candidate detector positions [x; y] in metres
%            (k-Wave convention: x = rows, y = columns, origin at the grid
%            centre). Used as sensor.mask for the ONE forward simulation.
%   setups : struct array with fields
%              name : label for plots
%              idx  : which columns of mask (and rows of the sensor data)
%                     this setup uses
%
%   Geometry: the half circle has N = sensor_cfg.num_sensors detectors at
%   angles theta_k = k*pi/(N-1), k = 0..N-1 (end points included), i.e.
%   spacing d = pi*R/(N-1). The full-circle reference uses the same
%   spacing, theta_k = k*pi/(N-1), k = 0..2N-3, i.e. 2(N-1) detectors.
%   Its first N detectors are exactly the half circle.
%
%   Selecting columns of a candidate set is also how sparse / random sensor
%   subsets will be handled later (compressed sensing experiments).

N = sensor_cfg.num_sensors;
R = sensor_cfg.radius;

if sensor_cfg.compare_full
    mask = makeCartCircle(R, 2*(N-1), [0, 0], 2*pi);
else
    mask = makeCartCircle(R, N, [0, 0], pi);
end

% optional rotation of the whole array around the centre
a = sensor_cfg.rotation;
if a ~= 0
    mask = [cos(a), -sin(a); sin(a), cos(a)] * mask;
end

setups = struct('name', 'half circle', 'idx', 1:N);
if sensor_cfg.compare_full
    setups(2) = struct('name', 'full circle', 'idx', 1:size(mask, 2));
end
end
