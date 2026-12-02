// Snap-on lower shelf for the X-brace of the wrought-iron plant stand.
// Openwork scroll pattern after the stand's top (pattern.jpg).
// Default orientation: flat top face on the bed; clips/ribs grow upward.
// Origin: X-brace crossing, z=0 = top of the UPPER rod.
$fn = 200;

// --- Stand geometry (MEASURE these) ---
rod_d        = 8.3;    // X-brace rod diameter
leg_gap      = 235;    // inner face-to-face distance between adjacent legs, at X height
leg_d        = 8.4;    // leg diameter
bar_offset   = 8.3;    // how much lower the lower rod's axis is than the upper one's
bump_h       = 3.6;    // joint protrusion above the upper rod at the crossing

// --- Outline ---
leg_clear    = 1.5;    // radial gap between leg and the U-notch
bed_side     = 256;    // Centauri Carbon nominal build width/depth
bed_margin   = 3;      // space per side when centered; use no skirt/brim beyond this
print_ready  = true;   // true: flat top on bed, clips upward
lip_r        = 2.5;    // rounding of the U-notch lips
corner_r     = 55;     // sweeping corner arcs, clear of the cutter exclusion
edge_chamfer = 0.8;    // chamfer on the top outer edge
gap_z        = bump_h + 1.0;   // underside of the lattice above the upper rod

// --- Lattice ---
frame_w      = 6;      // outer frame width
frame_h      = 5;      // outer frame depth
rib_w        = 5;      // cross bars, diagonal ribs, centre ring
rib_h        = 6;      // their depth (stiff beams, hidden below the pattern)
pat_w        = 3.5;    // scroll stroke width
pat_h        = 3.2;    // scroll stroke depth
fillet_r     = 2.2;    // plan-view fillet at every stroke junction
diag_rib     = true;   // ribs along the diagonals (over the rods): much stiffer
ring_r       = 0.20;   // centre ring radius, fraction of half-width

// --- Clips (snap onto the rods) ---
clip_frac    = 0.80;   // clip position along the rod: 0 = crossing, 1 = leg centre
clip_len     = 14;     // clip length along the rod
clip_wall    = 2.0;    // C-ring wall
fit_gap      = 0.25;   // radial clearance around the rod
snap_open    = 6.8;    // mouth width (< rod_d → snap); raise if too tight
lip_chamfer  = 1.0;    // entry chamfer on the mouth
stem_w       = 6;      // stem width across the rod
stem_flare   = 1.5;    // flare stem -> ring
root_flare   = 2.0;    // flare stem -> rib
pad_extra    = 3;      // rib widening around each clip root

// --- Seats (rest on the rods, no snap) ---
seat_fracs   = [0.42]; // positions along the diagonal, same scale as clip_frac
seat_len     = 12;

show_rods    = false;  // ghost of the brace/legs for checking

// --- Derived ---
leg_c  = leg_gap/2 + leg_d/2;           // leg centre, per axis
side   = bed_side - 2*bed_margin;       // trimmed outline; stand spacing stays fixed
H      = side/2 - frame_w/2;            // pattern unit: 1 = frame centreline
corner = leg_c * sqrt(2);               // crossing -> leg centre (clip/seat scale)
R      = rod_d/2 + fit_gap;
top_z  = gap_z + rib_h;
upper_axis = -rod_d/2;
lower_axis = upper_axis - bar_offset;
eps    = 0.01;

// ---------- 2D helpers ----------
module rsq(s, r) { offset(r) square(s - 2*r, center = true); }

function arcp(c, r0, r1, a0, a1, n = 60) =
    [for (i = [0:n]) let(t = i/n, a = a0 + (a1 - a0)*t, r = r0 + (r1 - r0)*t) c + r*[cos(a), sin(a)]];
function egg(c, rx, ry, rot, pinch, n = 90) =
    [for (i = [0:n]) let(t = 360*i/n, p = [rx*cos(t), ry*sin(t)*(1 - pinch*(1 - cos(t))/2)])
        c + [p.x*cos(rot) - p.y*sin(rot), p.x*sin(rot) + p.y*cos(rot)]];
function bez(p0, p1, p2, n = 30) = [for (i = [0:n]) let(t = i/n) (1-t)^2*p0 + 2*(1-t)*t*p1 + t^2*p2];
function sc(pts) = [for (p = pts) p*H];
function argmin(v) = let(m = min(v)) [for (i = [0:len(v)-1]) if (v[i] == m) i][0];
function nearest(p, pts) = pts[argmin([for (q = pts) norm(q - p)])];
function lowest(pts)  = pts[argmin([for (q = pts) q.y])];
function leftmost(pts) = pts[argmin([for (q = pts) q.x])];
function rightmost(pts) = pts[argmin([for (q = pts) -q.x])];

module path(pts, w) for (i = [0:len(pts)-2]) hull() { translate(pts[i]) circle(d = w); translate(pts[i+1]) circle(d = w); }
module fillet2d(r) offset(r = -r) offset(delta = r) children();

// ---------- pattern (normalized, one octant: 0 <= y <= x) ----------
e_loop   = egg([0.60, 0.22], 0.40, 0.17, 22, 0.6);
e_scroll = arcp([0.70, 0.21], 0.11, 0.045, 250, 250 + 320);
h_c      = [0.83, 0.70];
h_start  = h_c + 0.14*[cos(-70), sin(-70)];
h_lobe   = arcp(h_c, 0.14, 0.06, -70, 250);
h_lead   = bez([0.46, 0.46], [0.68, 0.44], h_start);

module octant_pattern() {
    path(sc(e_loop), pat_w);
    path(sc(e_scroll), pat_w);
    path(sc(h_lead), pat_w);
    path(sc(h_lobe), pat_w);
    // collars tying the scrolls to their neighbours
    let(p = lowest(e_loop))       path(sc([p, [p.x, 0]]), pat_w);
    let(p = leftmost(e_loop))     path(sc([p, p/norm(p)*ring_r]), pat_w);
    let(p = rightmost(e_loop))    path(sc([p, [1, p.y]]), pat_w);
    let(p = e_scroll[0])          path(sc([p, nearest(p, e_loop)]), pat_w);
    let(p = rightmost(h_lobe))    path(sc([p, [1, p.y]]), pat_w);
}

module octant_ribs() {
    path(sc([[ring_r, 0], [1, 0]]), rib_w);                    // cross bar
    if (diag_rib) path(sc([[ring_r, ring_r]/sqrt(2), [1, 1]]), rib_w);
}

module d4() for (r = [0:3]) rotate(90*r) { children(); mirror([1, -1]) children(); }

module clip_pads() for (a = [45:90:315]) rotate(a)
    translate([clip_frac*corner, 0]) hull() for (s = [-1, 1])
        translate([s*(clip_len/2 + root_flare), 0]) circle(d = stem_w + 2*root_flare + 2*pad_extra);

// Continuous quarter-circle corners echo the scrollwork and blend into the sides.
// The arcs stop short of the legs; brace clips locate the shelf.
module footprint2d() rsq(side, corner_r);

// Retain leg clearance if outline parameters are enlarged later.
module outline2d() offset(r = lip_r) offset(delta = -lip_r) offset(r = -lip_r) offset(delta = lip_r)
    difference() {
        footprint2d();
        for (a = [45:90:315]) rotate(a) hull() {
            translate([corner, 0]) circle(d = leg_d + 2*leg_clear);
            translate([corner + side, 0]) circle(d = leg_d + 2*leg_clear);
        }
    }

module frame2d() difference() { outline2d(); offset(delta = -frame_w) outline2d(); }

module ribs2d() intersection() {
    union() {
        frame2d();
        d4() octant_ribs();
        difference() { circle(ring_r*H + rib_w/2); circle(ring_r*H - rib_w/2); }
        clip_pads();
    }
    outline2d();
}

module pattern2d() {
    d4() octant_pattern();
    path(sc(arcp([0, 0], ring_r - 0.01, 0.03, 90, 90 + 600, 120)), pat_w);   // centre spiral
}

// ---------- 3D ----------
module chamfer_body(steps = 4) {
    translate([0, 0, -50]) linear_extrude(top_z + 50 - edge_chamfer + eps) outline2d();
    for (i = [1:steps]) translate([0, 0, top_z - edge_chamfer*(1 - (i - 1)/steps)])
        linear_extrude(edge_chamfer/steps + eps) offset(delta = -edge_chamfer*i/steps) outline2d();
}

module lattice() intersection() {
    union() {
        translate([0, 0, gap_z]) linear_extrude(rib_h) intersection() { ribs2d(); offset(delta = -frame_w + eps) outline2d(); }
        translate([0, 0, top_z - frame_h]) linear_extrude(frame_h) frame2d();
        translate([0, 0, top_z - pat_h]) linear_extrude(pat_h)
            intersection() { fillet2d(fillet_r) { ribs2d(); pattern2d(); } outline2d(); }
    }
    chamfer_body();
}

// One clip, rod along X, rod axis at z = axis_z.
module clip(axis_z) {
    ro      = R + clip_wall;
    mouth_z = axis_z - sqrt(R*R - (snap_open/2)^2);
    top     = gap_z + eps;
    difference() {
        union() {
            translate([0, 0, axis_z]) rotate([0, 90, 0]) cylinder(r = ro, h = clip_len, center = true);
            hull() {
                translate([-clip_len/2, -stem_w/2, axis_z + R]) cube([clip_len, stem_w, top - axis_z - R]);
                translate([-clip_len/2, -stem_w/2 - stem_flare, axis_z + ro - stem_flare - 0.5]) cube([clip_len, stem_w + 2*stem_flare, eps]);
            }
            hull() {
                translate([-clip_len/2, -stem_w/2, top - root_flare - eps]) cube([clip_len, stem_w, eps]);
                translate([-clip_len/2 - root_flare, -stem_w/2 - root_flare, top - eps])
                    cube([clip_len + 2*root_flare, stem_w + 2*root_flare, eps]);
            }
        }
        translate([0, 0, axis_z]) rotate([0, 90, 0]) cylinder(r = R, h = clip_len + 2*root_flare + 2, center = true);
        translate([0, 0, axis_z - ro - 1]) linear_extrude(ro + 1 - (axis_z - mouth_z) + eps) square([clip_len + 2, snap_open], center = true);
        hull() {
            translate([0, 0, mouth_z - eps]) rotate([0, 90, 0]) linear_extrude(clip_len + 2, center = true) square([eps, snap_open], center = true);
            translate([0, 0, axis_z - ro - eps]) rotate([0, 90, 0]) linear_extrude(clip_len + 2, center = true) square([eps, snap_open + 2*lip_chamfer], center = true);
        }
    }
}

// Saddle resting on a rod: carries load straight into the brace.
module seat(axis_z) difference() {
    translate([-seat_len/2, -rib_w/2, axis_z]) cube([seat_len, rib_w, gap_z - axis_z + eps]);
    translate([0, 0, axis_z]) rotate([0, 90, 0]) cylinder(r = R, h = seat_len + 2, center = true);
}

module under_parts() for (s = [-1, 1]) {
    rotate(45)  translate([s*clip_frac*corner, 0, 0]) clip(upper_axis);
    rotate(-45) translate([s*clip_frac*corner, 0, 0]) clip(lower_axis);
    for (f = seat_fracs) {
        rotate(45)  translate([s*f*corner, 0, 0]) seat(upper_axis);
        rotate(-45) translate([s*f*corner, 0, 0]) seat(lower_axis);
    }
}

module preview() {
    %rotate(45)  translate([0, 0, upper_axis]) rotate([0, 90, 0]) cylinder(d = rod_d, h = corner*2.1, center = true);
    %rotate(-45) translate([0, 0, lower_axis]) rotate([0, 90, 0]) cylinder(d = rod_d, h = corner*2.1, center = true);
    %cylinder(d = 8, h = bump_h);
    %for (a = [45:90:315]) rotate(a) translate([corner, 0, -40]) cylinder(d = leg_d, h = 80);
}

module shelf() {
    lattice();
    under_parts();
    if (show_rods) preview();
}

if (print_ready) translate([0, 0, top_z]) rotate([180, 0, 0]) shelf();
else shelf();
