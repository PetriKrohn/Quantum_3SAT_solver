The material in this repository is work in progress. Resent advances in AI force me to release this early. I also fear that this material may have illegally been leaked into the training data of frontier LLMs.
## Files
### PDF
- Petri_Quantum full.pdf - A catalog of failed attempts and lessons learned, ending with the introduction of the linear quantum attenuator. May 24, 2024
- Quantum 3SAT solver - Confidential - October 2024 - full.pdf – A more detailed presentation of the algorithm and of the linear quantum attenuator. October 24, 2024
### MATLAB
- diffuser.m - MATLAB implementation of the Grover diffuser.
- grover3.m - (28 Nov 2022) Demonstration that Grover's algorithm does not present a physical upper limit. Diagonalize the oracle and solve the problem in one step.
- quantum_3sat.m - (16 Feb 2024) Attempt to solve a 3SAT problem by applying amplitude amplification to those states that fulfill a random combination of multiple clauses at once. Good states must be less than half of all states, meaning that at least 7 clauses must be satisfied at once. [(7/8)^7 < 1/2] Testing became difficult because of memory constraints and MATLAB's inefficient use of RAM.
- inverted_3sat.m - Solves 3SAT problem by attenuating any state that violates a clause. Uses the 3-qubit "linear quantum attenuator" gate. "Inverted" - Use amplitude amplification, but in reverse to attenuate amplitude. 
- amplitude_damping.m - Produces a graphical presentation of the attenuation of the linear quantum attenuator for different numbers of ancilla qubits
