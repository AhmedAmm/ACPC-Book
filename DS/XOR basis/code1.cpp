// A basis in every node: point assignment, then any-subset XOR questions
// on a[l..r]. Memory 2n * B words, update and query O(B^2 log n).
struct XorSegTree
{
    static constexpr int B = 30; // bit width; up to 31 with int
    struct Basis
    {
        int b[B]{};

        void insert(int x)
        {
            for (int i = B - 1; i >= 0 && x; i--)
            {
                if (((x >> i) & 1) == 0)
                    continue;
                if (b[i] == 0)
                {
                    b[i] = x;
                    return;
                }
                x ^= b[i];
            }
        }

        void merge(const Basis &o)
        {
            for (int i = 0; i < B; i++)
                if (o.b[i])
                    insert(o.b[i]);
        }

        bool contains(int x) const
        {
            for (int i = B - 1; i >= 0; i--)
                if ((x >> i) & 1)
                    x ^= b[i];
            return x == 0;
        }

        int max_xor(int x = 0) const
        {
            for (int i = B - 1; i >= 0; i--)
                x = max(x, x ^ b[i]);
            return x;
        }
    };

    int n;
    vector<Basis> t;

    XorSegTree(const vector<int> &a) : n(a.size()), t(2 * n)
    {
        for (int i = 0; i < n; i++)
            t[n + i].insert(a[i]);
        for (int i = n - 1; i > 0; i--)
            pull(i);
    }

    void pull(int i)
    {
        t[i] = t[2 * i];
        t[i].merge(t[2 * i + 1]);
    }

    void set(int p, int x) // a[p] = x, 0-based
    {
        p += n;
        t[p] = Basis();
        t[p].insert(x);
        for (p /= 2; p > 0; p /= 2)
            pull(p);
    }

    Basis query(int l, int r) // basis of a[l..r], inclusive
    {
        Basis res;
        for (l += n, r += n + 1; l < r; l /= 2, r /= 2)
        {
            if (l & 1)
                res.merge(t[l++]);
            if (r & 1)
                res.merge(t[--r]);
        }
        return res;
    }
};
