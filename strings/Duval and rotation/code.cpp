// Duval factorization. Concatenating the result reproduces s.
vector<string> lyndon_factorization(const string &s)
{
    int n = s.size();
    vector<string> factors;
    for (int i = 0; i < n;)
    {
        int j = i + 1, k = i;
        while (j < n && s[k] <= s[j])
        {
            if (s[k] < s[j]) k = i;
            else ++k;
            ++j;
        }
        while (i <= k)
        {
            int len = j - k;
            factors.push_back(s.substr(i, len));
            i += len;
        }
    }
    return factors;
}

// Booth's algorithm: index of the lexicographically smallest rotation.
int min_rotation_index(const string &s)
{
    int n = s.size();
    if (n == 0) return 0;
    string doubled = s + s;
    int i = 0, j = 1, k = 0;
    while (i < n && j < n && k < n)
    {
        char a = doubled[i + k], b = doubled[j + k];
        if (a == b) { ++k; continue; }
        if (a > b)
        {
            i += k + 1;
            if (i <= j) i = j + 1;
        }
        else
        {
            j += k + 1;
            if (j <= i) j = i + 1;
        }
        k = 0;
    }
    return min(i, j);
}

string minimum_rotation(const string &s)
{
    if (s.empty()) return s;
    int start = min_rotation_index(s);
    return s.substr(start) + s.substr(0, start);
}
