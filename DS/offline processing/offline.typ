== Offline Query Patterns

=== Sweep by one endpoint

If queries can be reordered, sort them by a coordinate such as the right endpoint and maintain the summary for the current prefix. A Fenwick tree with one marker at each value's latest occurrence answers offline distinct-count queries in $O((n+q) log n)$; the existing Fenwick section gives that pattern.

=== Parallel binary search

Use it when each query asks for the earliest update time at which a monotone predicate becomes true. Binary-search all answers together: bucket unresolved queries by midpoint, replay updates in time order with a fresh DSU or other state, and test the bucketed queries. This shares each replay across many binary searches.

*Use it for:* first time two vertices become connected as edges are added, first time a component reaches a size threshold, or earliest prefix satisfying a range-count condition. It requires an offline query set and a predicate that stays true after becoming true.

=== DSU for activated array positions

Activate positions offline, union each active position with its active neighbors, and maintain each component's size, endpoints, or aggregate. This answers longest active run, maximum segment under a threshold, and reverse-time deletion queries. It works because array components are contiguous.

=== Complexity

For $T$ updates and $q$ queries, parallel binary search takes $O(log(T+1))$ replays. With DSU, each replay costs $O((n+T+q) alpha(n))$. Offline sweeps typically reduce one query dimension to a maintained prefix.

=== Example: earliest connectivity time

#raw(read("code.cpp"), lang: "cpp", block: true)
