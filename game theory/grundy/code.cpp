// g[x] = mex of the Grundy values reachable from a pile of x. Example moves:
//   take s stones, s in S        -> g[x - s]
//   split into a, b > 0, a != b  -> g[a] ^ g[b]  (two independent piles)
// A position with several piles has value g[x1] ^ g[x2] ^ ...
vector<int> grundy(int N, const vector<int> &S)
{
    vector<int> g(N + 1);
    for (int x = 0; x <= N; x++)
    {
        vector<int> opt;
        for (int s : S)
            if (s <= x)
                opt.push_back(g[x - s]);
        for (int a = 1; 2 * a < x; a++)
            opt.push_back(g[a] ^ g[x - a]);
        vector<char> seen(opt.size() + 1); // mex <= number of options
        for (int v : opt)
            if (v < (int)seen.size())
                seen[v] = 1;
        while (seen[g[x]])
            g[x]++;
    }
    return g;
}

// (start, period) with g[x] = g[x + period] for all start <= x, x + period < n.
// Heuristic: the periodic part must cover at least half of the table.
pair<int, int> findPeriod(const vector<int> &g)
{
    int n = g.size();
    for (int p = 1; 4 * p <= n; p++)
    {
        int st = n - p;
        while (st > 0 && g[st - 1] == g[st - 1 + p])
            st--;
        if (2 * (n - st) >= n)
            return {st, p};
    }
    return {-1, -1};
}

// Game on a DAG (adj = moves): g[v] = mex over successors.
// Several tokens: XOR of their g. Call with g filled with -1.
int grundyDag(int v, const vector<vector<int>> &adj, vector<int> &g)
{
    if (g[v] != -1)
        return g[v];
    vector<char> seen(adj[v].size() + 1);
    for (int u : adj[v])
    {
        int x = grundyDag(u, adj, g);
        if (x < (int)seen.size())
            seen[x] = 1;
    }
    g[v] = 0;
    while (seen[g[v]])
        g[v]++;
    return g[v];
}
