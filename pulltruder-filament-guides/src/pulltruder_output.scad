// M6 threaded tube: 26mm long, 1.85mm inner bore, cone lead-in on -Z end
include <BOSL2/std.scad>
include <BOSL2/screws.scad>
$fn = 200;

tube_len = 26;
inner_d  = 2.2;

// Cone (BOTTOM / -Z end)
cone_len = 3;
cone_d2  = 5;

pulltruder_output();

module pulltruder_output() {
    difference() {
        // Put the hex head on the +Z end by flipping the screw
        rotate([180,0,0])
            screw("M6", length=tube_len, thread=true, head="hex", anchor=CENTER);

        union() {
            // Make the through-bore long enough to pass through the head as well
            // (safe margin; exact head height for M6 hex is ~4mm)
            cyl(d=inner_d, h=tube_len + 20, anchor=CENTER);

            // Conical lead-in stays at the -Z tip (opposite the head)
             translate([0,0,tube_len/2])
                cyl(h=cone_len, d1=inner_d, d2=cone_d2, anchor=BOTTOM);
        }
    }
}
