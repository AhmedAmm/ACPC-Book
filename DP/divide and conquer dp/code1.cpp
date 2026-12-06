// Maximize the sum of distinct-value counts over exactly k non-empty groups.
// Input: n k, then a[1..n]. The interval cost is distinct(a[l..r]).
long long solve_distinct_groups(vector<int> a, int k)
{
    int n = (int)a.size() - 1; // one-based input
    if (k < 1 || k > n)
        return NEG_INF;
    vector<int> vals(a.begin() + 1, a.end());
    sort(vals.begin(), vals.end());
    vals.erase(unique(vals.begin(), vals.end()), vals.end());
    for (int i = 1; i <= n; i++)
        a[i] = lower_bound(vals.begin(), vals.end(), a[i]) - vals.begin();

    vector<vector<long long>> dp(2, vector<long long>(n + 1, NEG_INF));
    dp[0][0] = 0;
    vector<int> freq(vals.size());
    int L = 1, R = 0, distinct = 0;

    auto add = [&](int idx)
    {
        if (freq[a[idx]]++ == 0)
            ++distinct;
    };
    auto rem = [&](int idx)
    {
        if (--freq[a[idx]] == 0)
            --distinct;
    };
    auto move_interval = [&](int l, int r)
    {
        while (R < r) add(++R);
        while (L > l) add(--L);
        while (R > r) rem(R--);
        while (L < l) rem(L++);
    };

    for (int layer = 1; layer <= k; layer++)
    {
        int prev = (layer - 1) & 1, cur = layer & 1;
        fill(dp[cur].begin(), dp[cur].end(), NEG_INF);

        function<void(int, int, int, int)> dc = [&](int left, int right, int opt_left, int opt_right)
        {
            if (left > right)
                return;
            int mid = (left + right) / 2;
            int best_split = -1;
            long long best = NEG_INF;
            for (int split = opt_left; split <= min(opt_right, mid); split++)
            {
                if (dp[prev][split - 1] == NEG_INF)
                    continue;
                move_interval(split, mid);
                long long candidate = dp[prev][split - 1] + distinct;
                if (candidate > best)
                    best = candidate, best_split = split;
            }
            dp[cur][mid] = best;
            if (best_split == -1)
                return;
            dc(left, mid - 1, opt_left, best_split);
            dc(mid + 1, right, best_split, opt_right);
        };

        dc(layer, n, layer, n);
    }
    return dp[k & 1][n];
}

// Example call from solve():
// int n, k; cin >> n >> k;
// vector<int> a(n + 1);
// for (int i = 1; i <= n; i++) cin >> a[i];
// cout << solve_distinct_groups(a, k) << '\n';
