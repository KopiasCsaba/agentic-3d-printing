# Model export tooling

Run these commands from the repository root with Docker available.

```sh
make export
```

The first run builds the tooling image. Later runs reuse it and refresh stale STL exports and photos. The photo exporter uses OpenSCAD's full geometry render for each camera angle. To export a single model, pass its folder name to `tooling/run.sh`. Pass `--force` to rebuild its outputs.

The exporter defaults to one OpenSCAD job per logical CPU available to the process. Use `tooling/run.sh --jobs N` for a lower job count. Existing STLs and rendered images are checked against the modification times of their SCAD sources and dependencies, including when local build state is missing. The exporter records build settings for subsequent runs and saves STL state before starting photo renders. It warns about files in `stls/` and `docs/assets/photos/exported/` whose targets were removed or renamed.

Each model keeps its OpenSCAD files and their input assets in `src/`. Shared OpenSCAD libraries are in [`tooling/src/libraries/`](src/libraries/README.md).

```sh
tooling/run.sh --help
make check
```

Each model's `metadata.yml` defines its description, printable targets, and a list of render angles. Each angle specifies a unique `name` for the PNG filename and gallery caption, a model-relative SCAD `source`, and three `camera` rotations in degrees. Use optional `defines` to override SCAD variables for that render. A model can list any number of angles starting at one.

Refreshing documentation updates `photos.generated` and `photos.custom` with model-relative paths. Set `thumbnail` to a photo path to choose its image in the main gallery. When custom photos exist, an empty thumbnail or one pointing to an exported photo switches to the first custom photo alphabetically by filename. With only exports, an empty thumbnail selects the first available export. If the selected file is missing, the generator warns and shows the first available export in the gallery.

Exporting creates `docs/assets/photos/custom/` for each model, even when it is empty. Place your own JPG, PNG, GIF, WebP, or AVIF photos there. Existing photos under `docs/assets/custom/` are also included. Run `make docs` to refresh the model's photo list and gallery from existing files. Generated photos live in `docs/assets/photos/exported/`.

For a local build with OpenSCAD and Mike Farah's `yq` on your PATH, use `tooling/run.sh --native`. The first run creates a local Python virtual environment.
