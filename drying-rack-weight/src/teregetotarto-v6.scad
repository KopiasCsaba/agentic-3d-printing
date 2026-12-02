$fn = 200;

/* [Barrel and cradle] */
bottle_diameter = 193;
depth = 10;
glue_gap = 0;
tip_wall = 3.2;
base_wall = 3.2;
contact_wall = 3.2;
rib_width = 3.2;
rib_angles = [30, 45, 60];
window_fillet = 2;
corner_chamfer = 1;
edge_chamfer = 0.5;
solid_reference = false;

/* [Feet] */
foot_count = 4;
foot_height = 6;
foot_width = 14;
foot_end_margin = 8;
foot_corner_radius = 1.5;

/* [Ratchet strap] */
part = "plate"; // [plate,layout,cradle,strap,assembly,coupon,coupon_assembly,tail_coupon,fit_gauge]
strap_thickness = 1.6;
strap_width = 6; // Along Z, centered; leaves cheek_height >= buckle_wall / 2.
strap_clearance = 0.6;
strap_end_angle = 10;
strap_outset = 3; // Inner face of tails, outside the cradle edge.
strap_transition_height = 4;
tail_length = 64;
tail_tip_length = 5;
tail_tip_taper = 0.6;
tail_channel_play = 0.05; // Total radial play of the toothed tail between rail and end bridges.
tooth_land = 0.5; // Flat crest, wide enough to print at full height.
tooth_ramp = 1.8; // Insertion ramp length along the tail.
tooth_gap = 0.6; // Valley between a crest and the next ramp; holds the pawl nose.
locking_angle = 15; // Retaining slope on shoulder; resists outward camming.
tooth_first_y = -5;
tooth_root_radius = 0.15;

/* [Buckle and pawl] */
// Sizes the channel and the unleaned pawl, as in v3.
buckle_tooth_height = 1;
// The pawl leans toward the tail about its root until its rounded nose tip
// rests at pawl_rest_u, below the tooth valley floor, so it stays preloaded
// against the tail. A pocket in the guide cheeks makes room for the nose.
pawl_rest_u = 0.6;
pawl_wall_gap = 0.3; // Clearance from nose to pocket and inner rail.
pocket_fillet = 0.5;
max_pawl_strain = 0.015; // PETG bending strain limit for repeated clicks.
pawl_nose_radius = 0.2; // Modeled tip rounding, about what a 0.4 mm nozzle prints.
fit_clearance = 0.3;
buckle_length = 34;
buckle_wall = 3;
inner_rail_overlap = 1.5;
guide_overlap = 1.2;
end_bridge_length = 5;
pawl_length = 19;
pawl_thickness = 1.2;
pawl_beam_inner = 4.9;
pawl_engagement = 0.8;
pawl_nose_height = 3;
pawl_root_radius = 1.5;
pawl_flex_space = 1.4;
buckle_corner_radius = 1;
contact_edge_chamfer = 0.3;

/* [Display and fit coupon] */
layout_gap = 15;
plate_gap = 3; // Plate: strap-to-cradle clearance where the flipped arch dips into the bowl.
assembly_seat_gap = 0.15;
coupon_margin = 4;
// Stepped fit gauge, tip (1 dot) to grip (most dots): total play per step.
gauge_plays = [0.3, 0.25, 0.2, 0.15, 0.1, 0.05, 0];
gauge_step = 7;
gauge_dot_radius = 0.3;
gauge_dot_depth = 0.4;
profile_only = false;

/* [Hidden] */
radius = bottle_diameter / 2 + glue_gap;
side = radius + tip_wall;
cradle_width = 2 * side;
rib_length = sqrt(2) * side;
epsilon = 0.01;
foot_first = foot_end_margin + foot_width / 2;
foot_pitch = (cradle_width - 2 * foot_first) / (foot_count - 1);
strap_z = (depth - strap_width) / 2;
cheek_height = strap_z - fit_clearance;
strap_inner_radius = radius + strap_clearance;
strap_center_radius = strap_inner_radius + strap_thickness / 2;
channel_outer = strap_thickness + buckle_tooth_height + fit_clearance;
inner_rail_start = -strap_outset - inner_rail_overlap;
outer_rail_start = pawl_beam_inner + pawl_thickness + pawl_flex_space;
buckle_outer = outer_rail_start + buckle_wall;
pawl_root_y = -buckle_length + end_bridge_length;
pawl_nose_y = pawl_root_y + pawl_length;
pawl_tip_u = strap_thickness + buckle_tooth_height - pawl_engagement;
strap_layout_y = tail_length + layout_gap;
coupon_tail_length = buckle_length + 2 * coupon_margin;
coupon_spacing = buckle_outer - inner_rail_start + layout_gap;
locking_slope = tan(locking_angle);
// Plate: the strap, turned 180 degrees, sinks into the cradle bowl until its
// outer arc is plate_gap from the bowl at the cradle top line and from the
// bowl rim corners.
strap_outer_radius = strap_inner_radius + strap_thickness;
plate_rise = max(sqrt(strap_outer_radius ^ 2 - (radius - plate_gap) ^ 2),
                 sqrt((strap_outer_radius + plate_gap) ^ 2 - radius ^ 2));
// Lean solved so the rotated nose-tip arc center sits at
// pawl_rest_u + pawl_nose_radius.
pawl_pivot = [pawl_beam_inner + pawl_thickness / 2, pawl_root_y];
nose_upper_angle = atan2(pawl_nose_height, pawl_beam_inner - pawl_tip_u);
nose_half_angle = (nose_upper_angle - locking_angle) / 2;
nose_center = [pawl_tip_u, pawl_nose_y] + pawl_nose_radius / sin(nose_half_angle) *
              [cos(locking_angle + nose_half_angle), sin(locking_angle + nose_half_angle)];
nose_arm = nose_center - pawl_pivot;
pawl_lean = acos((pawl_rest_u + pawl_nose_radius - pawl_pivot[0]) /
                 norm(nose_arm)) - atan2(nose_arm[1], nose_arm[0]);
nose_min_u = pawl_rest_u; // Innermost point of the leaned nose at rest.
valley_floor_u = strap_thickness - fit_clearance; // Tail on the inner rail.
// Cantilever surface strain when a crest on the bridges lifts the nose.
pawl_strain = 3 * pawl_thickness * (channel_outer - nose_min_u) / (2 * pawl_length ^ 2);
tooth_locking_slope = tan(locking_angle + pawl_lean); // Matches the leaned pawl face.
// Teeth fill the channel except tail_channel_play, so they still reach past
// the pawl nose when the pawl presses the tail onto the inner rail.
tooth_height = channel_outer + fit_clearance - strap_thickness - tail_channel_play;
tooth_pitch = tooth_land + tooth_ramp + tooth_gap;
tooth_count = floor((tail_length - tail_tip_length + tooth_first_y) / tooth_pitch);
// Crest overlap of the pawl tip, tail on the inner rail / on the end bridges.
engagement_min = tooth_height - max(0, nose_min_u - valley_floor_u);
engagement_max = engagement_min + fit_clearance;
echo(pawl_lean = pawl_lean, pawl_strain = pawl_strain,
     valley_preload = valley_floor_u - nose_min_u, tooth_height = tooth_height, tooth_pitch = tooth_pitch,
     engagement_min = engagement_min, engagement_max = engagement_max);

assert(bottle_diameter > 0 && depth > 0 && glue_gap >= 0);
assert(min(base_wall, contact_wall, rib_width, tip_wall) > 2 * edge_chamfer);
assert(foot_count >= 2 && floor(foot_count) == foot_count);
assert(foot_height > 2 * foot_corner_radius && foot_width > 2 * foot_corner_radius);
assert(foot_end_margin >= corner_chamfer && foot_pitch > foot_width);
assert(strap_width > 2 * contact_edge_chamfer && cheek_height >= buckle_wall / 2);
assert(strap_thickness > 2 * contact_edge_chamfer && strap_clearance >= 0);
assert(strap_end_angle > 0 && strap_end_angle < 45);
assert(strap_outset > fit_clearance && strap_transition_height > strap_thickness);
assert(tooth_gap > 2 * tooth_root_radius && tooth_height > 2 * tooth_root_radius);
assert(tail_channel_play > 0 && tooth_land > 2 * tooth_root_radius);
assert(engagement_min > pawl_engagement / 2);
// The valley root stays inside the pawl tip even with the tail on the bridges.
assert(nose_min_u - pawl_wall_gap > -fit_clearance); // Clear of the inner rail.
assert(pawl_lean >= 0 && pawl_lean < 15 && pawl_wall_gap >= fit_clearance);
assert(pawl_strain < max_pawl_strain);
// Nose travel to clear a crest on the bridges fits in the leaned flex space.
assert(channel_outer - nose_min_u < pawl_flex_space + pawl_length * sin(pawl_lean) - fit_clearance);
assert(pawl_engagement > fit_clearance && pawl_engagement < buckle_tooth_height);
assert(pawl_flex_space > pawl_engagement + fit_clearance);
assert(pawl_thickness > 0 && pawl_length > 2 * pawl_root_radius);
assert(locking_angle > 0 && locking_angle < 30);
assert(locking_slope * pawl_length > pawl_beam_inner + pawl_thickness / 2 - pawl_tip_u);
assert(pawl_nose_y + pawl_nose_height < -end_bridge_length - epsilon);
assert(pawl_beam_inner - pawl_root_radius >= channel_outer);
assert(guide_overlap > fit_clearance && guide_overlap < pawl_tip_u - fit_clearance);
assert(cheek_height > contact_edge_chamfer && tail_tip_taper < strap_thickness / 2);
assert(tooth_count >= 3 && tail_length > buckle_length + tail_tip_length);
assert(part == "plate" || part == "layout" || part == "cradle" || part == "strap" ||
       part == "assembly" || part == "coupon" || part == "coupon_assembly" ||
       part == "tail_coupon" || part == "fit_gauge");

module outline() {
    difference() {
        offset(delta = corner_chamfer, chamfer = true)
            offset(delta = -corner_chamfer) square([cradle_width, side]);
        translate([side, side]) circle(r = radius);
    }
}

module ribs() {
    for (angle = rib_angles)
        translate([side, side]) rotate(180 + angle)
            translate([0, -rib_width / 2]) square([rib_length, rib_width]);
}

module windows() {
    // Round the openings and rib-to-skin junctions, leaving a continuous rim.
    offset(r = window_fillet) offset(delta = -window_fillet)
        difference() {
            translate([base_wall, base_wall])
                square([side - 2 * base_wall, side - 2 * base_wall]);
            translate([side, side]) circle(r = radius + contact_wall);
            ribs();
        }
}

module original_profile() {
    difference() {
        outline();
        if (!solid_reference) {
            windows();
            translate([cradle_width, 0]) mirror([1, 0]) windows();
        }
    }
}

// Rounded pads merge with the base; their flat bottoms are exactly Y=-6.
module feet() {
    for (i = [0 : foot_count - 1])
        translate([foot_first + i * foot_pitch - foot_width / 2, -foot_height])
            offset(r = foot_corner_radius)
                translate([foot_corner_radius, foot_corner_radius])
                    square([foot_width - 2 * foot_corner_radius,
                            foot_height + base_wall - 2 * foot_corner_radius]);
}


module cradle_profile() {
    offset(r = -window_fillet) offset(r = window_fillet)
        union() { original_profile(); feet(); }
}

// All buckle coordinates use U outward from the smooth inner tail face,
// Y negative down the tail, and the same Z as the cradle.
module rounded_rect(x, y, width, height, r) {
    translate([x + r, y + r]) offset(r = r)
        square([width - 2 * r, height - 2 * r]);
}

module buckle_frame_profile() {
    union() {
        rounded_rect(inner_rail_start, -buckle_length,
                     -fit_clearance - inner_rail_start, buckle_length, buckle_corner_radius);
        rounded_rect(outer_rail_start, -buckle_length,
                     buckle_wall, buckle_length, buckle_corner_radius);
        for (y = [-buckle_length, -end_bridge_length])
            rounded_rect(channel_outer, y, buckle_outer - channel_outer,
                         end_bridge_length, buckle_corner_radius);
    }
}

module pawl_lean() {
    translate(pawl_pivot) rotate(pawl_lean) translate(-pawl_pivot) children();
}

// Upright tongue; the beam runs on into the end bridge so the lean keeps it anchored.
module pawl_body() {
    translate([pawl_beam_inner, pawl_root_y - pawl_root_radius - 1])
        square([pawl_thickness, pawl_length + pawl_nose_height + pawl_root_radius + 1]);
    pawl_nose();
}

module pawl_nose() {
    offset(r = pawl_nose_radius) offset(delta = -pawl_nose_radius)
        polygon([[pawl_tip_u, pawl_nose_y],
                 [pawl_beam_inner + pawl_thickness,
                  pawl_nose_y + locking_slope * (pawl_beam_inner + pawl_thickness - pawl_tip_u)],
                 [pawl_beam_inner + pawl_thickness, pawl_nose_y + pawl_nose_height],
                 [pawl_beam_inner, pawl_nose_y + pawl_nose_height]]);
}

module pawl_profile() {
    // Full-depth tongue prints from the bed. Its nose loads only the
    // centered strap; guide cheeks stop short of the moving nose.
    offset(r = -tooth_root_radius) offset(r = tooth_root_radius)
        union() {
            pawl_lean() pawl_body();
            // Root fillets: local closing of the leaned beam with the end bridge.
            intersection() {
                offset(r = -pawl_root_radius) offset(r = pawl_root_radius) union() {
                    pawl_lean() pawl_body();
                    translate([channel_outer, -buckle_length])
                        square([buckle_outer - channel_outer, end_bridge_length]);
                }
                translate([pawl_beam_inner - pawl_root_radius - 1, pawl_root_y - epsilon])
                    square([pawl_thickness + 2 * pawl_root_radius + 2, pawl_root_radius + 1]);
            }
        }
}

// Room for the nose over its whole swing, from upright to full lean.
module nose_pocket() {
    offset(r = pawl_wall_gap) intersection() {
        hull() for (i = [0 : 8])
            translate(pawl_pivot) rotate(pawl_lean * i / 8) translate(-pawl_pivot) pawl_nose();
        translate([inner_rail_start, -buckle_length])
            square([guide_overlap + pawl_wall_gap - inner_rail_start, buckle_length]);
    }
}

module guide_cheek_profile() {
    offset(r = pocket_fillet) offset(delta = -pocket_fillet) difference() {
        union() {
            rounded_rect(inner_rail_start, -buckle_length,
                         guide_overlap - inner_rail_start, buckle_length, buckle_corner_radius);
            for (y = [-buckle_length, -end_bridge_length])
                rounded_rect(inner_rail_start, y, buckle_outer - inner_rail_start,
                             end_bridge_length, buckle_corner_radius);
        }
        nose_pocket();
    }
}

module buckle_raw() {
    linear_extrude(height = depth) {
        buckle_frame_profile();
        pawl_profile();
    }
    // Bottom cheek prints on the bed. The top cheek keeps only the two end
    // bridges (spanning the channel, supported on both sides); a flat ledge
    // over the channel would need supports.
    linear_extrude(height = cheek_height) guide_cheek_profile();
    translate([0, 0, depth - cheek_height])
        linear_extrude(height = cheek_height) top_cheek_profile();
}

module top_cheek_profile() {
    for (y = [-buckle_length, -end_bridge_length])
        rounded_rect(inner_rail_start, y, buckle_outer - inner_rail_start,
                     end_bridge_length, buckle_corner_radius);
}

// Flared entry and exit edges ease threading through the centered channel.
module buckle_mouth_chamfers() {
    for (top = [true, false]) {
        y = top ? 0 : -buckle_length;
        direction = top ? -1 : 1;
        hull() {
            translate([-fit_clearance - contact_edge_chamfer,
                       y - epsilon / 2, strap_z - fit_clearance - contact_edge_chamfer])
                cube([channel_outer + fit_clearance + 2 * contact_edge_chamfer,
                      epsilon, strap_width + 2 * fit_clearance + 2 * contact_edge_chamfer]);
            translate([-fit_clearance, y + direction * contact_edge_chamfer - epsilon / 2,
                       strap_z - fit_clearance])
                cube([channel_outer + fit_clearance, epsilon,
                      strap_width + 2 * fit_clearance]);
        }
    }
}

module buckle() {
    difference() { buckle_raw(); buckle_mouth_chamfers(); }
}

// Profile erosion and a conical sweep produce relief at both broad faces.
module beveled_extrusion(height, chamfer) {
    translate([0, 0, chamfer - epsilon])
        linear_extrude(height = height - 2 * chamfer + 2 * epsilon) children();
    for (top = [false, true])
        translate([0, 0, top ? height : 0]) scale([1, 1, top ? -1 : 1])
            minkowski() {
                linear_extrude(height = epsilon) offset(delta = -chamfer) children();
                cylinder(h = chamfer - epsilon, r1 = 0, r2 = chamfer);
            }
}

module at_tail(left) {
    translate([left ? -strap_outset : cradle_width + strap_outset, side, 0])
        scale([left ? -1 : 1, 1, 1]) children();
}

module cradle() {
    // Rounded 2D perimeter and existing filleted rib openings.
    beveled_extrusion(depth, edge_chamfer) cradle_profile();
    for (left = [true, false]) at_tail(left) buckle();
}

module tooth(y) {
    // Insertion toward -Y follows the ramp; +Y meets the retaining shoulder.
    // The flat land keeps the crest at full height after slicing.
    polygon([[strap_thickness - epsilon, y - tooth_land - tooth_ramp],
             [strap_thickness + tooth_height, y - tooth_land],
             [strap_thickness + tooth_height, y],
             [strap_thickness - epsilon, y - tooth_locking_slope * (tooth_height + epsilon)]]);
}

module tail_profile(length = tail_length, top = strap_transition_height) {
    offset(r = -tooth_root_radius) offset(r = tooth_root_radius)
        union() {
            polygon([[0, top], [strap_thickness, top],
                     [strap_thickness, -length + tail_tip_length],
                     [strap_thickness - tail_tip_taper, -length],
                     [tail_tip_taper, -length], [0, -length + tail_tip_length]]);
            for (i = [0 : tooth_count - 1])
                let(y = tooth_first_y - i * tooth_pitch)
                    if (y > -length + tail_tip_length + tooth_pitch) tooth(y);
        }
}

module arch_profile() {
    translate([side, side])
        intersection() {
            difference() {
                circle(r = strap_inner_radius + strap_thickness);
                circle(r = strap_inner_radius);
            }
            polygon(concat([[0, 0]],
                [for (a = [strap_end_angle, 90, 180 - strap_end_angle])
                    3 * strap_center_radius * [cos(a), sin(a)]]));
        }
}

module strap_profile() {
    union() {
        arch_profile();
        for (left = [true, false]) {
            at_tail(left) tail_profile();
            angle = left ? 180 - strap_end_angle : strap_end_angle;
            hull() {
                translate([side + strap_center_radius * cos(angle),
                           side + strap_center_radius * sin(angle)])
                    circle(r = strap_thickness / 2);
                translate([left ? -strap_outset - strap_thickness / 2 :
                                  cradle_width + strap_outset + strap_thickness / 2,
                           side + strap_transition_height])
                    circle(r = strap_thickness / 2);
            }
        }
    }
}

module rounded_band_end() {
    cylinder(h = contact_edge_chamfer, r1 = strap_thickness / 2 - contact_edge_chamfer,
             r2 = strap_thickness / 2);
    translate([0, 0, contact_edge_chamfer - epsilon])
        cylinder(h = strap_width - 2 * contact_edge_chamfer + 2 * epsilon,
                 r = strap_thickness / 2);
    translate([0, 0, strap_width - contact_edge_chamfer])
        cylinder(h = contact_edge_chamfer, r1 = strap_thickness / 2,
                 r2 = strap_thickness / 2 - contact_edge_chamfer);
}

module tail(length = tail_length, top = strap_transition_height) {
    difference() {
        linear_extrude(height = strap_width) tail_profile(length, top);
        // Relieve the smooth guide edge and tooth crests at both broad faces.
        for (upper = [false, true])
            translate([0, 0, upper ? strap_width : 0]) scale([1, 1, upper ? -1 : 1])
                for (outer = [false, true])
                    translate([outer ? strap_thickness + tooth_height : 0, top + epsilon, 0])
                        scale([outer ? -1 : 1, 1, 1]) rotate([90, 0, 0])
                            linear_extrude(height = length + top + 2 * epsilon)
                                polygon([[-epsilon, -epsilon],
                                         [contact_edge_chamfer, -epsilon],
                                         [-epsilon, contact_edge_chamfer]]);
    }
}

module strap() {
    translate([side, side, 0]) rotate([0, 0, strap_end_angle])
        rotate_extrude(angle = 180 - 2 * strap_end_angle)
            polygon([[strap_inner_radius + contact_edge_chamfer, 0],
                     [strap_inner_radius + strap_thickness - contact_edge_chamfer, 0],
                     [strap_inner_radius + strap_thickness, contact_edge_chamfer],
                     [strap_inner_radius + strap_thickness, strap_width - contact_edge_chamfer],
                     [strap_inner_radius + strap_thickness - contact_edge_chamfer, strap_width],
                     [strap_inner_radius + contact_edge_chamfer, strap_width],
                     [strap_inner_radius, strap_width - contact_edge_chamfer],
                     [strap_inner_radius, contact_edge_chamfer]]);
    for (left = [true, false]) {
        at_tail(left) tail();
        angle = left ? 180 - strap_end_angle : strap_end_angle;
        hull() {
            translate([side + strap_center_radius * cos(angle),
                       side + strap_center_radius * sin(angle), 0]) rounded_band_end();
            translate([left ? -strap_outset - strap_thickness / 2 :
                              cradle_width + strap_outset + strap_thickness / 2,
                       side + strap_transition_height, 0]) rounded_band_end();
        }
    }
}

// Smooth bar whose thickness grows toward the grip. Push it tip-first into
// the printed buckle; the first segment that stops at the entry bridge shows
// one dot more than the tightest play that passes.
module fit_gauge() {
    n = len(gauge_plays);
    full = channel_outer + fit_clearance;
    difference() {
        beveled_extrusion(strap_width, contact_edge_chamfer)
            offset(r = -tooth_root_radius) offset(r = tooth_root_radius) union() {
                for (i = [0 : n - 1])
                    translate([0, -(i + 1) * gauge_step])
                        square([full - gauge_plays[n - 1 - i], gauge_step + epsilon]);
                translate([0, -epsilon]) square([full + 2, coupon_margin]);
            }
        // Tapered entry on the tip.
        translate([0, -n * gauge_step, -epsilon]) linear_extrude(strap_width + 2 * epsilon)
            polygon([[-epsilon, -epsilon], [tail_tip_taper, -epsilon],
                     [-epsilon, tail_tip_length]]);
        for (i = [0 : n - 1], d = [0 : n - 1 - i])
            translate([full / 2 - 0.4, -(i + 1) * gauge_step + 0.8 + d * 0.85,
                       strap_width - gauge_dot_depth])
                cylinder(r = gauge_dot_radius, h = gauge_dot_depth + epsilon, $fn = 16);
    }
}

module coupon() {
    buckle();
    translate([coupon_spacing, 0, 0])
        tail(length = coupon_tail_length, top = coupon_margin);
}

if (profile_only) {
    if (part == "strap") strap_profile(); else cradle_profile();
} else if (part == "cradle") cradle();
else if (part == "strap") strap();
else if (part == "coupon") coupon();
else if (part == "fit_gauge") fit_gauge();
else if (part == "tail_coupon") tail(length = coupon_tail_length, top = coupon_margin);
else if (part == "coupon_assembly") {
    buckle();
    translate([0, -assembly_seat_gap, strap_z]) color("orange")
        tail(length = coupon_tail_length, top = coupon_margin);
} else if (part == "assembly") {
    cradle();
    translate([0, -assembly_seat_gap, strap_z]) color("orange") strap();
} else if (part == "layout") {
    cradle();
    translate([0, strap_layout_y, 0]) strap();
} else {
    cradle();
    translate([side, side + plate_rise, 0]) rotate(180) translate([-side, -side, 0]) strap();
}
