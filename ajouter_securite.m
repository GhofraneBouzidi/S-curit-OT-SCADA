%% ============================================================
%  ajouter_securite.m
%  Ajoute la ZONE "Attaque + Detection" (modele lineaire P+) dans
%  ton modele, SANS toucher au systeme/SCADA/GRAFCET existant.
%
%  AVANT de lancer :
%   1) Ouvre quadtank_scada
%   2) Fais : File -> Save As -> "projet_complet"  (une COPIE)
%   3) Avec projet_complet ouvert, lance ce script.
%% ============================================================
clear; clc;
mdl = 'projet_complet';
if ~bdIsLoaded(mdl)
    error('Ouvre d''abord "projet_complet" (copie de quadtank_scada), puis relance.');
end

%% matrices (dans l'espace de travail, pour les blocs)
T=[63.2 91.4 39.0 56.1]; A1=28;A2=32;A3=28;A4=32;
A=[-1/T(1) 0 A3/(A1*T(3)) 0; 0 -1/T(2) 0 A4/(A2*T(4)); 0 0 -1/T(3) 0; 0 0 0 -1/T(4)];
k1=3.14;k2=3.29;g1=0.43;g2=0.34;
B=[g1*k1/A1 0; 0 g2*k2/A2; 0 (1-g2)*k2/A3; (1-g1)*k1/A4 0];
v=[0;0;-1;0.9716];
Caug=[1 0 0 0; 0 1 0 0; 0 0 1 0];
L=[0.1144 0 0.0356; 0.0003 0.2312 0.0002; 0.0100 0 0.1041; 0.0017 0.6554 0.0011];
Aobs=A-L*Caug;
for nm={'A','B','v','Caug','Aobs'}, assignin('base',nm{1},eval(nm{1})); end

%% zone securite placee en bas (y > 520), sans gener l'existant
add=@(lib,name,pos) add_block(lib,[mdl '/' name],'Position',pos);
add_block('built-in/Note',[mdl '/ZONE_SECURITE'],'Position',[60 520], ...
    'Text','=== ZONE ATTAQUE + DETECTION (modele lineaire P+) ===');

% generateur d'attaque a(t)=w*exp(z0*t)
add('simulink/Sources/Clock','Clk2',[60 600 90 630]);
add('simulink/Math Operations/Gain','Gz0',[130 600 170 630]); set_param([mdl '/Gz0'],'Gain','0.012783');
add('simulink/Math Operations/Math Function','Exp2',[210 600 250 630]); set_param([mdl '/Exp2'],'Function','exp');
add('simulink/Math Operations/Gain','Gw',[290 595 330 635]);
set_param([mdl '/Gw'],'Gain','[0.5316;-0.4953]','Multiplication','Matrix(K*u)');

% procede lineaire : sortie = 4 etats  (montre attaque invisible/derive)
add('simulink/Continuous/State-Space','SysAtt',[390 580 500 650]);
set_param([mdl '/SysAtt'],'A','A','B','B','C','eye(4)','D','zeros(4,2)','X0','v');
add('simulink/Sinks/Scope','ScopeAtt',[560 595 600 635]);

% detecteur : dynamique d'erreur de l'observateur -> residu (3 sorties)
add('simulink/Continuous/State-Space','SysObs',[390 700 500 770]);
set_param([mdl '/SysObs'],'A','Aobs','B','B','C','Caug','D','zeros(3,2)','X0','v');
add('simulink/Sinks/Scope','ScopeRes',[560 715 600 755]);

%% cablage de la zone securite (interne, independant du systeme du haut)
Lk=@(s,d) add_line(mdl,s,d,'autorouting','on');
Lk('Clk2/1','Gz0/1'); Lk('Gz0/1','Exp2/1'); Lk('Exp2/1','Gw/1');
Lk('Gw/1','SysAtt/1'); Lk('SysAtt/1','ScopeAtt/1');
Lk('Gw/1','SysObs/1'); Lk('SysObs/1','ScopeRes/1');

save_system(mdl);
disp('Zone Attaque+Detection ajoutee dans "projet_complet".');
disp('Run -> ScopeAtt : h1,h2 plats, h3,h4 derivent | ScopeRes : le residu monte (detection).');
