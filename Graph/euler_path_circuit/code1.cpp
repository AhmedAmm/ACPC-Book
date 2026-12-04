struct EulerianPath { //0-indexed
    int n;
    vector<vector<int>> g;
    vector<int> in, out;
    vector<int> done;
    vector<int> ans;
    int edge_count;

    EulerianPath(int nodes)
            : n(nodes), g(nodes), in(nodes, 0), out(nodes, 0), done(nodes, 0), edge_count(0) {}

    // add a directed edge u -> v
    void addEdge(int u, int v) {
        g[u].push_back(v);
        out[u]++;
        in[v]++;
        edge_count++;
    }

    // Hierholzer's DFS
    void dfs(int u) {
        while (done[u] < (int) g[u].size()) {
            int v = g[u][done[u]++];
            dfs(v);
        }
        ans.push_back(u);
    }

    // returns empty vector if no Eulerian path/circuit exists
    vector<int> findPath() {
        int start = -1;
        int cntStart = 0, cntEnd = 0;

        // Check degree conditions
        for (int i = 0; i < n; ++i) {
            int d = out[i] - in[i];
            if (d == 1) {
                cntStart++;
                start = i;
            } else if (d == -1) {
                cntEnd++;
            } else if (d != 0) {
                return {};
            }
        }
        if (cntStart > 1 || cntEnd > 1) return {};

        // If no forced start, pick any with outgoing edge
        if (start == -1) {
            for (int i = 0; i < n; ++i) {
                if (out[i] > 0) {
                    start = i;
                    break;
                }
            }
        }
        // Empty graph
        if (start == -1) return {};

        // Build the path
        dfs(start);
        if ((int) ans.size() != edge_count + 1) return {};
        reverse(ans.begin(), ans.end());
        return ans;
    }
};