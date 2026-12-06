== Longest Common Subsequence

=== What it is

Given strings `a` and `b`, find the longest sequence of characters that appears in both in the same order; characters need not be adjacent. This differs from the longest common *substring*, which is contiguous and is covered by the suffix automaton section.

=== When to use it

- Compare two sequences when insertions/deletions are allowed but order is preserved.
- Find one common sequence, not just its length, with the full DP table.
- Use the bit-parallel version when one string fits in memory as a bitset and only the LCS length is needed. It processes one character of the other string at a time in machine-word parallel operations.

=== Complexity

The standard DP takes $O(n m)$ time and $O(n m)$ memory for reconstruction, or $O(min(n,m))$ memory for length only. The bitset method takes $O(m ceil(n / 64))$ 64-bit operations and $O(256 ceil(n / 64))$ memory for byte strings.

=== Template and bit-parallel version

#raw(read("code.cpp"), lang: "cpp", block: true)
