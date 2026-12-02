struct VirtualTree {
    int n, LG;
    vector<vector<int>> adj;      // original tree (1-indexed)
    vector<int> tin, tout, depth;
    vector<vector<int>> up;
    int timer = 0;

    VirtualTree(int n, vector<vector<int>> &adj, int root = 1)
            : n(n), adj(adj) {

        LG = 1;
        while ((1 << LG) <= n) LG++;

        tin.resize(n + 1);
        tout.resize(n + 1);
        depth.resize(n + 1);
        up.assign(n + 1, vector<int>(LG));

        dfs(root, root);
    }

    void dfs(int v, int p) {
        tin[v] = ++timer;
        up[v][0] = p;

        for (int i = 1; i < LG; i++)
            up[v][i] = up[up[v][i - 1]][i - 1];

        for (int u : adj[v]) {
            if (u == p) continue;
            depth[u] = depth[v] + 1;
            dfs(u, v);
        }
        tout[v] = timer;
    }

    bool is_ancestor(int u, int v) {
        return tin[u] <= tin[v] && tout[v] <= tout[u];
    }

    int lca(int u, int v) {
        if (is_ancestor(u, v)) return u;
        if (is_ancestor(v, u)) return v;
        for (int i = LG - 1; i >= 0; i--) {
            if (!is_ancestor(up[u][i], v))
                u = up[u][i];
        }
        return up[u][0];
    }

    // INPUT: vector of nodes (1-indexed)
    // OUTPUT: virtual tree adjacency list using original labels
    unordered_map<int, vector<int>> build(vector<int> key) {
        if (key.empty()) return {};

        sort(key.begin(), key.end(),
             [&](int a, int b) { return tin[a] < tin[b]; });

        int k = key.size();
        for (int i = 0; i + 1 < k; i++)
            key.push_back(lca(key[i], key[i + 1]));

        sort(key.begin(), key.end(),
             [&](int a, int b) { return tin[a] < tin[b]; });
        key.erase(unique(key.begin(), key.end()), key.end());

        unordered_map<int, vector<int>> vtree;

        for (int i = 1; i < (int)key.size(); i++) {
            int p = lca(key[i - 1], key[i]);
            vtree[p].push_back(key[i]);
        }

        return vtree;
    }
};