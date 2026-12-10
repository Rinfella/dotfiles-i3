#!/usr/bin/env python3
"""
Dotfiles MCP Server
===================

A local Model Context Protocol server bundled with ~/.config/doti3 dotfiles.
It exposes tools for scanning, reading, and understanding dotfiles:
  - directory layout, symlinks, scripts, skills, MCP configs
  - systemd user service health
  - log rotation triggers for OpenCode logs
  - backup verification for OmniRoute

Designed to be version controlled and consumed by any agent (OpenCode, Cursor,
Codex, etc.) that connects via stdio MCP transport.
"""

import json
import os
import sys
import sqlite3
import subprocess
from pathlib import Path

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
DOTFILES_ROOT = Path(
    os.environ.get("DOTFILES_ROOT", os.path.expanduser("~/.config/doti3"))
)
HOME_DIR = Path(os.path.expanduser("~"))
LOG_DIR = Path(os.path.expanduser("~/.local/share/opencode/log"))
OMNIROUTE_BACKUP_DIR = Path(os.path.expanduser("~/.omniroute/db_backups"))
OMNIROUTE_PRIMARY_DB = Path(os.path.expanduser("~/.omniroute/storage.sqlite"))
LOG_ROTATE_WRAPPER = Path(
    os.path.expanduser("~/.config/doti3/logrotate/rotate-logs.sh")
)

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------


def safe_read(path: Path, max_chars: int = 200000):
    """Read text file safely, returning content or error message."""
    try:
        if not path.is_file():
            return {"error": f"not a file: {path}"}
        text = path.read_text(encoding="utf-8", errors="replace")[:max_chars]
        return {"content": text, "size": path.stat().st_size}
    except Exception as exc:  # noqa: BLE001
        return {"error": str(exc)}


def scan_tree(root: Path, max_depth: int = 6):
    """Recursively scan directory tree returning nested dict structure."""
    if not root.exists():
        return {"error": f"path not found: {root}"}

    def recurse(current: Path, depth: int):
        if depth > max_depth:
            return None
        result = {"name": current.name, "type": "directory", "children": []}
        try:
            entries = sorted(current.iterdir(), key=lambda p: (p.is_file(), p.name))
        except PermissionError:
            result["error"] = "permission denied"
            return result
        for entry in entries:
            if entry.name.startswith(".") and entry.name not in (
                ".gitignore",
                ".env",
                ".env.bak",
                ".env.bak.20260930_130442",
            ):
                # Skip hidden files/dirs by default but keep critical dotfiles
                pass
            if entry.is_dir():
                child = recurse(entry, depth + 1)
                if child is not None:
                    result["children"].append(child)
            else:
                result["children"].append({"name": entry.name, "type": "file"})
        return result

    return recurse(root, 0)


def list_symlinks(root: Path):
    """List all symlinks under root with targets."""
    links = []
    try:
        for p in root.rglob("*"):
            if p.is_symlink():
                target = os.readlink(p)
                links.append({"link": str(p), "target": target})
    except Exception as exc:  # noqa: BLE001
        return {"error": str(exc)}
    return {"links": links, "count": len(links)}


def list_skills(root: Path):
    """List skill markdown files found under ai/plugins and kb."""
    skills = []
    for search_root in [root / "ai" / "plugins", root / "ai" / "kb"]:
        if search_root.exists():
            for p in search_root.rglob("SKILL.md"):
                skills.append({"path": str(p), "name": p.parent.name})
    return {"skills": skills, "count": len(skills)}


def list_mcp_configs(root: Path):
    """List MCP configuration JSON files."""
    configs = []
    mcp_dir = root / "mcp"
    if mcp_dir.exists():
        for p in mcp_dir.rglob("*.json"):
            configs.append({"path": str(p), "name": p.name})
    return {"configs": configs, "count": len(configs)}


def systemd_services(services: list[str]):
    """Check active/enabled status for systemd user services."""
    results = []
    for svc in services:
        active = subprocess.run(
            ["systemctl", "--user", "is-active", svc],
            capture_output=True,
            text=True,
        ).stdout.strip()
        enabled = subprocess.run(
            ["systemctl", "--user", "is-enabled", svc],
            capture_output=True,
            text=True,
        ).stdout.strip()
        results.append({"service": svc, "active": active, "enabled": enabled})
    return {"services": results}


def trigger_log_rotate():
    """Trigger forced logrotate for OpenCode logs via wrapper script."""
    wrapper = LOG_ROTATE_WRAPPER
    if not wrapper.exists():
        return {"error": f"logrotate wrapper not found: {wrapper}"}
    try:
        subprocess.run(
            ["bash", str(wrapper)],
            capture_output=True,
            text=True,
            check=True,
        )
        return {"status": "rotated", "wrapper": str(wrapper)}
    except subprocess.CalledProcessError as exc:  # noqa: BLE001
        return {"error": f"logrotate failed: {exc.stderr}"}


def verify_backups():
    """Verify OmniRoute primary DB and latest backup integrity."""
    report = {"primary": None, "latest_backup": None, "errors": []}

    if OMNIROUTE_PRIMARY_DB.exists():
        try:
            integrity = (
                sqlite3.connect(str(OMNIROUTE_PRIMARY_DB))
                .execute("PRAGMA integrity_check;")
                .fetchone()[0]
            )
            report["primary"] = {
                "path": str(OMNIROUTE_PRIMARY_DB),
                "size": OMNIROUTE_PRIMARY_DB.stat().st_size,
                "integrity": integrity,
            }
        except Exception as exc:  # noqa: BLE001
            report["errors"].append(f"primary db error: {exc}")
    else:
        report["errors"].append(f"primary db missing: {OMNIROUTE_PRIMARY_DB}")

    if OMNIROUTE_BACKUP_DIR.exists():
        backups = sorted(
            OMNIROUTE_BACKUP_DIR.glob("storage.sqlite.bak.*"),
            key=lambda p: p.stat().st_mtime,
            reverse=True,
        )
        if backups:
            latest = backups[0]
            try:
                integrity = (
                    sqlite3.connect(str(latest))
                    .execute("PRAGMA integrity_check;")
                    .fetchone()[0]
                )
                report["latest_backup"] = {
                    "path": str(latest),
                    "size": latest.stat().st_size,
                    "integrity": integrity,
                }
            except Exception as exc:  # noqa: BLE001
                report["errors"].append(f"backup error: {exc}")
        else:
            report["latest_backup"] = {"path": None, "error": "no backups found"}
    else:
        report["errors"].append(f"backup dir missing: {OMNIROUTE_BACKUP_DIR}")

    return report


def list_files(root: Path, pattern: str = "*", max_depth: int = 4):
    """List files under root matching glob pattern up to max_depth."""
    files = []
    try:
        for p in root.rglob(pattern):
            if p.is_file() and not any(
                part.startswith(".") for part in p.relative_to(root).parts
            ):
                rel = p.relative_to(root)
                if len(rel.parts) <= max_depth:
                    files.append({"path": str(p), "name": p.name})
    except Exception as exc:  # noqa: BLE001
        return {"error": str(exc)}
    return {"files": files, "count": len(files)}


# ---------------------------------------------------------------------------
# MCP Protocol Minimal Implementation (stdio JSON-RPC)
# ---------------------------------------------------------------------------

TOOLS = [
    {
        "name": "scan_dotfiles",
        "description": "Scan dotfiles directory tree up to max_depth.",
        "inputSchema": {
            "type": "object",
            "properties": {
                "path": {
                    "type": "string",
                    "description": "Path to scan (default dotfiles root)",
                },
                "max_depth": {"type": "integer", "default": 6},
            },
        },
    },
    {
        "name": "list_files",
        "description": "List files under dotfiles path matching a glob pattern.",
        "inputSchema": {
            "type": "object",
            "properties": {
                "path": {"type": "string", "description": "Path to list"},
                "pattern": {"type": "string", "default": "*"},
                "max_depth": {"type": "integer", "default": 4},
            },
        },
    },
    {
        "name": "read_file",
        "description": "Read a file safely up to max_chars.",
        "inputSchema": {
            "type": "object",
            "properties": {
                "path": {"type": "string", "description": "File path to read"},
                "max_chars": {"type": "integer", "default": 200000},
            },
            "required": ["path"],
        },
    },
    {
        "name": "list_symlinks",
        "description": "List all symlinks under dotfiles root with targets.",
        "inputSchema": {"type": "object", "properties": {}},
    },
    {
        "name": "list_skills",
        "description": "List SKILL.md files under ai/plugins and ai/kb.",
        "inputSchema": {"type": "object", "properties": {}},
    },
    {
        "name": "list_mcp_configs",
        "description": "List MCP config JSON files under ai/mcp.",
        "inputSchema": {"type": "object", "properties": {}},
    },
    {
        "name": "list_systemd_services",
        "description": "Check active/enabled status for systemd user services.",
        "inputSchema": {
            "type": "object",
            "properties": {
                "services": {
                    "type": "array",
                    "items": {"type": "string"},
                    "default": ["omniroute", "easyeffects"],
                },
            },
        },
    },
    {
        "name": "rotate_logs",
        "description": "Trigger forced logrotate for OpenCode logs.",
        "inputSchema": {"type": "object", "properties": {}},
    },
    {
        "name": "verify_backups",
        "description": "Verify OmniRoute primary DB and latest backup integrity.",
        "inputSchema": {"type": "object", "properties": {}},
    },
]


def handle_initialize(params):
    return {
        "protocolVersion": "2024-11-05",
        "capabilities": {"tools": {}},
        "serverInfo": {"name": "dotfiles-mcp", "version": "1.0.0"},
    }


def handle_list_tools(params):
    return {"tools": TOOLS}


def handle_call_tool(params):
    name = params.get("name")
    arguments = params.get("arguments", {})

    try:
        if name == "scan_dotfiles":
            p = Path(arguments.get("path", DOTFILES_ROOT))
            depth = int(arguments.get("max_depth", 6))
            return {"result": scan_tree(p, depth)}
        elif name == "list_files":
            p = Path(arguments.get("path", DOTFILES_ROOT))
            pattern = arguments.get("pattern", "*")
            depth = int(arguments.get("max_depth", 4))
            return {"result": list_files(p, pattern, depth)}
        elif name == "read_file":
            p = Path(arguments["path"])
            max_chars = int(arguments.get("max_chars", 200000))
            return {"result": safe_read(p, max_chars)}
        elif name == "list_symlinks":
            return {"result": list_symlinks(DOTFILES_ROOT)}
        elif name == "list_skills":
            return {"result": list_skills(DOTFILES_ROOT)}
        elif name == "list_mcp_configs":
            return {"result": list_mcp_configs(DOTFILES_ROOT)}
        elif name == "list_systemd_services":
            svcs = arguments.get("services", ["omniroute", "easyeffects"])
            return {"result": systemd_services(svcs)}
        elif name == "rotate_logs":
            return {"result": trigger_log_rotate()}
        elif name == "verify_backups":
            return {"result": verify_backups()}
        else:
            return {"error": {"code": -32601, "message": f"unknown tool: {name}"}}
    except Exception as exc:  # noqa: BLE001
        return {"error": {"code": -32603, "message": str(exc)}}


def main():
    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        try:
            req = json.loads(line)
        except json.JSONDecodeError:
            resp = {
                "jsonrpc": "2.0",
                "error": {"code": -32700, "message": "parse error"},
                "id": None,
            }
            print(json.dumps(resp), flush=True)
            continue

        req_id = req.get("id")
        method = req.get("method")
        params = req.get("params", {})

        if method == "initialize":
            result = handle_initialize(params)
        elif method == "tools/list":
            result = handle_list_tools(params)
        elif method == "tools/call":
            result = handle_call_tool(params)
        else:
            result = {
                "error": {"code": -32601, "message": f"method not found: {method}"}
            }

        resp = {"jsonrpc": "2.0", "result": result, "id": req_id}
        print(json.dumps(resp), flush=True)


if __name__ == "__main__":
    main()
