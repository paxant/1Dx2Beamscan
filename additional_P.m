function [P_cross,P_cross_full] = additional_P(Targets_x,Targets_y, phi_range, theta_range, Nx, Ny, Number_of_targets, Ampl)
    
    P_cross_full = zeros(numel(theta_range), numel(phi_range));
    P_cross = zeros(numel(theta_range), numel(phi_range));
    DFxy = zeros(numel(theta_range), numel(phi_range), Number_of_targets, Number_of_targets);

    for l = 1:Number_of_targets
        for m = 1:Number_of_targets
            DFxy(:,:,l,m) = Fxy(phi_range, theta_range, Targets_x(l), Targets_y(m), Nx, Ny);
        end
    end

    for l = 1:Number_of_targets
        for m = 1:Number_of_targets
            for a = 1:Number_of_targets
                for b = 1:Number_of_targets
                 
                    A_lm = Ampl(l) * Ampl(m)';
                    A = A_lm * Ampl(a) * Ampl(b)';
                    Cy_kl = Fy(Targets_y(l), Targets_y(m), Nx, Ny)/Ny;
                    Cx_kl = Fx(Targets_x(a), Targets_x(b), Nx, Ny)/Nx;
                    
                    if (a==b) && (m==a) && (l==m)
                        P_cross = P_cross + A * Cy_kl * Cx_kl * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b))) - A_lm * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b)));
                    elseif (a==l) && (b==m) && (a~=b) && (l~=m)
                        P_cross = P_cross + A * Cy_kl * Cx_kl * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b))) - A_lm * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b)));
                    else
                        P_cross = P_cross + A * Cy_kl * Cx_kl * (DFxy(:,:,l,a) .* conj(DFxy(:,:,m,b)));
                    end
    
                end
            end
        end
    end
end

