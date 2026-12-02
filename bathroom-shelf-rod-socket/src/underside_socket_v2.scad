$fn = 200;

// Base z=0 mounts against the shelf. The rod exits toward +x.
part = "assembly";             // assembly, base, cone
explode = true;
explode_distance = 25;

// Dimensions in mm.
rod_d = 23.5;
rod_diameter_clearance = 0.6;
cone_rod_diameter_clearance = 1.0;
rod_seat_z = 3.9;
socket_height = 20;
flange_d = 52.2;
flange_h = 3;
screw_circle_d = 42;
screw_hole_d = 4.5;
screw_head_d = 9;
screw_angles = [60, 180, 300];
mounting_screws = true;
screws_inside = false;

edge = 0.4;
flange_edge = 0.25;
root_fillet = 1.2;
seat_fillet = 0.9;
profile_steps = 16;
eps = 0.01;

// Single-start right-hand thread, with flanks sloping for upright printing.
thread_root_r = 15;
thread_depth = 1.2;
thread_pitch = 4;
thread_crest_width = 0.45;
thread_flank_height = 1.3;
thread_radial_clearance = 0.35;
thread_flank_clearance = 0.25;
thread_start = 6;
thread_tip_taper = 1.7;
thread_start_taper = 1.2;
thread_steps_per_turn = 144;
thread_turns = ceil((socket_height-thread_start)/thread_pitch)+2;
thread_origin = thread_start-thread_pitch+edge;

skirt_shelf_gap = 0.3;
skirt_radial_clearance = 0.4;
skirt_wall = 2.2;
skirt_top_z = 4;
skirt_fillet = 1;
screw_cover_gap = 0.4;
cone_stop_r = 14.15;
cone_min_tip_r = 14.4;
cone_thread_wall = 2;
cone_tip_z = 25.5;
cone_entry_r = 16.4;
cone_entry_end = 5.45;
thread_runout_clearance = 0.2;

bore_r = (rod_d+rod_diameter_clearance)/2;
cone_bore_r = (rod_d+cone_rod_diameter_clearance)/2;
male_crest_r = thread_root_r+thread_depth;
female_root_r = thread_root_r+thread_radial_clearance;
female_crest_r = male_crest_r+thread_radial_clearance;
thread_runout_z = socket_height+thread_runout_clearance;
cone_inner_taper_end = socket_height+cone_stop_r-cone_bore_r;
skirt_inner_r = flange_d/2+skirt_radial_clearance;
skirt_outer_r = skirt_inner_r+skirt_wall;
skirt_fillet_r = skirt_inner_r-skirt_fillet;
skirt_fillet_z = flange_h+screw_cover_gap-skirt_fillet;
cone_taper_end_z = cone_tip_z-edge;
cone_taper_length = cone_taper_end_z-skirt_top_z;
full_thread_z = socket_height-thread_tip_taper;
full_thread_fraction = (full_thread_z-skirt_top_z)/cone_taper_length;
runout_fraction = (thread_runout_z-skirt_top_z)/cone_taper_length;
// Size one straight taper to retain the wall at both ends of the thread runout.
cone_taper_end_r = max(
    cone_min_tip_r+edge,
    skirt_outer_r+(female_crest_r+eps+cone_thread_wall-skirt_outer_r)/full_thread_fraction,
    skirt_outer_r+(female_root_r+cone_thread_wall-skirt_outer_r)/runout_fraction);
cone_tip_r = cone_taper_end_r-edge;
screw_head_depth = (screw_head_d-screw_hole_d)/2;
screw_seat_z = screws_inside ? rod_seat_z : flange_h;
slot_length = flange_d;
seat_pad_r = bore_r-seat_fillet-edge;

assert(rod_seat_z >= flange_h+seat_fillet-eps);
assert(thread_crest_width+2*(thread_flank_height+thread_flank_clearance) < thread_pitch);
assert(cone_inner_taper_end < cone_tip_z-edge);
assert(!mounting_screws || screw_head_depth < screw_seat_z);
assert(!mounting_screws || screw_circle_d/2+screw_head_d/2 < flange_d/2-flange_edge);
assert(!mounting_screws || (screws_inside
       ? screw_circle_d/2+screw_head_d/2 < seat_pad_r-edge &&
         screw_head_d < screw_circle_d*sin(60)
       : screw_circle_d/2-screw_head_d/2 > thread_root_r+root_fillet));
assert(cone_entry_r > thread_root_r+root_fillet);
assert(max(cone_bore_r,bore_r+edge) < cone_stop_r && cone_stop_r < thread_root_r-edge);
assert(skirt_shelf_gap+edge < skirt_fillet_z);
assert(0 < full_thread_fraction && full_thread_fraction < runout_fraction && runout_fraction < 1);
assert(cone_taper_end_r <= skirt_outer_r && skirt_outer_r-cone_taper_end_r <= cone_taper_length);

module radial_profile(points) {
    rotate_extrude() polygon(points);
}

module helix(radial_clearance=0, flank_clearance=0) {
    half_crest = thread_crest_width/2+flank_clearance;
    half_root = half_crest+thread_flank_height;
    root_r = thread_root_r+radial_clearance-2*eps;
    crest_r = male_crest_r+radial_clearance;
    section = [[root_r,-half_root], [crest_r,-half_crest],
               [crest_r,half_crest], [root_r,half_root]];
    sides = len(section);
    steps = thread_turns*thread_steps_per_turn;
    points = [for (i=[0:steps], point=section)
        let(turn=i/thread_steps_per_turn, angle=360*turn)
        [point.x*cos(angle), point.x*sin(angle), thread_origin+thread_pitch*turn+point.y]];
    faces = concat(
        [[for (j=[sides-1:-1:0]) j]],
        [for (i=[0:steps-1], j=[0:sides-1])
            let(a=i*sides+j, b=i*sides+(j+1)%sides)
            each [[a,b,b+sides], [a,b+sides,a+sides]]],
        [[for (j=[0:sides-1]) steps*sides+j]]);
    polyhedron(points, faces, convexity=12);
}

module flange() {
    r = flange_d/2;
    radial_profile([[0,0], [r-flange_edge,0], [r,flange_edge],
                    [r,flange_h-flange_edge], [r-flange_edge,flange_h], [0,flange_h]]);
}

module socket_core() {
    radial_profile(concat(
        [[0,flange_h-eps], [thread_root_r+root_fillet,flange_h-eps]],
        [for (i=[0:profile_steps]) let(angle=-90-i*90/profile_steps)
            [thread_root_r+root_fillet+root_fillet*cos(angle),
             flange_h+root_fillet+root_fillet*sin(angle)]],
        [[thread_root_r,socket_height-edge],
         [thread_root_r-edge,socket_height], [0,socket_height]]));
}

module male_thread() {
    intersection() {
        helix();
        radial_profile([[0,thread_start],
            [thread_root_r,thread_start],
            [male_crest_r,thread_start+thread_start_taper],
            [male_crest_r,socket_height-thread_tip_taper],
            [thread_root_r-edge,socket_height], [0,socket_height]]);
    }
}

module rod_slot() {
    // Extrude the rounded bore-floor profile sideways to form the escape path.
    wall_profile = concat(
        [for (i=[0:profile_steps]) let(angle=-90+i*90/profile_steps)
            [bore_r-seat_fillet+seat_fillet*cos(angle),
             flange_h+seat_fillet+seat_fillet*sin(angle)]],
        [[bore_r,socket_height-edge], [bore_r+edge,socket_height],
         [bore_r+edge,socket_height+eps]]);
    union() {
        radial_profile(concat([[0,flange_h]], wall_profile, [[0,socket_height+eps]]));
        rotate([90,0,90])
            linear_extrude(slot_length)
                polygon(concat(wall_profile,
                    [for (i=[len(wall_profile)-1:-1:0])
                        [-wall_profile[i].x,wall_profile[i].y]]));
    }
}

module screw_cut() {
    cylinder(d=screw_hole_d,h=screw_seat_z+2*eps);
    translate([0,0,screw_seat_z-screw_head_depth+eps])
        cylinder(d1=screw_hole_d,d2=screw_head_d+2*eps,h=screw_head_depth+eps);
}

module base() {
    difference() {
        union() {
            difference() {
                union() {
                    flange();
                    socket_core();
                    male_thread();
                }
                rod_slot();
            }
            translate([0,0,flange_h-eps])
                cylinder(r1=seat_pad_r, r2=seat_pad_r-edge, h=rod_seat_z-flange_h+eps);
        }
        if (mounting_screws)
            for (angle=screw_angles)
                rotate([0,0,angle]) translate([screw_circle_d/2,0,-eps]) screw_cut();
    }
}

module cone() {
    difference() {
        radial_profile(concat([
            [skirt_outer_r-edge,skirt_shelf_gap],
            [skirt_outer_r,skirt_shelf_gap+edge], [skirt_outer_r,skirt_top_z],
            [cone_taper_end_r,cone_taper_end_z], [cone_tip_r,cone_tip_z],
            [cone_bore_r+edge,cone_tip_z], [cone_bore_r,cone_tip_z-edge],
            // The cone seats on the socket mouth, leaving the screw circle clear.
            [cone_bore_r,cone_inner_taper_end], [cone_stop_r,socket_height],
            [female_root_r,socket_height], [female_root_r,cone_entry_end],
            [cone_entry_r,flange_h+screw_cover_gap]],
            [for (i=[0:profile_steps]) let(angle=90-i*90/profile_steps)
                [skirt_fillet_r+skirt_fillet*cos(angle),
                 skirt_fillet_z+skirt_fillet*sin(angle)]],
            [[skirt_inner_r,skirt_shelf_gap+edge], [skirt_inner_r+edge,skirt_shelf_gap]]));
        intersection() {
            helix(thread_radial_clearance,thread_flank_clearance);
            radial_profile([[0,flange_h-eps],
                [female_crest_r+eps,flange_h-eps],
                [female_crest_r+eps,full_thread_z],
                [female_root_r,thread_runout_z], [0,thread_runout_z]]);
        }
    }
}

if (part=="base") {
    base();
} else if (part=="cone") {
    // Tip on the bed so the skirt grows outward on the cone's taper.
    translate([0,0,cone_tip_z]) rotate([180,0,0]) cone();
} else {
    color("SeaGreen") base();
    color("DarkOrange") translate([0,0,explode ? explode_distance : 0]) cone();
}
