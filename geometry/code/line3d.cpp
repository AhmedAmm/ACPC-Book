struct line3d {
  p3 d, o; // direction, a point
  line3d(p3 p, p3 q) : d(q - p), o(p) {}
  line3d(plane a, plane b) { // intersection, a.n x b.n != 0; ld only
    d = cross(a.n, b.n);
    o = cross(b.n * a.d - a.n * b.d, d) / sq(d);
  }
  ld sqDist(p3 p) { return (ld)sq(cross(d, p - o)) / sq(d); }
  ld dist(p3 p) { return sqrtl(sqDist(p)); }
  bool cmpProj(p3 p, p3 q) { return dot(d, p) < dot(d, q); } // sort along
  p3 proj(p3 p) { return o + d * dot(d, p - o) / sq(d); }      // ld only
  p3 refl(p3 p) { return proj(p) * 2 - p; }                     // ld only
  p3 inter(plane p) { return o - d * p.side(o) / dot(d, p.n); } // ld only
};

ld dist(line3d a, line3d b) {
  p3 n = cross(a.d, b.d);
  if (n == p3()) return a.dist(b.o); // parallel
  return fabsl(dot(b.o - a.o, n)) / abs(n);
}
// point of a closest to b, a and b not parallel; ld only
p3 closestOnL1(line3d a, line3d b) {
  p3 n2 = cross(b.d, cross(a.d, b.d));
  return a.o + a.d * dot(b.o - a.o, n2) / dot(a.d, n2);
}
