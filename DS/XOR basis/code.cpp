struct XorBasis
{
    static constexpr int B = 64;
    unsigned long long b[B]{};

    void insert(unsigned long long x)
    {
        for (int i = B - 1; i >= 0; i--)
        {
            if (((x >> i) & 1ULL) == 0)
                continue;
            if (b[i] == 0)
            {
                b[i] = x;
                return;
            }
            x ^= b[i];
        }
    }

    bool contains(unsigned long long x) const
    {
        for (int i = B - 1; i >= 0; i--)
            if ((x >> i) & 1ULL)
                x ^= b[i];
        return x == 0;
    }

    int rank() const
    {
        int result = 0;
        for (auto x : b)
            result += (x != 0);
        return result;
    }

    unsigned long long max_xor(unsigned long long x = 0) const
    {
        for (int i = B - 1; i >= 0; i--)
            x = max(x, x ^ b[i]);
        return x;
    }
};

// Insert values from left to right. Query max XOR of any subset in [l, r].
struct RangeXorBasis
{
    static constexpr int B = 64;
    unsigned long long b[B]{};
    int pos[B]{};

    void insert(unsigned long long x, int p)
    {
        for (int i = B - 1; i >= 0; i--)
        {
            if (((x >> i) & 1ULL) == 0)
                continue;
            if (b[i] == 0)
            {
                b[i] = x;
                pos[i] = p;
                return;
            }
            if (pos[i] < p)
            {
                swap(b[i], x);
                swap(pos[i], p);
            }
            x ^= b[i];
        }
    }

    unsigned long long max_xor(int left) const
    {
        unsigned long long result = 0;
        for (int i = B - 1; i >= 0; i--)
            if (b[i] && pos[i] >= left)
                result = max(result, result ^ b[i]);
        return result;
    }
};
