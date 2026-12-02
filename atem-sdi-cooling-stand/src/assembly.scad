// Assembly view and per-part export. PART selects what is emitted:
//   assembly | fan_frame_L | fan_frame_R   (the two side stands)
// Parts are emitted through fan_frame_print (print orientation: outer face down); "assembly" uses the
// same world-placed modules as the tests. CUT_X >= 0 clips the assembly to x >= CUT_X (section view).
include <params.scad>
include <unit.scad>
include <keepouts.scad>
include <fan_frame.scad>

PART = "assembly";
CUT_X = -1;
SHOW_ROD = true;          // M8 tie rod + 4 washers + 4 nuts
UNIT_ALPHA = 0.55;
FAN_ALPHA = 0.5;
CUT_BOX = 1000;

module assembled() {
    color("orange") for (s = ["L", "R"]) fan_frame(s);
    if (SHOW_ROD) color("silver") { rod_dummy(ROD_D); rod_hardware(hex = true); }
    color("dimgray", FAN_ALPHA) for (s = ["L", "R"]) fan_dummy(s);
    color("white", UNIT_ALPHA) unit();
}

if (PART == "assembly") {
    echo(ROD_LEN = ROD_LEN);
    if (CUT_X >= 0) intersection() {
        assembled();
        translate([CUT_X, -CUT_BOX / 2, -CUT_BOX / 2]) cube(CUT_BOX);
    } else assembled();
}
else if (PART == "fan_frame_L") fan_frame_print("L");
else if (PART == "fan_frame_R") fan_frame_print("R");
else echo(str("ERROR: unknown PART ", PART));
