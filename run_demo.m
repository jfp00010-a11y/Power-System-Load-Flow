% Balanced three- and four-bus load flow. All impedances and injections are per unit.
clear; close all;
figure; hold on
for busCount = [3 4]
    lines = [1 2 .02 .06; 1 3 .08 .24; 2 3 .06 .18];
    S = [0; -.50-.20i; -.60-.25i];
    if busCount == 4
        lines = [lines; 2 4 .04 .12; 3 4 .03 .09];
        S = [S; -.25-.10i];
    end
    Y = complex(zeros(busCount));
    for line = lines.'
        i = line(1); j = line(2); y = 1 / complex(line(3),line(4));
        Y([i j],[i j]) = Y([i j],[i j]) + [y -y; -y y];
    end
    V = [1.04; ones(busCount-1,1)];
    tol = 1e-8;
    history = zeros(100,1);
    for k = 1:numel(history)
        for b = 2:busCount
            other = Y(b,:)*V - Y(b,b)*V(b);
            V(b) = (conj(S(b)/V(b)) - other)/Y(b,b);
        end
        injection = V .* conj(Y*V);
        delta = S(2:busCount) - injection(2:busCount);
        history(k) = max(abs([real(delta); imag(delta)]));
        if history(k) < tol, break; end
    end
    assert(history(k) < tol,'Load flow failed to converge');
    fprintf('Case: %d buses\n',busCount); disp('Y-bus (pu)'); disp(Y)
    disp(table((1:busCount)',abs(V),angle(V)*180/pi,real(injection),imag(injection), ...
        'VariableNames',{'Bus','V_pu','Angle_deg','P_pu','Q_pu'}))
    fprintf('Iterations: %d; maximum mismatch: %.3g pu\n',k,history(k));
    for line = lines.'
        i = line(1); j = line(2); current = (V(i)-V(j))/complex(line(3),line(4));
        flow = V(i)*conj(current); loss = (V(i)-V(j))*conj(current);
        fprintf('Branch %d to %d: %.5f + j(%.5f) pu; real loss %.5f pu\n', ...
            i,j,real(flow),imag(flow),real(loss));
    end
    semilogy(1:k,history(1:k),'o-','DisplayName',sprintf('%d buses',busCount));
end
set(gca,'YScale','log'); grid on; legend('show')
xlabel('Iteration'); ylabel('Maximum P or Q mismatch (pu)'); title('Gauss-Seidel convergence');
