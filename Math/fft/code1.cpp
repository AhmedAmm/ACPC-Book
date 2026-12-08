typedef complex<double> C;

void fft(vector<C> &a) {
    int n = a.size(), L = 31 - __builtin_clz((unsigned)n);
    static vector<complex<long double>> R(2, 1);
    static vector<C> rt(2, 1);               // rt[k + j] = e^{i*pi*j/k}
    for (static int k = 2; k < n; k *= 2) {
        R.resize(n); rt.resize(n);
        auto x = polar(1.0L, acosl(-1.0L) / k);
        for (int i = k; i < 2 * k; i++)
            rt[i] = R[i] = (i & 1) ? R[i / 2] * x : R[i / 2];
    }
    vector<int> rev(n);
    for (int i = 0; i < n; i++) rev[i] = (rev[i / 2] | (i & 1) << L) / 2;
    for (int i = 0; i < n; i++) if (i < rev[i]) swap(a[i], a[rev[i]]);
    for (int k = 1; k < n; k *= 2)
        for (int i = 0; i < n; i += 2 * k)
            for (int j = 0; j < k; j++) {
                C z = rt[j + k] * a[i + j + k];
                a[i + j + k] = a[i + j] - z;
                a[i + j] += z;
            }
}

// Convolution mod M (any M up to ~1e9+7), inputs must be in [0, M)
vector<ll> multiplyMod(const vector<ll> &a, const vector<ll> &b, ll M = MOD) {
    if (a.empty() || b.empty()) return {};
    vector<ll> res(a.size() + b.size() - 1);
    int B = 32 - __builtin_clz((unsigned)res.size()), n = 1 << B;
    int cut = (int)sqrt((double)M);
    vector<C> L(n), R(n), outs(n), outl(n);
    for (size_t i = 0; i < a.size(); i++) L[i] = C(a[i] / cut, a[i] % cut);
    for (size_t i = 0; i < b.size(); i++) R[i] = C(b[i] / cut, b[i] % cut);
    fft(L), fft(R);
    for (int i = 0; i < n; i++) {
        int j = -i & (n - 1);
        outl[j] = (L[i] + conj(L[j])) * R[i] / (2.0 * n);
        outs[j] = (L[i] - conj(L[j])) * R[i] / (2.0 * n) * C(0, -1); // divide by i
    }
    fft(outl), fft(outs);
    for (size_t i = 0; i < res.size(); i++) {
        ll av = (ll)(real(outl[i]) + .5);                        // hi * hi
        ll cv = (ll)(imag(outs[i]) + .5);                        // lo * lo
        ll bv = (ll)(imag(outl[i]) + .5) + (ll)(real(outs[i]) + .5); // hi*lo + lo*hi
        res[i] = ((av % M * cut + bv) % M * cut + cv) % M;
    }
    return res;
}

vector<ll> expo_pow(vector<ll> base, long long n, int c) {
    vector<ll> res(c + 1, 0);
    res[0] = 1;
    while (n) {
        if (n & 1) {
            res = multiplyMod(res, base);
            if ((int) res.size() > c + 1) res.resize(c + 1);
            for (auto &x: res) x %= MOD;
        }
        base = multiplyMod(base, base);
        if ((int) base.size() > c + 1) base.resize(c + 1);
        for (auto &x: base) x %= MOD;
        n >>= 1;
    }
    if ((int) res.size() > c + 1) res.resize(c + 1);
    return res;
}