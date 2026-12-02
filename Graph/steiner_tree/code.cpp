/*
Find the minimum cost connected tree where at least the important nodes are connected
dp(x,i) = minimum cost of a tree rooted at i connecting the important node in bitmask x.
Complexity: O(3^k * n + 2^k * m log m)
*/

int n, k, m;
vector<int> imp;//k important nodes
vector<pair<int, long long>> g[N];
long long d[(1 << 12)][N]; //[2^k][edge count]
array<ll, 3> from[(1 << 12)][N];//0:Merge / Disk  1:submaska / maskfrom 2:submaskb / nodefrom..............
const long long inf = INF;
int best = -1;
bool vis[N];

long long MST() {
    for (int i = 0; i < (1 << k); i++) fill(d[i], d[i] + N, inf);
    for (int i = 0; i < (1 << k); i++) {
        for (int j = 0; j < N; j++) {
            from[i][j] = {-1, -1, -1};
        }
    }
    for (int i = 0; i < k; ++i) {
        d[1 << i][imp[i]] = 0;
    }
    priority_queue<pair<long long, int>> q;
    for (int mask = 1; mask < (1 << k); ++mask) {
        for (int a = mask; a; a = (a - 1) & mask) {
            int b = mask ^ a;
            if (b==0 || a==0) continue;
            for (int v = 0; v < n; ++v) {
                long long sum = d[a][v] + d[b][v];
                if (sum < d[mask][v]) {
                    d[mask][v] = sum;
                    from[mask][v] = {0, a, b};
                }
            }
        }
        memset(vis, 0, sizeof vis);
        for (int v = 0; v < n; ++v) {
            if (d[mask][v] == inf) continue;
            q.emplace(-d[mask][v], v);
        }

        while (!q.empty()) {
            long long cost = -q.top().first;
            int v = q.top().second;
            q.pop();
            if (vis[v]) continue;
            vis[v] = true;
            for (auto edge: g[v]) {
                long long ec = cost + edge.second;
                if (ec < d[mask][edge.first]) {
                    d[mask][edge.first] = ec;
                    from[mask][edge.first] = {1, mask, v};
                    q.emplace(-ec, edge.first);
                }
            }
        }
    }

    long long res = inf;
    for (int v = 0; v < n; ++v) {
        res = min(res, d[(1 << k) - 1][v]);
        if (res == d[(1 << k) - 1][v])best = v;
    }
    return res;
}

vector<pair<ll,ll>> cst(int root) {
    vector<pair<ll,ll>> res;
    set<pair<ll,ll>> used;
    set<pair<ll,ll>> vis;

    function<void(ll,ll)> dfs = [&](ll mask, ll u) {
        if (vis.count({mask,u})) return;
        vis.insert({mask,u});

        if (from[mask][u][0] == -1) return;

        // merge
        if (from[mask][u][0] == 0) {
            dfs(from[mask][u][1], u);
            dfs(from[mask][u][2], u);
        }
            // dijkstra edge
        else {
            ll v = from[mask][u][2];
            pair<ll,ll> e = {min(u,v), max(u,v)};
            if (!used.count(e)) {
                used.insert(e);
                res.push_back({u,v});
            }
            dfs(mask, v);
        }
    };

    dfs((1LL<<k)-1, root);
    return res;
}

void solve() {
    cin >> n >> m;
    map<pair<ll, ll>, ll> mp;
    map<pair<ll,ll> , ll> sum;
    for (int i = 0; i < m; ++i) {
        int u, v;
        long long w;
        cin >> u >> v >> w;
        if(sum[{min(u, v), max(u, v)}] == 0 || sum[{min(u, v), max(u, v)}]>w)mp[{min(u, v), max(u, v)}] = i,sum[{min(u, v), max(u, v)}]=w;
        g[u].emplace_back(v, w);
        g[v].emplace_back(u, w);
    }
    cin >> k;
    imp.resize(k);
    for (int i = 0; i < k; ++i) {
        cin >> imp[i];
    }
    cout << MST() << ' ';
    auto aux = cst(best);
    cout << aux.size() << endl;
    for (auto [x, y]: aux) {
        cout << mp[{min(x, y), max(x, y)}] << " ";
    }
    cout << endl;

}