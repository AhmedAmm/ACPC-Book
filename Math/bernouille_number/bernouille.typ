== Bernoulli Numbers & Faulhaber (sum of powers)

*Goal:* compute $S_p (n) = 1^p + 2^p + dots + n^p mod m$.
Three tools, pick by constraints:

#table(
  columns: (auto, auto, auto, auto),
  align: (left, left, left, left),
  [*Method*], [*Time*], [*Modulus*], [*Limits*],
  [Lagrange (`power_sum_lagrange.cpp`)], [$O(p)$], [prime $> p+2$], [$n$ up to $10^18$, $p$ up to $~10^7$],
  [Faulhaber + NTT (`faulhaber_ntt.cpp`)], [$O(p log p)$], [$998244353$ only], [$p$ up to $~10^6$, gives all coefficients],
  [Faulhaber + FFT (`faulhaber_fft.cpp`)], [$O(p log p)$], [any (e.g. $10^9+7$)], [$p$ up to $~2 dot 10^5$, slower constant],
)

=== 1. The formula

$S_p (n)$ is a polynomial in $n$ of degree $p+1$ (no constant term). With Bernoulli numbers $B_j$ (convention $B_1 = +1/2$):

$ S_p (n) = 1/(p+1) sum_(j=0)^(p) binom(p+1, j) B_j n^(p+1-j) $

Bernoulli numbers come from the exponential generating function

$ sum_(j >= 0) B_j x^j / j! = x / (1 - e^(-x)) = 1 / ( (1 - e^(-x)) / x ) $

- $B_0 = 1, B_1 = 1/2, B_2 = 1/6, B_3 = 0, B_4 = -1/30, dots$ ; all odd $B_j = 0$ for $j >= 3$.
- Denominator: $(1 - e^(-x))/x = sum_i (-1)^i x^i / (i+1)!$ — this is `D[i]` in the code. So $B_j / j! = [x^j] D^(-1)$, one *polynomial inverse* (Newton: $B <- B (2 - A B)$).

=== 2. Where the code's formula comes from

$ sum_(i=1)^n e^(i x) = (e^(n x) - 1) / (1 - e^(-x)) , quad S_p (n) = p! [x^p] sum_(i=1)^n e^(i x) $

$ => S_p (n) = p! dot [x^(p+1)] med (e^(n x) - 1) / ( (1 - e^(-x)) / x ) = p! sum_(j=1)^(p+1) n^j / j! dot I_(p+1-j) $

where $I = D^(-1)$ (the series of the code variable `I`). Variables: `f[i]` $= i!$, `g[i]` $= 1/i!$, `np` $= n^j$, `nn` $= n mod m$.

*Computing $B_j$ explicitly:* $B_j = j! dot I_j$. Useful when you need the polynomial coefficients (see applications).

=== 3. Lagrange alternative (no polynomials, any prime)

$S_p$ has degree $p+1$, so $p+2$ points $S_p (0), dots, S_p (p+1)$ determine it. For $n >= p+2$:

$ S_p (n) = sum_(i=0)^(p+1) y_i dot (product_(j != i) (n - j)) / (product_(j != i) (i - j)) = sum_i y_i dot "pre"_i "suf"_(i+1) dot (-1)^(p+1-i) / (i! (p+1-i)!) $

- `y[i]` $= S_p (i)$: prefix sums of $i^p$; $i^p$ is *multiplicative* in $i$, so a linear sieve needs only $pi(p)$ calls of `pw` $=> O(p)$ total.
- `pre/suf` = prefix/suffix products of $(n - i)$: no division, so it is still correct when $n >= m$ and some $n - i equiv 0$.
- `g[i]` $= 1/i!$, only one modular inverse overall.
- Special case $p = 0$: $0^0$ is taken as 1 only at index 0, then fixed by hand (`y[0]=0,y[1]=1`).

=== 4. Which one to use

+ Single query, $n$ huge, $p$ up to $10^6$ or $10^7$: *Lagrange* (simplest, fastest, little memory).
+ Modulus $998244353$ and you need the polynomial in $n$ (many different $n$, same $p$): *NTT version*, then Horner / evaluate per query in $O(p)$.
+ Modulus $10^9+7$ and you need $B_j$ or the coefficients: *FFT version* (arbitrary-mod multiply, split in 15 bits; 2 forward + 2 inverse FFTs per product).
+ Need $S_p$ for *all* $p <= K$ at the same $n$: $sum_p S_p (n) x^p / p! = (e^((n+1) x) - e^x)/(e^x - 1)$ — one series division, $O(K log K)$.

=== 5. Applications

- Direct: $sum i^p$ with $n$ up to $10^18$.
- Sum of any polynomial: $sum_(i=1)^n f(i) = sum_j c_j S_j (n)$ for $f = sum c_j i^j$; also $sum_(i=l)^r = S(r) - S(l-1)$.
- Sum over $i$ of $binom(i, k)$ or falling factorials: hockey stick, $binom(n+1, k+1)$, no Bernoulli needed.
- Counting problems where the answer is "polynomial in $n$ of degree $d$": compute $d+2$ small values by brute force, then *Lagrange* extrapolate (same code, `y[]` replaced by your values).
- Sum of $i^p r^i$ (geometric-weighted): polynomial $times$ $r^n$, use the same "degree-$p$ polynomial $+ c$" Lagrange idea with $p+1$ points; this is not covered by Bernoulli.

=== 6. Hard parts / tricks

- Require $p + 2 < m$ (factorial inverses must exist). Fine for $p <= 10^7$ with $m approx 10^9$.
- `n % mod` is taken before powers, but in Lagrange keep $(n - i) mod m$ per factor, not $n mod m$ then subtract.
- NTT code is hard-wired to $998244353$ with generator $3$; for another modulus use the FFT file.
- FFT file: needs `typedef long long ll`, `<bits/stdc++.h>`; precision is safe for sizes up to $~2^20$ thanks to the exact root table.
- Check: $S_1 (n) = n(n+1)/2$, $S_2 (n) = n(n+1)(2n+1)/6$, $S_3 (n) = S_1 (n)^2$.

=== 7. Problems (by statement) and solutions

+ Given $n <= 10^18$ and $k <= 10^6$, print $sum_(i=1)^n i^k mod 10^9+7$.\
  _Solution:_ `power_sum_lagrange.cpp`. $S_k$ has degree $k+1$, so build $S_k(0..k+1)$ from $i^k$ (linear sieve, $O(k)$) and extrapolate to $n$ with prefix/suffix products. Total $O(k)$.
+ Given $n$ and a polynomial $f = sum_(p=0)^d c_p i^p$ with $d <= 10^5$, print $sum_(i=1)^n f(i) mod 998244353$.\
  _Solution:_ the answer is $sum_p c_p S_p (n)$, so all $S_p (n)$, $p <= d$, are needed. With $I = D^(-1)$ as in section 2 and $E(x) = sum_(j >= 1) n^j x^(j-1) \/ j!$:
  $ S_p (n) = p! dot [x^p] (E dot I) $
  One polynomial inverse and one product (NTT), $O(d log d)$; then $sum_p c_p S_p (n)$.
+ Given $k <= 10^6$ and $q$ queries $n_1, dots, n_q$, print $sum_(i=1)^(n_t) i^k$ for each query.\
  _Solution:_ build the polynomial once: coefficient of $n^j$ is $k! dot g_j dot I_(k+1-j)$ (the terms of the `faulhaber` loop). Each query is a Horner evaluation, $O(k)$. Total $O(k log k + q k)$.
+ Count sequences or grid fillings whose number is a polynomial in $n$ of small degree $d$, with $n$ huge.\
  _Solution:_ brute force the answer for $n = 0..d$ (one extra point is safe), then extrapolate with Lagrange (see the Lagrange entry).

=== 8. Code

==== Lagrange, $O(p)$, any prime
#raw(read("code2.cpp"), lang: "cpp", block: true)

==== Faulhaber with NTT, mod 998244353
#raw(read("code.cpp"), lang: "cpp", block: true)

==== Faulhaber with FFT, arbitrary modulus
#raw(read("code1.cpp"), lang: "cpp", block: true)