using ll = long long;

struct Line
{
    mutable ll k, m, p;
    bool operator<(const Line &other) const { return k < other.k; }
    bool operator<(ll x) const { return p < x; }
};

struct HullDynamic : multiset<Line, less<>>
{
    static constexpr ll inf = (1LL << 62);

    // Floor(a / b), including when a and b have different signs.
    static ll div_floor(ll a, ll b)
    {
        ll q = a / b, r = a % b;
        if (r != 0 && ((a < 0) != (b < 0)))
            --q;
        return q;
    }

    bool intersect(iterator x, iterator y)
    {
        if (y == end())
            x->p = inf;
        else if (x->k == y->k)
            x->p = (x->m > y->m ? inf : -inf);
        else
            x->p = div_floor(y->m - x->m, x->k - y->k);
        return y != end() && x->p >= y->p;
    }

    void add(ll k, ll m)
    {
        auto z = insert({k, m, 0}), y = z++, x = y;
        while (intersect(y, z))
            z = erase(z);
        if (x != begin() && intersect(--x, y))
            intersect(x, y = erase(y));
        while ((y = x) != begin() && (--x)->p >= y->p)
            intersect(x, erase(y));
    }

    // Maximum y = k*x + m among all inserted lines. Requires non-empty hull.
    ll query(ll x) const
    {
        assert(!empty());
        const Line &line = *lower_bound(x);
        return line.k * x + line.m;
    }
};
