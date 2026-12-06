template<class T>
struct BIT { //1-indexed
    int n;
    vector<T> t;
    BIT() {}
    BIT(int _n) {
        n = _n;
        t.assign(n + 1, 0);
    }
    T query(int i) {
        T ans = 0;
        for (; i >= 1; i -= (i & -i)) ans += t[i];
        return ans;
    }
    void upd(int i, T val) {
        if (i <= 0) return;
        for (; i <= n; i += (i & -i)) t[i] += val;
    }
    void upd(int l, int r, T val) {
        upd(l, val);
        upd(r + 1, -val);
    }
    T query(int l, int r) {
        return query(r) - query(l - 1);
    }
    // Smallest index with prefix sum >= k. Requires nonnegative point values
    // and 1 <= k <= query(n); returns n + 1 if k is too large.
    int kth(T k) const {
        int pos = 0;
        T sum = 0;
        int step = 1;
        while (step <= n / 2) step <<= 1;
        for (; step > 0; step >>= 1) {
            int next = pos + step;
            if (next <= n && sum + t[next] < k) {
                sum += t[next];
                pos = next;
            }
        }
        return pos + 1;
    }
};
