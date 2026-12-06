== Convex Hull Trick (Dynamic Line Container)

=== What it is

*Problem:* each DP transition chooses the best of many expressions of the form $k x + m$, where a candidate line is added over time. For example, $"dp"[i] = min_(j < i) (a_j x_i + b_j)$.

*Idea:* represent each previous choice as a line `y = k*x + m`. Query the structure at the current `x` to get the best candidate, then insert the new line for future states. This dynamic version allows slopes and query positions in arbitrary order.

=== When to think of it

- Expand a DP transition and look for a term that is linear in the current value. For example, $"dp"[i] = min_(j < i) ("dp"[j] + (h_i-h_j)^2 + C)$ can be rearranged into a query of lines at $x=h_i$.
- Use this line container when candidates are inserted online and both slopes and query $x$ values may be unordered.
- If slopes are monotonic, a simpler deque-based convex hull trick can be used. If slopes and queries are both monotonic, that version can be especially simple and fast.

=== Usage and complexity

- `add(k, m)` inserts $y = k x + m$.
- `query(x)` returns the *maximum* value among inserted lines at $x$; insert at least one line first.
- Insert each eligible previous DP state before querying if the transition permits it; for `j < i`, query first, then insert the line for state `i`.
- Each insertion and query takes $O(log n)$ time; storing $n$ lines takes $O(n)$ memory.
- For a minimum, negate both line coefficients, query the maximum, then negate the result. Keep all products, intercepts, and intersection breakpoints within signed 64-bit range.

=== Template (integer maximum queries)

#raw(read("code.cpp"), lang: "cpp", block: true)

=== Example: quadratic DP optimization

#raw(read("code1.cpp"), lang: "cpp", block: true)

=== Optimization: monotone deque CHT

When slopes are inserted in decreasing order *and* query $x$ values arrive in nondecreasing order, a deque can replace the dynamic line container. Each line is inserted and removed at most once, so the total time is $O(n+q)$ for $n$ inserted lines and $q$ queries. The implementation below returns the minimum and uses integer comparisons rather than floating-point intersections.

#raw(read("code2.cpp"), lang: "cpp", block: true)

*Usage:* insert all candidates that are valid for the current DP state, query at the current $x$, then insert the current state's line for future queries. For the recurrence $"dp"[i] = min_(j < i)("dp"[j] + (h_i-h_j)^2 + C)$, if `h` is nondecreasing, insert line `(-2*h[j], dp[j] + h[j]*h[j])` and compute `dp[i] = h[i]*h[i] + C + query(h[i])`.

#raw(read("code3.cpp"), lang: "cpp", block: true)
