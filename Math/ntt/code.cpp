// ---------------------------------------------------------------------------
// 1) Three FFT-friendly primes and their primitive roots of unity
// ---------------------------------------------------------------------------

static constexpr ll M = 1000000007;

static constexpr ll m1 = 167772161,  g1 = 3;   // = 5·2^25 + 1
static constexpr ll m2 = 469762049,  g2 = 3;   // = 7·2^26 + 1
static constexpr ll m3 = 1224736769, g3 = 3;   // =73·2^24 + 1

// ---------------------------------------------------------------------------
// 2) A tiny in-place Cooley–Tukey NTT for any (mod, root) pair
// ---------------------------------------------------------------------------

struct SingleNTT {
    ll mod, root;
    vector<int> rev;
    vector<ll> roots;        // roots[k] = primitive n-th root of unity

    SingleNTT(ll _mod, ll _root)
      : mod(_mod), root(_root) {}

    // fast exponentiation
    ll modexp(ll a, ll e) const {
        ll r = 1 % mod;
        a %= mod;
        while (e) {
            if (e & 1) r = (r * a) % mod;
            a = (a * a) % mod;
            e >>= 1;
        }
        return r;
    }

    // prepare rev[] and roots[] for size n=power of two
    void prepare(int n) {
        assert((n & (n-1)) == 0);
        int lg = __builtin_ctz(n);
        rev.assign(n, 0);
        for (int i = 1; i < n; i++) {
            rev[i] = (rev[i>>1]>>1) | ((i&1) << (lg-1));
        }

        // build the n-th roots of unity
        roots.assign(n/2, 0);
        ll e = modexp(root, (mod - 1) / n);
        roots[0] = 1;
        for (int i = 1; i < n/2; i++) {
            roots[i] = roots[i-1] * e % mod;
        }
    }

    // in-place NTT if invert=false, inverse NTT if invert=true
    void ntt(vector<ll> &a, bool invert) {
        int n = a.size();
        // bit-reversal
        for (int i = 0; i < n; i++) {
            int j = rev[i];
            if (i < j) swap(a[i], a[j]);
        }
        // Cooley–Tukey
        for (int len = 1; len < n; len <<= 1) {
            int half = len;
            int step = n / (2*len);
            for (int i = 0; i < n; i += 2*len) {
                for (int j = 0; j < half; j++) {
                    ll u = a[i+j];
                    ll v = a[i+j+half] * roots[j*step] % mod;
                    a[i+j]       = (u + v < mod ? u + v : u + v - mod);
                    a[i+j+half]  = (u - v >= 0 ? u - v : u - v + mod);
                }
            }
        }
        if (invert) {
            reverse(a.begin()+1, a.end());
            ll inv_n = modexp(n, mod-2);
            for (ll &x : a) x = x * inv_n % mod;
        }
    }

    // multiply two polynomials mod `mod`
    vector<ll> multiply(const vector<ll> &A, const vector<ll> &B) {
        int na = A.size(), nb = B.size();
        if (na == 0 || nb == 0) return {};
        int need = na + nb - 1;
        // handle tiny case without NTT
        if (need == 1) {
            return { (A[0] * B[0]) % mod };
        }
        int n = 1;
        while (n < need) n <<= 1;
        assert((mod - 1) % n == 0);
        prepare(n);

        vector<ll> a(A.begin(), A.end()), b(B.begin(), B.end());
        a.resize(n); b.resize(n);
        ntt(a, false);
        ntt(b, false);
        for (int i = 0; i < n; i++) a[i] = a[i] * b[i] % mod;
        ntt(a, true);
        a.resize(need);
        return a;
    }
};

// ---------------------------------------------------------------------------
// 3) Garner’s CRT to reassemble from three moduli back to mod M=1e9+7
// ---------------------------------------------------------------------------

static const ll INV_M1_M2 = [](){
    ll r = 1, a = m1, e = m2 - 2;
    while (e) {
        if (e & 1) r = r * a % m2;
        a = a * a % m2;
        e >>= 1;
    }
    return r;
}();

static const ll INV_M12_M3 = [](){
    ll m12 = (m1 % m3) * (m2 % m3) % m3;
    ll r = 1, a = m12, e = m3 - 2;
    while (e) {
        if (e & 1) r = r * a % m3;
        a = a * a % m3;
        e >>= 1;
    }
    return r;
}();

vector<ll> crt_combine(
    const vector<ll> &c1,
    const vector<ll> &c2,
    const vector<ll> &c3
) {
    int n = c1.size();
    vector<ll> res(n);
    ll m12_modM = ((m1 % M) * (m2 % M)) % M;
    for (int i = 0; i < n; i++) {
        ll x1 = c1[i];
        ll t2 = ((c2[i] - x1) % m2 + m2) % m2;
        t2 = t2 * INV_M1_M2 % m2;
        ll X12 = x1 + t2 * m1;
        ll t3 = ((c3[i] - (X12 % m3)) % m3 + m3) % m3;
        t3 = t3 * INV_M12_M3 % m3;
        ll X  = ((X12 % M) + t3 * m12_modM) % M;
        res[i] = X;
    }
    return res;
}

// ---------------------------------------------------------------------------
// 4) The user-facing function: multiplies A,B mod 1e9+7
// ---------------------------------------------------------------------------

vector<ll> multiply_mod1e9p7(const vector<ll>& A, const vector<ll>& B) {
    static SingleNTT ntt1(m1, g1), ntt2(m2, g2), ntt3(m3, g3);
    auto c1 = ntt1.multiply(A, B);
    auto c2 = ntt2.multiply(A, B);
    auto c3 = ntt3.multiply(A, B);
    return crt_combine(c1, c2, c3);
}