struct Prefix2D
{
    int n, m;
    vector<vector<long long>> p;
    explicit Prefix2D(const vector<vector<long long>> &a)
        : n(a.size()), m(a.empty() ? 0 : a[0].size()), p(n + 1, vector<long long>(m + 1))
    {
        for (int i = 1; i <= n; i++)
            for (int j = 1; j <= m; j++)
                p[i][j] = a[i - 1][j - 1] + p[i - 1][j] + p[i][j - 1] - p[i - 1][j - 1];
    }

    // Sum of 1-based inclusive rectangle [r1..r2] x [c1..c2].
    long long sum(int r1, int c1, int r2, int c2) const
    {
        assert(1 <= r1 && r1 <= r2 && r2 <= n);
        assert(1 <= c1 && c1 <= c2 && c2 <= m);
        return p[r2][c2] - p[r1 - 1][c2] - p[r2][c1 - 1] + p[r1 - 1][c1 - 1];
    }
};

// Offline rectangle-add corner updates use a (n+2) x (m+2) difference grid:
// D[r1][c1]+=v, D[r2+1][c1]-=v, D[r1][c2+1]-=v, D[r2+1][c2+1]+=v.
