// Example recurrence:
// dp[i] = min over j < i of (dp[j] + (h[i] - h[j])^2 + C).
// Expand and negate the line expression so the max-hull can answer the min.
// h[0] = 0 and dp[0] = 0 form the initial state.
vector<long long> quadratic_dp(const vector<long long> &h, long long C)
{
    int n = (int)h.size() - 1; // h is indexed from 0 to n
    vector<long long> dp(n + 1);
    HullDynamic hull;

    // -(dp[j] + h[j]^2 - 2*h[j]*x) = 2*h[j]*x - dp[j] - h[j]^2
    hull.add(2 * h[0], -dp[0] - h[0] * h[0]);
    for (int i = 1; i <= n; i++)
    {
        dp[i] = h[i] * h[i] + C - hull.query(h[i]);
        hull.add(2 * h[i], -dp[i] - h[i] * h[i]);
    }
    return dp;
}
