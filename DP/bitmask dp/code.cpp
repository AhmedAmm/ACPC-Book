// DP over subsets: state = (mask of used items, last item u).
// Go forward: from (mask, u) add an unused v -> (mask | 1 << v, v).
// Memoized recursion visits only reachable states, so the order does not matter.
int n;
long long dp[1 << 20][20]; // fill with -1

long long work(int mask, int u)
{
    if (mask == (1 << n) - 1)
        return /* finished at u: accepted? */ 1;
    long long &ret = dp[mask][u];
    if (~ret)
        return ret;
    ret = 0;                                 // INF for a minimum
    for (int v = 0; v < n; v++)
    {
        if (mask >> v & 1)
            continue;                        // v already used
        if (/* u -> v not allowed */ false)
            continue;
        ret += work(mask | 1 << v, v);       // or ret = min(ret, cost(u, v) + work(...))
    }
    return ret;
}

void solve()
{
    cin >> n;
    memset(dp, -1, sizeof(dp));
    long long ans = 0;
    for (int s = 0; s < n; s++)              // every start (or only the fixed one)
        ans += work(1 << s, s);
    cout << ans << '\n';
}
