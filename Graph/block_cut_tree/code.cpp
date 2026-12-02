struct BlockCutTree { // 0-indexed
    int n;
    vector<vector<int>> g;

    vector<int> ord, low, parent;
    vector<bool> is_art;
    vector<int> articulation;

    vector<vector<int>> blocks;      // vertex-biconnected components
    vector<vector<int>> block_cut;   // block-cut tree
    vector<int> art_id;              // vertex -> block-cut node id articulation point
    vector<int> block_id;             // vertex -> block-cut node id block

    stack<pair<int, int>> st;
    int timer = 0;

    BlockCutTree(const vector<vector<int>> &graph)
            : n(graph.size()), g(graph),
              ord(n, -1), low(n), parent(n, -1),
              is_art(n, false) {
        build();
    }

    void dfs(int u) {
        ord[u] = low[u] = timer++;
        int children = 0;

        for (int v: g[u]) {
            if (ord[v] == -1) {
                parent[v] = u;
                st.push({u, v});
                ++children;
                dfs(v);

                low[u] = min(low[u], low[v]);

                // articulation / block condition
                if (low[v] >= ord[u]) {
                    if (parent[u] != -1 || children > 1)
                        is_art[u] = true;

                    vector<int> block;
                    while (true) {
                        auto e = st.top();
                        st.pop();
                        block.push_back(e.first);
                        block.push_back(e.second);
                        if (e.first == u && e.second == v) break;
                    }
                    sort(block.begin(), block.end());
                    block.erase(unique(block.begin(), block.end()), block.end());
                    blocks.push_back(block);
                }
            } else if (v != parent[u] && ord[v] < ord[u]) {
                low[u] = min(low[u], ord[v]);
                st.push({u, v});
            }
        }
    }

    void build() {
        for (int i = 0; i < n; ++i)
            if (ord[i] == -1)
                dfs(i);

        // collect articulation points
        for (int i = 0; i < n; ++i)
            if (is_art[i])
                articulation.push_back(i);
        
        for(int i=0;i<n;i++){
            if(g[i].empty())blocks.pb({i});
        }
        build_block_cut_tree();
    }

    void build_block_cut_tree() {
        int B = blocks.size();
        int A = articulation.size();

        art_id.assign(n, -1);
        for (int i = 0; i < A; ++i)
            art_id[articulation[i]] = B + i;

        block_cut.assign(B + A, {});

        for (int i = 0; i < B; ++i) {
            for (int v: blocks[i]) {
                if (is_art[v]) {
                    int a = art_id[v];
                    block_cut[i].push_back(a);
                    block_cut[a].push_back(i);
                }
                else{
                    block_id[v]=i;
                }
            }
        }
    }
};