#include <bits/stdc++.h>
using namespace std;
// Clique cover number: theta(G) = chi(complement of G).
// Chromatic number, n <= ~22, adj[] are bitmasks without self loops.
// 1) no edges -> 1;  2) bipartite (BFS) -> 2;  3) inclusion-exclusion in O(2^n * n):
//    ind[S] = number of independent subsets of S (incl. empty).
//    #ways to cover V by k independent sets = sum_S (-1)^(n-|S|) ind[S]^k
//    chi = smallest k such that this is > 0 (computed mod a prime; tiny error chance).
typedef unsigned int u32;
typedef long long ll;
const int MOD = 1000000007;
int chromatic(int n, const vector<u32>& adj) {
  if (n == 0) return 0;
  bool anyEdge = 0;
  for (int i = 0; i < n; i++) anyEdge |= adj[i] != 0;
  if (!anyEdge) return 1;
  vector<int> col(n, -1); bool bip = 1;          // bipartite check
  for (int s = 0; s < n && bip; s++) if (col[s] < 0) {
    col[s] = 0; queue<int> q; q.push(s);
    while (!q.empty() && bip) {
      int v = q.front(); q.pop();
      for (int u = 0; u < n; u++) if (adj[v] >> u & 1) {
        if (col[u] < 0) col[u] = col[v] ^ 1, q.push(u);
        else if (col[u] == col[v]) { bip = 0; break; }
      }
    }
  }
  if (bip) return 2;
  vector<int> ind(1 << n), pw(1 << n, 1);
  ind[0] = 1;
  for (u32 S = 1; S < (1u << n); S++) {
    int v = __builtin_ctz(S);                    // v either excluded or included
    ind[S] = (ind[S & (S - 1)] + ind[S & ~(adj[v] | (1u << v))]) % MOD;
  }
  for (int k = 1; k <= n; k++) {
    ll sum = 0;
    for (u32 S = 0; S < (1u << n); S++) {
      pw[S] = (ll)pw[S] * ind[S] % MOD;
      if ((n - __builtin_popcount(S)) & 1) sum -= pw[S]; else sum += pw[S];
    }
    sum %= MOD; if (sum < 0) sum += MOD;
    if (sum) return k;
  }
  return n;
}
int main() {
  int n, m; cin >> n >> m;
  vector<u32> adj(n, 0);
  while (m--) { int u, v; cin >> u >> v; --u; --v; if (u != v) adj[u] |= 1u << v, adj[v] |= 1u << u; }
  u32 full = (n == 32) ? ~0u : ((1u << n) - 1);
  vector<u32> comp(n);
  for (int i = 0; i < n; i++) comp[i] = (~adj[i]) & full & ~(1u << i);  // complement graph
  cout << chromatic(n, comp) << '\n';
}
