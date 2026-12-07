== XOR Linear Basis

=== What it is

An XOR basis stores independent bit vectors over GF(2). Every XOR of the input values can be represented by XORing some basis vectors. It is useful when the chosen subset is unrestricted and only the resulting XOR matters.

=== Use cases

- Test whether a target XOR is achievable, count distinct subset XORs, or maximize XOR after choosing any subset.
- For static range maximum-XOR queries, sweep the right endpoint and keep each basis vector's latest usable position. A vector with position at least `l` participates in the range `[l,r]`.
- For point updates and range queries, store a basis in each segment-tree node and merge child bases (see below). A merge inserts at most `B` vectors, so it costs $O(B^2)$.

This does not track subset size, order, or other constraints. Use a richer state if those affect which subsets are allowed.

=== Complexity

For bit width $B$, insertion, membership, and maximum-XOR queries take $O(B)$. A basis uses $O(B)$ words; merging two bases costs $O(B^2)$.

=== Template and range variant

#raw(read("code.cpp"), lang: "cpp", block: true)

=== XOR basis segment tree

Use it when the array changes between queries; for a static array `RangeXorBasis` above is faster ($O(B)$ per query).

- `set(p, x)` rebuilds the leaf and its $O(log n)$ ancestors; `query(l, r)` merges $O(log n)$ node bases into one, then any basis question works on the result: `max_xor`, `contains`, the rank, $2^"rank"$ distinct subset XORs.
- Memory is the bottleneck: $2n$ nodes of `B` words. Keep `B` at the real bit width; for 64-bit values switch `int` to `unsigned long long` and expect about $1 "KB"$ per element.
- *Range XOR update* `a[l..r] ^= x`: $"span"{a_l, ..., a_r} = "span"{a_l, thick a_l plus.o a_(l+1), ..., thick a_(r-1) plus.o a_r}$. Keep $d_i = a_i plus.o a_(i-1)$ in this tree (the update only changes $d_l$ and $d_(r+1)$) and $a_l$ in a Fenwick tree of XOR differences; query = basis of $d_(l+1..r)$ plus $a_l$.

#raw(read("code1.cpp"), lang: "cpp", block: true)
