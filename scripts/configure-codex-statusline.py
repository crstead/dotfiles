#!/usr/bin/env python3
"""Apply the managed status line to Codex's local user configuration."""

import asyncio
import json
from pathlib import Path


async def configure():
    provider = Path(__file__).resolve().parents[1] / "stow/.config/codex/statusline.py"
    server = await asyncio.create_subprocess_exec(
        "codex", "app-server", "--stdio",
        stdin=asyncio.subprocess.PIPE, stdout=asyncio.subprocess.PIPE,
    )

    async def send(message):
        server.stdin.write((json.dumps(message) + "\n").encode())
        await server.stdin.drain()

    async def request(request_id, method, params):
        await send({"id": request_id, "method": method, "params": params})
        while line := await server.stdout.readline():
            response = json.loads(line)
            if response.get("id") == request_id:
                if "error" in response:
                    raise RuntimeError(response["error"]["message"])
                return response["result"]
        raise RuntimeError("Codex app server stopped before replying")

    try:
        async with asyncio.timeout(30):
            await request(1, "initialize", {
                "clientInfo": {"name": "dotfiles", "version": "1.0"},
            })
            await send({"method": "initialized"})
            # Use Codex's own TOML editor to preserve local settings and comments.
            await request(2, "config/batchWrite", {"edits": [
                {
                    "keyPath": "mcp_servers.usage-statusline",
                    "value": {"command": "python3", "args": ["-u", str(provider)]},
                    "mergeStrategy": "replace",
                },
                {
                    "keyPath": "tui.status_line_provider",
                    "value": {"server": "usage-statusline", "tool": "statusline"},
                    "mergeStrategy": "replace",
                },
            ]})
    finally:
        server.stdin.close()
        try:
            await asyncio.wait_for(server.wait(), timeout=5)
        except TimeoutError:
            server.kill()
            await server.wait()


if __name__ == "__main__":
    asyncio.run(configure())
    print("Codex usage status line configured.")
