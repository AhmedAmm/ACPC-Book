#set text(size: 10pt)
#set par(justify: true)

== Virtual Tree (Auxiliary Tree)

*Concept.* Given a tree with $n$ nodes and a set of $k$ *key nodes*, the virtual tree is a compressed tree that keeps only the key nodes and the LCAs of every pair of them. Each edge of the virtual tree stands for a whole path of the original tree, with length $"depth"[v] - "depth"[p]$. So the tree has at most $2k - 1$ nodes, and a query can be solved in $O(k log n)$ instead of $O(n)$.

*Key fact.* If a set of nodes is closed under LCA, the parent of each node in the virtual tree is easy to find. It is enough to take the LCA of all pairs of *adjacent* nodes in DFS order (sorted by `tin`), and the set becomes closed under LCA.

=== Code logic (code_1.cpp)
+ *Preprocessing.* One DFS gives `tin`, `tout`, `depth` and the binary-lifting table `up`. With `tin` and `tout`, `is_ancestor(u, v)` is $O(1)$, and `lca` is $O(log n)$.
+ *Sort* the key nodes by `tin`.
+ *Add LCAs.* For every adjacent pair `key[i], key[i+1]`, add `lca(key[i], key[i+1])` to the set. This is enough to include the LCA of every pair of key nodes.
+ *Sort again by `tin` and remove duplicates.* Now the set is closed under LCA, and it is in DFS order.
+ *Build edges.* For each $i >= 1$, the virtual parent of `key[i]` is `lca(key[i-1], key[i])`. Add the edge `parent -> key[i]`. The first node of the sorted list is the root of the virtual tree.

*Complexity.* $O(k log k)$ for the sorts and $O(k log n)$ for the LCA calls. Preprocessing is $O(n log n)$.

#raw(read("code.cpp"), lang: "cpp", block: true)

*Applications.*
- Many queries, each with a small set of nodes, where the sum of all $k$ is bounded (for example $sum k lt.eq 2 dot 10^5$): run a DP or a greedy only on the virtual tree.
- "Minimum cost or number of edges to cut so that the key nodes are disconnected from the root", solved with a tree DP on the virtual tree.
- Sum of distances between all pairs of key nodes, or the size of the union of the paths between the key nodes, using edge lengths $"depth"["child"] - "depth"["parent"]$.
- Counting something on the Steiner tree of the key nodes (the smallest connected subtree that contains them).

*Tricks.*
- The edge weight is $"depth"[v] - "depth"[p]$. Do not count it as 1.
- The root of the virtual tree is `key[0]` after the second sort, because it has the smallest `tin`. The code returns only the adjacency map, so keep this node if you need to start a DFS.
- If the root of the original tree is a key node or is needed in the answer, push it into `key` before building.
- A leaf of the virtual tree has no entry in the map. Use `vtree[v]` carefully, or use an array of vectors with cleanup after each query.
- Clear only the nodes you used between queries, so that the total work stays $O(sum k)$.
- For a deep tree (a chain with $n = 2 dot 10^5$), the recursive `dfs` can overflow the stack. Use an iterative DFS in that case.