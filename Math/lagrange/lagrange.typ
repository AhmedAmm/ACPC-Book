== Lagrange Interpolation

*Goal:* a polynomial $f$ of degree $< n$ is known from $n$ values; compute $f(x)$ at any $x$ (even $x approx 10^18$) modulo a prime.

#table(
  columns: (auto, auto, auto, auto),
  align: (left, left, left, left),
  [*Tool*], [*Points*], [*Time*], [*Use when*],
  [`lagrange(y, x)` (`lagrange_fast.cpp`)], [$0, 1, dots, n-1$], [$O(n)$], [you choose the sample points (almost always)],
  [`lagrange(xs, ys, x)` (`lagrange_general.cpp`)], [any distinct $x_i$], [$O(n^2 + n log m)$], [points are given by the problem, $n <= ~5000$],
)

Both need a prime modulus `MOD` $> n$ and the helper `power(b, e)` (modular exponentiation). `lagrange_general.cpp` already contains `MOD`, `power` and the includes.

=== 1. Formula

The unique polynomial of degree $< n$ through $(x_i, y_i)$ is
$ f(x) = sum_(i=0)^(n-1) y_i product_(j != i) (x - x_j) / (x_i - x_j) $
Each term is $y_i$ at $x = x_i$ and $0$ at the other points. The general code computes numerator `num` and denominator `den` by two nested loops, then divides with one `power(den, MOD-2)` per $i$: $O(n^2)$.

=== 2. Consecutive points in $O(n)$

For $x_i = i$ the denominator has a closed form:
$ product_(j != i) (i - j) = i! dot (-1)^(n-1-i) (n-1-i)! $
and the numerator is a product of all factors except one, so use prefix and suffix products:
$ f(x) = sum_(i=0)^(n-1) y_i dot "pre"_i dot "suf"_(i+1) dot (-1)^(n-1-i) / (i! (n-1-i)!) $
$ "pre"_i = product_(j < i) (x - j), quad "suf"_i = product_(j >= i) (x - j) $

Variables in `lagrange_fast.cpp`:
- `pre[i+1] = pre[i] * (x - i)` and `suf[i] = suf[i+1] * (x - i)`, each factor taken $mod$ `MOD` and made nonnegative.
- `fact[i]` $= i!$, `ifact[i]` $= 1 \/ i!$ (one `power` call, then a downward loop).
- The sign $(-1)^(n-1-i)$ is applied as `term = MOD - term`.
- Shortcut: if $0 <= x < n$, return `y[x]`.

=== 3. Why prefix/suffix and not a division

Dividing the full product $product_j (x - j)$ by $(x - i)$ breaks when $x equiv i mod("MOD")$ (a zero factor). `pre[i] * suf[i+1]` never divides, so it stays correct for $x = "MOD"$, $"MOD" + 1$, negative $x$, and so on. This is tested.

=== 4. Applications

- *Sum of powers* $sum_(i=1)^n i^k$ with $n$ huge: the sum is a polynomial of degree $k + 1$, so take $y_i = sum_(j <= i) j^k$ for $i = 0..k+1$ (see the Bernoulli entry).
- *Prefix sums of a polynomial:* if $f$ has degree $d$, $F(n) = sum_(i <= n) f(i)$ has degree $d + 1$: sample $d + 2$ prefix values.
- *Counting with a huge parameter:* if the answer is a polynomial in $n$ of degree $<= d$ (paths, sequences, colorings, DP over a length), brute force $n = 0..d$ and extrapolate.
- *Known samples, many queries:* `y` once, each query $O(n)$.
- *DP over $x$ with polynomial dependence:* the DP value after $t$ steps is a polynomial in a parameter: compute for $d + 1$ parameters, interpolate.
- Given points of a degree $< n$ polynomial, evaluate in the middle of a larger formula (generating functions with polynomial coefficients).

=== 5. Hard parts / tricks

- *Degree bound:* $n$ points determine degree $<= n - 1$. Too few points gives a wrong answer, with no warning. One extra point is harmless.
- Find the degree first: the answer for "sum of a polynomial of degree $d$" has degree $d + 1$, a sum of sums $d + 2$, and so on.
- Modulus must be prime and larger than $n$ (factorial inverses). Points must be *distinct mod* `MOD`.
- `x` can be any `ll`: the code reduces $x - i$ itself. Do not reduce $x$ before the `x < n` test.
- Many queries with the same `y`: `fact`/`ifact` are rebuilt on every call ($O(n)$ extra). Move them out of the function.
- General points, many queries: precompute the weights $w_i = 1 \/ product_(j != i)(x_i - x_j)$ once ($O(n^2)$), then each query is $O(n)$ with prefix/suffix products.
- Working mod a composite or without a field: use the Newton form or exact fractions, not this.
- The code returns `y[x]` directly when $x in [0, n)$, so extra samples never matter there.
- Both codes were checked against Horner evaluation on random polynomials, including $x = "MOD"$, $x = "MOD" + 1$, negative $x$ and $x = 10^18$.

=== 6. Problems (by statement)

+ Given $n <= 10^18$ and $k <= 10^6$, print $sum_(i=1)^n i^k mod 998244353$.\
  _Solution:_ $S_k$ has degree $k + 1$. `y[i]` $= sum_(j <= i) j^k$ for $i = 0..k+1$ ($i^k$ by linear sieve), then `lagrange(y, n)`. $O(k)$.
+ Given $f(0), dots, f(d)$ of a polynomial with $d <= 10^6$ and at most $10$ queries $x <= 10^18$, print $f(x)$ for each.\
  _Solution:_ `lagrange(y, x)` per query, $O(d)$ each. Move `fact/ifact` out of the function so they are built once.
+ Count the sequences (or grid fillings) of length $n <= 10^18$ whose count is known to be a polynomial in $n$ of degree $<= 20$.\
  _Solution:_ brute force $n = 0..21$ ($22$ points, one spare), then `lagrange(y, n)`.
+ Given $n <= 2000$ pairs $(x_i, y_i)$ of a polynomial of degree $< n$ and a point $x$, print the value at $x$.\
  _Solution:_ `lagrange(xs, ys, x)`, $O(n^2)$: about $4 dot 10^6$ steps plus $2000$ inverses.
+ Given a polynomial $f$ of degree $<= 100$ as a black box and $n <= 10^18$, print $sum_(i=0)^n f(i)$.\
  _Solution:_ the sum has degree $<= 101$. `y[i]` $= sum_(t <= i) f(t)$ for $i = 0..101$ ($102$ points), then `lagrange(y, n)`.

=== 7. Code

==== Consecutive points, $O(n)$
#raw(read("code1.cpp"), lang: "cpp", block: true)

==== General points, $O(n^2)$
#raw(read("code.cpp"), lang: "cpp", block: true)