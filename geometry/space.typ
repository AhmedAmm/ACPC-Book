#import "util.typ": *

== 3D geometry

Same `T`, `ld`, `EPS`, `PI` as in 2D; `pt` is only needed by `coords`.

=== Points and vectors

#code("p3.cpp")

#ntable(
  [`cross(v, w)`], [a vector $perp$ to $v$ and $w$, length $abs(v) abs(w) sin theta$; $(v, w, v times w)$ is right-handed],
  [`orient(p, q, r, s)`], [$(Q - P) times (R - P) dot.op (S - P)$ $= 6 dot.op$ signed volume of $P Q R S$; $> 0$: $S$ on the side of the normal of $P Q R$],
  [`orientByNormal`], [orientation of $P, Q, R$ in their plane, seen from the tip of $n$ ($> 0$ ccw); with $n = (0, 0, 1)$ it is the 2D `orient`],
  [`angle(v, w)`], [$in [0, pi]$, accurate near $0$ and $pi$ (unlike `acosl`)],
  [`ll` overflow], [`orient` of differences and `volume6` safe for $abs(x) <= 5 dot.op 10^5$; `cross` of differences for $abs(x) <= 10^9$. Else use `__int128` or `ld`],
)

=== Planes

#code("plane.cpp")

#ntable(
  [`plane(n, d)`], [points $P$ with $n dot.op P = d$; `plane(a, b, c, d)`: $a x + b y + c z = d$],
  [`plane(p, q, r)`], [normal $(Q - P) times (R - P)$: $P Q R$ is ccw seen from above],
  [`side(p)`], [$> 0$ above (side of $n$), $< 0$ below, $= 0$ on; $abs(side) = abs(n) dot.op "dist"$. `side` of `plane(p, q, r)` $=$ `orient(p, q, r, ·)`],
  [`translate(t)`, `shiftUp(e)`], [move by the vector $t$; move by distance $e$ along $n$],
  [`coords(p, q, r)`], [coplanar points $->$ 2D (`pos2d`) to reuse the 2D code; `pos3d` changes the frame. Exact alternative with `ll`: drop the coordinate where $abs(n)$ is largest (if that component of $n$ is $< 0$ the orientation flips)],
)

=== Lines

#code("line3d.cpp")

#ntable(
  [`line3d(p, q)`], [through $P$ and $Q$, $d = Q - P$, $o = P$],
  [`line3d(a, b)`], [intersection of two non-parallel planes],
  [`sqDist`, `dist`], [$dist(P, l) = abs(d times (P - o)) / abs(d)$],
  [`cmpProj(p, q)`], [`p` before `q` along $d$; sort with it],
  [`inter(p)`], [with a plane, needs $d dot.op n != 0$ (else parallel: $l subset p$ iff `p.side(o) == 0`)],
  [`dist(a, b)`], [between two lines (skew or parallel)],
  [`closestOnL1(a, b)`], [point of $a$ nearest to $b$; the nearest of $b$ is `closestOnL1(b, a)`],
)

=== Convex hull and polyhedra

#code("hull3d.cpp")

#ntable(
  [`hull3d(p)`], [incremental, $O(n^2)$. Faces are triangles, outward normal `cross(p[b] - p[a], p[c] - p[a])`. Coplanar faces come out triangulated. Points inside / duplicates are fine],
  [Coplanar points], [4 coplanar hull points break it: with `ld`, add a random $plus.minus 10^(-9)$ to every coordinate (the returned indices still refer to the original points)],
  [`volume6(p, f)`], [$6 dot.op$ volume for any closed polyhedron, faces split in triangles, ccw seen from outside; the origin can be anywhere. Polygonal faces: fan $f_0 f_(i) f_(i+1)$],
  [Surface area], [$1 / 2 sum abs((B - A) times (C - A))$ over the triangles],
  [Centroid of the solid], [$display((sum det(A, B, C) thin (A + B + C) / 4) / (sum det(A, B, C)))$ over the triangles],
)

=== Formulas

#ftable(
  title: [Vectors --- $[u, v, w] = (u times v) dot.op w = det(u, v, w)$],
  [Cross product], $ v times w = (v_y w_z - v_z w_y, thick v_z w_x - v_x w_z, thick v_x w_y - v_y w_x) $,
  [Properties], $ w times v = -v times w, quad v times v = 0, quad (v times w) dot.op v = 0 $,
  [Lagrange], $ abs(v times w)^2 = abs(v)^2 abs(w)^2 - (v dot.op w)^2 $,
  [Double cross (BAC -- CAB)], $ a times (b times c) = b (a dot.op c) - c (a dot.op b) $,
  [Triple product], $ [u, v, w] = [v, w, u] = [w, u, v] = -[v, u, w] $,
  [$u, v, w$ coplanar], $ [u, v, w] = 0 $,
  [Area of the triangle $A B C$], $ 1 / 2 abs((B - A) times (C - A)) $,
  [Volume of the tetrahedron $A B C D$], $ 1 / 6 abs(orient(A, B, C, D)) $,
  [Volume of the parallelepiped], $ abs([u, v, w]) $,
  [Rotate $v$ by $theta$ around the unit axis $k$ \ (ccw seen from the tip of $k$)], $ v cos theta + (k times v) sin theta + k (k dot.op v)(1 - cos theta) $,
)

Plane $p = (n, d)$, $side(P) = n dot.op P - d$; line $l = (d_l, o)$; $theta$ angles in $[0, pi / 2]$.

#ftable(
  title: [Planes and lines],
  [Distance to $p$], $ dist(P, p) = abs(side(P)) / abs(n) $,
  [Projection, reflection], $ P - n thin side(P) / abs(n)^2, quad P - n thin (2 side(P)) / abs(n)^2 $,
  [Through $P$, $Q$, $R$], $ n = (Q - P) times (R - P), quad d = n dot.op P $,
  [$p_1 parallel p_2$], $ n_1 times n_2 = 0 $,
  [Angle between planes], $ theta = min(phi, pi - phi), quad phi = angl(n_1, n_2) $,
  [$l parallel p$ / $l perp p$], $ d_l dot.op n = 0 quad "/" quad d_l times n = 0 $,
  [Angle between $l$ and $p$], $ pi / 2 - theta, quad theta "the angle between" d_l "and" n $,
  [Intersection of $l$ and $p$], $ o - d_l thin side(o) / (d_l dot.op n) $,
  [Two planes meet in], $ d = n_1 times n_2, quad o = ((d_1 n_2 - d_2 n_1) times d) / abs(d)^2 $,
  [Three planes meet in \ ($[n_1, n_2, n_3] != 0$)], $ (d_1 (n_2 times n_3) + d_2 (n_3 times n_1) + d_3 (n_1 times n_2)) / [n_1, n_2, n_3] $,
  [Distance from $P$ to $l$], $ abs(d_l times (P - o)) / abs(d_l) $,
  [Distance between lines], [$ abs((o_2 - o_1) dot.op n) / abs(n), quad n = d_1 times d_2 $ (if $n = 0$: parallel, use point--line)],
  [$l_1$, $l_2$ coplanar], $ (o_2 - o_1) dot.op (d_1 times d_2) = 0 $,
  [Closest point of $l_1$ to $l_2$], $ o_1 + d_1 ((o_2 - o_1) dot.op n_2) / (d_1 dot.op n_2), quad n_2 = d_2 times (d_1 times d_2) $,
)

Sphere of center $C$, radius $r$; $phi$ latitude $in [-pi / 2, pi / 2]$, $lambda$ longitude.

#ftable(
  title: [Spheres and solids],
  [Spherical coordinates], $ (r cos phi cos lambda, thick r cos phi sin lambda, thick r sin phi) $,
  [Back], $ phi = arcsin(z / r), quad lambda = atan2(y, x) $,
  [Great-circle distance], [$ r dot.op angl(A - C, B - C) $ or haversine: $ 2 r arcsin sqrt(sin^2 ((Delta phi) / 2) + cos phi_1 cos phi_2 sin^2 ((Delta lambda) / 2)) $],
  [Line $o + t d$ and sphere], [$abs(d)^2 t^2 + 2 t thin d dot.op (o - C) + abs(o - C)^2 - r^2 = 0$],
  [Plane at distance $h < r$ cuts a circle], [center $proj_p (C)$, radius $sqrt(r^2 - h^2)$],
  [Sphere], $ V = 4 / 3 pi r^3, quad A = 4 pi r^2 $,
  [Cap of height $h$], $ V = (pi h^2 (3 r - h)) / 3, quad A = 2 pi r h $,
  [Spherical triangle (angles $alpha, beta, gamma$)], $ A = r^2 (alpha + beta + gamma - pi) $,
  [Cone (slant $s$), cylinder], $ V = 1 / 3 pi r^2 h, quad A_"side" = pi r s; quad V = pi r^2 h $,
  [Pyramid, frustum (areas $A_1$, $A_2$)], $ V = 1 / 3 A h, quad V = h / 3 (A_1 + A_2 + sqrt(A_1 A_2)) $,
  [Euler (convex polyhedron)], $ V - E + F = 2 $,
)
