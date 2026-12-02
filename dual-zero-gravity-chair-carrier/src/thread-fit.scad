$fn = 200;
include <BOSL2/std.scad>
include <BOSL2/threading.scad>

// Small PETG fit sample; match these parameters to the carrier's M8 thread.
thread_diameter = 8;
thread_pitch = 1.25;
thread_diametral_clearance = 0.3;
thread_teardrop = true;
sample_width = 24;
sample_height = 12;
edge_radius = 1;
thread_entry_chamfer = 0.8;
epsilon = 0.02;

assert(thread_diameter > 0 && thread_pitch > 0);
assert(sample_width > thread_diameter + 2*edge_radius);
assert(sample_height > 2*edge_radius);

// Export with the thread axis horizontal, matching the recommended grip print.
translate([0,0,sample_width/2]) rotate([90,0,0]) difference() {
    linear_extrude(sample_height)
        offset(r=edge_radius) offset(delta=-edge_radius)
            square([sample_width,sample_width],center=true);
    translate([0,0,-epsilon])
        threaded_rod(d=thread_diameter,l=sample_height+2*epsilon,
            pitch=thread_pitch,internal=true,anchor=BOTTOM,
            blunt_start=false,bevel=false,teardrop=thread_teardrop,
            $slop=thread_diametral_clearance/4);
    for(top=[false,true])
        translate([0,0,top ? sample_height : 0])
            scale([1,1,top ? -1 : 1])
                cylinder(h=thread_entry_chamfer,
                    d1=thread_diameter+thread_diametral_clearance+2*thread_entry_chamfer,
                    d2=thread_diameter+thread_diametral_clearance);
}
