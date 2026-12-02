$fn = 200;

use <bracket50.scad>

explode = true;
explode_distance = 20;

bracket();
translate([explode ? explode_distance : 0, 0, 0])
    cover_installed();
