const int N = 509;

/* Complexity: O(n^3) but optimized
It finds minimum cost maximum matching.
For finding maximum cost maximum matching
add -cost and return -matching()
1-indexed */

/* ------------------------------------------------------------------
HOW TO USE
  Hungarian h(n1, n2);          // n1 = number of LEFT vertices, n2 = number of RIGHT vertices
  h.add_edge(u, v, cost);       // u in [1..n1] (left), v in [1..n2] (right), edge u -> v
  long long ans = h.maximum_matching();   // total cost of the matching
  // Matching result:
  //   h.l[u] = right vertex matched with left u   (0 = u is NOT matched)
  //   h.r[v] = left vertex matched with right v   (0 = v is NOT matched)
  // Only look at u in [1..n1] and v in [1..n2]; the rest are dummy padding.
  // Declare it globally (it is big: several N x N arrays) and create a NEW object
  // for every test case (the constructor only resets the first n rows/columns).
------------------------------------------------------------------ */

struct Hungarian {
  long long c[N][N];   // c[u][v] = cost of edge (left u, right v). inf = "no edge".
                       // The matrix is padded to a square n x n (n = max(n1, n2)) with inf edges.
  long long fx[N];     // fx[u] = potential (dual variable) of LEFT vertex u
  long long fy[N];     // fy[v] = potential (dual variable) of RIGHT vertex v
                       // Reduced cost of an edge = c[u][v] - fx[u] - fy[v] (always >= 0).
                       // An edge with reduced cost 0 is "tight": it may be used in the alternating tree.
  long long d[N];      // d[v] = smallest reduced cost from ANY left vertex in the current tree to right v
                       // (the "slack" of v). Used to decide how much to change the potentials (delta).
  int l[N];            // l[u] = right vertex matched to left u  (0 = unmatched)
  int r[N];            // r[v] = left vertex matched to right v  (0 = unmatched)
  int arg[N];          // arg[v] = the left vertex in the tree that achieves d[v]
                       // (used as the parent of v when edge (arg[v], v) becomes tight)
  int trace[N];        // trace[v] = parent LEFT vertex of right v in the alternating tree
                       // (0 = v not reached yet). Used to rebuild the augmenting path.
  queue<int> q;        // BFS queue of LEFT vertices still to be expanded
  int start;           // the free left vertex we are currently trying to match
  int finish;          // the free right vertex that ends the augmenting path (0 = not found yet)
  int n;               // size of the square matrix = max(n1, n2)
  const long long inf = 1e18;   // cost of a non-existing edge

  Hungarian() {}
  Hungarian(int n1, int n2): n(max(n1, n2)) {
    for (int i = 1; i <= n; ++i) {
      fy[i] = l[i] = r[i] = 0;
      for (int j = 1; j <= n; ++j) c[i][j] = inf; // make it 0 for maximum cost matching (not necessarily with max count of matching)
    }
  }

  // Add an edge between left u and right v. If added twice, the cheaper one is kept.
  void add_edge(int u, int v, long long cost) {
    c[u][v] = min(c[u][v], cost);
  }

  // Reduced cost of edge (u, v). Zero means the edge is tight.
  inline long long getC(int u, int v) {
    return c[u][v] - fx[u] - fy[v];
  }

  // Start a new BFS from the free left vertex `start`.
  void initBFS() {
    while (!q.empty()) q.pop();
    q.push(start);                       // the tree begins at `start`
    for (int i = 0; i <= n; ++i) trace[i] = 0;   // no right vertex visited yet
    for (int v = 1; v <= n; ++v) {
      d[v] = getC(start, v);             // slack of v seen from `start`
      arg[v] = start;                    // best parent so far is `start`
    }
    finish = 0;                          // no augmenting path found yet
  }

  // BFS over TIGHT edges (reduced cost 0) of the alternating tree.
  // Stops as soon as it reaches a free right vertex (augmenting path found -> finish != 0).
  void findAugPath() {
    while (!q.empty()) {
      int u = q.front();                 // left vertex being expanded
      q.pop();
      for (int v = 1; v <= n; ++v) if (!trace[v]) {   // right vertices not yet in the tree
          long long w = getC(u, v);
          if (!w) {                      // tight edge u -> v
            trace[v] = u;                // v is reached from u
            if (!r[v]) {                 // v is free -> augmenting path ends here
              finish = v;
              return;
            }
            q.push(r[v]);                // v is matched: continue from its partner (left side)
          }
          if (d[v] > w) {                // keep the cheapest non-tight edge into v
            d[v] = w;
            arg[v] = u;
          }
        }
    }
  }

  // No augmenting path with tight edges: change potentials so a new tight edge appears.
  // Subtract delta from the potentials on the tree's right side (fy), add it to the left side (fx).
  void subX_addY() {
    long long delta = inf;
    // delta = smallest slack among right vertices NOT in the tree
    for (int v = 1; v <= n; ++v) if (trace[v] == 0 && d[v] < delta) {
        delta = d[v];
      }
    // Rotate (update potentials)
    fx[start] += delta;                  // `start` is always in the tree
    for (int v = 1; v <= n; ++v) if(trace[v]) {
        int u = r[v];                    // left partner of a tree vertex v (also in the tree)
        fy[v] -= delta;
        fx[u] += delta;
      } else d[v] -= delta;              // slacks of vertices outside the tree shrink by delta
    // Some vertices now have slack 0 -> their edge (arg[v], v) became tight
    for (int v = 1; v <= n; ++v) if (!trace[v] && !d[v]) {
        trace[v] = arg[v];               // attach v to the tree through its best parent
        if (!r[v]) {                     // free right vertex -> augmenting path found
          finish = v;
          return;
        }
        q.push(r[v]);                    // matched: keep growing the tree from its partner
      }
  }

  // Flip the matching along the augmenting path from `finish` back to `start`.
  void Enlarge() {
    do {
      int u = trace[finish];             // left vertex before `finish` on the path
      int nxt = l[u];                    // u's OLD partner (0 if u == start, which was free)
      l[u] = finish;                     // match u with finish
      r[finish] = u;
      finish = nxt;                      // go on with the old partner's right vertex
    } while (finish);
  }

  // Returns the total cost of the matching. Afterwards use l[] / r[] to read the pairs.
  long long maximum_matching() {
    // Initial feasible potentials: fx[u] = min of row u, fy[v] = min of column v (after removing fx)
    for (int u = 1; u <= n; ++u) {
      fx[u] = c[u][1];
      for (int v = 1; v <= n; ++v) {
        fx[u] = min(fx[u], c[u][v]);
      }
    }
    for (int v = 1; v <= n; ++v) {
      fy[v] = c[1][v] - fx[1];
      for (int u = 1; u <= n; ++u) {
        fy[v] = min(fy[v], c[u][v] - fx[u]);
      }
    }
    // Match left vertices one by one, each time finding an augmenting path.
    for (int u = 1; u <= n; ++u) {
      start = u;
      initBFS();
      while (!finish) {
        findAugPath();                   // try to reach a free right vertex with tight edges
        if (!finish) subX_addY();        // otherwise adjust potentials and continue
      }
      Enlarge();                         // apply the augmenting path
    }
    // Sum the real edges; pairs made with inf (dummy / non-existing edges) are removed.
    long long ans = 0;
    for (int i = 1; i <= n; ++i) {
      if (c[i][l[i]] != inf) ans += c[i][l[i]];
      else l[i] = 0;                     // not a real edge -> i is unmatched
    }
    return ans;
  }
};