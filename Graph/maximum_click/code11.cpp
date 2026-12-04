#include <bits/stdc++.h>
using namespace std;
// Dilworth: min chain partition = max antichain = n - (max matching on the comparability graph).
// Input: n elements, m DIRECT relations "u v" meaning u < v (must form a DAG).
// Steps: 1) transitive closure with bitsets (needs ALL strict comparable pairs)
//        2) bipartite graph u_L -> v_R for every u < v, Kuhn matching
//        3) nxt[u]=v for matched pairs, rebuild chains from vertices without predecessor.
const int N = 1005;
int n, mt[N];
bitset<N> reach[N];
vector<int> g[N];
bool vis[N];
bool kuhn(int u) {
  for (int v : g[u]) if (!vis[v]) {
    vis[v] = 1;
    if (mt[v] < 0 || kuhn(mt[v])) { mt[v] = u; return 1; }
  }
  return 0;
}
int main() {
  int m; cin >> n >> m;
  while (m--) { int u, v; cin >> u >> v; reach[u - 1][v - 1] = 1; }
  for (int k = 0; k < n; k++)                       // transitive closure, O(n^3 / 64)
    for (int i = 0; i < n; i++) if (reach[i][k]) reach[i] |= reach[k];
  for (int i = 0; i < n; i++)
    for (int j = 0; j < n; j++) if (reach[i][j]) g[i].push_back(j);
  memset(mt, -1, sizeof mt);
  int M = 0;
  for (int u = 0; u < n; u++) { memset(vis, 0, sizeof vis); M += kuhn(u); }
  vector<int> nxt(n, -1), hasPrev(n, 0);
  for (int v = 0; v < n; v++) if (mt[v] >= 0) nxt[mt[v]] = v, hasPrev[v] = 1;
  cout << "width = min chains = " << n - M << '\n';
  for (int s = 0; s < n; s++) if (!hasPrev[s]) {    // chain starts here
    for (int v = s; v != -1; v = nxt[v]) cout << v + 1 << ' ';
    cout << '\n';
  }
}
