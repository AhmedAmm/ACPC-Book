== Sliding Window DP Optimization

=== What it is

*Problem:* a DP state depends on the minimum or maximum value among a consecutive range of earlier states, and that range moves forward as the index increases. For example, $"dp"[i] = "cost"[i] + min_(j in [i-k, i-1]) "dp"[j]$.

*Idea:* maintain the active values in a queue that supports adding at the back, removing at the front, and querying both minimum and maximum. The two-stack queue stores an aggregate minimum and maximum in each stack, so every queue operation takes amortized $O(1)$ time.

*When it applies:* the candidate indices form a sliding contiguous window, and each candidate's value is fixed when inserted. Use the minimum for min-cost transitions or the maximum for max-score transitions. If the best candidate can come from an arbitrary set of indices, or values change after insertion, this queue may not fit; consider a segment tree or another structure.

=== Complexity

- With one insertion and at most one removal per DP state, total time is $O(n)$ amortized and memory is $O(k)$ for a window of width $k$.
- Each individual operation is amortized $O(1)$; a single `pop()` can move all elements between stacks, but each element moves at most once.
- If a state checks $k$ previous states directly, it takes $O(n k)$ time. The queue reduces this to $O(n)$ when the transition uses only a window minimum or maximum.

=== Template (queue with minimum and maximum)

#raw(read("code.cpp"), lang: "cpp", block: true)

=== Example: minimum-cost transition over the last $k$ states

#raw(read("code1.cpp"), lang: "cpp", block: true)
