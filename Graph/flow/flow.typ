#set text(size: 10pt)
#set par(justify: true)

== Dinic (Maximum Flow, integer capacities)

*Concept.* Given a directed graph with capacities, a source $s$ and a sink $t$, find the maximum amount of flow that can be sent from $s$ to $t$. Dinic works in *phases*. In each phase a BFS builds the level graph (distance from $s$ in the residual graph), then a DFS pushes flow only along edges that go exactly one level deeper, until the level graph is blocked.

*Key fact.* After every phase the distance from $s$ to $t$ in the residual graph strictly increases, so there are at most $V$ phases. By the max-flow min-cut theorem, the value of the maximum flow equals the capacity of the minimum cut.

=== Code logic (code.cpp)
+ *Storage.* Every edge is stored with its reverse edge (capacity 0) at indices `id` and `id ^ 1`. The residual capacity is `cap - flow`, and the reverse edge has negative flow.
+ *`bfs()`.* Fill `level` with $-1$, start from $s$, and only cross edges with `cap != flow`. Return whether $t$ was reached.
+ *`dfs(v, pushed)`.* Go from `v` only to `u` with `level[u] = level[v] + 1`. When the sink is reached, return the bottleneck. On the way back, add `tr` to the edge and subtract it from the twin.
+ *Current arc.* `ptr[v]` is passed by reference, so an edge that is saturated or useless in this phase is never tried again.
+ *`flow()`.* Repeat: BFS, reset `ptr`, call `dfs(s, flow_inf)` until it returns 0, and add everything to the answer.
+ *`get_cut()`.* BFS from $s$ over edges with residual capacity. Vertices reached are the S side (1), the others the T side (0).

*Complexity.* $O(V^2 E)$ in general: at most $V$ phases, each blocking flow costs $O(V E)$. With unit capacities it is $O(E dot min(V^(2/3), sqrt(E)))$, and on unit networks such as bipartite matching it is $O(E sqrt(V))$. Memory is $O(V + E)$.

#raw(read("code.cpp"), lang: "cpp", block: true)

*Applications.*
- Maximum flow and minimum cut (the cut edges go from the S side to the T side and are all saturated).
- Maximum bipartite matching, and with Konig's theorem the minimum vertex cover and the maximum independent set of a bipartite graph.
- Edge-disjoint and vertex-disjoint paths, minimum path cover in a DAG.
- Assignment with capacities, scheduling, image segmentation, project selection.

*Tricks.*
- *Vertex capacity:* split $v$ into $v_"in" -> v_"out"$ and put the capacity on that edge.
- *Many sources or sinks:* add a super source or a super sink with infinite capacity edges.
- *Undirected edge:* give the reverse edge the same capacity as the forward edge.
- *Constraints "if A then B":* an edge with capacity `flow_inf` can never be cut.
- *Binary search on the answer:* build the network for a guess and check whether the flow reaches the target.
- The file contains the integer and the `long double` version with *the same names*. They cannot be compiled together, keep only one of them.


== Dinic with Floating-Point Capacities

*Concept.* The same algorithm as before, but the capacities are real numbers. A residual capacity computed with floating point almost never becomes exactly 0, so every test "is the edge saturated" becomes "is the residual at most `EPS`".

*Key fact.* The structure of the algorithm does not change, only the comparisons. With `EPS = 1e-12` a tiny leftover is treated as zero, and each phase still ends because every pushed path saturates at least one edge up to `EPS`.

=== Code logic (code1.cpp)
+ *`bfs()`.* It resets the queue and `level` by itself, then skips every edge with `cap - flow <= EPS`.
+ *`dfs(v, pushed)`.* Returns 0 if `pushed <= EPS`. For each edge it computes `avail = cap - flow` and skips it if `avail <= EPS`, then pushes `min(pushed, avail)`.
+ *`flow()`.* The same loop of phases, stopping a phase when `dfs` returns at most `EPS`.
+ *`get_cut()`.* The same BFS on the residual graph, with the test `cap - flow > EPS`.

*Complexity.* $O(V^2 E)$ as in the integer version. The constant is larger because every operation uses `long double`, and the bound is valid only if the `EPS` tests make each phase terminate. Memory is $O(V + E)$.

#raw(read("code1.cpp"), lang: "cpp", block: true)

*Applications.*
- Flows with fractional capacities (probabilities, rates, ratios).
- *Densest subgraph* (Goldberg): binary search on the density $g$, build a network that depends on $g$ and check the min cut.
- Fractional programming, "maximize a ratio" problems solved with a binary search and a min cut.

*Tricks.*
- Never compare with `==`, always use `EPS`.
- For the binary search use a fixed number of iterations (50 to 100), not `while (hi - lo > eps)`.
- If the capacities are rationals with a small denominator, multiply by it and use the integer version. It is exact and faster.
- Keep `EPS` smaller than the precision you need in the answer, but larger than the accumulated rounding error.


== Min-Cost Max-Flow (MCMF)

*Concept.* Each edge has a capacity and a cost per unit of flow. Find the maximum flow (or exactly $k$ units) with the minimum total cost. The algorithm is *successive shortest paths*: repeatedly find the cheapest $s -> t$ path in the residual graph and push the bottleneck along it.

*Key fact.* Using Johnson potentials, the reduced cost of an edge is $"cost" + "pot"[u] - "pot"[v] >= 0$, so Dijkstra can be used even when the original costs are negative. The potentials are updated after every run with the new distances.

=== Code logic (code2.cpp)
+ *Storage.* `e[2k]` is the forward edge (cost $+w$) and `e[2k+1]` its reverse (cap 0, cost $-w$). The flow on a user edge is `e[i ^ 1].cap`.
+ *Initial potentials.* If some cost is negative (`neg`), run Bellman-Ford once from $s$. Otherwise all potentials are 0.
+ *`dijkstra()`.* Compute the shortest distances on reduced costs, store the edge used to reach each vertex in `par[]`, then convert back with `d[i] += potential[i] - potential[s]` and set `potential = d` for the reachable vertices.
+ *`send_flow(t, goal - flow)`.* Walk back from $t$ through `par[]`, take the bottleneck, decrease `cap` on the edges and increase it on their twins, and add `f * cost` to the total cost.
+ *Loop.* Repeat while `flow < goal` and Dijkstra reaches $t$. At the end fill `flow_through[id]` for the user edges.
+ *`decompose(need)`.* Copy the flows to `fl[]`, then repeat a BFS over the original edges with `fl > 0`, take the bottleneck $f$, subtract it on the path and save `{f, path}`.

*Complexity.* Every augmentation is one Dijkstra, $O(E log V)$, and there are at most $F$ augmentations ($F$ is the flow value, or $k$ when `goal = k`). So the total is $O(F dot E log V)$, plus one $O(V E)$ Bellman-Ford if there are negative costs. `decompose` makes at most $E$ paths and each BFS costs $O(V + E)$, so it is $O(E (V + E))$. Memory is $O(V + E)$.

#raw(read("code2.cpp"), lang: "cpp", block: true)

*Applications.*
- Minimum cost to send exactly $k$ units from $s$ to $t$, or the min-cost among all maximum flows.
- Weighted bipartite matching and transportation problems with capacities.
- $k$ edge-disjoint paths with minimum total length (`add_edge(u, v, 1, 1)`), and printing those paths with `decompose`.
- Maximum cost flow: negate all costs.

*Tricks.*
- Unreachable vertices keep their old potential. This is what keeps reduced costs non-negative in later runs.
- Use `return d[t] <= 0` in `dijkstra()` to get the minimum cost over *any* amount of flow instead of the maximum flow.
- `directed = false` adds a second edge pair in the opposite direction.
- `decompose` skips odd indices (reverse edges) and works on a copy, so it is valid for any cost and does not change the residual graph. Leftover cycles are ignored.
- Build it as `MCMF d(n + 1)` because the constructor stores `n + 10` vertices. `send_flow` is recursive, so a path with about $10^5$ vertices can overflow the stack.
- The graph must not contain a negative cycle.


== Hungarian Algorithm (Assignment Problem)

*Concept.* Given an $n times n$ cost matrix, match every left vertex to a different right vertex so that the total cost is minimum. The algorithm keeps dual potentials `fx[u]` and `fy[v]` such that the reduced cost $c[u][v] - "fx"[u] - "fy"[v]$ is always $>= 0$. Edges with reduced cost 0 are *tight*, and the matching uses only tight edges.

*Key fact.* If an alternating tree over tight edges cannot reach a free right vertex, subtracting $delta$ from the tree's right side and adding it to its left side keeps all reduced costs non-negative and creates a new tight edge. $delta$ is the smallest slack among the right vertices outside the tree.

=== Code logic (code3.cpp)
+ *Padding.* The matrix is made square with $n = max(n_1, n_2)$. Missing edges and dummy vertices have cost `inf`.
+ *Initial potentials.* `fx[u]` is the minimum of row $u$, and `fy[v]` is the minimum of column $v$ after subtracting `fx`.
+ *For each left vertex `start`.* `initBFS()` fills `d[v]` (the slack of $v$ seen from `start`) and `arg[v]` (the tree vertex that gives it).
+ *`findAugPath()`.* A BFS over tight edges. When it reaches a free right vertex it sets `finish`. Otherwise it continues from the partner `r[v]`, and keeps the cheapest non-tight edge into each $v$ in `d` and `arg`.
+ *`subX_addY()`.* Compute $delta$, update the potentials, shrink the slack of the vertices outside the tree, and attach the vertices whose slack became 0.
+ *`Enlarge()`.* Flip the matching along `trace[]` from `finish` back to `start`.
+ *End.* Sum the real edges and set `l[i] = 0` for the pairs made with `inf`.

*Complexity.* $O(n^3)$ time. Each of the $n$ left vertices needs at most $n$ potential updates, and each update with its tree expansion costs $O(n)$. Memory is $O(n^2)$ (here `N = 509`).

#raw(read("code3.cpp"), lang: "cpp", block: true)

*Applications.*
- The assignment problem: workers to jobs with minimum total cost.
- Minimum cost maximum matching in a weighted bipartite graph, also with different sizes on the two sides.
- Maximum weight matching: add the edges with `-cost` and return `-maximum_matching()`.
- Dense graphs with $n lt.eq 500$, where it is faster than MCMF.

*Tricks.*
- After the call, `l[u]` is the right partner of $u$ and `r[v]` the left partner of $v$. The value 0 means unmatched.
- For maximum weight matching *without* forcing the maximum cardinality, initialize the matrix with 0 instead of `inf` (see the comment in the constructor).
- If an edge is added twice, `add_edge` keeps the cheaper one.
- Declare the object globally because it is big, and create a *new* object for every test case, since the constructor resets only the first $n$ rows and columns.
- The total cost must stay far below `1e18`, otherwise `c - fx - fy` can overflow.


== Maximum Weight Closure (Project Selection)

*Concept.* Each vertex has a weight (positive or negative) and an edge $u -> v$ means "if $u$ is chosen then $v$ must be chosen". Choose a closed set of vertices with the maximum total weight. The answer can be the empty set (0), and the chosen set may be disconnected.

*Key fact.* Build a network: $s -> i$ with capacity $w_i$ for positive weights, $i -> t$ with capacity $-w_i$ for negative weights, and an infinite edge for every dependency. Every finite cut is a closed set, so
$ "answer" = "sum of positive weights" - "min cut". $

=== Code logic (code4.cpp)
+ *Dinic.* A vector-of-vectors implementation. Every edge can have an `id`, and after `max_flow` the array `flow_through[id]` holds the flow on it.
+ *SCC (Kosaraju).* `dfs1` gives the finishing order on `g`, `dfs2` collects components on the reversed graph `r`. A cycle must be taken all together, so each component becomes one vertex whose weight is the sum of its vertices.
+ *Network.* For every edge between different components add `idx[u] -> idx[v]` with capacity `inf`. Then connect the source or the sink according to the sign of the component weight.
+ *Answer.* `sum - F.max_flow(s, t)`.

*Complexity.* Kosaraju and the construction cost $O(n + m)$. Dinic runs on the condensed graph with $V' = "scc" + 2$ and $E' lt.eq m + "scc"$, so it is $O(V'^2 E')$ in the worst case and usually much faster. Memory is $O(n + m)$.

#raw(read("code4.cpp"), lang: "cpp", block: true)

*Applications.*
- Project selection and open-pit mining: profits and costs with prerequisites.
- Any problem of the form "choose a set with implications to maximize profit", written as a minimum cut with infinite edges.
- Recovering the chosen set: the vertices reachable from $s$ in the residual graph.

*Tricks.*
- The infinite edge `inf = 1LL << 61` forbids cutting a dependency.
- Condensing the SCCs is optional for correctness, but it shrinks the network.
- `flow_through` is useful to read the flow on named edges after the call.
- Bugs to fix before using it: `vis.assign(n, 0)` should be `vis.assign(n + 1, 0)`, `vector<int> nw` should be `vector<long long>` (weights overflow), and `flow_through` is `vector<int>` but stores `long long`.
- `dfs1` and `dfs2` are recursive. For $n = 3 dot 10^5$ and a long chain, use an iterative version.


== Hopcroft-Karp (Maximum Bipartite Matching)

*Concept.* Given a bipartite graph with $n$ left and $m$ right vertices, find a matching with the maximum number of edges. Hopcroft-Karp is Dinic specialised to unit capacities. In each phase a BFS builds layers starting from all the free left vertices, then a DFS finds a maximal set of vertex-disjoint augmenting paths along these layers, and they are all applied together.

*Key fact.* The length of the shortest augmenting path increases after every phase, and after $sqrt(V)$ phases at most $sqrt(V)$ more augmentations remain. So there are $O(sqrt(V))$ phases, and each phase is one BFS plus one DFS pass of $O(E)$.

=== Code logic (code5.cpp)
+ *Storage.* 1-indexed. `adj[v]` holds the right vertices connected to the left vertex `v`. `left[u]` is the left vertex matched to the right vertex `u` (or $-1$), and `matched[v]` says whether `v` is matched.
+ *`bfs()`.* Put every free left vertex in the queue with `depth = 0`. From `v`, for each `u`: if `u` is free then an augmenting path exists (`has_path = 1`), otherwise the partner `left[u]` gets `depth[v] + 1` if it has no depth yet. Return `has_path`.
+ *`dfs(v)`.* Try the edges of `v` with the pointer `iter[v]` (current arc). The right vertex `u` can be taken if it is free, or if its partner is exactly one layer deeper and `dfs(left[u])` succeeds. Then set `left[u] = v` and `matched[v] = 1`. If nothing works, set `depth[v] = -1` so that `v` is never visited again in this phase.
+ *`build()`.* While `bfs()` finds a path, reset `iter` and run `dfs(v)` from every free left vertex. `max_match` counts the successes.
+ *`min_vertex_cover()`* (Konig). Start from every free left vertex and walk alternately: left $->$ right through a *non-matching* edge (`left[u] != v`), right $->$ left through the matching edge. The cover is the left vertices *not* visited plus the right vertices visited (returned as `u + n`).

*Complexity.* $O(E sqrt(V))$ time with $V = n + m$ (at most $O(sqrt(V))$ phases, each $O(E)$). Memory is $O(n + m + E)$. `min_vertex_cover()` is $O(n + m + E)$.

#raw(read("code5.cpp"), lang: "cpp", block: true)

*Applications.*
- Maximum matching on bipartite graphs with up to about $10^5$ vertices and $10^6$ edges, where Kuhn's $O(V E)$ is too slow.
- Minimum vertex cover (size = `max_match`) and maximum independent set (the complement of the cover), by Konig's theorem.
- Minimum path cover in a DAG (split every vertex into a left and a right copy: answer $= V -$ matching), and the maximum antichain by Dilworth's theorem.
- Assigning tasks to workers, rooks or dominoes on a board, and any "pair each item with a different partner" problem.

*Tricks.*
- *Same complexity as Dinic on unit networks*, but without the cost of storing reverse edges, so it is much faster in practice than `code.cpp`.
- `iter[v]` (current arc) together with `depth[v] = -1` on failure makes every edge cost $O(1)$ per phase.
- To get the pairs after `build()`, read `left[u]` for every right vertex `u` (the partner of left `v` is the `u` with `left[u] == v`).
- *Min vertex cover output:* a value $<= n$ is a left vertex `v`, a value $> n$ is the right vertex `value - n`.
- Dominoes, chessboard problems: color the cells like a chessboard, the two colors are the two sides.
- Edges are directed from left to right only, so call `add_edge(v, u)` once for each pair.
- Bugs to fix before using `min_vertex_cover()`: `vis_l.assign(n, 0)` and `vis_r.assign(m, 0)` should be `n + 1` and `m + 1` (indices $n$ and $m$ are accessed). `dfs` and `dfs2` are recursive, so a very long alternating path can overflow the stack.
- `basic_string<int>` works with GCC, but on newer libc++ versions `char_traits<int>` is not provided, so use `vector<int>` there.