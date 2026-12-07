== Grundy Numbers (Sprague--Grundy)

=== What it is

*Impartial game:* both players have the same moves, the game always ends, and under *normal play* a player who cannot move loses. Each position is *P* (the previous player wins: the player to move loses) or *N* (the next player, the one to move, wins).

$ g(s) = "mex"{g(t) : s -> t}, quad "mex"(A) = min(NN without A) $

- $g(s) = 0 <==> s$ is losing for the player to move. Terminal positions have $g = 0$.
- *Sprague--Grundy:* a sum of independent games (one move = a move in exactly one of them) has $g = g_1 plus.o g_2 plus.o dots.c$. Nim is the case $g("pile" x) = x$.
- A move that splits one game into independent games is worth the XOR of the parts (one option of the mex).
- A winning move in a sum: pick a component with $g_i plus.o G < g_i$ (where $G$ is the total) and move it to a position of value $g_i plus.o G$.
- $g(s) <= $ the number of moves from $s$, which bounds the `seen` array.

=== Recipe

+ Split the position into independent components (piles, tokens, connected parts, rows).
+ Brute force $g$ of small components with the mex DP below, over a DAG of states or by memoization.
+ Print the first values and look for a pattern: $x mod (k + 1)$, a formula in binary, or a period (`findPeriod`; subtraction and octal games always become periodic). Prove or trust it, then XOR the components.

Not a sum? (one move touches several components, or the loser is the player who moves last) The XOR rule does not apply; go back to a plain win / lose DP.

=== Known values

#table(
  columns: (32%, 1fr),
  stroke: 0.4pt + luma(150),
  inset: 4pt,
  [Nim (take any from one pile)], [$g(x) = x$; first player wins iff $x_1 plus.o dots.c plus.o x_n != 0$],
  [Take $1..k$ stones], [$g(x) = x mod (k + 1)$],
  [Take a number from a set $S$], [eventually periodic: compute it],
  [Misère Nim (last move loses)], [if every pile is $<= 1$: first wins iff the number of piles of size 1 is even; otherwise same as Nim],
  [Moore's $"Nim"_k$ (take from up to $k$ piles)], [P iff, for every bit, the number of piles with this bit is $equiv 0 mod (k + 1)$],
  [Staircase Nim (move coins from step $i$ to $i - 1$, step 0 is the floor)], [same as Nim on the odd steps only],
  [Lasker's Nim (take any, or split a pile into two)], [$g(4k + 1) = 4k + 1, g(4k + 2) = 4k + 2, g(4k + 3) = 4k + 4, g(4k + 4) = 4k + 3$],
  [Kayles (remove 1 or 2 adjacent pins of a row)], [period 12 from $x = 71$],
  [Green Hackenbush on a rooted tree (cut an edge, its subtree falls)], [$g(v) = plus.o.big_(c "child of" v) (g(c) + 1)$],
  [Wythoff (take any from one pile, or the same from both)], [P-positions $(floor(k phi), floor(k phi^2))$, $phi = (1 + sqrt(5)) / 2$],
  [Coins on a strip, a coin moves any distance left without passing another], [pair the coins from the right (1st with 2nd, 3rd with 4th, ...; a lone leftmost coin pairs with the wall): Nim on the number of empty cells inside each pair],
  [Nim where you may also add coins (finitely often)], [same as Nim],
)

=== Complexity

The mex DP costs $O(sum_s "moves"(s))$ over the visited states; the code below is $O(N(|S| + N))$ because of the splits.

=== Code

#raw(read("code.cpp"), lang: "cpp", block: true)
