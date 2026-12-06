== Two-Dimensional Prefix and Difference Arrays

=== Rectangle sums

Build `P[i][j]` as the sum of the rectangle from `(1,1)` through `(i,j)`. Inclusion-exclusion answers any inclusive rectangle in $O(1)$ after $O(n m)$ preprocessing.

=== Rectangle updates, point queries

For an offline rectangle addition on `[a..c] x [b..d]`, apply four signed corner changes to a 2D difference array, then prefix-sum it to recover each cell. For online point queries, store the difference array in a 2D Fenwick tree.

=== When to use it

- Static grid rectangle sums: 2D prefix sums.
- Offline rectangle adds followed by reading the whole grid: 2D difference array.
- Point updates with rectangle sums, or rectangle adds with point queries online: 2D Fenwick tree.
- Maximum-sum subrectangle: compress pairs of boundaries along the smaller dimension and run Kadane on the other, $O(min(n,m)^2 max(n,m))$.

=== Template (1-based inclusive coordinates)

#raw(read("code.cpp"), lang: "cpp", block: true)
