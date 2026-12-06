== Euler Tours and Tree Path Aggregates

=== Preorder flattening

Record `tin[u]` when entering `u` and `tout[u]` at the final position in its subtree. Each vertex appears once; subtree `u` becomes the contiguous range `[tin[u], tout[u]]`. Use a Fenwick tree or segment tree for subtree sums, updates, minima, or other range aggregates. Ancestor checks become `tin[u] <= tin[v] && tin[v] <= tout[u]`.

=== Root-prefix path queries

For vertex weights, let `pref[u]` be the sum from the root through `u`. For `w = lca(u,v)`, path sum is `pref[u] + pref[v] - 2*pref[w] + weight[w]`. For edge weights stored at each non-root vertex, omit `weight[w]`. XOR uses the same path idea with XOR instead of addition.

If vertex weights change, a difference Fenwick tree over preorder supports root-prefix sums: add `+delta` at `tin[u]` and `-delta` at `tout[u]+1`; query the prefix at `tin[v]`. Combine these root-prefix values with LCA for path queries.

=== Which structure to use

- Static subtrees: preorder interval plus prefix sums or a sparse table.
- Dynamic subtree values: preorder interval plus Fenwick or segment tree.
- Dynamic path aggregates: HLD plus a segment tree, already covered in the HLD topic.
- Path order statistics: persistent frequency roots for root-to-vertex paths, then combine roots for `u`, `v`, `lca(u,v)`, and its parent.
- Offline subtree or path statistics with cheap add/remove operations: flatten by Euler tour and use Mo's algorithm on the resulting ranges.

An Euler tour is a flattening order, not a guarantee that every tree path is one contiguous range. Use LCA, root-prefix formulas, or HLD for general paths.
