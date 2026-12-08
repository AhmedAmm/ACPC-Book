// y[i] = f(i) for i = 0..n-1, where f is a polynomial of degree < n.
// Returns f(x) mod MOD (x can be huge). Requires n <= MOD.
ll lagrange(const vector<ll>& y, ll x) {
    int n = y.size();
    if (x >= 0 && x < n) return y[x];

    vector<ll> pre(n + 1, 1), suf(n + 1, 1), fact(n, 1), ifact(n, 1);
    for (int i = 0; i < n; i++)
        pre[i + 1] = pre[i] * (((x - i) % MOD + MOD) % MOD) % MOD;
    for (int i = n - 1; i >= 0; i--)
        suf[i] = suf[i + 1] * (((x - i) % MOD + MOD) % MOD) % MOD;
    for (int i = 1; i < n; i++) fact[i] = fact[i - 1] * i % MOD;
    ifact[n - 1] = power(fact[n - 1], MOD - 2);
    for (int i = n - 1; i > 0; i--) ifact[i - 1] = ifact[i] * i % MOD;

    ll ans = 0;
    for (int i = 0; i < n; i++) {
        ll term = y[i] * pre[i] % MOD * suf[i + 1] % MOD
                  * ifact[i] % MOD * ifact[n - 1 - i] % MOD;
        if ((n - 1 - i) & 1) term = (MOD - term) % MOD; // sign (-1)^(n-1-i)
        ans = (ans + term) % MOD;
    }
    return ans;
}