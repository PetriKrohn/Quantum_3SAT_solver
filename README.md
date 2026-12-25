_The material in this repository is work in progress. Recent advances in AI force me to release this early. I also fear that this material may have illegally been leaked into the training data of frontier LLMs._

# Quantum 3SAT solver

This repository introduces the linear quantum attenuator, a probabilistic quantum gate or operation with a very high success rate. The success rate can be further tuned to match any problem size. This three-qubit operation can be used on a quantum computer to effectively solve Boolean satisfiability problems expressed in 3SAT format.

## 3SAT

3SAT is a way of expressing a Boolean satisfiability problem in the conjunctive normal form (CNF) as a set of three-variable clauses. Each clause consists of three literals (a variable or its negation) and excludes 1/8 of all valuations. Suppose for example that our problem has a clause (A or not B or C), then (A and B and C) and (A and not B and C) are possibly parts of a solution, but (not A and B and not C) is not. 3SAT is the canonical NP-complete problem. If it could be solved in polynomial time on a classical computer, then the complexity class **NP** would equal the complexity class **P** (**P** = **NP**) 

Suppose we have a 3SAT problem with _n_ variables and _m_ clauses. A trivial algorithm for a classical computer with unlimited memory is to represent all the possible truth values of the variables as a bit vector of 2^_n_ states. Initialize all the bits as 1. Then go through all the clauses one-by-one and for each clause flip one eighth of the states from one to zero. If after all the clauses are processed, the bit vector still has any bits marked as 1, they are the valuations that satisfy the Boolean satisfiability problem.

An adaptation of this of this approach to a quantum computer is to start with a superposition of all possible valuations or states. Then go through all the clauses one by one and incrementally decrease the amplitude of the excluded states. This approach has been proposed before, but all the proposals depend on some physically impossible irreversible or non-unitary gate with no implementation in a quantum computer.

Modern SAT solvers can solve problems with up to millions of variables, but will struggle on problems of under 100 variables, if the problems are randomized, balanced or triangle-free and have a clause to variable ratio in the phase transition region of around 4.26. These are exactly the same problems that the quantum algorithm presented here can solve effectively. Large problems should first be reduced by a classical SAT solver to a difficult core problem before applying the quantum algorithm.

## Linear quantum attenuator

Amplitude amplification, as used in Grover’s algorithm, can only amplify states if the number of good states is less than half of all states. It is most effective if one fourth of states is good. To solve 3SAT, one would need to amplify 7/8 of states and attenuate the remaining 1/8. To achieve this, the linear quantum attenuator first inverts the relative amplitude of all states with a Grover diffuser, then amplifies the bad states in the inverse direction and finally inverts the amplitudes of states again.

For the algorithm to work, all amplitudes must stay positive and real, i.e. all amplitudes must have the same phase. Running the algorithm for too long or using too strong amplification will cause negative amplitudes to emerge and the system to lose “coherence”. To limit the amount of amplification or attenuation, a number of ancillary qubits are used to balance the operation.

After each firing of the attenuator, the ancilla qubits must be returned to their initial position. This is guaranteed by measuring the state of the ancilla qubits after the operation has finished. The operation was successful, if the ancilla qubits are measured as |000⟩, the same as the initial state. There is a small change that the measurement returns a value other than |000⟩. If so, the operation has failed. In this basic form the algorithm has an exponential failure rate. For problems of unlimited size, the probability of failure must be reduced by further reducing the attenuation. 

The linear quantum attenuator works on three qubits at a time, but amplifies and attenuates *all* states in parallel. This gives the algorithm an exponential speedup over classical computing.

### How to measure the work done?
It is not necessary for the algorithm to produce the exact solution in a quantum state. All that is needed is for the probability of measuring a valid solution state increases from the initial value. More precisely, for each qubit, the probability of measuring a value, 0 or 1, that is part of a valid solution must be more than 50%.

A system of _n_ qubits in its initial superposition state has _n_ Shannons or bits of entropy. Every invocation of the quantum attenuator can reduce the entropy of the system by up to ~0.15 Shannons. The computational work done by one run of the algorithm is the change of the entropy of the system. As we shall show later, even a limited but fixed reduction in entropy can solve problems of arbitrary size in polynomial time.

## Scalability
_(This section covers new material from the April 2026 that is not included in the PDF slides or in the simulator code. To understand it, you should view the slides first.)_

To solve a 3SAT problem we need to fire the linear quantum attenuator multiple times for each clause in the problem. Preferably, we would work on all clauses in parallel and disturb the quantum state only in small differential steps. The quantum attenuator operator has a small probability of failure. This limits the number of times the attenuator can be fired for any single run of the quantum 3SAT solver. For longer runs, the probability of failure grows exponentially. 

### Why we need to reduce the attenuation
The quantum attenuator with 4 ancilla qubits can be fired in the order of a thousand times before a failure is expected. This is enough for solving problems with under 100 variables. For larger problems we need to decrease the probability of failure by reducing the attenuation. The probability of failure is the smallest when the system state is at its initial state of an equal superposition of all possible states. On small problems, where the computational work is greatest relative to the number of variables, the failure rate increases when the system state diverges from the initial state and quantum states linked by a clause have different amplitudes.

There are two ways of reducing the attenuation,
1) by adding more ancilla qubits to the linear quantum attenuator, and
2) by firing an operation only partially by expanding the state space with a state multiplexer and executing the gate only in one of the multiplexed states.

Both methods use sets of reusable ancillary qubits to limit the attenuation. As the ancilla qubits need to be returned to their initial states and measured, both methods have separate but small probabilities of failure. For large problems, both methods must be used at once. There is a complex relationship between the failure probabilities of the two methods.

### The state multiplexer
The state multiplexer works by setting a set of ancilla qubits to |00...0⟩ and applying a Hadamard gate on each of them to form a superposition of states or subspaces. Then selectively perform the operation on only one of superimposed subspaces. Finally apply the Hadamard gates again to return the ancilla qubits to the  |000⟩ state. To prevent the growth of the state space and to reuse the ancilla qubits, the ancilla qubits need to be measured. If the measurement returns |000⟩, the operation was successful, otherwise it was a failure and the quantum calculation must start from the beginning.

For small disturbances of the amplitude of states, the probability of failure has a quadratic dependency on the change of amplitude. By using more ancilla qbits in the linear quantum attenuator and reducing the attenuation or “disturbance”, we can reduce the failure rate of the state multiplexer. By reducing the attenuation to one half, we can reduce failure rate to one fourth and thus quadruple the number of operations that could be performed in any single run of the algorithm. The total amount of computational work that could be done, as measured in Shannons would be doubled. This analysis however does not take into account the increased probability of the quantum attenuator failing.

Increasing the number of ancilla qubits in the state multiplexer increases the number of times the linear quantum attenuator can be fired, but does not increase the amount of work that can be done. The aggregate failure rate is at its minimum if only one ancilla qubit is used and nearly doubles when a large number of qubits is used.

### Optimizing the number of ancilla qubits
The linear quantum attenuator with 3 ancilla qubits has a zero or near zero probability of failure in the initial evenly distributed state. It has however an attenuation that is far too great for large problems. Reducing the attenuation with a state multiplexer is likely impractical because of the large disturbance and the resulting high rate of failure of the multiplexer. Quantum attenuator configurations with more ancilla qubits are better suited for combining with the quantum state multiplexer. One needs to balance the failure rate of the quantum attenuator with the failure rate of the multiplexer.

### Impedance matching — the alpha gate
When the quantum attenuator operates on eight states, there is a specific amplitude of the bad state that produces a zero error probability. For 3 ancilla qubits this amplitude value is around one eighth of the sum of amplitudes. The same 1/8 is also the relative amplitude of individual states in the initial  even superposition of states of the system. This “impedance match” would make the 3-qubit attenuator optimal for the task. The attenuation with 3 ancilla qubits is however too large. For large problems, it produces an excessive error rate for the state multiplexer. For small problems with no use of a multiplexer, it quickly produces a large variation in the relative amplitudes that will lead to a failure of the quantum attenuator.

The failure rate of the state multiplexer grows quadratically with the disturbance. For large problems, we need a quantum attenuator with a low attenuation and a larger number of ancilla qubits. For these attenuators, the zero error point decreases along with the attenuation. It may be possible to adjust the relative amplitude of the eight states involved by a reversible alpha gate.

The alpha gate moves amplitude away from the bad state and nearby states and moves it to the opposite states. In this it is somewhat similar to the linear quantum attenuator and to Walters’ hypothetical decimator gate. It operates by simply rotating each of the three qubits around the y-axis by the angle α. To match the expected amplitude of a bad state of around 1/8 to the optimal input amplitude to of the quantum attenuator, one would rotate each qubit away from the bad state. After the quantum attenuator is fired, one would presumably run the alpha gate in the reverse direction to restore the state closer to the original.

This approach is untested in simulations. It is also unknown if the α gate alone could be used to solve 3SAT. The alpha gate is not needed for the following conclusion.

### Why NP is in BQP?

Suppose we have a workflow that can fire the linear quantum attenuator *n* times in a row with an aggregate probability of failure less than 1/3 and thus reduce the entropy by *e* nats or Shannons. By adding one ancilla qubit to the state multiplexer, we can create a workflow that can fire twice as many times (2*n*) and still reduces the entropy by the same amount (*e*). Suppose our problem now has twice the number of variables than before. As we have produced an equal number of work, the states of individual qubits have moved toward the good value by half as much. As the amplitude change from the original 50/50 distribution is differentially small, the probability of measuring the good value is near linear to the change in amplitude.

(This analysis is valid for large problems with a large number of ancilla qubits. If we start from a system with only one qubit in the state multiplexer, we need an aggregate probability of failure less than 1/6 (5/6 success) to stay within the probability of success of more then 2/3 as we increase the number ancilla qubits in the multiplexer.)

Measuring individual qubits gives us a Gaussian distribution between correct and incorrect values. Suppose the probability of measuring the correct value is 50% + d and we need to do *m* measurements to guess the correct value with our required confidence. If we now reduce the probability of measuring the correct value to 50% + d/2, we will need 4*m* measurements to reach the same degree if confidence.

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

## Artificial Intelligence 
No part of this repository was produced with the help of AI.
