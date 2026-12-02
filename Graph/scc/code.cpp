// -------------------------------------------------------------------
// SCC structure (Kosaraju) from previous message
// -------------------------------------------------------------------

struct SCC_Result { //0-indexed
    vector<vector<ll>> components;   // nodes inside each SCC
    vector<vector<ll>> comp_graph;   // DAG of SCCs
    vector<ll> comp_id;              // component id for each node
};

SCC_Result scc(const vector<vector<ll>> &g) {
    ll n = g.size();
    vector<vector<ll>> rg(n);
    for (ll u = 0; u < n; u++)
        for (ll v : g[u]) rg[v].push_back(u);

    vector<ll> used(n,0), order;
    function<void(ll)> dfs1 = [&](ll u){
        used[u]=1;
        for(ll v:g[u]) if(!used[v]) dfs1(v);
        order.push_back(u);
    };
    for(ll i=0;i<n;i++) if(!used[i]) dfs1(i);

    vector<ll> comp_id(n,-1);
    vector<vector<ll>> components;
    function<void(ll,ll)> dfs2 = [&](ll u,ll cid){
        comp_id[u]=cid;
        components.back().push_back(u);
        for(ll v:rg[u]) if(comp_id[v]==-1) dfs2(v,cid);
    };

    reverse(order.begin(),order.end());
    ll cid=0;
    for(ll u:order){
        if(comp_id[u]==-1){
            components.push_back({});
            dfs2(u,cid);
            cid++;
        }
    }

    vector<vector<ll>> comp_graph(cid);
    set<pair<ll,ll>> edges;
    for(ll u=0;u<n;u++){
        for(ll v:g[u]){
            ll cu = comp_id[u];
            ll cv = comp_id[v];
            if(cu != cv && !edges.count({cu,cv})){
                edges.insert({cu,cv});
                comp_graph[cu].push_back(cv);
            }
        }
    }

    return {components,comp_graph,comp_id};
}
vector<vector<ll>> g(n);
auto R = scc(g);
