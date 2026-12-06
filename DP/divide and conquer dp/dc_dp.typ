== Divide and Conquer DP Optimization

=== What it is

*Problem:* partition a sequence into groups, with a transition such as $"dp"[g][r] = max_(l <= r) ("dp"[g-1][l-1] + "cost"(l,r))$. Trying every split for every state takes $O(k n^2)$ for $k$ groups and $n$ positions.

*Idea:* when the best split point is monotone, the best `l` for a larger `r` cannot be smaller than the best `l` for a smaller `r`. Compute the midpoint's best split, then recurse on the left and right ranges with tighter split bounds. If `cost(l,r)` supports adding/removing an endpoint, a moving interval can maintain it while candidate splits are checked.

=== When to think of it

- The DP has a split-point transition over a contiguous segment, and a proof or known property guarantees monotone optimal split points.
- Segment cost can be queried quickly, either directly or by maintaining a window with `add(index)` and `rem(index)`.
- Common examples include partitioning an array into groups with a Monge/quadrangle-inequality cost. Verify monotonicity for the exact min/max transition; it does not hold for every interval cost.

=== Usage and complexity

- For each layer `g`, compute `dp[g][r]` for `r = g..n`. Search split starts `l` from the previous layer's valid range through `r`.
- `move(l, r)` makes the maintained interval exactly `[l, r]`; `ans` must equal `cost(l,r)` afterward.
- Initialize impossible states to negative infinity for maximization (positive infinity for minimization). Do not let an impossible previous state become a candidate.
- Candidate evaluations drop from $O(k n^2)$ to $O(k n log n)$ when cost lookup is $O(1)$. If cost is maintained by endpoint updates, also account for the total number and cost of `add`/`rem` calls in the chosen traversal.

=== Template (maximization with moving interval cost)

#raw(read("code.cpp"), lang: "cpp", block: true)

=== Example: maximize distinct values across exactly $k$ groups

#raw(read("code1.cpp"), lang: "cpp", block: true)
