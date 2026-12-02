vector<ll> tps;
vector<ll> vis(n + 1, true);
function<void(int)> dfs = [&](int i) {
    vis[i] = false;
    for (auto child: adj[i]) {
        if (vis[child]) {
            dfs(child);
        }
    }
    tps.pb(i);
};
for (int i = 1; i <= n; i++) {
    if (vis[i]) {
        dfs(i);
    }
}
reverse(tps.begin(), tps.end());