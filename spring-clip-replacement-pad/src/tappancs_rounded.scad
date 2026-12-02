
//
// Approximates the red plastic part shown in the images
// using these key dimensions you provided:
//
//   • Overall “plate” footprint: 15.4 mm × 16 mm
//   • Plate thickness: 2 mm in the center, 2.5 mm at the edges
//   • Two “side poles” (“ears”/posts): 
//        – 4 mm deep along the 16 mm side
//        – 4.6 mm along the 15.4 mm side
//        – 6.6 mm high from the bottom
//   • Connecting rod: 1.5 mm diameter
//
// Some assumptions made about exactly where holes/poles are placed.
//
// After rendering (F6), use:  File → Export → Export as STL
//

///////////// PARAMETERS /////////////
plate_length    = 15.8;      // one dimension of the base
plate_width     = 11;    // the "shorter" dimension of the base
thick_center    = 2;       // thickness in the middle
thick_sides     = 2.5;     // thickness at edges
pole_depth      = 4;       // "depth" of each pole along the 16 mm side
pole_width      = 4.6;     // width of each pole along the 15.4 mm side
pole_height     = 6.6;     // total height from bottom to top of each pole
rod_diameter    = 1.3;     // diameter of the connecting rod

// A guessed rectangular hole in the center:
hole_length     = 7.65;       // along the 16 mm direction (adjust as needed)
hole_width      = 3.3;       // along the 15.4 mm direction (adjust as needed)

///////////// MAIN PLATE /////////////
module base_plate()
{
    // For simplicity, make a 2 mm-thick plate overall,
    // then add 0.5 mm "strips" at the edges to get 2.5 mm.
    // Center everything around X=0, Y=0.
    
    difference() {
        // --- union of base center + thickened edges ---
        union() {
            // (A) The 2 mm center:
            translate([ -plate_length/2, -plate_width/2, 0 ])
                cube([ plate_length, plate_width, thick_center ], center=false);
            
            // (B) Extra thickness "strips" at left & right edges
            //     to bring total thickness to 2.5 mm.
            //     Each strip is 0.5 mm thicker than center.
            translate([ -plate_length/2, -plate_width/2, 0 ])
                cube([ pole_depth, plate_width, thick_sides ], center=false);              // left strip
            translate([  plate_length/2 - pole_depth, -plate_width/2, 0 ])
                cube([ pole_depth, plate_width, thick_sides ], center=false);              // right strip
        }
        
        // --- subtract a rectangular hole in the middle (guess) ---
        translate([ -hole_length/2, -hole_width/2, -1 ])  
            cube([ hole_length, hole_width, 20 ], center=false);
        // (the cube is made “tall” so it cuts completely through)
    }
}
///////////// SIDE POLES + ROD /////////////
module side_poles_and_rod()
{
    // A helper module for a single pole with a half-circle dome on top.
   module round_top_pole()
{
    // We'll treat pole_width as the dome's diameter, so top_radius = pole_width/2
    top_radius       = pole_width / 2;
    straight_height = pole_height - top_radius;

    union() {
        // 1) Rectangular portion of the pole
        cube([ pole_depth, pole_width, straight_height ], center=false);

        // 2) Dome on top (a half cylinder)
        translate([0, straight_height/2+0.15, straight_height]) {
            // Default cylinder() goes along Z;
            // rotate([0,90,0]) reorients it to run along X
            rotate([0,90,0]) {
                difference() {
                    // Full cylinder: diameter = pole_width, length = pole_depth
                    cylinder(d = pole_width, h = pole_depth, center=false, $fn = 64);

                    // Cut away the bottom half in Z<0, leaving the “top” hemisphere
                    translate([-999, -999, -999]) {
                        // This cube extends up to Z=0, removing everything below Z=0
                        cube([2000, 2000, 999], center=false);
                    }
                }
            }
        }
    }
}

    // Left pole
    translate([ -plate_length/2, -pole_width/2, 0 ]) {
        round_top_pole();
    }
    
    // Right pole
    translate([ plate_length/2 - pole_depth, -pole_width/2, 0 ]) {
        round_top_pole();
    }
    
    // Connecting rod, same as before
    rod_radius   = rod_diameter / 2;
    // Place rod near top:
    rod_center_z = pole_height - (pole_width/2);

    translate([ 0, 0, rod_center_z ]) {
        rotate([0,90,0]) {
            cylinder(d = rod_diameter, 
                     h = (plate_length - 2 * pole_depth),
                     center = true, 
                     $fn = 64);
        }
    }
}


///////////// FINAL PART /////////////
union() {
    base_plate();
    side_poles_and_rod();
}