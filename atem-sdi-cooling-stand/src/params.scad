// Parameters for the ATEM SDI Extreme ISO side stands. All dimensions in mm.
// World: X = length (left->right), Y = depth (0 = unit front body edge, + to back), Z = up (0 = desk).
PREVIEW = false;          // true for fast checks
$fn = PREVIEW ? 48 : 200;

// --- Unit (from drawing; may be off by a few mm) ---
UNIT_W       = 369.8;
UNIT_BODY_D  = 135;
UNIT_BNC_D   = 15.5;
UNIT_H_FRONT = 19;
UNIT_H_BACK  = 39.6;
UNIT_FRONT_R = 10;        // rounded front-lower edge
UNIT_BNC_Z0  = 8;         // BNC strip: start height above unit bottom
UNIT_BNC_H   = 16;        // BNC strip height
UNIT_BNC_INSET = 5;       // BNC strip inset from each side
UNIT_EPS     = 0.01;      // overlap to fuse hulled shapes
UNIT_MASS    = 1420;      // g

// --- Lift / tilt ---
LIFT_FRONT = 20;          // bottom plane z at y=0
LIFT_BACK  = 40;          // bottom plane z at y=UNIT_BODY_D
TILT = atan((LIFT_BACK - LIFT_FRONT) / UNIT_BODY_D);

// --- General PETG rules ---
FILLET_R  = 2;
CHAMFER   = 1;
MIN_WALL  = 2.4;
SLICES    = 5;            // steps used to build end chamfers / 3D fillets
GEO_EPS   = 0.01;         // overlap to fuse coincident faces

// --- Corner ledges (along the tilted bottom plane) and front lip ---
LEDGE_F_Y1 = 35;          // front ledge rear end (it starts at the lip's outer face)
LEDGE_B_Y0 = 105; LEDGE_B_Y1 = 135;   // back ledge (clipped to the body's rear edge)
LEDGE_T = 3;              // ledge slab thickness (min; the underside is flat, the top tilted)
LEG_GUSSET = 3;           // 45-degree gusset where the slab meets a leg (prints as a chamfer)
LEDGE_REACH = 30;         // ledge inner end, measured inward from the unit end (x)
RIB_T = MIN_WALL;         // ledge legs: walls along X from the slab down to the desk
LIP_Y = 3;  LIP_H = 8;  LIP_T = 3;
SEAT_GAP  = 0.1;          // ledge top sits this far below the unit's bottom plane
LIP_CLEAR = 0.5;          // lip contour clearance to the unit's rounded front edge

// --- Fan / frame plate ---
FAN = 120;  FAN_T = 25;  FAN_HOLE_PITCH = 105;
FAN_SCREW_D = 5.0;  FAN_OPEN_D = 116;
FAN_CY = 90;  FAN_CZ = 60;
FAN_MASS = 150;           // g (assumed)
END_GAP = 5;              // unit end to frame inner face
FRAME_T = 4;              // plate thickness; the fan sits flush on its flat outer face
FAN_Y0 = FAN_CY - FAN / 2;  FAN_Y1 = FAN_CY + FAN / 2;   // fan housing y extent
FAN_Z0 = FAN_CZ - FAN / 2;                // fan bottom (desk)
FAN_HEAD_D = 8;           // fan screw head diameter (assumed)
FAN_HEAD_H = 3;           // fan screw head height on the frame's inner face
FAN_HEAD_CLEAR = 0.5;     // ledge legs kept this far from a head / its fillet / the driver
FAN_DRIVER_D = 10;        // screwdriver reach kept clear along X in front of each head
FAN_DRIVER_L = 80;        // ... this far inward of the plate's inner face
FAN_FIT = 1;              // gap between the fan housing and frame features beside it
FRAME_OPEN_D = min(FAN_OPEN_D, FAN - 2 * MIN_WALL);   // frame ring bore (ring >= MIN_WALL)
PLATE_TOP_MARGIN = MIN_WALL + CHAMFER;   // plate top above the tallest ledge / lip top
FOOT_EXT = 2 * CHAMFER;   // parts reaching the desk are built this far below z=0 and clipped:
                          // flat feet, no rounded bottom edges
PLATE_UNDER_MARGIN = CHAMFER + 1;   // plate grown this far beyond every ledge / lip / leg / gusset footprint:
                          // they stand on plate (bed layer = footprint - bottom chamfer), never over the bore
BACK_BLOCK_W = 5;         // back plate block width (Y) behind the fan clearance

// --- M8 tie rod (recommended): through both plates' front blocks, inside the front ledges' U
// channels, washer + nut on both faces of each plate ---
ROD_D = 8;  ROD_HOLE_D = 8.5;
ROD_NUT_AF = 13;  ROD_NUT_H = 6.5;        // M8 hex nut (DIN 934)
ROD_WASHER_D = 16;  ROD_WASHER_T = 1.6;   // M8 washer (DIN 125)
ROD_DESK_GAP = 0.5;       // washer edge above the desk (min)
ROD_HW_CLEAR = 0.5;       // clearance cut round the inner washer + nut (plate fillets)
ROD_Y = 13;               // between the front ledge legs
ROD_Z = ROD_DESK_GAP + ROD_WASHER_D / 2 + 0.2;   // as low as the washers allow (under the ledge)
ROD_TIP_EXTRA = 2;        // nominal thread past each outer nut
ROD_TIP_OUT = ROD_WASHER_T + ROD_NUT_H + ROD_TIP_EXTRA;   // rod tip past the plate's outer face
ROD_LEN = UNIT_W + 2 * (END_GAP + FRAME_T + ROD_TIP_OUT);
// cut tolerance: min = nuts just full; max = tips at the fans' outer face plane
ROD_LEN_MIN = ROD_LEN - 2 * ROD_TIP_EXTRA;
ROD_LEN_MAX = ROD_LEN + 2 * (FAN_T - ROD_TIP_OUT);

// --- Checks / dummies ---
BOLT_CLEAR = 0.4;         // dummy bolt diameter = hole D - this
DUMMY_EXT = 1;            // bolt dummies reach this far past the mated parts
PETG_DENSITY = 1.27;      // g/cm3 (tip margin)

// Fan screw hole centres [y, z].
// Only the 2 lower holes are used (the fan's bottom stands on the desk; no upper mounts).
function fan_holes() = [for (s = [-1, 1]) [FAN_CY + s * FAN_HOLE_PITCH / 2, FAN_CZ - FAN_HOLE_PITCH / 2]];
function frame_xi(side) = side == "L" ? -END_GAP : UNIT_W + END_GAP;  // frame inner face
function frame_dir(side) = side == "L" ? -1 : 1;                      // outward along X
function frame_xf(side) = frame_xi(side) + frame_dir(side) * FRAME_T; // frame outer face

// --- Keepouts ---
REAR_KEEP_D  = 60;        // rear keepout depth behind body
REAR_KEEP_Z0 = 8;         // above bottom plane
KEEP_MARGIN  = 1;         // tunnel margin inside the ledges

// --- Bed limit ---
BED = 250;

// Bottom plane height at world y.
function bottom_z(y) = LIFT_FRONT + y * tan(TILT);
