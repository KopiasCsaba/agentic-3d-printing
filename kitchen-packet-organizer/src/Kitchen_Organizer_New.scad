include <BOSL2/std.scad>
$fn=200;
/* [Box Dimensions] */
// Total outer width (X axis)
box_width = 110;
// Total outer depth (Y axis)
box_depth = 69;
// Total outer height (Z axis)
box_height = 62;

/* [Grid Configuration] */
// Number of subsections along the width
columns = 5;
// Number of subsections along the depth
rows = 1;

/* [Thicknesses] */
// Thickness of the outer and divider walls
wall_thickness = 0.8;
// Thickness of the bottom floor
floor_thickness = 1.4;

/* [Aesthetics] */
// Rounding radius for outer corners and bottom edges
outer_rounding = 3.0;
// Rounding radius for inner compartment corners
inner_rounding = 1.5;

/* [Internal Calculations] */
// Calculate compartment dimensions based on total size and wall thickness
comp_width = (box_width - (columns + 1) * wall_thickness) / columns;
comp_depth = (box_depth - (rows + 1) * wall_thickness) / rows;
comp_height = box_height - floor_thickness;

// Main assembly
diff("remove")
{
    cuboid([box_width, box_depth, box_height], 
           rounding=outer_rounding, 
           except=TOP, 
           anchor=BOTTOM);

    // Subtract compartments
    grid_copies(spacing=[comp_width + wall_thickness, comp_depth + wall_thickness], n=[columns, rows])
        translate([0, 0, floor_thickness])
        tag("remove")
        cuboid([comp_width, comp_depth, comp_height + 0.1], 
               rounding=inner_rounding, 
               except=TOP, 
               anchor=BOTTOM);
}


