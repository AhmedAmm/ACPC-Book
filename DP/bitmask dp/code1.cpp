// Example: number of paths 1 -> n that visit every city exactly once (mod 1e9+7).
// Iterative: masks in increasing order, since mask | 1 << v > mask.
#define int long long
const int MOD = 1e9 + 7;

signed main()
{
    int n, m;
    cin >> n >> m;
    vector<vector<int>> adj(n);
    for (int i = 0; i < m; i++)
    {
        int a, b;
        cin >> a >> b;
        --a, --b;
        adj[a].push_back(b);
    }
    int FULL = (1 << n) - 1;
    vector<vector<int>> dp(1 << n, vector<int>(n, 0));
    dp[1][0] = 1;
    for (int mask = 1; mask <= FULL; mask++)
    {
        // Destination cannot be visited before the end.
        if (mask & (1 << (n - 1)) && mask != FULL)
            continue;
        for (int u = 0; u < n; u++)
        {
            if (!(mask & (1 << u)))
                continue;
            if (dp[mask][u] == 0)
                continue;
            for (int v : adj[u])
            {
                if (mask & (1 << v))
                    continue;
                int newMask = mask | (1 << v);
                dp[newMask][v] = (dp[newMask][v] + dp[mask][u]) % MOD;
            }
        }
    }
    cout << dp[FULL][n - 1] << '\n';
}
