// Maximum weight of a connected set of exactly K vertices containing root.
// weights and adjacency are 0-based; assumes n > 0 and 1 <= K <= n.
long long max_connected_set(const vector<long long> &weight,
                            const vector<vector<int>> &adj, int root, int K)
{
    const long long NEG = numeric_limits<long long>::lowest() / 4;
    function<vector<long long>(int, int)> dfs = [&](int u, int parent)
    {
        vector<long long> cur(min(K, 1) + 1, NEG);
        cur[1] = weight[u]; // selected set must contain u
        for (int v : adj[u])
        {
            if (v == parent) continue;
            vector<long long> child = dfs(v, u);
            vector<long long> next = cur; // skip this child subtree
            for (int have = 1; have < (int)cur.size(); have++)
                if (cur[have] != NEG)
                    for (int take = 1; take < (int)child.size() && have + take <= K; take++)
                        if (child[take] != NEG)
                        {
                            if ((int)next.size() <= have + take)
                                next.resize(have + take + 1, NEG);
                            next[have + take] = max(next[have + take], cur[have] + child[take]);
                        }
            cur = move(next);
        }
        return cur;
    };
    vector<long long> result = dfs(root, -1);
    return K < (int)result.size() ? result[K] : NEG;
}
