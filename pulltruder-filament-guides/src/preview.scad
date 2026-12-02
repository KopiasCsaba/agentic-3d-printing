include <BOSL2/std.scad>
use <pulltruder_input.scad>
use <pulltruder_output.scad>
use <input.scad>
use <output.scad>

$fn = 200;
part_spacing = 18;

color("steelblue") pulltruder_input();
translate([part_spacing, 0, 0]) color("steelblue") pulltruder_output();
translate([2 * part_spacing, 0, 0]) color("orange") standard_input();
translate([3 * part_spacing, 0, 0]) color("orange") standard_output();
