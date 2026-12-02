// ============================================================
// NEMA 17 Vertical Motor Holder  –  v3
// Motor shaft points vertically (perpendicular to base plate)
// Base plate is bolted to a horizontal surface
// ------------------------------------------------------------
// Changes from v2:
//   - Uses BOSL2 library
//   - corner_r: rounded outer corners on sleeve and base plate
//     (sleeve: all vertical edges + top rim; base: vertical corners only)
// ============================================================

include <BOSL2/std.scad>

$fn = 48;

// ── NEMA 17 body ────────────────────────────────────────────
motor_sz      = 42;      // 42 × 42 mm square cross-section

// ── Sleeve ─────────────────────────────────────────────────
clearance     = 0.4;     // Clearance each side around motor body
wall          = 5;       // Wall thickness (mm)
inner_sz      = motor_sz + clearance;     // 42.4 mm
outer_sz      = inner_sz + 2 * wall;      // 52.4 mm
sleeve_h      = 38;      // Height as specified

// ── Connector cutout (through front / Y=0 wall) ─────────────
conn_w        = 17;      // Width as specified
conn_z_off    = 0;       // Starts at the very bottom of the sleeve

// ── Base plate ──────────────────────────────────────────────
base_h        = 5;       // Base thickness
base_ext      = 12;      // Overhang beyond sleeve walls (back/left/right only)
mount_d       = 4.5;     // M4 clearance holes

// ── Corner rounding ─────────────────────────────────────────
// Radius applied to outer corners.
// Sleeve gets vertical edges + top rim rounded (bottom seam stays sharp).
// Base plate gets only vertical corner edges rounded (top/bottom faces flat).
corner_r      = 3;       // mm

// ── Mounting hole spacing ────────────────────────────────────
// Distance between adjacent mounting holes along an edge (mm).
// Holes are centred on the sleeve width; this controls how far apart they sit.
// Set to 0 for a single centred hole per edge.
mount_spacing = 13;      // mm between adjacent holes

// Derived hole positions along each edge (centred on sleeve width)
hole_xs = [outer_sz * 0.5 - mount_spacing,
           outer_sz * 0.5,
           outer_sz * 0.5 + mount_spacing];

// ============================================================
// Model
// ============================================================

difference() {

    // ── Solid geometry ──────────────────────────────────────
    union() {
        // Base plate: flush on front (Y=0), overhangs on back/left/right
        // edges="Z" → only the 4 vertical corner edges are rounded;
        // top and bottom stay flat (functional mating surfaces).
        translate([-base_ext, 0, 0])
            cuboid([outer_sz + 2 * base_ext, outer_sz + base_ext, base_h],
                   anchor=BOTTOM+FRONT+LEFT,
                   rounding=corner_r, edges="Z");

        // Sleeve (sits on top of base plate)
        // except=BOT → bottom seam stays crisp; all other edges rounded
        // (4 vertical columns + 4 top rim edges).
        translate([0, 0, base_h])
            cuboid([outer_sz, outer_sz, sleeve_h],
                   anchor=BOTTOM+FRONT+LEFT,
                   rounding=corner_r, except=BOT);
    }

    // ── Inner cavity (motor pocket) ─────────────────────────
    // Opens from the top; does NOT cut into base plate
    translate([wall, wall, base_h - 0.1])
        cube([inner_sz, inner_sz, sleeve_h + 1]);

    // ── Connector cutout (front wall, Y = 0) ────────────────
    // Horizontal slot, centred in X, starting at sleeve bottom
    translate([(outer_sz - conn_w) / 2, -1, base_h + conn_z_off])
        cube([conn_w, wall + 2, sleeve_h - 10]);

    // ── Base mounting holes (M4) — 3 per side edge ──────────
    // Front edge (connector side) intentionally omitted.
    for (a = hole_xs) {

        // Back edge   (Y overhang, positive side)
        translate([a,    outer_sz + base_ext / 2, base_h / 2])
            cylinder(d = mount_d, h = base_h + 2, center = true);

        // Left edge   (X overhang, negative side)
        translate([-base_ext / 2,            a,   base_h / 2])
            cylinder(d = mount_d, h = base_h + 2, center = true);

        // Right edge  (X overhang, positive side)
        translate([outer_sz + base_ext / 2,  a,   base_h / 2])
            cylinder(d = mount_d, h = base_h + 2, center = true);
    }
}
