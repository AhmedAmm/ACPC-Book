struct BinaryTrie
{
    static constexpr int B = 31; // values in [0, 2^31)
    struct Node
    {
        int child[2] = {-1, -1};
        long long count = 0;
    };
    vector<Node> nodes{1};

    void insert(uint32_t x)
    {
        int u = 0;
        nodes[u].count++;
        for (int bit = B - 1; bit >= 0; bit--)
        {
            int d = (x >> bit) & 1U;
            if (nodes[u].child[d] == -1)
            {
                nodes[u].child[d] = nodes.size();
                nodes.emplace_back();
            }
            u = nodes[u].child[d];
            nodes[u].count++;
        }
    }

    bool erase_one(uint32_t x)
    {
        if (count_value(x) == 0)
            return false;
        int u = 0;
        nodes[u].count--;
        for (int bit = B - 1; bit >= 0; bit--)
        {
            u = nodes[u].child[(x >> bit) & 1U];
            nodes[u].count--;
        }
        return true;
    }

    long long count_value(uint32_t x) const
    {
        int u = 0;
        for (int bit = B - 1; bit >= 0; bit--)
        {
            u = nodes[u].child[(x >> bit) & 1U];
            if (u == -1)
                return 0;
        }
        return nodes[u].count;
    }

    // Number of stored x such that (x XOR y) < k. k may be 2^B.
    long long count_xor_less(uint32_t y, uint64_t k) const
    {
        if (k == 0 || nodes[0].count == 0)
            return 0;
        if (k >= (1ULL << B))
            return nodes[0].count;
        long long answer = 0;
        int u = 0;
        for (int bit = B - 1; bit >= 0 && u != -1; bit--)
        {
            int ybit = (y >> bit) & 1U;
            int kbit = (k >> bit) & 1ULL;
            if (kbit)
            {
                int less_branch = nodes[u].child[ybit];
                if (less_branch != -1)
                    answer += nodes[less_branch].count;
                u = nodes[u].child[ybit ^ 1];
            }
            else
                u = nodes[u].child[ybit];
        }
        return answer;
    }

    // Maximum value of x XOR y over stored x. Caller ensures the trie is nonempty.
    uint32_t max_xor(uint32_t y) const
    {
        assert(nodes[0].count > 0);
        uint32_t result = 0;
        int u = 0;
        for (int bit = B - 1; bit >= 0; bit--)
        {
            int ybit = (y >> bit) & 1U;
            int want = ybit ^ 1;
            int next = nodes[u].child[want];
            if (next == -1 || nodes[next].count == 0)
                next = nodes[u].child[ybit], want = ybit;
            if (want != ybit)
                result |= 1U << bit;
            u = next;
        }
        return result;
    }
};
