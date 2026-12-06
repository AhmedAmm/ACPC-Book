struct FrequencySegmentTree
{
    int n;
    vector<long long> sum;
    explicit FrequencySegmentTree(int n) : n(n), sum(4 * n) {}

    void add(int p, long long value, int node, int left, int right)
    {
        if (left == right)
        {
            sum[node] += value;
            return;
        }
        int mid = (left + right) / 2;
        if (p <= mid) add(p, value, node * 2, left, mid);
        else add(p, value, node * 2 + 1, mid + 1, right);
        sum[node] = sum[node * 2] + sum[node * 2 + 1];
    }

    void add(int p, long long value) { add(p, value, 1, 0, n - 1); }

    // 1-based order statistic; all leaf frequencies must stay nonnegative.
    int kth(long long k, int node, int left, int right) const
    {
        assert(1 <= k && k <= sum[node]);
        if (left == right) return left;
        int mid = (left + right) / 2;
        if (k <= sum[node * 2]) return kth(k, node * 2, left, mid);
        return kth(k - sum[node * 2], node * 2 + 1, mid + 1, right);
    }

    int kth(long long k) const
    {
        assert(n > 0 && 1 <= k && k <= sum[1]);
        return kth(k, 1, 0, n - 1);
    }
};
