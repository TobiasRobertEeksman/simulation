function [kgrid_sim, kgrid_rec] = make_grids(cfg)
%MAKE_GRIDS  Fine simulation grid and coarse reconstruction grid, sharing one time axis.
%
%   Both grids cover the same physical square (cfg.domain.size). The time
%   step is chosen for the fine grid (the stricter CFL condition), and the
%   reconstruction grid uses exactly the same time samples, so the recorded
%   sensor data can be fed into the reconstruction directly.

N_sim = round(cfg.domain.size / cfg.grid.dx_sim);
N_rec = round(cfg.domain.size / cfg.grid.dx_rec);

kgrid_sim = kWaveGrid(N_sim, cfg.grid.dx_sim, N_sim, cfg.grid.dx_sim);
kgrid_rec = kWaveGrid(N_rec, cfg.grid.dx_rec, N_rec, cfg.grid.dx_rec);

% Time axis: fastest sound speed decides the stable time step
c_max = max(cfg.medium.sound_speed, cfg.medium.sound_speed_rec);
if isempty(cfg.grid.t_end)
    kgrid_sim.makeTime(c_max, cfg.grid.cfl);
else
    kgrid_sim.makeTime(c_max, cfg.grid.cfl, cfg.grid.t_end);
end
kgrid_rec.setTime(kgrid_sim.Nt, kgrid_sim.dt);
end
