struct ModuloSegmentTree
{
    int n;
    vector<long long> a, mx;
    explicit ModuloSegmentTree(vector<long long> values)
        : n(values.size()), a(move(values)), mx(4 * max(1, n))
    {
        if (n) build(1, 0, n - 1);
    }

    void build(int node, int left, int right)
    {
        if (left == right) { mx[node] = a[left]; return; }
        int mid = (left + right) / 2;
        build(node * 2, left, mid);
        build(node * 2 + 1, mid + 1, right);
        pull(node);
    }

    void pull(int node) { mx[node] = max(mx[node * 2], mx[node * 2 + 1]); }

    void modulo(int ql, int qr, long long x, int node, int left, int right)
    {
        if (right < ql || qr < left || mx[node] < x) return;
        if (left == right) { a[left] %= x; mx[node] = a[left]; return; }
        int mid = (left + right) / 2;
        modulo(ql, qr, x, node * 2, left, mid);
        modulo(ql, qr, x, node * 2 + 1, mid + 1, right);
        pull(node);
    }

    // Requires x > 0 and nonnegative array values.
    void modulo(int l, int r, long long x)
    {
        assert(x > 0);
        if (n) modulo(l, r, x, 1, 0, n - 1);
    }

    void assign_point(int p, long long value, int node, int left, int right)
    {
        if (left == right) { a[left] = mx[node] = value; return; }
        int mid = (left + right) / 2;
        if (p <= mid) assign_point(p, value, node * 2, left, mid);
        else assign_point(p, value, node * 2 + 1, mid + 1, right);
        pull(node);
    }

    void assign_point(int p, long long value)
    {
        if (n) assign_point(p, value, 1, 0, n - 1);
    }
};
