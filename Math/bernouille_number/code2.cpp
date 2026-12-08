#include <bits/stdc++.h>
using namespace std;
typedef long long ll;
const int M = 1e9+7;
int pw(ll a, ll k){ ll r=1; for(a%=M; k; k>>=1, a=a*a%M) if(k&1) r=r*a%M; return r; }

// returns (1^k + 2^k + ... + n^k) mod 1e9+7
// Time: O(k)   Memory: O(k)   (independent of n; n may be up to ~1e18)
int power_sum(ll n, int k){
    int d = k+2;                                   // points 0..k+1 (degree k+1)
    vector<int> y(d), lp(d), pr, f(d), g(d);
    y[0] = (k==0); if(d>1) y[1]=1;
    for(int i=2;i<d;i++){                          // i^k via linear sieve
        if(!lp[i]){ lp[i]=i; pr.push_back(i); y[i]=pw(i,k); }
        for(int p:pr){ if(p>lp[i] || (ll)i*p>=d) break; lp[i*p]=p; y[i*p]=(ll)y[i]*y[p]%M; }
    }
    for(int i=1;i<d;i++) y[i]=(y[i]+y[i-1])%M;     // y[i] = S(i)
    if(k==0) y[0]=0, y[1]=1;
    if(n<d) return y[n];
    f[0]=1; for(int i=1;i<d;i++) f[i]=(ll)f[i-1]*i%M;
    g[d-1]=pw(f[d-1],M-2); for(int i=d-1;i>0;i--) g[i-1]=(ll)g[i]*i%M;
    vector<int> pre(d+1), suf(d+1);
    pre[0]=suf[d]=1;
    for(int i=0;i<d;i++) pre[i+1]=(ll)pre[i]*((n-i)%M)%M;
    for(int i=d-1;i>=0;i--) suf[i]=(ll)suf[i+1]*((n-i)%M)%M;
    ll ans=0;
    for(int i=0;i<d;i++){
        ll t=(ll)y[i]*pre[i]%M*suf[i+1]%M*g[i]%M*g[d-1-i]%M;
        ans += ((d-1-i)&1) ? M-t : t;
    }
    return ans%M;
}

int main(){
    ll n; int k; scanf("%lld %d",&n,&k);
    printf("%d\n", power_sum(n,k));
}