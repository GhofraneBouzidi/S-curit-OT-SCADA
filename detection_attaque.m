%% ============================================================
%  detection_attaque.m
%  Detection de l'attaque a dynamique nulle sur le procede 4 cuves.
%  Methode 1 : on ajoute un capteur sur h3 (la derive devient visible).
%  Methode 2 : observateur d'etat + residu (le detecteur naif reste aveugle).
%  MATLAB de base, aucune toolbox requise (gain L deja calcule).
%% ============================================================
clear; clc; close all;

%% modele au point P+
T=[63.2 91.4 39.0 56.1]; A1=28;A2=32;A3=28;A4=32;
A=[-1/T(1) 0 A3/(A1*T(3)) 0; 0 -1/T(2) 0 A4/(A2*T(4));
    0 0 -1/T(3) 0; 0 0 0 -1/T(4)];
k1=3.14;k2=3.29;g1=0.43;g2=0.34;
B=[g1*k1/A1 0; 0 g2*k2/A2; 0 (1-g2)*k2/A3; (1-g1)*k1/A4 0];
z0=0.012783; v=[0;0;-1;0.9716]; w=[0.5316;-0.4953];

% sortie augmentee : on mesure h1, h2 ET h3 (capteur ajoute sur la cuve 3)
Caug=[1 0 0 0; 0 1 0 0; 0 0 1 0];

% gain de l'observateur (placement de poles, deja calcule -> pas de toolbox)
L=[0.1144 0       0.0356;
   0.0003 0.2312  0.0002;
   0.0100 0       0.1041;
   0.0017 0.6554  0.0011];

%% simulation : etat reel + erreur de l'observateur
dt=0.5; Tend=300; t=0:dt:Tend; N=numel(t);
dx=v; e=v; Acl=A-L*Caug;
H=zeros(N,4); Rn=zeros(N,1); Ynaif=zeros(N,1);
for i=1:N
    H(i,:)=dx.'; Ynaif(i)=abs(dx(1));   % residu naif = ce que voit h1
    Rn(i)=norm(Caug*e);                 % residu observateur
    a=w*exp(z0*t(i));
    dx=dx+dt*(A*dx+B*a);
    e =e +dt*(Acl*e+B*a);
end

%% Methode 1 : capteur ajoute sur h3
thr=2.0; i1=find(abs(H(:,3))>thr,1);
figure('Position',[150 400 760 380]); hold on; grid on;
plot(t,H(:,3),'c','LineWidth',2); plot(t,H(:,4),'m','LineWidth',2);
yline(thr,'r--'); yline(-thr,'r--');
xline(t(i1),'k:','LineWidth',1.5);
xlabel('Temps [s]'); ylabel('niveau [cm]');
title(sprintf('Methode 1 : capteur ajoute sur h3 -> ALARME a t=%.0f s',t(i1)));
legend('h3 (mesuree)','h4','seuil','alarme','Location','southwest');

%% Methode 2 : observateur + residu
thr2=1.0; i2=find(Rn>thr2,1);
figure('Position',[150 400 760 380]); hold on; grid on;
plot(t,Ynaif,'b','LineWidth',2); plot(t,Rn,'g','LineWidth',2);
yline(thr2,'r--'); xline(t(i2),'k:','LineWidth',1.5);
xlabel('Temps [s]'); ylabel('|residu|');
title(sprintf('Methode 2 : observateur + residu -> ALARME a t=%.0f s',t(i2)));
legend('residu NAIF (h1,h2) -> aveugle','residu OBSERVATEUR','seuil','alarme', ...
       'Location','northwest');

fprintf('Alarme methode 1 : t = %.0f s\n', t(i1));
fprintf('Alarme methode 2 : t = %.0f s\n', t(i2));
