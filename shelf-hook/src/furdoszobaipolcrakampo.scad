// ===================================================================
// Fürdőszobai Polcra Kampó (Bathroom Shelf Hook)
// Parametric OpenSCAD Model using BOSL2 library
// Optimized for PETG 3D printing with full 3D edge rounding
// ===================================================================

include <BOSL2/std.scad>

$fn = 120;

// --- Primary Dimensions (User Requirements) ---
clip_inner_depth  = 17.7; // Inner depth of top shelf clip (mm)
clip_height       = 28.0; // Inner height of top shelf clip (mm)
hook_inner_length = 10.0; // Inner length/depth of bottom hook (mm)
hook_lip_height   = 10.0; // Height of front retention lip of bottom hook (mm)

// --- Structural Parameters ---
wall_thickness    = 3.0;  // Solid wall thickness for PETG structural strength (mm)
hook_width        = 20.0; // Total extrusion width of the hook (mm)

// --- Ergonomics & Stress Relief (BOSL2 Rounding) ---
fillet_radius     = 2.0;  // Radius for corner bends & internal stress reduction (mm)
edge_radius       = 0.8;  // Radius for 3D edge rounding across all surfaces (mm)

// --- Configuration ---
// hook_facing = 1  : Outward facing (S-hook design, extends away from shelf)
// hook_facing = -1 : Inward facing (Under-shelf design, extends under shelf)
hook_facing       = 1;

// ===================================================================
// Main Hook Module
// ===================================================================

module furdoszobai_polcra_kampo(
    depth1  = clip_inner_depth,
    height1 = clip_height,
    length2 = hook_inner_length,
    height2 = hook_lip_height,
    wall    = wall_thickness,
    width   = hook_width,
    fillet  = fillet_radius,
    edge    = edge_radius,
    facing  = hook_facing
) {
    // Net wall thickness accounting for 3D edge rounding expansion
    w_net = (edge > 0) ? (wall - 2 * edge) : wall;
    w_net_safe = (w_net > 0.5) ? w_net : 0.5;

    // Centerline coordinates for path
    x_front_leg    = -w_net_safe/2;
    z_top_roof     = height1 + w_net_safe/2;
    x_spine        = depth1 + w_net_safe/2;
    z_bottom_floor = -w_net_safe/2;

    x_lip     = (facing == 1) ? (x_spine + length2 + w_net_safe) : (x_spine - length2 - w_net_safe);
    z_lip_top = height2;

    // 2D Centerline Path
    path = [
        [x_front_leg, 0],
        [x_front_leg, z_top_roof],
        [x_spine, z_top_roof],
        [x_spine, z_bottom_floor],
        [x_lip, z_bottom_floor],
        [x_lip, z_lip_top]
    ];

    r_blend = fillet + w_net_safe/2;
    radii = [0, r_blend, r_blend, r_blend, r_blend, 0];
    rounded_path = round_corners(path, radius = radii);

    if (edge > 0) {
        minkowski() {
            linear_extrude(height = width - 2 * edge, center = true)
                stroke(rounded_path, width = w_net_safe, endcaps = "round");
            sphere(r = edge);
        }
    } else {
        linear_extrude(height = width, center = true)
            stroke(rounded_path, width = w_net_safe, endcaps = "round");
    }
}

// Render main model
furdoszobai_polcra_kampo();
