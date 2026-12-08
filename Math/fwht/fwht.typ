== Walsh–Hadamard Transform (XOR / OR / AND convolution)

*Goal:* for arrays of size $n = 2^k$ indexed by bitmasks, compute in $O(n log n) = O(2^k k)$
$ c_m = sum_(i "op" j = m) a_i b_j, quad "op" in {xor, or, and} $

#table(
  columns: (auto, auto, auto, auto),
  align: (left, left, left, left),
  [*Op*], [*Function*], [*Transform $T(a)[m]$*], [*Also known as*],
  [XOR], [`fwht_xor`], [$sum_x (-1)^("pop"(x and m)) a_x$], [Walsh–Hadamard],
  [OR], [`fwht_or`], [$sum_(x subset.eq m) a_x$], [subset sums, zeta / Möbius, SOS DP],
  [AND], [`fwht_and`], [$sum_(x supset.eq m) a_x$], [superset sums],
)

The same pattern in all three: transform both arrays, multiply pointwise, transform back. `convolve(a, b, 'x' / 'o' / 'a')` does exactly that. No roots of unity and no precision issue: everything is integers mod `MOD`.

=== 1. Why pointwise product works

- *XOR:* $(-1)^("pop"((x xor z) and m)) = (-1)^("pop"(x and m)) dot (-1)^("pop"(z and m))$, so $T(c) = T(a) dot T(b)$.
- *OR:* $x subset.eq m$ and $z subset.eq m$ $<=>$ $(x or z) subset.eq m$, so the subset sum of $c$ at $m$ is the product of the subset sums.
- *AND:* $x supset.eq m$ and $z supset.eq m$ $<=>$ $(x and z) supset.eq m$. Same with supersets.

=== 2. How the code works

One loop for all three: `len` $= 1, 2, 4, dots$ is the half-size of the block, `i` the block start, `j` runs over the lower half, and `a[j]`, `a[j + len]` are the two entries that differ in bit `len`. Each layer handles one bit. These are the Kronecker powers of $2 times 2$ matrices:

#table(
  columns: (auto, auto, auto, auto),
  align: (left, left, left, left),
  [*Op*], [*Forward on $(u, v)$*], [*Inverse*], [*Code*],
  [XOR], [$(u + v, u - v)$], [same, then $dot 1\/n$], [`a[j] = u + v`, `a[j+len] = u - v`],
  [OR], [$(u, u + v)$], [$(u, v - u)$], [`a[j+len] += a[j]`],
  [AND], [$(u + v, v)$], [$(u - v, v)$], [`a[j] += a[j+len]`],
)

For XOR the inverse is the forward transform followed by multiplication with $n^(-1)$ (`invn` $= n^("MOD"-2)$). OR and AND have no scaling.

=== 3. k-fold XOR convolution

`xor_power(a, k)`: transform, raise every entry to the power $k$, transform back. Cost $O(n (k_"bits" + log k))$, no repeated convolutions. $k = 0$ gives $[1, 0, 0, dots]$.
The same idea gives products of many arrays: transform each, multiply entries, one inverse transform.

=== 4. Applications

- *XOR convolution:* number of pairs with $a_i xor a_j = m$; sequences of $k$ picks from a set with total XOR $m$.
- *OR convolution:* pairs with $a_i or a_j = m$.
- *AND convolution:* pairs with $a_i and a_j = m$ (in particular $m = 0$).
- *Subset / superset sums (SOS DP):* `fwht_or(a, false)` and `fwht_and(a, false)` are the sum over all submasks and supermasks. The `true` versions are the Möbius inverses.
- *Exact counts from counts of "contained in":* count with "$subset.eq$" (easy, often $2^"cnt"$), then apply the inverse transform to get "exactly".

=== 5. Hard parts / tricks

- The size must be a power of two: pad with zeros up to $2^k$, where $k$ is the number of bits of the largest value. Both arrays must have the same size.
- $n$ must be invertible mod `MOD`: any odd modulus works (change `MOD` freely, no NTT-friendly prime needed). An even modulus does not.
- Without a modulus (exact counts): drop the `%`. The XOR forward transform grows by up to $n$ per layer, so use `__int128` or keep the exact values below $2^63$, and divide by $n$ at the end (the division is exact).
- The `%` in each butterfly is slow: replace it by conditional subtraction (`x >= MOD ? x - MOD : x`).
- XOR: only the entries at $m$ with $m < 2^k$ are used, and results never leave $[0, 2^k)$ (no length growth, unlike FFT).
- *Subset convolution* ($c_m = sum_(s subset.eq m) a_s b_(m xor s)$, i.e. OR with disjointness) is not the OR convolution: it needs ranked zeta transforms by popcount, $O(2^k k^2)$. Not in this code.
- All of the above were checked against the naive $O(n^2)$ definition on random arrays, including `xor_power` and the two counting solutions of problems 4 and 5 below.

=== 6. Problems (by statement) and solutions

+ Given $n <= 2 dot 10^5$ numbers below $2^17$, for each $m$ print the number of pairs $i < j$ with $a_i xor a_j = m$, mod $998244353$.\
  _Solution:_ `f[v]` $=$ frequency of $v$ (size $2^17$), $c = $ `convolve(f, f, 'x')` counts ordered pairs including $i = j$. Subtract $n$ from $c[0]$ (the pairs $i = j$), divide every entry by $2$ (multiply by $(m+1)\/2$).
+ Given a set $S$ of values below $2^16$ and $k <= 10^18$, for each $x$ count the sequences of length $k$ of elements of $S$ with XOR $x$.\
  _Solution:_ `a[s] = 1` for $s in S$, answer `xor_power(a, k)`. $O(2^16 dot 16 + 2^16 log k)$.
+ Given $n$ numbers below $2^20$, for each mask $m$ count the ordered pairs $(i, j)$ (including $i = j$) with $a_i or a_j = m$.\
  _Solution:_ frequency array $g$, `fwht_or(g, false)` gives `cnt[m]` $=$ number of values that are submasks of $m$. Pairs with both inside $m$: `cnt[m]^2`. `fwht_or(·, true)` turns "inside $m$" into "exactly $m$". (Same as `convolve(g, g, 'o')`.)
+ Given $n$ numbers below $2^20$, count ordered pairs $(i, j)$ with $a_i and a_j = 0$.\
  _Solution:_ `convolve(g, g, 'a')[0]`. (Equivalently: $sum_i$ number of $j$ with $a_j subset.eq (overline(a_i))$ via `fwht_or`.)
+ Given $n <= 10^5$ numbers below $2^17$, for each $x$ count the non-empty subsets whose AND is exactly $x$, mod $998244353$.\
  _Solution:_ `g[v]` $=$ frequency, `fwht_and(g, false)` gives `cnt[x]` $=$ number of values that are supermasks of $x$. Subsets whose AND contains $x$: $2^("cnt"[x]) - 1$. Apply `fwht_and(·, true)` to get "exactly $x$". (The same with OR and subsets.)
+ Given $f[m]$ for all $m < 2^20$, print for each $m$ the sum of $f$ over all submasks of $m$.\
  _Solution:_ `fwht_or(f, false)`, $O(2^20 dot 20)$. For supermasks use `fwht_and`.

=== 7. Code
#raw(read("code.cpp"), lang: "cpp", block: true)