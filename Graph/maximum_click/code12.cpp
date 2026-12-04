#include <bits/stdc++.h>
using namespace std;
// Mirsky: min antichain partition = height (longest chain, counted in vertices).
// level(v) = 1 + max level(u) over predecessors u < v ; equal levels form an antichain.
// Kahn topological order + DP, O(V+E).  Input: DAG edges "u v" meaning u < v.
int main() {
  int n, m; cin >> n >> m;
  vector<vector<int>> g(n);
  vector<int> indeg(n, 0), level(n, 1);
  while (m--) { int u, v; cin >> u >> v; --u; --v; g[u].push_back(v); indeg[v]++; }
  queue<int> q;
  for (int i = 0; i < n; i++) if (!indeg[i]) q.push(i);
  int seen = 0, h = 0;
  while (!q.empty()) {
    int u = q.front(); q.pop(); seen++;
    h = max(h, level[u]);
    for (int v : g[u]) {
      level[v] = max(level[v], level[u] + 1);       // relax along the edge
      if (--indeg[v] == 0) q.push(v);
    }
  }
  if (seen < n) { cout << "cycle: not a partial order\n"; return 0; }
  cout << h << '\n';
  vector<vector<int>> groups(h + 1);
  for (int i = 0; i < n; i++) groups[level[i]].push_back(i + 1);
  for (int l = 1; l <= h; l++) {                    // each group is one antichain
    for (int x : groups[l]) cout << x << ' ';
    cout << '\n';
  }
}
