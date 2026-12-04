#set text(size: 10pt)
#set par(justify: true)

// Code listings are read from the code*.cpp files placed next to this .typ file.
#show raw.where(block: true): set text(size: 7.5pt)
#let code(file, caption) = [
  _Code: #caption (#raw(file))_
  #raw(read(file), lang: "cpp", block: true)
]

== Fundamental Graph Optimization Problems

These problems describe different ways to select vertices, edges, or groups of vertices in a graph. They are strongly connected through complement graphs, graph coloring, matching, vertex covers, and partial orders.

Unless stated otherwise, consider a simple undirected graph $G=(V,E)$ with $n=|V|$ vertices and $m=|E|$ edges.

=== Maximum Clique — $omega(G)$

*Concept.* A clique is a subset of vertices in which every pair of distinct vertices is connected by an edge. The maximum clique is the largest such subset, and its size is denoted by $omega(G)$.

For example, if vertices $1,2,3$ form a triangle, then ${1,2,3}$ is a clique of size $3$. If no larger clique exists:

$ omega(G)=3 $

*Important distinction.* A *maximal clique* cannot be extended by adding another vertex, whereas a *maximum clique* has the largest possible size in the entire graph. There can be multiple maximal cliques with different sizes.

*How to compute.*

- *Brute force:* Enumerate all subsets and check whether every pair is adjacent.
- *Backtracking:* Build a clique incrementally, considering only vertices adjacent to all vertices already selected.
- *Bron--Kerbosch:* Enumerate maximal cliques using recursive search and pivoting. The largest one is the maximum clique.
- *Branch and bound:* Use upper bounds, often obtained through greedy coloring, to prune branches that cannot improve the current answer.

*Complexity.* The problem is NP-hard in general graphs. Brute force takes $O(2^n(n+m))$ with a suitable representation. Bitsets and branch-and-bound are commonly used for small and moderate $n$.

*Typical problems and solution approach.*

- *Largest group of mutually compatible objects:* Connect two vertices if their corresponding objects are compatible. Find the maximum clique.
- *Largest complete subgraph:* Build the graph from the given relationships and use backtracking with bitsets.
- *Find whether a clique of size $k$ exists:* Search for a clique of size at least $k$, pruning whenever fewer than $k$ candidates remain.

*Use when:* Every pair in the selected group must satisfy a relationship. Examples include finding the largest group of mutually connected people or the largest set of mutually compatible objects.

#code("code1.cpp", [Bron--Kerbosch with bitmasks and pivoting, $n <= 40$ (Codeforces 1105E; solved on the complement graph)])

#code("code3.cpp", [KACTL branch and bound with greedy coloring, $n approx 100$--$150$ (returns the clique itself)])

#code("code2.cpp", [Counting all cliques, meet in the middle, $n <= 42$])

#code("code4.cpp", [Split graph check: clique $A$ plus independent set $B$, using the degree sequence])

=== Maximum Independent Set — $alpha(G)$

*Concept.* An independent set is a subset of vertices in which no two vertices are adjacent. The maximum independent set is the largest such subset, and its size is denoted by $alpha(G)$.

For example, if vertices $1$ and $4$ are not connected, then ${1,4}$ is an independent set.

If no independent set contains more than two vertices:

$ alpha(G)=2 $

*Relation with the complement.* The complement graph $bar G$ contains exactly the edges missing from $G$. Therefore, two vertices are adjacent in $bar G$ if and only if they are not adjacent in $G$.

An independent set in $G$ is exactly a clique in $bar G$:

$ alpha(G)=omega(bar G) $

*Relation with vertex cover.* A vertex cover is a set of vertices that touches every edge. A set $S$ is independent if and only if $V\\S$ is a vertex cover.

Consequently:

$ alpha(G)+tau(G)=n $

*How to compute.*

- *General graphs:* Use maximum clique algorithms on the complement graph, or exact branching and bitmask DP.
- *Bipartite graphs:* Use König's theorem and maximum matching:

$ alpha(G)=n-nu(G) $

The actual independent set can be recovered from a minimum vertex cover.

*Complexity.* NP-hard in general graphs. Polynomial-time solvable in bipartite graphs using maximum matching.

*Typical problems and solution approach.*

- *Select the maximum number of tasks with no conflicts:* Create an edge between two conflicting tasks. Find a maximum independent set.
- *Choose the maximum number of people who can attend simultaneously:* Connect two people if they cannot both attend. Find an independent set.
- *Choose the maximum number of vertices with no edges between them in a bipartite graph:* Find a maximum matching and recover the independent set from the alternating-path construction.

*Use when:* You need the largest group of mutually non-conflicting objects.

#code("code5.cpp", [Exact maximum independent set by branching on bitmasks, about $O(1.38^n)$, $n <= 60$ (the minimum vertex cover is the complement)])

For the bipartite case, see the König implementation in the next section (`code6.cpp`).

=== Minimum Vertex Cover — $tau(G)$

*Concept.* A vertex cover is a subset of vertices such that every edge has at least one endpoint in the subset. The minimum vertex cover is the smallest such subset, and its size is denoted by $tau(G)$.

For example, consider:

$ E={(1,2),(1,3),(2,3),(3,4)} $

The set ${1,3}$ covers every edge, so if no single vertex covers all edges:

$ tau(G)=2 $

*Relation with independent set.* The complement of a vertex cover is an independent set, and the complement of an independent set is a vertex cover.

Therefore:

$ tau(G)=n-alpha(G) $

*How to compute.*

- *General graphs:* Minimum vertex cover is NP-hard. Use branching, bitmask DP, or maximum independent set algorithms.
- *Bipartite graphs:* Apply König's theorem:

$ tau(G)=nu(G) $

To recover an actual minimum vertex cover, start from all unmatched left-side vertices and traverse alternating paths:
  - From left to right, follow unmatched edges.
  - From right to left, follow matched edges.

Let $Z_L$ and $Z_R$ be the reached vertices in the two partitions. The minimum vertex cover is:

$ C=(L\\Z_L) union Z_R $

*Complexity.* NP-hard in general graphs. In bipartite graphs, Hopcroft--Karp gives $O(E sqrt(V))$ for the matching, followed by a linear traversal to recover the cover.

*Typical problems and solution approach.*

- *Place the minimum number of cameras to monitor every connection:* Vertices represent camera positions and edges represent connections that must be monitored. Find a minimum vertex cover.
- *Select the minimum number of workers so that every task pair has a selected worker:* Model the task relationships as edges and solve vertex cover.
- *Minimum number of selected vertices covering all edges in a bipartite graph:* Find a maximum matching, then recover the cover using alternating paths.

*Use when:* You need to select the fewest vertices so that every edge is covered.

#code("code6.cpp", [Kuhn matching + König: minimum vertex cover and maximum independent set in a bipartite graph])

=== Maximum Matching — $nu(G)$

*Concept.* A matching is a subset of edges in which no two edges share an endpoint. A maximum matching is a matching containing the largest possible number of edges, and its size is denoted by $nu(G)$.

For example:

$ M={(1,2),(3,4)} $

is a matching because the two edges do not share any vertex.

If no matching contains more than two edges:

$ nu(G)=2 $

*Augmenting paths.* An augmenting path is a path whose edges alternate between edges outside and inside the current matching, starting and ending at unmatched vertices.

Flipping the status of all edges along this path increases the matching size by one.

By Berge's theorem:

$ M "is maximum" arrow.l.r "no augmenting path exists" $

*How to compute.* The algorithm depends on the graph type:

- *Bipartite — Kuhn:* Repeatedly search for augmenting paths using DFS. Complexity: $O(V dot E)$.
- *Bipartite — Hopcroft--Karp:* Find multiple shortest augmenting paths in each phase. Complexity: $O(E sqrt(V))$.
- *General undirected graph — Edmonds' Blossom:* Handles odd cycles using blossom contraction and expansion. A common implementation runs in $O(V^3)$.

*Typical problems and solution approach.*

- *Assign workers to jobs:* Create a bipartite graph, connecting a worker to every job they can perform. Find a maximum matching.
- *Maximum number of students assigned to distinct projects:* Students form one partition and projects the other. An edge represents eligibility.
- *Maximum number of non-overlapping pairs:* Connect two objects if they can be paired, then find a maximum matching.
- *Pair vertices in a general graph where odd cycles exist:* Use Blossom instead of ordinary bipartite matching.

*Use when:* You need to pair as many compatible objects as possible, with each object appearing in at most one pair.

Kuhn's algorithm is inside `code6.cpp` (above). Hopcroft--Karp is in the other section of the book.

#code("code7.cpp", [Edmonds' Blossom, maximum matching in a general graph, $O(V^3)$])

=== Minimum Edge Cover — $rho(G)$

*Concept.* An edge cover is a subset of edges such that every vertex is incident to at least one selected edge. The minimum edge cover is the smallest such subset, and its size is denoted by $rho(G)$.

For example:

$ F={(1,2),(3,4)} $

covers all four vertices. Therefore:

$ rho(G)=2 $

*Important condition.* An edge cover exists if and only if the graph has no isolated vertices.

*Relation with maximum matching.* A maximum matching covers exactly $2nu(G)$ vertices. Every unmatched vertex can be covered by adding one arbitrary incident edge.

Starting with a maximum matching and adding one edge for each unmatched vertex gives:

$ rho(G)=nu(G)+(n-2nu(G)) $

Therefore, for graphs without isolated vertices:

$ rho(G)+nu(G)=n $

or:

$ rho(G)=n-nu(G) $

*How to compute.*

1. Find a maximum matching.
2. Select every edge in the matching.
3. For each unmatched vertex, select any incident edge.

The resulting edge cover is minimum.

*Complexity.* The complexity is dominated by maximum matching. For bipartite graphs, use Hopcroft--Karp in $O(E sqrt(V))$.

*Typical problems and solution approach.*

- *Connect every person to at least one other person using the fewest relationships:* Build an undirected graph and find a minimum edge cover.
- *Cover every machine with at least one selected connection:* Find a maximum matching, then add one incident edge for each unmatched machine.
- *Determine whether an edge cover exists:* First check for isolated vertices.

*Use when:* You need the minimum number of selected edges such that every vertex participates in at least one selected edge.

#code("code8.cpp", [Minimum edge cover (Blossom matching + one extra edge per unmatched vertex)])

=== Chromatic Number — $chi(G)$

*Concept.* A proper vertex coloring assigns a color to every vertex such that adjacent vertices receive different colors. The chromatic number is the minimum number of colors required and is denoted by $chi(G)$.

For example, if vertices $1,2,3$ form a triangle, they need three different colors. If vertex $4$ is adjacent only to vertex $3$, it can reuse the color of vertex $1$ or $2$.

Therefore:

$ chi(G)=3 $

*Color classes.* All vertices receiving the same color form an independent set. A coloring with $k$ colors therefore partitions the graph into $k$ independent sets.

Since every color class contains at most $alpha(G)$ vertices:

$ chi(G)>=ceil(n/alpha(G)) $

Also, every clique needs distinct colors:

$ chi(G)>=omega(G) $

*How to compute.* Finding the chromatic number is NP-hard in general graphs.

- *Greedy coloring:* Process vertices in some order and assign the smallest available color. Fast, but not necessarily optimal.
- *Backtracking:* Test whether the graph can be colored with $k$ colors.
- *Branch and bound:* Search for the minimum number of colors using lower and upper bounds.

*Typical problems and solution approach.*

- *Assign the minimum number of time slots to conflicting exams:* Each exam is a vertex. Connect two exams if they cannot happen simultaneously. Find the chromatic number.
- *Frequency assignment:* Vertices represent transmitters and edges represent interference. Color the graph.
- *Minimum number of days to schedule conflicting events:* Construct the conflict graph and solve graph coloring.
- *Check whether two colors are enough:* Run BFS or DFS to check whether the graph is bipartite.

*Complexity.* NP-hard in general graphs. Bipartite graphs can be colored with two colors in $O(V+E)$, unless there are no edges, in which case one color suffices for a nonempty graph.

*Use when:* You need to assign the minimum number of resources, time slots, or frequencies to objects such that conflicting objects receive different assignments.

#code("code9.cpp", [Exact chromatic number by inclusion--exclusion in $O(2^n n)$, $n <= 22$, with the 1-color / 2-color (bipartite) shortcuts])

=== Clique Cover Number — $theta(G)$

*Concept.* A clique cover is a partition of the vertices into disjoint cliques. The clique cover number is the minimum number of cliques needed to partition all vertices, denoted by $theta(G)$.

For example, if ${1,2,3}$ forms a clique and vertex $4$ is outside it:

$ {1,2,3}, {4} $

is a clique cover of size $2$.

*Relation with coloring.* A clique in $G$ is an independent set in the complement graph $bar G$.

Therefore, partitioning the vertices of $G$ into cliques is equivalent to coloring $bar G$:

$ theta(G)=chi(bar G) $

*How to compute.* Construct the complement graph and find its chromatic number. Since graph coloring is NP-hard in general, clique cover is also NP-hard.

*Typical problems and solution approach.*

- *Partition people into the minimum number of fully compatible groups:* Connect two people if they are compatible. Find a minimum clique cover.
- *Partition tasks into groups where every pair is compatible:* Construct the compatibility graph and color its complement.
- *Partition a small graph into the fewest cliques:* Use bitmask DP or backtracking to find a minimum clique partition.

*Complexity.* NP-hard in general graphs. For small $n$, bitmask DP and backtracking are common exact solutions.

*Use when:* You need to partition all vertices into the minimum number of groups where every pair inside a group is connected.

#code("code10.cpp", [Clique cover number = chromatic number of the complement graph])

=== Partially Ordered Sets (POSETs)

*Concept.* A partially ordered set is a set $P$ equipped with a relation $<=$ satisfying three properties:

- *Reflexivity:* $a<=a$ for every $a in P$.
- *Antisymmetry:* If $a<=b$ and $b<=a$, then $a=b$.
- *Transitivity:* If $a<=b$ and $b<=c$, then $a<=c$.

Unlike a total order, a partial order does not require every pair of elements to be comparable.

Two elements are comparable if $a<=b$ or $b<=a$. Otherwise, they are incomparable.

*Chain.* A chain is a subset in which every pair of elements is comparable. Its elements can be arranged in an increasing order.

*Antichain.* An antichain is a subset in which every pair of distinct elements is incomparable.

*Height and width.*

- The *height* $h(P)$ is the maximum size of a chain.
- The *width* $w(P)$ is the maximum size of an antichain.

*Example.* Consider the divisibility relation on:

$ P={1,2,3,6,12} $

where $a<=b$ means that $a$ divides $b$.

A maximum chain is:

$ 1<2<6<12 $

Thus:

$ h(P)=4 $

A maximum antichain is:

$ {2,3} $

because neither element divides the other.

Thus:

$ w(P)=2 $

*How to model a POSET as a DAG.*

Create a directed edge $u->v$ whenever $u<v$. Since the relation is transitive and antisymmetric, the resulting graph is a DAG.

In many problems, it is sufficient to add only the direct relationships and use reachability to determine comparability. For Dilworth's matching construction, however, the bipartite edges must represent all strict comparable pairs, including those reachable through multiple DAG edges.

*Typical problems and solution approach.*

- *Divisibility chains:* Connect $a$ to $b$ when $a$ divides $b$ and $a<b$.
- *Containment relationships:* Connect one object to another if it is strictly contained in it.
- *Subsequence ordering:* Define $a<b$ when sequence $a$ can be embedded as a subsequence of sequence $b$.
- *Prerequisite relationships:* Model dependencies using a DAG and identify comparable or incomparable elements.

*Use when:* The problem involves ordering, containment, divisibility, subsequences, or dependencies, but not every pair of elements must be comparable.

=== Dilworth's Theorem

*Concept.* Dilworth's theorem states that the minimum number of chains needed to partition a finite POSET equals the size of its maximum antichain.

$ "minimum chain partition"=w(P) $

In other words, if the largest antichain contains $k$ elements, then the entire POSET can be partitioned into exactly $k$ chains.

*Idea.* Transform the POSET into a bipartite graph and solve maximum matching.

Create two copies of every element:

- Left side: $u_L$ for every element $u$.
- Right side: $u_R$ for every element $u$.

Add an edge:

$ u_L -> v_R quad "if" quad u<v $

where $u<v$ means that $u$ is strictly smaller than $v$ in the partial order.

Find a maximum bipartite matching of size $M$.

Then:

$ w(P)=n-M $

*Why does it work?*

Initially, every element forms its own chain, so there are $n$ chains.

Whenever we match $u_L$ with $v_R$, we connect $u$ to $v$ in a chain. Every matched edge reduces the number of separate chains by one.

Since the relation is acyclic, these connections cannot create cycles. The resulting collection of chains is a valid chain partition.

A maximum matching minimizes the number of chains. By Dilworth's theorem, this minimum equals the maximum antichain size.

*How to recover the chains.*

After finding the matching:

1. For every matched pair $(u_L,v_R)$, set $"nxt"[u]=v$.
2. For every matched pair $(u_L,v_R)$, set $"prev"[v]=u$.
3. Every vertex with no predecessor is the beginning of a chain.
4. Follow the $"nxt"$ pointers to reconstruct each chain.

*Complexity.* Constructing the bipartite graph takes $O(n^2)$ if all comparable pairs are checked. Hopcroft--Karp takes $O(E sqrt(V))$ on the resulting bipartite graph.

*Typical problems and solution approach.*

- *Minimum number of increasing subsequences needed to partition an array:* Define the order between elements by their positions and values, then construct the corresponding POSET and apply Dilworth.
- *Minimum number of nested sequences:* Define comparability using the containment relation and find a minimum chain decomposition.
- *Maximum number of mutually incomparable objects:* Build the bipartite graph, find maximum matching $M$, and answer $n-M$.
- *Minimum number of chains covering all elements:* Apply the same matching construction and recover chains using predecessor and successor pointers.

*Use when:* You need the minimum number of ordered sequences covering all elements, or the maximum number of mutually incomparable elements.

#code("code11.cpp", [Dilworth: transitive closure with bitsets, Kuhn matching, chain recovery])

=== Mirsky's Theorem

*Concept.* Mirsky's theorem is the dual of Dilworth's theorem.

It states that the minimum number of antichains needed to partition a finite POSET equals the size of its maximum chain.

$ "minimum antichain partition"=h(P) $

*Idea.* Compute the height of the POSET, then partition its elements according to their longest-chain levels.

Define:

$ "level"(v)=1+max_(u<v) "level"(u) $

If there is no predecessor $u<v$, then:

$ "level"(v)=1 $

All vertices with the same level form an antichain.

Indeed, if $u<v$, then $"level"(v)>"level"(u)$, so two comparable vertices cannot belong to the same level.

The number of distinct levels is exactly the maximum chain length:

$ "minimum antichain partition"=h(P) $

*How to compute.*

1. Build the DAG representing the partial order.
2. Topologically sort the vertices.
3. Process vertices in topological order.
4. For every edge $u->v$, update:

$ "level"(v)=max("level"(v),"level"(u)+1) $

5. Group vertices having the same level.

The answer is the maximum level.

*Complexity.* $O(V+E)$ on a DAG containing the direct order relationships. If the input represents a relation that requires computing additional comparabilities, that preprocessing must also be considered.

*Typical problems and solution approach.*

- *Minimum number of parallel rounds for dependent tasks:* Tasks that depend on one another cannot be in the same round. Compute the longest dependency chain and group tasks by their longest-chain levels.
- *Partition objects into the minimum number of incomparable groups:* Compute longest-chain levels using topological DP.
- *Find the minimum number of layers for a dependency DAG:* The answer is the length of the longest directed path measured in vertices.

*Use when:* You need to partition a POSET into the minimum number of antichains, or schedule dependent tasks into the minimum number of parallel rounds.

#code("code12.cpp", [Mirsky: longest-chain levels with Kahn's topological sort, $O(V+E)$])

=== Hall's Marriage Theorem

*Concept.* Consider a bipartite graph $G=(L,R,E)$. We want to find a matching that matches every vertex in $L$ to a distinct vertex in $R$.

For a subset $S subset.eq L$, define its neighborhood:

$ N(S)={v in R : exists u in S,\ (u,v) in E} $

It contains all right-side vertices connected to at least one vertex in $S$.

*Hall's Theorem.* A matching saturating every vertex of $L$ exists if and only if:

$ forall S subset.eq L, |N(S)|>=|S| $

In other words, every subset of left-side vertices must collectively have enough distinct neighbors to match all of them.

If $|L|=|R|$, this condition guarantees a perfect matching, which matches every vertex on both sides.

*Why does it work?*

Suppose a matching covers every vertex in $L$.

For any subset $S subset.eq L$, every vertex in $S$ must be matched to a different vertex in $N(S)$.

Therefore:

$ |N(S)|>=|S| $

Hall's theorem states that this necessary condition is also sufficient.

*Example.*

Suppose:

$ L={A,B,C}, quad R={1,2,3} $

and the edges are:

- $A$ is connected to $1$ and $2$.
- $B$ is connected to $2$.
- $C$ is connected to $2$ and $3$.

A valid perfect matching is:

$ M={(A,1),(B,2),(C,3)} $

However, suppose both $B$ and $C$ are connected only to vertex $2$. Taking $S={B,C}$ gives:

$ |N(S)|=1<2=|S| $

Therefore, a matching covering every vertex in $L$ is impossible.

*How to compute.*

Hall's theorem is primarily a characterization of whether a matching saturating one side exists.

To actually find the matching:

- Use Kuhn's algorithm in $O(V dot E)$.
- Use Hopcroft--Karp in $O(E sqrt(V))$.

To prove that no such matching exists, it is sufficient to exhibit a subset $S$ for which:

$ |N(S)|<|S| $

*Typical problems and solution approach.*

- *Assign every worker to a distinct job:* Workers form $L$, jobs form $R$, and edges represent eligibility. Check Hall's condition or run bipartite matching.
- *Assign every student to a distinct project:* Build the eligibility graph and find a matching saturating the students.
- *Determine whether a perfect assignment exists:* If both partitions have equal size, find a matching of size $|L|$.
- *Prove that an assignment is impossible:* Find a subset of workers or students whose neighborhood is too small.
- *Assign distinct representatives to sets:* Each set is a left-side vertex, each possible representative is a right-side vertex, and an edge indicates membership.

*Use when:* Every element on one side must be assigned a distinct compatible element on the other side.

#code("code13.cpp", [Hall checker: saturating matching, or a violating set $S$ with $|N(S)|<|S|$ found by an alternating BFS])

=== Relations and Identities

The following identities are particularly useful because they allow one graph optimization problem to be transformed into another.

*1. Complement graph identities.*

An independent set in $G$ is a clique in $bar G$, and vice versa:

$ alpha(G)=omega(bar G) $

$ omega(G)=alpha(bar G) $

A clique partition in $G$ is a coloring of $bar G$:

$ theta(G)=chi(bar G) $

*2. Independent set and vertex cover.*

A set is independent if and only if its complement is a vertex cover:

$ alpha(G)+tau(G)=n $

*3. Matching and edge cover.*

For graphs without isolated vertices:

$ nu(G)+rho(G)=n $

*4. König's theorem — bipartite graphs.*

For every bipartite graph, the maximum matching size equals the minimum vertex cover size:

$ nu(G)=tau(G) $

Combining this with the independent set identity:

$ alpha(G)=n-tau(G)=n-nu(G) $

Consequently:

$ alpha(G)+nu(G)=n $

This is particularly useful because maximum matching, minimum vertex cover, and maximum independent set can all be solved in polynomial time in bipartite graphs.

*5. Coloring bounds.*

Every clique requires distinct colors, and every color class is an independent set:

$ omega(G)<=chi(G)<=n $

$ chi(G)>=ceil(n/alpha(G)) $

*6. Dilworth's theorem.*

For a finite POSET:

$ "minimum chain partition"="maximum antichain" $

Using the bipartite matching construction:

$ w(P)=n-nu(B) $

where $B$ is the constructed bipartite graph.

*7. Mirsky's theorem.*

For a finite POSET:

$ "minimum antichain partition"="maximum chain" $

Equivalently:

$ "minimum antichain partition"=h(P) $

*8. Hall's theorem.*

A bipartite graph has a matching saturating its left partition if and only if:

$ forall S subset.eq L, |N(S)|>=|S| $

Hall's theorem characterizes the existence of a matching, while König's theorem relates the size of a maximum matching to the size of a minimum vertex cover.

=== Summary Table

#table(
  columns: (1fr, 2.1fr, 2.5fr, 1.2fr),
  align: (left, left, left, left),
  [*Quantity / Theorem*], [*Meaning*], [*Main approach*], [*Code*],
  [$omega(G)$], [Maximum clique], [Backtracking / Branch and bound], [`code1`, `code3`],
  [$alpha(G)$], [Maximum independent set], [Maximum clique in complement], [`code5`, `code6`],
  [$tau(G)$], [Minimum vertex cover], [$n-alpha(G)$; matching if bipartite], [`code5`, `code6`],
  [$nu(G)$], [Maximum matching], [Kuhn / Hopcroft--Karp / Blossom], [`code6`, `code7`],
  [$rho(G)$], [Minimum edge cover], [$n-nu(G)$, no isolated vertices], [`code8`],
  [$chi(G)$], [Chromatic number], [Greedy / Backtracking / Branch and bound], [`code9`],
  [$theta(G)$], [Minimum clique cover], [$chi(bar G)$], [`code10`],
  [Dilworth], [Minimum chain partition], [Maximum matching in a constructed bipartite graph], [`code11`],
  [Mirsky], [Minimum antichain partition], [Longest chain / DAG DP], [`code12`],
  [Hall], [Matching saturating one side], [Neighborhood condition / Bipartite matching], [`code13`],
  [König], [Matching = Vertex cover], [Maximum bipartite matching], [`code6`]
)

=== How to Recognize the Problem

- Largest subset where everyone is connected to everyone: *Maximum Clique*.
- Largest subset with no conflicts: *Maximum Independent Set*.
- Remove the fewest vertices to eliminate every edge: *Minimum Vertex Cover*.
- Pair as many compatible objects as possible: *Maximum Matching*.
- Select the fewest edges to touch every vertex: *Minimum Edge Cover*.
- Assign the minimum number of colors to conflicting vertices: *Graph Coloring*.
- Partition vertices into the fewest mutually connected groups: *Clique Cover*.
- Partition elements into the fewest increasing sequences: *Dilworth*.
- Partition elements into the fewest incomparable groups: *Mirsky*.
- Assign every object on one side to a distinct compatible object: *Hall / Bipartite Matching*.

=== Competitive Programming Tricks

- Always check whether the graph is bipartite before choosing a matching or vertex-cover algorithm. König's theorem gives powerful polynomial-time reductions.
- When dealing with independent sets, consider taking the complement graph and solving maximum clique.
- When dealing with clique covers, consider graph coloring on the complement.
- For minimum edge cover, check for isolated vertices before applying $rho(G)=n-nu(G)$.
- For small $n$, bitmask representations make adjacency checks, subset enumeration, and exact DP much faster.
- Do not confuse maximum with maximal: maximal means locally non-extendable, while maximum means globally largest.
- When a problem involves divisibility, subsequences, containment, or prerequisites, check whether the relation forms a POSET.
- For Dilworth, remember that the bipartite graph must include every strict comparable pair, not only the direct edges of the original DAG.
- For Mirsky, longest-path DP on a DAG gives the minimum number of antichains needed.
- For Hall, look for a subset of one partition whose neighborhood is too small. This is often the key to proving that a perfect assignment is impossible.
- Remember that the complement graph has the same vertices but contains exactly the missing edges of the original graph.