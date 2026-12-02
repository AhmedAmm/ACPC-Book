#set text(size: 10pt)
#set par(justify: true)
== Union and Intersection of Two Paths in a Tree

*Setup.* A tree with LCA queries ($O(log n)$ or $O(1)$) and `depth[]`. We are given two paths $(a, b)$ and $(c, d)$. Let $l_1 = "lca"(a, b)$ and $l_2 = "lca"(c, d)$, and let $"dist"(u, v) = "depth"[u] + "depth"[v] - 2 dot "depth"["lca"(u, v)]$.

=== Intersection

*Fact.* In a tree, the intersection of two paths is either empty or a *single path* (possibly one vertex). Its two endpoints are among the four LCAs:
$ p_1 = "lca"(a, c), quad p_2 = "lca"(a, d), quad p_3 = "lca"(b, c), quad p_4 = "lca"(b, d) $

*Algorithm.*
+ Compute $p_1, dots, p_4$ and sort them by depth, deepest first.
+ The paths intersect if and only if
  $ "depth"[p_("deepest")] >= max("depth"[l_1], "depth"[l_2]) $
  Otherwise the intersection is empty.
+ If they intersect, the endpoints of the intersection are the *two deepest* of the four LCAs (they may be the same vertex, then the intersection is a single vertex).

*Why.* The top of each path is $l_1$ or $l_2$. If the paths share a vertex, the deepest LCA cannot be above either top. If they are disjoint, every LCA is above at least one of the tops, so the test fails.

```cpp
int dist(int u, int v) { return depth[u] + depth[v] - 2 * depth[lca(u, v)]; }

// intersection of path(a,b) and path(c,d): endpoints {x,y}, or {-1,-1} if empty
pair<int,int> inter(int a, int b, int c, int d) {
    int l1 = lca(a, b), l2 = lca(c, d);
    int p[4] = {lca(a, c), lca(a, d), lca(b, c), lca(b, d)};
    sort(p, p + 4, [&](int x, int y) { return depth[x] > depth[y]; });
    if (depth[p[0]] < max(depth[l1], depth[l2])) return {-1, -1};
    return {p[0], p[1]};
}
```

*Size of the intersection.* If it is not empty, it has $"dist"(x, y)$ edges and $"dist"(x, y) + 1$ vertices.

*Complexity.* 6 LCA calls, so $O(log n)$ per query (or $O(1)$ with a sparse table).

=== Union

*Size of the union.* By inclusion-exclusion:
$ |"path"(a,b) union "path"(c,d)| = "dist"(a,b) + "dist"(c,d) - "dist"(x,y) $
for edges, where the last term is $0$ if the intersection is empty. For vertices, use the same formula with $+1$ on every path length (the vertex count of the intersection is $"dist"(x, y) + 1$ if it exists and $0$ otherwise).

```cpp
// number of edges in the union of path(a,b) and path(c,d)
int union_edges(int a, int b, int c, int d) {
    int res = dist(a, b) + dist(c, d);
    auto [x, y] = inter(a, b, c, d);
    if (x != -1) res -= dist(x, y);
    return res;
}
```

*Union as a set of vertices.* If the paths intersect, the union is a connected subtree and it is exactly the smallest subtree containing $a, b, c, d$ (the Steiner tree). Its number of edges can be found without the intersection:
+ Sort $a, b, c, d$ by `tin`.
+ Sum $"dist"$ over consecutive pairs in this order, including the last to the first (a cycle).
+ Divide the sum by 2.

This is the same idea as the virtual tree: a tour of the key nodes in DFS order walks each edge of the Steiner tree exactly twice. It only holds when the union is connected. If the intersection is empty, the union is two separate paths and the answer is $"dist"(a, b) + "dist"(c, d)$.

=== Tricks
- Check whether a vertex $v$ lies on path $(a, b)$ with $"dist"(a, v) + "dist"(v, b) = "dist"(a, b)$.
- Two paths *share an edge* if the intersection has $"dist"(x, y) >= 1$. If it is a single vertex, they only touch.
- When many paths are given, do not test them pairwise. Use the virtual tree, a difference array on the tree (add on $a$ and $b$, subtract on $"lca"$ and its parent), or HLD with a segment tree.
- The edge-based formulas need `depth` from the root and an LCA that is correct when $u$ is an ancestor of $v$ (`lca(u, v) = u`).


== Centroid Decomposition: Counting Paths of Each Length

*Problem.* Given a tree with $n$ nodes, count, for every length $k = 1 dots n-1$, the number of unordered pairs $(u, v)$ with $"dist"(u, v) = k$. Checking all pairs takes $O(n^2)$. Centroid decomposition with FFT/NTT does it in $O(n log^2 n)$.

*Centroid.* A centroid is a node whose removal leaves components of size at most $n / 2$. One always exists, and you find it by walking from any node to a child whose subtree is larger than $"tot" / 2$ (`calc_sz` then `find_cen`).

*Decomposition.* Take the centroid $c$, mark it as `done`, and recurse into each remaining component. Every component has at most half the size, so the depth of the recursion is $O(log n)$. `cenpar[c]` gives the parent of $c$ in the *centroid tree*, which has height $O(log n)$.

*Key idea.* Every path of the tree is counted at exactly one centroid: the first centroid chosen that lies on the path, which is the one that separates its two endpoints (or is one of them). So we only need to count the paths that *pass through* $c$.

=== Counting at one centroid
A path through $c$ is two downward paths from $c$ that start in *different* child subtrees (or one of them is $c$ itself, of length 0).

+ For each child subtree $i$, collect $"occ"_i [d]$, the number of nodes at depth $d$ from $c$ (`dfs2`). The centroid alone is $"occ"[0] = 1$.
+ The number of paths through $c$ of length $k$ with one end in subtree $i$ and the other end in subtree $j$ is the coefficient of $x^k$ in the product $"occ"_i (x) dot "occ"_j (x)$.
+ Keep a running polynomial `occ1` with $c$ and all previous subtrees. For each new child, compute `multiply(occ1, occ2)`, add the result to `ans`, and then add `occ2` into `occ1`. In this way each pair of subtrees is counted exactly once, so every path is counted exactly once.

`multiply` is a polynomial multiplication by FFT or NTT. The result at index $i$ is the number of pairs with total depth $i$, which is the path length.

*Complexity.* At each level of the decomposition the sizes sum to $O(n)$, and one FFT costs $O(s log s)$ for size $s$. So the total is $O(n log^2 n)$.

#raw(read("code.cpp"), lang: "cpp", block: true)

=== Tricks and pitfalls
- *Order of the children.* A multiplication costs $O(("size of occ1" + "size of occ2") log)$, and `occ1` can be as long as the deepest earlier subtree. A centroid with one long chain and many leaves, with the chain first, makes this quadratic. Process the children by *increasing max depth* (so `occ1` is never longer than the current `occ2`), or use the formula below.
- *Whole formula without the order.* Let $A$ be the depth counts of all nodes including $c$, and $B_i$ the depth counts of child subtree $i$. For $k >= 1$ the number of paths through $c$ of length $k$ is
  $ ((A dot A) - sum_i (B_i dot B_i))[k] / 2 $
  The cost is one large multiplication and one small multiplication per child, which is $O(s log s)$ in total.
- Cut the result of `multiply` to $|"occ1"| + |"occ2"| - 1$ coefficients, and round with `llround` if you use floating-point FFT. Otherwise `ans[i]` can go out of range or be off by one.
- Counts reach about $n^2 / 2$, so use `long long`.
- `calc_sz` and `dfs2` are recursive. On a chain of about $2 dot 10^5$ nodes use an iterative version, or increase the stack.
- Call `clear()` between test cases, and start with `decompose(1, 0)`.
- The same decomposition solves related problems by changing only the combining step:
  - paths of length $lt.eq K$ or exactly $K$ (a count array per depth with prefix sums or a Fenwick tree, no FFT),
  - nearest marked node and distance queries (walk up `cenpar` in $O(log n)$ steps),
  - paths whose weight satisfies a condition (sort by depth values and two pointers).