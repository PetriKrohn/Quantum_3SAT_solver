% Grover
clear all
global Z H Zero
global n N
global In Hn Zero_n

n = 10; % Max 13
N = 2^n;
Z  =[1 0; 0 -1];
H = 1/sqrt(2)*[1, 1; 1 -1];
Zero = [1; 0];
In = eye(N);
Hn = HH(n);
Zero_n = ZZ(n);
rounds = floor(0.8*sqrt(2^n))
% TODO: Find out the exact number of rounds needed.
w = 123456; % Random winner state = correct answer
w = mod(w, N) + 1; 

% Define the oracle 
% The diagonal should look like this: [1 1 1 1 1 -1 1 1]
oracle = ones(N,1);
oracle(w) = -1;
Uo = diag(oracle);

% The diffuser.
Us = diffuser (n);

% Initial state: Apply Hadamard gate to all qubits.
Psi0 = Hn * Zero_n;

% Grover's algorithm
% Rename state to save Psi0 for Fast Grover.
Psi1 = Psi0;
for round = 1:rounds
    round
    % Apply oracle to initial state.
    Psi2 = Uo * Psi1;
    % Apply diffuser.
    Psi1 = Us * Psi2;
    P = Psi1(w)^2
end

% Fast Grover
U = Us*Uo;
Un = U^(rounds);
Psi_n = Un * Psi0;
P_fast = Psi_n(w)^2

% Even simpler
[V Udiag] = eig(U);
% Extract diagonal elements as vector.
diagonal = diag(Udiag);
% Raise vector elementwise to the power 'rounds'.
diagonal_n = diagonal.^(rounds);
% Turn diagonal back into matrix.
Un_diag = diag(diagonal_n);
% Change base, multiply and restore to original base.
Psi_n = V * Un_diag * V' * Psi0;
% Print propability of finding right answer. 
P_fast_diagonal = Psi_n(w)^2

function Diff = diffuser (n)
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