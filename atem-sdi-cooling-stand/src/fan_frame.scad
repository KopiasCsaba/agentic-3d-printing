// Side stands: one at each end of the unit. Each is a low open plate (the fan's bore arc, open at
// the top; it ends plate_top_z() just above the tallest ledge / lip; YZ plane) whose inner face is END_GAP from the unit end. The outer face is one flat plane: the
// fan sits flush on it (2 lower screw holes at +-FAN_HOLE_PITCH/2, heads on the inner face) and the fan's
// bottom edge on the desk is the outer foot. Two corner ledges on the inner face reach
// LEDGE_REACH under the unit's bottom corners (front one with the lip); each ledge stands on two
// legs (walls along X, parallel to the airflow) down to the desk: the inner foot.
// The stand is printed outer face down on the bed, ledges and lip growing straight up, without
// support (see fan_frame_print). Ledge undersides are flat with 45-degree gussets at the legs.
// Parts that reach the desk are built FOOT_EXT below it and clipped: flat feet.
// The M8 tie rod passes through the plate's front block inside the front ledge's U channel,
// with a washer + nut on both faces.
// Built for the left end; the right stand is its mirror about x = UNIT_W / 2.
include <params.scad>
include <unit.scad>

// ---------- ledge section geometry (world y,z) ----------
function ltop(y)  = bottom_z(y) - SEAT_GAP;
function lbot(y)  = ltop(y) - LEDGE_T;
function body_rear_y() = UNIT_BODY_D * cos(TILT);             // unit rear-bottom edge (world y)
// World y of the lip clearance contour at height h above the bottom plane.
function lip_contour_y(h) =
    let (R = UNIT_FRONT_R, c = LIP_CLEAR,
         yl = h < R ? R - sqrt((R + c) * (R + c) - (R - h) * (R - h)) : -c)
    yl * cos(TILT) - h * sin(TILT);
function lip_out_y() = lip_contour_y(LIP_H) - LIP_T;
function ledge_y(w) = w == "front" ? [lip_out_y(), LEDGE_F_Y1]
                                   : [LEDGE_B_Y0, min(LEDGE_B_Y1, body_rear_y())];
// Ledge legs [y0, y1]: one at each ledge end; the end next to a lower fan screw stops short of
// the head (plus the fillet at the plate) and of the screwdriver reach.
function head_keep() = max(FAN_HEAD_D / 2 + FILLET_R, FAN_DRIVER_D / 2) + FAN_HEAD_CLEAR;
function legs(w) =
    let (ly = ledge_y(w),
         e = min(ly[1], (w == "front" ? FAN_CY - FAN_HOLE_PITCH / 2 : FAN_CY + FAN_HOLE_PITCH / 2) - head_keep()))
    [[ly[0], ly[0] + RIB_T], [e - RIB_T, e]];

// Flat ledge underside: the bottom-plane slope would make it a sloped ledge underside (a wall when printed plate-down, but flat is simpler to fit).
// Front: level with the lip's inner end (the lip covers the thinner slab in front of it).
function ledge_zu(w) = lbot(w == "front" ? LIP_Y : ledge_y(w)[0]);

function fil(d, F) = F - sqrt(F * F - (F - d) * (F - d));     // concave fillet offset at depth d

// Plate y extent: front edge under the lip, rear edge behind the back block.
function frame_y0() = ledge_y("front")[0];
function frame_y1() = FAN_Y1 + FAN_FIT + BACK_BLOCK_W;
// Plate top: just above the tallest ledge / lip structure, plus a wall + chamfer margin.
function struct_top_z() = max(ltop(ledge_y("front")[1]), ltop(ledge_y("back")[1]),
                              bottom_z(lip_out_y()) + LIP_H);
function plate_top_z() = struct_top_z() + PLATE_TOP_MARGIN;
function fan_cx(side) = frame_xf(side) + frame_dir(side) * (FAN_T / 2);
// Stand's share of the unit: centred on the ledge contact (x 0..LEDGE_REACH) and on the body depth.
function unit_load_x(side) = side == "L" ? LEDGE_REACH / 2 : UNIT_W - LEDGE_REACH / 2;
function unit_load_y() = UNIT_BODY_D / 2 * cos(TILT);

// ---------- 2D helpers ----------
module rect2(y0, y1, z0, z1) {
    translate([min(y0, y1), min(z0, z1)]) square([abs(y1 - y0), abs(z1 - z0)]);
}
module close2(r) { offset(r = -r) offset(delta = r) children(); }  // fillet concave corners
module open2(r)  { offset(r = r) offset(delta = -r) children(); }  // round convex corners
module rrect2(y0, y1, z0, z1) { open2(CHAMFER) rect2(y0, y1, z0, z1); }

// ---------- 3D helpers ----------
module xext(x0, x1) { translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(x1 - x0) children(); }
// Prism along X with optional SLICES-step 45-degree chamfer at each end.
module xprism(x0, x1, c0 = true, c1 = true) {
    st = CHAMFER / SLICES;
    xext(c0 ? x0 + CHAMFER : x0, c1 ? x1 - CHAMFER : x1) children();
    for (k = [0 : SLICES - 1]) {
        g = CHAMFER - (k + 0.5) * st;
        // each slice overlaps its inner neighbour by GEO_EPS (float-exact abutting faces can
        // leave a sliver gap that splits the solid); the outer end face stays exact
        if (c0) xext(x0 + k * st, x0 + (k + 1) * st + GEO_EPS) offset(r = -g) children();
        if (c1) xext(x1 - (k + 1) * st - GEO_EPS, x1 - k * st) offset(r = -g) children();
    }
}

// ---------- ledge sections ----------
module lip2d() {
    yo = lip_out_y(); zu = ledge_zu("front");
    polygon([[yo, zu], [LIP_Y, zu],
             [LIP_Y, bottom_z(LIP_Y) + LIP_H], [yo, bottom_z(yo) + LIP_H]]);
}
// Unit side profile in world (y,z), grown by LIP_CLEAR, kept above the ledge tops.
module cutter2d() {
    big = 2 * BED;
    g = SEAT_GAP / 2;
    intersection() {
        offset(r = LIP_CLEAR) translate([0, LIFT_FRONT]) rotate(TILT) unit_profile();
        polygon([[-big, bottom_z(-big) - g], [big, bottom_z(big) - g], [big, big], [-big, big]]);
    }
}
module ledge_core2d(w) {
    ly = ledge_y(w); zu = ledge_zu(w); e = legs(w)[1][1];
    // slab past the rear leg: 45-degree underside
    polygon(concat([[ly[0], zu]], e < ly[1] - GEO_EPS ? [[e, zu], [ly[1], zu + ly[1] - e]] : [[ly[1], zu]],
                   [[ly[1], ltop(ly[1])], [ly[0], ltop(ly[0])]]));
    for (l = legs(w)) rect2(l[0], l[1], -FOOT_EXT, zu + LEDGE_T / 2);
}
// 45-degree gussets in the slab-leg corners under the slab.
module gussets2d(w) {
    zu = ledge_zu(w); l = legs(w); G = LEG_GUSSET;
    for (f = [[l[0][1], 1], [l[1][0], -1]])
        polygon([[f[0] - f[1] * GEO_EPS, zu - G], [f[0] + f[1] * G, zu + GEO_EPS], [f[0] - f[1] * GEO_EPS, zu + GEO_EPS]]);
}
// Open U section: slab (seat) on two legs; front one with the lip shaped to the unit's front edge.
module ledge2d(w) {
    open2(CHAMFER) difference() {
        union() { close2(FILLET_R) { ledge_core2d(w); if (w == "front") lip2d(); } gussets2d(w); }
        cutter2d();
    }
}

// ---------- 2D plate outline (world y, z) ----------
module opening2d() { translate([FAN_CY, FAN_CZ]) circle(d = FRAME_OPEN_D); }   // bore arc, open at the top
module frame2d() {
    open2(CHAMFER) close2(FILLET_R) {
        union() {
            difference() {
                rect2(frame_y0(), frame_y1(), FAN_Z0 - FOOT_EXT, plate_top_z());
                opening2d();
            }
            // plate under every ledge / lip footprint: nothing printed over the bore (no supports)
            intersection() {
                rect2(frame_y0(), frame_y1(), FAN_Z0 - FOOT_EXT, plate_top_z());
                for (w = ["front", "back"]) offset(delta = PLATE_UNDER_MARGIN) ledge2d(w);
            }
        }
    }
}

// ---------- left stand, world placed ----------
// Prism of section 2D children on the plate's inner face, inward to x1, chamfered, with a
// stepped fillet where it meets the plate.
module inner_feature(x1) {
    xi = frame_xi("L");
    st = FILLET_R / SLICES;
    xprism(xi - GEO_EPS, x1) children();
    for (k = [0 : SLICES - 1])
        xext(xi + k * st - GEO_EPS, xi + (k + 1) * st) intersection() {
            offset(r = fil(k * st, FILLET_R)) children();
            offset(r = -CHAMFER) frame2d();
        }
}
module frame_left(holes) {
    xi = frame_xi("L"); xf = frame_xf("L");
    zu = ledge_zu("front");
    assert(legs("front")[1][0] > legs("front")[0][1] + 2 * LEG_GUSSET, "front ledge legs too close");
    assert(ledge_zu("front") + ledge_y("front")[1] - legs("front")[1][1] < ltop(ledge_y("front")[1]), "front slab overhang chamfer too tall");
    assert(ROD_Z + ROD_WASHER_D / 2 + ROD_HW_CLEAR <= zu, "rod washers hit the front ledge");
    difference() {
        intersection() {   // clip the FOOT_EXT below the desk: flat feet
            union() {
                xprism(xf, xi) frame2d();
                for (w = ["front", "back"]) inner_feature(LEDGE_REACH) ledge2d(w);
            }
            translate([-BED, -BED, FAN_Z0]) cube(3 * BED);
        }
        if (holes) {
            for (h = fan_holes())
                xext(xf - GEO_EPS, xi + GEO_EPS) translate(h) circle(d = FAN_SCREW_D);
            xext(xf - GEO_EPS, xi + GEO_EPS) translate([ROD_Y, ROD_Z]) circle(d = ROD_HOLE_D);
            // room for the inner washer + nut next to the plate (the ledge fillet grows there)
            xext(xi, xi + ROD_WASHER_T + ROD_NUT_H + ROD_HW_CLEAR) translate([ROD_Y, ROD_Z])
                circle(d = ROD_WASHER_D + 2 * ROD_HW_CLEAR);
        }
    }
}

module fan_frame(side, holes = true) {
    if (side == "L") frame_left(holes);
    else translate([UNIT_W, 0, 0]) mirror([1, 0, 0]) frame_left(holes);
}

// Printed outer face down: the plate's flat outer face on the bed, ledges / lip growing straight
// up (x -> z), moved to the origin. The right stand is the left one mirrored.
function stand_h() = FRAME_T + END_GAP + LEDGE_REACH;   // print height (plate + ledge reach)
module stand_print_place(side) {
    // left: world x -> z, world z -> -x'; right: x -> -z, z -> x' (the mirror image)
    if (side == "L") translate([plate_top_z(), -frame_y0(), 0]) rotate([0, -90, 0]) translate([-frame_xf("L"), 0, 0]) children();
    else translate([0, -frame_y0(), 0]) translate([0, 0, frame_xf("R")]) rotate([0, 90, 0]) children();
}
module fan_frame_print(side) { stand_print_place(side) fan_frame(side); }

// 120 x 120 x FAN_T fan with its FAN_OPEN_D bore, flush on the plate (GEO_EPS numerical gap).
module fan_dummy(side) {
    d = frame_dir(side);
    xf = frame_xf(side) + d * GEO_EPS;
    translate([min(xf, xf + d * FAN_T), 0, 0]) difference() {
        translate([0, FAN_Y0, FAN_Z0]) cube([FAN_T, FAN, FAN]);
        translate([-GEO_EPS, FAN_CY, FAN_CZ]) rotate([0, 90, 0]) cylinder(d = FAN_OPEN_D, h = FAN_T + 2 * GEO_EPS);
    }
}
