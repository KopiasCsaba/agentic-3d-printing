$fn = 200;

/* [Mounting plate] */
// Dimensions in mm. X=0 is the door face on the pull side.
under_door_depth = 36;
plate_width = 70;
under_door_clearance = 3.5;
floor_running_gap = 1;
mount_corner_radius = 4;
edge_chamfer = 0.6;

/* [Exposed arm] */
arm_thickness = 6;
arm_width_at_door = 64;
// Start thickening beyond the door face to allow for mounting alignment.
arm_ramp_start = 0.8;
arm_ramp_length = 8;

/* [Toe knob] */
knob_center_from_door = 32;
arm_tip_radius = 14;
stem_radius = 8;
root_fillet = 4.5;
stem_top_height = 10;
cap_radius = 10.5;
cap_flare_height = 7.5;
cap_rounding = 3;

/* [Screws] */
// Clearance for four nominal 3 mm, 90 degree flat-head screws.
screw_hole_diameter = 3.4;
screw_head_diameter = 6;
screw_head_recess = 0.2;
screw_row_depths = [10, 27];
screw_spacing_along_door = 44;

/* [Hidden] */
profile_steps = 24;
overlap = 0.02;
plate_thickness = under_door_clearance - floor_running_gap;
mount_y = plate_width / 2 - mount_corner_radius;
arm_y = arm_width_at_door / 2 - mount_corner_radius;
neck_z = arm_thickness + stem_top_height;
cap_z = neck_z + cap_flare_height;
countersink_depth = (screw_head_diameter - screw_hole_diameter) / 2 + screw_head_recess;

function smoothstep(t) = t * t * (3 - 2 * t);

module plate_section(z, height, bottom_inset, top_inset) {
    for (side = [-1, 1]) {
        translate([-under_door_depth + mount_corner_radius, side * mount_y, z])
            cylinder(h = height, r1 = mount_corner_radius - bottom_inset,
                     r2 = mount_corner_radius - top_inset);
        translate([-mount_corner_radius, side * mount_y, z])
            cylinder(h = height, r1 = mount_corner_radius - bottom_inset,
                     r2 = mount_corner_radius - top_inset);
        translate([0, side * arm_y, z])
            cylinder(h = height, r1 = mount_corner_radius - bottom_inset,
                     r2 = mount_corner_radius - top_inset);
    }
    translate([knob_center_from_door, 0, z])
        cylinder(h = height, r1 = arm_tip_radius - bottom_inset,
                 r2 = arm_tip_radius - top_inset);
}

module plate_height_limit() {
    rear_x = -under_door_depth - overlap;
    front_x = knob_center_from_door + arm_tip_radius + overlap;
    top_z = arm_thickness + overlap;
    rotate([90, 0, 0])
        linear_extrude(height = plate_width + 2 * overlap, center = true)
            polygon(concat(
                [[rear_x, -overlap], [front_x, -overlap], [front_x, top_z]],
                [for (step = [profile_steps : -1 : 0])
                    let(t = step / profile_steps)
                    [arm_ramp_start + arm_ramp_length * t,
                     plate_thickness + (top_z - plate_thickness) * smoothstep(t)]],
                [[rear_x, plate_thickness]]
            ));
}

module mounting_plate() {
    difference() {
        intersection() {
            hull() {
                plate_section(0, edge_chamfer, edge_chamfer, 0);
                plate_section(arm_thickness - edge_chamfer, edge_chamfer, 0, edge_chamfer);
            }
            plate_height_limit();
        }
        for (depth = screw_row_depths, side = [-1, 1])
            translate([-depth, side * screw_spacing_along_door / 2, 0])
                rotate_extrude()
                    polygon([
                        [0, -overlap],
                        [screw_head_diameter / 2 + screw_head_recess + overlap, -overlap],
                        [screw_hole_diameter / 2, countersink_depth],
                        [screw_hole_diameter / 2, plate_thickness + overlap],
                        [0, plate_thickness + overlap]
                    ]);
    }
}

module toe_knob() {
    root_radius = stem_radius + root_fillet;
    root_z = arm_thickness + root_fillet;
    translate([knob_center_from_door, 0, 0])
        rotate_extrude()
            polygon(concat(
                [[0, arm_thickness - overlap], [root_radius, arm_thickness - overlap]],
                [for (step = [0 : profile_steps])
                    let(angle = -90 - 90 * step / profile_steps)
                    [root_radius + root_fillet * cos(angle),
                     root_z + root_fillet * sin(angle)]],
                // Smoothstep rounds both ends of the flare. Its peak slope stays below 1.
                [for (step = [0 : profile_steps])
                    let(t = step / profile_steps)
                    [stem_radius + (cap_radius - stem_radius) * smoothstep(t),
                     neck_z + cap_flare_height * t]],
                [for (step = [1 : profile_steps])
                    let(angle = 90 * step / profile_steps)
                    [cap_radius - cap_rounding + cap_rounding * cos(angle),
                     cap_z + cap_rounding * sin(angle)]],
                [[0, cap_z + cap_rounding]]
            ));
}

// Print with the floor-facing surface on the bed.
assert(stem_top_height > root_fillet);
assert(1.5 * (cap_radius - stem_radius) <= cap_flare_height);
assert(stem_radius + root_fillet < arm_tip_radius - edge_chamfer);
assert(plate_thickness > edge_chamfer && plate_thickness <= arm_thickness);
assert(arm_ramp_start >= 0);
assert(arm_ramp_start + arm_ramp_length < knob_center_from_door - stem_radius - root_fillet);
assert(countersink_depth < plate_thickness);
union() {
    color("slategray") mounting_plate();
    color("darkorange") toe_knob();
}
