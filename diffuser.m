% global H Zero
% H = 1/sqrt(2)*[1, 1; 1 -1];
% Zero = [1; 0];


function Diff = diffuser (n)
    Diff = kron(eye(2^(n-2)),diffuser1(2));
end

function Diff = diffuser1 (n)
    N = 2^n;
    notZero = [1; -1*ones(N-1,1)];
    Hn = HH(n);
    Diff = notZero .* Hn;
    Diff = Hn * Diff;
end

function H_n = HH (n)
global H;
    if n <= 1
        H_n = H;
    else
        H_n = kron(H,HH(n-1));
    end
end

function Zero_n = ZZ (n)
global Zero;
    if n <= 1
        Zero_n = Zero;
    else
        Zero_n = kron(Zero,ZZ(n-1));
    end
end