#include <bits/stdc++.h>
using namespace std;

struct DSU
{
    vector<int> parent, size;
    explicit DSU(int n = 0) : parent(n), size(n, 1)
    {
        iota(parent.begin(), parent.end(), 0);
    }
    int find(int x) { return parent[x] == x ? x : parent[x] = find(parent[x]); }
    void unite(int a, int b)
    {
        a = find(a); b = find(b);
        if (a == b) return;
        if (size[a] < size[b]) swap(a, b);
        parent[b] = a;
        size[a] += size[b];
    }
};

struct RangeParallelDSU
{
    int n, levels;
    vector<DSU> dsu; // dsu[b] represents blocks of length 2^b

    explicit RangeParallelDSU(int size_n) : n(size_n), levels(1)
    {
        assert(n >= 1);
        while ((1LL << levels) <= n) ++levels;
        for (int b = 0; b < levels; b++)
        {
            int block = 1 << b;
            dsu.emplace_back(n - block + 1); // only valid block starts
        }
    }

    // Enforce equality of [left1, left1+len) and [left2, left2+len).
    void merge_ranges(int left1, int left2, int len)
    {
        assert(0 <= left1 && 0 <= left2 && len >= 0);
        assert(left1 + len <= n && left2 + len <= n);
        for (int b = levels - 1; b >= 0; b--)
        {
            int block = 1 << b;
            if (block <= len)
            {
                dsu[b].unite(left1, left2);
                left1 += block;
                left2 += block;
                len -= block;
            }
        }
    }

    // Propagate block equivalences down to individual positions.
    void propagate()
    {
        for (int b = levels - 1; b > 0; b--)
        {
            int block = 1 << b;
            int half = block >> 1;
            for (int start = 0; start + block <= n; start++)
            {
                int other = dsu[b].find(start);
                if (other == start) continue;
                dsu[b - 1].unite(start, other);
                dsu[b - 1].unite(start + half, other + half);
            }
        }
    }

    int component_count()
    {
        vector<char> seen(n);
        int components = 0;
        for (int i = 0; i < n; i++)
        {
            int root = dsu[0].find(i);
            if (!seen[root]) seen[root] = 1, ++components;
        }
        return components;
    }
};

// Input: n m, followed by m constraints l1 r1 l2 r2 (1-based inclusive).
// Each constraint requires the two ranges to be equal position-by-position.
void solve()
{
    int n, m;
    cin >> n >> m;
    RangeParallelDSU dsu(n);
    while (m--)
    {
        int l1, r1, l2, r2;
        cin >> l1 >> r1 >> l2 >> r2;
        --l1; --l2;
        int len1 = r1 - l1;
        int len2 = r2 - l2;
        assert(len1 == len2);
        dsu.merge_ranges(l1, l2, len1);
    }
    dsu.propagate();
    cout << dsu.component_count() << '\n';
}
