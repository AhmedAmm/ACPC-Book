struct TwoStackQ
{
    struct Node
    {
        long long mn, mx, val;
        explicit Node(long long x) : mn(x), mx(x), val(x) {}
    };

    stack<Node> a, b;

    int size() const { return (int)a.size() + (int)b.size(); }
    bool empty() const { return a.empty() && b.empty(); }

    static void merge(Node &x, const Node &y)
    {
        x.mn = min(x.mn, y.mn);
        x.mx = max(x.mx, y.mx);
    }

    void push(long long x)
    {
        Node nd(x);
        if (!a.empty())
            merge(nd, a.top());
        a.push(nd);
    }

    void move()
    {
        while (!a.empty())
        {
            Node nd(a.top().val);
            if (!b.empty())
                merge(nd, b.top());
            b.push(nd);
            a.pop();
        }
    }

    void pop()
    {
        if (b.empty())
            move();
        if (!b.empty())
            b.pop();
    }

    // Call only when the queue is non-empty.
    pair<long long, long long> get() const
    {
        long long mn = LLONG_MAX, mx = LLONG_MIN;
        if (!a.empty())
            mn = min(mn, a.top().mn), mx = max(mx, a.top().mx);
        if (!b.empty())
            mn = min(mn, b.top().mn), mx = max(mx, b.top().mx);
        return {mn, mx};
    }
};
