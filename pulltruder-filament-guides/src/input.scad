// M6 threaded tube: 28mm long, 1.85mm inner bore, with bottom cone lead-in
include <BOSL2/std.scad>
include <BOSL2/screws.scad>
$fn = 200;

tube_len = 28;
inner_d  = 1.85;

// Cone parameters (at the BOTTOM end, opposite the cutout side)
cone_len = 3;      // axial length of the cone
cone_d2  =5;      // outer (mouth) diameter of the cone at the very bottom

module standard_input() {
    difference() {
        standard_input_tube();
        cutout();
    }
}

standard_input();

module cutout() {
    z = tube_len/2 + 2;
    translate([-6,10,z]) rotate([90,0,0]) cylinder(h=20, d=12);
    translate([ 6,10,z]) rotate([90,0,0]) cylinder(h=20, d=12);
}

module standard_input_tube() {
    difference() {
        // External M6 (coarse) thread, no head. Axis along +Z.
        screw("M6", length=tube_len, thread=true, anchor=CENTER);

        // Subtractions: straight through-bore + conical lead-in at bottom
        union() {
            // Straight bore (slightly longer to avoid caps)
            cyl(d=inner_d, h=tube_len + 1, anchor=CENTER);

            // Cone bore at the BOTTOM face (other side from cutout()).
            // d1 matches inner_d to blend smoothly; d2 is the mouth.
            // Anchor at BOTTOM then place it on the -Z end.
            translate([0,0,-tube_len/2])
                cyl(h=cone_len, d1=cone_d2, d2=inner_d, anchor=BOTTOM);
        }
    }
}
