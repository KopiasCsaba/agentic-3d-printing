# Pulltruder Filament Guides

Four threaded input and output guides for routing filament through a pulltruder setup.

## Photos

<table>
  <tr>
    <td><a href="docs/assets/photos/exported/four-guide-layout.png"><img src="docs/assets/photos/exported/four-guide-layout.png" alt="Pulltruder Filament Guides, render, four guide layout" width="240"><br><strong>Four guide layout</strong></a></td>
    <td><a href="docs/assets/photos/exported/bore-openings.png"><img src="docs/assets/photos/exported/bore-openings.png" alt="Pulltruder Filament Guides, render, bore openings" width="240"><br><strong>Bore openings</strong></a></td>
    <td><a href="docs/assets/photos/exported/threads-and-heads.png"><img src="docs/assets/photos/exported/threads-and-heads.png" alt="Pulltruder Filament Guides, render, threads and heads" width="240"><br><strong>Threads and heads</strong></a></td>
  </tr>
</table>

I made these to make threading the filament into the pulltruder easier.

Four guide tubes for the input and output positions of a pulltruder.
Both pairs are customisable. The hex-head pair has a 2.2 mm (`inner_d`)
bore. The standard pair has a 1.85 mm (`inner_d`) bore. Both pairs use
the same external metric thread, with different lengths and end geometry
for the two positions.

Choose the pair that fits your hardware. Each variant has its own STL and
OpenSCAD source so you can adjust `tube_len` and `inner_d` for your setup.

The editable OpenSCAD source requires BOSL2. Use the download and installation link below before previewing or rendering the source. The exported STLs are ready to slice.

## Print files

[All STLs](stls/) · [All source files](src/)

- **Pulltruder input** · [3D view](stls/pulltruder-input.stl) · [Download STL](stls/pulltruder-input.stl?raw=true) · [SCAD](src/pulltruder_input.scad)
- **Pulltruder output** · [3D view](stls/pulltruder-output.stl) · [Download STL](stls/pulltruder-output.stl?raw=true) · [SCAD](src/pulltruder_output.scad)
- **Standard input** · [3D view](stls/standard-input.stl) · [Download STL](stls/standard-input.stl?raw=true) · [SCAD](src/input.scad)
- **Standard output** · [3D view](stls/standard-output.stl) · [Download STL](stls/standard-output.stl?raw=true) · [SCAD](src/output.scad)

## References

- [Printables](<https://www.printables.com/model/1941063-pulltruder-filament-guides>)
- [BOSL2 download and installation](<https://github.com/BelfrySCAD/BOSL2#installation>)

<!-- model-navigation:start -->

[← Previous](../poop-gate/README.md) · [Next →](../pulltruder-nema17-motor-holder/README.md)

<!-- model-navigation:end -->
