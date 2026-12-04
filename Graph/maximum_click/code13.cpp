#include <bits/stdc++.h>
using namespace std;
// Hall's theorem checker. Finds a matching saturating L, or a violating set S with |N(S)| < |S|.
// Kuhn gives a maximum matching. If some left vertex u stays unmatched, run an alternating BFS
// from u: the left vertices reached form S, the right ones reached form N(S), and |N(S)| = |S|-1.
const int N = 2005;
int nl, nr, mt[N], ml[N];
vector<int> g[N];
bool vis[N], sl[N], sr[N];
bool kuhn(int u) {
  for (int v : g[u]) if (!vis[v]) {
    vis[v] = 1;
    if (mt[v] < 0 || kuhn(mt[v])) { mt[v] = u; ml[u] = v; return 1; }
  }
  return 0;
}
int main() {
  int m; cin >> nl >> nr >> m;
  while (m--) { int u, v; cin >> u >> v; g[u - 1].push_back(v - 1); }
  memset(mt, -1, sizeof mt); memset(ml, -1, sizeof ml);
  for (int u = 0; u < nl; u++) { memset(vis, 0, sizeof vis); kuhn(u); }
  for (int s = 0; s < nl; s++) if (ml[s] < 0) {      // Hall's condition fails
    queue<int> q; q.push(s); sl[s] = 1;
    while (!q.empty()) {
      int x = q.front(); q.pop();
      for (int v : g[x]) if (!sr[v]) {
        sr[v] = 1;                                   // v is matched (matching is maximum)
        int y = mt[v];
        if (!sl[y]) sl[y] = 1, q.push(y);
      }
    }
    cout << "NO. Violating S:";
    int a = 0, b = 0;
    for (int u = 0; u < nl; u++) if (sl[u]) cout << " L" << u + 1, a++;
    cout << "\nN(S):";
    for (int v = 0; v < nr; v++) if (sr[v]) cout << " R" << v + 1, b++;
    cout << "\n|S| = " << a << " > |N(S)| = " << b << '\n';
    return 0;
  }
  cout << "YES\n";
  for (int u = 0; u < nl; u++) cout << u + 1 << " -> " << ml[u] + 1 << '\n';
}
