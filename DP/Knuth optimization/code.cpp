// Minimum cost to merge adjacent piles into one. Each merge costs the sum
// of weights in the merged interval. Requires nonnegative pile weights.
void solve()
{
    int n;
    cin >> n;
    vector<long long> weight(n), pref(n + 1, 0);
    for (int i = 0; i < n; i++)
    {
        cin >> weight[i];
        pref[i + 1] = pref[i] + weight[i];
    }

    if (n == 0)
    {
        cout << 0 << '\n';
        return;
    }

    const long long INF = numeric_limits<long long>::max() / 4;
    vector<vector<long long>> dp(n, vector<long long>(n, 0));
    vector<vector<int>> opt(n, vector<int>(n));
    for (int i = 0; i < n; i++)
        opt[i][i] = i;

    for (int len = 2; len <= n; len++)
        for (int l = 0; l + len <= n; l++)
        {
            int r = l + len - 1;
            long long interval_sum = pref[r + 1] - pref[l];
            dp[l][r] = INF;
            int from = max(l, opt[l][r - 1]);
            int to = min(r - 1, opt[l + 1][r]);
            for (int split = from; split <= to; split++)
            {
                long long candidate = dp[l][split] + dp[split + 1][r] + interval_sum;
                if (candidate < dp[l][r])
                {
                    dp[l][r] = candidate;
                    opt[l][r] = split;
                }
            }
        }

    cout << dp[0][n - 1] << '\n';
}
