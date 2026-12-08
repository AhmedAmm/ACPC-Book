== NTT & Exact Modular Convolution

*Goal:* multiply two polynomials mod a prime (or mod $10^9+7$) with no precision problems, or as fast as possible.
$ c_k = sum_(i + j = k) a_i b_j mod m $

#table(
  columns: (auto, auto, auto, auto),
  align: (left, left, left, left),
  [*Tool*], [*Modulus*], [*Cost*], [*Use when*],
  [`multiply` (`ntt_998.cpp`)], [$998244353$ only], [$3$ NTTs], [the problem asks for this prime (default choice)],
  [`multiply` (`fft_mod_fast.cpp`)], [any $m < 2^30$], [$4$ FFTs ($3$ if squaring)], [mod $10^9+7$, fastest, $n <= ~10^6$],
  [`multiply_mod1e9p7` (`ntt_3primes.cpp`)], [any $M$ with $n M^2 < m_1 m_2 m_3$], [$9$ NTTs + Garner], [exactness matters, $n$ up to $1.6 dot 10^7$],
)

(Older template: `multiplyMod` in the FFT entry does the same split trick with `std::complex`.)

=== 1. NTT idea

The FFT works in any field that has a primitive $n$-th root of unity $omega$. In $bb(Z)_p$ with $n | p - 1$:
$ omega = g^((p-1)\/n), quad hat(a)_k = sum_j a_j omega^(j k) mod p $
All numbers stay integers, so the result is exact. Inverse: use $omega^(-1)$ (or reverse `a[1..n)`), then multiply by $n^(-1)$.

#table(
  columns: (auto, auto, auto, auto),
  align: (left, left, left, left),
  [*Prime*], [*Form*], [*Root*], [*Max size*],
  [$998244353$], [$119 dot 2^23 + 1$], [$3$], [$2^23$],
  [$167772161$], [$5 dot 2^25 + 1$], [$3$], [$2^25$],
  [$469762049$], [$7 dot 2^26 + 1$], [$3$], [$2^26$],
  [$1224736769$], [$73 dot 2^24 + 1$], [$3$], [$2^24$],
)

=== 2. How `ntt_998.cpp` works

- `precompute(len)`: `lim` $=$ smallest power of two $>=$ `len`; `rev` bit reversal; `g` $= 3^((m-1)\/"lim")$; `wn[i]` $= g^i$; `inv_lim` $= "lim"^(-1)$.
- `ntt(a, typ)`: bit reversal, then for each half-size `i` copy the twiddles of this layer into `w[]` (`w[j] = wn[j * lim/i/2]`), a contiguous array that is cache friendly. Butterfly: `x = a[k+j]`, `y = a[k+j+i] * w[k]`, then $a[k+j] = x + y$, $a[k+j+i] = x - y$ (mod).
- `typ = 1` forward. `typ = 0` inverse: *reverse `a[1..lim)`* (this equals using $omega^(-1)$) and multiply by `inv_lim`.
- `multiply(f, g)`: result size `n = |f| + |g| - 1`, pad both to `lim`, NTT, pointwise product, inverse NTT.

=== 3. Fast FFT mod (`fft_mod_fast.cpp`)

Same split trick as in the FFT entry, written to be fast:
- Split $x = "lo" + "hi" dot 2^15$ and pack $A_i = "lo" + i dot "hi"$. This needs `mod` $< 2^30$, so both halves are $< 2^15$.
- *Shared tables:* `roots[k + j]` $= e^(i pi j \/ k)$ and `rev` are built once (`ensure_base`) and reused by every call. Odd-index roots are computed directly with `cos/sin`, even ones are copied: no error build-up.
- *Unpacking at index $i$ and $j = -i mod "sz"$:*
  $ 2 "FFT"("lo")_i = A_i + overline(A_j), quad 2 "FFT"("hi")_i = (A_i - overline(A_j)) dot (-i) $
  The constants `r2` $= -i$, `r3`, `r4`, `r5` $= i$ fold in the halves and the $1 \/ "sz"$ of the inverse.
- Products, stored at index $j$ (so the next forward `fft` is the inverse):
  `A[j]` $= "LL" + i dot "HH"$, `B[j]` $= "LH" + "HL"$.
- After the 2 "inverse" FFTs: `A.x` $= sum "lo lo"$, `B.x` $=$ cross terms, `A.y` $= sum "hi hi"$.
  Result $= "aa" + ("bb" mod m) dot 2^15 + ("cc" mod m) dot 2^30 mod m$. The shifts must match the 15-bit split.
- `eq = 1` (squaring): $B = A$, saves one FFT.
- `pow(a, p)`: binary exponentiation, full result (no truncation).

=== 4. Three primes + Garner (`ntt_3primes.cpp`)

Compute the convolution modulo $m_1, m_2, m_3$ (all NTT friendly), then rebuild the true integer.
The true coefficient is $< n M^2$ (for $n = 10^6$ and $M = 10^9+7$: about $10^(24)$), and $m_1 m_2 m_3 approx 9.6 dot 10^25$, so it is recovered exactly.

*Garner:* with $x_1 = c_1$:
$ t_2 = (c_2 - x_1) dot m_1^(-1) mod m_2, quad X_(12) = x_1 + t_2 m_1 $
$ t_3 = (c_3 - X_(12)) dot (m_1 m_2)^(-1) mod m_3, quad X = X_(12) + t_3 m_1 m_2 $
and the answer is $X mod M$ (`crt_combine`). `INV_M1_M2` and `INV_M12_M3` are those two inverses, computed once.

`SingleNTT` is a plain NTT for an arbitrary `(mod, root)`: `prepare(n)` builds `rev` and `roots[k]` $= e^k$ with $e$ a primitive $n$-th root, and the assertion `(mod-1) % n == 0` checks the size is supported.
To change $M$: change `M` only, and check $n M^2 < m_1 m_2 m_3$.

=== 5. Which one to use

+ Problem says mod $998244353$: `ntt_998.cpp`.
+ Mod $10^9+7$, $n <= ~10^6$: `fft_mod_fast.cpp` (about $2 times$ faster than three primes).
+ Mod $10^9+7$ and you do not trust doubles, or $n > 10^6$: three primes.
+ Another modulus above $2^30$: three primes (set `M`), not the FFT split.

=== 6. Applications

- Everything in the FFT entry (pair counts by sum or difference, tree distances with centroids, cyclic correlation, products of many polynomials), but counting modulo a prime.
- Building block of polynomial inverse (Newton, $B <- B (2 - A B)$), log, exp, sqrt, power, division, and Faulhaber (see the Bernoulli entry).
- Counting sequences with generating functions: $[x^s] (sum_(d in D) x^d)^n$.
- $P(x)^e$ by binary exponentiation (`pow`), or $O(c log c)$ with $exp(e ln P)$ when $P_0 = 1$.

=== 7. Hard parts / tricks

- `ntt_998.cpp` returns *$n + 1$ entries* (the last one is $0$): `resize` yourself.
- Its arrays have size $N = 2^20$: the result size must be $<= 2^20$. Raise `N` (up to $2^23$ for this prime) for bigger inputs.
- `precompute` is called by every `multiply`; this is $O("lim")$, negligible.
- Inputs must be in $[0, m)$. (`ntt_3primes.cpp` also accepts inputs $< M$ that are not reduced mod each prime, I tested it.)
- `fft_mod_fast.cpp`: `pow` *modifies its argument* (`a` is squared in place) and does one useless last squaring (the size doubles for nothing). Fix: `if(p >>= 1) a = multiply(a, a, 1);`.
- `pow` returns the full polynomial of size $d p + 1$: if only the first $c$ coefficients are needed, truncate after each multiplication (as `expo_pow` in the FFT entry).
- `multiply` takes non-const references: no temporaries.
- Size of the answer: plain NTT results are exact, there is no rounding to check. For doubles, keep $n <= ~10^6$.
- Tests: all three codes were checked against the naive $O(n m)$ product on random inputs.

=== 8. Problems (by statement)

+ Given two polynomials with $2 dot 10^5$ coefficients each, print the product mod $998244353$.\
  _Solution:_ `ntt_998.cpp`, then `resize` the result to $n + m - 1$ (it returns one extra zero).
+ Same, but mod $10^9+7$.\
  _Solution:_ `fft_mod_fast.cpp`, $4$ FFTs of size $2^19$.
+ Given $n$ numbers up to $5 dot 10^5$, for each $s$ print the number of pairs $i < j$ with sum $s$, mod $998244353$.\
  _Solution:_ `f[v]` $=$ frequency, $g = f * f$ (size about $10^6 <= 2^20$). Pairs $i < j$: $(g[s] - [s "even"] dot f[s\/2]) dot 2^(-1)$, with $2^(-1) = (m+1)\/2$.
+ Given $n <= 10^5$ and a set of allowed values (at most $10$ values, all $<= 10$), count sequences of length $n$ with each possible sum $s$, mod $998244353$.\
  _Solution:_ $Q = P^n$ with $P = sum_(d in D) x^d$. If $p_0 != 0$, $P Q' = n P' Q$ gives
  $ q_k = 1 / (k p_0) sum_(j=1)^(min(d, k)) (j (n + 1) - k) p_j q_(k - j), quad q_0 = p_0^n $
  Cost $O(c d)$ with $c <= 10^6$. (If $0$ is not allowed, shift: divide by $x^t$ first.) Without the recurrence: truncated binary exponentiation, $O(c log c log n)$.
+ Given a polynomial $P$ of degree $10^5$ and $e <= 10^9$, print the first $10^5$ coefficients of $P^e$ mod $998244353$.\
  _Solution:_ binary exponentiation, truncating to $10^5$ coefficients after each product: about $60$ products of size $2^18$. (Or $exp(e ln P)$ in $O(n log n)$ when $P_0 = 1$.)
+ Given two arrays with $10^6$ elements and values below $10^9+7$, print their convolution mod $10^9+7$ and you do not want to rely on doubles.\
  _Solution:_ `multiply_mod1e9p7`: three NTTs mod $m_1, m_2, m_3$ and Garner. Size $2^21$ is within the $2^24$ limit and $n M^2 approx 10^(24) < m_1 m_2 m_3$.
=== 9. Code

=== NTT mod 998244353
#raw(read("code1.cpp"), lang: "cpp", block: true)

=== Fast FFT mod $m < 2^30$
#raw(read("code2.cpp"), lang: "cpp", block: true)

=== Three-prime NTT + Garner (mod $10^9+7$)
#raw(read("code.cpp"), lang: "cpp", block: true)