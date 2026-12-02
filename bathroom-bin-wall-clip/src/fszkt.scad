

plateThickness = 0.45*4;
baseSize = [25,30,plateThickness];
baseToTrash = 4.5;
trashHolderSize = [25,12,plateThickness];

union(){
cube(baseSize);
translate([0,baseSize.y,0]) color("red") cube([baseSize.x,plateThickness,baseToTrash]);
translate([0,baseSize.y,baseToTrash]) cube(trashHolderSize);

}