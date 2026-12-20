function [P_cross,MPS_full] = additional_P(Targets_x,Targets_y, phi_range, theta_range, Nx, Ny, Number_of_targets, Ampl , MPS_compensation_DPS_corel_enable, MPS_compensation_MPS_corel_enable, MPS_full_EN)
    
    %% Инициализация матриц
    MPS_full = zeros(numel(theta_range), numel(phi_range));
    P_cross = zeros(numel(theta_range), numel(phi_range));
    DFxy = zeros(numel(theta_range), numel(phi_range), Number_of_targets, Number_of_targets);
    
    %% Расчет ДН смещенных на координаты целей
    for l = 1:Number_of_targets
        for m = 1:Number_of_targets
            DFxy(:,:,l,m) = Fxy(phi_range, theta_range, Targets_x(l), Targets_y(m), Nx, Ny);
        end
    end
    
    %% Рассчет компенсации
    for l = 1:Number_of_targets
        for m = 1:Number_of_targets
            for a = 1:Number_of_targets
                for b = 1:Number_of_targets
                 
                    A_lm = Ampl(l) * Ampl(m)';
                    A = A_lm * Ampl(a) * Ampl(b)';
                    Cy_kl = Fy(Targets_y(l), Targets_y(m), Nx, Ny)/Ny;
                    Cx_kl = Fx(Targets_x(a), Targets_x(b), Nx, Ny)/Nx;
                    
                    if (a==b) && (m==a) && (l==m)          % 1-я сумма: диагональные слагаемые
                        P_cross = P_cross + (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b))) * A_lm * (A_lm - 1);
                    elseif (a==l) && (b==m) && (a~=b) && (l~=m)   % 2-я сумма: коррелированные слагаемые
                        if MPS_compensation_DPS_corel_enable
                            P_cross = P_cross + (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b))) * A_lm * (A_lm * Cy_kl * Cx_kl - 1);
                        else
                            P_cross = P_cross;
                        end
                    elseif (l==m) && (a==b) && (a~=l)       % 3-я сумма: ложные пики на смежных координатах
                        P_cross = P_cross + A * Cy_kl * Cx_kl * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b)));
                    else                                    % 4-я сумма: остальные слагаемые
                        if MPS_compensation_MPS_corel_enable
                            P_cross = P_cross + A * Cy_kl * Cx_kl * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b)));
                        else 
                            P_cross = P_cross;
                        end
    
                    end
    
                end
            end
        end
    end
    
    %% Рассчет МПС:
    if MPS_full_EN
        for l = 1:Number_of_targets
            for m = 1:Number_of_targets
                for a = 1:Number_of_targets
                    for b = 1:Number_of_targets
                     
                        A_lm = Ampl(l) * Ampl(m)';
                        A = A_lm * Ampl(a) * Ampl(b)';
                        Cy_kl = Fy(Targets_y(l), Targets_y(m), Nx, Ny)/Ny;
                        Cx_kl = Fx(Targets_x(a), Targets_x(b), Nx, Ny)/Nx;
                        
                        if (a==b) && (m==a) && (l==m)          % 1-я сумма: диагональные слагаемые
                            MPS_full = MPS_full + (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b))) * A_lm * (A_lm);
                        elseif (a==l) && (b==m) && (a~=b) && (l~=m)   % 2-я сумма: коррелированные слагаемые
                            MPS_full = MPS_full + (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b))) * A_lm * (A_lm * Cy_kl * Cx_kl);
                        elseif (l==m) && (a==b) && (a~=l)       % 3-я сумма: ложные пики на смежных координатах
                            MPS_full = MPS_full + A * Cy_kl * Cx_kl * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b)));
                        else                                    % 4-я сумма: остальные слагаемые
                            MPS_full = MPS_full + A * Cy_kl * Cx_kl * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b)));
                        end   
                    end
                end
            end
        end
    end

end

