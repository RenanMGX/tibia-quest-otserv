import argparse
import re
import shutil
import zipfile
from pathlib import Path

REQUIRED_FILES = (
    "init.lua",
    "otclient_dx.exe",
    "otclient_gl.exe",
    "data/things/1100/Tibia.dat",
    "data/things/1100/Tibia.spr",
)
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


def validate_client_version(version: str) -> str:
    version = version.strip()
    if not version:
        raise RuntimeError("GAME_CLIENT_VERSION_STR cannot be empty")
    if len(version) > 32:
        raise RuntimeError("GAME_CLIENT_VERSION_STR is too long")
    if re.search(r'[<>:"/\\|?*\x00-\x1f]', version):
        raise RuntimeError("GAME_CLIENT_VERSION_STR contains invalid Windows filename characters")
    if version.endswith("."):
        raise RuntimeError("GAME_CLIENT_VERSION_STR cannot end with a dot")
    return version


def lua_escape(value: str) -> str:
    return value.replace("\\", "\\\\").replace('"', '\\"')


def patch_init_lua(content: str, host: str, port: int, server_name: str) -> str:
    if not 1 <= port <= 65535:
        raise RuntimeError("GAME_LOGIN_PORT must be between 1 and 65535")

    app_id = re.sub(r"[^A-Za-z0-9_-]", "", server_name).lower() or "otclientv8"
    escaped_name = lua_escape(server_name)
    escaped_host = lua_escape(host)

    content = re.sub(
        r'^APP_NAME\s*=\s*"[^"]*"',
        f'APP_NAME = "{app_id}"',
        content,
        count=1,
        flags=re.MULTILINE,
    )
    content = re.sub(
        r"^Services\s*=\s*\{.*?\n\}",
        (
            "Services = {\n"
            '  website = "",\n'
            '  updater = "",\n'
            '  stats = "",\n'
            '  crash = "",\n'
            '  feedback = "",\n'
            '  status = ""\n'
            "}"
        ),
        content,
        count=1,
        flags=re.MULTILINE | re.DOTALL,
    )
    content = re.sub(
        r"^Servers\s*=\s*\{.*?\n\}",
        (
            "Servers = {\n"
            f'  ["{escaped_name}"] = "{escaped_host}:{port}:1100"\n'
            "}"
        ),
        content,
        count=1,
        flags=re.MULTILINE | re.DOTALL,
    )
    content = re.sub(
        r'^g_app\.setName\("[^"]*"\)',
        f'g_app.setName("{escaped_name}")',
        content,
        count=1,
        flags=re.MULTILINE,
    )
    return content


def create_zip(source_dir: Path, output_file: Path) -> None:
    output_file.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(output_file, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=1) as archive:
        for path in sorted(source_dir.rglob("*")):
            if path.is_file():
                rel_path = path.relative_to(source_dir).as_posix()
                archive.write(path, arcname=rel_path)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--host", required=True)
    parser.add_argument("--port", type=int, required=True)
    parser.add_argument("--server-name", required=True)
    parser.add_argument("--client-version", default="11.71")
    args = parser.parse_args()

    host = validate_host(args.host)
    server_name = validate_server_name(args.server_name)
    client_version = validate_client_version(args.client_version)

    for rel in REQUIRED_FILES:
        if not (args.source / rel).is_file():
            raise RuntimeError(f"missing source client file: {rel}")

    if args.output.exists():
        shutil.rmtree(args.output)
    shutil.copytree(args.source, args.output)

    init_path = args.output / "init.lua"
    patched_init = patch_init_lua(init_path.read_text(encoding="utf-8"), host, args.port, server_name)
    init_path.write_text(patched_init, encoding="utf-8")

    exe_base = f"{server_name}-{client_version}"
    (args.output / "otclient_dx.exe").rename(args.output / f"{exe_base}.exe")
    (args.output / "otclient_gl.exe").rename(args.output / f"{exe_base}-opengl.exe")

    client_zip = args.output.parent / "client.zip"
    create_zip(args.output, client_zip)
    named_zip = args.output.parent / f"{server_name}.zip"
    shutil.copy2(client_zip, named_zip)
    print(f"OTClientV8 package created for {exe_base}.exe ({host}:{args.port}, protocol 1100)")


if __name__ == "__main__":
    main()
