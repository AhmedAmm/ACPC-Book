struct seg {
    vector<int> in, out;
    vector<vector<pair<int, int>>> g;
    int n, cnt, m;

    seg(int nn, int mm) {
        n = nn;
        m = mm;
        cnt = n + 1;
        in.assign(4 * n, 0);
        out.assign(4 * n, 0);
        g.resize(10 * n + m);
        build(1, n, 0);
    }

    void build(int ns, int ne, int id) {
        if (ns == ne) {
            in[id] = out[id] = ns;
            return;
        }
        in[id] = cnt++;
        out[id] = cnt++;
        int md = (ns + ne) / 2;
        int lid = 2 * id + 1, rid = 2 * id + 2;
        build(ns, md, lid);
        build(md + 1, ne, rid);
        g[in[id]].pb(make_pair(in[lid], 0));
        g[in[id]].pb(make_pair(in[rid], 0));
        g[out[lid]].pb(make_pair(out[id], 0));
        g[out[rid]].pb(make_pair(out[id], 0));
    }

    void u_lr(int u, int w, int l, int r, int ns, int ne, int id) {
        if (ns > r || ne < l)return;
        if (ns >= l && ne <= r) {
            g[u].pb(make_pair(in[id], w));
            return;
        }
        int md = (ns + ne) / 2;
        int lid = 2 * id + 1, rid = 2 * id + 2;
        u_lr(u, w, l, r, ns, md, lid);
        u_lr(u, w, l, r, md + 1, ne, rid);
    }

    void lr_u(int u, int w, int l, int r, int ns, int ne, int id) {
        if (ns > r || ne < l)return;
        if (ns >= l && ne <= r) {
            g[out[id]].pb(make_pair(u, w));
            return;
        }
        int md = (ns + ne) / 2;
        int lid = 2 * id + 1, rid = 2 * id + 2;
        lr_u(u, w, l, r, ns, md, lid);
        lr_u(u, w, l, r, md + 1, ne, rid);
    }

    void lr_lr(int l, int r, int lf, int rg, int ns, int ne, int id) {
        int bridge = cnt++;
        lr_u(bridge, 1, l, r, 1, n, 0);
        u_lr(bridge, 0, lf, rg, 1, n, 0);
    }

    void add_edge(int u, int v, int w) {
        g[u].pb(make_pair(v, w));
    }

    int ans(int s, int f) {
        vector<int> dis(cnt + 1, INF);
        deque<pair<int, int>> q;
        q.pb(make_pair(s, 0));
        while (!q.empty()) {
            auto [u, cost] = q.front();
            q.pop_front();
            if (dis[u] != INF)continue;
            dis[u] = cost;
            for (auto [child, c]: g[u]) {
                if (dis[child] != INF)continue;
                if (c)q.pb(make_pair(child, cost + 1));
                else q.emplace_front(make_pair(child, cost));
            }
        }
        if (dis[f] == INF)dis[f] = -1;
        return dis[f];
    }

};