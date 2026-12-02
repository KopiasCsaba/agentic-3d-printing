// M6 threaded tube: 28mm long, 1.85mm inner bore, head on +Z with cone in head face
include <BOSL2/std.scad>
include <BOSL2/screws.scad>
$fn = 200;

tube_len = 28;
inner_d  = 2.2;

// Cone at HEAD face (+Z)
cone_len = 3;
cone_d2  = 5;

// Approx M6 hex head height
head_h   = 4;

module pulltruder_input() {
    difference() {
        pulltruder_input_tube();
        cutout();
    }
}

pulltruder_input();

module cutout() {
    z = tube_len/2 + 2;
    translate([-6,10,z]) rotate([90,0,0]) cylinder(h=20, d=12);
    translate([ 6,10,z]) rotate([90,0,0]) cylinder(h=20, d=12);
}

module pulltruder_input_tube() {
    difference() {
        // Head on +Z: flip the screw
        rotate([180,0,0])
            screw("M6", length=tube_len, thread=true, head="hex", anchor=CENTER);

        union() {
            // Through-bore (covers shank + head)
            cyl(d=inner_d, h=tube_len + head_h + 2, anchor=CENTER);

            // Cone only in the head, mouth at the +Z face
            translate([0,0, -tube_len/2 + head_h -3])
                cyl(h=cone_len, d1=cone_d2, d2=inner_d, anchor=TOP);
        }
    }
}
