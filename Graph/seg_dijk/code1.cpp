vector<ll> val(N);

struct seg {

    vector<int> in1, out1, in2, out2;
    vector<vector<pair<int,ll>>> g;
    int n, cnt, m;

    seg(int nn, int mm) {
        n = nn; m = mm;
        cnt = n + 1;
        in1.assign(4*n+5, 0); out1.assign(4*n+5, 0);
        in2.assign(4*n+5, 0); out2.assign(4*n+5, 0);
        // nodes: n real + 4*(4n) seg tree + 2*m bridge = n+16n+2m = 17n+2m
        g.resize(20*n + 2*mm + 5);
        build(1, n, 0);
    }

    void build(int ns, int ne, int id) {
        in1[id]  = cnt++;
        out1[id] = cnt++;
        in2[id]  = cnt++;
        out2[id] = cnt++;
        if (ns == ne) {
            g[ns].pb({out1[id], 0LL});
            g[in1[id]].pb({ns, 0LL});
            g[ns].pb({out2[id], 0LL});
            g[in2[id]].pb({ns, 0LL});
            return;
        }
        int md = (ns+ne)/2;
        int lid = 2*id+1, rid = 2*id+2;
        build(ns, md, lid);
        build(md+1, ne, rid);
        // out1 (east boarding, bottom-up)
        g[out1[lid]].pb({out1[id], val[ne]-val[md]});
        g[out1[rid]].pb({out1[id], 0LL});
        // in1 (east alighting, top-down)
        g[in1[id]].pb({in1[lid], 0LL});
        g[in1[id]].pb({in1[rid], val[md+1]-val[ns]});
        // out2 (west boarding, bottom-up)
        g[out2[lid]].pb({out2[id], 0LL});
        g[out2[rid]].pb({out2[id], val[md+1]-val[ns]});
        // in2 (west alighting, top-down)
        g[in2[id]].pb({in2[lid], val[ne]-val[md]});
        g[in2[id]].pb({in2[rid], 0LL});
    }

    void out1_to_A(int A, int l, int r, int ns, int ne, int id) {
        if (ns > r || ne < l) return;
        if (ns >= l && ne <= r) { g[out1[id]].pb({A, val[r]-val[ne]}); return; }
        int md = (ns+ne)/2;
        out1_to_A(A, l, r, ns, md, 2*id+1);
        out1_to_A(A, l, r, md+1, ne, 2*id+2);
    }
    void B_to_in1(int B, int lf, int rg, int ns, int ne, int id) {
        if (ns > rg || ne < lf) return;
        if (ns >= lf && ne <= rg) { g[B].pb({in1[id], val[ns]-val[lf]}); return; }
        int md = (ns+ne)/2;
        B_to_in1(B, lf, rg, ns, md, 2*id+1);
        B_to_in1(B, lf, rg, md+1, ne, 2*id+2);
    }
    void out2_to_A(int A, int l, int r, int ns, int ne, int id) {
        if (ns > r || ne < l) return;
        if (ns >= l && ne <= r) { g[out2[id]].pb({A, val[ns]-val[l]}); return; }
        int md = (ns+ne)/2;
        out2_to_A(A, l, r, ns, md, 2*id+1);
        out2_to_A(A, l, r, md+1, ne, 2*id+2);
    }
    void B_to_in2(int B, int lf, int rg, int ns, int ne, int id) {
        if (ns > rg || ne < lf) return;
        if (ns >= lf && ne <= rg) { g[B].pb({in2[id], val[rg]-val[ne]}); return; }
        int md = (ns+ne)/2;
        B_to_in2(B, lf, rg, ns, md, 2*id+1);
        B_to_in2(B, lf, rg, md+1, ne, 2*id+2);
    }

    void lr_lr(int l, int r, int lf, int rg, ll c) {
        int A = cnt++, B = cnt++;
        if (r < lf) {
            // east train: net cost val[v]-val[u]+c
            out1_to_A(A, l, r, 1, n, 0);
            g[A].pb({B, val[lf]-val[r]+c});
            B_to_in1(B, lf, rg, 1, n, 0);
        } else {
            // west train: net cost val[u]-val[v]+c
            out2_to_A(A, l, r, 1, n, 0);
            g[A].pb({B, val[l]-val[rg]+c});
            B_to_in2(B, lf, rg, 1, n, 0);
        }
    }

    vector<ll> dijkstra(int s) {
        int SZ = cnt + 5;
        vector<ll> dis(SZ, INF);
        priority_queue<pair<ll,int>, vector<pair<ll,int>>, greater<>> pq;
        dis[s] = 0;
        pq.push({0, s});
        while (!pq.empty()) {
            auto [d, u] = pq.top(); pq.pop();
            if (d > dis[u]) continue;
            for (auto &[v, w] : g[u]) {
                if (dis[u] + w < dis[v]) {
                    dis[v] = dis[u] + w;
                    pq.push({dis[v], v});
                }
            }
        }
        return dis;
    }
};