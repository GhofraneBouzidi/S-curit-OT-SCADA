%% ============================================================
%  construire_modele.m
%  Construit AUTOMATIQUEMENT le modele Simulink complet :
%     4 cuves (fourtank) + 2 correcteurs PI + GRAFCET + scopes.
%  Lance ce script (Run). Un modele "quadtank_full" se cree et s'ouvre.
%  (Le tableau de bord SCADA n'est pas inclus : a ajouter a la main si besoin.)
%% ============================================================

mdl = 'quadtank_full';
if bdIsLoaded(mdl), close_system(mdl,0); end
new_system(mdl); open_system(mdl);

add = @(lib,name,pos) add_block(lib,[mdl '/' name],'Position',pos);

%% ---------- blocs ----------
% procede
add('simulink/User-Defined Functions/MATLAB Function','fourtank',[360 80 470 180]);
add('simulink/Continuous/Integrator','Integ',[520 110 560 150]);
set_param([mdl '/Integ'],'InitialCondition','[0;0;0;0]');
add('simulink/Signal Routing/Demux','Demux',[610 70 620 190]);
set_param([mdl '/Demux'],'Outputs','4');

% consignes + correcteurs
add('simulink/Sources/Constant','SP1',[30 60 70 90]);   set_param([mdl '/SP1'],'Value','12.4');
add('simulink/Sources/Constant','SP2',[30 170 70 200]); set_param([mdl '/SP2'],'Value','12.7');
add('simulink/Math Operations/Sum','Sum1',[120 60 140 90]);  set_param([mdl '/Sum1'],'Inputs','+-');
add('simulink/Math Operations/Sum','Sum2',[120 170 140 200]);set_param([mdl '/Sum2'],'Inputs','+-');
add('simulink/Continuous/PID Controller','PID1',[180 50 240 100]);
add('simulink/Continuous/PID Controller','PID2',[180 160 240 210]);
for b = {'PID1','PID2'}
    set_param([mdl '/' b{1}],'Controller','PI','P','3','I','0.05', ...
        'LimitOutput','on','UpperSaturationLimit','10','LowerSaturationLimit','0', ...
        'AntiWindupMode','clamping');
end
add('simulink/Signal Routing/Mux','Muxv',[290 70 300 200]); set_param([mdl '/Muxv'],'Inputs','2');

% vannes gamma
add('simulink/Sources/Constant','g1',[30 300 70 330]); set_param([mdl '/g1'],'Value','0.70');
add('simulink/Sources/Constant','g2',[30 360 70 390]); set_param([mdl '/g2'],'Value','0.60');
add('simulink/Signal Routing/Mux','Muxg',[120 300 130 390]); set_param([mdl '/Muxg'],'Inputs','2');

% scope des niveaux
add('simulink/Signal Routing/Mux','Muxs',[700 60 710 120]); set_param([mdl '/Muxs'],'Inputs','2');
add('simulink/Sinks/Scope','ScopeH',[760 70 800 110]);

% GRAFCET
add('simulink/User-Defined Functions/MATLAB Function','grafcet',[470 290 590 410]);
add('simulink/Sources/Constant','Dcy',[360 300 400 330]); set_param([mdl '/Dcy'],'Value','1');
add('simulink/Sources/Constant','Au', [360 360 400 390]); set_param([mdl '/Au'],'Value','0');
add('simulink/Signal Routing/Mux','Muxo',[660 300 670 410]); set_param([mdl '/Muxo'],'Inputs','4');
add('simulink/Sinks/Scope','ScopeG',[720 330 760 370]);

%% ---------- code des 2 blocs MATLAB Function ----------
code_ft = strjoin({ ...
'function dh = fourtank(h, v, gamma)', ...
'A = [28 32 28 32];  a = [0.071 0.057 0.071 0.057];  g = 981;  k = [3.33 3.35];', ...
'h = max(h,0);  dh = zeros(4,1);', ...
'dh(1) = -a(1)/A(1)*sqrt(2*g*h(1)) + a(3)/A(1)*sqrt(2*g*h(3)) + gamma(1)*k(1)*v(1)/A(1);', ...
'dh(2) = -a(2)/A(2)*sqrt(2*g*h(2)) + a(4)/A(2)*sqrt(2*g*h(4)) + gamma(2)*k(2)*v(2)/A(2);', ...
'dh(3) = -a(3)/A(3)*sqrt(2*g*h(3)) + (1-gamma(2))*k(2)*v(2)/A(3);', ...
'dh(4) = -a(4)/A(4)*sqrt(2*g*h(4)) + (1-gamma(1))*k(1)*v(1)/A(4);', ...
}, newline);

code_gr = strjoin({ ...
'function [Rempl, Reg, Alm, step] = grafcet(Dcy, Au, h1, h2)', ...
'persistent X0 X1 X2 X3', ...
'if isempty(X0)', ...
'    X0 = true; X1 = false; X2 = false; X3 = false;', ...
'end', ...
'dcy = Dcy > 0.5;   au = Au > 0.5;', ...
'b1  = (h1 >= 12) && (h2 >= 12);', ...
'sh  = (h1 >= 20) || (h2 >= 20);', ...
'sb  = (h1 < 18)  && (h2 < 18);', ...
'CF1 = X0 && dcy;  CF2 = X1 && b1;  CF3 = X2 && sh;  CF4 = X3 && sb;  CF5 = X2 && au;', ...
'nX0 = (CF5 || X0) && ~CF1;', ...
'nX1 = (CF1 || X1) && ~CF2;', ...
'nX2 = (CF2 || CF4 || X2) && ~(CF3 || CF5);', ...
'nX3 = (CF3 || X3) && ~CF4;', ...
'X0 = nX0; X1 = nX1; X2 = nX2; X3 = nX3;', ...
'Rempl = double(X1);  Reg = double(X2);  Alm = double(X3);', ...
'step  = double(1*X1 + 2*X2 + 3*X3);', ...
}, newline);

sf = sfroot;
sf.find('-isa','Stateflow.EMChart','Path',[mdl '/fourtank']).Script = code_ft;
sf.find('-isa','Stateflow.EMChart','Path',[mdl '/grafcet']).Script = code_gr;

%% ---------- cablage ----------
L = @(s,d) add_line(mdl,s,d,'autorouting','on');
% boucle procede
L('fourtank/1','Integ/1');
L('Integ/1','fourtank/1');     % retour d'etat h
L('Integ/1','Demux/1');
% commande voie 1
L('SP1/1','Sum1/1');  L('Demux/1','Sum1/2');  L('Sum1/1','PID1/1');  L('PID1/1','Muxv/1');
% commande voie 2
L('SP2/1','Sum2/1');  L('Demux/2','Sum2/2');  L('Sum2/1','PID2/1');  L('PID2/1','Muxv/2');
L('Muxv/1','fourtank/2');
% gamma
L('g1/1','Muxg/1');  L('g2/1','Muxg/2');  L('Muxg/1','fourtank/3');
% scope niveaux
L('Demux/1','Muxs/1');  L('Demux/2','Muxs/2');  L('Muxs/1','ScopeH/1');
% grafcet
L('Dcy/1','grafcet/1');  L('Au/1','grafcet/2');
L('Demux/1','grafcet/3');  L('Demux/2','grafcet/4');
L('grafcet/1','Muxo/1');  L('grafcet/2','Muxo/2');  L('grafcet/3','Muxo/3');  L('grafcet/4','Muxo/4');
L('Muxo/1','ScopeG/1');

%% ---------- solveur ----------
set_param(mdl,'Solver','ode23t','StopTime','2000');
save_system(mdl);
disp('Modele "quadtank_full" construit. Appuie sur Run.');
