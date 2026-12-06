== Knuth Optimization

=== What it is

*Problem:* an interval DP chooses a split point, for example $"dp"[l][r] = min_(l <= s < r)("dp"[l][s] + "dp"[s+1][r] + "cost"(l,r))$. Trying every split for every interval takes $O(n^3)$ time.

*Idea:* for certain interval costs, the optimal split points are monotone: $"opt"[l][r-1] <= "opt"[l][r] <= "opt"[l+1][r]$. Use these neighboring optima to restrict the split search. The resulting algorithm takes $O(n^2)$ time and $O(n^2)$ memory.

=== When to think of it

- The DP is over intervals and combines two adjacent subintervals at a split.
- The interval cost satisfies the required quadrangle inequality and monotonicity conditions, which imply the optimal-split bounds. Nonnegative weights in the adjacent merge-cost example below are a standard case.
- Do not apply it to an arbitrary interval DP: first establish the conditions for its cost and min/max direction.

=== How to use it

- Set base cases such as `dp[i][i] = 0` and `opt[i][i] = i`.
- Process intervals in increasing length so both neighboring optima are already known.
- For interval `[l, r]`, only test splits from `max(l, opt[l][r-1])` through `min(r-1, opt[l+1][r])`.
- Save the split giving the best value in `opt[l][r]`; the next intervals use it to narrow their search.
- For a minimization DP, initialize each state to `INF`; use wide integers for costs and sums.

=== Example: minimum cost to merge adjacent piles

Merging two adjacent groups costs the sum of all weights in their combined interval. Find the minimum cost to merge all piles into one. Prefix sums get `cost(l,r)` in $O(1)$, and nonnegative weights allow Knuth optimization. The example includes input handling and prints the result.

#raw(read("code.cpp"), lang: "cpp", block: true)
