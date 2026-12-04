struct EulerianPath { //1-indexed
    int n;
    vector<vector<pair<int,int>>> g;
    vector<int> done;
    vector<int> vis;
    vector<int> ans;
    int edge_count;

    // Initialize with number of nodes (1-based indices)
    EulerianPath(int nodes)
        : n(nodes), g(nodes+1), done(nodes+1, 0), edge_count(0) {}

    // Add an undirected edge between u and v
    // Internally assigns a unique edge ID
    void addEdge(int u, int v) {
        ++edge_count;
        g[u].emplace_back(v, edge_count);
        g[v].emplace_back(u, edge_count);
    }

    // Finds an Euler path or circuit.
    // Returns a vector of vertices in order, or empty if none exists.
    vector<int> findPath() {
        // Prepare visitation flags for edges
        vis.assign(edge_count + 1, 0);
        ans.clear();
        fill(done.begin(), done.end(), 0);

        // Compute degrees
        vector<int> deg(n+1, 0);
        for (int u = 1; u <= n; ++u) {
            deg[u] = (int)g[u].size();
        }

        // Check odd degree vertices
        int odd = 0;
        int start = 0;
        for (int i = 1; i <= n; ++i) {
            if (deg[i] & 1) {
                ++odd;
                start = i;
            }
        }
        if (odd > 2) {
            // More than two odd vertices → no Euler path
            return {};
        }

        // If no odd vertex found, pick any with edges (for circuit)
        if (start == 0) {
            for (int i = 1; i <= n; ++i) {
                if (deg[i] > 0) {
                    start = i;
                    break;
                }
            }
        }
        // Empty graph? return empty path
        if (start == 0) {
            return {};
        }

        // Hierholzer's DFS
        function<void(int)> dfs = [&](int u) {
            while (done[u] < (int)g[u].size()) {
                auto [v, eid] = g[u][done[u]++];
                if (vis[eid]) continue;
                vis[eid] = 1;
                dfs(v);
            }
            ans.push_back(u);
        };

        dfs(start);

        // Validation: must use all edges
        if (ans.size() != edge_count + 1) {
            return {};
        }

        reverse(ans.begin(), ans.end());
        return ans;
    }
};