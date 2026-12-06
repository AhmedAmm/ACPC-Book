// Requires nondecreasing h[0..n], so slopes -2*h[j] are nonincreasing
// and query positions h[i] are nondecreasing.
vector<long long> quadratic_dp_monotone(const vector<long long> &h, long long C)
{
    int n = (int)h.size() - 1; // h[0..n], with h[0] = 0
    vector<long long> dp(n + 1);
    MonotoneCHTMin hull;

    dp[0] = 0;
    hull.add(-2 * h[0], dp[0] + h[0] * h[0]);
    for (int i = 1; i <= n; i++)
    {
        dp[i] = h[i] * h[i] + C + hull.query(h[i]);
        hull.add(-2 * h[i], dp[i] + h[i] * h[i]);
    }
    return dp;
}
