#set text(size: 10pt)
#set par(justify: true)

== Borůvka's Algorithm (MST)

*Idea.* Start with every vertex as its own component. In each round, every component picks its *cheapest outgoing edge* (an edge to a different component). Add all the picked edges at once, merge the components, and repeat until one component is left.

*Why it works.* The cheapest edge leaving any component is the lightest edge of a cut, so by the cut property it belongs to some MST. All the picks are therefore safe to add together.

*Complexity.* Each round, every component merges with at least one other, so the number of components at least halves. This gives $O(log n)$ rounds, and each round scans all edges, so the total is $O(m log n)$.

*Code logic.*
#raw(lang: "cpp", block: true, "
DSU d(n); ll cost = 0; int comps = n;
while (comps > 1) {
    vector<int> best(n, -1);               // cheapest edge id per component
    for (int i = 0; i < m; i++) {
        int a = d.find(E[i].u), b = d.find(E[i].v);
        if (a == b) continue;              // inside one component
        if (best[a] == -1 || E[i] < E[best[a]]) best[a] = i;
        if (best[b] == -1 || E[i] < E[best[b]]) best[b] = i;
    }
    bool any = false;
    for (int c = 0; c < n; c++) if (best[c] != -1) {
        auto &e = E[best[c]];
        if (d.unite(e.u, e.v)) { cost += e.w; comps--; any = true; }
    }
    if (!any) break;                       // graph is disconnected
}
")

*Applications.*
- MST when the edges are *implicit* or too many to store. You only need a way to find the cheapest edge leaving a component. Example: complete graph with weight $a_i xor a_j$ (XOR MST), solved with a binary trie per round.
- Problems where "find the minimum edge from a set to the rest" is a data-structure query (segment tree, trie, or nearest neighbor), so Kruskal's sorted edge list is not available.
- Parallel or offline settings, since all components pick their edge independently within a round.

*Tricks.*
- *Tie-breaking:* compare edges by $(w, "id")$, not only by $w$. With equal weights, components could otherwise pick edges that form a cycle. The DSU check in `unite` also guards against this.
- If `comps` does not decrease in a round, the graph is disconnected, so stop and report a forest.
- Compare to the other two: Kruskal needs sorted edges, Prim needs a heap or adjacency structure, and Borůvka needs only a "cheapest outgoing edge" query per component.