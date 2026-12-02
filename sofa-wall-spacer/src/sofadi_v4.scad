// Sofa distancer - v4
//
// A plate that lies on the floor. The sofa foot stands in the pocket, the arm
// reaches to the wall and keeps the sofa that far away from it.
//
// v4 changes over v3:
//   * the pocket has a floor: the sofa foot stands ON the part, so the sofa's
//     weight clamps the foot end flat. A strut clamped at one end and pinned
//     at the other takes roughly twice the buckling load of one pinned at
//     both ends, so the arm can be narrower for the same strength.
//   * the arm is narrower than the foot. A full-width push face takes the
//     foot load and a filleted taper carries it into the arm.
// Same as v3: everything is one height (load acts on the slab's centre line),
// the slicer turns the slab into a sandwich (top/bottom solid layers + infill
// core). Print flat, as modelled.

$fn = 200;

/* [Base geometry] */
foot_w         = 66;      // sofa foot size in Y
foot_d         = 66;      // sofa foot size in X
dist_from_wall = 130;     // how far the foot is kept from the wall

/* [Height] */
max_h          = 5;       // hard limit on total height
h              = 5;       // part height (arm, push face, collar)
floor_t        = 0.2*3;   // pocket floor under the foot (raises the sofa this much).
                          //   It is only squeezed between foot and floor, so it can be thin.
ring_w         = 12;      // floor is a ring this wide under the foot edges (0 = solid floor)
window_r       = 6;       // corner radius of the hole in the floor

/* [Collar around the foot] */
collar_t       = 2.4;     // collar side/back wall thickness
pocket_r       = 0;       // corner radius of the foot pocket (0 = square)

/* [Arm] */
arm_w          = 45;      // arm width (stiffness grows linearly with it)
face_d         = 8;       // depth of the full-width push face behind the pocket
taper_l        = 30;      // length of the taper from full width to arm_w

/* [Edge treatment] */
corner_r       = 2.4;     // convex corner radius in plan (<= collar_t keeps the
                          //   collar corner wall full thickness)
fillet_r       = 15;      // concave fillet where the taper meets the arm
chamfer        = 0.8;     // chamfer on the outer top edges
lead_in        = 0.6;     // chamfer on the pocket top edge, helps the foot in
chamfer_step   = 0.2;     // height of one chamfer step (= layer height)

assert(h <= max_h, "part is taller than max_h");
assert(arm_w <= foot_w + 2*collar_t, "arm wider than the collar");

eps = 0.01;

/* ---------- derived ---------- */
width   = foot_w + 2*collar_t;
x_pk0   = collar_t;                     // pocket, back edge
x_pk1   = x_pk0 + foot_d;               // pocket, wall-side edge (push face)
x_face  = x_pk1 + face_d;               // end of the full-width part
x_arm   = x_face + taper_l;             // arm proper starts here
x_wall  = x_pk1 + dist_from_wall;       // touches the wall
y_pk0   = collar_t;
ya0     = (width - arm_w)/2;
ya1     = (width + arm_w)/2;

assert(x_arm < x_wall, "face_d + taper_l longer than the arm");

/* ---------- 2D ---------- */

// rounded rectangle, given by its lower-left corner and its size
module rrect(x, y, dx, dy, r) {
    rr = min(r, dx/2, dy/2);
    if (rr > 0)
        translate([x + rr, y + rr])
            offset(r = rr) square([dx - 2*rr, dy - 2*rr]);
    else
        translate([x, y]) square([dx, dy]);
}

module round_convex(r)  { offset(r = r)  offset(delta = -r) children(); }
module round_concave(r) { offset(r = -r) offset(delta = r)  children(); }

module outline2d() {
    round_convex(corner_r) round_concave(fillet_r)
        polygon([[0, 0], [x_face, 0], [x_arm, ya0], [x_wall, ya0],
                 [x_wall, ya1], [x_arm, ya1], [x_face, width], [0, width]]);
}

module pocket2d() { rrect(x_pk0, y_pk0, foot_d, foot_w, pocket_r); }

/* ---------- 3D ---------- */

// extrude a 2D shape with a stepped 45 deg chamfer on its top edges:
// c > 0 shrinks the shape going up (outer edges), c < 0 grows it (holes)
module top_chamfer_extrude(height, c) {
    n = max(1, ceil(abs(c) / chamfer_step));
    linear_extrude(height - abs(c) + eps) children();
    for (i = [0 : n - 1])
        translate([0, 0, height - abs(c) + abs(c) * i / n])
            linear_extrude(abs(c) / n + (i == n - 1 ? 0 : eps))
                offset(delta = -c * (i + 1) / n) children();
}

module sofadist_v4() {
    difference() {
        top_chamfer_extrude(h, chamfer) outline2d();
        // foot pocket, down to the floor the foot stands on
        translate([0, 0, floor_t])
            top_chamfer_extrude(h - floor_t + eps, -lead_in) pocket2d();
        // hole in the floor, the foot only needs to stand on a ring
        if (ring_w > 0 && 2*ring_w < min(foot_w, foot_d))
            translate([0, 0, -eps])
                linear_extrude(floor_t + 2*eps)
                    rrect(x_pk0 + ring_w, y_pk0 + ring_w,
                          foot_d - 2*ring_w, foot_w - 2*ring_w, window_r);
    }
}

sofadist_v4();
