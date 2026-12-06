% © Petri Krohn 2024
% 3 Nov 2023 - 16 Feb 2024

% Development version.
% 3SAT: Amplifies 7 triplets in one round

clear all
global Z H Zero
global qubits N
global tuple_size
global Us

% Debug
global Uo_diag

qubits = 21; % Max 24
N = 2^qubits;
Z  =[1 0; 0 -1];
H = 1/sqrt(2)*[1, 1; 1 -1];
Zero = [1; 0];
tuple_size = 3; % 2 or 3 for 2SAT or 3SAT
tuples = 7; % Number of triplets or pairs in one test.
% Must be less or equal to qubits/3.
tuples = min([tuples, idivide(uint16(qubits), uint16(tuple_size))]);
number_of_literals = tuples * tuple_size
max_rounds = 10 * qubits;
Psi_correct = zeros(max_rounds+1, 1);
Coherence = zeros(max_rounds+1, 1);

% We use the same diffuser every time.
Us = diffuser (qubits, 0);

% Initial state: Apply Hadamard gate to all qubits.
Psi = Hadamard (qubits);
Psi_correct(1) = Psi(1);

% Initilize plots
P_correct(1) = Psi(1)^2;
Coherence(1) = 1;

% For loop
round = 1;
while round <= max_rounds
    literals = zeros(number_of_literals, 1)';
    literals_used = zeros(qubits, 1)';
    lit = 1;
    while lit <= number_of_literals
        literal = randi(qubits);
        if literals_used(literal) == 0
            literals_used(literal) = 1;
            literals(lit) = literal;
            lit = lit + 1;
        end
    end
    triplets = reshape(literals, tuples, 3);
    % Search keys. Values from 1 to 7.
    keys = randi(7, 1, tuples);
    Psi = amplify(Psi, keys, triplets);
    % Psi_correct(round+1) = Psi(N);
    Psi_correct(round+1) = Psi(1);
    Psi = Remove_errors (Psi);
    Coherence(round+1) = sum(Psi .* abs(Psi));
    round = round + 1;
end
P_correct = abs(Psi_correct.^2);

% Plot results
steps = 0:max_rounds;
figure (1)
plot (steps, Psi_correct);
title('Psi 00000')
xlabel('Step') 
ylabel('Psi') 

figure (2)
plot (steps, P_correct);
title('Probability of 00000')
xlabel('Step') 
ylabel('Probability P') 

figure (3)
plot (steps, Coherence, steps, P_correct);
title('Probability of success')
xlabel('Step') 
ylabel('Probability P')
legend ('Coherence', 'Probability of 00000')

figure (4)
plot (steps, P_correct ./ Coherence);
title('Relative probability of 00000')
xlabel('Step') 
ylabel('Probability P') 

function Psi_out = Remove_errors (Psi_in)
    % Removes state from state vector if phase is negative.
    Psi_out = (Psi_in + abs(Psi_in))./2;
    
    % Temp fix for debuging
    % Psi_out = abs(Psi_in);
end

function Psi_out = amplify (Psi_in, keys, triplets)
    % Amplifies the amplitude of the "good" state subspace.
    % triplet = bit positions marking the literals used in the clause.
    % key = three bits marking the truth values of the literals in the clause.
    % Values range from 0 to 7 for F F F to T T T.
    N = length(Psi_in);
    n = log2(N);
    
    Psi_permutated = permutate_state_vector (Psi_in, triplets, true);
    % Instead of creating the diagonal matrix Uo we only create
    % diagonal vector and multiply element-wise with the state vector.
    
    global Uo_diag % Debug
    Uo_diag = selector (N, keys);
    
    % Procentage of states marked good (for debuging)
    % good_states = (N - sum(Uo_diag))/(2*N)
    
    % Invert the phase of the selected states.
    Psi1 = Uo_diag .* Psi_permutated;
    
    % Apply diffuser.    
    % Here we permutate the bits, so we can use
    % the same diffuser every time.
    global Us
    % Psi_permutated = Us * Psi1;
    Psi_permutated = Diffuse(Psi1);
    
    % When good states are less than 1/4, bad states
    % will have negative phase.
    % Invert the phase of the bad states.
    Psi_permutated = -1 * Uo_diag .* Psi_permutated;
    
    Psi_out = permutate_state_vector (Psi_permutated, triplets, false);
end

function Psi_out = permutate_state_vector (Psi_in, triplets, direction)
    N = length(Psi_in);
    n = log2(N);
    sz = 2*ones(1, n);
    Psi = reshape(Psi_in, sz);

    % Define dimorder
    dimorder = reshape(triplets', 1, []);
    % Only works for values:
    % - qubits = 21 (24)
    % - tuples = 7 (8)

    % Permutate
    if direction == true
        Psi = permute(Psi, dimorder);
    else
        Psi = ipermute(Psi, dimorder);
    end
    Psi_out = reshape(Psi, [], 1);
end

function Uo_diag = selector (N, keys)
    global tuple_size;
    selection = ones(N,1);
    num_keys = length(keys);
    % Select bad states based on key.
    for k = 1:num_keys
        key = keys(k);
        % span = number of consecutive states to be marked
        span = 2^((k-1)*tuple_size);
        % spacing = number of states between each span
        spacing = 2^(k*tuple_size);
        num_spans = N/spacing;
        for j = 1:num_spans
            start = key*span+(j-1)*spacing;
            for i = 1:span
                selection(start + i) = -1;
            end
        end
    end
    % good_states = (N + sum(selection))/(2*N)
    Uo_diag = -1 * selection;
end

function Psi_out = Diffuse (Psi_in)
    Average = mean(Psi_in);
    Psi_out = 2 * Average - Psi_in;
end

% Only works for for one triplet.
function Diff = diffuser (n, bit_position)
    Diff = kron(kron(speye(2^(n-3-bit_position)),diffuser1(3)), speye(2^(bit_position)));
end

function Diff = diffuser1 (n)
    N = 2^n;
    notZero = [1; -1*ones(N-1,1)];
    Hn = HH(n);
    Diff = notZero .* Hn;
    Diff = Hn * Diff;
end


function Psi0 = Hadamard (n)
    N = 2^n;
    Psi0 = sqrt(1/N) * ones(N, 1);
end

function H_n = HH (n)
global H;
    if n <= 1
        H_n = H;
    else
        H_n = kron(H,HH(n-1));
    end
end