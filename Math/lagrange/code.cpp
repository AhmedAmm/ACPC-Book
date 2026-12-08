#include <bits/stdc++.h>
using namespace std;
typedef long long ll;
const ll MOD = 998244353;

ll power(ll b, ll e) {
    ll r = 1; b %= MOD; if (b < 0) b += MOD;
    for (; e; e >>= 1, b = b * b % MOD) if (e & 1) r = r * b % MOD;
    return r;
}

// Given points (xs[i], ys[i]) with distinct xs, returns P(x) mod MOD
ll lagrange(const vector<ll>& xs, const vector<ll>& ys, ll x) {
    int n = xs.size();
    ll ans = 0;
    for (int i = 0; i < n; i++) {
        ll num = 1, den = 1;
        for (int j = 0; j < n; j++) if (j != i) {
            num = num * ((x - xs[j]) % MOD + MOD) % MOD;
            den = den * ((xs[i] - xs[j]) % MOD + MOD) % MOD;
        }
        ans = (ans + ys[i] * num % MOD * power(den, MOD - 2)) % MOD;
    }
    return ans;
}