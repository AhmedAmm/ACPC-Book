== Tree DP Patterns

=== Small-to-large subtree merging

When each subtree builds a set or map of information, merge the smaller container into the larger one. Each moved element enters a container at least twice as large, so it moves at most $O(log n)$ times. Use this for subtree color counts, distinct labels, and frequency maps. For duplicate keys, measure the number of stored entries rather than the number of original nodes.

*DSU on tree (sack):* keep the largest child subtree's frequency state, clear temporary light-child data, then add the light subtrees and current vertex. It answers many per-vertex subtree statistics when each add is cheap. Use a small-to-large container when you need a persistent summary at every vertex; use sack when one global state and offline traversal suffice.

=== Tree knapsack

For a cardinality DP on a tree, a subtree of size `s` only has states `0..s`. Merge children with a fresh buffer, combining compatible counts. This appears in selecting exactly `K` vertices with local or connectivity constraints. Impossible states need `NEG_INF`; never add values to an impossible state.

The code below maximizes the weight of a connected set of exactly `K` vertices containing a chosen root. Its straightforward merges use $O(n^2)$ worst-case time and $O(n K)$ DP storage; a cap `K` can make it faster.

#raw(read("code.cpp"), lang: "cpp", block: true)

=== Rerooting DP

Rerooting computes a tree answer for every possible root in two passes. First compute each child's contribution toward its parent; then pass the best contribution from the parent side to each child, excluding that child's own branch. Keep the best and second-best child contributions so each exclusion is $O(1)$.

*Use it for:* best path starting at every vertex, sum of distances from every root, and other problems where a node's answer combines contributions from its neighboring subtrees. For associative aggregates, prefix/suffix merges can exclude one neighbor.

#raw(read("code1.cpp"), lang: "cpp", block: true)
