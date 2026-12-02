// S-hook profile, extruded. Profile lies in XY, extrusion along Z.
// Segment lengths are measured along the centerline of the material.
$fn = 200;

// --- Profile ---
thickness  = 1.9;    // material thickness
leg1_len   = 25.4;   // first vertical leg (going up)
bridge_len = 12.5+thickness;   // horizontal part
leg2_len   = 25.4;   // second vertical leg (going down)
tip_len    = 25;     // angled end part
tip_angle  = 45;     // angle of end part above horizontal (points away from leg1)
bend_r     = 0.8;    // inner radius of every bend ("very little rounding")

// --- Extrusion ---
length     = 55;     // extrusion length

// --- Notch at the tip, centered along the extrusion ---
notch_w    = 2;      // notch width (along extrusion)
notch_d    = 20;      // notch depth (from tip back along the angled part)
notch_r    = 1;      // fillet radius at the notch bottom corners (<= notch_w/2)
notch_pos  = length / 2; // notch center along the extrusion

// --- Derived ---
h   = thickness / 2;
R   = bend_r + h;    // centerline bend radius
seg = 24;            // points per bend arc

P = [
    [0, 0],
    [0, leg1_len],
    [bridge_len, leg1_len],
    [bridge_len, leg1_len - leg2_len],
    [bridge_len, leg1_len - leg2_len] + tip_len * [cos(tip_angle), sin(tip_angle)]
];

function unit(v)  = v / norm(v);
function lnorm(d) = [-d[1], d[0]];            // left normal
function cross2(a, b) = a[0] * b[1] - a[1] * b[0];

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
    polygon(concat(fillet_path(P, R, h), [for (p = reverse_list(fillet_path(P, R, -h))) p]));

function reverse_list(l) = [for (i = [len(l) - 1 : -1 : 0]) l[i]];

// Notch cutter: slot entering from the tip, rounded inner corners.
module notch() {
    tip = P[len(P) - 1];
    translate([tip[0], tip[1], notch_pos])
        rotate([0, 0, tip_angle])
            rotate([90, 0, 0])   // local X = along tip (outward), Y = extrusion, Z = through thickness
                linear_extrude(height = 4 * thickness, center = true)
                    hull() {
                        translate([-notch_d + notch_r,  notch_w / 2 - notch_r]) circle(r = notch_r);
                        translate([-notch_d + notch_r, -notch_w / 2 + notch_r]) circle(r = notch_r);
                        translate([0, -notch_w / 2]) square([thickness, notch_w]);
                    }
}

module window_hook() {
    difference() {
        linear_extrude(height = length) profile();
        notch();
    }
}

window_hook();
