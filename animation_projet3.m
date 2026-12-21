function animation_projet3
%% ============================================================
%  animation_projet3.m  -  Procede 4 cuves (schema propre, croise)
%  Pompe 1 -> Cuve 1 (g1) ET Cuve 4 (1-g1)  |  Pompe 2 -> Cuve 2 (g2) ET Cuve 3 (1-g2)
%  Cuve 3 -> Cuve 1 , Cuve 4 -> Cuve 2 (gravite).  Mesures : h1, h2.
%% ============================================================
z0=0.012783; v=[0;0;-1;0.9716];
h0=[12.6;13.0;4.8;4.9]; Hmax=25; seuil=3;
t_att=45; Tend=220; dt=0.6; tv=0:dt:Tend; Nf=numel(tv);

% cuves : [xleft base Hd], largeur w
w=1.4;
Tk=[1.5 2.4 2.2;   % T1 (bas-gauche)
    7.1 2.4 2.2;   % T2 (bas-droite)
    1.5 5.9 1.9;   % T3 (haut-gauche)
    7.1 5.9 1.9];  % T4 (haut-droite)
cxL=2.2; cxR=7.8;

f=figure('Name','Procede 4 cuves (schema propre)','Color',[0.10 0.11 0.15],'Position',[80 50 1200 710]);
ax=axes('Parent',f,'Position',[0.02 0.15 0.66 0.82]); hold(ax,'on');
axis(ax,[0 10 0 10]); axis(ax,'off');

% reservoir
rectangle('Parent',ax,'Position',[0.5 0.2 9 0.75],'FaceColor',[0.10 0.33 0.58],'EdgeColor','w','LineWidth',1.2);
text(ax,5,0.57,'Reservoir','Color','w','HorizontalAlignment','center','FontSize',9);

% tuyaux (polylignes) : feeds croises + drains + sorties
pipes={ [4.5 1.77;4.5 2.3;4.5 5.0;2.0 5.0;2.0 4.6];   %1 P1->T1 (g1)
        [4.5 2.3;4.5 8.7;7.8 8.7;7.8 7.8];            %2 P1->T4 (1-g1) CROISE
        [5.5 1.77;5.5 2.3;5.5 5.0;8.0 5.0;8.0 4.6];   %3 P2->T2 (g2)
        [5.5 2.3;5.5 9.1;2.2 9.1;2.2 7.8];            %4 P2->T3 (1-g2) CROISE
        [2.4 5.9;2.4 4.6];                             %5 T3->T1
        [7.6 5.9;7.6 4.6];                             %6 T4->T2
        [2.2 2.4;2.2 0.95];                            %7 T1->reservoir
        [7.8 2.4;7.8 0.95] };                          %8 T2->reservoir
for i=1:numel(pipes), P=pipes{i}; plot(ax,P(:,1),P(:,2),'Color',[0.45 0.45 0.5],'LineWidth',3); end
plot(ax,[4.5 4.5],[0.95 1.13],'Color',[0.45 0.45 0.5],'LineWidth',3);
plot(ax,[5.5 5.5],[0.95 1.13],'Color',[0.45 0.45 0.5],'LineWidth',3);

% petits labels de croisement
text(ax,6.6,8.95,'P1 \rightarrow Cuve 4','Color',[0.7 0.8 1],'FontSize',8);
text(ax,3.4,9.35,'P2 \rightarrow Cuve 3','Color',[0.7 0.8 1],'FontSize',8);

% vannes
for xv=[4.5 5.5], rectangle('Parent',ax,'Position',[xv-0.14 2.16 0.28 0.28],'FaceColor',[1 0.85 0.2],'EdgeColor','k'); end
text(ax,4.05,2.3,'\gamma_1','Color','w','FontSize',11); text(ax,5.9,2.3,'\gamma_2','Color','w','FontSize',11);

% cuves + eau + labels internes
nm={'Cuve 1','Cuve 2','Cuve 3','Cuve 4'};
for i=1:4
    x=Tk(i,1); yb=Tk(i,2); Hd=Tk(i,3);
    plot(ax,[x x],[yb yb+Hd],'w','LineWidth',2.5); plot(ax,[x+w x+w],[yb yb+Hd],'w','LineWidth',2.5);
    plot(ax,[x x+w],[yb yb],'w','LineWidth',2.5);
    Wt(i)=rectangle('Parent',ax,'Position',[x yb w 0.01],'FaceColor',[0.15 0.55 1],'EdgeColor','none');
    text(ax,x+w/2,yb+Hd-0.25,nm{i},'Color','w','HorizontalAlignment','center','FontSize',8,'FontWeight','bold');
    Lv(i)=text(ax,x+w/2,yb+Hd*0.45,'','Color',[1 1 1],'HorizontalAlignment','center','FontWeight','bold','FontSize',11);
end

% pompes
P1=rectangle('Parent',ax,'Position',[4.5-0.32 1.13 0.64 0.64],'Curvature',[1 1],'FaceColor',[0.2 0.8 0.3],'EdgeColor','w','LineWidth',1.5);
P2=rectangle('Parent',ax,'Position',[5.5-0.32 1.13 0.64 0.64],'Curvature',[1 1],'FaceColor',[0.2 0.8 0.3],'EdgeColor','w','LineWidth',1.5);
text(ax,4.5,0.95,'Pompe 1','Color',[0.8 1 0.8],'HorizontalAlignment','center','FontSize',8);
text(ax,5.5,0.95,'Pompe 2','Color',[0.8 1 0.8],'HorizontalAlignment','center','FontSize',8);

% capteurs (cotes exterieurs)
stub=@(x1,y1,x2,y2) plot(ax,[x1 x2],[y1 y2],'Color',[0.7 0.7 0.7],'LineWidth',1);
Cs(1)=rectangle('Parent',ax,'Position',[0.85 3.1 0.4 0.4],'Curvature',[.3 .3],'FaceColor',[0.2 0.8 0.3],'EdgeColor','w'); stub(1.25,3.3,1.5,3.3);
text(ax,1.05,2.85,'capteur h_1','Color',[0.7 1 0.7],'FontSize',8,'HorizontalAlignment','center');
Cs(2)=rectangle('Parent',ax,'Position',[8.75 3.1 0.4 0.4],'Curvature',[.3 .3],'FaceColor',[0.2 0.8 0.3],'EdgeColor','w'); stub(8.5,3.3,8.75,3.3);
text(ax,8.95,2.85,'capteur h_2','Color',[0.7 1 0.7],'FontSize',8,'HorizontalAlignment','center');
Cs(3)=rectangle('Parent',ax,'Position',[0.85 6.5 0.4 0.4],'Curvature',[.3 .3],'FaceColor',[1 0.85 0.2],'EdgeColor','w'); stub(1.25,6.7,1.5,6.7);
text(ax,1.1,6.25,'capteur AJOUTE h_3','Color',[1 0.9 0.4],'FontSize',7,'HorizontalAlignment','center');

% attaquant
Atk=text(ax,5,9.7,'','Color',[1 0.3 0.3],'HorizontalAlignment','center','FontSize',12,'FontWeight','bold');

% droplets sur feeds + drains
pf=[1 2 3 4 5 6]; Ndrop=2; drops=cell(numel(pf),1);
for ii=1:numel(pf)
    for j=1:Ndrop, drops{ii}(j)=plot(ax,NaN,NaN,'o','MarkerSize',5,'MarkerFaceColor',[0.3 0.7 1],'MarkerEdgeColor','none'); end
end

% panneau droit
axT=axes('Parent',f,'Position',[0.72 0.55 0.26 0.40]); hold(axT,'on'); grid(axT,'on');
set(axT,'Color',[0.16 0.16 0.2],'XColor','w','YColor','w');
l1=animatedline(axT,'Color',[0.2 0.6 1],'LineWidth',2); l2=animatedline(axT,'Color',[0.1 0.4 1],'LineWidth',2);
l3=animatedline(axT,'Color',[1 0.6 0.2],'LineWidth',2,'LineStyle','--'); l4=animatedline(axT,'Color',[1 0.3 0.2],'LineWidth',2,'LineStyle','--');
axis(axT,[0 Tend 0 Hmax]); title(axT,'Tendance','Color','w'); legend(axT,{'h1','h2','h3','h4'},'TextColor','w','FontSize',7,'Location','northwest');
tScada=uicontrol('Style','text','Units','normalized','Position',[0.72 0.40 0.26 0.12],'BackgroundColor',[0.08 0.3 0.5],'ForegroundColor','w','FontSize',12,'FontWeight','bold','HorizontalAlignment','left','String','');
tDet=uicontrol('Style','text','Units','normalized','Position',[0.72 0.32 0.26 0.06],'BackgroundColor',[0.2 0.6 0.2],'ForegroundColor','w','FontSize',12,'FontWeight','bold','String','DETECTEUR : OK');
tNarr=uicontrol('Style','text','Units','normalized','Position',[0.02 0.02 0.96 0.09],'BackgroundColor',[0.10 0.11 0.15],'ForegroundColor',[1 0.9 0.3],'FontSize',13,'FontWeight','bold','String','');

phase=0;
for k=1:Nf
    t=tv(k);
    if t<t_att, dx=zeros(4,1); else, dx=v*exp(z0*(t-t_att)); end
    h=h0+dx; hd=min(max(h,0),Hmax);
    for i=1:4
        set(Wt(i),'Position',[Tk(i,1) Tk(i,2) w max(hd(i)/Hmax*Tk(i,3),0.001)]);
        set(Lv(i),'String',sprintf('%.1f',h(i)));
    end
    addpoints(l1,t,min(h(1),Hmax)); addpoints(l2,t,min(h(2),Hmax));
    addpoints(l3,t,min(max(h(3),0),Hmax)); addpoints(l4,t,min(h(4),Hmax));
    phase=phase+0.05;
    for ii=1:numel(pf)
        P=pipes{pf(ii)};
        for j=1:Ndrop, s=mod(phase+(j-1)/Ndrop,1); p=pathpt(P,s); set(drops{ii}(j),'XData',p(1),'YData',p(2)); end
    end
    cp=[0.2 0.8 0.3]*(0.7+0.3*mod(k,2)); set(P1,'FaceColor',cp); set(P2,'FaceColor',cp);
    set(tScada,'String',sprintf('ECRAN SCADA\n  Cuve 1 : %.1f cm\n  Cuve 2 : %.1f cm',h(1),h(2)));
    if abs(dx(3))>seuil || abs(dx(4))>seuil
        set(tDet,'String','DETECTEUR : ALARME !','BackgroundColor',[0.9 0.2 0.2]); set(Cs(3),'FaceColor',[1 0.2 0.2]);
    else
        set(tDet,'String','DETECTEUR : OK','BackgroundColor',[0.2 0.6 0.2]); set(Cs(3),'FaceColor',[1 0.85 0.2]);
    end
    if t<t_att
        set(Atk,'String',''); set(P1,'EdgeColor','w'); set(P2,'EdgeColor','w');
        set(tNarr,'String','FONCTIONNEMENT NORMAL : P1 alimente Cuve 1 (gamma1) et Cuve 4 (1-gamma1) ; P2 alimente Cuve 2 et Cuve 3.');
    elseif abs(dx(3))<=seuil && abs(dx(4))<=seuil
        set(Atk,'String','ATTAQUANT : injection a(t) sur les pompes'); set(P1,'EdgeColor',[1 0.3 0.3]); set(P2,'EdgeColor',[1 0.3 0.3]);
        set(tNarr,'String','ATTAQUE : l''ecran SCADA (h1,h2) ne bouge pas -> INVISIBLE pour l''operateur...');
    else
        set(Atk,'String','ATTAQUANT : injection a(t) sur les pompes'); set(P1,'EdgeColor',[1 0.3 0.3]); set(P2,'EdgeColor',[1 0.3 0.3]);
        set(tNarr,'String','DETECTION : h3/h4 (cachees) derivent -> le capteur ajoute + observateur LEVE L''ALARME.');
    end
    drawnow; pause(0.03);
end
end

function xy=pathpt(P,s)
    d=sqrt(sum(diff(P).^2,2)); cum=[0;cumsum(d)]; Lt=cum(end);
    if Lt==0, xy=P(1,:); return; end
    tg=s*Lt; seg=find(cum<=tg,1,'last'); if seg>=size(P,1), seg=size(P,1)-1; end
    r=(tg-cum(seg))/max(d(seg),eps); xy=P(seg,:)+r*(P(seg+1,:)-P(seg,:));
end
