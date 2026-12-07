// 6 * signed volume, faces ccw seen from outside (exact with ll)
T volume6(const vector<p3> &p, const vector<array<int, 3>> &f) {
  T v = 0;
  for (auto &t : f) v += dot(cross(p[t[0]], p[t[1]]), p[t[2]]);
  return v;
}

// triangles {a, b, c} ccw seen from outside, O(n^2) time and memory.
// needs 4 non-coplanar points; no 4 coplanar points on the hull
vector<array<int, 3>> hull3d(const vector<p3> &p) {
  int n = p.size(), a = 0, b = 1, c, d;
  while (p[b] == p[a]) b++;
  for (c = b + 1; cross(p[b] - p[a], p[c] - p[a]) == p3(); c++);
  for (d = c + 1; orient(p[a], p[b], p[c], p[d]) == 0; d++);
  vector<array<int, 3>> f;
  auto add = [&](int i, int j, int k, int out) {
    if (orient(p[i], p[j], p[k], p[out]) > 0) swap(j, k);
    f.push_back({i, j, k});
  };
  add(a, b, c, d), add(a, b, d, c), add(a, c, d, b), add(b, c, d, a);
  vector<vector<char>> dead(n, vector<char>(n));
  for (int i = 0; i < n; i++) {
    if (i == a || i == b || i == c || i == d) continue;
    vector<char> vis(f.size());
    for (int j = 0; j < (int)f.size(); j++) {
      auto &t = f[j];
      if (orient(p[t[0]], p[t[1]], p[t[2]], p[i]) > 0) {
        vis[j] = 1;
        for (int k = 0; k < 3; k++) dead[t[k]][t[(k + 1) % 3]] = 1;
      }
    }
    vector<array<int, 3>> nf;
    for (int j = 0; j < (int)f.size(); j++) {
      auto &t = f[j];
      if (!vis[j]) { nf.push_back(t); continue; }
      for (int k = 0; k < 3; k++) {
        int u = t[k], v = t[(k + 1) % 3];
        if (!dead[v][u]) nf.push_back({u, v, i}); // horizon edge
      }
    }
    for (int j = 0; j < (int)f.size(); j++)
      if (vis[j])
        for (int k = 0; k < 3; k++) dead[f[j][k]][f[j][(k + 1) % 3]] = 0;
    f = nf;
  }
  return f;
}
