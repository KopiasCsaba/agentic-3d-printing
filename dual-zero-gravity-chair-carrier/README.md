# Dual Zero-Gravity Chair Carrier

A bolt-together grip for carrying two folded zero-gravity chairs with one hand.

## Photos

<table>
  <tr>
    <td><a href="docs/assets/photos/custom/PXL_0.png"><img src="docs/assets/photos/custom/PXL_0.png" alt="Dual Zero-Gravity Chair Carrier, photo 1" width="240"></a></td>
    <td><a href="docs/assets/photos/custom/PXL_1.png"><img src="docs/assets/photos/custom/PXL_1.png" alt="Dual Zero-Gravity Chair Carrier, photo 2" width="240"></a></td>
    <td><a href="docs/assets/photos/custom/PXL_10.png"><img src="docs/assets/photos/custom/PXL_10.png" alt="Dual Zero-Gravity Chair Carrier, photo 3" width="240"></a></td>
  </tr>
  <tr>
    <td><a href="docs/assets/photos/custom/PXL_11.png"><img src="docs/assets/photos/custom/PXL_11.png" alt="Dual Zero-Gravity Chair Carrier, photo 4" width="240"></a></td>
    <td><a href="docs/assets/photos/custom/PXL_2.png"><img src="docs/assets/photos/custom/PXL_2.png" alt="Dual Zero-Gravity Chair Carrier, photo 5" width="240"></a></td>
    <td><a href="docs/assets/photos/exported/assembled.png"><img src="docs/assets/photos/exported/assembled.png" alt="Dual Zero-Gravity Chair Carrier, render, assembled" width="240"><br><strong>Assembled</strong></a></td>
  </tr>
  <tr>
    <td><a href="docs/assets/photos/exported/side.png"><img src="docs/assets/photos/exported/side.png" alt="Dual Zero-Gravity Chair Carrier, render, side" width="240"><br><strong>Side</strong></a></td>
    <td><a href="docs/assets/photos/exported/snap-yokes.png"><img src="docs/assets/photos/exported/snap-yokes.png" alt="Dual Zero-Gravity Chair Carrier, render, snap yokes" width="240"><br><strong>Snap yokes</strong></a></td>
  </tr>
</table>

Carrying everything to the beach was hard with both hands full of chairs. With this carrier I have a hand free for the umbrellas :)

It carries two folded "zero-gravity chairs" in one hand. Two identical snap-on yokes capture a tube from each chair. A rounded grip connects the yokes using two bolts and washers.

The model is customisable. The defaults fit 22.5 mm (`tube_diameter`) tubes spaced 44 mm (`tube_centres`) centre to centre. Use M8 (`thread_diameter`) bolts that are 40 mm (`bolt_length`) long with the default model.
Measure the actual tubes, check clearance around fabric and moving hardware, and print the snap and thread fit samples first. Print two yokes and one grip for the assembly.

I have not measured how much load the carrier holds. Keep the chairs restrained by their original folding hardware and test the complete assembly near the ground before carrying it.

Notes:
* I have set sparse infill density to 100% on the clamp parts as you can see on the photos.
* Just for fun i have added some texture to the middle part with [bumpmesh.com](https://bumpmesh.com), but recent orca slicer can do similar now i think as well.
* If i were printing it again, i'd print a less thick grip part, as this turned out to be a bit thick, its not as easy to hold due to that. So feel free to adjust.

The editable OpenSCAD source requires BOSL2. Use the download and installation link below before previewing or rendering the source. The exported STLs are ready to slice.

## Print files

[All STLs](stls/) · [All source files](src/)

- **Yoke** · [3D view](stls/yoke.stl) · [Download STL](stls/yoke.stl?raw=true) · [SCAD](src/carrier.scad)
- **Grip** · [3D view](stls/grip.stl) · [Download STL](stls/grip.stl?raw=true) · [SCAD](src/carrier.scad)
- **Snap fit coupon** · [3D view](stls/snap-fit-coupon.stl) · [Download STL](stls/snap-fit-coupon.stl?raw=true) · [SCAD](src/carrier.scad)
- **Thread fit coupon** · [3D view](stls/thread-fit-coupon.stl) · [Download STL](stls/thread-fit-coupon.stl?raw=true) · [SCAD](src/thread-fit.scad)

## References

- [Printables](<https://www.printables.com/model/1941056-dual-zero-gravity-chair-carrier>)
- [BOSL2 download and installation](<https://github.com/BelfrySCAD/BOSL2#installation>)

<!-- model-navigation:start -->

[← Previous](../drying-rack-weight/README.md) · [Next →](../foot-operated-door-pull/README.md)

<!-- model-navigation:end -->
