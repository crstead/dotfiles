"""A Codex statusline provider using newline-delimited MCP over stdio."""

import json
import sys


URI = "ui://usage-statusline/footer"
TOOL = {
    "name": "statusline",
    "title": "Usage status line",
    "description": "Show context usage and the five-hour and weekly allowance consumed.",
    "inputSchema": {"type": "object", "properties": {}},
    "_meta": {
        "openai/ui": {"entrypoints": [{"type": "statusline", "resourceUri": URI}]}
    },
}


def render(state):
    """Return the UI tree for this resource read's thread."""
    context = state.get("thread", {}).get("usage", {}).get("context", {})
    context_used = context.get("used_percentage")
    context_text = "Context —" if context_used is None else f"Context {context_used:.0f}% used"

    snapshots = state.get("account", {}).get("rate_limits", [])
    snapshot = next((item for item in snapshots if item["limit_id"] == "codex"), None)
    if snapshot is None and len(snapshots) == 1:
        snapshot = snapshots[0]

    windows = {}
    if snapshot is not None:
        for limit in (snapshot.get("primary_limit"), snapshot.get("secondary_limit")):
            if limit is not None:
                windows[limit.get("window_minutes")] = limit["used_percent"]

    def usage_text(label, minutes):
        used = windows.get(minutes)
        return f"{label} —" if used is None else f"{label} {used:.0f}% used"

    children = [
        {"type": "text", "props": {"color": "yellow"}, "children": [context_text]},
        "|",
        {"type": "text", "props": {"color": "cyan"}, "children": [usage_text("5h", 300)]},
        "|",
        {"type": "text", "props": {"color": "magenta"}, "children": [usage_text("7d", 10080)]},
    ]
    return {
        "type": "row",
        "props": {"gap": 1, "rowGap": 0, "wrap": "wrap"},
        "children": children,
    }


def respond(method, params):
    if method == "initialize":
        return {
            "protocolVersion": "2025-06-18",
            "capabilities": {"tools": {}, "resources": {}},
            "serverInfo": {"name": "usage-statusline", "version": "1.0"},
        }
    if method == "ping":
        return {}
    if method == "tools/list":
        return {"tools": [TOOL]}
    if method == "tools/call":
        if params.get("name") != TOOL["name"]:
            raise ValueError("Unknown tool name")
        return {
            "content": [{"type": "text", "text": f"The statusline resource is {URI}."}]
        }
    if method == "resources/list":
        return {
            "resources": [
                {"name": "footer", "uri": URI, "mimeType": "application/json"}
            ]
        }
    if method == "resources/templates/list":
        return {"resourceTemplates": []}
    if method == "resources/read":
        if params.get("uri") != URI:
            raise ValueError("Unknown resource URI")
        state = params.get("_meta", {}).get("com.openai/codex-statusline-state", {})
        return {
            "contents": [
                {
                    "uri": URI,
                    "mimeType": "application/json",
                    "text": json.dumps(render(state), ensure_ascii=False),
                }
            ]
        }
    raise KeyError(method)


def main():
    for line in sys.stdin.buffer:
        reply = {"jsonrpc": "2.0", "id": None}
        try:
            request = json.loads(line)
            if not isinstance(request, dict) or not isinstance(
                request.get("method"), str
            ):
                reply["error"] = {"code": -32600, "message": "Invalid request"}
            elif "id" not in request:
                continue
            else:
                reply["id"] = request["id"]
                reply["result"] = respond(request["method"], request.get("params", {}))
        except json.JSONDecodeError:
            reply["error"] = {"code": -32700, "message": "Parse error"}
        except KeyError:
            reply["error"] = {"code": -32601, "message": "Method not found"}
        except (TypeError, ValueError, AttributeError):
            reply["error"] = {"code": -32602, "message": "Invalid parameters"}
        print(json.dumps(reply), flush=True)


if __name__ == "__main__":
    main()
