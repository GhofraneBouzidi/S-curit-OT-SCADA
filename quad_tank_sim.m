%% ============================================================
%  QUADRUPLE-TANK PROCESS  +  2 PI CONTROLLERS  (MIMO 2x2)
%  Johansson's benchmark process. Nonlinear model, simple MATLAB.
%  Controls the levels of Tank 1 and Tank 2 with Pump 1 and Pump 2.
%% ============================================================

clear; clc; close all;

%% 1) PROCESS PARAMETERS (Johansson, operating point P- : minimum phase)
A   = [28 32 28 32];              % tank cross-sections A1..A4  [cm^2]
a   = [0.071 0.057 0.071 0.057];  % outlet holes      a1..a4   [cm^2]
g   = 981;                        % gravity                     [cm/s^2]
k   = [3.33 3.35];                % pump constants k1,k2        [cm^3/Vs]
gamma = [0.70 0.60];              % valve ratios gamma1,gamma2  (in ]0,1[)
vmax = 10;                        % max pump voltage            [V]
% NOTE: gamma1+gamma2 = 1.30  -> in ]1,2[  -> MINIMUM PHASE.
%       choose gamma1+gamma2 in ]0,1[ (e.g. 0.43+0.34) -> NON-minimum phase.

%% 2) SIMULATION SETTINGS
dt = 0.1; Tend = 800; t = 0:dt:Tend; N = length(t);

%% 3) SETPOINTS (desired levels for Tank 1 and Tank 2)   [cm]
SP1 = 12.4; SP2 = 12.7;

%% 4) PI CONTROLLER GAINS (decentralized: u1->h1, u2->h2)
Kp = 3.0; Ki = 0.05;

%% 5) MEMORY
h  = zeros(4, N);   % levels h1..h4
v  = zeros(2, N);   % pump voltages v1,v2 (control signals)
I1 = 0; I2 = 0;     % integrators
h(:,1) = [0;0;0;0]; % start empty

%% 6) MAIN LOOP (Euler integration of the nonlinear model)
for n = 1:N-1
    h1=h(1,n); h2=h(2,n); h3=h(3,n); h4=h(4,n);

    % ----- 2 PI controllers -----
    e1 = SP1 - h1;   e2 = SP2 - h2;
    v1 = Kp*e1 + Ki*I1;
    v2 = Kp*e2 + Ki*I2;
    % saturation 0..vmax + anti-windup (integrate only if not saturated)
    v1s = min(max(v1,0),vmax);   v2s = min(max(v2,0),vmax);
    if v1s==v1, I1 = I1 + e1*dt; end
    if v2s==v2, I2 = I2 + e2*dt; end
    v(:,n) = [v1s; v2s];

    % ----- quadruple-tank nonlinear model -----
    dh1 = -a(1)/A(1)*sqrt(2*g*h1) + a(3)/A(1)*sqrt(2*g*h3) + gamma(1)*k(1)*v1s/A(1);
    dh2 = -a(2)/A(2)*sqrt(2*g*h2) + a(4)/A(2)*sqrt(2*g*h4) + gamma(2)*k(2)*v2s/A(2);
    dh3 = -a(3)/A(3)*sqrt(2*g*h3) + (1-gamma(2))*k(2)*v2s/A(3);
    dh4 = -a(4)/A(4)*sqrt(2*g*h4) + (1-gamma(1))*k(1)*v1s/A(4);

    h(:,n+1) = max(h(:,n) + [dh1;dh2;dh3;dh4]*dt, 0);
end
v(:,N) = v(:,N-1);

%% 7) PLOTS
figure('Name','Quadruple-Tank + PI control','Position',[200 150 900 600]);

subplot(2,1,1); hold on; grid on;
plot(t, h(1,:), 'b', 'LineWidth',1.5);
plot(t, h(2,:), 'r', 'LineWidth',1.5);
plot(t, h(3,:), 'c--','LineWidth',1.0);
plot(t, h(4,:), 'm--','LineWidth',1.0);
yline(SP1,'b:'); yline(SP2,'r:');
xlabel('Time [s]'); ylabel('Level [cm]');
title('Tank levels  (h1, h2 controlled ; h3, h4 upper tanks)');
legend('h1','h2','h3','h4','Location','best');

subplot(2,1,2); hold on; grid on;
plot(t, v(1,:), 'b','LineWidth',1.5);
plot(t, v(2,:), 'r','LineWidth',1.5);
xlabel('Time [s]'); ylabel('Pump voltage [V]');
title('Control signals (Pump 1, Pump 2)');
legend('v1','v2','Location','best');
