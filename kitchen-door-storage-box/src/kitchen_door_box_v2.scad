$fn = 200;

// All dimensions in mm. X = width, Y = depth (back at Y=0), Z = height.
// Slicer rule this design follows: within any one layer the wall has the same
// thickness all the way round. Thickness changes only with Z (layer by layer),
// so each layer prints as unbroken loops with no bead-count transitions.
/* [Envelope] */
top_width = 254;
bottom_width = 245;
top_depth = 85;
bottom_depth = 78;
height = 95;

/* [Shell] */
// Matches the slicer wall line width.
line = 0.42;
// Uniform wall: two extrusion lines on every side, back included.
wall = 2*line;
back_wall = wall;
// Full horizontal reinforcing rings: four extrusion lines thick.
ring_wall = 4*line;
base_band_height = 6;
rim_height = 3;
// Extra full rings as [z_bottom, z_top] pairs.
mid_rings = [];
// Each ring ramps back to `wall` over this height, one layer per step, so the
// inner surface never overhangs more than atan((ring_wall-wall)/height).
band_taper_height = 3;
band_taper_layer = 0.2;
floor_thickness = 0.8;
corner_radius = 6;
floor_fillet = 1.5;
// Optional foot bevel; zero preserves the exact measured bottom footprint.
base_chamfer = 0;

/* [Inner ribs] */
ribs = true;
// Smooth cosine "hill" seen from above: blends tangentially into the wall.
rib_height = 2;
rib_base_width = 10;
rib_profile_steps = 32;
// Ribs per wall, evenly spaced between the corner radii (0 disables).
front_rib_count = 3;
side_rib_count = 1;
back_rib_count = 0;

/* [Front rim and side grips - photo-derived proportions] */
front_drop = 18;
front_end_margin = max(corner_radius + wall, top_width * 0.08);
front_notch_radius = min(5, top_width * 0.05);
// Toggle the rounded holes in both side walls.
side_grips = false;
grip_width = 48;
grip_height = 12;
grip_from_top = 16;
roof_angle = 45;

/* [Back lightening openings] */
back_openings = false;
back_opening_width = 62;
back_opening_spacing = 82;
back_opening_bottom = 12;
back_opening_eave = 40;
back_opening_radius = 4;

/* [Keyholes] */
keyholes = true;

/* [Mounting - provisional screw dimensions, includes clearance] */
head_diameter = 8.5;
stem_diameter = 4.5;
keyhole_travel = 7;
// Vertical pair for narrow versions; wide versions use a horizontal pair.
mount_horizontal = top_width > top_depth;
mount_side_inset = 25;
mount_spacing = mount_horizontal ? top_width - 2*mount_side_inset : 40;
mount_top = 16;

/* [Preview] */
body_color = [0.78, 0.86, 0.90];
rib_color = [0.86, 0.64, 0.30];

/* [Hidden] */
eps = 0.02;
fillet_steps = 12;
cut_reach = max(top_width, top_depth);
band_taper_steps = max(1, ceil(band_taper_height/band_taper_layer));

function width_at(z) = bottom_width + (top_width-bottom_width)*z/height;
function depth_at(z) = bottom_depth + (top_depth-bottom_depth)*z/height;
function mount_x(i) = mount_horizontal ? (i-0.5)*mount_spacing : 0;
function mount_z(i) = height-mount_top-(mount_horizontal ? 0 : i*mount_spacing);

assert(back_wall == wall, "uneven wall thickness breaks the slicer loops");
assert(ring_wall >= wall);
assert(min(top_width, bottom_width) > 2*(ring_wall+corner_radius));
assert(min(top_depth,bottom_depth) > 2*ring_wall+2*corner_radius);
assert(head_diameter > stem_diameter && keyhole_travel > 0);
assert(front_drop > front_notch_radius);
assert(mount_z(1)-keyhole_travel-head_diameter/2 > base_band_height);
for (r=mid_rings) assert(r[1] > r[0] && r[0]-band_taper_height > base_band_height);

assert(roof_angle >= 45 && roof_angle < 90);
assert(grip_from_top > grip_height/2+rim_height);
assert(back_opening_bottom > base_band_height);
assert(back_opening_spacing > back_opening_width);
assert(back_opening_eave + back_opening_width/2*tan(roof_angle)
       < height-rim_height);

module rounded_rectangle(w,d,r) {
    translate([-w/2+r,r])
        offset(r=r) square([w-2*r,d-2*r]);
}

module outer_slice(z, inset=0) {
    translate([0,inset,z]) linear_extrude(eps)
        rounded_rectangle(width_at(z)-2*inset,
                          depth_at(z)-2*inset,corner_radius-inset);
}

module outside() {
    hull() {
        outer_slice(0,base_chamfer);
        outer_slice(base_chamfer);
        outer_slice(height-eps);
        // Exact measured envelope at Z=height.
        translate([0,0,height-eps]) linear_extrude(eps)
            rounded_rectangle(top_width,top_depth,corner_radius);
    }
}

module cavity_slice(z,inset=0,w=wall,b=back_wall) {
    translate([0,b+inset,z]) linear_extrude(eps)
        rounded_rectangle(width_at(z)-2*w-2*inset,
            depth_at(z)-w-b-2*inset,
            max(eps,corner_radius-w-inset));
}

// A quarter-circle floor transition, sampled into short smooth bands.
module cavity(w=wall,b=back_wall) {
    hull() {
        for (i=[0:fillet_steps]) let(a=90*i/fillet_steps)
            cavity_slice(floor_thickness+floor_fillet*(1-cos(a)),
                         floor_fillet*(1-sin(a)),w,b);
        cavity_slice(height+eps,0,w,b);
    }
}

module front_notch() {
    translate([0,top_depth/2,height-front_drop])
        rotate([90,0,0]) linear_extrude(cut_reach,center=true)
            translate([-top_width/2+front_end_margin+front_notch_radius,
                       front_notch_radius])
                offset(r=front_notch_radius)
                    square([top_width-2*front_end_margin-2*front_notch_radius,
                            front_drop+front_notch_radius]);
}

module front_scoop() {
    // Restrict the scoop to the front half, preserving the flat back.
    intersection() {
        front_notch();
        translate([-cut_reach,top_depth/2,0])
            cube([2*cut_reach,cut_reach,2*height]);
    }
}

// Rounded lower corners and straight sloped roof; no horizontal roof bridge.
module pointed_opening(w,lower_height,r) {
    union() {
        intersection() {
            translate([-w/2+r,-lower_height+r])
                offset(r=r) square([w-2*r,lower_height-r]);
            translate([-w/2,-lower_height]) square([w,lower_height]);
        }
        polygon([[-w/2,0],[w/2,0],[0,w/2*tan(roof_angle)]]);
    }
}

module grips() {
    translate([0,depth_at(height-grip_from_top)/2,height-grip_from_top])
        rotate([90,0,90]) linear_extrude(cut_reach,center=true)
            hull() for (side=[-1,1])
                translate([side*(grip_width-grip_height)/2,0])
                    circle(d=grip_height);
}

module back_opening_cuts() {
    if (back_openings)
        for (side=[-1,1])
            translate([side*back_opening_spacing/2,0,back_opening_eave])
                rotate([90,0,0])
                    linear_extrude(2*(ring_wall+eps),center=true)
                        pointed_opening(back_opening_width,
                            back_opening_eave-back_opening_bottom,
                            back_opening_radius);
}

// Circle clearance is preserved; tangent triangular crowns close at roof_angle.
module crowned_circle(d) {
    r = d/2;
    tangent_x = r*sin(roof_angle);
    tangent_z = r*cos(roof_angle);
    union() {
        circle(d=d);
        polygon([[-tangent_x,tangent_z],[tangent_x,tangent_z],
                 [0,r/cos(roof_angle)]]);
    }
}

// 2D axes are X and Z. Large entry below stem: lower box onto screws.
module keyhole() {
    union() {
        translate([0,-keyhole_travel]) crowned_circle(head_diameter);
        hull() for (z=[-keyhole_travel,0])
            translate([0,z]) circle(d=stem_diameter);
        crowned_circle(stem_diameter);
    }
}

module keyhole_cuts() {
    for (i=[0:1]) translate([mount_x(i),0,mount_z(i)])
        rotate([90,0,0]) linear_extrude(2*(ring_wall+eps),center=true)
            keyhole();
}

// Solid envelope without grips, used to follow the actual lowered front rim.
module rim_envelope() {
    difference() {
        outside();
        front_scoop();
    }
}

// Regions kept at ring_wall. `grow` widens every ring in Z only, so the
// thickness ramps layer by layer and never changes along a single layer.
module ring_mask(grow=0) {
    union() {
        translate([-cut_reach,-eps,-eps])
            cube([2*cut_reach,2*cut_reach,base_band_height+grow+eps]);
        for (r=mid_rings)
            translate([-cut_reach,-eps,r[0]-grow])
                cube([2*cut_reach,2*cut_reach,r[1]-r[0]+2*grow]);
        difference() {
            rim_envelope();
            translate([0,0,-rim_height-grow]) rim_envelope();
        }
    }
}

// Hill cross-section: u along the wall, v into the box from the inner face.
// The base sinks half a wall into the shell so the two fuse.
module rib_profile() {
    polygon(concat(
        [for (j=[0:rib_profile_steps]) let(u=rib_base_width*(j/rib_profile_steps-0.5))
            [u, rib_height*(1+cos(360*u/rib_base_width))/2]],
        [[rib_base_width/2,-wall/2], [-rib_base_width/2,-wall/2]]));
}

// Profile placed at Z=0 and sheared so it follows the tapered wall exactly.
module rib_sweep(pos, shear) {
    translate(pos)
        multmatrix([[1,0,shear[0],0],[0,1,shear[1],0],[0,0,1,0],[0,0,0,1]])
            linear_extrude(height) children();
}

// Vertical rib on the inner face; `t` is the position across the wall (0..1).
module rib(side, t) {
    dw = (top_width-bottom_width)/height;
    dd = (top_depth-bottom_depth)/height;
    if (side == "front")
        rib_sweep([(t-0.5)*(bottom_width-2*corner_radius), bottom_depth-wall, 0],
                  [(t-0.5)*dw, dd])
            mirror([0,1]) rib_profile();
    else if (side == "back")
        rib_sweep([(t-0.5)*(bottom_width-2*corner_radius), back_wall, 0],
                  [(t-0.5)*dw, 0])
            rib_profile();
    else
        scale([side == "left" ? -1 : 1, 1, 1])
            rib_sweep([bottom_width/2-wall,
                       corner_radius+t*(bottom_depth-2*corner_radius), 0],
                      [dw/2, t*dd])
                rotate([0,0,90]) rib_profile();
}

module all_ribs() {
    if (ribs) intersection() {
        outside();
        union() {
            for (i=[1:1:front_rib_count]) rib("front", i/(front_rib_count+1));
            for (i=[1:1:back_rib_count])  rib("back",  i/(back_rib_count+1));
            for (s=["left","right"], i=[1:1:side_rib_count])
                rib(s, i/(side_rib_count+1));
        }
    }
}

module shell() {
    difference() {
        union() {
            color(body_color) difference() {
                outside();
                union() {
                    cavity(ring_wall, ring_wall);
                    // k = band_taper_steps is the plain uniform wall.
                    for (k=[1:band_taper_steps]) let(f=k/band_taper_steps)
                        difference() {
                            cavity(ring_wall-(ring_wall-wall)*f,
                                   ring_wall-(ring_wall-back_wall)*f);
                            ring_mask(band_taper_height*f);
                        }
                }
            }
            color(rib_color) all_ribs();
        }
        front_scoop();
        if (side_grips) grips();
    }
}

// One connected part: uniform two-line shell, full rings and inner ribs.
difference() {
    shell();
    if (keyholes) keyhole_cuts();
    back_opening_cuts();
}
