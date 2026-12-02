#set text(size: 10pt)
#set par(justify: true)
#set heading(numbering: "1.")

== Log Decomposition

*Idea.* Turn a static structure (built once, cannot insert) into a dynamic one that supports insertions. Keep $lg = floor(log_2 n) + 1$ levels: level $i$ is either empty or holds exactly $2^i$ elements, stored in its own static structure.

*Insertion* works like a binary counter: the new element is merged with all consecutive full levels $0, dots, k-1$, and the result is rebuilt as the static structure of the first empty level $k$. The lower levels are cleared.

*Query.* Ask each non-empty level and combine the answers. This requires the query to be _decomposable_: the answer on a union of sets is computable from the answers on each part (sum, max, min, etc.).

*Complexity*

Let $B(n)$ be the build time and $Q(n)$ the query time of the static structure on $n$ elements.

- *Insertion:* an element is rebuilt only when it moves to a higher level, so at most $log n$ times. Amortized: $O(B(n)/n dot log n)$. For $B(n) = O(n)$ this is $O(log n)$.
- *Query:* $O(Q(n) dot log n)$.
- *Memory:* $O(n)$ (same as the static structure).

*Code*
#raw(read("code.cpp"), lang: "cpp", block: true)