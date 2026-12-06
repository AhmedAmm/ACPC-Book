struct Hopcroft_Karp{
    // 1-indexing, v is a left node, u is a right node
    int n, m; // number of left and right nodes
    vector<basic_string<int>> adj; // adj[v] : right nodes connected to v
    vector<bool> matched; // matched[v] : whether v is matched
    basic_string<int> left; // left[u] : the left node which u is matched to
    basic_string<int> depth; // depth[v] : depth of node v in the layered network
    basic_string<int> iter; // iter[v] : the iterator over the edges going out of v
    int max_match;
 
    Hopcroft_Karp(){}
    Hopcroft_Karp(int _n, int _m){
        init(_n, _m);
    }
 
    void init(int _n, int _m){
        this->n = _n;
        this->m = _m;
        adj.assign(n + 1, {});
    }
 
    void add_edge(int v, int u){
        assert(v && v < n + 1);
        assert(u && u < m + 1);
        adj[v].push_back(u);
    }
 
    bool bfs(){
        depth.assign(n + 1, -1);
        queue<int> q;
        for (int v = 1; v < n + 1; v++){
            if (!matched[v]){
                depth[v] = 0;
                q.push(v);
            }
        }
        bool has_path = 0;
        while (!q.empty()){
            int v = q.front();
            q.pop();
            for (int u : adj[v]){
                if (left[u] == -1){
                    has_path = 1;
                }
                else if (depth[left[u]] == -1){
                    depth[left[u]] = depth[v] + 1;
                    q.push(left[u]);
                }
            }
        }
        return has_path;
    }
 
    bool dfs(int v){
        for (int &i = iter[v]; i < adj[v].size();){
            int u = adj[v][i++];
            if (left[u] == -1 || (depth[left[u]] == depth[v] + 1 && dfs(left[u]))){
                left[u] = v;
                matched[v] = 1;
                return 1;
            }
        }
        depth[v] = -1;
        return 0;
    }
 
    void build(){
        matched.assign(n + 1, 0);
        left.assign(m + 1, -1);
        max_match = 0;
        while (bfs()){
            iter.assign(n + 1, 0);
            for (int v = 1; v < n + 1; v++){
                max_match += (!matched[v] && dfs(v));
            }
        }
    }
 
    vector<bool> vis_l, vis_r;
 
    void dfs2(int v){
        vis_l[v] = 1;
        for (int u : adj[v]){
            if (!vis_r[u] && left[u] != v){
                vis_r[u] = 1;
                if (left[u] != -1 && !vis_l[left[u]]){
                    dfs2(left[u]);
                }
            }
        }
    }
 
    vector<int> min_vertex_cover(){
        vis_l.assign(n, 0);
        vis_r.assign(m, 0);
        for (int v = 1; v < n + 1; v++){
            if (!matched[v] && !vis_l[v]) dfs2(v);
        }
        vector<int> res;
        for (int v = 1; v < n + 1; v++){
            if (!vis_l[v]) res.push_back(v);
        }
        for (int u = 1; u < m + 1; u++){
            if (vis_r[u]) res.push_back(u + n);
        }
        return res;
    }
};