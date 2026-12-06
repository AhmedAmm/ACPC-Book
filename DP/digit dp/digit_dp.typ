== Digit DP

=== What it is

*Problem:* count (or sum over) the integers $x in [L, R]$ whose digits satisfy a property. $R$ can be up to $10^18$ or a string with many digits.

*Idea:* build $x$ digit by digit from the most significant one. Pad $L$ with leading zeros to the length of $R$. The state is
- `idx`: the position of the next digit.
- `low`: $1$ if the prefix built so far is already bigger than the prefix of $L$. Then the next digit can be any value from $0$. Otherwise it must be at least $L["idx"]$.
- `up`: $1$ if the prefix is already smaller than the prefix of $R$. Then the next digit can be up to $9$. Otherwise it must be at most $R["idx"]$.
- `z`: $1$ while only leading zeros were placed (the number has not started yet). Drop it when leading zeros do not change the state.
- `st`: what the property needs to remember (count of some digit, digit sum, sum $mod k$, last digit, bitmask of used digits, ...).

*Transition:* try every digit $d$ in the allowed range. `low` becomes $1$ when $d$ is bigger than the lower limit, `up` becomes $1$ when $d$ is smaller than the upper limit. At `idx == n` return $1$ if `st` is accepted.

=== Notes

- Both bounds in one recursion: no need to compute $L - 1$ on a big string.
- Alternative: one flag `tight` and answer $f(R) - f(L - 1)$.
- Prune as soon as `st` is invalid (example: `cnt > 3`), it also keeps the `st` dimension small.
- The memo depends on $L$ and $R$, so reset it for every query. With only an `up` flag and $f(R) - f(L-1)$, the states with `tight = 0` do not depend on the bound and can be kept between queries.
- To *sum* the numbers instead of counting, return a pair (count, sum): $"sum" += "sub.sum" + d dot.op 10^("n" - "idx" - 1) dot.op "sub.count"$.
- Use `long long` (or a modulus): the counts go up to $10^18$.
- Complexity: $O("digits" dot.op 2^3 dot.op |"st"| dot.op 10)$.

=== Template

#raw(read("code.cpp"), lang: "cpp", block: true)

=== Example: at most 3 non-zero digits

#raw(read("code1.cpp"), lang: "cpp", block: true)
