clear all; clc; close all; 

%% Параметры для проверки результата

D1x2_to_1_snapshot = 0;
D1Comp_enable = 1;
PlotArrayEnable = 0;          %Рисовать элементы АР
D2_enable = 1;
%% Параметры 

Nx = 25; Ny = 25; % Размеры антенной решётки 
t = 0; % : 0.0001: 0.01; % Временная шкала 

Ampl = [1 0.5345]; % Амплитуда 
SignalFreq = [1000 1100]; % Частота сигнала (Гц)

ro = 0.99;      %Коэффициент взаимной корреляции
fi = [0 acosd(ro)] * pi / 180; %начальная фаза
%fi = 2 * pi * rand(size(Ampl));   %Случайная начальная фаза
Ampl = Ampl .* exp(1j * fi);      %Комплексная амплитуда

% Сигналы на временных отсчётах (нужны для усреднения при t из нескольких точек)
Signal = zeros(length(SignalFreq), length(t));
for k = 1:length(SignalFreq)
    Signal(k, :) = Ampl(k) .* exp(1j * 2*pi * SignalFreq(k) .* t);
end

% Углы прихода сигнала
Targets_x = [18.546, -11.65];         %Угол φ, азимут
Targets_y = [-15.67, 5.76];       %Угол θ, угол места

SNR = 10000;
%Диапазон углов, в пределах которых расчитывается ДПС
theta_range = -30:0.5:30; % Угол θ, градусы 
phi_range   = -30:0.5:30; % Угол φ, градусы 

%% Формирование матрицы направленности

% Исходная формула расчета значений на АР.
[B] = Modeling_Rentagular(SignalFreq,t,Ampl,Nx,Ny,Targets_x,Targets_y, SNR, PlotArrayEnable);

[BEAMscan_2D] = Beam2D_F(B,phi_range, theta_range, Ny, Nx);
BEAMscan_2D_Db = To_dB(BEAMscan_2D);
GraficFunc(phi_range,theta_range, BEAMscan_2D_Db, 'Угол \phi , ^\circ', 'Угол \theta ^\circ', 'ДПС', D2_enable);

%% Расчет и сравнение ДПС через эквивалентное выражение

DF = zeros(length(Targets_x), numel(theta_range), numel(phi_range));
D2BeamScan = zeros(numel(theta_range), numel(phi_range));

for i = 1:length(Targets_x)
    DF(i, :, :) = reshape(Fxy(phi_range, theta_range, Targets_x(i), Targets_y(i), Nx, Ny), 1, numel(theta_range), numel(phi_range));
end

for k = 1:length(SignalFreq)
    for l = 1:length(SignalFreq)
        A = Signal(k, :) * Signal(l, :)' / length(t);
        D2BeamScan = D2BeamScan + A * (squeeze(DF(k, :, :)) .* conj(squeeze(DF(l, :, :))));
    end
end

D2BeamScan_ref = Beam2D_F(B, phi_range, theta_range, Ny, Nx);

err_2d = norm(D2BeamScan - D2BeamScan_ref, 'fro') / norm(D2BeamScan_ref, 'fro');
fprintf('2D ПС: относительная ошибка = %.3e\n', err_2d);

BEAMscan_xy_comp_Db = To_dB(D2BeamScan);
GraficFunc(phi_range,theta_range, BEAMscan_xy_comp_Db, 'Угол \phi , ^\circ', 'Угол \theta ^\circ', 'ДПС через ДН', D1Comp_enable);

%% Расчет и сравнение ОПС через эквивалентные выражения

[BEAMscan_x, BEAMscan_y, BEAMscan_xy] = Beam1D_F(Nx, Ny, B, t, phi_range, theta_range);

BEAMscan_xy_comp_Db = To_dB(BEAMscan_xy);
GraficFunc(phi_range,theta_range, BEAMscan_xy_comp_Db, 'Угол \phi , ^\circ', 'Угол \theta ^\circ', 'МПС', D2_enable);


DFx = zeros(length(Targets_x), numel(phi_range));
DFy = zeros(length(Targets_y), numel(theta_range));
        
for i=1:length(Targets_x)
    DFx(i, :) = Fx( (phi_range),    (Targets_x(i)),     Nx,     Ny ) ;
    DFy(i, :) = Fy( (theta_range),  (Targets_y(i)),     Nx,     Ny );     
end

D1_BeamScan_x = zeros(1, numel(phi_range));
D1_BeamScan_y = zeros(1, numel(theta_range));

for k = 1:length(SignalFreq)
    for l = 1:length(SignalFreq)
        A = (Signal(k, :)) * (Signal(l, :))' / length(t);
        Cy_kl = Fy(Targets_y(k), Targets_y(l), Nx, Ny)/Ny;
        Cx_kl = Fx(Targets_x(k), Targets_x(l), Nx, Ny)/Nx;
        D1_BeamScan_x = D1_BeamScan_x + A * Cy_kl * (conj(DFx(k, :)) .* DFx(l, :));
        D1_BeamScan_y = D1_BeamScan_y + A * Cx_kl * (conj(DFy(k, :)) .* DFy(l, :));
    end
end

% Произведение ОПС — это МПС
MPS = D1_BeamScan_y.' * D1_BeamScan_x;

BEAMscan_xy_comp_Db = To_dB(MPS);
GraficFunc(phi_range,theta_range, BEAMscan_xy_comp_Db, 'Угол \phi , ^\circ', 'Угол \theta ^\circ', 'МПС через ДН', D2_enable);

err_mps = norm(MPS - BEAMscan_xy) / norm(BEAMscan_xy);
fprintf('МПС vs BEAMscan_xy: %.3e\n', err_mps);

err_mps_dps = norm(MPS - BEAMscan_2D) / norm(BEAMscan_2D);
fprintf('МПС vs BEAMscan 2D: %.3e\n', err_mps_dps);

%% Попробуем посчитать ДПС через функции МПС

DFxy = zeros(numel(theta_range), numel(phi_range), length(SignalFreq), length(SignalFreq));


for l = 1:length(SignalFreq)
    for m = 1:length(SignalFreq)
        DFxy(:,:,l,m) = Fxy(phi_range, theta_range, Targets_x(l), Targets_y(m), Nx, Ny);
    end
end

D1BeamScan_xy = zeros(numel(theta_range), numel(phi_range));

for l = 1:length(SignalFreq)
    for m = 1:length(SignalFreq)
        for a = 1:length(SignalFreq)
            for b = 1:length(SignalFreq)

                A = ((sqrt(Signal(l,:)) * sqrt(Signal(m,:))') / length(t)) * ((sqrt(Signal(a,:)) * sqrt(Signal(b,:))') / length(t));
                Cy_kl = Fy(Targets_y(l), Targets_y(m), Nx, Ny)/Ny;
                Cx_kl = Fx(Targets_x(a), Targets_x(b), Nx, Ny)/Nx;
                
                if (a==b)  % ДПС
                    if (m==a)
                        if (l==m)
                            D1BeamScan_xy = D1BeamScan_xy + A * Cy_kl * Cx_kl * ( DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b)) );
                        end
                    end
                end

                if (a==l) % ДПС члены корреляции
                    if(b==m)
                        if (a~=b)
                            if (l~=m)
                                D1BeamScan_xy = D1BeamScan_xy + A * Cy_kl * Cx_kl * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b))) / (Cy_kl * Cx_kl);
                            end
                        end
                    end
                end
                
            end
        end
    end
end

BEAMscan_xy_comp_Db = To_dB(D1BeamScan_xy);
GraficFunc(phi_range,theta_range, BEAMscan_xy_comp_Db, 'Угол \phi , ^\circ', 'Угол \theta ^\circ', 'ДПС через ДН', D2_enable);

err_mps2 = norm(BEAMscan_2D - D1BeamScan_xy) / norm(D1BeamScan_xy);
fprintf('ДПС через ДН vs ДПС: %.3e\n', err_mps2);

%% Компенсация: один цикл по членам МПС

P_comp = zeros(numel(theta_range), numel(phi_range));

MPS_compensation_DPS_corel_enable = 1;
MPS_compensation_MPS_corel_enable = 1;

for l = 1:length(SignalFreq)
    for m = 1:length(SignalFreq)
        for a = 1:length(SignalFreq)
            for b = 1:length(SignalFreq)
             
                A_lm = Signal(l,:) * Signal(m,:)' / length(t);
                A = A_lm * (Signal(a,:) * Signal(b,:)' / length(t));
                Cy_kl = Fy(Targets_y(l), Targets_y(m), Nx, Ny)/Ny;
                Cx_kl = Fx(Targets_x(a), Targets_x(b), Nx, Ny)/Nx;
                
                if (a==b) && (m==a) && (l==m)          % 1-я сумма: диагональные слагаемые
                    P_comp = P_comp + (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b))) * A_lm * (A_lm - 1);
                elseif (a==l) && (b==m) && (a~=b) && (l~=m)   % 2-я сумма: коррелированные слагаемые
                    if MPS_compensation_DPS_corel_enable
                        P_comp = P_comp + (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b))) * A_lm * (A_lm * Cy_kl * Cx_kl - 1);
                    else
                        P_comp = P_comp;
                    end
                elseif (l==m) && (a==b) && (a~=l)       % 3-я сумма: ложные пики на смежных координатах
                    P_comp = P_comp + A * Cy_kl * Cx_kl * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b)));
                else                                    % 4-я сумма: остальные слагаемые
                    if MPS_compensation_MPS_corel_enable
                        P_comp = P_comp + A * Cy_kl * Cx_kl * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b)));
                    else 
                        P_comp = P_comp;
                    end

                end

            end
        end
    end
end

BEAMscan_xy_comp_Db = To_dB(P_comp);
GraficFunc(phi_range,theta_range, BEAMscan_xy_comp_Db, 'Угол \phi , ^\circ', 'Угол \theta ^\circ', 'МПС - ДПС', D2_enable);

err_mps2 = norm(BEAMscan_2D - (BEAMscan_xy-P_comp)) / norm(BEAMscan_2D);
fprintf('ДПС vs BEAMscan_xy компенсированный: %.3e\n', err_mps2);

BEAMscan_xy_comp_Db = To_dB((BEAMscan_xy-P_comp));
GraficFunc(phi_range,theta_range, BEAMscan_xy_comp_Db, 'Угол \phi , ^\circ', 'Угол \theta ^\circ', 'Компенсированный МПС ', D2_enable);
