void radixSort(vector<ll>& a) {
    int n = a.size();
    vector<ull> cur(n), tmp(n);

    // flip the sign bit so signed order matches unsigned order
    for (int i = 0; i < n; i++) cur[i] = (ull)a[i] ^ 0x8000000000000000ull;

    for (int shift = 0; shift < 64; shift += 8) {
        int cnt[257] = {0};
        for (int i = 0; i < n; i++) cnt[((cur[i] >> shift) & 255) + 1]++;
        for (int i = 0; i < 256; i++) cnt[i + 1] += cnt[i];
        for (int i = 0; i < n; i++) tmp[cnt[(cur[i] >> shift) & 255]++] = cur[i];
        swap(cur, tmp);
    }

    for (int i = 0; i < n; i++) a[i] = (ll)(cur[i] ^ 0x8000000000000000ull);
}


void radixSort(vector<int>& a) {
    int n = a.size();
    vector<unsigned> cur(n), tmp(n);

    // flip the sign bit so signed order matches unsigned order
    for (int i = 0; i < n; i++) cur[i] = (unsigned)a[i] ^ 0x80000000u;

    for (int shift = 0; shift < 32; shift += 8) {
        int cnt[257] = {0};
        for (int i = 0; i < n; i++) cnt[((cur[i] >> shift) & 255) + 1]++;
        for (int i = 0; i < 256; i++) cnt[i + 1] += cnt[i];
        for (int i = 0; i < n; i++) tmp[cnt[(cur[i] >> shift) & 255]++] = cur[i];
        swap(cur, tmp);
    }

    for (int i = 0; i < n; i++) a[i] = (int)(cur[i] ^ 0x80000000u);
}