// Shelf Leg Riser / Lábmagasító — v2
// v2: drain hole + cross groove so water doesn't puddle

// ── Parameters ────────────────────────────────────────────────────────────────
leg_w         = 35;   // Leg width  (mm)
leg_d         = 18;   // Leg depth  (mm)
socket_depth  = 10;   // How deep the leg sits in the socket (mm)
lift_height   = 14;   // How much to lift the leg (mm)
wall          = 3;    // Wall thickness around the socket (mm)
r             = 1.5;  // Outer corner radius (mm)
tolerance     = 0.3;  // Extra clearance in socket per side (mm)

drain_r       = 9;    // Drain hole radius (mm)
groove_w      = 4;    // Cross groove width (mm)
groove_d      = 2;    // Cross groove depth (mm)

$fn = 200;

// ── Derived ───────────────────────────────────────────────────────────────────
total_h  = socket_depth + lift_height;
outer_w  = leg_w + 2 * wall;
outer_d  = leg_d + 2 * wall;
sock_w   = leg_w + 2 * tolerance;
sock_d   = leg_d + 2 * tolerance;

// ── Helpers ───────────────────────────────────────────────────────────────────
module rounded_box(w, d, h, cr) {
    hull() {
        for (x = [cr, w - cr])
        for (y = [cr, d - cr])
            translate([x, y, 0]) cylinder(r = cr, h = h);
    }
}

// Chamfered socket opening so the leg slips in easily
module chamfered_socket(w, d, h, chamfer = 1) {
    hull() {
        translate([0, 0, 0])
            cube([w, d, 0.01]);
        translate([-chamfer, -chamfer, chamfer])
            cube([w + 2*chamfer, d + 2*chamfer, 0.01]);
    }
    translate([-chamfer, -chamfer, chamfer])
        cube([w + 2*chamfer, d + 2*chamfer, h - chamfer]);
}

// ── Main ──────────────────────────────────────────────────────────────────────
module riser() {
    difference() {
        rounded_box(outer_w, outer_d, total_h, r);

        // Socket cavity with chamfered entry
        translate([wall - tolerance, wall - tolerance, lift_height])
            chamfered_socket(sock_w, sock_d, socket_depth + 1, chamfer = 1);

        // Drain hole — centered, full height
        translate([outer_w/2, outer_d/2, -0.01])
            cylinder(r = drain_r, h = total_h + 0.02);

        // Cross groove on bottom for water run-off
        translate([0, outer_d/2 - groove_w/2, -0.01])
            cube([outer_w, groove_w, groove_d + 0.01]);
        translate([outer_w/2 - groove_w/2, 0, -0.01])
            cube([groove_w, outer_d, groove_d + 0.01]);
    }
}

riser();
