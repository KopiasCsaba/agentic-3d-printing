# ATEM SDI Extreme ISO Cooling Stand

A tilted desktop stand with end-mounted fans and a lengthwise airflow tunnel.

## Photos

<table>
  <tr>
    <td><a href="docs/assets/photos/exported/assembled.png"><img src="docs/assets/photos/exported/assembled.png" alt="ATEM SDI Extreme ISO Cooling Stand, render, assembled" width="240"><br><strong>Assembled</strong></a></td>
    <td><a href="docs/assets/photos/exported/airflow-channel.png"><img src="docs/assets/photos/exported/airflow-channel.png" alt="ATEM SDI Extreme ISO Cooling Stand, render, airflow channel" width="240"><br><strong>Airflow channel</strong></a></td>
    <td><a href="docs/assets/photos/exported/top.png"><img src="docs/assets/photos/exported/top.png" alt="ATEM SDI Extreme ISO Cooling Stand, render, top" width="240"><br><strong>Top</strong></a></td>
  </tr>
</table>

I made this for my church. The ATEM sits in a partly enclosed space, and I wanted to be sure it gets enough airflow so it does not overheat.

By default, the two mirrored supports hold a Blackmagic ATEM SDI Extreme ISO 20 mm (`LIFT_FRONT`) above the desk at the front and 40 mm (`LIFT_BACK`) at the rear. A 120 mm (`FAN`) fan at each short end directs air through the open channel under the switcher. The model is customisable in OpenSCAD.

Print one left and one right support on their flat outer faces.

An optional M8 (`ROD_D`) threaded rod, 408 mm (`ROD_LEN`) long, keeps the two supports separated. Use four nuts and four washers. Fit the rod and both fans before setting the switcher on the ledges. The fan bases also keep the assembled stand from tipping.

The previews show reference geometry for the switcher, fans, and hardware. Measure the real equipment before using the stand. I have not tested the cooling performance or the printed fit yet.

## Print files

[All STLs](stls/) · [All source files](src/)

- **Left side stand** · [3D view](stls/left-side-stand.stl) · [Download STL](stls/left-side-stand.stl?raw=true) · [SCAD](src/assembly.scad)
- **Right side stand** · [3D view](stls/right-side-stand.stl) · [Download STL](stls/right-side-stand.stl?raw=true) · [SCAD](src/assembly.scad)

## References

- [Printables](<https://www.printables.com/model/1941054-atem-sdi-extreme-iso-cooling-stand>)

<!-- model-navigation:start -->

[Next →](../bathroom-bin-wall-clip/README.md)

<!-- model-navigation:end -->
