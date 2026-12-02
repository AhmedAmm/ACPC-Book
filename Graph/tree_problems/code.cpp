int n;
vector<int> g[N];
int sz[N];
int tot, done[N], cenpar[N];
 
void calc_sz(int u, int p) {
    tot++;
    sz[u] = 1;
    for (auto v: g[u]) {
        if (v == p || done[v]) continue;
        calc_sz(v, u);
        sz[u] += sz[v];
    }
}
 
int find_cen(int u, int p) {
    for (auto v: g[u]) {
        if (v == p || done[v]) continue;
        else if (sz[v] > tot / 2) return find_cen(v, u);
    }
    return u;
}
 
vector<ll> occ1;
vector<ll> occ2;
vector<ll> ans(N,0);
 
void dfs2(int v,int p,int len){
    if(len==occ2.size())occ2.pb(1);
    else occ2[len]++;
    for(auto child : g[v]){
        if(child == p || done[child])continue;
        dfs2(child,v,len+1);
    }
}
 
void decompose(int u, int pre) {
    tot = 0;
    calc_sz(u, pre);
    int cen = find_cen(u, pre);
    cenpar[cen] = pre;
    done[cen] = 1;
    occ1.clear();
    occ1.pb(1);
    for(auto child : g[cen]){
        if(done[child])continue;
        occ2.clear();
        occ2.pb(0);
        dfs2(child,cen,1);
        auto res= multiply(occ1,occ2);
        for(int i=0;i<res.size();i++)ans[i]+=res[i];
        if(occ1.size()<occ2.size())swap(occ1,occ2);
        for(int i=0;i<occ2.size();i++)occ1[i]+=occ2[i];
    }
    for (auto v: g[cen]) {
        if (v == pre || done[v]) continue;
        decompose(v, cen);
    }
}
 
void clear(){
    for(int i=0;i<=n;i++){
        g[i].clear();
        ans[i]=0;
        done[i]=0;
        sz[i]=0;
        cenpar[i]=0;
    }
}