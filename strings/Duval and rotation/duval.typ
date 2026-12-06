== Duval and Minimum Cyclic Rotation

=== Lyndon factorization (Duval)

Duval's algorithm factors a string into a unique sequence of Lyndon words in non-increasing lexicographic order. It runs in $O(n)$ time and constant extra space besides the output.

*Use it for:* factorization and periodic-string tasks, and as a compact way to find the lexicographically minimum cyclic rotation. This is more specialized than KMP or suffix arrays, but the implementation is short.

=== Minimum cyclic rotation

Given a string, find the smallest lexicographic rotation. Booth's algorithm compares candidate starts in the doubled string and discards starts that cannot be minimal. It takes $O(n)$ time and $O(n)$ extra memory in this implementation. Equal rotations are allowed; the returned index is one valid start.

For an empty input, `min_rotation_index` returns `0` as a sentinel; for nonempty input it returns an index in `[0,n)`.

=== Code and examples

#raw(read("code.cpp"), lang: "cpp", block: true)
