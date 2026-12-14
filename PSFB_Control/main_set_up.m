close all
clear all
%% Simulation Parameters
tsim = 10; % time simulation

flag_cap = true; % change the capacity to charge in tsim
t_charge = 7; % time to get full charge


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

Vnom_psfb_in = 400;
Vmax_psfb = 100;
P_psfb = 1e3;

C_out = 450e-6;
L_out = 10e-6;
R_out = 1e-3;

N1 = 10; % winding primary
N2 = 3; % winding secondary
ratio_V = N2/N1;

Imax_psfb = P_psfb / Vmax_bat;

if Imax_psfb > Ichr_bat
    Imax = Ichr_bat;
else
    Imax = Imax_psfb;
end

if flag_cap == true
    Capacity_bat = t_charge * Imax;
end

%% Plant Parameters

a = Capacity_bat * C1_bat * R1_bat;
b = Capacity_bat;
c = Capacity_bat * C1_bat * R1_bat * R0_bat;
d = Capacity_bat * R0_bat + Capacity_bat * R1_bat + alpha * C1_bat * R1_bat;
e = alpha;


%% Bode of the Plant
% s = tf('s');
% 
% Gd = tf(Vmax_psfb);
% Gl = 1 / (R_out + L_out * s);
% Gc = 1 / (C_out * s);
% Gb = (a*s^2 + b*s) / (c*s^2 + d*s + e);
% 
% 
% Gd.InputName  = 'Duty';
% Gd.OutputName = 'Vpsfb';
% 
% Gl.InputName = 'e_L';
% Gl.OutputName = 'Ipsfb';
% 
% Gc.InputName = 'e_C';
% Gc.OutputName = 'Vb';
% 
% Gb.InputName = 'e_B';
% Gb.OutputName = 'Ib';
% 
% S1 = sumblk('e_L = Vpsfb - Vb');
% S2 = sumblk('e_C = Ipsfb - Ib');
% S3 = sumblk('e_B = Vb - Vmin');
% 
% 
% G_complete = connect(Gd, Gl, Gc, Gb, S1, S2, S3, ...
%                      {'Duty','Vmin'}, {'Vb','Ib'});
% 
% [A,B,C,D] = ssdata(ss(G_complete));
% Vmin = Vmin_bat;
% 
% G_plant = ss(A, B(:,1), C, D(:,1));
% 
% G_plant.Offsets = struct( ...
%     'u',  0, ...
%     'x',  zeros(size(A,1),1), ...
%     'dx', B(:,2)*Vmin, ...
%     'y',  D(:,2)*Vmin);
% 
% G_plant.InputName  = 'Duty';
% G_plant.OutputName = {'Vb','Ib'};
% 
% G_voltage = minreal(tf(G_plant(1,1)));
% G_current = minreal(tf(G_plant(2,1)));
% 
% figure;
% bode(G_voltage);
% title('Vbat / Duty');
% grid on;
% 
% figure;
% bode(G_current);
% title('Ibat / Duty');
% grid on;
% 
% figure;
% bode(G_voltage,'b',G_current,'r');
% legend('Voltage plant','Current plant');
% grid on;


%% Parallel Controller Parameters
w_c = 2 * pi * 40000;

kp_i_p = w_c * L_out / Vmax_psfb;
ki_i_p = w_c * (R_out + R0_bat) / Vmax_psfb;
kd_i_p = 0;

kp_v_p = w_c * C_out / Vmax_psfb;
ki_v_p = w_c / R0_bat / Vmax_psfb;
kd_v_p = 0;


%% Series Controller Parameters

w_vloop = 2 * pi * 4000;
w_iloop = 2 * pi * 40000;
damping_vloop = 0.7;

kp_i_s = w_iloop * L_out / Vmax_psfb;
ki_i_s = w_iloop * (R_out + R0_bat) / Vmax_psfb;
kd_i_s = 0;

kp_v_s = 2 * damping_vloop * w_vloop * C_out;
ki_v_s = w_vloop^2 * C_out;
kd_v_s = 0;


