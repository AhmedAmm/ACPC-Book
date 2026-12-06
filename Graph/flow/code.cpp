// Represents one directed edge in the residual graph.
// Every real edge is stored together with its reverse edge (cap = 0),
// so that flow can be "undone" later.
struct FlowEdge {
    int v, u;            // v = tail (where the edge starts), u = head (where it points to): v -> u
    long long cap;       // maximum capacity of this edge (fixed, never changes)
    long long flow = 0;  // current flow pushed through this edge
                         //   residual capacity = cap - flow
                         //   for a reverse edge, flow is negative (= -flow of its twin)

    FlowEdge(int v, int u, long long cap) : v(v), u(u), cap(cap) {}
};

struct Dinic {
    const long long flow_inf = 1e18;  // "infinity": initial amount we try to push from s in dfs

    vector<FlowEdge> edges;           // all edges (real + reverse), stored in pairs:
                                      //   edges[i] and edges[i ^ 1] are twins
                                      //   (even index = real edge, odd index = its reverse)
    vector<vector<int>> adj;          // adjacency list: adj[v] = indices (into `edges`)
                                      //   of every edge leaving vertex v

    int n, m = 0;                     // n = number of vertices
                                      // m = number of edges stored so far (counting reverses),
                                      //     also the index where the next edge will be inserted
    int s, t;                         // s = source vertex, t = sink vertex

    vector<int> level;                // level[v] = BFS distance from s to v in the residual graph
                                      //   (-1 = unreachable). Builds the "level graph":
                                      //   dfs only moves from level k to level k+1
    vector<int> ptr;                  // ptr[v] = index of the next edge of v to try in dfs
                                      //   ("current arc" optimization): edges already
                                      //   saturated/useless in this phase are skipped forever
    queue<int> q;                     // queue used by the BFS that builds `level`

    Dinic(int n, int s, int t) : n(n), s(s), t(t) {
        adj.resize(n);
        level.resize(n);
        ptr.resize(n);
    }

    // Adds a directed edge v -> u with capacity cap
    // (plus its reverse edge u -> v with capacity 0).
    void add_edge(int v, int u, long long cap) {
        edges.emplace_back(v, u, cap);   // real edge at index m
        edges.emplace_back(u, v, 0);     // reverse edge at index m + 1
        adj[v].push_back(m);             // v can use the real edge
        adj[u].push_back(m + 1);         // u can use the reverse edge (to cancel flow)
        m += 2;
    }

    // BFS: computes level[] from s using only edges with residual capacity > 0.
    // Returns true if t is reachable (i.e., an augmenting path still exists).
    bool bfs() {
        while (!q.empty()) {
            int v = q.front();           // v = current vertex being expanded
            q.pop();
            for (int id: adj[v]) {       // id = index of an edge leaving v
                if (edges[id].cap == edges[id].flow)
                    continue;            // edge is saturated (no residual capacity)
                if (level[edges[id].u] != -1)
                    continue;            // neighbor already has a level
                level[edges[id].u] = level[v] + 1;  // neighbor is one step further from s
                q.push(edges[id].u);
            }
        }
        return level[t] != -1;           // t reached => more flow is possible
    }

    // DFS: tries to push up to `pushed` units from v to t along the level graph.
    // Returns the amount actually pushed (0 if blocked).
    //   v      = current vertex
    //   pushed = bottleneck (minimum residual capacity) along the path so far
    long long dfs(int v, long long pushed) {
        if (pushed == 0)
            return 0;                    // nothing can pass, stop
        if (v == t)
            return pushed;               // reached the sink: this much flow gets through
        for (int &cid = ptr[v]; cid < (int) adj[v].size(); cid++) {
            // cid = reference to ptr[v]: advancing it permanently skips dead edges
            int id = adj[v][cid];        // id = edge index in `edges`
            int u = edges[id].u;         // u = vertex this edge leads to
            if (level[v] + 1 != level[u])
                continue;                // only follow edges going exactly one level deeper
            long long tr = dfs(u, min(pushed, edges[id].cap - edges[id].flow));
            // tr = flow successfully pushed through the rest of the path from u
            if (tr == 0)
                continue;                // dead end through this edge, try the next one
            edges[id].flow += tr;        // use up capacity on the forward edge
            edges[id ^ 1].flow -= tr;    // give residual capacity to the reverse edge
            return tr;
        }
        return 0;                        // no edge from v leads to t anymore
    }

    // Computes the maximum flow from s to t.
    long long flow() {
        long long f = 0;                 // f = total flow found so far (the answer)
        while (true) {
            fill(level.begin(), level.end(), -1);  // reset levels for a new phase
            level[s] = 0;                // source is at level 0
            q.push(s);
            if (!bfs())
                break;                   // t unreachable => no augmenting path, we're done
            fill(ptr.begin(), ptr.end(), 0);       // reset current-arc pointers
            while (long long pushed = dfs(s, flow_inf)) {
                f += pushed;             // pushed = flow of one augmenting path found
            }                            // repeat until the level graph is blocked
        }
        return f;
    }

    // Returns the min-cut partition after flow() has been run.
    // Does a BFS from s through edges that still have residual capacity.
    vector<int> get_cut() {
        vector<int> visited(n, 0);       // visited[v] = 1 if v is reachable from s in the
                                         //   residual graph (S side), 0 otherwise (T side)
        queue<int> qq;                   // separate queue so we don't disturb member `q`

        qq.push(s);
        visited[s] = 1;

        while (!qq.empty()) {
            int v = qq.front();          // current vertex
            qq.pop();
            for (int id: adj[v]) {
                int u = edges[id].u;     // neighbor through this edge
                // only cross edges that still have residual capacity
                if (!visited[u] && edges[id].cap > edges[id].flow) {
                    visited[u] = 1;
                    qq.push(u);
                }
            }
        }

        // visited[v] == 1  → S side
        // visited[v] == 0  → T side
        // The min cut edges are those going from an S-side vertex to a T-side vertex
        // (and they are all saturated).
        return visited;
    }
};




