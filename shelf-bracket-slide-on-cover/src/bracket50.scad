// Compact solid shelf bracket, one wall screw (PETG).
// Frame (installed): x = away from wall, y = along wall, z = up. Wall face x=0, shelf face z=H.
// All screws are driven through the 45 deg sloped face; one cover plate hides them.
// The cover slides on horizontally (toward the wall); its peg enters the wall-screw counterbore.
// part = "assembly" | "bracket" (print orientation) | "cover" (print orientation) | "print"
$fn = 200;
part = "assembly";

// --- Main dimensions ---
L   = 50;    // shelf depth
H   = 50;    // wall height (H=L -> 45 deg face)
W   = 54;    // width along the wall (room for shelf screws beside the 19 mm bore)
YC  = 25.5;  // centre line of the hole pattern; below W/2 so the tapered top edge fits (print-up = +y)
TIP = 2;     // truncation at both ends of the sloped face

// --- Edges ---
RO  = 1.5;   // profile corner rounding
CH  = 1.0;   // cheek edge chamfer

// --- Wall anchor: Friulsider metal sleeve anchor, 8 mm drill, 45 mm long, hex head + 18 mm washer ---
// The sleeve passes through the bracket (through-fixing), so the hole fits the sleeve, not the bolt.
WALL_Z  = 35;    // anchor axis height (bore top must stay >=5 mm under the shelf)
TW      = 4;     // wall web under the washer; thin = more anchor length left for the concrete
HOLE_W  = 8.8;   // 8 mm sleeve + print clearance
CB_W    = 19;    // bore for the 18 mm washer; the socket is narrower
ANCHOR_L = 45;   // anchor length under the head
HEF_MIN  = 30;   // depth the anchor needs in the concrete: CHECK ON THE PACK
SEAT_F  = 0.4;   // small cone at counterbore floor (no sharp internal corner)

// --- Shelf screws (4 x 20) ---
SHELF_X  = L - 12;   // near the tip on purpose (less clamping -> less wall-screw pull)
SHELF_DY = 17;       // +/- from centre
TS       = 5;        // shelf web thickness
HOLE_S   = 4.5;
CB_S     = 9;

// --- Printing: teardrop caps point +y (up when printed on a cheek) ---
TD_CAP = 1.5;        // teardrop flat top this far above the circle (short bridge, prints without support)

// --- Cover ---
CT     = 2.0;        // cover thickness = pocket depth
PM     = 0.75;       // pocket margin around hole exits (bottom side)
PM_T   = 0.5;        // pocket margin above the top shelf hole (top side, under the 45 deg taper)
RP     = 2;          // pocket corner radius
CLR    = 0.2;        // cover clearance
PEG_D  = CB_W - 0.4; // peg into the wall-screw bore
PEG_L  = 8;          // peg length beyond cover underside
RIB    = 0.35;       // crush rib height
RIB_W  = 1.0;
NRIB   = 4;
PEG_CH = 0.8;        // peg tip lead-in
NOTCH  = [10, 1.5];  // pry notch: width (y), depth (z) at pocket bottom

// --- Derived ---
s2   = sqrt(2);
eps  = 0.01;
CBR  = CB_W/2;
TD_W = CBR + TD_CAP;                       // wall bore extent toward +y
// pocket footprint in the (y, z) plane, extruded along x (= cover insertion direction)
P_Z0 = min(WALL_Z - CBR, SHELF_X - CB_S/2 - TIP) - PM;
P_Z1 = WALL_Z + CBR + PM;
P_Y0 = YC - (SHELF_DY + CB_S/2 + PM);              // bottom edge (print-down side), straight wall
P_Y1 = YC + SHELF_DY + CB_S/2 + TD_CAP + PM_T;     // top edge at the pocket floor; widens by CT at the face (45 deg)
// checks
echo(str("max tile+adhesive so the anchor keeps ", HEF_MIN, " mm in concrete: ", ANCHOR_L - TW - HEF_MIN, " mm"));
echo(str("wall cbore top below shelf face: ", H - (WALL_Z + CBR), " mm (>=5)"));
echo(str("shelf cbore to wall cbore gap: ", SHELF_DY - CB_S/2 - TD_W, " mm (>=1.5)"));
echo(str("shelf cbore to side faces: ", YC - SHELF_DY - CB_S/2, " / ", W - YC - SHELF_DY - CB_S/2 - TD_CAP, " mm (>=4)"));
echo(str("pocket rim to tip (along slope): ", (H - TIP - P_Z1) * s2, " mm (>=3)"));
echo(str("pocket rim to side faces: ", P_Y0, " / ", W - (P_Y1 + CT), " mm (>=3)"));

// installed <-> sloped-face frame (s along slope, y, d inward)
M_HYP = [[1/s2,0,-1/s2,TIP],[0,1,0,0],[1/s2,0,1/s2,0],[0,0,0,1]];
M_INV = [[1/s2,0,1/s2,-TIP/s2],[0,1,0,0],[-1/s2,0,1/s2,TIP/s2],[0,0,0,1]];

module yext(y0, y1) translate([0, y1, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0) children();
module profile() offset(r = RO) offset(delta = -RO)
    polygon([[0,0],[TIP,0],[L,H-TIP],[L,H],[0,H]]);

// 2D teardrop, cap toward +Y, truncated TD_CAP above the circle
module tear(d) { r = d/2; intersection() {
    hull() { circle(r); polygon([[-r/s2, r/s2], [r/s2, r/s2], [0, r*s2]]); }
    translate([-r - 1, -r - 1]) square([d + 2, d + 1 + TD_CAP]); } }
// bore along +x starting at x0 (2D +Y -> global +y)
module xbore(d, x0, len) translate([x0, 0, 0]) rotate([0, 90, 0]) linear_extrude(len) tear(d);
// bore along +z
module zbore(d, z0, len) translate([0, 0, z0]) linear_extrude(len) tear(d);

// half-space d >= d0 (inside of the sloped face) as a big box in the sloped frame
module inside(d0 = 0) multmatrix(M_HYP) translate([-200, -200, d0]) cube([400, 400, 400]);
module outside(d1) multmatrix(M_HYP) translate([-200, -200, -400 + d1]) cube([400, 400, 400]);

// footprint reaches up to the taper's outer edge; taper() trims the top edge to 45 deg
module footprint(off = 0) offset(r = RP + off) offset(delta = -RP)
    translate([P_Y0, P_Z0]) square([P_Y1 + CT - P_Y0, P_Z1 - P_Z0]);
// half-space y + d <= y1 + CT - off*sqrt2 in the sloped frame: 45 deg top wall, no support needed
module taper(y1, off = 0) multmatrix(M_HYP) translate([-200, 0, 0]) rotate([90, 0, 90]) linear_extrude(400)
    polygon([[-200, 200], [-200, -200], [y1 + CT - off*s2 + 200, -200], [y1 + CT - off*s2 - 200, 200]]);
// (y,z) footprint extruded along x
module xprism() translate([-100, 0, 0]) rotate([90, 0, 90]) linear_extrude(300) children();

module bracket() color("SteelBlue") difference() {
    hull() { yext(0, W) offset(delta = -CH) profile(); yext(CH, W - CH) profile(); }
    // wall screw
    translate([0, YC, WALL_Z]) {
        xbore(HOLE_W, -1, TW + 2);
        xbore(CB_W, TW + SEAT_F, L + 10);
        translate([TW - eps, 0, 0]) rotate([0, 90, 0]) cylinder(d1 = CB_W - 2*SEAT_F, d2 = CB_W, h = SEAT_F + 2*eps);
    }
    // shelf screws
    for (sy = [-1, 1]) translate([SHELF_X, YC + sy*SHELF_DY, 0]) {
        zbore(HOLE_S, H - TS - 1, TS + 2);
        zbore(CB_S, -1, H - TS + 1);
    }
    // cover pocket + pry notch
    intersection() { outside(CT); xprism() footprint(); taper(P_Y1); }
    intersection() { outside(CT); taper(YC + NOTCH[0]/2 - CT);
        xprism() translate([YC - NOTCH[0]/2, P_Z0 - NOTCH[1]]) square([NOTCH[0], NOTCH[1] + RP]); }
}

// cover in installed position
module cover_installed() {
    color("Gold") intersection() { inside(0); outside(CT); xprism() footprint(-CLR); taper(P_Y1, CLR); }
    x_hyp = WALL_Z + TIP;                  // axis meets the sloped face
    x_tip = x_hyp - CT*s2 - PEG_L;
    color("Tomato") intersection() {
        inside(CT/2);   // start inside the plate: no coplanar outer face
        translate([x_tip, YC, WALL_Z]) rotate([0, 90, 0]) {
            cylinder(d1 = PEG_D - 2*PEG_CH, d2 = PEG_D, h = PEG_CH);
            translate([0, 0, PEG_CH - eps]) cylinder(d = PEG_D, h = PEG_L + CT*s2 + CBR + 5);
            for (i = [0 : NRIB - 1]) rotate([0, 0, 45 + i*360/NRIB])
                translate([PEG_D/2 - RIB, -RIB_W/2, PEG_CH + 1]) cube([2*RIB, RIB_W, PEG_L + CT*s2 + CBR + 4 - PEG_CH]);
        }
    }
}
// cover in print orientation: outer face on bed, peg up
module cover() translate([-(P_Z0 - CLR + TIP), 0, 0]) multmatrix(M_INV) cover_installed();

module print_bracket() rotate([90, 0, 0]) bracket();

if (part == "assembly") { bracket(); cover_installed(); }
else if (part == "bracket") print_bracket();
else if (part == "cover") cover();
else if (part == "print") { print_bracket(); translate([0, 10, 0]) cover(); }
