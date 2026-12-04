#include <bits/stdc++.h>
using namespace std;
// Minimum Edge Cover: rho = n - nu (needs NO isolated vertex).
// Take a maximum matching, then for every unmatched vertex add any incident edge.
// Edmonds' Blossom: maximum matching in a GENERAL graph, O(V^3). 0-indexed.
const int N = 505;
int n, mch[N], par[N], bs[N], q[N];   // mch: mate (-1 if none), par: alternating-tree parent, bs: blossom base
bool used[N], blos[N];
vector<int> g[N];
int lca(int a, int b) {               // lowest common ancestor of a,b in the alternating forest
  bool seen[N] = {};
  for (;;) { a = bs[a]; seen[a] = 1; if (mch[a] == -1) break; a = par[mch[a]]; }
  for (;;) { b = bs[b]; if (seen[b]) return b; b = par[mch[b]]; }
}
void markPath(int v, int b, int child) {   // mark the blossom's vertices on the path v -> base b
  while (bs[v] != b) {
    blos[bs[v]] = blos[bs[mch[v]]] = 1;
    par[v] = child; child = mch[v]; v = par[mch[v]];
  }
}
int findPath(int root) {              // BFS for an augmenting path from root; returns its free end or -1
  memset(used, 0, sizeof used); memset(par, -1, sizeof par);
  for (int i = 0; i < n; i++) bs[i] = i;
  used[root] = 1; int qh = 0, qt = 0; q[qt++] = root;
  while (qh < qt) {
    int v = q[qh++];
    for (int to : g[v]) {
      if (bs[v] == bs[to] || mch[v] == to) continue;
      if (to == root || (mch[to] != -1 && par[mch[to]] != -1)) {   // odd cycle -> contract blossom
        int cb = lca(v, to);
        memset(blos, 0, sizeof blos);
        markPath(v, cb, to); markPath(to, cb, v);
        for (int i = 0; i < n; i++) if (blos[bs[i]]) {
          bs[i] = cb;
          if (!used[i]) used[i] = 1, q[qt++] = i;
        }
      } else if (par[to] == -1) {                                  // extend the tree
        par[to] = v;
        if (mch[to] == -1) return to;                              // augmenting path found
        used[mch[to]] = 1; q[qt++] = mch[to];
      }
    }
  }
  return -1;
}
int maxMatching() {                   // fills mch[], returns matching size
  memset(mch, -1, sizeof mch);
  int res = 0;
  for (int i = 0; i < n; i++) if (mch[i] == -1) {
    int v = findPath(i);
    if (v == -1) continue;
    res++;
    while (v != -1) {                 // flip edges along the augmenting path
      int pv = par[v], nx = mch[pv];
      mch[v] = pv; mch[pv] = v; v = nx;
    }
  }
  return res;
}
int main() {
  int m; cin >> n >> m;
  while (m--) {
    int u, v; cin >> u >> v; --u; --v;
    if (u == v) continue;
    g[u].push_back(v); g[v].push_back(u);
  }
  for (int i = 0; i < n; i++) if (g[i].empty()) { cout << -1 << '\n'; return 0; } // no edge cover exists
  int M = maxMatching();
  vector<pair<int,int>> F;
  for (int i = 0; i < n; i++) {
    if (mch[i] > i) F.push_back({i, mch[i]});        // matching edge (print once)
    else if (mch[i] == -1) F.push_back({i, g[i][0]}); // unmatched: any incident edge
  }
  cout << F.size() << " (= n - nu = " << n - M << ")\n";
  for (auto [a, b] : F) cout << a + 1 << ' ' << b + 1 << '\n';
}
