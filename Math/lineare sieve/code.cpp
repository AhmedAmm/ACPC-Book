#include <bits/stdc++.h>
using namespace std;

int main() {
    int n = 100;                       // find primes up to n
    vector<int> lp(n + 1, 0);          // lp[i] = smallest prime factor of i
    vector<int> primes;

    for (int i = 2; i <= n; i++) {
        if (lp[i] == 0) {              // i is prime
            lp[i] = i;
            primes.push_back(i);
        }
        for (int p : primes) {
            if (p > lp[i] || (long long)i * p > n) break;
            lp[i * p] = p;             // p is the smallest prime factor of i*p
        }
    }

    for (int p : primes) cout << p << " ";
    cout << "\n";
    return 0;
}   