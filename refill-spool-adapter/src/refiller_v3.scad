include <BOSL2/std.scad>
include <BOSL2/threading.scad>

// =====================================================================
// Refiller v3 - v2 plus a perforated barrel. NOT liquid tight.
//
// Inherited from v2:
//   1. Nut wall 3 mm instead of 5.5 mm, with finger scallops.
//   2. Thin seating flange + radial gussets instead of a solid lip.
//   3. Filleted junctions so thinner walls carry the same load.
//
// New in v3 - the barrel wall stays at 3 perimeters (that is the floor),
// so the only way to spare material there is to remove wall entirely:
//   4. Staggered rows of large round windows. Round because a circle is
//      its own fillet - no corner to start a crack - and because a circle
//      is the most area per mm of perimeter, which is what costs print
//      time. Staggering leaves diagonal ribs, so torque still has a
//      continuous helical load path to the flange.
//   5. Solid collars kept at both ends of the barrel: under the thread
//      (where the nut applies torque) and above the gussets (where the
//      flange applies bending). Perforating those is what would actually
//      make it fail. The holes only sit in the middle, which carries the
//      least load.
//   6. Few large holes rather than many small ones: same material saved,
//      far fewer perimeter loops and retractions per layer.
// =====================================================================

// --- Pipe settings ---
pipe_outer_diameter = 59;        // Absolute outer diameter of pipe and thread (mm)
pipe_wall_thickness = 0.45*3;    // Wall thickness growing inwards (mm)
lip_height = 5;                  // Envelope height of the lip region (mm)
pipe_total_length = 75+lip_height;  // Total length of the pipe (mm)
thread_length = 20;              // Length of the male threaded section (mm)
                                 // Only nut_height of this ever carries load;
                                 // 16 is enough if you want another ~2.3 cm3.

// --- Thread settings ---
thread_pitch = 3;                // Thread pitch (mm per rotation)
clearance = 0.2;                 // Printer tolerance slop (mm)
thread_depth = 0.6495 * thread_pitch;  // ISO metric thread height for threaded_rod() (mm)
thread_backing = 0.45*2;         // Solid wall left behind the thread roots (mm)
thread_taper_length = 6;         // Conical bore transition under the thread (mm)

// --- Lip settings ---
lip_outer_diameter = 67;         // Outer diameter of the bottom lip (mm)
flange_thickness = 0.45*5;       // Thickness of the flat seating flange (mm)
gusset_count = 10;               // Number of radial stiffening gussets
gusset_thickness = 0.45*3;       // Width of one gusset (mm)
gusset_height = 9;               // How far the gussets climb the barrel (mm)
root_fillet = 1.5;               // Continuous fillet at flange/barrel junction (mm)

// --- Barrel perforation settings ---
perforate = true;                // Set false for a solid (v2) barrel
perf_hole_diameter = 14;         // Window diameter (mm)
perf_rib_width = 6;              // Minimum material left between windows (mm)
perf_collar_top = 4;             // Solid band kept under the thread (mm)
perf_collar_bottom = 3;          // Solid band kept above the gussets (mm)

// --- Nut settings ---
nut_wall = 3.0;                  // Material behind the internal thread roots (mm)
nut_outer_diameter = pipe_outer_diameter + (2 * nut_wall);  // (mm)
nut_height = 10;                 // Height of the nut (mm)
grip_count = 10;                 // Number of finger scallops around the nut
grip_diameter = 9;               // Diameter of the scallop cutter (mm)
grip_depth = 1.2;                // How deep the scallops bite (mm)

// --- Edges ---
chamfer_size = 0.8;              // External chamfer on assembly edges (mm)

// --- Rendering ---
$fn = 200;                       // Resolution for smooth cylinders
$slop = clearance;               // BOSL2 printer-fit allowance for internal threads


// --- Execution ---

part = "layout"; // [layout,barrel,nut]
layout_offset = 40;

if (part == "barrel")
    translate([0, 0, pipe_total_length - thread_length]) threaded_pipe();
else if (part == "nut")
    translate([0, 0, nut_height / 2]) threaded_nut_custom();
else if (part == "layout") {
    translate([-layout_offset, 0, 0]) threaded_pipe();
    translate([layout_offset, 0, 0]) threaded_nut_custom();
}


// --- Modules ---

module threaded_pipe() {
    unthreaded_length = pipe_total_length - thread_length;

    pipe_r   = pipe_outer_diameter / 2;
    lip_r    = lip_outer_diameter / 2;
    gusset_w = lip_r - pipe_r;          // Radial reach of a gusset (mm)

    pipe_bore_d   = pipe_outer_diameter - (2 * pipe_wall_thickness);
    // Bore is narrowed under the thread so every thread root keeps
    // `thread_backing` of solid material behind it.
    thread_bore_d = pipe_outer_diameter - (2 * (thread_depth + thread_backing));

    flange_bottom = -unthreaded_length;
    flange_top    = flange_bottom + flange_thickness;

    difference() {
        union() {
            // Male thread positioned at Z = 0 to thread_length,
            // bevelled on top so the first thread cannot peel off.
            up(thread_length / 2)
                threaded_rod(
                    d=pipe_outer_diameter,
                    l=thread_length,
                    pitch=thread_pitch,
                    bevel2=true
                );

            // Smooth pipe section below the thread (Z = 0 to -unthreaded_length)
            down(unthreaded_length / 2)
                cyl(
                    d=pipe_outer_diameter,
                    l=unthreaded_length
                );

            // Thin flat seating flange, chamfered on the outside bottom edge
            up(flange_bottom + flange_thickness / 2)
                cyl(
                    d=lip_outer_diameter,
                    l=flange_thickness,
                    chamfer1=chamfer_size
                );

            // Continuous fillet ring: kills the sharp internal corner where
            // the flange meets the barrel, for ~0.1 cm3 of plastic.
            up(flange_top)
                rotate_extrude()
                    translate([pipe_r, 0])
                        difference() {
                            square([root_fillet, root_fillet]);
                            translate([root_fillet, root_fillet])
                                circle(r=root_fillet);
                        }

            // Radial gussets: elliptical concave fillets that turn the flange
            // and the barrel into one stiff cone without filling it in.
            up(flange_top)
                intersection() {
                    rotate_extrude()
                        translate([pipe_r, 0])
                            difference() {
                                square([gusset_w, gusset_height]);
                                translate([gusset_w, gusset_height])
                                    scale([gusset_w / gusset_height, 1])
                                        circle(r=gusset_height);
                            }

                    zrot_copies(n=gusset_count)
                        translate([0, -gusset_thickness / 2, 0])
                            cube([lip_r, gusset_thickness, gusset_height]);
                }
        }

        // Stepped inner void: narrow through the thread, conical transition,
        // then full bore down through the pipe and flange.
        union() {
            // Threaded section (Z = -taper .. thread_length + 1), with a
            // chamfered lead-in at the mouth.
            up(-thread_taper_length)
                cyl(
                    d=thread_bore_d,
                    l=thread_length + thread_taper_length + 1,
                    anchor=BOTTOM,
                    chamfer2=chamfer_size
                );

            // Conical transition, avoids a sharp internal step
            down(thread_taper_length)
                cyl(
                    d1=pipe_bore_d,
                    d2=thread_bore_d,
                    l=thread_taper_length,
                    anchor=BOTTOM
                );

            // Plain pipe + flange section
            down(thread_taper_length)
                cyl(
                    d=pipe_bore_d,
                    l=unthreaded_length - thread_taper_length + 1,
                    anchor=TOP,
                    chamfer2=chamfer_size
                );

            // Barrel windows, between the two solid collars
            if (perforate)
                barrel_windows(
                    zone_bottom = flange_top + gusset_height + perf_collar_bottom,
                    zone_top    = -thread_taper_length - perf_collar_top
                );
        }
    }
}


// Staggered rows of radial windows through the barrel wall.
// Counts are derived from the hole size and the minimum rib width, so
// changing either keeps the ribs at least perf_rib_width wide.
module barrel_windows(zone_bottom, zone_top) {
    pitch     = perf_hole_diameter + perf_rib_width;
    cols      = max(3, floor(PI * pipe_outer_diameter / pitch));
    col_step  = 360 / cols;
    row_step  = pitch * sin(60);          // Triangular packing
    span      = (zone_top - zone_bottom) - perf_hole_diameter;
    rows      = max(1, floor(span / row_step) + 1);
    // Centre the rows in the available band
    z_first   = zone_bottom + (perf_hole_diameter / 2)
                + ((span - ((rows - 1) * row_step)) / 2);

    if (span > 0)
        for (r = [0 : rows - 1])
            for (c = [0 : cols - 1])
                zrot(c * col_step + (r % 2) * (col_step / 2))
                    up(z_first + (r * row_step))
                        yrot(90)
                            cyl(
                                d=perf_hole_diameter,
                                l=(pipe_outer_diameter / 2) + 1,
                                anchor=BOTTOM
                            );
    else
        assert(false, "Perforation band too short for perf_hole_diameter");
}


module threaded_nut_custom() {
    grip_r = (nut_outer_diameter / 2) + (grip_diameter / 2) - grip_depth;

    difference() {
        // Outer body of the nut, chamfered top and bottom
        cyl(
            d=nut_outer_diameter,
            l=nut_height,
            chamfer=chamfer_size
        );

        // Subtract internal thread ($slop applies the fit clearance)
        threaded_rod(
            d=pipe_outer_diameter,
            l=nut_height + 2,
            pitch=thread_pitch,
            internal=true
        );

        // Finger scallops: remove material and add grip at the same time
        zrot_copies(n=grip_count)
            right(grip_r)
                cyl(d=grip_diameter, l=nut_height + 2);
    }
}
