#include <bits/stdc++.h>
using namespace std;
typedef unsigned long long ull;
// Maximum Independent Set (exact, n <= ~60) by branching on bitmasks.
// Complexity: about O(1.38^n)  (much better than 2^n).
// Rules on the candidate set P:
//  1) vertex with degree <= 1 inside P  -> always safe to take it
//  2) otherwise branch on the max-degree vertex v: skip v OR take v (remove N[v])
// Returns the mask of the best set, so it can be printed.
// For maximum clique: complement the graph first (alpha(G) = omega(comp G)).
int n;
ull adj[64];                 // adj[v] = neighbours of v (no self loop)
ull solve(ull P) {
  if (!P) return 0;
  int mn = -1, mx = -1, dmn = 100, dmx = -1;
  for (ull t = P; t; t &= t - 1) {
    int v = __builtin_ctzll(t), d = __builtin_popcountll(adj[v] & P);
    if (d < dmn) dmn = d, mn = v;
    if (d > dmx) dmx = d, mx = v;
  }
  if (dmn <= 1)              // take the min-degree vertex
    return (1ULL << mn) | solve(P & ~adj[mn] & ~(1ULL << mn));
  ull a = solve(P & ~(1ULL << mx));                                  // skip mx
  ull b = (1ULL << mx) | solve(P & ~adj[mx] & ~(1ULL << mx));       // take mx
  return __builtin_popcountll(a) >= __builtin_popcountll(b) ? a : b;
}
int main() {
  int m; cin >> n >> m;
  while (m--) { int u, v; cin >> u >> v; --u; --v; adj[u] |= 1ULL << v; adj[v] |= 1ULL << u; }
  ull all = (n == 64) ? ~0ULL : ((1ULL << n) - 1);
  ull S = solve(all);
  cout << __builtin_popcountll(S) << '\n';
  for (int i = 0; i < n; i++) if (S >> i & 1) cout << i + 1 << ' ';
  cout << '\n';   // minimum vertex cover = all other vertices (tau = n - alpha)
}
