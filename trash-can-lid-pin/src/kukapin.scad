// Set the path to your SVG file
svg_file = "drawing.svg";

// Adjust these values based on your SVG's bounding box
// For example, if the SVG's center is at (100, 50), use:
offset = [30.248/2.12,106.117/2];



    rotate_extrude(angle = 360)    // Spin the 2D shape to form a 3D object
        translate([0,0])
            import(file = svg_file);
