// Parameters
wallThick     = 2;
cutterMinimum = 1;    // Aiming for double line thickness for strength
baseHeight    = 1.5;
height        = 12;
flangeWidth   = 4;
stampDepth    = 2;
lineDepth     = 1.5;
fileName      = "szivbemarkolo.dxf";
part          = "assembly"; // [assembly,cutter,stamp]
$fn = $preview ? 32 : 64;
$fs = $preview ? 1:0.4;
$fa = $preview ? 0.1:1;


// Main call
if (part == "cutter")
  cookiecutter();
else if (part == "stamp")
  stamp();
else {
  cookiecutter();
  translate([-50,-50,0]) stamp();
}
/**
CC
This becomes the blade of the cutter
Supports
This is where you draw things to hold floating sections of the blade (the hole in the 0)
Lines 
This defines areas to remove the flange from (the hole in the 0)
Stamp
This defines the excavator stamp detail.
*/

// Module for the stamp detail
module stamp() {
  union() {
    difference() {
      union() {
       baseShape(baseHeight);
        translate([0,0,baseHeight])
          linear_extrude(height = stampDepth * 1.1) {
            import(file = fileName, layer = "Stamp");
          }
      }
      translate([0,0,-1]) {
        minkowski() { 
          outline();
          cylinder(r = 0.8, h = (stampDepth + baseHeight) * 2);
        }
      }
    }
  }
}

// Module for the cookie cutter body
module cookiecutter() {
  difference() { // Cut holes in the flange
    union() { // Add the supports and lines
      difference() { // Cut out the inside of the cutter
        minkowski() { 
          outline(cutterMinimum / 2);
          cylinder(r1 = wallThick / 3, r2 = cutterMinimum / 2, h = height);
        }
        baseShape(height + baseHeight * 2);
      }
      flange();
      supports(baseHeight);
      lines(height - lineDepth);
    }
    holes(baseHeight);  // Pass a value (here: baseHeight) to holes() – adjust as needed
  }
}

// Module for the flange
module flange() {
  difference() {
    minkowski() {
      baseShape(baseHeight / 2);
      cylinder(r = flangeWidth, h = baseHeight / 2);
    }
    translate([0,0,-baseHeight/2])
      baseShape(baseHeight * 2);
  }
}

// Module for supports (using the "Supports" layer)
module supports(H) {
  linear_extrude(height = H) {
    import(file = fileName, layer = "Supports");
  }
}

// Module for holes (using the "Holes" layer)
module holes(H) {
  translate([0,0,-H])
    linear_extrude(height = H * 3) {
      import(file = fileName, layer = "Holes");
    }
}

// Module for the base shape (using the "CC" layer)
module baseShape(H) {
  linear_extrude(height = H) {
    import(file = fileName, layer = "CC");
  }
}

// Module for lines (using the "Lines" layer)
module lines(H) {
  linear_extrude(height = H) {
    import(file = fileName, layer = "Lines");
  }
}

// Module for creating an outline; default thickness is 0 if not specified
module outline(thickness = 0) {
  difference() {
    minkowski() {
      baseShape(baseHeight / 3);
      cylinder(r = thickness, h = baseHeight / 3);
    }
    translate([0,0,-baseHeight/2])
      baseShape(baseHeight * 2);
  }
}
