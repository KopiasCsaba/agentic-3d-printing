$fn = 200;

// Shelf bracket and snap-in screw cover.
// Bracket frame: legs on x=0 and z=0, open diagonal face on x+z=size.
// Cover frame: u along the diagonal, v along y,
// w = depth into the bracket from the diagonal face (w=0 is the outer face).

// --- What to output ---
part = "exploded"; // [cover,bracket,assembly,exploded,check_orig,check_mod]
preview_offset = 13;

// --- Measured bracket geometry ---
size   = 15;    // outer leg length / prism width
wall   = 2;     // leg and end-wall thickness
r_fil  = 1;     // fillet radius on all inner pocket corners
corner_setback = 0.45; // additional rounding at the two three-way corners
screw_d = 4;
screw_land = 0.75;  // depth from the mounting face to the countersink
screw_sink_angle = 90;
back_screw_yz_offset = [-0.417672, -0.170439]; // relative to the leg center

// --- Cover ---
plate_t   = 1.2;  // thickness of the flush plate
gap_leg   = 0.2;  // clearance to the leg faces
gap_side  = 0.1;  // clearance to the end walls (skirt side)
skirt_t   = 0.9;  // skirt wall thickness (thin = flexible)
skirt_d   = 4.6;  // skirt depth below the outer face
edge_ch   = 0.3;  // chamfer on the visible edge of the plate
pry_w     = 3;    // pry notch width (0 = none)
pry_d     = 0.6;  // pry notch depth

// --- Snap ridge on the skirts / groove in the bracket ---
bump_h    = 0.35; // ridge height (45 deg flanks both sides)
bump_w    = 3.9;  // depth (w) of the ridge centre
bump_end  = 0.4;  // ridge stops this far from the skirt's slanted end
groove_x  = 0.05; // extra groove depth beyond the ridge
groove_l  = 0.5;  // extra groove length at each end

// --- Derived ---
s2     = sqrt(2);
half_v = size/2 - wall;                    // pocket half-width in v (5.5)
ctr    = size/2;                           // face centre (7.5, *, 7.5)
groove_d = bump_h + gap_side + groove_x;
// half-length of the ridge along u (skirt span at the ridge tip, minus margin)
bump_hl = (ctr - wall - r_fil - gap_leg)*s2 - (bump_w + bump_h) - bump_end;
eps = 0.01;

// cover frame (u,v,w) -> bracket frame
M = [[-1/s2, 0, -1/s2, ctr],
     [ 0,    1,  0,    ctr],
     [ 1/s2, 0, -1/s2, ctr],
     [ 0,    0,  0,    1  ]];
// inverse (rotation transposed)
Mi = [[-1/s2, 0,  1/s2, 0  ],
      [ 0,    1,  0,   -ctr],
      [-1/s2, 0, -1/s2, ctr*s2],
      [ 0,    0,  0,    1  ]];

// Cover fitting envelope, shrunk by gl from legs and ge from end walls.
module pocket(gl, ge) {
    lo = wall + gl;
    big = 3*size;
    intersection() {
        // leg/leg fillet (edge along y)
        translate([0, size, 0]) rotate([90, 0, 0])
            linear_extrude(size) translate([lo + r_fil, lo + r_fil])
                offset(r = r_fil) square(big);
        // end-wall/back-leg fillets (edges along z)
        linear_extrude(size) translate([lo + r_fil, wall + ge + r_fil])
            offset(r = r_fil) square([big, size - 2*(wall + ge + r_fil)]);
        // end-wall/bottom-leg fillets (edges along x)
        rotate([90, 0, 90]) linear_extrude(size)
            translate([wall + ge + r_fil, lo + r_fil])
                offset(r = r_fil) square([size - 2*(wall + ge + r_fil), big]);
    }
}

// Slab between depths w0..w1 below the diagonal face (bracket frame).
module slab(w0, w1, vh = size) {
    multmatrix(M) translate([-size, -vh, w0]) cube([2*size, 2*vh, w1 - w0]);
}

// Diamond-section bar along u with tapered ends: half-diagonal h, half-length l.
module diamond_bar(l, h) {
    hull() {
        for (s = [-1, 1]) {
            translate([s*l, 0, 0]) rotate([45, 0, 0])
                cube([eps, h*s2, h*s2], center = true);
            translate([s*(l + h), 0, 0]) cube(eps, center = true);
        }
    }
}

module snap_bars(h, l, v_off) {
    multmatrix(M) for (s = [-1, 1])
        translate([0, s*v_off, bump_w]) diamond_bar(l, h);
}

module cover_in_bracket(with_bumps = true) {
    difference() {
        union() {
            // flush plate
            intersection() { pocket(gap_leg, gap_leg); slab(0, plate_t); }
            // side skirts, clear of the leg fillets
            intersection() {
                pocket(r_fil + gap_leg, gap_side);
                slab(plate_t - eps, skirt_d);
                difference() {
                    slab(-1, size);
                    slab(-1, size, half_v - gap_side - skirt_t);
                }
            }
            if (with_bumps)
                intersection() {
                    snap_bars(bump_h, bump_hl, half_v - gap_side);
                    slab(plate_t, skirt_d);
                }
        }
        // chamfer on the visible edges
        multmatrix(M) for (s = [-1, 1]) {
            translate([0, s*(half_v - gap_leg), 0]) rotate([45, 0, 0])
                cube([2*size, edge_ch*s2, edge_ch*s2], center = true);
        }
        // pry notch at one end of the diagonal
        if (pry_w > 0) multmatrix(M)
            translate([(ctr - wall)*s2 - plate_t - pry_d, -pry_w/2, -eps])
                cube([size, pry_w, pry_d + eps]);
    }
}

module screw_hole() {
    sink_depth = wall - screw_land;
    sink_slope = tan(screw_sink_angle/2);
    translate([0, 0, -eps])
        cylinder(h = wall + 2*eps, d = screw_d);
    translate([0, 0, screw_land])
        cylinder(h = sink_depth + eps, r1 = screw_d/2,
                 r2 = screw_d/2 + (sink_depth + eps)*sink_slope);
}

module bracket_pocket() {
    core_origin = wall + r_fil;
    core_width = size - 2*core_origin;
    corner_cut = corner_setback + 3*eps;

    translate([core_origin, core_origin, core_origin]) minkowski() {
        difference() {
            cube([size, core_width, size]);
            // Trim the two back corners before rounding the pocket core.
            for (far_end = [false, true])
                translate([0, far_end ? core_width : 0, 0])
                    scale([1, far_end ? -1 : 1, 1])
                    translate([-eps, -eps, -eps])
                        polyhedron(
                            points = [[0, 0, 0], [corner_cut, 0, 0],
                                      [0, corner_cut, 0], [0, 0, corner_cut]],
                            faces = [[0, 1, 2], [0, 3, 1], [1, 3, 2], [2, 3, 0]]
                        );
        }
        sphere(r_fil);
    }
}

module bracket_base() {
    difference() {
        translate([0, size, 0]) rotate([90, 0, 0])
            linear_extrude(size) polygon([[0, 0], [size, 0], [0, size]]);
        bracket_pocket();
        translate([ctr, ctr, 0]) screw_hole();
        translate([0, ctr + back_screw_yz_offset[0], ctr + back_screw_yz_offset[1]])
            rotate([0, 90, 0]) screw_hole();
    }
}

module bracket_mod() {
    difference() {
        bracket_base();
        snap_bars(groove_d, bump_hl + groove_l, half_v);
    }
}

if (part == "cover")
    multmatrix(Mi) cover_in_bracket();          // outer face on the bed
else if (part == "bracket")
    bracket_mod();
else if (part == "assembly") {
    color("steelblue") bracket_mod();
    color("orange") cover_in_bracket();
}
else if (part == "exploded") {
    color("steelblue") bracket_mod();
    translate([preview_offset, 0, preview_offset])
        color("orange") cover_in_bracket();
}
// Interference checks: both must render empty.
else if (part == "check_orig")
    intersection() { bracket_base(); cover_in_bracket(false); }
else if (part == "check_mod")
    intersection() { bracket_mod(); cover_in_bracket(); }
