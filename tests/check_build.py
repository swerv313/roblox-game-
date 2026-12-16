"""Verify the generated place and run its exact scripts against a minimal local stub."""
from pathlib import Path
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET

root = Path(__file__).resolve().parents[1]
place = ET.parse(sys.argv[1]).getroot()
nodes = {}


def walk(parent, path=""):
    for item in parent.findall("Item"):
        name = item.findtext("Properties/string[@name='Name']")
        key = path + "/" + name
        assert key not in nodes, key
        nodes[key] = item
        walk(item, key)


walk(place)
scripts = {
    "/ReplicatedStorage/DungeonShared/Protocol": ("ModuleScript", "src/shared/Protocol.luau"),
    "/ServerScriptService/DungeonServer/Bootstrap": ("Script", "src/server/Bootstrap.server.luau"),
    "/StarterPlayer/StarterPlayerScripts/DungeonClient/Bootstrap": ("LocalScript", "src/client/Bootstrap.client.luau"),
}
assert {k for k, v in nodes.items() if v.get("class") in {"ModuleScript", "Script", "LocalScript"}} == set(scripts)
sources = []
for key, (kind, path) in scripts.items():
    assert nodes[key].get("class") == kind
    actual = nodes[key].findtext("Properties/string[@name='Source']")
    assert actual == (root / path).read_text(encoding="utf-8"), path
    sources.append(actual)
for name in ("Phase00Floor", "Phase00Spawn"):
    assert nodes["/Workspace/" + name].findtext("Properties/bool[@name='Anchored']") == "true"
assert nodes["/Workspace/Phase00Spawn"].get("class") == "SpawnLocation"
print("PASS placement, source parity and anchored test parts", flush=True)

# Synchronous stub only. It cannot simulate networking, timing or Studio lifecycle.
protocol, server, client = sources
fixture = """
local api = (function()
%s
end)()
local storage = { DungeonShared = { Protocol = api } }
local function require(module) return module end
local game = { GetService = function(_, name)
    assert(name == "ReplicatedStorage")
    return storage
end }
function storage:FindFirstChild(name) return self[name] end
function storage:WaitForChild(name, timeout)
    assert(timeout == 15)
    return self[name]
end
local Instance = {}
function Instance.new(kind)
    assert(kind == "IntValue")
    return setmetatable({IsA = function(_, class) return class == kind end}, {
        __newindex = function(t, k, v)
            if k == "Parent" then v[t.Name] = t end
            rawset(t, k, v)
        end,
    })
end
local function startServer()
%s
end
local function startClient()
%s
end
local function fails(fn, message)
    local ok, err = pcall(fn)
    assert(not ok and string.find(tostring(err), message, 1, true), tostring(err))
end
fails(startClient, "Missing or invalid")
startServer()
assert(storage.DungeonReady.Value == 1)
startClient()
startClient()
fails(startServer, "Duplicate startup")
storage.DungeonReady.Value = 2
fails(startClient, "Protocol mismatch")
print("PASS simulated startup, late client, duplicate, absent and mismatched channel")
""" % (protocol, server, client)
with tempfile.TemporaryDirectory() as temp:
    runner = Path(temp) / "startup.luau"
    runner.write_text(fixture, encoding="utf-8")
    subprocess.run(["luau", str(runner)], check=True)
