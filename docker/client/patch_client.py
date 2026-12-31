import argparse
import json
import re
import shutil
import zipfile
import zlib
from pathlib import Path

REQUIRED_FILES = (
    "init.lua",
    "otclientrc.lua",
    "VERSION",
    "data/things/1100/Tibia.dat",
    "data/things/1100/Tibia.spr",
)
ARCHIVE_TOP_LEVEL_DIRS = ("data", "mods", "modules")
ARCHIVE_TOP_LEVEL_FILES = ("init.lua", "otclientrc.lua", "VERSION")
WINDOWS_RESERVED_NAMES = {
    "CON", "PRN", "AUX", "NUL",
    *(f"COM{i}" for i in range(1, 10)),
    *(f"LPT{i}" for i in range(1, 10)),
}


def validate_host(host: str) -> str:
    host = host.strip()
    if not host:
        raise RuntimeError("GAME_PUBLIC_HOST cannot be empty")
    try:
        host.encode("ascii")
    except UnicodeEncodeError as exc:
        raise RuntimeError("GAME_PUBLIC_HOST must contain ASCII characters only") from exc
    if any(char.isspace() for char in host) or any(ch in host for ch in ('"', "'", "\\", "\0")):
        raise RuntimeError("GAME_PUBLIC_HOST contains invalid characters")
    return host


def validate_server_name(name: str) -> str:
    name = name.strip()
    if not name:
        raise RuntimeError("GAME_SERVER_NAME cannot be empty")
    if len(name) > 100:
        raise RuntimeError("GAME_SERVER_NAME is too long")
    if re.search(r'[<>:"/\\|?*\x00-\x1f]', name):
        raise RuntimeError("GAME_SERVER_NAME contains invalid Windows filename characters")
    if name.endswith("."):
        raise RuntimeError("GAME_SERVER_NAME cannot end with a dot")
    stem = name.split(".", 1)[0].upper()
    if stem in WINDOWS_RESERVED_NAMES:
        raise RuntimeError("GAME_SERVER_NAME uses a reserved Windows filename")
    return name


def validate_version_str(version: str, label: str) -> str:
    version = version.strip().lstrip("vV")
    if not version:
        raise RuntimeError(f"{label} cannot be empty")
    if len(version) > 32:
        raise RuntimeError(f"{label} is too long")
    if re.search(r'[<>:"/\\|?*\x00-\x1f]', version):
        raise RuntimeError(f"{label} contains invalid Windows filename characters")
    if version.endswith("."):
        raise RuntimeError(f"{label} cannot end with a dot")
    return version


def parse_app_version_code(version: str) -> int:
    clean = version.strip().lstrip("vV")
    if not clean:
        return 10000
    if "." not in clean:
        try:
            val = int(clean)
            return val if val > 0 else 10000
        except ValueError:
            return 10000
    parts = [0, 0, 0]
    for idx, token in enumerate(clean.split(".")[:3]):
        try:
            parts[idx] = int(token)
        except ValueError:
            parts[idx] = 0
    code = parts[0] * 10000 + parts[1] * 100 + parts[2]
    return code if code > 0 else 10000


def is_local_host(host: str) -> bool:
    clean = host.strip().lower().strip("[]")
    return clean in {"127.0.0.1", "localhost", "::1"}


def resolve_website_url(
    website_url: str,
    host: str,
    traefik_mode: str = "disabled",
    traefik_tls: str = "true",
) -> str:
    prefer_https = (
        (traefik_mode or "").strip().lower() in {"bundled", "external"}
        and (traefik_tls or "true").strip().lower() not in {"0", "false", "no", "off"}
        and not is_local_host(host)
    )
    default_scheme = "https" if prefer_https else "http"

    url = (website_url or "").strip().rstrip("/")
    if not url or "example.com" in url.lower():
        return f"{default_scheme}://{host}"
    if not re.match(r"^https?://", url, flags=re.IGNORECASE):
        url = f"{default_scheme}://{url}"
    elif prefer_https and url.lower().startswith("http://") and host.lower() in url.lower():
        url = "https://" + url[7:]
    return url


def crc32_hex(file_path: Path) -> str:
    crc = 0
    with file_path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(1024 * 1024), b""):
            crc = zlib.crc32(chunk, crc)
    return f"{crc & 0xffffffff:08x}"


def lua_escape(value: str) -> str:
    return value.replace("\\", "\\\\").replace('"', '\\"')


def patch_init_lua(
    content: str,
    host: str,
    port: int,
    server_name: str,
    game_version: str,
    app_version: str,
    app_version_code: int,
    website_url: str,
) -> str:
    if not 1 <= port <= 65535:
        raise RuntimeError("GAME_LOGIN_PORT must be between 1 and 65535")

    app_id = re.sub(r"[^A-Za-z0-9_-]", "", server_name).lower() or "otserver"
    escaped_name = lua_escape(server_name)
    escaped_host = lua_escape(host)
    escaped_game_ver = lua_escape(game_version)
    escaped_app_ver = lua_escape(app_version)
    downloads_url = lua_escape(f"{website_url}/?subtopic=downloads")
    updater_url = lua_escape(f"{website_url}/updater/api")

    content = re.sub(
        r'^APP_NAME\s*=\s*"[^"]*"',
        f'APP_NAME = "{app_id}"',
        content,
        count=1,
        flags=re.MULTILINE,
    )
    content = re.sub(
        r'^APP_VERSION\s*=\s*\d+',
        f'APP_VERSION = {app_version_code}',
        content,
        count=1,
        flags=re.MULTILINE,
    )
    if re.search(r'^APP_VERSION_STR\s*=', content, flags=re.MULTILINE):
        content = re.sub(
            r'^APP_VERSION_STR\s*=\s*"[^"]*"',
            f'APP_VERSION_STR = "{escaped_app_ver}"',
            content,
            count=1,
            flags=re.MULTILINE,
        )
    else:
        content = re.sub(
            r'^(APP_VERSION\s*=\s*\d+.*)$',
            rf'\1\nAPP_VERSION_STR = "{escaped_app_ver}"',
            content,
            count=1,
            flags=re.MULTILINE,
        )
    if re.search(r'^GAME_VERSION_STR\s*=', content, flags=re.MULTILINE):
        content = re.sub(
            r'^GAME_VERSION_STR\s*=\s*"[^"]*"',
            f'GAME_VERSION_STR = "{escaped_game_ver}"',
            content,
            count=1,
            flags=re.MULTILINE,
        )
    else:
        content = re.sub(
            r'^(APP_VERSION_STR\s*=\s*"[^"]*".*)$',
            rf'\1\nGAME_VERSION_STR = "{escaped_game_ver}"',
            content,
            count=1,
            flags=re.MULTILINE,
        )
    content = re.sub(
        r"^Services\s*=\s*\{.*?\n\}",
        (
            "Services = {\n"
            f'    website = "{downloads_url}",\n'
            f'    websites = "{downloads_url}",\n'
            f'    updater = "{updater_url}",\n'
            '    status = ""\n'
            "}"
        ),
        content,
        count=1,
        flags=re.MULTILINE | re.DOTALL,
    )
    content = re.sub(
        r"^Servers_init\s*=\s*\{.*?\n\}",
        (
            "Servers_init = {\n"
            f'    ["{escaped_host}"] = {{\n'
            f'        ["port"] = {port},\n'
            '        ["protocol"] = 1100,\n'
            '        ["httpLogin"] = false\n'
            "    }\n"
            "}"
        ),
        content,
        count=1,
        flags=re.MULTILINE | re.DOTALL,
    )
    content = re.sub(
        r'^g_app\.setName\("[^"]*"\);?',
        f'g_app.setName("{escaped_name}");',
        content,
        count=1,
        flags=re.MULTILINE,
    )
    return content


def collect_archive_files(stage_dir: Path) -> list[Path]:
    files: list[Path] = []
    for name in ARCHIVE_TOP_LEVEL_FILES:
        path = stage_dir / name
        if path.is_file():
            files.append(path)
    for dirname in ARCHIVE_TOP_LEVEL_DIRS:
        dir_path = stage_dir / dirname
        if dir_path.is_dir():
            for path in sorted(dir_path.rglob("*")):
                if path.is_file():
                    files.append(path)
    return files


def create_zip_from_files(root_dir: Path, files: list[Path], output_file: Path, compresslevel: int = 1) -> None:
    output_file.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output_file, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=compresslevel) as archive:
        for path in files:
            rel_path = path.relative_to(root_dir).as_posix()
            archive.write(path, arcname=rel_path)


def create_zip(source_dir: Path, output_file: Path) -> None:
    files = [path for path in sorted(source_dir.rglob("*")) if path.is_file()]
    create_zip_from_files(source_dir, files, output_file, compresslevel=1)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--updater-output", type=Path, default=None)
    parser.add_argument("--host", required=True)
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--server-name", required=True)
    parser.add_argument("--client-version", default="14.12")
    parser.add_argument("--client-app-version", default="")
    parser.add_argument("--website-url", default="")
    parser.add_argument("--traefik-mode", default="disabled")
    parser.add_argument("--traefik-tls", default="true")
    parser.add_argument("--skip-named-zip", action="store_true")
    args = parser.parse_args()

    host = validate_host(args.host)
    server_name = validate_server_name(args.server_name)
    game_version = validate_version_str(args.client_version, "GAME_CLIENT_VERSION_STR")
    raw_app_version = (args.client_app_version or "").strip()
    if not raw_app_version:
        version_file = args.source / "VERSION"
        if version_file.is_file():
            raw_app_version = version_file.read_text(encoding="utf-8").strip()
        else:
            raw_app_version = "1.0.0"
    app_version = validate_version_str(raw_app_version, "GAME_CLIENT_APP_VERSION")
    app_version_code = parse_app_version_code(app_version)
    website_url = resolve_website_url(
        args.website_url,
        host,
        traefik_mode=args.traefik_mode,
        traefik_tls=args.traefik_tls,
    )

    for rel in REQUIRED_FILES:
        if not (args.source / rel).is_file():
            raise RuntimeError(f"missing source client file: {rel}")

    stage_dir = args.output.parent / "_stage_client"
    if stage_dir.exists():
        shutil.rmtree(stage_dir)
    stage_dir.mkdir(parents=True, exist_ok=True)

    for name in ARCHIVE_TOP_LEVEL_FILES:
        src_file = args.source / name
        if src_file.is_file():
            shutil.copy2(src_file, stage_dir / name)
    for dirname in ARCHIVE_TOP_LEVEL_DIRS:
        src_dir = args.source / dirname
        if src_dir.is_dir():
            shutil.copytree(src_dir, stage_dir / dirname)

    init_path = stage_dir / "init.lua"
    patched_init = patch_init_lua(
        init_path.read_text(encoding="utf-8"),
        host=host,
        port=args.port,
        server_name=server_name,
        game_version=game_version,
        app_version=app_version,
        app_version_code=app_version_code,
        website_url=website_url,
    )
    init_path.write_text(patched_init, encoding="utf-8")

    archive_files = collect_archive_files(stage_dir)

    if args.output.exists():
        shutil.rmtree(args.output)
    args.output.mkdir(parents=True, exist_ok=True)

    exe_name = "otclient.exe"
    exe_src = args.source / exe_name
    has_exe = exe_src.is_file()
    if has_exe:
        shutil.copy2(exe_src, args.output / exe_name)

    for dll_path in sorted(args.source.glob("*.dll")):
        shutil.copy2(dll_path, args.output / dll_path.name)

    for src_path in archive_files:
        rel_posix = src_path.relative_to(stage_dir)
        dst_path = args.output / rel_posix
        dst_path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src_path, dst_path)

    if args.updater_output is not None:
        if args.updater_output.exists():
            shutil.rmtree(args.updater_output)
        files_out = args.updater_output / "files"
        files_out.mkdir(parents=True, exist_ok=True)

        files_manifest: dict[str, str] = {}
        for src_path in archive_files:
            rel_posix = src_path.relative_to(stage_dir).as_posix()
            dst_path = files_out / rel_posix
            dst_path.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(src_path, dst_path)
            files_manifest["/" + rel_posix] = crc32_hex(src_path)

        binaries_manifest: dict[str, dict[str, str]] = {}
        if has_exe:
            bin_dir = files_out / "binaries"
            bin_dir.mkdir(parents=True, exist_ok=True)
            shutil.copy2(exe_src, bin_dir / exe_name)
            binaries_manifest["win64"] = {
                "file": f"/binaries/{exe_name}",
                "checksum": crc32_hex(exe_src),
            }

        manifest = {
            "engine": "OTClient Redemption",
            "appVersion": app_version,
            "appVersionCode": app_version_code,
            "gameVersion": game_version,
            "serverName": server_name,
            "exeName": exe_name,
            "files": files_manifest,
            "binaries": binaries_manifest,
        }
        (args.updater_output / "manifest.json").write_text(
            json.dumps(manifest, indent=2, sort_keys=True),
            encoding="utf-8",
        )

    shutil.rmtree(stage_dir)

    client_zip = args.output.parent / "client.zip"
    create_zip(args.output, client_zip)
    if not args.skip_named_zip:
        named_zip = args.output.parent / f"{server_name}.zip"
        shutil.copy2(client_zip, named_zip)
    print(
        f"OTClient Redemption package created for {exe_name} "
        f"(v{app_version} / code {app_version_code}, {host}:{args.port}, protocol 1100, updater={website_url}/updater/api, exe_bundled={has_exe})"
    )


if __name__ == "__main__":
    main()
