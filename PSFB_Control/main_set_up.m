close all
clear all

%% Battery Parameters

Ns = 20; % cells in series
Np = 6; % cells in parallel
SOC_min = 0; % starting SOC
SOC_max = 1; % Final SOC

Vmax_cell = 4.2; % V
Vmin_cell = 3; % V
Capacity_cell = 5; % Ah

Ichr_cell = 2.5; % max charging current for a cell

R0_cell = 4e-3; % R0 parameter for eq circuit of a cell
R1_cell = 2e-3; % R1 parameter for eq circuit of a cell
C1_cell = 1500; % C1 parameter for eq circuit of a cell

Vmin_bat = Ns * Vmin_cell;
Vmax_bat = Ns * Vmax_cell;
Ichr_bat = Np * Ichr_cell;
Capacity_bat = Np * Capacity_cell * 3600; % convert Ah cell to As bat
R0_bat = Ns/Np * R0_cell;
R1_bat = Ns/Np * R1_cell;
C1_bat = Np/Ns * C1_cell;
alpha = (Vmax_bat - Vmin_bat) / (SOC_max - SOC_min); % we asume OCV and SOC relation is linear



%% PSFB Parameters

Vmax_psfb = 100;
P_psfb = 1e3;

C_out = 450e-6;
L_out = 0;
R_out = 1e-3;

Imax_psfb = P_psfb / Vmax_bat;
if Imax_psfb > Ichr_bat
    Imax = Ichr_bat;
else
    Imax = Imax_psfb;
end


%% Plant Parameters

a = Capacity_bat * C1_bat * R1_bat;
b = Capacity_bat;
c = Capacity_bat * C1_bat * R1_bat * R0_bat;
d = Capacity_bat * R0_bat + Capacity_bat * R1_bat + alpha * C1_bat * R1_bat;
e = alpha;