== Range-Parallel DSU

=== What it does

An ordinary DSU merges single elements. A range-parallel DSU merges corresponding positions of two equal-length intervals: for every offset `t`, it enforces `left + t` equivalent to `right + t`.

It keeps a DSU for each block length $2^b$. A union at level `b` means the two whole blocks are equivalent. Once all constraints are entered, propagate each block union to its two half-block unions until level 0; that DSU then represents equivalence classes of individual positions.

=== When to use it

- Constraints say two substrings or array ranges are equal position by position.
- Use the resulting classes in a counting problem. For example, an LCP lower-bound constraint `(i, j, len)` says the ranges `[i, i + len)` and `[j, j + len)` are equal. After finding the classes, over an alphabet of size `sigma`, the number of strings is `sigma^components`.
- The ranges must have equal length. This does not solve general range connectivity queries or answer arbitrary DSU queries after every update.

=== Complexity

For `n` positions and `m` equal-range constraints, each constraint adds $O(log n)$ block unions. Propagation scans $O(n log n)$ block starts. With path compression and union by size, total time is $O((n log n + m log n) alpha(n))$, and memory is $O(n log n)$.

=== Example

For `n = 6`, requiring positions `[1..4]` to equal `[3..6]` forces `1=3=5` and `2=4=6`, giving two equivalence classes. For an alphabet of size 26, these classes would give $26^2 = 676$ valid strings. The template itself reads `n m`, followed by `m` equal-length range constraints `l1 r1 l2 r2` (1-based inclusive endpoints), and prints the number of position classes.

```text
Input:
6 1
1 4 3 6

Output:
2
```

For a constraint `(i, j, len)` from an LCP problem, call `merge_ranges(i - 1, j - 1, len)`. After all constraints, call `propagate()` once. Then `component_count()` gives the number of independent positions; use that count in the problem's answer formula (for string counting, `sigma^component_count() mod MOD`).

#raw(read("code.cpp"), lang: "cpp", block: true)
