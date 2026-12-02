#set text(size: 10pt)
#set par(justify: true)

== Minimum Spanning Tree (MST)

*Concept.* For a connected weighted undirected graph, an MST is a set of $n-1$ edges that connects all vertices with minimum total weight. Both algorithms are greedy and rely on the *cut property*: the lightest edge crossing any cut belongs to some MST. If all weights are distinct, the MST is unique.

=== Kruskal

*Idea.* Sort the edges by weight. Take an edge only if it joins two different components, tracked with a DSU. Otherwise it would create a cycle, so skip it.

*Complexity.* $O(m log m)$, dominated by the sort. The DSU is almost $O(1)$ per operation.

#raw(lang: "cpp", block: true, "
sort(edges.begin(), edges.end());          // by w
DSU d(n); ll cost = 0;
for (auto [w, u, v] : edges)
    if (d.unite(u, v)) cost += w;          // unite returns false if same set
")

*Use when:* the graph is sparse, edges are given as a list, or you need to process edges in sorted order (offline problems, MST with a forced edge, second-best MST).

=== Prim

*Idea.* Grow one tree from a start vertex. Keep a min-heap of edges leaving the tree. Pop the lightest one. If its endpoint is not yet in the tree, add that vertex and push its edges.

*Complexity.* $O(m log n)$ with a heap. It is $O(n^2)$ with an array and no heap, which is better for dense graphs.

#raw(lang: "cpp", block: true, "
priority_queue<pair<ll,int>, vector<pair<ll,int>>, greater<>> pq;
vector<bool> in(n); ll cost = 0;
pq.push({0, 0});
while (!pq.empty()) {
    auto [w, u] = pq.top(); pq.pop();
    if (in[u]) continue;                   // stale entry
    in[u] = true; cost += w;
    for (auto [v, c] : g[u]) if (!in[v]) pq.push({c, v});
}
")

*Use when:* the graph is dense or given as an adjacency list or matrix, or the graph is implicit (for example, points in the plane with $O(n^2)$ Prim).

=== Tricks
- If the graph is disconnected, Kruskal gives a minimum spanning _forest_. Check that exactly $n-1$ edges were taken.
- To maximize instead, sort in descending order.
- The MST also minimizes the *maximum* edge on the path between any two vertices (minimax path).
- Use `long long` for the total cost.