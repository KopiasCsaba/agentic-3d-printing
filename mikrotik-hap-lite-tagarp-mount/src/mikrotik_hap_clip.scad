// MikroTik hAP lite mount for an IKEA TÅGARP lamp
// Printed as-is: profile on the bed, extruded in +Z.
// X = spine thickness direction (back face at x=0), Y = clip length
// (mirror axis at y=0).

// ========== RENDERING QUALITY SETTINGS ==========
$fs = 0.2;
$fa = 1;
$fn = 200;

// --- Main dimensions ---
line_w        = 0.45;    // slicer extrusion width; thin walls are multiples of it
height        = 96;      // extrusion height (Z)
floor_t       = 2.5;     // ledge height under the router (0 = open bottom)
ledge_w       = 4.0;     // ledge width, measured from the walls into the router cavity
ledge_chamfer = 1.0;     // 45deg lead-in on the ledge's free edge
ledge_steps   = 5;       // layers approximating the chamfer

// --- Pipe snap on the back (pipe axis along Z) ---
pipe_d        = 12.9;    // pipe diameter
snap_fit      = 0.2;     // interference: inner bore = pipe_d - snap_fit
snap_wall     = 3.0;     // C-ring wall thickness
snap_wrap     = 240;     // degrees of the pipe the ring wraps (>180 = snaps)
snap_neck     = 2.0;     // gap between spine back face and the ring
snap_len      = 96;      // length (Z) of each ring (= height: one continuous ring)
snap_count    = 1;       // rings, spread evenly over the height
snap_fillet   = 2.0;     // fillet between ring/neck and spine back
snap_lip_r    = 0.8;     // rounding of the ring's lips (lead-in)

// --- Back windows ---
// Through the back plate on both sides of the snap neck. A zip tie goes around
// the pipe (over the snap ring), in one window, behind the router, out the other.
// Tall hexagonal windows (45deg pointed ends: no bridging), one column on
// each side of the snap neck; they also serve as the zip-tie windows.
win_n         = 3;       // windows per column
win_y0        = 8.5;     // window spans |y| = win_y0 .. win_y1
win_y1        = 18.0;
win_margin    = 8;       // solid plate at bottom and top
win_rib       = 6;       // solid rib between window tips
win_r         = 1.0;     // corner rounding inside the windows
spine_w       = 8.5;     // spine thickness (X)
eps           = 0.01;

// --- Spine end (+Y end; the -Y end is its mirror) ---
end_chamfer_y = 26.915;  // y where the 45deg back chamfer starts on x=0
end_round_c   = [4.414, 28.5];   // centre of the end rounding
end_round_r   = 2.0;
gap_c         = [18.426, 29.963]; // concave cut between spine and arm
gap_r         = 17.527;

// --- Arms (outer arc = router side; the hollow side is the outside) ---
// arm_t > 0: constant-thickness arms (concentric inner arc), e.g. 2 x 0.45 mm
// perimeters; arm_t = 0 uses the eccentric crescent (arm_in_c / arm_in_r).
arm_t         = 2 * line_w;  // 2 perimeters
arm_out_c     = [21.237, 32.232]; // outer arc centre
arm_out_r     = 17.234;
arm_in_c      = [20.330, 31.567]; // inner arc centre
arm_in_r      = 14.590;
arm_tip_c     = [19.757, 16.043]; // rounded tip centre (+Y arm)
arm_tip_r     = 0.958;
// Wing root thickening: on the outer side only (never into the router slot),
// the arm's outer face follows a tighter circle tangent to the inner arc at
// root_len (0..1 along the arm), so it blends in smoothly and
// gets thicker towards the spine.
root_len      = 0.5;
root_r        = 12;      // radius of the tighter circle (>= arm_out_r - arm_t = no thickening)

// --- Spine slot (through, full height) ---
slot_x0       = 3 * line_w;  // back plate thickness: 3 perimeters, no infill
slot_x1       = 6.5;     // slot inner face
slot_end_c    = [16.525, 27.671]; // slot end arcs (mirrored on -Y)
slot_end_r    = 16.771;
// Open spine: drop the slot's inner wall, only the back wall (slot_x0) stays.
// The router still bears on the stubs at x = spine_w, so the zip ties run
// in the gap between back wall and router.
spine_open    = true;
spine_fillet_r = 1.5;    // fillet where the back wall meets the stubs
// Inner lips (the stubs the router bears on): constant thickness, grown from
// the arm-facing gap arc, so the gap to the arms is unchanged.
// Set lip_t to zero to use the slot end arcs.
lip_t         = 2 * line_w;
lip_trim      = 0.3;     // depth of sliver cleanup at the lip tips

// ---------------------------------------------------------------
function ang(c, p) = atan2(p[1] - c[1], p[0] - c[0]);
function pt(c, r, a) = [c[0] + r * cos(a), c[1] + r * sin(a)];

module wedge(c, a0, a1, r) {
    polygon([c, for (i = [0:8]) pt(c, r, a0 + (a1 - a0) * i / 8)]);
}

in_c = arm_t > 0 ? arm_out_c : arm_in_c;
in_r = arm_t > 0 ? arm_out_r - arm_t : arm_in_r;
// rounded tip: same angle as arm_tip_c, centred in the wall
tip_r = arm_t > 0 ? arm_t / 2 : arm_tip_r;
tip_c = arm_t > 0 ? pt(arm_out_c, arm_out_r - tip_r, ang(arm_out_c, arm_tip_c)) : arm_tip_c;

module crescent() {
    difference() {
        translate(arm_out_c) circle(r = arm_out_r);
        translate(in_c)  circle(r = in_r);
    }
}

// tangent point on the inner arc at root_len, and the tighter circle centre
function root_t() = let(a0 = (ang(arm_out_c, end_round_c) + 360) % 360,
                        a1 = (ang(arm_out_c, arm_tip_c) + 360) % 360,
                        p  = pt(arm_out_c, arm_out_r, a0 + (a1 - a0) * root_len),
                        ai = ang(in_c, p))
                    pt(in_c, in_r, ai);
root_c = root_t() + (in_c - root_t()) * (root_r / in_r);

// one end of the clip, +Y side
module half_end() {
    a_root = (ang(arm_out_c, end_round_c) + 360) % 360;
    a_tip  = (ang(arm_out_c, arm_tip_c) + 360) % 360;
    difference() {
        union() {
            hull() {
                square([spine_w, gap_c[1] - gap_r]);
                square([eps, end_chamfer_y]);
                translate(end_round_c) circle(r = end_round_r);
            }
            // wing root grows out of the end rounding
            hull() {
                translate(end_round_c) circle(r = end_round_r);
                intersection() {
                    crescent();
                    wedge(arm_out_c, a_root, a_root + 4, 2 * arm_out_r);
                }
            }
            intersection() {
                crescent();
                wedge(arm_out_c, a_root, a_tip, 2 * arm_out_r);
            }
            translate(tip_c) circle(r = tip_r);
            // root thickening on the outer side, inside the outer-arc circle
            intersection() {
                translate(arm_out_c) circle(r = arm_out_r);
                difference() {
                    wedge(arm_out_c, a_root, a_root + (a_tip - a_root) * root_len, 2 * arm_out_r);
                    translate(root_c) circle(r = root_r);
                }
            }
        }
        // router slot: concave gap behind the arm, 45deg flank into the end rounding
        difference() {
            intersection() {
                translate(gap_c) circle(r = gap_r);
                translate(end_round_c) rotate(-45) translate([0, -50]) square([50, 100]);
            }
            translate(arm_out_c) circle(r = arm_out_r);
        }
    }
}

module slot() {
    x1 = spine_open ? spine_w + 5 : slot_x1;   // overshoot so the rounding stays outside
    r  = spine_open ? spine_fillet_r : 0;
    offset(r = r) offset(r = -r) difference() {
        translate([slot_x0, -slot_end_c[1]]) square([x1 - slot_x0, 2 * slot_end_c[1]]);
        for (m = [0, 1]) mirror([0, m])
            if (spine_open && lip_t > 0) translate(gap_c) circle(r = gap_r + lip_t);
            else translate(slot_end_c) circle(r = slot_end_r);
    }
}

// inner lip zone (+Y) and its rounded tip, which still reaches x = spine_w
lip_rm  = gap_r + lip_t / 2;
lip_a   = -acos((spine_w - lip_t / 2 - gap_c[0]) / lip_rm);
lip_tip = pt(gap_c, lip_rm, lip_a);
lip_a0  = -acos((slot_x0 / 2 - gap_c[0]) / lip_rm);   // root, inside the back plate

module lip_ring() {
    translate(gap_c) difference() {
        circle(r = gap_r + lip_t + eps);
        circle(r = gap_r - eps);
    }
}

module profile() {
    lips = spine_open && lip_t > 0;
    difference() {
        raw_profile();
        // the block's own square-cut lip end (and slivers) around the tip
        if (lips) for (m = [0, 1]) mirror([0, m]) intersection() {
            translate(gap_c) difference() {
                circle(r = gap_r + lip_t + eps);
                circle(r = gap_r - lip_trim);
            }
            wedge(gap_c, lip_a - 10, lip_a + 60, 2 * gap_r);
        }
    }
    // inner lips: own arc segment (back plate to tip centre) + rounded tip
    if (lips) for (m = [0, 1]) mirror([0, m]) {
        intersection() {
            lip_ring();
            wedge(gap_c, lip_a0, lip_a, 2 * gap_r);
        }
        translate(lip_tip) circle(r = lip_t / 2);
    }
}

module raw_profile() {
    difference() {
        union() {
            half_end();
            mirror([0, 1]) half_end();
        }
        slot();
    }
}

// --- Pipe snap ---
snap_ri = (pipe_d - snap_fit) / 2;
snap_ro = snap_ri + snap_wall;
snap_cx = -(snap_neck + snap_ro);   // pipe centre (X), back face is x = 0

module snap2d() {
    difference() {
        // closing pass gives the ring-to-spine fillets
        offset(r = -snap_fillet) offset(r = snap_fillet) union() {
            translate([snap_cx, 0]) circle(r = snap_ro);
            translate([snap_cx, -snap_ro * 0.6]) square([-snap_cx + eps, snap_ro * 1.2]);
            translate([-eps, -(snap_ro + 3 * snap_fillet)]) square([eps, 2 * (snap_ro + 3 * snap_fillet)]);
        }
        // bore + opening, lips rounded
        offset(r = snap_lip_r) offset(delta = -snap_lip_r) union() {
            translate([snap_cx, 0]) circle(r = snap_ri);
            translate([snap_cx, 0])
                wedge([0, 0], 180 - (360 - snap_wrap) / 2, 180 + (360 - snap_wrap) / 2, 3 * snap_ro);
        }
    }
}

module pipe_snaps() {
    pitch = snap_count > 1 ? (height - snap_len) / (snap_count - 1) : 0;
    for (i = [0 : snap_count - 1])
        translate([0, 0, snap_count > 1 ? i * pitch : (height - snap_len) / 2])
            linear_extrude(height = snap_len) snap2d();
}

// router cavity floor zone: outline hull minus the hollows behind the arms
module ledge2d(w) {
    intersection() {
        difference() {
            hull() profile();
            for (m = [0, 1]) mirror([0, m]) translate(arm_out_c) circle(r = arm_out_r);
        }
        offset(r = w) profile();
    }
}

module ledge() {
    c = min(ledge_chamfer, floor_t, ledge_w);
    linear_extrude(height = floor_t - c + eps) ledge2d(ledge_w);
    for (i = [1 : ledge_steps])
        translate([0, 0, floor_t - c + c * (i - 1) / ledge_steps])
            linear_extrude(height = c / ledge_steps + eps) ledge2d(ledge_w - c * i / ledge_steps);
}

module back_windows() {
    w = win_y1 - win_y0;
    t = w / 2;                                    // 45deg point height
    L = (height - 2 * win_margin - (win_n - 1) * win_rib) / win_n;
    yc = (win_y0 + win_y1) / 2;
    for (i = [0 : win_n - 1], m = [0, 1]) {
        z0 = win_margin + i * (L + win_rib);
        mirror([0, m, 0]) translate([-eps, 0, 0]) rotate([90, 0, 90])
            linear_extrude(height = slot_x0 + 2 * eps)
                offset(r = win_r) offset(delta = -win_r)
                    polygon([[win_y0, z0 + t], [yc, z0], [win_y1, z0 + t],
                             [win_y1, z0 + L - t], [yc, z0 + L], [win_y0, z0 + L - t]]);
    }
}

difference() {
    union() {
        linear_extrude(height = height) profile();
        if (floor_t > 0) ledge();
        if (snap_count > 0) pipe_snaps();
    }
    back_windows();
}
