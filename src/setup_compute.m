function cfg = setup_compute(cfg)
%SETUP_COMPUTE  Choose CPU or GPU for the k-Wave simulations.
%
%   cfg = setup_compute(cfg) sets cfg.sim.data_cast to 'gpuArray-single'
%   if cfg.sim.use_gpu is true and a working GPU is found, otherwise to
%   'single' (CPU).
%
%   The laptop's RTX 5050 (compute capability 12.0) is newer than the CUDA
%   libraries shipped with MATLAB R2024b, so CUDA forward compatibility has
%   to be switched on. The first time, MATLAB recompiles its GPU libraries
%   (takes several minutes, then cached).

cfg.sim.data_cast = 'single';
if ~cfg.sim.use_gpu
    fprintf('Compute: CPU (use_gpu = false)\n');
    return
end

try
    parallel.gpu.enableCUDAForwardCompatibility(true);
    warning('off', 'parallel:gpu:device:DeviceDeprecated');
    g = gpuDevice;
    cfg.sim.data_cast = 'gpuArray-single';
    fprintf('Compute: GPU (%s, %.1f GB)\n', g.Name, g.TotalMemory / 1e9);
catch err
    fprintf('Compute: CPU (no usable GPU: %s)\n', err.message);
end
end
