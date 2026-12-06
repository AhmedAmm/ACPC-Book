== Bitwise Optimization Patterns

=== Greedy over result bits

To maximize an unsigned result, try setting bits from most significant to least significant. Keep a bit if a feasibility check can still satisfy all previously fixed bits. To minimize, try clearing each bit first. This works only when the feasibility check correctly represents the remaining choices; independent bit choices are a common simpler case.

=== Sum of pairwise XORs

For a set of values, each bit contributes independently to the XOR of an unordered pair. If `zero[b]` and `one[b]` count values with bit `b` clear and set, then that bit contributes `zero[b] * one[b] * 2^b`. Sum over bits. Use this for aggregate pair-XOR sums; it does not find a subset satisfying coupled constraints.

=== Example

#raw(read("code.cpp"), lang: "cpp", block: true)
