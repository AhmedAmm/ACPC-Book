using T = long long;
const T inf = 1ll << 61;

struct MCMF {
    struct edge {
        int u, v;   // edge goes FROM u TO v
        T cap;      // remaining (residual) capacity
        T cost;     // cost per unit of flow (may be negative)
        int id;     // user id of the edge (-1 for reverse edges / unnamed)
        edge(int _u, int _v, T _cap, T _cost, int _id) {
            u = _u;
            v = _v;
            cap = _cap;
            cost = _cost;
            id = _id;
        }
    };

    int n, s, t, mxid;      // n: nodes, s: source, t: sink, mxid: largest edge id used
    T flow, cost;           // total flow pushed so far, total cost so far
    vector<vector<int>> g;  // g[u] = indices (into e) of all edges leaving u (forward AND reverse)
    vector<edge> e;         // edges are stored in PAIRS:
    //   e[2k]   = original forward edge (cap = c, cost = +w)   -> EVEN index
    //   e[2k+1] = its reverse edge      (cap = 0, cost = -w)   -> ODD index
    // partner of edge i is always (i ^ 1).
    // e[i^1].cap == amount of flow currently on forward edge e[i]
    vector<T> d, potential, flow_through;
    // d: shortest distance in Dijkstra
    // potential: Johnson potentials (keep reduced costs non-negative)
    // flow_through[id]: final flow on the user edge with that id
    vector<int> par;        // par[v] = index of the edge used to reach v in the shortest path tree
    bool neg;               // true if some edge has negative cost (needs Bellman-Ford first)

    MCMF() {}
    MCMF(int _n) { // 0-based indexing
        n = _n + 10;
        g.assign(n, vector<int> ());
        neg = false;
        mxid = 0;
    }

    void add_edge(int u, int v, T cap, T cost, int id = -1, bool directed = true) {
        if(cost < 0) neg = true;
        g[u].push_back(e.size());
        e.push_back(edge(u, v, cap, cost, id));      // forward edge (even index)
        g[v].push_back(e.size());
        e.push_back(edge(v, u, 0, -cost, -1));       // reverse edge (odd index)
        mxid = max(mxid, id);
        if(!directed) add_edge(v, u, cap, cost, -1, true);
    }

    bool dijkstra() {
        par.assign(n, -1);
        d.assign(n, inf);
        priority_queue<pair<T, T>, vector<pair<T, T>>, greater<pair<T, T>> > q;
        d[s] = 0;
        q.push(pair<T, T>(0, s));
        while (!q.empty()) {
            int u = q.top().second;
            T nw = q.top().first;
            q.pop();
            if(nw != d[u]) continue;
            for (int i = 0; i < (int)g[u].size(); i++) {
                int id = g[u][i];
                int v = e[id].v;
                T cap = e[id].cap;
                T w = e[id].cost + potential[u] - potential[v]; // reduced cost (>= 0)
                if (d[u] + w < d[v] && cap > 0) {
                    d[v] = d[u] + w;
                    par[v] = id;   // remember which edge reached v
                    q.push(pair<T, T>(d[v], v));
                }
            }
        }
        for (int i = 0; i < n; i++) {
            if (d[i] < inf) d[i] += (potential[i] - potential[s]);
        }
        for (int i = 0; i < n; i++) {
            if (d[i] < inf) potential[i] = d[i];
        }
        return d[t] != inf; // for max flow min cost
        // return d[t] <= 0; // for min cost flow
    }

    // Walks back from v to s using par[], finds the bottleneck, then pushes it.
    T send_flow(int v, T cur) {
        if(par[v] == -1) return cur;
        int id = par[v];
        int u = e[id].u;
        T w = e[id].cost;
        T f = send_flow(u, min(cur, e[id].cap));
        cost += f * w;
        e[id].cap -= f;        // use up capacity on the edge
        e[id ^ 1].cap += f;    // reverse edge gains capacity == flow on this edge
        return f;
    }

    //returns {maxflow, mincost}
    pair<T, T> solve(int _s, int _t, T goal = inf) {
        s = _s;
        t = _t;
        flow = 0, cost = 0;
        potential.assign(n, 0);
        if (neg) {
            // Bellman-Ford to find starting potentials when negative costs exist.
            // (If the starting graph is a DAG, a DP in O(V + E) works too.)
            d.assign(n, inf);
            d[s] = 0;
            bool relax = true;
            for (int i = 0; i < n && relax; i++) {
                relax = false;
                for (int u = 0; u < n; u++) {
                    for (int k = 0; k < (int)g[u].size(); k++) {
                        int id = g[u][k];
                        int v = e[id].v;
                        T cap = e[id].cap, w = e[id].cost;
                        if (d[v] > d[u] + w && cap > 0) {
                            d[v] = d[u] + w;
                            relax = true;
                        }
                    }
                }
            }
            for(int i = 0; i < n; i++) if(d[i] < inf) potential[i] = d[i];
        }
        while (flow < goal && dijkstra()) flow += send_flow(t, goal - flow);
        flow_through.assign(mxid + 10, 0);
        for (int u = 0; u < n; u++) {
            for (auto v : g[u]) {
                if (e[v].id >= 0) flow_through[e[v].id] = e[v ^ 1].cap;
            }
        }
        return make_pair(flow, cost);
    }

    // ------------------------------------------------------------------
    // PATH DECOMPOSITION (works for ANY capacity and ANY cost)
    //
    // Call AFTER solve(). Splits the flow into s -> t paths.
    // Returns a list of {amount, path}: `amount` units of flow travel together
    // along `path` (vertices from s to t). Amounts add up to `need` (<= total flow).
    //
    // How it works:
    //   * The flow on original edge e[i] (i even) is e[i ^ 1].cap.
    //   * We copy those values into fl[] so the residual graph is NOT modified.
    //   * Repeat: BFS from s over edges with fl > 0 to find one path to t,
    //     take the bottleneck f = min(fl along the path), subtract f on each edge,
    //     record {f, path}.
    //   * Leftover flow cycles (e.g. zero-cost cycles) are never reached by the
    //     s -> t search, so they are safely ignored.
    // At most m paths are produced, because each round zeroes at least one edge.
    // ------------------------------------------------------------------
    vector<pair<T, vector<int>>> decompose(T need) {
        int m = e.size();
        vector<T> fl(m, 0);                       // fl[i] = remaining flow on ORIGINAL edge i
        for (int i = 0; i < m; i += 2) fl[i] = e[i ^ 1].cap;  // even index only = original edges

        vector<pair<T, vector<int>>> res;
        T done = 0;                               // how much flow is already assigned to paths

        while (done < need) {
            vector<int> pedge(n, -1);             // pedge[v] = edge used to enter v in the BFS
            vector<bool> vis(n, false);
            queue<int> q;
            q.push(s);
            vis[s] = true;

            while (!q.empty() && !vis[t]) {
                int u = q.front(); q.pop();
                for (int ei : g[u]) {
                    if (ei & 1) continue;         // odd index = reverse edge, skip (works for any cost)
                    if (fl[ei] <= 0) continue;    // no flow left on this edge
                    int v = e[ei].v;
                    if (vis[v]) continue;
                    vis[v] = true;
                    pedge[v] = ei;
                    q.push(v);
                }
            }
            if (!vis[t]) break;                   // no more s -> t flow paths

            // bottleneck of this path (also never exceed what we still need)
            T f = need - done;
            for (int v = t; v != s; v = e[pedge[v]].u) f = min(f, fl[pedge[v]]);

            // subtract f from every edge on the path and collect the vertices (t -> s)
            vector<int> path;
            for (int v = t; v != s; v = e[pedge[v]].u) {
                fl[pedge[v]] -= f;
                path.push_back(v);
            }
            path.push_back(s);
            reverse(path.begin(), path.end());    // now s -> t

            res.push_back({f, path});
            done += f;
        }
        return res;
    }
};

// Set to true if the problem wants k SEPARATE paths (a path carrying f units is printed f times).
// Set to false to print each distinct path once together with its flow amount.
const bool EXPAND = true;

void solve() {
    ll n, m, k;
    cin >> n >> m >> k;

    MCMF d(n + 1);

    // Input here: u v capacity cost  (any capacity, any cost).
    // For the old problem use: d.add_edge(u, v, 1, 1);
    for (int i = 0; i < m; i++) {
        ll u, v, c, w;
        cin >> u >> v >> c >> w;
        d.add_edge(u, v, c, w);
    }

    // Send exactly k units of flow from 1 to n.
    auto ans = d.solve(1, n, k);

    if (ans.first < k) { // cannot send k units
        cout << -1 << endl;
        return;
    }

    cout << ans.second << endl; // minimum total cost of sending k units

    // Break the flow into paths: each entry = {amount of flow, vertices s..t}
    auto paths = d.decompose(k);

    if (EXPAND) {
        for (auto &pr : paths) {
            for (T rep = 0; rep < pr.first; rep++) {   // print the path once per unit of flow
                cout << pr.second.size() << endl;
                for (auto x : pr.second) cout << x << " ";
                cout << endl;
            }
        }
    } else {
        cout << paths.size() << endl;                   // number of distinct paths
        for (auto &pr : paths) {
            cout << pr.first << endl;                   // units of flow on this path
            cout << pr.second.size() << endl;           // number of vertices
            for (auto x : pr.second) cout << x << " ";
            cout << endl;
        }
    }
}