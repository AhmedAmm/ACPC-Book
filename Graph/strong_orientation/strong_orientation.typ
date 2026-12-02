#set text(size: 10pt)
#set par(justify: true)

== Strong Orientation

*Concept.* Given an undirected graph, a _strong orientation_ assigns a direction to every edge so that the resulting directed graph is strongly connected (every vertex can reach every other).

*Existence (Robbins' theorem).* A connected undirected graph has a strong orientation $arrow.l.r.double$ it is *2-edge-connected* (has no bridges). A bridge can only be crossed one way, so it always breaks strong connectivity.

*Construction.* Run one DFS:
- tree edges $arrow.r$ oriented from parent to child (downward),
- back edges $arrow.r$ oriented from descendant to ancestor (upward).

Every vertex can go down the tree and climb back up through a back edge, so all vertices can reach the root and the root can reach all vertices. Each edge is handled once, so the complexity is $O(n + m)$.

*Applications.*
- Check whether a graph can be oriented strongly (detect bridges first; any bridge means the answer is no).
- Problems of the form "orient all edges so that the graph stays strongly connected / every vertex reaches the root".
- If bridges exist: contract each 2-edge-connected component. The bridge tree is a tree, and each component can be oriented strongly on its own, so bridges are the only edges where the direction matters.

*Trick.* In the DFS, skip only the parent _edge_ (by edge id), not the parent vertex, so multi-edges are handled correctly. A doubled edge is not a bridge, and it counts as a back edge.