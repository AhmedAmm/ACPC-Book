== SOS DP (Subset / Superset Transforms)

=== What it is

*Problem:* compute a value for every bitmask using values from all of its submasks or all of its supermasks. A direct scan over all pairs of masks can take $O(4^n)$ time.

*Idea:* process one bit at a time and propagate values between masks that differ only in that bit. This computes all subset or superset aggregates in $O(n 2^n)$ time and $O(1)$ extra space beyond the array.

=== Transforms

- *Subset sum:* after the forward transform, `dp[mask]` contains the sum of `a[sub]` over every `sub` contained in `mask`.
- *Superset sum:* after the reverse transform, `dp[mask]` contains the sum of `a[sup]` over every `sup` containing `mask`.
- The same loops work with another associative aggregate such as `min`, `max`, or bitwise OR. For sums, the transform can be inverted by subtracting instead of adding (Möbius inversion).

=== When to use it

- Count or sum input masks contained in each mask, or containing each mask.
- Find the best submask for every mask, then query the complement to find a best disjoint partner.
- Speed up subset-based counting and optimization when the answer depends on all masks, rather than enumerating every submask separately in $O(3^n)$.

=== Complexity and notes

- Time: $O(n 2^n)$; the array uses $O(2^n)$ memory.
- The number of masks is `1 << n`; keep `n` small enough for the chosen integer type and available memory.
- A sum transform counts each submask once. For counts or sums modulo `MOD`, take the modulus after each update.
- The reverse loop must start at `(1 << n) - 1`; starting at `1 << n` accesses one element past the array.

=== Template (sum over submasks and supermasks)

#raw(read("code.cpp"), lang: "cpp", block: true)

=== Example: maximum value among submasks

#raw(read("code1.cpp"), lang: "cpp", block: true)
