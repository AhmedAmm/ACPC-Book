using Matrix = vector<vector<long long>>;
const long long MOD = 1'000'000'007;

Matrix identity(int n)
{
    Matrix I(n, vector<long long>(n));
    for (int i = 0; i < n; i++)
        I[i][i] = 1;
    return I;
}

Matrix multiply(const Matrix &A, const Matrix &B)
{
    int n = A.size();
    int mid = B.size();
    int m = B[0].size();
    Matrix C(n, vector<long long>(m));
    for (int i = 0; i < n; i++)
        for (int k = 0; k < mid; k++)
        {
            if (A[i][k] == 0)
                continue;
            for (int j = 0; j < m; j++)
                C[i][j] = (C[i][j] + A[i][k] * B[k][j]) % MOD;
        }
    return C;
}

// Apply one transition: result = A * v. A must be n x n and v must have n entries.
vector<long long> multiply(const Matrix &A, const vector<long long> &v)
{
    int n = A.size();
    vector<long long> result(n);
    for (int i = 0; i < n; i++)
        for (int j = 0; j < n; j++)
            result[i] = (result[i] + A[i][j] * v[j]) % MOD;
    return result;
}

Matrix power(Matrix A, long long e)
{
    int n = A.size();
    Matrix result = identity(n);
    while (e > 0)
    {
        if (e & 1)
            result = multiply(result, A);
        A = multiply(A, A);
        e >>= 1;
    }
    return result;
}

// Apply A^e to v without building the full matrix A^e.
vector<long long> apply_power(Matrix A, long long e, vector<long long> v)
{
    while (e > 0)
    {
        if (e & 1)
            v = multiply(A, v);
        A = multiply(A, A);
        e >>= 1;
    }
    return v; // e == 0 returns the original vector
}
