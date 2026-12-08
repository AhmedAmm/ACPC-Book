#include <bits/stdc++.h>
using namespace std;
typedef long long ll;
const int mod = 998244353;
int pw(ll a, ll k){ ll r=1; for(a%=mod; k; k>>=1, a=a*a%mod) if(k&1) r=r*a%mod; return r; }

void ntt(vector<int>&a, bool inv){
    int n=a.size();
    for(int i=1,j=0;i<n;i++){ int b=n>>1; for(;j&b;b>>=1) j^=b; j^=b; if(i<j) swap(a[i],a[j]); }
    for(int len=1;len<n;len<<=1){
        ll w=pw(3,(mod-1)/(2*len)); if(inv) w=pw(w,mod-2);
        vector<int> ws(len,1);
        for(int i=1;i<len;i++) ws[i]=ws[i-1]*w%mod;
        for(int i=0;i<n;i+=2*len) for(int j=0;j<len;j++){
            int u=a[i+j], v=(ll)a[i+j+len]*ws[j]%mod;
            a[i+j]=u+v>=mod?u+v-mod:u+v;
            a[i+j+len]=u-v<0?u-v+mod:u-v;
        }
    }
    if(inv){ ll ni=pw(n,mod-2); for(int&x:a) x=x*ni%mod; }
}

// 1/A mod x^n via Newton: B <- B(2 - A*B), one multiplication per doubling
vector<int> inverse(const vector<int>&A, int n){
    vector<int> B{pw(A[0],mod-2)};
    for(int m=1;m<n;m<<=1){
        vector<int> a(A.begin(),A.begin()+min((int)A.size(),2*m)), b=B;
        a.resize(4*m); b.resize(4*m);
        ntt(a,0); ntt(b,0);
        for(int i=0;i<4*m;i++) a[i]=(ll)b[i]*((2-(ll)a[i]*b[i]%mod+mod)%mod)%mod;
        ntt(a,1); a.resize(2*m); B=a;
    }
    B.resize(n); return B;
}

// sum_{i=1}^n i^p = p! [x^{p+1}] (e^{nx}-1) / ((1-e^{-x})/x)
int faulhaber(ll n, int p){
    vector<int> f(p+2), g(p+2);
    f[0]=1; for(int i=1;i<=p+1;i++) f[i]=(ll)f[i-1]*i%mod;
    g[p+1]=pw(f[p+1],mod-2); for(int i=p+1;i>0;i--) g[i-1]=(ll)g[i]*i%mod;
    vector<int> D(p+1);
    for(int i=0;i<=p;i++) D[i]= i&1 ? (mod-g[i+1])%mod : g[i+1];   // (-1)^i/(i+1)!
    auto I=inverse(D,p+1);
    ll ans=0, np=1, nn=n%mod;
    for(int j=1;j<=p+1;j++){ np=np*nn%mod; ans=(ans+np*g[j]%mod*I[p+1-j])%mod; }
    return ans*f[p]%mod;
}

int main(){ ll n; int k; cin>>n>>k; cout<<faulhaber(n,k)<<endl; }