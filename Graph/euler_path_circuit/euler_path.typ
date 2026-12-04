#set text(size: 10pt)
#set par(justify: true)

== Euler Path and Euler Circuit

*Definitions.*
- *Euler path:* a walk that uses every edge of the graph exactly once.
- *Euler circuit (cycle):* an Euler path that starts and ends at the same vertex.

Vertices of degree 0 are ignored. The graph only needs to be connected on the vertices that have edges.

=== Conditions

#table(
  columns: (auto, 1fr, 1fr),
  align: left,
  [], [*Euler circuit*], [*Euler path (not closed)*],
  [*Undirected*],
  [Connected, and *every* vertex has even degree.],
  [Connected, and *exactly 2* vertices have odd degree. The path starts at one of them and ends at the other.],
  [*Directed*],
  [Connected, and $"in"(v) = "out"(v)$ for every vertex $v$.],
  [Connected, exactly one vertex with $"out" = "in" + 1$ (the *start*), exactly one with $"in" = "out" + 1$ (the *end*), and $"in" = "out"$ for all others.],
)

*Intuition.* Each time the walk enters a vertex it must leave it, so the number of entries and exits must match. Only the start (one extra exit) and the end (one extra entry) are allowed to differ.

*Notes.*
- If all degrees are balanced (0 odd vertices, or $"in" = "out"$ everywhere), an Euler circuit exists. Otherwise, with the two special vertices, only an Euler path exists.
- In the directed case "connected" means that the underlying undirected graph is connected (weakly connected) for a path. For a circuit it is usually said "strongly connected", but if $"in" = "out"$ everywhere, weak connectivity is already enough: a balanced digraph that is weakly connected is strongly connected.
- The degree conditions are not enough. The graph must also be connected, and the code checks this at the end by counting the used edges.

=== Hierholzer's algorithm

*Idea.* Start at the right start vertex and walk along unused edges until you are stuck. A stuck vertex is the end of the path (or the start again, for a circuit). When a vertex has no unused edges left, append it to the answer. The vertices are appended in *post-order*, so reverse the answer at the end. A sub-cycle found while backtracking is spliced into the right place automatically.

*Steps.*
+ *Check the degree conditions.* If they fail, return empty.
+ *Choose the start.* A forced start vertex if there is one (odd degree for undirected, $"out" = "in" + 1$ for directed). Otherwise any vertex that has an edge.
+ *DFS.* `dfs(u)`: while $u$ has an unused edge $u -> v$, mark it used, call `dfs(v)`. After the loop, push $u$ to `ans`.
+ *Validate.* If `ans.size() != edge_count + 1`, some edges were not reached, so the graph is not connected and the answer is empty.
+ *Reverse* `ans`. It is now the Euler path, as a list of vertices.

*Key detail.* Each vertex keeps a pointer `done[u]` into its adjacency list, so every adjacency entry is looked at once. Without it the loop would rescan the list and be quadratic.

=== Undirected version (code2.cpp, 1-indexed)

Each undirected edge is stored twice, at both endpoints, with the *same edge id*. The array `vis[eid]` marks the edge as used from either side, so the second copy is skipped. A self-loop adds 2 to the degree, which is correct.

#raw(read("code2.cpp"), lang: "cpp", block: true)

=== Directed version (code1_1.cpp, 0-indexed)

Each directed edge is stored once, so no edge ids and no `vis` array are needed. The pointer `done[u]` alone is enough. Degrees are stored in `in[]` and `out[]`, and the start is the vertex with $"out" - "in" = 1$.

#raw(read("code1.cpp"), lang: "cpp", block: true)

=== Complexity

#table(
  columns: (auto, auto, auto),
  align: left,
  [], [*Time*], [*Memory*],
  [Undirected (code2.cpp)], [$O(n + m)$], [$O(n + m)$],
  [Directed (code1.cpp)], [$O(n + m)$], [$O(n + m)$],
)

- *Degree check:* $O(n)$ (or $O(n + m)$ to count the degrees).
- *DFS:* each adjacency entry is scanned once thanks to `done[u]`. That is $2m$ entries for undirected and $m$ for directed, so $O(n + m)$.
- *Recursion depth* can reach $O(m)$, since the walk may follow one long path. For $m$ around $10^6$ this can overflow the stack, so use an iterative version with an explicit stack in that case. The `std::function` in the undirected code also adds some overhead.
- The answer has exactly $m + 1$ vertices.

=== Applications and tricks
- *Draw a figure without lifting the pen,* or traverse every street once (Königsberg bridges).
- *De Bruijn sequence:* take all strings of length $k - 1$ as vertices, all strings of length $k$ as edges. An Euler circuit gives a cyclic sequence that contains every string of length $k$ exactly once.
- *Reconstruct a sequence or itinerary from pieces:* dominoes in a line, words chained by first and last letter, DNA reads as edges. Build the graph and look for an Euler path.
- *Minimum number of paths that cover every edge once:* for a connected undirected graph it is $max(1, "odd" / 2)$. For a directed graph it is $sum max(0, "out"(v) - "in"(v))$ (or 1 if that sum is 0).
- *Chinese postman:* add the cheapest extra edges to make all degrees even, then find an Euler circuit.
- To output the *edges* instead of the vertices, save the edge id (or the pair) when you return from the recursive call.
- Multi-edges and self-loops need no special handling, as long as every edge has its own id (undirected).
- `findPath` in the directed code does not clear `ans` or `done`, so call it once per object, or reset them first.