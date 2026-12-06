== XOR Linear Basis

=== What it is

An XOR basis stores independent bit vectors over GF(2). Every XOR of the input values can be represented by XORing some basis vectors. It is useful when the chosen subset is unrestricted and only the resulting XOR matters.

=== Use cases

- Test whether a target XOR is achievable, count distinct subset XORs, or maximize XOR after choosing any subset.
- For static range maximum-XOR queries, sweep the right endpoint and keep each basis vector's latest usable position. A vector with position at least `l` participates in the range `[l,r]`.
- For point updates and range queries, store a basis in each segment-tree node and merge child bases. A merge inserts at most `B` vectors, so it costs $O(B^2)$.

This does not track subset size, order, or other constraints. Use a richer state if those affect which subsets are allowed.

=== Complexity

For bit width $B$, insertion, membership, and maximum-XOR queries take $O(B)$. A basis uses $O(B)$ words; merging two bases costs $O(B^2)$.

=== Template and range variant

#raw(read("code.cpp"), lang: "cpp", block: true)
