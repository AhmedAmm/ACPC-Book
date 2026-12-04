#include <bits/stdc++.h>
using namespace std;
// Bipartite matching (Kuhn) + Konig's theorem:
//   max matching = min vertex cover,  max independent set = V \ min vertex cover.
// Left vertices 0..nl-1, right vertices 0..nr-1.   Kuhn: O(V*E)
const int N = 2005;
int nl, nr, mt[N], ml[N];          // mt[v]=left mate of right v, ml[u]=right mate of left u
vector<int> g[N];
bool vis[N];                       // visited right vertices in one DFS
bool kuhn(int u) {                 // try to find an augmenting path from left u
  for (int v : g[u]) if (!vis[v]) {
    vis[v] = 1;
    if (mt[v] < 0 || kuhn(mt[v])) { mt[v] = u; ml[u] = v; return 1; }
  }
  return 0;
}
bool zl[N], zr[N];                 // Z_L, Z_R: reached by alternating paths
void alt(int u) {                  // from left: non-matching edges; from right: matching edge
  zl[u] = 1;
  for (int v : g[u]) if (!zr[v] && ml[u] != v) {
    zr[v] = 1;
    if (mt[v] >= 0 && !zl[mt[v]]) alt(mt[v]);
  }
}
int main() {
  int m; cin >> nl >> nr >> m;
  while (m--) { int u, v; cin >> u >> v; g[u - 1].push_back(v - 1); }
  memset(mt, -1, sizeof mt); memset(ml, -1, sizeof ml);
  int M = 0;
  for (int u = 0; u < nl; u++) { memset(vis, 0, sizeof vis); M += kuhn(u); }
  for (int u = 0; u < nl; u++) if (ml[u] < 0 && !zl[u]) alt(u);  // start: unmatched left
  cout << "matching = vertex cover size = " << M << '\n';
  cout << "min vertex cover C = (L \\ Z_L) U Z_R:\n";
  for (int u = 0; u < nl; u++) if (!zl[u]) cout << "L" << u + 1 << ' ';
  for (int v = 0; v < nr; v++) if (zr[v]) cout << "R" << v + 1 << ' ';
  cout << "\nmax independent set = Z_L U (R \\ Z_R), size " << nl + nr - M << ":\n";
  for (int u = 0; u < nl; u++) if (zl[u]) cout << "L" << u + 1 << ' ';
  for (int v = 0; v < nr; v++) if (!zr[v]) cout << "R" << v + 1 << ' ';
  cout << '\n';
}
