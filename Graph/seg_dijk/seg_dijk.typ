#set text(size: 10pt)
#set par(justify: true)

== Segment Tree on Graph (Dijkstra / BFS optimization)

*Problem it solves.* Graph edges of the form $u -> [l, r]$, $[l, r] -> u$ or $[l, r] -> [l', r']$, meaning that every node in a range is connected to a node or to every node in another range. Adding them one by one costs $O(n)$ or even $O(n^2)$ edges per query. A segment tree stores a range as $O(log n)$ nodes, so each such edge costs only $O(log n)$ edges and the whole graph has $O((n + m) log n)$ edges.

=== Structure (code.cpp)
- Two segment trees over the nodes $1..n$. The leaves are the real nodes (`in[leaf] = out[leaf] = i`), and internal nodes get new ids starting from $n + 1$.
- *in-tree:* edges go *down* (parent $->$ child, cost 0). Reaching an in-node means you can reach every leaf under it.
- *out-tree:* edges go *up* (child $->$ parent, cost 0). Every leaf under an out-node can reach it.

#table(
  columns: (auto, 1fr),
  align: left,
  [`u_lr(u, w, l, r)`], [$u -> [l, r]$: add an edge from $u$ to the `in` node of each of the $O(log n)$ nodes covering $[l, r]$, with cost $w$.],
  [`lr_u(u, w, l, r)`], [$[l, r] -> u$: add an edge from the `out` node of each covering node to $u$, with cost $w$.],
  [`lr_lr(l, r, lf, rg)`], [$[l, r] -> [l_f, r_g]$: create a *bridge* node. Call `lr_u(bridge, 1, l, r)` and `u_lr(bridge, 0, lf, rg)`.],
)

*Why a bridge node.* Connecting the $O(log n)$ source nodes directly to the $O(log n)$ target nodes would need $O(log^2 n)$ edges. With a bridge it needs only $O(log n)$ edges, and the cost is paid once on the way in.

*Why it is correct.* The in-tree only goes down and the out-tree only goes up, so you cannot slide sideways between leaves. The only way from one leaf to another is: leaf $->$ up the out-tree $->$ bridge $->$ down the in-tree $->$ leaf.

*Answer (`ans`).* The costs are only 0 or 1 (the 1 is on the edge entering the bridge), so use *0-1 BFS* with a deque: push the front for cost 0 and the back for cost 1. This gives the minimum number of jumps from $s$ to $f$ in $O(V + E)$.

#raw(read("code.cpp"), lang: "cpp", block: true)

=== Weighted version (code1.cpp)

*Problem it solves.* There are $n$ stations on a line with sorted coordinates `val[1..n]`. A "train" connects *any* station $u in [l, r]$ to *any* station $v in [l_f, r_g]$ with cost
$ |"val"[v] - "val"[u]| + c $
that is, the distance travelled plus a fixed ticket price $c$. The two ranges are disjoint. Find the cheapest cost from a source station to every other station.

*Difficulty.* The cost depends on both $u$ and $v$, so it cannot be one flat weight on a single edge. The idea is to put the coordinates into the weights of the *tree edges*, so the sums along a path telescope.

*Path of a train going east* ($r < l_f$), with a bridge pair $A$ and $B$:
+ $u$ climbs the `out1` tree and pays $"val"["end of node"] - "val"[u]$, then the edge to $A$ pays $"val"[r] - "val"["end of node"]$. Total: $"val"[r] - "val"[u]$.
+ The edge $A -> B$ pays $"val"[l_f] - "val"[r] + c$.
+ $B$ goes down the `in1` tree and pays $"val"[v] - "val"[l_f]$.

The sum is $"val"[v] - "val"[u] + c$, as wanted. All intermediate terms cancel.

*Details.*
- Four trees are used: `in1`, `out1` for trains going east, and `in2`, `out2` for trains going west, where the sign of the coordinate difference is flipped.
- Each `lr_lr` creates two bridge nodes $A$, $B$, with the cost $c$ on the edge between them.
- Costs are arbitrary non-negative numbers, so use *Dijkstra*. After it runs, `dis[v]` for $v in 1..n$ is the answer for station $v$.
- Complexity: $O((n + m log n) log(n + m))$, with $m$ range-to-range trains.

#raw(read("code1.cpp"), lang: "cpp", block: true)

=== Tricks
- Use this whenever the statement says "from any node in a range to any node in another range". It is almost always a segment tree graph.
- Edge weight 0 and 1 only means 0-1 BFS. Anything else means Dijkstra.
- Count the nodes before allocating the graph: real nodes, $2 times$ (or $4 times$) the tree nodes, and one (or two) bridge nodes per range-to-range edge.
- A sparse-table version also works for static ranges, but the segment tree is the standard choice.