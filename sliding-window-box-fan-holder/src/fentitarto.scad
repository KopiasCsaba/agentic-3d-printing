$fn = 200;

// --- Cavity (the held object) ---
cavity_w = 48.6;   // X
cavity_h = 30;     // Y (open on the +Y side)
cavity_d = 20;     // Z (open on the bottom)

// --- Walls ---
wall                     = 0.45 * 3;  // default wall thickness (back, top, left side)
slot_side_wall_thickness = wall*3;      // outer side wall, beyond the slot

// --- Slot on the right side ---
slot_inner_wall = 2;     // wall between cavity and slot
slot_w          = 3;   // slot width (X)
slot_len        = 16;    // slot length (Y), from the closed end

// --- Orientation ---
mirror_x = true;
mirror_y = false;

// --- Derived ---
total_w = wall + cavity_w + slot_inner_wall + slot_w + slot_side_wall_thickness;
total_h = cavity_h + wall;
total_d = cavity_d + wall;
slot_x  = wall + cavity_w + slot_inner_wall;

module holder() {
    difference() {
        cube([total_w, total_h, total_d]);
        translate([wall, wall, 0]) cube([cavity_w, cavity_h, cavity_d]);
        translate([slot_x, 0, 0])       cube([slot_w, slot_len, total_d]);
    }
}

module corner_support() {
    mirror([mirror_x ? 1 : 0, 0, 0])
    mirror([0, mirror_y ? 1 : 0, 0])
        holder();
}

corner_support();
