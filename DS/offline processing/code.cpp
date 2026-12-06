struct OfflineDSU
{
    vector<int> parent, size;
    explicit OfflineDSU(int n) : parent(n), size(n, 1)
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

struct TimedEdge { int u, v; }; // edges[t-1] is added at time t, t in [1,T]
struct ConnectivityQuery { int u, v; };

// Returns earliest t in [0,T] when each pair becomes connected, or T+1
// if it never does. Vertices are 0-based.
vector<int> earliest_connected_time(int n, const vector<TimedEdge> &edges,
                                    const vector<ConnectivityQuery> &queries)
{
    int T = edges.size(), q = queries.size();
    vector<int> lo(q, -1), hi(q, T + 1);
    for (int i = 0; i < q; i++)
        if (queries[i].u == queries[i].v) hi[i] = 0;

    while (true)
    {
        vector<vector<int>> bucket(T + 1);
        bool active = false;
        for (int i = 0; i < q; i++)
            if (hi[i] - lo[i] > 1)
            {
                active = true;
                bucket[(lo[i] + hi[i]) / 2].push_back(i);
            }
        if (!active) break;

        OfflineDSU dsu(n);
        for (int time = 0; time <= T; time++)
        {
            if (time > 0)
                dsu.unite(edges[time - 1].u, edges[time - 1].v);
            for (int id : bucket[time])
            {
                auto [u, v] = queries[id];
                if (dsu.find(u) == dsu.find(v)) hi[id] = time;
                else lo[id] = time;
            }
        }
    }
    return hi;
}

// Example: edges {(0,1), (2,3), (1,2)}, query {(0,3)} returns time 3.
