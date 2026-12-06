== Meet in the Middle

=== What it is

When `n` is around 40, enumerating all $2^n$ subsets is too slow. Split the items into two halves, enumerate each half's summaries (about $2^(n/2)$ per half), then join the lists with sorting, binary search, a hash table, trie, or SOS DP.

=== When to use it

- The choices are subsets and the objective can be summarized separately for each half.
- The two half-results can be joined efficiently. For subset sum, pair a left sum `s` with the largest right sum at most `limit - s`.
- For exactly `k` selected items, bucket each half by subset size and join bucket `c` with bucket `k-c`.

It is often useful for subset sum, cardinality-constrained selection, and counting pairs of subset properties. It does not help if combining the two halves still requires checking every cross pair.

=== Complexity

For $n$ values, time and memory are typically $O(2^(n/2))$ for enumeration, with an extra $O(n 2^(n/2))$ for sorting and joining by binary search. For $n=40$, each half has about one million subsets.

=== Example: largest subset sum within a limit

#raw(read("code.cpp"), lang: "cpp", block: true)
