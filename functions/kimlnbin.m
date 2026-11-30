
function [S, P] = kimlnbin(X, a)
    
    %X = S;
    N = length(X);
    count = 1;
    k = 1;
    while length(X) > 10%~isempty(X);
       
        idx = find(X >= a^(count-1) & X < a^(count));
        
        if isempty(idx); 
            count = count + 1;
            continue; 
        end
        
        smin = min(X(idx));
        smax = max(X(idx));
        
        D = smax - smin  + 1;
        P(k) = length(idx)/(D*N);
        S(k) = sqrt(smin*smax);
        
        X(idx) = [];
        [length(X) count length(idx)];
        count = count + 1;
        k = k + 1;
    end
    %P(end) = [];
    %S(end) = [];
end