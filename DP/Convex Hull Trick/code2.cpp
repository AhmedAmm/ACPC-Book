// Minimum queries; add slopes in nonincreasing order and query x
// values in nondecreasing order. Use __int128 for safe cross products.
struct LineMin
{
    long long m, c;
    long long eval(long long x) const { return m * x + c; }
};

struct MonotoneCHTMin
{
    deque<LineMin> lines;

    // For decreasing slopes, middle is unnecessary when the intersection
    // (first,middle) is to the right of or equal to (middle,last).
    static bool obsolete(const LineMin &a, const LineMin &b, const LineMin &c)
    {
        return ((__int128)a.c - b.c) * ((__int128)c.m - b.m) >=
               ((__int128)b.c - c.c) * ((__int128)b.m - a.m);
    }

    void add(long long m, long long c)
    {
        LineMin cur{m, c};
        // Same slope: keep only the smaller intercept for a minimum hull.
        if (!lines.empty() && lines.back().m == m)
        {
            if (lines.back().c <= c)
                return;
            lines.pop_back();
        }
        while (lines.size() >= 2 && obsolete(lines[lines.size() - 2], lines.back(), cur))
            lines.pop_back();
        lines.push_back(cur);
    }

    long long query(long long x)
    {
        assert(!lines.empty());
        while (lines.size() >= 2 && lines[1].eval(x) <= lines[0].eval(x))
            lines.pop_front();
        return lines.front().eval(x);
    }
};
