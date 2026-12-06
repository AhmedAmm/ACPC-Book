// Example transition:
// dp[i] = cost[i] + min(dp[j]) for j in [i - k, i - 1].
// Assumes k >= 1 and dp[0] is the initial state.
long long min_cost_dp(const vector<long long> &cost, int k)
{
    int n = (int)cost.size() - 1; // cost is indexed from 1 to n
    vector<long long> dp(n + 1, LLONG_MAX);
    deque<int> index;
    TwoStackQ q;

    dp[0] = 0;
    q.push(dp[0]);
    index.push_back(0);

    for (int i = 1; i <= n; i++)
    {
        while (!index.empty() && index.front() < i - k)
        {
            q.pop();
            index.pop_front();
        }
        if (q.empty())
            continue; // no reachable predecessor in the allowed window

        dp[i] = cost[i] + q.get().first;
        q.push(dp[i]);
        index.push_back(i);
    }
    return dp[n];
}

// Example input: n k, followed by cost[1..n].
void solve()
{
    int n, k;
    cin >> n >> k;
    vector<long long> cost(n + 1);
    for (int i = 1; i <= n; i++)
        cin >> cost[i];

    cout << min_cost_dp(cost, k) << '\n';
}
