struct plane {
  p3 n; // normal
  T d;  // points p with dot(n, p) = d
  plane(p3 n, T d) : n(n), d(d) {}
  plane(T a, T b, T c, T d) : n(a, b, c), d(d) {} // ax + by + cz = d
  plane(p3 n, p3 p) : n(n), d(dot(n, p)) {}
  plane(p3 p, p3 q, p3 r) : plane(cross(q - p, r - p), p) {} // n: PQR ccw
  T side(p3 p) { return dot(n, p) - d; } // > 0 above (side of n)
  ld dist(p3 p) { return fabsl(side(p)) / abs(n); }
  plane translate(p3 t) { return {n, d + dot(n, t)}; }
  plane shiftUp(ld e) { return plane(n, d + e * abs(n)); } // ld only
  p3 proj(p3 p) { return p - n * side(p) / sq(n); }     // ld only
  p3 refl(p3 p) { return p - n * 2 * side(p) / sq(n); } // ld only
};

// orthonormal frame with origin P, x towards Q, PQR in the plane z = 0
struct coords { // ld only
  p3 o, dx, dy, dz;
  coords(p3 p, p3 q, p3 r) : o(p) {
    dx = unit(q - p), dz = unit(cross(dx, r - p)), dy = cross(dz, dx);
  }
  pt pos2d(p3 p) { return {dot(p - o, dx), dot(p - o, dy)}; }
  p3 pos3d(p3 p) { return {dot(p - o, dx), dot(p - o, dy), dot(p - o, dz)}; }
};
