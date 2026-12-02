use <s_hook.scad>
use <fentitarto.scad>

$fn = 200;
part_spacing = 100;

color("steelblue") window_hook();
translate([part_spacing, 0, 0])
    rotate([180, 0, 0]) color("orange") render() corner_support();
