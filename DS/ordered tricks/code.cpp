struct RunningMedian
{
    multiset<long long> low, high;

    void rebalance()
    {
        while (low.size() > high.size() + 1)
        {
            auto it = prev(low.end());
            high.insert(*it);
            low.erase(it);
        }
        while (low.size() < high.size())
        {
            auto it = high.begin();
            low.insert(*it);
            high.erase(it);
        }
    }

    void insert(long long x)
    {
        if (low.empty() || x <= *low.rbegin()) low.insert(x);
        else high.insert(x);
        rebalance();
    }

    bool erase_one(long long x)
    {
        auto it = low.find(x);
        if (it != low.end()) low.erase(it);
        else
        {
            it = high.find(x);
            if (it == high.end()) return false;
            high.erase(it);
        }
        rebalance();
        return true;
    }

    long long median() const
    {
        assert(!low.empty());
        return *low.rbegin(); // lower median for even size
    }
};

struct DisjointIntervals
{
    map<long long, long long> ranges; // inclusive [left, right]

    void insert(long long left, long long right)
    {
        if (left > right) return;
        auto it = ranges.lower_bound(left);
        if (it != ranges.begin())
        {
            auto prev_it = prev(it);
            if (prev_it->second >= left) it = prev_it;
        }
        while (it != ranges.end() && it->first <= right)
        {
            if (it->second < left) { ++it; continue; }
            left = min(left, it->first);
            right = max(right, it->second);
            it = ranges.erase(it);
        }
        ranges[left] = right;
    }

    void erase(long long left, long long right)
    {
        if (left > right) return;
        auto it = ranges.lower_bound(left);
        if (it != ranges.begin())
        {
            auto prev_it = prev(it);
            if (prev_it->second >= left) it = prev_it;
        }
        vector<pair<long long, long long>> keep;
        while (it != ranges.end() && it->first <= right)
        {
            long long a = it->first, b = it->second;
            if (b < left) { ++it; continue; }
            it = ranges.erase(it);
            if (a < left) keep.push_back({a, left - 1});
            if (b > right && right != LLONG_MAX) keep.push_back({right + 1, b});
        }
        for (auto [a, b] : keep) ranges[a] = b;
    }
};
