const int N = 3e5 + 9, mod = 1e9+7;   // <-- the ONLY constant to change (must be < 2^30, see notes)

// ---------- minimal complex number (faster than std::complex) ----------
struct base {
  double x, y;                             // real part, imaginary part
  base() { x = y = 0; }
  base(double x, double y): x(x), y(y) { }
};
inline base operator + (base a, base b) { return base(a.x + b.x, a.y + b.y); }
inline base operator - (base a, base b) { return base(a.x - b.x, a.y - b.y); }
inline base operator * (base a, base b) { return base(a.x * b.x - a.y * b.y, a.x * b.y + a.y * b.x); }
inline base conj(base a) { return base(a.x, -a.y); }

// ---------- precomputed tables, built lazily and shared by all FFT calls ----------
int lim = 1;                               // tables are currently built for size 2^lim
vector<base> roots = {{0, 0}, {1, 0}};     // roots[k + j] = e^(i*pi*j/k), the twiddle for block size 2k
vector<int> rev = {0, 1};                  // bit-reversal permutation for size 2^lim
const double PI = acosl(-1.0);

void ensure_base(int p) {                  // make sure tables support size 2^p
  if(p <= lim) return;
  rev.resize(1 << p);
  for(int i = 0; i < (1 << p); i++) rev[i] = (rev[i >> 1] >> 1) + ((i & 1) << (p - 1));
  roots.resize(1 << p);
  while(lim < p) {
    double angle = 2 * PI / (1 << (lim + 1));
    for(int i = 1 << (lim - 1); i < (1 << lim); i++) {
      roots[i << 1] = roots[i];            // even index: reuse the root from the previous level
      double angle_i = angle * (2 * i + 1 - (1 << lim));
      roots[(i << 1) + 1] = base(cos(angle_i), sin(angle_i)); // odd index: computed directly (no error buildup)
    }
    lim++;
  }
}

// ---------- plain complex FFT, size n = power of two, no modulus involved ----------
void fft(vector<base> &a, int n = -1) {
  if(n == -1) n = a.size();
  assert((n & (n - 1)) == 0);
  int zeros = __builtin_ctz(n);            // log2(n)
  ensure_base(zeros);
  int shift = lim - zeros;                 // rev[] is built for 2^lim, shift it down to log2(n) bits
  for(int i = 0; i < n; i++) if(i < (rev[i] >> shift)) swap(a[i], a[rev[i] >> shift]); // bit reversal
  for(int k = 1; k < n; k <<= 1) {         // butterflies, block half-size k
    for(int i = 0; i < n; i += 2 * k) {
      for(int j = 0; j < k; j++) {
        base z = a[i + j + k] * roots[j + k];
        a[i + j + k] = a[i + j] - z;
        a[i + j] = a[i + j] + z;
      }
    }
  }
}
// NOTE: this is only a forward FFT. The inverse is obtained below by writing
// results at index (sz - i) & (sz - 1) and running the forward FFT again.

// eq = 0: 4 FFTs in total
// eq = 1: 3 FFTs in total (use when a == b, i.e. squaring)
vector<int> multiply(vector<int> &a, vector<int> &b, int eq = 0) {
  int need = a.size() + b.size() - 1;      // size of the result
  int p = 0;
  while((1 << p) < need) p++;
  ensure_base(p);
  int sz = 1 << p;                         // FFT size

  vector<base> A, B;
  if(sz > (int)A.size()) A.resize(sz);

  // ----- STEP 1: split each coefficient x into 15-bit halves and pack them as ONE complex number -----
  //   x = lo + hi * 2^15,   A[i] = lo + i*hi
  //   Both halves must be small so the double FFT stays exact.
  //   With mod < 2^30: lo < 2^15 and hi < 2^15.
  //   (a[i] % mod + mod) % mod normalizes negatives into [0, mod).
  for(int i = 0; i < (int)a.size(); i++) {
    int x = (a[i] % mod + mod) % mod;
    A[i] = base(x & ((1 << 15) - 1), x >> 15);   // (lo, hi)
  }
  fill(A.begin() + a.size(), A.begin() + sz, base{0, 0});
  fft(A, sz);                              // FFT #1

  if(sz > (int)B.size()) B.resize(sz);
  if(eq) copy(A.begin(), A.begin() + sz, B.begin());   // squaring: B = A, saves one FFT
  else {
    for(int i = 0; i < (int)b.size(); i++) {
      int x = (b[i] % mod + mod) % mod;
      B[i] = base(x & ((1 << 15) - 1), x >> 15);
    }
    fill(B.begin() + b.size(), B.begin() + sz, base{0, 0});
    fft(B, sz);                            // FFT #2
  }

  // ----- STEP 2: separate the packed transforms and multiply in the frequency domain -----
  // Since A = FFT(lo + i*hi), and lo, hi are real:
  //   FFT(lo)[i] = (A[i] + conj(A[-i])) / 2
  //   FFT(hi)[i] = (A[i] - conj(A[-i])) / (2i)      (dividing by i = multiplying by r2 = -i)
  // Same for B. The constants fold in the 1/2's and the 1/sz of the inverse FFT.
  double ratio = 0.25 / sz;
  base r2(0, -1), r3(ratio, 0), r4(0, -ratio), r5(0, 1);
  for(int i = 0; i <= (sz >> 1); i++) {    // handle pair (i, j) together
    int j = (sz - i) & (sz - 1);           // j = -i mod sz
    base a1 = (A[i] + conj(A[j])), a2 = (A[i] - conj(A[j])) * r2;   // 2*FFT(a_lo), 2*FFT(a_hi) at i
    base b1 = (B[i] + conj(B[j])) * r3, b2 = (B[i] - conj(B[j])) * r4; // same for b, scaled by 1/sz
    if(i != j) {                           // same computation at index j (roles of i and j swapped)
      base c1 = (A[j] + conj(A[i])), c2 = (A[j] - conj(A[i])) * r2;
      base d1 = (B[j] + conj(B[i])) * r3, d2 = (B[j] - conj(B[i])) * r4;
      A[i] = c1 * d1 + c2 * d2 * r5;       // = lo*lo + i * hi*hi   (frequency domain)
      B[i] = c1 * d2 + c2 * d1;            // = lo*hi + hi*lo       (the cross term)
    }
    A[j] = a1 * b1 + a2 * b2 * r5;         // results are stored at index j (= -i) on purpose:
    B[j] = a1 * b2 + a2 * b1;              // this turns the next forward FFT into an inverse FFT
  }
  fft(A, sz); fft(B, sz);                  // FFT #3 and #4 (the "inverse" ones)

  // ----- STEP 3: round and recombine -----
  //   A.x = sum lo*lo   (weight 2^0)
  //   B.x = sum lo*hi + hi*lo (weight 2^15)
  //   A.y = sum hi*hi   (weight 2^30)
  //   Recombine and reduce mod `mod`. The shifts 15 and 30 MUST match the 15-bit split above.
  vector<int> res(need);
  for(int i = 0; i < need; i++) {
    long long aa = A[i].x + 0.5;           // +0.5 then truncate = round to nearest
    long long bb = B[i].x + 0.5;
    long long cc = A[i].y + 0.5;
    res[i] = (aa + ((bb % mod) << 15) + ((cc % mod) << 30)) % mod;
  }
  return res;
}

// ---------- binary exponentiation of a polynomial (full result, no truncation) ----------
vector<int> pow(vector<int>& a, int p) {
  vector<int> res;
  res.emplace_back(1);                     // the polynomial "1"
  while(p) {
    if(p & 1) res = multiply(res, a);
    a = multiply(a, a, 1);                 // eq = 1 because we square (saves an FFT)
    p >>= 1;
  }
  return res;
}