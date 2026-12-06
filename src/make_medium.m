function medium = make_medium(kgrid, cfg, purpose)
%MAKE_MEDIUM  Acoustic medium for the simulation or for the reconstruction.
%
%   medium = make_medium(kgrid, cfg, 'sim')  -> the "true" medium used to generate data
%   medium = make_medium(kgrid, cfg, 'rec')  -> the medium the reconstruction assumes
%
%   Currently both are homogeneous. Planned extension (not implemented yet):
%   add air bubbles / other heterogeneities to the 'sim' medium only, as
%   Nx x Ny maps, e.g.
%       medium.sound_speed = c0 * ones(kgrid.Nx, kgrid.Ny);
%       medium.density     = rho0 * ones(kgrid.Nx, kgrid.Ny);
%       bubble = makeDisc(kgrid.Nx, kgrid.Ny, cx, cy, r);
%       medium.sound_speed(bubble == 1) = c_bubble;
%       medium.density(bubble == 1)     = rho_bubble;
%   kgrid is passed in for exactly that purpose. Note: the time step in
%   make_grids depends on the maximum sound speed of the medium.

switch purpose
    case 'sim'
        medium.sound_speed = cfg.medium.sound_speed;
    case 'rec'
        medium.sound_speed = cfg.medium.sound_speed_rec;
    otherwise
        error('make_medium: purpose must be ''sim'' or ''rec''.');
end
medium.density = cfg.medium.density;
end
