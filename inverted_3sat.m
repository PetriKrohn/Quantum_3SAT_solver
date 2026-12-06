% © Petri Krohn 2024
% 3 Nov 2023 - 26 April 2024
% This code ran succesfully on April 26, 2024 for 1000 steps,
% reaching peak proability of 22,8% on step 559,
% using 2, 3, and 4 ancilla qubits. 

% True 3SAT.
% De-amplifies triplets if they are false. 

clear all
global Z H Zero
global qubits N
global Us1
global Us2
global Us3
global Us4
global Us5
global round
global success_rate

qubits = 10; % Max 17
N = 2^qubits;
Z  =[1 0; 0 -1];
H = 1/sqrt(2)*[1, 1; 1 -1];
Zero = [1; 0];
max_rounds = 400 % 1000 % * qubits;
Psi_correct = zeros(max_rounds+1, 1);
Coherence = zeros(max_rounds+1, 1);
success_rate = ones(max_rounds+1, 1);
P_ancilla = zeros(max_rounds+1, 1);

% We use the same diffuser every time.
Us1 = diffuser (qubits, 0, 1);
Us2 = diffuser (qubits, 0, 2);
Us3 = diffuser (qubits, 0, 3);
Us4 = diffuser (qubits, 0, 4);
% Us5 = diffuser (qubits, 0, 5);

% Initial state: Apply Hadamard gate to all qubits.
Psi = Hadamard (qubits);
anchilla_states = zeros(N, 1);
Psi = [Psi; anchilla_states];
Psi_correct(1) = Psi(1);

% Initilize plots
P_correct(1) = Psi(1)^2;
% P_ancilla(1) = 0;
Coherence(1) = 1;

% For loop
round = 1;
while round <= max_rounds
    triplet = randi(qubits, 1, 3);
    key = randi(7, 1); % substact - 1 for 11111 reult.
    if triplet(1) ~= triplet(2) & triplet(2) ~= triplet(3) & triplet(1) ~= triplet(3)
        % triplet  % Print triplet for debuging.
        Psi = amplify(Psi, key, triplet);
        Psi_correct(round+1) = Psi(1);
        Coherence(round+1) = sum(Psi .* abs(Psi));
        % anchilla_states = Psi(N+1:end);
        P_ancilla(round+1) = sum(Psi(N+1:end).^2);
        round = round + 1;
    end
end
P_correct = abs(Psi_correct.^2);

Aggregate_success_rate = ones(max_rounds+1, 1);
for i = 2:max_rounds
    Aggregate_success_rate(i) = Aggregate_success_rate(i-1) * success_rate(i);
end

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
% plot (steps, Coherence, steps, P_correct, steps, success_rate, steps, Aggregate_success_rate);
plot (steps, Coherence, steps, P_correct, steps, success_rate, steps, Aggregate_success_rate, steps, P_ancilla);
title('Probability of success')
xlabel('Step') 
ylabel('Probability P')
ylim([-1 1])
% legend ('Coherence', 'Probability of 00000', 'Success rate', 'Aggregate success rate')
legend ('Coherence', 'Probability of 00000', 'Success rate', 'Aggregate success rate', 'P ancilla')

figure (4)
clf;
% semilogy (steps, Coherence, steps, P_correct, steps, 1-P_correct, steps, Aggregate_success_rate);
semilogy (steps, Coherence, steps, P_correct, steps, 1-P_correct, steps, P_ancilla);
title('Probability of success')
xlabel('Step') 
ylabel('Probability P')
% legend ('Coherence', 'Probability of 00000', '1 - P', 'Aggregate success rate')
legend ('Coherence', 'Probability of 00000', '1 - P', 'P ancilla')


function Psi_out = amplify (Psi_in, key, triplet)
    % Amplifies the amplitude of the "good" state subspace.
    % triplet = bit positions marking the literals used in the clause.
    % key = three bits marking the truth values of the literals in the clause.
    % Values range from 0 to 7 for F F F to T T T.
    
    % Reuse ancillas without measuring (10 Oct 2024)
    % N = length(Psi_in);
    % n = log2(N);
    % anchilla_states = zeros(N, 1);   
    
    % Reuse ancillas without measuring (10 Oct 2024)
    N = length(Psi_in)/2;
    n = log2(N);
    anchilla_states = Psi_in(N+1:end);
    Psi_in = Psi_in(1:N);  
    
    % PHASE 1 and 2: attenuation
    for num_of_ancillas = 2:3
    % for num_of_ancillas = 1:2
        Us = select_diffuser (num_of_ancillas);
        anchilla_states = rescale_anchilla_states (anchilla_states, num_of_ancillas, N);
        
        % Here we permutate the bits, so we can use
        % the same diffuser every time.
        Psi_permutated = permutate_state_vector ([Psi_in; anchilla_states], triplet(1), triplet(2), triplet(3), num_of_ancillas, true);
        
        % STEP 1:
        % Apply diffuser first time to swap up and down.
        Psi_1 = Us * Psi_permutated;
        
        % STEP 2:
        % Instead of creating the diagonal matrix Uo we only create
        % diagonal vector and multiply element-wise with the state vector.
        Uo_diag = selector (N, key, num_of_ancillas);
        % Invert the phase of the selected states.
        Psi_2 = Uo_diag .* Psi_1;
        
        % STEP 3:
        % Apply diffuser second time to restore up and down.
        Psi_permutated = Us * Psi_2;
        
        Psi_in = permutate_state_vector (Psi_permutated, triplet(1), triplet(2), triplet(3), num_of_ancillas, false);
        anchilla_states = Psi_in(N+1:end); 
        Psi_in = Psi_in(1:N);
    end
    
    % PHASE 3: amplification
    % Apply Grover twice to retain up and down of good states
    num_of_ancillas = 4;
    Us = select_diffuser (num_of_ancillas);
    anchilla_states = rescale_anchilla_states (anchilla_states, num_of_ancillas, N);
    
    Psi_permutated = permutate_state_vector ([Psi_in; anchilla_states], triplet(1), triplet(2), triplet(3), num_of_ancillas, true);
    
    % STEP 1:
    Uo_diag = selector (N, key, num_of_ancillas);
    % Invert the phase of the selected states.
     Psi_1 = Uo_diag .* Psi_permutated;
    
    % STEP 2:
    % Apply diffuser to amplify
    Psi_1 = Us * Psi_1;
    
    % STEP 3:
    % Invert the phase of the selected states.
    Psi_1 = Uo_diag .* Psi_1;
    
    % STEP 4:
    % Apply diffuser to amplify
    Psi_permutated = Us * Psi_1;
    
    Psi_in = permutate_state_vector (Psi_permutated, triplet(1), triplet(2), triplet(3), num_of_ancillas, false);
    
    % Do not measure of normalize. (10 October 2024)
    % Psi_out = measure_and_normalize (Psi_in, num_of_ancillas);
    % Keep ancilla states instead.
    num_of_ancillas = 1;
    anchilla_states = rescale_anchilla_states (anchilla_states, num_of_ancillas, N);
    Psi_out = [Psi_in(1:N); anchilla_states];
    Psi_out = normalize_Psi (Psi_out);
end

function Us = select_diffuser (num_of_ancillas)
    global Us1
    global Us2
    global Us3
    global Us4
    global Us5
    if num_of_ancillas == 1
        Us = Us1;
    elseif num_of_ancillas == 2
        Us = Us2;
    elseif num_of_ancillas == 3
        Us = Us3;
    elseif num_of_ancillas == 4
        Us = Us4;
    else
        Us = Us5;
    end
end

function anchilla_states_out = rescale_anchilla_states (anchilla_states_in, num_of_ancillas, length_of_Psi)
    num_of_old_states = length(anchilla_states_in)/length_of_Psi;
    num_of_new_states = 2^num_of_ancillas - 1;
    scaling_factor = sqrt(num_of_old_states/num_of_new_states);
    anchilla_states_out = scaling_factor * anchilla_states_in(1:length_of_Psi);
    anchilla_states_out = repmat(anchilla_states_out, num_of_new_states, 1);
end

function Psi_out = measure_and_normalize (Psi_in, num_of_ancillas)
    global round
    global success_rate
    N = length(Psi_in)/(2^num_of_ancillas);
    P_success = sum(Psi_in(1:N).^2);
    success_rate(round+1) = P_success;
    X = rand;
    if X <= P_success
        Psi_out = normalize_Psi(Psi_in(1:N));
        % With qubits [2 3 5] swap phase.
        % Psi_out = -normalize_Psi(Psi_in(1:N));
    else
        global round
        round
        P_success
        Norm = sqrt(sum(Psi_in(N+1:2*N).^2))
        Psi_out = normalize_Psi(-Psi_in(N+1:2*N));
    end
end

function Psi_out = normalize_Psi (Psi_in)
    P_success = sum(Psi_in.^2);
    Psi_out = Psi_in./(sqrt(P_success));
end

function Psi_out = permutate_state_vector (Psi_in, bit1, bit2, bit3, num_of_ancillas, direction)
    N = length(Psi_in);
    n = log2(N);
    sz = 2*ones(1, n);
    Psi = reshape(Psi_in, sz);

    % Define dimorder
    dimorder = 1:n;
    dimorder(1) = bit1;
    dimorder(bit1) = 1;

    temp2 = dimorder(2);
    dimorder(2) = bit2;
    if bit2 > 1
        dimorder(bit2) = temp2;
    else
        dimorder(dimorder(bit2)) = temp2;
    end
    
    temp3 = dimorder(3);
    dimorder(3) = bit3;
    if bit3 > 2
        dimorder(bit3) = temp3;
    else
        if dimorder(bit3) > 2
            dimorder(dimorder(bit3)) = temp3;
        else
            dimorder(dimorder(dimorder(bit3))) = temp3;
        end
    end
    dimorder = [dimorder(1:3), (n+1-num_of_ancillas:n), dimorder(4:n-num_of_ancillas)];
    
    % Permutate
    if direction == true
        Psi = permute(Psi, dimorder);
    else
        Psi = ipermute(Psi, dimorder);
    end
    Psi_out = reshape(Psi, [], 1);
end

function Uo_diag = selector (N, key, num_of_ancillas)
    % Add two ancila qubits: length = 4*N
    ancilla_states = 2^num_of_ancillas;
    selection = ones(ancilla_states*N,1);
    % Select good states based on key.
    for state = 1:N/8
        selection(((state-1)*8*ancilla_states)+1+key) = -1;
    end
    Uo_diag = selection;
end

function Diff = diffuser (n, bit_position, num_of_ancillas)
    Diff = kron(kron(speye(2^(n-3-bit_position)),diffuser1(3+num_of_ancillas)), speye(2^(bit_position)));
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