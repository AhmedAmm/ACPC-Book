struct LD{
    vector<vector<string>> mots;
    vector<AhoCorasick> st;
    int lg;
    LD (int n){
        lg=__lg(n)+1;
        mots.resize(lg);
        st.resize(lg);
        for(int i=0;i<lg;i++){
            mots[i].reserve(1<<lg);
        }
    }

    void add(string s){
        vector<string> aux;
        aux.pb(s);
        for(int i=0;i<lg;i++){
            for(auto x : mots[i]){
                aux.pb(x);
            }
            if(aux.size()==(1<<i)){
                mots[i].swap(aux);
                aux.clear();
                for(auto x : mots[i]){
                    st[i].insert(x);
                }
                st[i].build();
                break;
            }
            mots[i].clear();
            st[i].clear();
        }
    }
    int search(string s){
        int ans=0;
        for(int i=0;i<lg;i++){
            if(mots[i].empty())continue;
            ans+=st[i].search(s);
        }
        return ans;
    }

};