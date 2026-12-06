// Sum of (a[i] XOR a[j]) over all unordered pairs i < j.
// Uses unsigned arithmetic; the final sum must fit in unsigned __int128.
unsigned __int128 sum_pairwise_xor(const vector<uint64_t> &a)
{
    unsigned __int128 answer = 0;
    for (int bit = 0; bit < 64; bit++)
    {
        uint64_t ones = 0;
        for (uint64_t x : a)
            ones += (x >> bit) & 1ULL;
        uint64_t zeros = a.size() - ones;
        answer += (unsigned __int128)ones * zeros * ((unsigned __int128)1 << bit);
    }
    return answer;
}
