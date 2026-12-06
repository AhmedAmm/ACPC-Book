long long largest_subset_sum_at_most(const vector<long long> &a, long long limit)
{
    int n = a.size();
    int mid = n / 2;
    vector<long long> left, right;

    auto enumerate = [&](int begin, int end, vector<long long> &sums)
    {
        int len = end - begin;
        uint64_t total = 1ULL << len;
        sums.resize(total);
        for (uint64_t mask = 1; mask < total; mask++)
        {
            int bit = __builtin_ctzll(mask);
            sums[mask] = sums[mask & (mask - 1)] + a[begin + bit];
        }
    };

    enumerate(0, mid, left);
    enumerate(mid, n, right);
    sort(right.begin(), right.end());

    long long answer = LLONG_MIN; // returned when no subset meets the limit
    for (long long x : left)
    {
        auto it = upper_bound(right.begin(), right.end(), limit - x);
        if (it != right.begin())
            answer = max(answer, x + *prev(it));
    }
    return answer;
}

// Example call: largest_subset_sum_at_most({3, 5, 6, 8}, 10) returns 9.
