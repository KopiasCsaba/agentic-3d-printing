// Keepout model of the ATEM unit, world-placed (approximate).
include <params.scad>

// Side profile in (y,z), unit-local, z up from bottom.
module unit_profile() {
    hull() {
        translate([UNIT_FRONT_R, UNIT_FRONT_R]) circle(r = UNIT_FRONT_R);
        translate([UNIT_BODY_D - UNIT_EPS, 0]) square([UNIT_EPS, UNIT_H_BACK]);
        translate([0, UNIT_H_FRONT - UNIT_EPS]) square([UNIT_EPS, UNIT_EPS]);
    }
}

// Unit-local body + BNC strip, extruded along X (maps profile (y,z) -> world (Y,Z)).
module unit_local() {
    rotate([90, 0, 90]) linear_extrude(height = UNIT_W) unit_profile();
    translate([UNIT_BNC_INSET, UNIT_BODY_D - UNIT_EPS, UNIT_BNC_Z0])
        cube([UNIT_W - 2 * UNIT_BNC_INSET, UNIT_BNC_D + UNIT_EPS, UNIT_BNC_H]);
}

// Tilted about X; front-bottom edge at (y=0, z=LIFT_FRONT).
module unit() {
    translate([0, 0, LIFT_FRONT]) rotate([TILT, 0, 0]) unit_local();
}
