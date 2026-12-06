== Bitmask DP

=== What it is

*Problem:* $n <= 20$ items, and the answer depends on *which set* of items is already used (visit all cities, assign all jobs, cover all elements, ...).

*Idea:* store the set as a bitmask `mask` (bit $i$ set $=>$ item $i$ used). Usually add the *last item* `u` to the state, because the next move depends on it.
- State: `dp[mask][u]` = number of ways (or min cost) when the items in `mask` are used and the last one is `u`.
- Transition: pick an unused `v` (`!(mask >> v & 1)`), go to `dp[mask | 1 << v][v]`.
- Answer: at `mask == (1 << n) - 1`.

=== Notes

- Complexity: $O(2^n dot.op n^2)$ time, $O(2^n dot.op n)$ memory. $n = 20$: $approx 4 dot.op 10^8$ simple ops, fine; memory $2^20 dot.op 20$ `long long` $= 160$ MB, use `int` if it fits.
- Iterative: loop `mask` in increasing order, since `mask | 1 << v > mask`. Skip states with `dp = 0` for speed.
- Fixed start $s$: start at `dp[1 << s][s]`. Fixed end $t$: skip masks that contain $t$ but are not full (example below).
- Cycle (TSP): fix start $0$, answer $min_u ("dp"["full"][u] + "cost"(u, 0))$.
- Without a last item (assignment: person `popcount(mask)` takes job `v`): `dp[mask]` only, $O(2^n dot.op n)$.
- Submasks of `mask`: `for (int s = mask; s; s = (s - 1) & mask)`. Over all masks: $O(3^n)$.
- Useful builtins: `__builtin_popcount(mask)`, `__builtin_ctz(mask)` (lowest set bit).

=== Template (recursive)

#raw(read("code.cpp"), lang: "cpp", block: true)

=== Example: Hamiltonian paths from 1 to n

#raw(read("code1.cpp"), lang: "cpp", block: true)
