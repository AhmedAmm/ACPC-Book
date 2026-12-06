// One-based sequence indexing. Define arr, dp, iter, L, R, ans, add(), and rem().
// add/rem update the maintained interval's cost; move(l, r) makes it [l, r].
const long long NEG_INF = numeric_limits<long long>::lowest() / 4;
vector<int> arr;
vector<vector<long long>> dp;
int iter;
int L = 1, R = 0;
long long ans = 0;

void add(int idx); // update ans after adding arr[idx]
void rem(int idx); // update ans after removing arr[idx]

void move_interval(int l, int r)
{
    while (R < r) add(++R);
    while (L > l) add(--L);
    while (R > r) rem(R--);
    while (L < l) rem(L++);
}

void compute_layer(int left, int right, int opt_left, int opt_right)
{
    if (left > right)
        return;
    int mid = (left + right) / 2;
    int best_split = -1;
    long long best_value = NEG_INF;

    for (int split = opt_left; split <= min(opt_right, mid); split++)
    {
        if (dp[iter - 1][split - 1] == NEG_INF)
            continue;
        move_interval(split, mid);
        long long candidate = dp[iter - 1][split - 1] + ans;
        if (candidate > best_value)
        {
            best_value = candidate;
            best_split = split;
        }
    }

    dp[iter][mid] = best_value;
    if (best_split == -1)
        return;
    compute_layer(left, mid - 1, opt_left, best_split);
    compute_layer(mid + 1, right, best_split, opt_right);
}
