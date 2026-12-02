// Pipe snap clamp with a keyhole peg for hanging a socket.
// Snap: the pipe C-ring from toprint/mikrotik/mikrotik_hap_clip.scad (without the router holder).
// Peg: the keyhole peg from window_clip.scad, on a backing pad, pointing away from the pipe.
// Printed as-is: profile on the bed, extruded in +Z (pipe axis along Z).
// X = across pipe and pad (pad back face at x = 0, pipe at -X, peg at +X), Y = across the pad.

$fs = 0.2;
$fa = 1;
$fn = 200;

// --- Main dimensions ---
height        = 20;      // extrusion height (Z) = clamp length along the pipe

// --- Pipe snap (as in mikrotik_hap_clip.scad) ---
pipe_d        = 12.9;    // pipe diameter
snap_fit      = 0.2;     // interference: inner bore = pipe_d - snap_fit
snap_wall     = 3.0;     // C-ring wall thickness
snap_wrap     = 240;     // degrees of the pipe the ring wraps (>180 = snaps)
snap_neck     = 2.0;     // gap between pad back face and the ring
snap_fillet   = 2.0;     // fillet between ring/neck and pad
snap_lip_r    = 0.8;     // rounding of the ring's lips (lead-in)

// --- Backing pad (carries the peg; the hung item rests on its front face) ---
pad_t         = 3.0;     // pad thickness (X)
pad_w         = 30;      // pad width (Y)
pad_r         = 1.0;     // pad corner rounding (profile), < pad_t / 2

// --- Keyhole peg (as in window_clip.scad) ---
head_d        = 8.4;     // peg head diameter (big hole)
head_t        = 2;       // peg head thickness
head_chamfer  = 0.4;     // chamfer on both head edges
neck_d        = 4.5;     // peg neck diameter (small hole)
neck_len      = 3.5;     // pad front face to underside of head (>= plate thickness of the hung item)
neck_fillet_r = 1;       // fillet where the neck meets the pad
peg_sink      = 1.5;     // peg base sunk into the pad (keeps the union solid)
peg_y         = 0;       // peg position across the pad
peg_z         = 10;      // peg height above the bed (default: mid height)

eps           = 0.01;

// ---------------------------------------------------------------
function pt(c, r, a) = [c[0] + r * cos(a), c[1] + r * sin(a)];

module wedge(c, a0, a1, r) {
    polygon([c, for (i = [0:8]) pt(c, r, a0 + (a1 - a0) * i / 8)]);
}

// --- Pipe snap ---
snap_ri = (pipe_d - snap_fit) / 2;
snap_ro = snap_ri + snap_wall;
snap_cx = -(snap_neck + snap_ro);   // pipe centre (X), pad back face is x = 0

module pad2d() {
    translate([0, -pad_w / 2]) offset(r = pad_r) offset(delta = -pad_r) square([pad_t, pad_w]);
}

module snap2d() {
    difference() {
        // closing pass gives the ring-to-pad fillets
        offset(r = -snap_fillet) offset(r = snap_fillet) union() {
            translate([snap_cx, 0]) circle(r = snap_ro);
            translate([snap_cx, -snap_ro * 0.6]) square([-snap_cx + eps, snap_ro * 1.2]);
            pad2d();
        }
        // bore + opening, lips rounded
        offset(r = snap_lip_r) offset(delta = -snap_lip_r) union() {
            translate([snap_cx, 0]) circle(r = snap_ri);
            translate([snap_cx, 0])
                wedge([0, 0], 180 - (360 - snap_wrap) / 2, 180 + (360 - snap_wrap) / 2, 3 * snap_ro);
        }
    }
}

// Keyhole peg along local +Z, base on z = 0, sunk peg_sink into the pad; rotate_extrude of an (r, z) half-profile.
module peg() {
    seg = 24;
    rn = neck_d / 2; rh = head_d / 2; fr = neck_fillet_r; c = head_chamfer;
    z1 = neck_len; z2 = neck_len + head_t;
    rotate_extrude()
        polygon(concat(
            [[0, -peg_sink], [rn + fr, -peg_sink]],
            [for (k = [0 : seg]) [rn + fr, fr] + fr * [cos(270 - 90 * k / seg), sin(270 - 90 * k / seg)]],
            [[rn, z1], [rh - c, z1], [rh, z1 + c], [rh, z2 - c], [rh - c, z2], [0, z2]]
        ));
}

peg_r = max(head_d, neck_d + 2 * neck_fillet_r) / 2;
assert(peg_z - peg_r >= 0 && peg_z + peg_r <= height, "peg sticks out of the clamp height");
assert(abs(peg_y) + peg_r <= pad_w / 2 - pad_r, "peg runs past the flat part of the pad");
assert(peg_sink < pad_t, "peg_sink goes through the pad");
assert(pad_r < pad_t / 2, "pad_r must be < pad_t / 2 (the pad vanishes otherwise)");
assert(pad_w >= 2 * snap_ro * 0.6 + 2 * snap_fillet, "pad narrower than the snap neck");

linear_extrude(height = height) snap2d();
translate([pad_t, peg_y, peg_z]) rotate([0, 90, 0]) peg();
