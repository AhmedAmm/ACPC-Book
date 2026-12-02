#set text(size: 10pt)
#set par(justify: true)

== Steiner Tree (DP over subsets)

*Problem.* Given a weighted graph and $k$ _important_ nodes (usually $k lt.eq 10 dots 12$), find the cheapest connected subgraph containing all of them. It may use extra non-important nodes. The result is always a tree. With $k = 2$ it is a shortest path, and with $k = n$ it is the MST.

*State.* $"dp"[S][v]$ is the minimum cost of a tree that *contains every important node in the mask* $S$ and whose *root is $v$*. The vertex $v$ can be any node, not necessarily an important one.

*Base.* $"dp"[{i}]["imp"_i] = 0$, and everything else is $infinity$.

*Transitions.* For each mask $S$, in increasing order, apply two steps:

+ *Merge (two subtrees meet at $v$).*
  $ "dp"[S][v] = min_(A subset S, A != emptyset, A != S) "dp"[A][v] + "dp"[S without A][v] $
  The tree rooted at $v$ splits into two trees, one holding the important nodes of $A$ and one holding the rest. Both are rooted at $v$.

+ *Extend (move the root along an edge).*
  $ "dp"[S][u] = min_((v,u) in E) "dp"[S][v] + w(v,u) $
  This step only handles one mask, and it is a shortest-path relaxation. So run *Dijkstra* inside each mask, starting with all $"dp"[S][v] lt.eq infinity$ as initial distances, then relax edges until nothing improves.

*Answer.* $min_v "dp"[2^k - 1][v]$. The vertex $v$ that gives the minimum is the root used to rebuild the tree.

*Complexity.* $O(3^k n + 2^k m log m)$. Merge enumerates all submask pairs, which gives $3^k$, and each mask runs one Dijkstra.

*Reconstruction.* Store `from[S][v]` as either a merge `{0, A, B}` or an edge `{1, S, prev}`. Then DFS from $("full", "best")$ and collect the edges. Code is in:
#raw(lang: "cpp", block: true, read("code.cpp"))

*Applications.*
- Connect $k$ special nodes (cities, servers, terminals) with minimum total edge cost, and print the chosen edges.
- Grid versions where each cell has a cost: connect $k$ marked cells with minimum total cost.
- Node-weighted version: let each node have cost $c_v$, and use $"dp"[A][v] + "dp"[B][v] - c_v$ in the merge, so $c_v$ is not counted twice.
- Any problem with a small $k$ ($lt.eq 12$) where an MST is not enough because extra nodes can shorten the connection.

*Tricks.*
- The roles of the two steps matter: *merge first, then Dijkstra*, for each mask. Dijkstra needs the merged values as sources.
- To halve the submask work, iterate only submasks $A$ that contain the lowest bit of $S$.
- If $k$ is large, the problem is NP-hard. This DP is only for small $k$.