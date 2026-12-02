// U-hook profile, extruded, with a keyhole peg (mushroom head).
// Profile lies in XY, extrusion along Z.
// Segment lengths are measured along the centerline of the material.
$fn = 200;

// --- Profile ---
thickness  = 1.9;    // material thickness
leg1_len   = 26.4+thickness;   // first vertical leg (going up)
bridge_len = 11.8+thickness;   // horizontal part
leg2_len   = 25.4;   // second vertical leg (going down)
bend_r     = 0.8;    // inner radius of every bend ("very little rounding")

// --- Extrusion ---
length     = 20;     // extrusion length

// --- Keyhole peg (head goes through the big hole, neck slides into the small one) ---
head_d        = 8.4;   // head diameter (big hole)
head_t        = 2;     // head thickness
head_chamfer  = 0.4;   // chamfer on both head edges
neck_d        = 4.5;   // neck diameter (small hole)
neck_len      = 3.5;   // gap between U surface and underside of head (>= plate thickness of the hung item)
neck_fillet_r = 1;     // fillet where the neck meets the U

// --- Peg position ---
peg_seg    = 0;               // 0 = leg1, 1 = bridge, 2 = leg2
peg_along  = neck_d;    // distance along that segment's centerline from its start
                              //   (leg1: from bottom, bridge: from leg1 side, leg2: from top)
echo(peg_along);                            
peg_side   = 1;               // 1 = outside of the U, -1 = inside
peg_z      = length / 2;      // position along the extrusion

// --- Derived ---
h   = thickness / 2;
R   = bend_r + h;    // centerline bend radius
seg = 24;            // points per bend arc

P = [
    [0, 0],
    [0, leg1_len],
    [bridge_len, leg1_len],
    [bridge_len, leg1_len - leg2_len]
];

function unit(v)  = v / norm(v);
function lnorm(d) = [-d[1], d[0]];            // left normal (= outside of the U)
function cross2(a, b) = a[0] * b[1] - a[1] * b[0];
function reverse_list(l) = [for (i = [len(l) - 1 : -1 : 0]) l[i]];

// Points of the polyline P with filleted corners (centerline radius R),
// offset sideways by o (positive = left of travel direction).
function fillet_path(P, R, o) =
    let (n = len(P))
    concat(
        [P[0] + o * lnorm(unit(P[1] - P[0]))],
        [for (i = [1 : n - 2])
            let (
                d1 = unit(P[i] - P[i - 1]),
                d2 = unit(P[i + 1] - P[i]),
                s  = sign(cross2(d1, d2)),
                th = acos(max(-1, min(1, d1 * d2))),
                a  = P[i] - d1 * R * tan(th / 2),
                C  = a + s * R * lnorm(d1),
                a0 = atan2((a - C)[1], (a - C)[0]),
                r  = R - s * o
            )
            for (k = [0 : seg]) C + r * [cos(a0 + s * th * k / seg), sin(a0 + s * th * k / seg)]
        ],
        [P[n - 1] + o * lnorm(unit(P[n - 1] - P[n - 2]))]
    );

module profile()
    polygon(concat(fillet_path(P, R, h), reverse_list(fillet_path(P, R, -h))));

// Peg along local +Z, base on z = 0; rotate_extrude of an (r, z) half-profile.
module peg() {
    rn = neck_d / 2;
    rh = head_d / 2;
    fr = neck_fillet_r;
    c  = head_chamfer;
    z1 = neck_len;
    z2 = neck_len + head_t;
    embed = h;       // sink into the U so the union is solid
    rotate_extrude()
        polygon(concat(
            [[0, -embed], [rn + fr, -embed]],
            [for (k = [0 : seg]) [rn + fr, fr] + fr * [cos(270 - 90 * k / seg), sin(270 - 90 * k / seg)]],
            [[rn, z1], [rh - c, z1], [rh, z1 + c], [rh, z2 - c], [rh - c, z2], [0, z2]]
        ));
}

module placed_peg() {
    d = unit(P[peg_seg + 1] - P[peg_seg]);
    n = peg_side * lnorm(d);
    p = P[peg_seg] + d * peg_along + n * h;
    translate([p[0], p[1], peg_z])
        rotate([0, 0, atan2(n[1], n[0])])
            rotate([0, 90, 0])
                peg();
}

// Sanity: peg footprint must sit on a flat part of the U and inside the extrusion.
seg_len  = norm(P[peg_seg + 1] - P[peg_seg]);
foot_r   = max(neck_d / 2 + neck_fillet_r, head_d / 2);
bend_cut = R + h;   // flat part ends this far before a bend (outer surface side, conservative)
assert(peg_seg >= 0 && peg_seg <= 2, "peg_seg must be 0, 1 or 2");
assert(peg_along - neck_d / 2 - neck_fillet_r >= (peg_seg == 0 ? 0 : bend_cut) &&
       peg_along + neck_d / 2 + neck_fillet_r <= seg_len - (peg_seg == 2 ? 0 : bend_cut),
       "peg neck/fillet runs into a bend or off the end of the segment");
assert(peg_z - foot_r >= 0 && peg_z + foot_r <= length, "peg sticks out of the extrusion length");

union() {
    linear_extrude(height = length) profile();
    placed_peg();
}
