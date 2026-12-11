_The material in this repository is work in progress. Recent advances in AI force me to release this early. I also fear that this material may have illegally been leaked into the training data of frontier LLMs._

## Quantum 3SAT solver

This repository introduces the linear quantum attenuator, a three-qubit quantum gate or operation used for solving a Boolean satisfiability problem expressed in 3SAT format.

### 3SAT

3SAT is a way of expressing a Boolean satisfiability problem in the conjunctive normal form (CNF) as a set of three-variable clauses. Each clause consists of three literals (a variable or its negation) and excludes 1/8 of all valuations. 3SAT is the canonical NP-complete problem. If it could be solved in polynomial time, then the complexity class NP would equal the complexity class P (P=NP) 

Suppose we have a 3SAT problem with _n_ variables and _m_ clauses. A trivial algorithm for a classical computer with unlimited memory is to represent all the possible truth values of the variables as a bit vector of 2^_n_ states. Initialize all the bits as 1. Then go through all the clauses one-by-one and for each clause flip one eighth of the states from one to zero. If after all the clauses are processed, the bit vector still has any bits marked as 1, they are the valuations that satisfy the Boolean satisfiability problem.

An adaptation of this of this approach to a quantum computer is to start with a superposition of all possible valuations or states. Then go through all the clauses one by one and incrementally decrease the amplitude of the excluded states. This approach has been proposed before, but all the proposals depend on some physically impossible irreversible or non-unitary gate with no implementation in a quantum computer.

### Linear quantum attenuator

Amplitude amplification, as used in Grover’s algorithm, can only amplify states if the number of good states is less than half of all states. It is most effective if one fourth of states is good. To solve 3SAT, one would need to amplify 7/8 of states and attenuate the remaining 1/8. To achieve this, the linear quantum attenuator first inverts the amplitude of all states with a diffuser, then amplifies the bad states in the inverse direction and finally inverts the amplitudes of states again.

For the algorithm to work, all amplitudes must stay positive and real. Running the algorithm for too long or using too strong amplification will cause negative amplitudes to emerge and the system to lose “coherence”. To limit the amount of amplification or attenuation, a number of ancillary qubits are used to balance the operation.

After each firing of the attenuator, the ancilla qubits must be returned to their initial position. This is done by measuring the state of the ancilla qubits. The operation was successful, if the ancilla qubits are measured as |000⟩. There is a small change that the measurement returns a value other than |000⟩. If so, the operation has failed. In this basic form the algorithm has an exponential failure rate. For problems of unlimited size, the probability of failure must be reduced by further reducing the attenuation. 

The linear quantum attenuator works on three qubits at a time, but amplifies and attenuates *all* states in parallel. This gives the algorithm an exponential speedup over classical computing.

It is not necessary for the algorithm to produce a single solution in a quantum state. All that is needed is for the probability of measuring a valid solution state increases from the initial value. Every invocation of the quantum attenuator can reduce the entropy of the system by up to ~0.15 shannons or 0.1 nats.

### Scalability

Scalability of the algorithm will be addressed separately.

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
