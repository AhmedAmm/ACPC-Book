// For each vertex, maximum sum on a simple path that starts there and ends
// anywhere (possibly at the starting vertex). Vertex weights may be negative.
vector<long long> best_path_from_each(const vector<long long> &weight,
                                      const vector<vector<int>> &adj)
{
    int n = weight.size();
    vector<long long> down(n), answer(n);
    function<void(int, int)> dfs_down = [&](int u, int parent)
    {
        long long best_child = 0;
        for (int v : adj[u]) if (v != parent)
        {
            dfs_down(v, u);
            best_child = max(best_child, down[v]);
        }
        down[u] = weight[u] + best_child;
    };
    function<void(int, int, long long)> dfs_up = [&](int u, int parent, long long up)
    {
        long long first = 0, second = 0;
        int first_child = -1;
        for (int v : adj[u]) if (v != parent)
        {
            if (down[v] > first)
            {
                second = first;
                first = down[v];
                first_child = v;
            }
            else second = max(second, down[v]);
        }
        answer[u] = weight[u] + max(up, first);
        for (int v : adj[u]) if (v != parent)
        {
            long long sibling = (v == first_child ? second : first);
            long long next_up = max(0LL, weight[u] + max(up, sibling));
            dfs_up(v, u, next_up);
        }
    };
    if (n)
    {
        dfs_down(0, -1);
        dfs_up(0, -1, 0);
    }
    return answer;
}
