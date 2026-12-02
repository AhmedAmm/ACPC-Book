void solve() {
    ll n,k;cin>>n>>k;
    vector<vector<ll>> a;
    for(int i=0;i<n;i++){
        ll t;cin>>t;
        vector<ll> aux(t+1,0);
        for(int j=1;j<=t;j++)cin>>aux[j],aux[j]+=aux[j-1];
        a.pb(aux);
    }
    ll ans=0;
    // invariant: dp = knapsack of all groups OUTSIDE [l, r]
    function<void(int,int,vector<ll>&)> work=[&](int l,int r,vector<ll>& dp){
        if(l==r){
            // dp = everything except group l
            for(int i=0;i<=min((ll)a[l].size()-1,k);i++){
                ans=max(a[l][i]+dp[k-i],ans);
            }
            return;
        }
        ll md=(l+r)/2;
        {
            // go left: add the right half [md+1, r] to dp
            vector<ll> tmp=dp;
            for(int i=md+1;i<=r;i++){
                ll sz=a[i].size()-1;
                ll val=a[i][sz];
                for(int j=k-sz;j>=0;j--){
                    tmp[j+sz]=max(tmp[j+sz],tmp[j]+val);
                }
            }
            work(l,md,tmp);
        }
        {
            // go right: add the left half [l, md] to dp
            vector<ll> tmp=dp;
            for(int i=l;i<=md;i++){
                ll sz=a[i].size()-1;
                ll val=a[i][sz];
                for(int j=k-sz;j>=0;j--){
                    tmp[j+sz]=max(tmp[j+sz],tmp[j]+val);
                }
            }
            work(md+1,r,tmp);
        }
    };
    vector<ll> dp(k+1,0);
    work(0,n-1,dp);
    cout<<ans<<endl;
}