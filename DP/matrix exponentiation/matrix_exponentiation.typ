== Matrix Exponentiation

=== What it is

*Problem:* a state changes by the same linear rule for a very large number of steps. Simulating all $k$ steps may be too slow.

*Idea:* write one step as a matrix transition. With a column state vector, $v_(t+1) = A v_t$, so after $k$ steps $v_k = A^k v_0$. Binary exponentiation computes the power in $O(n^3 log k)$ for an $n times n$ matrix. If only the final state vector is needed, apply selected squared powers directly to the vector in $O(n^2 log k)$.

*Common uses:* compute terms of linear recurrences (such as Fibonacci), count walks of exactly $k$ edges in a graph, or apply a finite-state transition many times.

*Cost:* multiplying two $n times n$ matrices takes $O(n^3)$, so binary exponentiation takes $O(n^3 log k)$ time. A matrix-vector multiplication takes $O(n^2)$.

*Orientation:* with column vectors, put the transition from state $j$ to state $i$ at `A[i][j]`. Then `A * v` produces the next state. For row vectors, reverse this convention and use `v * A` consistently.

=== Notes

- The identity matrix is the answer for exponent $0$.
- Reduce every accumulated sum modulo `MOD`; use `__int128` for the product when `MOD` can be large. For `MOD` near $10^9$, signed 64-bit multiplication is safe.
- Matrix multiplication is not commutative. Keep the multiplication order consistent with the state-vector orientation.
- Use this for linear recurrences, counting walks of length $k$, and finite-state transitions. For a recurrence of order $d$, make a $d$-element state vector so each step is a matrix transition.
- If only one vector result is needed and $k$ is huge, binary powering can apply selected powers directly to the vector in $O(n^2 log k)$ after building/squaring matrices.
- `multiply(A, v)` applies one matrix transition to a state vector. `apply_power(A, k, v)` applies $k$ transitions without constructing the full result matrix.

=== Template (modular matrix power)

#raw(read("code.cpp"), lang: "cpp", block: true)

=== Example: Fibonacci number

#raw(read("code1.cpp"), lang: "cpp", block: true)
