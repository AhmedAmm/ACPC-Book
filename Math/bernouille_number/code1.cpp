const int mod = 1e9+7;
const double PI = acos(-1);

struct base {
    double a, b;
    base(double a = 0, double b = 0) : a(a), b(b) {}
    base operator+(const base &c) const { return base(a + c.a, b + c.b); }
    base operator-(const base &c) const { return base(a - c.a, b - c.b); }
    base operator*(const base &c) const { return base(a * c.a - b * c.b, a * c.b + b * c.a); }
};
base cj(base c){ return base(c.a, -c.b); }

void fft(vector<base> &p, bool inv = 0) {
    int n = p.size(), i = 0;
    for (int j = 1; j < n - 1; ++j) {
        for (int k = n >> 1; k > (i ^= k); k >>= 1);
        if (j < i) swap(p[i], p[j]);
    }
    static vector<base> rt; static int N = 0;           // exact roots (no error build-up)
    if (N != n) { N = n; rt.resize(n/2);
        for (int j = 0; j < n/2; j++) rt[j] = base(cos(2*PI*j/n), sin(2*PI*j/n)); }
    for (int l = 1, m; (m = l << 1) <= n; l <<= 1)
        for (int i = 0; i < n; i += m)
            for (int j = 0; j < l; ++j) {
                base w = rt[j * (n/m)]; if (!inv) w.b = -w.b;
                base t = w * p[i+j+l];
                p[i+j+l] = p[i+j] - t;
                p[i+j] = p[i+j] + t;
            }
    if (inv) for (auto &x : p) x.a /= n, x.b /= n;
}

// convolution mod any modulus: 2 forward + 2 inverse FFTs
vector<int> mul(const vector<int>&a, const vector<int>&b){
    int s=a.size()+b.size()-1, n=1; while(n<s) n<<=1;
    vector<base> A(n), B(n), P(n), Q(n);
    for(size_t i=0;i<a.size();i++) A[i]=base(a[i]&32767, a[i]>>15);
    for(size_t i=0;i<b.size();i++) B[i]=base(b[i]&32767, b[i]>>15);
    fft(A); fft(B);
    for(int i=0;i<n;i++){
        int j=(n-i)&(n-1);
        base a1=(A[i]+cj(A[j]))*base(.5,0), a2=(A[i]-cj(A[j]))*base(0,-.5);   // low, high
        base b1=(B[i]+cj(B[j]))*base(.5,0), b2=(B[i]-cj(B[j]))*base(0,-.5);
        P[i]=a1*b1 + base(0,1)*(a1*b2+a2*b1);   // LL + i*LH
        Q[i]=a2*b2;                              // HH
    }
    fft(P,1); fft(Q,1);
    vector<int> r(s);
    for(int i=0;i<s;i++){
        ll x=llround(P[i].a)%mod, y=llround(P[i].b)%mod, z=llround(Q[i].a)%mod;
        r[i]=(x + (y<<15) + (z<<30)%mod)%mod;
    }
    return r;
}

int pw(ll a, ll k){ ll r=1; for(a%=mod; k; k>>=1, a=a*a%mod) if(k&1) r=r*a%mod; return r; }

// 1/A mod x^n via Newton: B <- B(2 - A*B)
vector<int> inverse(const vector<int>&A, int n){
    vector<int> B{pw(A[0],mod-2)};
    for(int m=1;m<n;m<<=1){
        vector<int> a(A.begin(),A.begin()+min((int)A.size(),2*m));
        auto t=mul(a,B); t.resize(2*m);
        for(int&x:t) x=(mod-x)%mod;
        t[0]=(t[0]+2)%mod;
        B=mul(B,t); B.resize(2*m);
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