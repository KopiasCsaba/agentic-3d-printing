#!/usr/bin/env python3
"""Export printable meshes, render model views, and refresh model documentation."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
import fcntl
import hashlib
import html
import json
import math
import os
from pathlib import Path
import re
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory
from urllib.parse import quote, urlsplit


ROOT = Path(__file__).resolve().parents[1]
PHOTOS = Path("docs/assets/photos")
CUSTOM_PHOTOS = PHOTOS / "custom"
EXPORTED_PHOTOS = PHOTOS / "exported"
RENDER_SIZE = "1200,900"
RENDER_SCHEME = "Tomorrow"
BUILD_FORMAT = 1
SLUG = re.compile(r"[a-z0-9]+(?:-[a-z0-9]+)*")
VARIABLE = re.compile(r"[A-Za-z_$][A-Za-z0-9_$]*")
RENDER_ERROR = re.compile(
    r"^ERROR:|^WARNING:.*(?:can't open (?:include|import|library)|cannot open (?:include|import|library))",
    re.IGNORECASE | re.MULTILINE,
)
EMPTY = re.compile(r"(?:empty (?:tree|object)|(?:object|top level).*empty)", re.IGNORECASE)
NAV_START = "<!-- model-navigation:start -->"
NAV_END = "<!-- model-navigation:end -->"


@dataclass(frozen=True)
class Model:
    directory: Path
    data: dict
    previous_build: dict


@dataclass(frozen=True)
class Job:
    model: Model
    settings: dict
    output: Path
    angle: tuple | None = None


def required_text(value, label):
    if not isinstance(value, str) or not value.strip():
        raise ValueError(f"{label} must be a nonempty string")
    return value.strip()


def as_list(value, label, *, allow_empty=False):
    if not isinstance(value, list) or (not value and not allow_empty):
        raise ValueError(f"{label} must be a {'list' if allow_empty else 'nonempty list'}")
    return value


def slugify(value):
    return re.sub(r"[^a-z0-9]+", "-", value.lower()).strip("-")


def project_file(directory, value, label):
    path = Path(required_text(value, label))
    if path.is_absolute() or ".." in path.parts or not (directory / path).resolve().is_relative_to(directory):
        raise ValueError(f"{label} must stay within the model folder")
    if not (directory / path).is_file():
        raise ValueError(f"{label} does not exist: {path}")
    return path.as_posix()


def setting_value(value):
    if value is None:
        return "undef"
    if isinstance(value, list):
        return "[" + ", ".join(setting_value(item) for item in value) + "]"
    return json.dumps(value, ensure_ascii=False, allow_nan=False)


def validate_scalar(value):
    if isinstance(value, list):
        return all(validate_scalar(item) for item in value)
    if isinstance(value, float):
        return math.isfinite(value)
    return value is None or isinstance(value, (str, bool, int))


def settings(directory, raw, label):
    if not isinstance(raw, dict):
        raise ValueError(f"{label} must be a mapping")
    source = project_file(directory, raw.get("source"), f"{label}.source")
    if Path(source).suffix.lower() != ".scad":
        raise ValueError(f"{label}.source must be an OpenSCAD file")
    defines = raw.get("defines", {})
    if not isinstance(defines, dict) or not all(
        isinstance(key, str) and VARIABLE.fullmatch(key) and validate_scalar(value)
        for key, value in defines.items()
    ):
        raise ValueError(f"{label}.defines must map variable names to SCAD values")
    return {**raw, "source": source, "defines": defines}


def normalize(directory, raw):
    if not isinstance(raw, dict):
        raise ValueError("metadata must be a mapping")
    data = dict(raw)
    for key in ("name", "summary", "description"):
        data[key] = required_text(raw.get(key), key)
    if len(data["summary"]) > 120 or len(data["summary"].splitlines()) != 1:
        raise ValueError("summary must be one line of at most 120 characters")
    data["tags"] = [required_text(tag, "tag") for tag in as_list(raw.get("tags"), "tags")]
    thumbnail = raw.get("thumbnail")
    if thumbnail is not None and not isinstance(thumbnail, str):
        raise ValueError("thumbnail must be a model-relative path or empty")
    data["thumbnail"] = (thumbnail or "").strip() or None
    if raw.get("photos") is not None and not isinstance(raw["photos"], dict):
        raise ValueError("photos must be a mapping")

    data["angles"] = []
    angle_names = set()
    for index, angle in enumerate(as_list(raw.get("angles"), "angles"), 1):
        angle = settings(directory, angle, f"angles[{index}]")
        name = required_text(angle.get("name"), "angle.name")
        slug = slugify(name)
        if not slug or slug in angle_names:
            raise ValueError(f"duplicate or unusable angle name: {name}")
        camera = angle.get("camera")
        if not isinstance(camera, list) or len(camera) != 3 or not all(
            type(axis) in (float, int) and math.isfinite(axis) for axis in camera
        ):
            raise ValueError(f"{name} must have three numeric camera rotations")
        angle_names.add(slug)
        data["angles"].append({**angle, "name": name, "camera": camera})

    data["targets"] = []
    target_names = set()
    for target in as_list(raw.get("targets"), "targets"):
        target = settings(directory, target, "target")
        name = required_text(target.get("name"), "target.name")
        if not SLUG.fullmatch(name) or name in target_names:
            raise ValueError(f"duplicate or invalid target slug: {name}")
        target_names.add(name)
        data["targets"].append({**target, "name": name})

    data["dependencies"] = [
        project_file(directory, path, "dependency")
        for path in as_list(raw.get("dependencies", []), "dependencies", allow_empty=True)
    ]
    for reference in as_list(raw.get("references", []), "references", allow_empty=True):
        if not isinstance(reference, dict):
            raise ValueError("each reference requires a label and a URL")
        required_text(reference.get("label"), "reference.label")
        uri = urlsplit(required_text(reference.get("url"), "reference.url"))
        if uri.scheme not in ("http", "https") or not uri.netloc:
            raise ValueError("reference.url must be an HTTP(S) URL")
    return data


def read_yaml(path):
    result = subprocess.run(
        ["yq", "-o=json", ".", path.name], cwd=path.parent, text=True, capture_output=True,
    )
    if result.returncode:
        raise ValueError(result.stderr.strip())
    return json.loads(result.stdout)


def read_model(path, work=None):
    directory = path.parent
    try:
        data = normalize(directory, read_yaml(path))
    except ValueError as error:
        raise ValueError(f"{directory.name}/metadata.yml: {error}") from error
    build = {}
    if work is not None:
        cache = work / "build-state" / f"{directory.name}.yml"
        if cache.is_file():
            try:
                build = read_yaml(cache)
            except ValueError:
                pass
    return Model(directory, data, build if isinstance(build, dict) else {})


def jobs_for(model):
    meshes = [
        Job(model, target, Path("stls") / f"{target['name']}.stl")
        for target in model.data["targets"]
    ]
    renders = [
        Job(model, angle, EXPORTED_PHOTOS / f"{slugify(angle['name'])}.png",
            tuple(angle["camera"]))
        for angle in model.data["angles"]
    ]
    return meshes, renders


def path_inside(directory, relative):
    path = directory / relative
    if not path.resolve().is_relative_to(directory):
        raise ValueError(f"path escapes the model folder: {relative}")
    return path


def artifact_ok(path):
    try:
        with path.open("rb") as stream:
            if path.suffix == ".stl":
                header = stream.read(84)
                if len(header) != 84:
                    return False
                facets = struct.unpack_from("<I", header, 80)[0]
                return facets > 0 and path.stat().st_size == 84 + 50 * facets
            signature = stream.read(24)
            if len(signature) != 24 or signature[:16] != b"\x89PNG\r\n\x1a\n\0\0\0\rIHDR":
                return False
            width, height = struct.unpack_from(">II", signature, 16)
            stream.seek(-12, os.SEEK_END)
            return width > 0 and height > 0 and stream.read(12) == b"\0\0\0\0IEND\xaeB`\x82"
    except OSError:
        return False


def fingerprint(job, runtime):
    options = {
        "format": BUILD_FORMAT,
        "runtime": runtime,
        "source": job.settings["source"],
        "defines": job.settings["defines"],
        "dependencies": job.model.data["dependencies"],
        "angle": job.angle,
    }
    if job.angle is not None:
        options.update(render="full", size=RENDER_SIZE, color=RENDER_SCHEME)
    return hashlib.sha256(json.dumps(options, sort_keys=True).encode()).hexdigest()


def dependencies_current(path, dependencies):
    if not isinstance(dependencies, list) or not all(isinstance(item, str) for item in dependencies):
        return False
    try:
        generated = path.stat().st_mtime_ns
        return all((ROOT / relative).stat().st_mtime_ns <= generated for relative in dependencies)
    except OSError:
        return False


def current_state(job, path, key, source, runtime, env, work, timeout):
    if not artifact_ok(path):
        return None

    known = [str(source), *(str(job.model.directory / item) for item in job.model.data["dependencies"])]
    if not dependencies_current(path, known):
        return None

    name = job.output.as_posix()
    if name in job.model.previous_build:
        previous = job.model.previous_build[name]
        if (isinstance(previous, dict) and previous.get("key") == key
                and dependencies_current(path, previous.get("dependencies"))):
            return previous
        return None

    # CSG export evaluates the model and records its inputs without meshing it.
    with TemporaryDirectory(prefix="deps-", dir=work) as temporary:
        output = Path(temporary) / "probe.csg"
        depfile = Path(temporary) / "dependencies.d"
        try:
            result = subprocess.run(
                openscad_command(job, runtime, output, depfile, source),
                cwd=source.parent, env=env, text=True, capture_output=True, timeout=timeout,
            )
        except subprocess.TimeoutExpired:
            return None
        if (result.returncode or RENDER_ERROR.search(result.stdout + "\n" + result.stderr)
                or not output.is_file() or not depfile.is_file()):
            return None
        dependencies = dependency_paths(job, depfile, source)
    if dependencies_current(path, dependencies):
        return {"key": key, "dependencies": dependencies}
    return None


def dependency_paths(job, depfile, source):
    dependencies = {source, *(job.model.directory / path for path in job.model.data["dependencies"])}
    for line in depfile.read_text(encoding="utf-8").splitlines()[1:]:
        # OpenSCAD escapes spaces in its Makefile-format dependency list.
        path = line.lstrip().removesuffix(" \\").replace("\\ ", " ")
        if path:
            dependencies.add((source.parent / path).resolve())
    return sorted(path.relative_to(ROOT).as_posix() for path in dependencies if path.is_relative_to(ROOT))


def openscad_command(job, runtime, output, depfile, source):
    command = ["openscad", "-o", str(output), "-d", str(depfile)]
    if runtime["manifold"]:
        command.extend(["--backend", "Manifold"])
    if output.suffix == ".stl":
        command.extend(["--export-format", "binstl"])
    elif job.angle is not None:
        camera = ",".join(map(str, (0, 0, 0, *job.angle, 500)))
        if output.suffix == ".png":
            command.append("--render")
        command.extend([
            "--camera", camera, "--projection", "o", "--autocenter", "--viewall",
            "--imgsize", RENDER_SIZE, "--colorscheme", RENDER_SCHEME,
        ])
    for name, value in sorted(job.settings["defines"].items()):
        command.extend(["-D", f"{name}={setting_value(value)}"])
    return [*command, source.name]


def build_artifact(job, runtime, env, work, force, timeout):
    label = f"{job.model.directory.name}/{job.output.as_posix()}"
    try:
        destination = path_inside(job.model.directory, job.output)
        key = fingerprint(job, runtime)
        source = (job.model.directory / job.settings["source"]).resolve()
        if not force:
            state = current_state(job, destination, key, source, runtime, env, work, timeout)
            if state is not None:
                return state, f"Current {label}"

        with TemporaryDirectory(prefix="render-", dir=work) as temporary:
            output = Path(temporary) / job.output.name
            depfile = Path(temporary) / "dependencies.d"
            result = subprocess.run(
                openscad_command(job, runtime, output, depfile, source),
                cwd=source.parent, env=env, text=True, capture_output=True, timeout=timeout,
            )
            log = "\n".join((result.stdout, result.stderr))
            if result.returncode == 0 and not RENDER_ERROR.search(log) and not EMPTY.search(log) and artifact_ok(output):
                dependencies = dependency_paths(job, depfile, source)
                destination.parent.mkdir(parents=True, exist_ok=True)
                output.replace(destination)
                return {"key": key, "dependencies": dependencies}, f"Built   {label}"

            diagnostic = [line.strip() for line in log.splitlines() if
                          "error" in line.lower() or "warning" in line.lower() or EMPTY.search(line)]
            detail = "\n  ".join(diagnostic[:8]) or "OpenSCAD produced no usable output"
            return None, f"Failed  {label}\n  {detail}"
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        return None, f"Failed  {label}\n  {error}"


def link_path(path):
    return quote(path, safe="/.")


def text_label(text):
    return text.replace("\\", "\\\\").replace("[", "\\[").replace("]", "\\]")


def gallery(cards):
    lines = ["<table>"]
    for offset in range(0, len(cards), 3):
        lines.append("  <tr>")
        for destination, image, title, alt in cards[offset:offset + 3]:
            href = html.escape(link_path(destination), quote=True)
            label = f"<strong>{html.escape(title)}</strong>" if title else ""
            photo = ""
            if image:
                src = html.escape(link_path(image), quote=True)
                alt = html.escape(alt, quote=True)
                photo = f'<img src="{src}" alt="{alt}" width="240">'
                if label:
                    photo += "<br>"
            lines.append(f'    <td><a href="{href}">{photo}{label}</a></td>')
        lines.append("  </tr>")
    lines.append("</table>")
    return lines


def custom_photos(directory):
    allowed = {".avif", ".gif", ".jpeg", ".jpg", ".png", ".webp"}
    # Also include photos already placed directly under docs/assets/custom.
    photos = (
        path
        for folder in (CUSTOM_PHOTOS, PHOTOS.parent / "custom")
        for path in (directory / folder).rglob("*")
        if path.is_file() and path.suffix.lower() in allowed and not path.is_symlink()
        and path.resolve().is_relative_to(directory)
    )
    return [
        path.relative_to(directory).as_posix()
        for path in sorted(photos, key=lambda path: (path.name.casefold(), path))
    ]


def available(job):
    return artifact_ok(path_inside(job.model.directory, job.output))


def write_document(path, content, temporary):
    if path.is_file() and path.read_text(encoding="utf-8") == content:
        return
    staged = Path(temporary) / path.name
    staged.write_text(content, encoding="utf-8")
    staged.replace(path)


def update_photo_metadata(model, render_jobs, work):
    data = model.data
    generated = [job.output.as_posix() for job in render_jobs if available(job)]
    custom = custom_photos(model.directory)
    thumbnail = data["thumbnail"]
    if not thumbnail or (
        Path(os.path.normpath(thumbnail)).is_relative_to(EXPORTED_PHOTOS)
        and (custom or os.path.normpath(thumbnail) not in generated)
    ):
        data["thumbnail"] = next(iter(custom or generated), None)
    data["photos"] = {**(data.get("photos") or {}), "generated": generated, "custom": custom}

    fields = {"generated": generated, "custom": custom, "thumbnail": data["thumbnail"]}
    env = dict(os.environ, MODEL_PUBLISH_PHOTOS=json.dumps(fields, ensure_ascii=False))
    path = path_inside(model.directory, "metadata.yml")
    updated = subprocess.run(
        ["yq", """(strenv(MODEL_PUBLISH_PHOTOS) | from_json | ... style = "") as $scan |
         .photos.generated = $scan.generated |
         .photos.custom = $scan.custom |
         (.photos.generated, .photos.custom) style = "" |
         .thumbnail = $scan.thumbnail""", path.name],
        cwd=model.directory, env=env, text=True, capture_output=True, check=True,
    )
    with TemporaryDirectory(prefix="metadata-", dir=work) as temporary:
        write_document(path, updated.stdout, temporary)


def configured_thumbnail(model):
    chosen = model.data["thumbnail"]
    if chosen:
        relative = Path(os.path.normpath(chosen))
        if relative.is_relative_to(EXPORTED_PHOTOS):
            _, renders = jobs_for(model)
            if not any(job.output == relative for job in renders):
                print(f"Warning: {model.directory.name}/metadata.yml: thumbnail has no export target: {chosen}",
                      file=sys.stderr)
                return None
        path = model.directory / relative
        if not relative.is_absolute() and path.resolve().is_relative_to(model.directory) and path.is_file():
            return path
        print(f"Warning: {model.directory.name}/metadata.yml: thumbnail file missing or outside model: {chosen}",
              file=sys.stderr)
    return None


def photo_label(name):
    words = re.sub(r"[-_]+", " ", name)
    return words[:1].upper() + words[1:]


def documentation(model, navigation, work):
    data = model.data
    meshes, render_jobs = jobs_for(model)
    update_photo_metadata(model, render_jobs, work)
    readme = [f"# {data['name']}", "", data["summary"], ""]

    labels = {
        job.output.as_posix(): angle["name"]
        for angle, job in zip(data["angles"], render_jobs, strict=True)
    }
    photos = []
    for number, path in enumerate(data["photos"]["custom"], 1):
        name = Path(path).stem
        caption = "" if name.startswith("PXL_") else photo_label(name)
        photos.append((path, path, caption, f"{data['name']}, photo {number}"))
    for path in data["photos"]["generated"]:
        view = photo_label(labels[path])
        photos.append((path, path, view, f"{data['name']}, render, {view.lower()}"))
    if photos:
        readme.extend(["## Photos", "", *gallery(photos), ""])

    if data["description"] != data["summary"]:
        readme.extend([data["description"], ""])

    readme.extend(["## Print files", ""])
    available_meshes = {job.output for job in meshes if available(job)}
    folder_links = []
    if len(available_meshes) > 1:
        folder_links.append("[All STLs](stls/)")
    if sum(path.is_file() for path in (model.directory / "src").rglob("*")) > 1:
        folder_links.append("[All source files](src/)")
    if folder_links:
        readme.extend([" · ".join(folder_links), ""])

    for job in meshes:
        title = photo_label(job.settings["name"])
        source = f"[SCAD]({link_path(job.settings['source'])})"
        mesh = ""
        if job.output in available_meshes:
            stl = link_path(job.output.as_posix())
            mesh = f"[3D view]({stl}) · [Download STL]({stl}?raw=true) · "
        readme.append(f"- **{title}** · {mesh}{source}")
    readme.append("")

    if data.get("references"):
        readme.extend(["## References", ""])
        for reference in data["references"]:
            readme.append(f"- [{text_label(reference['label'])}](<{reference['url']}>)")
        readme.append("")

    with TemporaryDirectory(prefix="docs-", dir=work) as temporary:
        content = with_navigation("\n".join(readme), navigation)
        write_document(path_inside(model.directory, "README.md"), content, temporary)


def with_navigation(content, navigation):
    body, marker, old_footer = content.rpartition(f"\n\n{NAV_START}\n")
    if marker and old_footer.rstrip().endswith(NAV_END):
        content = body + "\n"
    if not navigation:
        return content
    return f"{content.rstrip()}\n\n{NAV_START}\n\n{navigation}\n\n{NAV_END}\n"


def publish_documentation(models, gallery_models, work):
    selected = {model.directory for model in models}
    published = []
    for model in sorted(gallery_models, key=lambda item: item.directory.name):
        path = path_inside(model.directory, "README.md")
        if model.directory in selected or path.is_file():
            published.append((model, path))

    with TemporaryDirectory(prefix="navigation-", dir=work) as temporary:
        for index, (model, path) in enumerate(published):
            links = []
            if index > 0:
                previous = link_path(f"../{published[index - 1][0].directory.name}/README.md")
                links.append(f"[← Previous]({previous})")
            if index + 1 < len(published):
                following = link_path(f"../{published[index + 1][0].directory.name}/README.md")
                links.append(f"[Next →]({following})")
            navigation = " · ".join(links)
            if model.directory in selected:
                documentation(model, navigation, work)
            else:
                content = path.read_text(encoding="utf-8")
                write_document(path, with_navigation(content, navigation), temporary)

    catalog([model for model, _ in published], work)


def catalog(models, work):
    chosen = {model.directory: configured_thumbnail(model) for model in models}
    readme = ROOT / "README.md"
    if not readme.is_file():
        return
    content = readme.read_text(encoding="utf-8")
    start = "<!-- model-catalog:start -->"
    end = "<!-- model-catalog:end -->"
    before, marker, after = content.partition(start)
    _, ending, remainder = after.partition(end)
    if not marker or not ending:
        return

    cards = []
    for model in models:
        target = model.directory / "README.md"
        thumbnail = chosen[model.directory]
        if thumbnail is None:
            _, renders = jobs_for(model)
            thumbnail = next((model.directory / job.output for job in renders if available(job)), None)
        if thumbnail is not None:
            thumbnail = thumbnail.relative_to(ROOT).as_posix()
        cards.append((target.relative_to(ROOT).as_posix(), thumbnail, model.data["name"], model.data["name"]))
    section = "\n\n" + "\n".join(gallery(cards)) + "\n\n" if cards else "\n"
    with TemporaryDirectory(prefix="catalog-", dir=work) as temporary:
        write_document(readme, before + start + section + end + remainder, temporary)


def runtime_env():
    env = os.environ.copy()
    if not env.get("DISPLAY") and not env.get("WAYLAND_DISPLAY"):
        env.setdefault("QT_QPA_PLATFORM", "offscreen")
    env.setdefault("LP_NUM_THREADS", "2")
    libraries = str(ROOT / "tooling/src/libraries")
    if env.get("OPENSCADPATH"):
        libraries += os.pathsep + env["OPENSCADPATH"]
    env["OPENSCADPATH"] = libraries
    version = subprocess.run(["openscad", "--version"], env=env, text=True, capture_output=True, check=True)
    help_text = subprocess.run(["openscad", "--help"], env=env, text=True, capture_output=True)
    runtime = {
        "version": (version.stdout + version.stderr).strip(),
        "manifold": "--backend" in (help_text.stdout + help_text.stderr),
    }
    return runtime, env


def write_build_state(model, states, work):
    cache = work / "build-state"
    cache.mkdir(exist_ok=True)
    encoded = subprocess.run(
        ["yq", "-p=json", "-o=yaml", ".", "-"], input=json.dumps(states),
        text=True, capture_output=True, check=True,
    )
    with TemporaryDirectory(prefix="state-", dir=work) as temporary:
        write_document(cache / f"{model.directory.name}.yml", encoded.stdout, temporary)


def warn_unused_exports(model, meshes, renders):
    for jobs, folder, pattern in ((meshes, Path("stls"), "*.stl"), (renders, EXPORTED_PHOTOS, "*.png")):
        expected = {job.output for job in jobs}
        directory = path_inside(model.directory, folder)
        for path in sorted(directory.glob(pattern)):
            if path.is_file() and path.relative_to(model.directory) not in expected:
                print(f"Warning: {path.relative_to(ROOT)} has no export target", file=sys.stderr)


def build(models, gallery_models, args, work):
    for model in models:
        path_inside(model.directory, CUSTOM_PHOTOS).mkdir(parents=True, exist_ok=True)

    if args.docs_only:
        publish_documentation(models, gallery_models, work)
        for model in models:
            print(f"Updated {model.directory.name} documentation")
        return 0

    runtime, env = runtime_env()
    outputs = {model.directory: model.previous_build.copy() for model in models}
    mesh_groups, render_groups = zip(*(jobs_for(model) for model in models), strict=True)
    for model, meshes, renders in zip(models, mesh_groups, render_groups, strict=True):
        warn_unused_exports(model, meshes, renders)
    failures = set()
    with ThreadPoolExecutor(max_workers=args.jobs) as executor:
        for groups in (mesh_groups, render_groups):
            changed = {}
            jobs = [job for group in groups for job in group if job.model.directory not in failures]
            results = executor.map(
                lambda job: build_artifact(job, runtime, env, work, args.force, args.timeout), jobs,
            )
            for job, (state, message) in zip(jobs, results, strict=True):
                print(message, flush=True)
                if state is None:
                    failures.add(job.model.directory)
                else:
                    states = outputs[job.model.directory]
                    name = job.output.as_posix()
                    if states.get(name) != state:
                        states[name] = state
                        changed[job.model.directory] = job.model
            for directory, model in changed.items():
                write_build_state(model, outputs[directory], work)
    published = [model for model in models if model.directory not in failures]
    publish_documentation(published, gallery_models, work)
    return int(bool(failures))


def main():
    cpu_threads = len(os.sched_getaffinity(0)) if hasattr(os, "sched_getaffinity") else os.cpu_count() or 1
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("models", nargs="*", help="model folder names (default: all)")
    parser.add_argument("--force", action="store_true", help="rebuild existing outputs")
    parser.add_argument("--jobs", type=int, default=cpu_threads,
                        help="parallel OpenSCAD jobs (default and maximum: available CPU threads)")
    parser.add_argument("--timeout", type=int, default=240, help="seconds allowed per OpenSCAD invocation")
    operation = parser.add_mutually_exclusive_group()
    operation.add_argument("--check", action="store_true", help="validate metadata and source paths")
    operation.add_argument("--docs-only", action="store_true", help="refresh documentation from existing output files")
    args = parser.parse_args()
    if args.jobs < 1 or args.timeout < 1:
        parser.error("--jobs and --timeout must be positive")
    args.jobs = min(args.jobs, cpu_threads)

    paths = {path.parent.name: path for path in sorted(ROOT.glob("*/metadata.yml"))}
    if not paths:
        parser.error("no model metadata found")
    if unknown := set(args.models) - paths.keys():
        parser.error(f"unknown model folders: {', '.join(sorted(unknown))}")

    selected = [paths[name] for name in dict.fromkeys(args.models or paths)]
    try:
        if args.check:
            for path in selected:
                configured_thumbnail(read_model(path))
            print(f"Validated {len(selected)} model metadata files")
            return 0
        work = ROOT / "tmp"
        work.mkdir(exist_ok=True)
        with (work / "build.lock").open("a") as lock:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            models = [read_model(path, None if args.docs_only else work) for path in selected]
            gallery_models = models + [read_model(path) for path in paths.values() if path not in selected]
            return build(models, gallery_models, args, work)
    except BlockingIOError:
        parser.exit(1, "another export is already running in this repository\n")
    except (OSError, ValueError, subprocess.SubprocessError) as error:
        parser.exit(1, f"{error}\n")


if __name__ == "__main__":
    raise SystemExit(main())
