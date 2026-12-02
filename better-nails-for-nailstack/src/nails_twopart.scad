// ============================================================
// Two-Part Printable Nails — Balancing Nail Puzzle
// Print both parts flat, superglue together.
//   Part A: nail_body  — square slab
//   Part B: nail_head  — disc with tight square through-hole
// ============================================================

$fn = 200;

// ---- Dimensions (mm) ----------------------------------------
nail_length    = 70;  // body length
nail_body_w    = 2.7;   // square body cross-section side
nail_head_d    = 9;  // head disc diameter
nail_head_t    = 3;   // head disc thickness

// ---- Hole fit -----------------------------------------------
hole_clearance  = 0.05;  // added per side — tight press/glue fit
hole_bottom_t   = 0.2;   // solid layer left at disc bottom (recess, not through-hole)

// ---- Edge chamfer -------------------------------------------
chamfer_r      = 0.2;

// ---- Batch & layout -----------------------------------------
nail_count     = 15;
body_cols      = 15;
head_cols      = 4;
body_gap       = 0.5;
head_gap       = 0.5;
section_sep    = 4.0;

// ============================================================
hole_w = nail_body_w + 2 * hole_clearance;  // square hole side

// ============================================================
module nail_body() {
    minkowski() {
        cube([nail_length - 2*chamfer_r,
              nail_body_w  - 2*chamfer_r,
              nail_body_w  - 2*chamfer_r], center = true);
        sphere(r = chamfer_r);
    }
}

module nail_head() {
    difference() {
        // Chamfered disc
        hull() {
            cylinder(d = nail_head_d,            h = nail_head_t - 2*chamfer_r, center = true);
            cylinder(d = nail_head_d - 2*chamfer_r, h = nail_head_t,            center = true);
        }
        // Square recess from top face, leaving hole_bottom_t solid at bottom.
        // Disc spans -nail_head_t/2 to +nail_head_t/2 (centered).
        // Recess depth = nail_head_t - hole_bottom_t; shift up so bottom of
        // recess lands exactly hole_bottom_t above the disc bottom face.
        translate([0, 0, hole_bottom_t / 2])
            cube([hole_w, hole_w, nail_head_t - hole_bottom_t], center = true);
    }
}

// ============================================================
// Layout
// ============================================================

// Bodies — long axis in Y, columns in X
body_col_pitch = nail_body_w + body_gap;
body_row_pitch = nail_length  + body_gap;

for (i = [0 : nail_count - 1]) {
    col = i % body_cols;
    row = floor(i / body_cols);
    translate([col * body_col_pitch, row * body_row_pitch, nail_body_w / 2])
        rotate([0, 0, 90])
        nail_body();
}

// Heads — to the right of bodies
head_col_pitch = nail_head_d + head_gap;
head_row_pitch = nail_head_d + head_gap;
head_x0 = body_cols * body_col_pitch + section_sep;

for (i = [0 : nail_count - 1]) {
    col = i % head_cols;
    row = floor(i / head_cols);
    translate([head_x0 + col * head_col_pitch, row * head_row_pitch, nail_head_t / 2])
        nail_head();
}
