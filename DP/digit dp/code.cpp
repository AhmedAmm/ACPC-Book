// Count x in [L, R] whose digits satisfy some property.
// Both bounds are handled in one pass (no f(R) - f(L - 1), so no "L - 1" on big strings).
// low = 1: prefix already > prefix of L  ->  next digit may go down to 0
// up  = 1: prefix already < prefix of R  ->  next digit may go up to 9
// z   = 1: only leading zeros so far     ->  number not started yet
// st      : problem state (digit count, sum mod k, last digit, mask, ...)
string L, R;
int n;
long long dp[20][2][2][2][STATE]; // fill with -1 before every query

long long work(int idx, int low, int up, int z, int st)
{
    if (/* st already invalid */ false)
        return 0;                           // prune early
    if (idx == n)
        return /* st is accepted */ 1;
    long long &ret = dp[idx][low][up][z][st];
    if (~ret)
        return ret;
    ret = 0;
    int lo = low ? 0 : L[idx] - '0';
    int hi = up ? 9 : R[idx] - '0';
    for (int d = lo; d <= hi; d++)
    {
        int nz = z && d == 0;
        int nst = nz ? st : /* transition(st, d) */ st;
        ret += work(idx + 1, low || d > lo, up || d < hi, nz, nst);
    }
    return ret;
}

void solve()
{
    cin >> L >> R;
    while (L.size() < R.size())
        L = '0' + L;                        // pad L to the length of R
    n = R.size();
    memset(dp, -1, sizeof(dp));
    cout << work(0, 0, 0, 1, /* initial st */ 0) << '\n';
}
