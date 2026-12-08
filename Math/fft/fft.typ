== FFT & Convolution

*Goal:* multiply two polynomials (or convolve two arrays) in $O(n log n)$:
$ c_k = sum_(i + j = k) a_i b_j $

#table(
  columns: (auto, auto, auto, auto),
  align: (left, left, left, left),
  [*Tool*], [*Does*], [*Time*], [*Use when*],
  [`multiply` (`fft_base.cpp`)], [exact integer product], [$O(n log n)$], [results $< 10^14$ or so, small sizes],
  [`multiplyMod` (`fft_mod_expo.cpp`)], [product mod any $M <= 10^9+7$], [$4$ FFTs, $O(n log n)$], [mod is not $998244353$],
  [`expo_pow` (`fft_mod_expo.cpp`)], [$"base"^n$ truncated to degree $c$], [$O(c log c log n)$], [huge $n$, small $c$],
)

(For mod $998244353$ prefer NTT, it is exact and faster. For string matching with FFT see the string entry.)

=== 1. Idea

Evaluate both polynomials at the $n$ complex roots of unity $omega^k$, $omega = e^(-2 pi i \/ n)$, multiply point by point, interpolate back:

$ hat(a)_k = sum_(j=0)^(n-1) a_j omega^(j k), quad hat(c)_k = hat(a)_k dot hat(b)_k, quad c_j = 1/n sum_k hat(c)_k omega^(-j k) $

Splitting even/odd indices gives $T(n) = 2 T(n\/2) + O(n)$. Iteratively: bit-reverse the array, then merge blocks of size $2, 4, 8, dots$ with butterflies.

=== 2. How `fft_base.cpp` works

- `n = p.size()` must be a power of two; `multiply` pads to `sz` $>= n + m - 1$.
- Bit reversal: `i` runs over the reversed index of `j`, `swap(p[i], p[j])` if `j < i`.
- Layer `l` (half-size), block size `m = 2l`: `wn` $= e^(\mp 2 pi i \/ m)$ (minus sign forward, plus for `inv`), `w` is the current root, advanced by `w = w * wn`.
- Butterfly: `t = w * p[j+l]`, then `p[j+l] = p[j] - t`, `p[j] = p[j] + t`.
- Inverse: same with the opposite sign, then divide every entry by `n`.
- `multiply` rounds `z[i].a`, trims trailing zeros (an all-zero product becomes size $1$).
- Variables: `base` is a complex number (`a` real, `b` imaginary).

=== 3. Precision rule

Every coefficient of the result is at most $min(n, m) dot max(a) dot max(b)$. Keep it below about $10^14$ in `fft_base.cpp`.
`w = w * wn` accumulates error, so for sizes above about $2^18$ use the second FFT, which builds an exact root table in `long double`.
If values are bigger (for example mod $10^9+7$), split them as in section 4.

=== 4. Arbitrary modulus (`multiplyMod`)

Let `cut` $= floor(sqrt(M))$ and write $a = "hi" dot "cut" + "lo"$, with both parts $< "cut" approx 31623$. Then

$ a b = "hi"_a "hi"_b dot "cut"^2 + ("hi"_a "lo"_b + "lo"_a "hi"_b) dot "cut" + "lo"_a "lo"_b $

Each partial convolution has size $n dot "cut"^2 approx n dot 10^9$, so doubles are enough.

*Trick (4 FFTs instead of 6 or 8):* pack hi and lo into one complex array `L[i] = C(hi, lo)`.
From `L` and its conjugate at the mirrored index $j = -i mod n$:
$ "FFT"("hi")_i = (L_i + overline(L_j)) / 2, quad "FFT"("lo")_i = (L_i - overline(L_j)) / (2 i) $
Multiplying by `R` (the same packing of $b$) puts the four products into real/imaginary parts:

#table(
  columns: (auto, auto, auto),
  align: (left, left, left),
  [*Array*], [*Real part*], [*Imaginary part*],
  [`outl`], [$"hi"_a "hi"_b$ (`av`)], [$"hi"_a "lo"_b$],
  [`outs`], [$"lo"_a "hi"_b$], [$"lo"_a "lo"_b$ (`cv`)],
)

So `bv` $=$ `imag(outl) + real(outs)`. The results are stored at index $-i mod n$, so the next `fft` acts as the inverse FFT (this is why this FFT has no `inv` flag). The factor $1 \/ (2n)$ is applied up front.
Finally `res = (av * cut + bv) * cut + cv mod M`.

Requirements: inputs in $[0, M)$, and `MOD`, `ll` defined in the template. The size used is the smallest power of two strictly larger than the result size.
Precision: fine for $n log_2 n dot M < 8 dot 10^14$ and in practice much further (about $n <= 2^20$ for $M approx 10^9$).

=== 5. Polynomial power (`expo_pow`)

Binary exponentiation on polynomials: `res *= base` when the bit is set, `base *= base` always, both truncated to degree $c$ (we only need the first $c+1$ coefficients).
Cost: $O(c log c)$ per multiplication, $2 log_2 n$ multiplications.

Example: $(x^0 + x^1 + dots + x^k)^n$, coefficient of $x^s$ $=$ number of ways to roll $n$ dice with faces $0..k$ and sum $s$.
For small base degree $d$ and huge $n$ with `base[0]` $!= 0$ there is also an $O(c d)$ recurrence: $Q = P^n$ satisfies $P Q' = n P' Q$, which gives each coefficient of $Q$ from the previous $d$ ones. And $exp(n ln P)$ gives $O(c log c)$ for any $P$ with $P_0 = 1$.

=== 6. Applications

- Polynomial product, big integer product (digits are the coefficients, then carry).
- *Counting pairs by sum:* `f[v]` $=$ frequency of value $v$, then $(f * f)[s]$ counts ordered pairs with $a_i + a_j = s$. Subtract the $i = j$ pairs ($f[s\/2]$ if $s$ even) and divide by $2$ for unordered pairs.
- *Counting pairs by difference:* reverse one array, `g[x] = f[MAX - x]`, then $(f * g)[max + d]$ counts pairs with $a_i - a_j = d$.
- *Correlation / matching of shifts:* $sum_i a_i b_(i + s)$ for all $s$ is a convolution with reversed $b$.
- *Cyclic convolution:* compute the linear result, then fold `r[i % n] += r[i]`.
- *Distances in a tree:* number of pairs at each distance via centroid decomposition, merge depth-count arrays with FFT.
- *Generating functions:* number of ways to pick items / dice sums / bounded knapsack with counts.
- *Product of many polynomials:* merge the two smallest each time (or divide and conquer): $O(N log^2 N)$ where $N$ is the total degree.

=== 7. Hard parts / tricks

- Size must be a power of two $>= n + m - 1$; forgetting the $-1$ or using $n + m$ both work but waste time.
- Negative values: shift by an offset before indexing, shift back after.
- Exact FFT result is rounded with `round` (or `+ .5` for nonnegative values); never truncate.
- If one of the arrays is reused many times, keep its FFT and only transform the other.
- Values stay small by construction in counting problems (frequencies), so plain `multiply` is enough there.
- Use `vector<int>&` (non-const) in `multiply`: you cannot pass temporaries to it.
- `multiplyMod` assumes the inputs are already reduced; in `expo_pow` the code reduces with `x %= MOD` after truncation.
- Check small cases: $(1 + x)^2 = 1 + 2x + x^2$, and $(1 + x + x^2)^2 = 1 + 2x + 3x^2 + 2x^3 + x^4$.

=== 8. Problems (by statement) and solutions

+ Given two polynomials of degree up to $2 dot 10^5$ with coefficients mod $10^9+7$, print their product.\
  _Solution:_ `multiplyMod` (hi/lo split), size $2^19$. $O(n log n)$.
+ Given an array of positive values up to $10^5$, count triples $(i, j, k)$ with $i != j$ and $a_i + a_j = a_k$.\
  _Solution:_ `f[v]` $=$ frequency of $v$. $g = f * f$ counts ordered pairs, including $i = j$: subtract `f[v]` from `g[2v]`. Answer $= sum_s g[s] dot f[s]$. Counts are at most $n^2$, so the plain `multiply` is exact. (Positive values give $k != i, j$ for free.)
+ Given two arrays of length $n$, for every cyclic shift $s$ of the second one print $sum_i a_i b_((i+s) mod n)$.\
  _Solution:_ double $b$ ($b' = b b$), reverse $a$ to $a'$, convolve. $c_s = (a' * b')[n - 1 + s]$ for $s = 0..n-1$. If the answers are mod a prime use `multiplyMod`, else `multiply`.
+ Given a tree with $10^5$ vertices, for every $d$ print the number of pairs of vertices at distance exactly $d$.\
  _Solution:_ centroid decomposition. At centroid $c$ let `all[d]` be the number of vertices at depth $d$ (including $c$ at depth $0$) and `ch[d]` the same inside one child subtree. Pairs through $c$: $((("all" * "all")[d]) - sum_"child" ("ch" * "ch")[d]) \/ 2$. Each level costs $O(n log n)$, total $O(n log^2 n)$.
+ Given two numbers with $10^6$ digits each, print their product.\
  _Solution:_ groups of $3$ digits are coefficients (base $1000$, size $2^20$), plain `multiply`, then carry from the lowest group: `c[i+1] += c[i] / 1000`, `c[i] %= 1000`. Values stay below $3.4 dot 10^11$, exact.
+ Given a set of allowed digits and $n <= 10^18$, for every sum $s <= c$ count sequences of length $n$ with digit sum $s$.\
  _Solution:_ `base[d] = 1` for allowed $d$, answer $= "base"^n$ truncated to degree $c$: `expo_pow`. $O(c log c log n)$.

=== 9. Code

==== Plain FFT, exact integer product
#raw(read("code.cpp"), lang: "cpp", block: true)

==== FFT mod any $M$, and polynomial power
#raw(read("code1.cpp"), lang: "cpp", block: true)