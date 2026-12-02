// Keepout volumes: parts must not intersect these. Bolt / screw-head / rod dummies for alignment checks.
include <params.scad>

// Box behind the body: y from UNIT_BODY_D to +REAR_KEEP_D, z >= bottom plane + REAR_KEEP_Z0,
// x over the unit's width only: it protects the rear connectors, cables and vent strip, which lie
// within that width; the fans and stands stand beside the unit and do not obstruct them.
module rear_keepout() {
    translate([0, UNIT_BODY_D, bottom_z(UNIT_BODY_D) + REAR_KEEP_Z0])
        cube([UNIT_W, REAR_KEEP_D, BED]);
}

// Air tunnel under the unit: between the ledges (KEEP_MARGIN inside them), z 0..bottom plane,
// x from inset to UNIT_W - inset.
module tunnel_keepout(inset = 0) {
    y0 = LEDGE_F_Y1 + KEEP_MARGIN;
    y1 = LEDGE_B_Y0 - KEEP_MARGIN;
    hull() {
        translate([inset, y0, 0]) cube([UNIT_W - 2 * inset, UNIT_EPS, bottom_z(y0)]);
        translate([inset, y1 - UNIT_EPS, 0]) cube([UNIT_W - 2 * inset, UNIT_EPS, bottom_z(y1)]);
    }
}

// Bolt axes through frame SIDE: [y, z, dummy d, length inward of the frame inner face,
// length outward of it]. The 4 fan screws (head on the inner face, through plate and fan),
// then the rod (through the plate).
function frame_bolt_axes(side) = concat(
    [for (h = fan_holes())
        [h[0], h[1], FAN_SCREW_D - BOLT_CLEAR, DUMMY_EXT, FRAME_T + FAN_T]],
    [[ROD_Y, ROD_Z, ROD_D - BOLT_CLEAR, DUMMY_EXT, FRAME_T + DUMMY_EXT]]);

module xcyl(xa, xb, y, z, d) { translate([min(xa, xb), y, z]) rotate([0, 90, 0]) cylinder(d = d, h = abs(xb - xa)); }

module frame_bolt_dummy(side, i) {
    a = frame_bolt_axes(side)[i];
    d = frame_dir(side);
    xcyl(frame_xi(side) - d * a[3], frame_xi(side) + d * a[4], a[0], a[1], a[2]);
}

// Fan screws through both stands, plus the full-length rod.
module bolt_dummies() {
    for (s = ["L", "R"], i = [0 : len(fan_holes()) - 1]) frame_bolt_dummy(s, i);
    rod_dummy();
}
// M8 rod, ROD_LEN long, centred (tips ROD_TIP_OUT past each outer face).
module rod_dummy(d = ROD_D - BOLT_CLEAR) {
    xcyl(frame_xf("L") - ROD_TIP_OUT, frame_xf("R") + ROD_TIP_OUT, ROD_Y, ROD_Z, d);
}
// Washer + nut on both faces of both plates (GEO_EPS off the faces). The nut is its circumscribed
// cylinder (any rotation) unless hex = true.
module rod_hardware(hex = false) {
    for (s = ["L", "R"], f = [[frame_xf(s), frame_dir(s)], [frame_xi(s), -frame_dir(s)]]) {
        x0 = f[0] + f[1] * GEO_EPS; x1 = x0 + f[1] * ROD_WASHER_T; x2 = x1 + f[1] * ROD_NUT_H;
        xcyl(x0, x1, ROD_Y, ROD_Z, ROD_WASHER_D);
        translate([min(x1, x2), ROD_Y, ROD_Z]) rotate([0, 90, 0]) rotate(30) difference() {
            cylinder(r = ROD_NUT_AF / 2 / cos(30), h = ROD_NUT_H, $fn = hex ? 6 : $fn);
            if (hex) translate([0, 0, -GEO_EPS]) cylinder(d = ROD_D, h = ROD_NUT_H + 2 * GEO_EPS);
        }
    }
}

// Fan screw heads on each frame's inner face (GEO_EPS off it: coincident faces leave zero-volume slivers).
module fan_heads() {
    for (s = ["L", "R"], h = fan_holes())
        xcyl(frame_xi(s) - frame_dir(s) * GEO_EPS, frame_xi(s) - frame_dir(s) * FAN_HEAD_H, h[0], h[1], FAN_HEAD_D);
}
// Screwdriver reach: FAN_DRIVER_D wide, from each head inward FAN_DRIVER_L.
module fan_drivers() {
    for (s = ["L", "R"], h = fan_holes())
        xcyl(frame_xi(s) - frame_dir(s) * FAN_HEAD_H, frame_xi(s) - frame_dir(s) * FAN_DRIVER_L,
             h[0], h[1], FAN_DRIVER_D);
}
