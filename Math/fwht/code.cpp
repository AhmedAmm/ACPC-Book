#include <bits/stdc++.h>
using namespace std;
typedef long long ll;
const ll MOD = 998244353;

ll power(ll b, ll e, ll m = MOD) {
    ll r = 1; b %= m;
    for (; e; e >>= 1, b = b * b % m) if (e & 1) r = r * b % m;
    return r;
}

// ---------- XOR ----------
void fwht_xor(vector<ll>& a, bool inv) {
    int n = a.size();
    for (int len = 1; len < n; len <<= 1)
        for (int i = 0; i < n; i += 2 * len)
            for (int j = i; j < i + len; j++) {
                ll u = a[j], v = a[j + len];
                a[j]       = (u + v) % MOD;
                a[j + len] = (u - v + MOD) % MOD;
            }
    if (inv) {
        ll invn = power(n, MOD - 2);
        for (auto& x : a) x = x * invn % MOD;
    }
}

// ---------- OR ----------  (a.k.a. zeta / Möbius over subsets)
void fwht_or(vector<ll>& a, bool inv) {
    int n = a.size();
    for (int len = 1; len < n; len <<= 1)
        for (int i = 0; i < n; i += 2 * len)
            for (int j = i; j < i + len; j++) {
                if (!inv) a[j + len] = (a[j + len] + a[j]) % MOD;
                else      a[j + len] = (a[j + len] - a[j] + MOD) % MOD;
            }
}

// ---------- AND ----------  (superset sums)
void fwht_and(vector<ll>& a, bool inv) {
    int n = a.size();
    for (int len = 1; len < n; len <<= 1)
        for (int i = 0; i < n; i += 2 * len)
            for (int j = i; j < i + len; j++) {
                if (!inv) a[j] = (a[j] + a[j + len]) % MOD;
                else      a[j] = (a[j] - a[j + len] + MOD) % MOD;
            }
}

// ---------- convolution wrapper ----------
vector<ll> convolve(vector<ll> a, vector<ll> b, char type = 'x') {
    auto f = (type == 'x') ? fwht_xor : (type == 'o') ? fwht_or : fwht_and;
    f(a, false); f(b, false);
    for (size_t i = 0; i < a.size(); i++) a[i] = a[i] * b[i] % MOD;
    f(a, true);
    return a;
}

// ---------- k-fold XOR convolution ----------
vector<ll> xor_power(vector<ll> a, ll k) {
    fwht_xor(a, false);
    for (auto& x : a) x = power(x, k);
    fwht_xor(a, true);
    return a;
}

int main() {
    // size must be a power of two
    vector<ll> a = {1, 2, 3, 4}, b = {5, 6, 7, 8};
    auto c = convolve(a, b, 'x');
    for (ll x : c) cout << x << " ";   // c[k] = Σ a[i]*b[j], i^j = k
}