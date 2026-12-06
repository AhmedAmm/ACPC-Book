// best[mask] = maximum value among all submasks of mask.
// Then best[full ^ mask] is the best value on a mask disjoint from mask.
void max_over_submasks(vector<long long> &best, int n)
{
    int total = 1 << n;
    for (int bit = 0; bit < n; bit++)
        for (int mask = 0; mask < total; mask++)
            if (mask & (1 << bit))
                best[mask] = max(best[mask], best[mask ^ (1 << bit)]);
}

// Example: for each input mask, find the maximum value belonging to a
// disjoint input mask. `value[mask]` can be LLONG_MIN when absent.
vector<long long> best_disjoint_values(const vector<long long> &value, int n)
{
    int total = 1 << n;
    vector<long long> best = value;
    max_over_submasks(best, n);

    vector<long long> answer(total, LLONG_MIN);
    int full = total - 1;
    for (int mask = 0; mask < total; mask++)
        answer[mask] = best[full ^ mask];
    return answer;
}
