#include <bits/stdc++.h>
using namespace std;
using ll = long long;

int main(){
    ios::sync_with_stdio(false);
    cin.tie(nullptr);

    int N, M;
    cin >> N >> M;
    vector<vector<int>> adj(N+1);
    vector<int> deg(N+1, 0);
    for(int i = 0; i < M; i++){
        int x,y;
        cin >> x >> y;
        adj[x].push_back(y);
        adj[y].push_back(x);
        deg[x]++; deg[y]++;
    }

    // 1) sort vertices by degree descending
    vector<int> order(N);
    iota(order.begin(), order.end(), 1);
    sort(order.begin(), order.end(),
         [&](int a, int b){ return deg[a] > deg[b]; });

    // 2) find k = max i with deg(v_i) >= i-1
    int k = 0;
    for(int i = 1; i <= N; i++){
        if(deg[order[i-1]] >= i-1) k = i;
        else break;
    }

    // 3) mark clique candidates A = order[0..k-1]
    vector<char> inA(N+1, 0);
    for(int i = 0; i < k; i++) inA[order[i]] = 1;

    // 4) count edges inside A
    ll cntA = 0;
    for(int i = 0; i < k; i++){
        int u = order[i];
        for(int v: adj[u]){
            if(inA[v]) cntA++;
        }
    }
    // every edge counted twice
    cntA /= 2;

    // 5) verify A is clique and B is independent
    ll wantA = (ll)k*(k-1)/2;
    if(cntA != wantA){
        cout << "NO\n";
        return 0;
    }
    for(int i = k; i < N; i++){
        int u = order[i];
        for(int v: adj[u]){
            if(!inA[v]){
                cout << "NO\n";
                return 0;
            }
        }
    }

    cout << "YES\n";
    return 0;
}