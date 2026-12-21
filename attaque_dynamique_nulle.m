%% ============================================================
%  attaque_dynamique_nulle.m
%  Calcule et simule l'attaque a dynamique nulle (Zero-Dynamics Attack)
%  sur le procede a 4 cuves, au point P+ (phase NON-minimale).
%  Lance ce script (Run) -> il affiche les zeros, l'attaque, et la courbe.
%  (MATLAB de base, aucune toolbox requise.)
%% ============================================================
clear; clc; close all;

%% 1) Modele linearise au point P+ (non-minimum phase)
T  = [63.2 91.4 39.0 56.1];              % constantes de temps [s]
A1=28; A2=32; A3=28; A4=32;
A = [ -1/T(1)   0        A3/(A1*T(3))  0;
       0      -1/T(2)    0            A4/(A2*T(4));
       0       0        -1/T(3)        0;
       0       0         0           -1/T(4) ];
k1=3.14; k2=3.29; g1=0.43; g2=0.34;      % pompes et vannes (g1+g2=0.77<1)
B = [ g1*k1/A1      0;
      0             g2*k2/A2;
      0            (1-g2)*k2/A3;
     (1-g1)*k1/A4   0 ];
C = [1 0 0 0; 0 1 0 0];
D = zeros(2,2);
n = 4; m = 2; p = 2;

%% 2) Zeros invariants (valeurs propres generalisees du faisceau systeme)
M = [A B; C D];
N = [eye(n) zeros(n,m); zeros(p,n) zeros(p,m)];
zz = eig(M,N);
zz = zz(isfinite(zz));
disp('Zeros invariants :'); disp(zz);

% zero instable (partie reelle positive)
z0 = real(zz(real(zz) > 0));
z0 = z0(1);
fprintf('Zero INSTABLE utilise : z0 = %.5f\n', z0);

%% 3) Direction de l'attaque (noyau de la matrice de Rosenbrock en z0)
R  = [z0*eye(n)-A, -B; C, D];
ns = null(R);
vec = ns(:,1); vec = vec / max(abs(vec));
v = vec(1:n);     % direction de l'etat
w = vec(n+1:end); % direction de l'entree (le signal d'attaque)
disp('v (etat) ='); disp(v.');
disp('w (entree) ='); disp(w.');
fprintf('Verif  C*v = [%.3g %.3g]  (doit etre ~0 => sortie invisible)\n', C*v);

%% 4) Simulation de l'attaque :  dx'' = A dx + B a(t),  a(t)=w e^{z0 t},  dx(0)=v
dt = 0.5; Tend = 300; t = 0:dt:Tend; Nn = numel(t);
dx = v; H = zeros(Nn,4); Y = zeros(Nn,2);
f = @(x,tt) A*x + B*(w*exp(z0*tt));
for i = 1:Nn
    H(i,:) = dx.';  Y(i,:) = (C*dx).';
    k1_=f(dx,t(i));            k2_=f(dx+0.5*dt*k1_,t(i)+0.5*dt);
    k3_=f(dx+0.5*dt*k2_,t(i)+0.5*dt); k4_=f(dx+dt*k3_,t(i)+dt);
    dx = dx + dt/6*(k1_+2*k2_+2*k3_+k4_);
end

%% 5) Courbes
figure('Position',[200 150 850 650]);
subplot(2,1,1); hold on; grid on;
plot(t,Y(:,1),'b','LineWidth',2); plot(t,Y(:,2),'r','LineWidth',2);
ylim([-1 1]); ylabel('deviation [cm]');
title('Sorties MESUREES (ce que voit le SCADA) - restent a ZERO : attaque INVISIBLE');
legend('\delta y_1','\delta y_2','Location','northwest');

subplot(2,1,2); hold on; grid on;
plot(t,H(:,1),'b','LineWidth',2); plot(t,H(:,2),'r','LineWidth',2);
plot(t,H(:,3),'c--','LineWidth',2); plot(t,H(:,4),'m--','LineWidth',2);
xlabel('Temps [s]'); ylabel('deviation [cm]');
title('Etats INTERNES reels - h3, h4 DERIVENT (degats caches)');
legend('\delta h_1 (mesuree)','\delta h_2 (mesuree)', ...
       '\delta h_3 (NON mesuree)','\delta h_4 (NON mesuree)','Location','northwest');
