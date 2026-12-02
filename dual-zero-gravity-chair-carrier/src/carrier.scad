$fn = 100;
include <BOSL2/std.scad>
include <BOSL2/threading.scad>

/* [Output] */
part = "assembly"; // [assembly,preview,yoke,grip,coupon]
show_tubes = true;
show_hardware = true;

/* [Chair dimensions - mm] */
tube_diameter = 22.5;
tube_diametral_clearance = 0.6;
tube_centres = 44;
available_tube_length = 170;
chair_mass_kg = 14.2; // Record only: not a certified load rating

/* [Hand grip] */
hand_width = 100;
hand_headroom = 20;
grip_diameter = 40;
grip_height = 55; // Centre above the tube centres
grip_end_radius = 4;

/* [Yokes and snap lips] */
yoke_thickness = 18;
stem_width = 18;
lower_saddle_wall = 6;
upper_snap_wall = 3;
mouth_half_angle = 65;
mouth_direction = 90; // Upwards in the yoke's printed profile
spring_taper_start = 270;
spring_taper_end = 315;
minimum_saddle_gap = 4;
tube_path_clearance = 0.5;
root_fillet = 2;
tip_radius = 0.8;
edge_chamfer = 0.5;
arc_steps = 120;

/* [Grip joints and hardware] */
thread_diameter = 8;
thread_pitch = 1.25;
thread_diametral_clearance = 0.3;
thread_depth = 50; // Threaded cavity length at each grip end
thread_teardrop = true; // Y+ roof relief for horizontal printing
thread_entry_chamfer = 0.8;
bolt_length = 40; // Under-head length; head is additional
bolt_thread_length = 40;
bolt_head_height = 6;
bolt_head_across_flats = 13;
bolt_clearance = 0.6;
minimum_bolt_engagement = 16;
bolt_tip_clearance = 2;
minimum_central_bridge = 12;
key_across_flats = 24;
key_depth = 4;
key_clearance = 0.3; // Per side
key_corner_radius = 1.2;
key_root_radius = 1.2;
key_root_steps = 12;
joint_axial_clearance = 0.3;
washer_diameter = 24;
washer_thickness = 2;

/* [Preview] */
mesh_directory = "../build"; // Used only by preview; regenerate parts with matching parameters
tube_preview_extension = 20;
epsilon = 0.02;

/* [Hidden] */
grip_length = hand_width + hand_headroom;
total_contact_length = grip_length + 2*yoke_thickness;
bore_radius = (tube_diameter + tube_diametral_clearance)/2;
bolt_hole = thread_diameter + bolt_clearance;
key_radius = key_across_flats/sqrt(3);
grip_overall_length = grip_length+2*key_depth;
bolt_engagement = bolt_length-washer_thickness-yoke_thickness+key_depth;
thread_mask_depth = thread_depth+epsilon;

assert(tube_diameter > 0 && tube_diametral_clearance >= 0);
assert(total_contact_length <= available_tube_length,
       "Grip and yokes exceed unobstructed tube length");
assert(grip_diameter >= 40 && hand_headroom >= 0);
assert(upper_snap_wall > 2*edge_chamfer && tip_radius < upper_snap_wall/2);
assert(lower_saddle_wall >= upper_snap_wall);
assert(yoke_thickness > key_depth + joint_axial_clearance + 2*edge_chamfer);
assert(tube_centres > 2*(bore_radius+lower_saddle_wall) + minimum_saddle_gap);
assert(tube_centres > stem_width+tube_diameter+2*tube_path_clearance,
       "The central support obstructs entry from above");
assert(grip_height-grip_diameter/2 > bore_radius+upper_snap_wall);
assert(key_radius+key_clearance+key_root_radius < grip_diameter/2-grip_end_radius);
assert(bolt_hole < key_across_flats);
assert(mouth_half_angle > 0 && mouth_half_angle < 90);
assert(arc_steps >= 20 && edge_chamfer > 0 && root_fillet > 0);
assert(grip_length > 2*grip_end_radius);
assert(thread_diameter > 0 && thread_pitch > 0 && thread_diametral_clearance >= 0);
assert(thread_depth >= bolt_engagement+bolt_tip_clearance);
assert(bolt_engagement >= minimum_bolt_engagement,
       "Bolts do not engage enough of the grip thread");
assert(bolt_thread_length >= bolt_engagement,
       "Smooth bolt shank would enter the printed thread");
assert(bolt_thread_length <= bolt_length);
assert(grip_overall_length-2*thread_depth >= minimum_central_bridge,
       "Opposing threaded holes leave too little central material");
assert(part=="assembly" || part=="preview" || part=="grip" || part=="yoke" || part=="coupon");

function polar(r,a) = [r*cos(a),r*sin(a)];
function smoothstep(t) = t*t*(3-2*t);
// Thick bottom saddle blends into the thinner outer spring arm.
function wall(a) = a <= spring_taper_start ? lower_saddle_wall :
    a >= spring_taper_end ? upper_snap_wall :
    lower_saddle_wall + (upper_snap_wall-lower_saddle_wall)*
        smoothstep((a-spring_taper_start)/(spring_taper_end-spring_taper_start));

module hook_profile() {
    angles = [for(i=[0:arc_steps])
        mouth_direction+mouth_half_angle+
        (360-2*mouth_half_angle)*i/arc_steps];
    offset(r=tip_radius) offset(delta=-tip_radius)
        polygon(concat(
            [for(a=angles) polar(bore_radius+wall(a),a)],
            [for(i=[arc_steps:-1:0]) polar(bore_radius,angles[i])]
        ));
}

module raw_yoke_profile() {
    union() {
        for(side=[-1,1]) {
            translate([side*tube_centres/2,0]) scale([side,1]) hook_profile();
            hull() {
                translate([0,grip_height]) circle(r=stem_width/2);
                translate([side*(tube_centres/2-bore_radius-lower_saddle_wall/2),0])
                    circle(r=lower_saddle_wall/2);
            }
        }
        translate([0,grip_height]) circle(d=grip_diameter);
    }
}

module yoke_profile() {
    // Round concave junctions before restoring exact tube seats.
    difference() {
        offset(r=-root_fillet) offset(r=root_fillet) raw_yoke_profile();
        for(side=[-1,1]) translate([side*tube_centres/2,0]) circle(r=bore_radius);
    }
}

module key_profile(clearance=0) {
    offset(r=key_corner_radius) offset(delta=-key_corner_radius)
        polygon([for(a=[0:60:300]) polar((key_across_flats+2*clearance)/sqrt(3),a)]);
}

// A bicone kernel bevels both faces without filling concave profiles or mouths.
module chamfered_profile(height) {
    minkowski() {
        translate([0,0,edge_chamfer])
            linear_extrude(height-2*edge_chamfer)
                offset(delta=-edge_chamfer) children();
        union() {
            cylinder(h=edge_chamfer,r1=edge_chamfer,r2=0);
            mirror([0,0,1]) cylinder(h=edge_chamfer,r1=edge_chamfer,r2=0);
        }
    }
}

module yoke() {
    difference() {
        chamfered_profile(yoke_thickness) yoke_profile();
        translate([0,grip_height,-epsilon])
            cylinder(h=yoke_thickness+2*epsilon,d=bolt_hole);
        translate([0,grip_height,-epsilon])
            cylinder(h=edge_chamfer+epsilon,d1=bolt_hole+2*edge_chamfer,d2=bolt_hole);
        // Socket faces up on the print bed and inward on the assembly.
        translate([0,grip_height,yoke_thickness-key_depth-joint_axial_clearance])
            linear_extrude(key_depth+joint_axial_clearance+epsilon)
                key_profile(key_clearance);
        // Extra relief receives the grip key's rounded root.
        translate([0,grip_height,yoke_thickness-key_root_radius])
            linear_extrude(key_root_radius+epsilon)
                offset(r=key_root_radius) key_profile(key_clearance);
    }
}

module grip() {
    difference() {
        union() {
            translate([0,0,key_depth]) rotate_extrude()
                offset(r=grip_end_radius) offset(delta=-grip_end_radius)
                    square([grip_diameter/2,grip_length]);
            chamfered_profile(grip_length+2*key_depth) key_profile();
            // Concave key-to-barrel transitions; sockets have matching relief.
            for(top=[false,true])
                translate([0,0,top ? key_depth+grip_length : key_depth])
                    scale([1,1,top ? 1 : -1])
                        for(i=[0:key_root_steps-1]) hull()
                            for(j=[i,i+1]) let(a=90*j/key_root_steps)
                                translate([0,0,key_root_radius*(1-cos(a))-epsilon])
                                    linear_extrude(2*epsilon)
                                        offset(r=key_root_radius*(1-sin(a))) key_profile();
        }
        for(top=[false,true])
            translate([0,0,top ? grip_overall_length : 0])
                rotate([0,top ? 180 : 0,0]) {
                    // Rotation (rather than reflection) preserves right-handed threads.
                    translate([0,0,-epsilon])
                        threaded_rod(d=thread_diameter,l=thread_mask_depth,
                            pitch=thread_pitch,internal=true,anchor=BOTTOM,
                            blunt_start=false,bevel=false,teardrop=thread_teardrop,
                            $slop=thread_diametral_clearance/4);
                    cylinder(h=thread_entry_chamfer,
                        d1=thread_diameter+thread_diametral_clearance+2*thread_entry_chamfer,
                        d2=thread_diameter+thread_diametral_clearance);
                }
    }
}

module hardware() {
    for(top=[false,true])
        translate([0,grip_height,top ? total_contact_length : 0])
            rotate([top ? 180 : 0,0,0]) {
                translate([0,0,-washer_thickness]) {
                    cylinder(d=thread_diameter,h=bolt_length);
                    difference() {
                        cylinder(d=washer_diameter,h=washer_thickness);
                        translate([0,0,-epsilon]) cylinder(
                            d=bolt_hole,h=washer_thickness+2*epsilon);
                    }
                    translate([0,0,-bolt_head_height])
                        linear_extrude(bolt_head_height)
                            polygon([for(a=[0:60:300])
                                polar(bolt_head_across_flats/sqrt(3),a)]);
                }
            }
}

module displayed_yoke() {
    if(part=="preview") import(str(mesh_directory,"/yoke.stl"));
    else yoke();
}

module displayed_grip() {
    if(part=="preview") import(str(mesh_directory,"/grip.stl"));
    else grip();
}

module assembly() {
    color("DarkOrange") displayed_yoke();
    color("DarkOrange") translate([0,0,total_contact_length]) mirror([0,0,1]) displayed_yoke();
    color("SlateGray") translate([0,grip_height,yoke_thickness-key_depth]) displayed_grip();
    if(show_hardware) %hardware();
    if(show_tubes) for(side=[-1,1])
        %translate([side*tube_centres/2,0,-tube_preview_extension])
            cylinder(d=tube_diameter,h=total_contact_length+2*tube_preview_extension);
}

if(part=="yoke") yoke();
else if(part=="grip") grip();
else if(part=="coupon") chamfered_profile(yoke_thickness) hook_profile();
else rotate([90,0,90]) assembly();
