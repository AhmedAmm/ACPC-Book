// same T, ld, EPS as in 2D
struct p3 {
  T x, y, z;
  p3() : x(0), y(0), z(0) {}
  p3(T x, T y, T z) : x(x), y(y), z(z) {}
  p3 operator+(p3 p) const { return {x + p.x, y + p.y, z + p.z}; }
  p3 operator-(p3 p) const { return {x - p.x, y - p.y, z - p.z}; }
  p3 operator*(T d) const { return {x * d, y * d, z * d}; }
  p3 operator/(T d) const { return {x / d, y / d, z / d}; } // ld only
  bool operator==(p3 p) const { return x == p.x && y == p.y && z == p.z; }
  bool operator<(p3 p) const { return tie(x, y, z) < tie(p.x, p.y, p.z); }
};

T dot(p3 v, p3 w) { return v.x * w.x + v.y * w.y + v.z * w.z; }
p3 cross(p3 v, p3 w) {
  return {v.y * w.z - v.z * w.y, v.z * w.x - v.x * w.z, v.x * w.y - v.y * w.x};
}
T sq(p3 p) { return dot(p, p); } // |p|^2, exact
ld abs(p3 p) { return sqrtl(sq(p)); }
p3 unit(p3 p) { return p / abs(p); } // ld only
// > 0: S above plane PQR (PQR ccw seen from S), 0: coplanar
T orient(p3 p, p3 q, p3 r, p3 s) { return dot(cross(q - p, r - p), s - p); }
// 2D orient of P, Q, R seen from the tip of n (n normal to their plane)
T orientByNormal(p3 p, p3 q, p3 r, p3 n) { return dot(cross(q - p, r - p), n); }
// angle between v and w in [0, pi]
ld angle(p3 v, p3 w) { return atan2l(abs(cross(v, w)), dot(v, w)); }
