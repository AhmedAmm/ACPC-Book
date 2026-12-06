// Afterward: dp[mask] = sum of original a[sub] for all sub subset-of mask.
void sum_over_submasks(vector<long long> &dp, int n)
{
    int total = 1 << n;
    for (int bit = 0; bit < n; bit++)
        for (int mask = 0; mask < total; mask++)
            if (mask & (1 << bit))
                dp[mask] += dp[mask ^ (1 << bit)];
}

// Afterward: dp[mask] = sum of original a[sup] for all superset-of mask.
void sum_over_supermasks(vector<long long> &dp, int n)
{
    int total = 1 << n;
    for (int bit = 0; bit < n; bit++)
        for (int mask = 0; mask < total; mask++)
            if (!(mask & (1 << bit)))
                dp[mask] += dp[mask | (1 << bit)];
}

// Inverse of sum_over_submasks, when dp currently holds subset sums.
void mobius_submask_sum(vector<long long> &dp, int n)
{
    int total = 1 << n;
    for (int bit = 0; bit < n; bit++)
        for (int mask = 0; mask < total; mask++)
            if (mask & (1 << bit))
                dp[mask] -= dp[mask ^ (1 << bit)];
}
