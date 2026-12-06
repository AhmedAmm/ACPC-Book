const long double EPS = 1e-12;

struct FlowEdge {
    int v, u;
    long double cap, flow;

    FlowEdge(int v, int u, long double cap)
        : v(v), u(u), cap(cap), flow(0) {}
};

struct Dinic {
    const long double flow_inf = 1e18L;
    vector<FlowEdge> edges;
    vector<vector<int>> adj;
    int n, m = 0;
    int s, t;
    vector<int> level, ptr;
    queue<int> q;

    Dinic(int n, int s, int t) : n(n), s(s), t(t) {
        adj.resize(n);
        level.resize(n);
        ptr.resize(n);
    }

    void add_edge(int v, int u, long double cap) {
        edges.emplace_back(v, u, cap);
        edges.emplace_back(u, v, 0.0L);
        adj[v].push_back(m);
        adj[u].push_back(m + 1);
        m += 2;
    }

    bool bfs() {
        while (!q.empty()) q.pop();
        q.push(s);
        fill(level.begin(), level.end(), -1);
        level[s] = 0;

        while (!q.empty()) {
            int v = q.front();
            q.pop();
            for (int id : adj[v]) {
                if (edges[id].cap - edges[id].flow <= EPS)
                    continue;
                int u = edges[id].u;
                if (level[u] != -1)
                    continue;
                level[u] = level[v] + 1;
                q.push(u);
            }
        }
        return level[t] != -1;
    }

    long double dfs(int v, long double pushed) {
        if (pushed <= EPS)
            return 0.0L;
        if (v == t)
            return pushed;

        for (int &cid = ptr[v]; cid < (int)adj[v].size(); cid++) {
            int id = adj[v][cid];
            int u = edges[id].u;
            if (level[v] + 1 != level[u])
                continue;

            long double avail = edges[id].cap - edges[id].flow;
            if (avail <= EPS)
                continue;

            long double tr = dfs(u, min(pushed, avail));
            if (tr <= EPS)
                continue;

            edges[id].flow += tr;
            edges[id ^ 1].flow -= tr;
            return tr;
        }
        return 0.0L;
    }

    long double flow() {
        long double f = 0.0L;
        while (bfs()) {
            fill(ptr.begin(), ptr.end(), 0);
            while (true) {
                long double pushed = dfs(s, flow_inf);
                if (pushed <= EPS)
                    break;
                f += pushed;
            }
        }
        return f;
    }

    vector<int> get_cut() {
        vector<int> visited(n, 0);
        queue<int> qq;

        qq.push(s);
        visited[s] = 1;

        while (!qq.empty()) {
            int v = qq.front();
            qq.pop();
            for (int id : adj[v]) {
                int u = edges[id].u;
                if (!visited[u] && edges[id].cap - edges[id].flow > EPS) {
                    visited[u] = 1;
                    qq.push(u);
                }
            }
        }

        return visited; // 1 = S side, 0 = T side
    }
};
