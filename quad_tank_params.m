%% ============================================================
%  quad_tank_params.m  -  parametres du projet complet
%  >>> A executer AVANT de lancer le modele Simulink <<<
%% ============================================================

%% ---- SYSTEME : point de fonctionnement P- (phase MINIMALE) ----
gamma1 = 0.70;    gamma2 = 0.60;     % vannes  (somme = 1.30 > 1)
SP1    = 12.4;    SP2    = 12.7;     % consignes cuve 1 et 2 [cm]
Kp = 3.0;         Ki = 0.05;         % gains des 2 correcteurs PI
vmax = 10;                           % tension max pompe [V]

%% ---- ATTAQUE + DETECTION : modele lineaire au point P+ ----
% (utilise par les blocs State-Space de la zone securite)
T  = [63.2 91.4 39.0 56.1];          % constantes de temps a P+ [s]
A1=28; A2=32; A3=28; A4=32;
A = [-1/T(1) 0 A3/(A1*T(3)) 0;
      0 -1/T(2) 0 A4/(A2*T(4));
      0 0 -1/T(3) 0;
      0 0 0 -1/T(4)];
k1=3.14; k2=3.29; g1=0.43; g2=0.34;  % pompes et vannes a P+
B = [g1*k1/A1 0; 0 g2*k2/A2; 0 (1-g2)*k2/A3; (1-g1)*k1/A4 0];

v = [0; 0; -1; 0.9716];              % direction d'attaque (condition initiale)
Caug = [1 0 0 0; 0 1 0 0; 0 0 1 0];  % sortie augmentee (capteur ajoute sur h3)
L = [0.1144 0 0.0356; 0.0003 0.2312 0.0002; ...
     0.0100 0 0.1041; 0.0017 0.6554 0.0011];   % gain observateur
Aobs = A - L*Caug;                   % dynamique d'erreur de l'observateur

disp('Parametres charges (systeme + attaque/detection). Lance le modele Simulink.');
