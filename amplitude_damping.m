% © Petri Krohn 2024
clear all;
plots = 11; % How many different initial values to plot.
phase_flip = -1; % Flip phase of ancillas or not: 1 = No, -1 = Yes, 0 = Measure and reset.
fail_early = 1-abs(phase_flip); % When no phase flip, ancillias are measured after each stage.
Ancillas = [2, 3, 4];
% Ancillas = [1, 2, 3];
% Ancillas = [1, 2, 4];
% Ancillas = [2, 3, 5];
% Ancillas = [3, 4, 5];
% Ancillas = [4, 5, 6];
Total_states = 8 * 2.^Ancillas
Ancilla_states = Total_states-8

% A0 = linspace(-1/10, 1/2, plots);
A0 = linspace(-1/8, 1/2, plots);
C0 = zeros(1,plots);
avg0 = 1/(Total_states(1));
A1 = -A0 + 2*avg0;
C1 = -C0 + 2*avg0;
A2 = - A1;
C2 = C1;
avg2 = avg0 + 2*A2/Total_states(1); % Change of average is 2*A2 divided by 16 states.
A3 = -A2 + 2*avg2;
C3 = -C2 + 2*avg2;
p1_success = 1 - fail_early * Ancilla_states(1) * C3.^2;

A4 = A3;
C4 = sqrt((Ancilla_states(1)/Ancilla_states(2))*(C3.^2)) .* sign(C3); % One ancilla split to two. 
C4 = phase_flip * C4; % Flip phase, or measure and reset if phase_flip = 0. 
avg4 = (Total_states(1)*avg2 - Ancilla_states(1)*C3 + Ancilla_states(2)*C4)/Total_states(2); % <- Bug here?
A5 = -A4 + 2*avg4;
C5 = -C4 + 2*avg4;

A6 = - A5;
C6 = C5;
avg6 = avg4 + 2*A6/Total_states(2);
A7 = -A6 + 2*avg6;
C7 = -C6 + 2*avg6;
p2_success = 1 - fail_early * Ancilla_states(2) * C7.^2;
delta2 = 2 * (avg6-avg4);

A8 = A7;
C8 = sqrt((Ancilla_states(2)/Ancilla_states(3))*(C7.^2)) .* sign(C7);
C8 = phase_flip * C8;
avg8 = (Total_states(2)*avg6 - Ancilla_states(2)*C8 + Ancilla_states(3)*C8)/Total_states(3);

A9 = -A8;
C9 = C8;
avg9 = avg8 - 2*A9/Ancilla_states(3);
A10 = -A9 + 2*avg9;
C10 = -C9 + 2*avg9;

A10 = A10;
C10 = C10;
A11 = -A10;
C11 = C10;
avg11 = avg9 - 2*A11/Ancilla_states(3);
A12 = -A11 + 2*avg11;
C12 = -C11 + 2*avg11;

Amp = [A0;A1;A2;A3;A4;A5;A6;A7;A8;A9;A10;A11;A12];
steps = 0:length(Amp(:,1))-1;
zero = zeros(1,length(Amp(:,1)));

figure (1)
clf;
hold on;
for i = 1:plots
    plot (steps, Amp(:,i), "Color", [1-((i-1)/plots) 0 i/plots]);
end

plot (steps, zero,  "Color", "Black");
title(['Amplitude damping - Bad states, Ancillas = ' mat2str(Ancillas)])
xlabel('Step') 
ylabel('Amplitude')
xlim([0 length(Amp(:,1))-1]);
hold off

Temp = [C0;C1;C2;C3;C4;C5;C6;C7;C8;C9;C10;C11;C12];
steps = 0:length(Temp(:,1))-1;
zero = zeros(1,length(Temp(:,1)));

figure (2)
clf;
hold on;
for i = 1:plots
    plot (steps, Temp(:,i), "Color", [1-((i-1)/plots) 0 i/plots]);
end

plot (steps, zero,  "Color", "Black");
title(['Amplitude damping - Ancilla states, Ancillas = ' mat2str(Ancillas)])
xlabel('Step') 
ylabel('Amplitude')
xlim([0 length(Temp(:,1))-1]);
hold off

% Probability of failure

P0 = C0.^2 .* Ancilla_states(1);
P1 = C1.^2 .* Ancilla_states(1);
P2 = C2.^2 .* Ancilla_states(1);
P3 = C3.^2 .* Ancilla_states(1);
P4 = C4.^2 .* Ancilla_states(2);
P5 = C5.^2 .* Ancilla_states(2);
P6 = C6.^2 .* Ancilla_states(2);
P7 = C7.^2 .* Ancilla_states(2);
P8 = C8.^2 .* Ancilla_states(3);
P9 = C9.^2 .* Ancilla_states(3);
P10 = C10.^2 .* Ancilla_states(3);
P11 = C11.^2 .* Ancilla_states(3);
P12 = C12.^2 .* Ancilla_states(3);


P = [P0;P1;P2;P3;P4;P5;P6;P7;P8;P9;P10;P11;P12;P12];
stepsP = 0:length(P(:,1))-1;
zero = zeros(1,length(P(:,1)));

figure (3)
clf;
hold on;
for i = 1:plots
    plot (stepsP, P(:,i), "Color", [1-((i-1)/plots) 0 i/plots]);
end

title(['Probability of failure, Ancillas = ' mat2str(Ancillas)])
xlabel('Step') 
ylabel('Probability')
xlim([0 length(stepsP)-1.5]);
hold off


% Good states

% Results are dependent on amplitude of bad state
bad_state = 3 % 3: bad=0, 4: bad=0.05, 8: bad=0.25
B1 = -A0 + 2*avg0;
B2 = B1;
B3 = -B2 + 2*avg2(bad_state);
B4 = B3./sqrt(p1_success(bad_state));
B5 = -B4 + 2*avg4(bad_state);
B6 = B5;
B7 = -B6 + 2*avg6(bad_state);
B8 = B7./sqrt(p2_success(bad_state));
B9 = B8;
B10 = -B9 + 2*avg9(bad_state);
B11 = B10;
B12 = -B11 + 2*avg11(bad_state);

Amp_good = [A0;B1;B2;B3;B4;B5;B6;B7;B8;B9;B10;B11;B12];
steps = 0:length(Amp(:,1))-1;
zero = zeros(1,length(Amp(:,1)));

figure (4)
clf;
hold on;
for i = 1:plots
    plot (steps, Amp_good(:,i), "Color", [1-((i-1)/plots) 1/2+i/(2*plots) 0]);
end

plot (steps, zero);
title(['Amplitude damping - Good states, bad = ' num2str(A0(bad_state)) ', Ancillas = ' mat2str(Ancillas)])
xlabel('Step') 
ylabel('Amplitude')
xlim([0 length(Amp(:,1))-1]);
hold off

avg0v = (avg0 * avg2)./avg2; % Present avg1 as vector.
Avg = [avg0v;avg0v;avg2;avg2;avg4;avg4;avg6;avg6;avg8;avg9;avg9;avg11;avg11];
steps = 0:length(Avg(:,1))-1;
zero = zeros(1,length(Avg(:,1)));

figure (5)
clf;
hold on;
for i = 1:plots
    plot (steps, Avg(:,i), "Color", [1-((i-1)/plots) 0 i/plots]);
end

plot (steps, zero,  "Color", "Black");
title(['Average amplitude, Ancillas = ' mat2str(Ancillas)])
xlabel('Step') 
ylabel('Amplitude')
xlim([0 length(steps)-1]);
hold off

figure (6)
clf;
hold on;
plot (steps, 2*abs(Amp_good(:,1)-Amp_good(:,plots-2)), "Color", [0 1 0]);
plot (steps, 2*abs(Amp(:,1)-Amp(:,plots-2)));
title(['Amplitude damping, bad = ' num2str(A0(bad_state)) ', Ancillas = ' mat2str(Ancillas)])
xlabel('Step') 
ylabel('Amplitude range')
legend ('Good states', 'Bad states')
xlim([0 length(Amp(:,1))-1]);
ylim([0 1.5]);




figure (7)
clf;
sgtitle(['Amplitude damping, Ancillas = ' mat2str(Ancillas)])

subplot(2,2,1)
hold on;
for i = 1:plots
    plot (steps, Amp(:,i), "Color", [1-((i-1)/plots) 0 i/plots]);
end

plot (steps, zero,  "Color", "Black");
title('Bad states')
xlabel('Step') 
ylabel('Amplitude')
xlim([0 length(Amp(:,1))-1]);
hold off


subplot(2,2,2)
hold on;
for i = 1:plots
    plot (steps, Temp(:,i), "Color", [1-((i-1)/plots) 0 i/plots]);
end

plot (steps, zero,  "Color", "Black");
title('Ancilla states')
xlabel('Step') 
ylabel('Amplitude')
xlim([0 length(Temp(:,1))-1]);
hold off



subplot(2,2,3)
hold on;
for i = 1:plots
    plot (steps, Amp_good(:,i), "Color", [1-((i-1)/plots) 1/2+i/(2*plots) 0]);
end

plot (steps, zero);
title(['Good states, bad = ' num2str(A0(bad_state))])
xlabel('Step') 
ylabel('Amplitude')
xlim([0 length(Amp(:,1))-1]);
hold off


subplot(2,2,4)
hold on;
for i = 1:plots
    plot (stepsP, P(:,i), "Color", [1-((i-1)/plots) 0 i/plots]);
end

title('Probability of failure')
xlabel('Step') 
ylabel('Probability')
xlim([0 length(stepsP)-1.5]);
hold off
