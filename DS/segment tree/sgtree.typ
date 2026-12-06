#set text(size: 10pt)
#set par(justify: true)

== Segment Tree

=== 1. What it is

*Idea:* a binary tree over an array. The node $v$ covers a segment $[l, r]$ and stores a summary of it (sum, min, max, gcd, count, ...). Its children cover the two halves, split at $m = (l + r) / 2$.

$ "node"(v) = "combine"("node"(2v), "node"(2v + 1)) $

- *Point update:* go down to the leaf, change it, recompute the nodes on the way back. $O(log n)$.
- *Range query:* a segment splits into $O(log n)$ nodes of the tree, combine their summaries. $O(log n)$.
- Memory: $4n$ nodes (the recursive version).
- The operation must be associative (sum, min, max, gcd, xor, matrix product).

=== 2. Tricks

- *Range update with point query:* put the tag $+x$ on the $O(log n)$ nodes that cover $[l, r]$ and never push it down. The value of position $i$ is $a_i$ plus the sum of the tags on the path from the root to the leaf $i$.
- *K-th value in a prefix:* build a persistent tree over the compressed values (a node stores a count) with one version per prefix. In version $i$ go left if $k <= "cnt"("left")$, else set $k arrow.l k - "cnt"("left")$ and go right.
- *K-th value in a range:* use the same tree and descend in the versions $r$ and $l - 1$ together, with $c = "cnt"_r ("left") - "cnt"_(l-1) ("left")$ in place of $"cnt"("left")$.

=== 3. Code

#raw(read("code.cpp"), lang: "cpp", block: true)

=== 4. Dynamic segment tree

#raw(read("code1.cpp"), lang: "cpp", block: true)

=== 5. Guided descent and pruning

*K-th element:* store nonnegative frequencies (or counts) in each node. To find the 1-based `k`-th item, descend left when the left-child count is at least `k`; otherwise subtract that count and descend right. This takes $O(log n)$, faster than binary-searching positions with a range query ($O(log^2 n)$). Use it for order statistics, the first prefix reaching a target sum, or selecting a rank from compressed coordinates.

*Prune by a summary:* skip a node when its summary proves that no answer is inside. For range `a[i] %= x`, store segment maximum and skip when `max < x`; only affected leaves are visited. With nonnegative values and `x > 0`, each effective modulo reduces a positive value by at least half. Similar pruning works for floor square root and division by at least 2. This is an amortized bound over effective changes, not a worst-case $O(log n)$ per update.

#raw(read("code2.cpp"), lang: "cpp", block: true)
#raw(read("code3.cpp"), lang: "cpp", block: true)

=== 6. Structured lazy updates

Lazy propagation is an action on a node summary, and tags must compose in the same order as the updates.

- *Function composition:* if every position stores a function on a small domain, store its lookup table. The merge `right(left(x))` is associative but usually not commutative. Use it for range maps or transformations applied in order.
- *Arithmetic progression additions:* for adding `a + d*(i-l)` over `[l,r]`, rewrite the update as `c + d*i`, with `c = a - d*l`. Store `(c,d)` and add `c*len + d*sumIndices` to a range-sum node. Useful for adding ramps or index-weighted values.
- *Matrix/geometric sequence additions:* if a range receives `v, A v, A^2 v, ...`, store the starting vector as the lazy tag. A right child beginning after `lenLeft` terms receives `A^lenLeft v`. Use this for repeated linear recurrences; preserve matrix multiplication order.
- *Coordinate compression:* when all update/query coordinates are known, compress them to ranks for a dense tree. Preserve the original interval lengths when updates affect physical distances.
