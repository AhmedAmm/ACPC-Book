// Returns one longest common subsequence. Time O(n*m), memory O(n*m).
string longest_common_subsequence(const string &a, const string &b)
{
    int n = a.size(), m = b.size();
    vector<vector<int>> dp(n + 1, vector<int>(m + 1));
    for (int i = 1; i <= n; i++)
        for (int j = 1; j <= m; j++)
            if (a[i - 1] == b[j - 1])
                dp[i][j] = dp[i - 1][j - 1] + 1;
            else
                dp[i][j] = max(dp[i - 1][j], dp[i][j - 1]);

    string answer;
    int i = n, j = m;
    while (i > 0 && j > 0)
    {
        if (a[i - 1] == b[j - 1])
        {
            answer.push_back(a[i - 1]);
            --i; --j;
        }
        else if (dp[i - 1][j] >= dp[i][j - 1])
            --i;
        else
            --j;
    }
    reverse(answer.begin(), answer.end());
    return answer;
}

// Returns only the LCS length using bit-parallel DP. C++17, byte alphabet.
int bit_lcs_length(const string &a, const string &b)
{
    int n = a.size();
    int words = (n + 63) / 64;
    if (words == 0) return 0;
    vector<vector<uint64_t>> mask(256, vector<uint64_t>(words));
    for (int i = 0; i < n; i++)
        mask[(unsigned char)a[i]][i / 64] |= 1ULL << (i % 64);

    vector<uint64_t> state(words), x(words), y(words), difference(words);
    for (unsigned char c : b)
    {
        uint64_t carry = 1; // low bit of (state << 1) | 1
        for (int w = 0; w < words; w++)
        {
            x[w] = state[w] | mask[c][w];
            y[w] = (state[w] << 1) | carry;
            carry = state[w] >> 63;
        }

        uint64_t borrow = 0;
        for (int w = 0; w < words; w++)
        {
            uint64_t first = x[w] - y[w];
            uint64_t borrow_first = (x[w] < y[w]);
            difference[w] = first - borrow;
            uint64_t borrow_second = (first < borrow);
            borrow = borrow_first | borrow_second;
            state[w] = x[w] & ~difference[w];
        }
    }

    int answer = 0;
    for (uint64_t word : state)
        answer += __builtin_popcountll(word);
    return answer;
}
