// F(n) = F(n - 1) + F(n - 2), F(0) = 0, F(1) = 1.
// State is [F(t), F(t - 1)]^T, so one step multiplies by this matrix.
const long long MOD = 1'000'000'007;
using Matrix = vector<vector<long long>>;

Matrix multiply(const Matrix &A, const Matrix &B)
{
    Matrix C(2, vector<long long>(2));
    for (int i = 0; i < 2; i++)
        for (int k = 0; k < 2; k++)
            for (int j = 0; j < 2; j++)
                C[i][j] = (C[i][j] + A[i][k] * B[k][j]) % MOD;
    return C;
}

Matrix power(Matrix A, long long e)
{
    Matrix result{{1, 0}, {0, 1}};
    while (e > 0)
    {
        if (e & 1)
            result = multiply(result, A);
        A = multiply(A, A);
        e >>= 1;
    }
    return result;
}

long long fibonacci(long long n)
{
    if (n == 0)
        return 0;
    Matrix step{{1, 1}, {1, 0}};
    return power(step, n - 1)[0][0];
}

void solve()
{
    long long n;
    cin >> n;
    cout << fibonacci(n) << '\n';
}
