// Example: count x in [L, R] with at most 3 non-zero digits.
// st = cnt (non-zero digits so far). Leading zeros do not change cnt, so no z flag.
void solve()
{
    string l, r;
    cin >> l >> r;
    while (l.size() < r.size())
        l = '0' + l;
    long long dp[20][2][2][5];
    memset(dp, -1, sizeof(dp));
    function<long long(int, int, int, int)> work = [&](int low, int up, int cnt, int idx) -> long long
    {
        if (cnt > 3)
            return 0;
        if (idx == r.size())
            return 1;
        long long &ret = dp[idx][low][up][cnt];
        if (~ret)
            return ret;
        ret = 0;
        for (int i = (low ? 0 : (l[idx] - '0')); i <= (up ? 9 : (r[idx] - '0')); i++)
            ret += work(low || (l[idx] - '0') < i, up || (r[idx] - '0') > i, cnt + (i != 0), idx + 1);
        return ret;
    };
    cout << work(0, 0, 0, 0) << endl;
}
