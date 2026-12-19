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
scripts = {}
for folder, prefix in {
    "server": "/ServerScriptService/DungeonServer/",
    "client": "/StarterPlayer/StarterPlayerScripts/DungeonClient/",
    "shared": "/ReplicatedStorage/DungeonShared/",
}.items():
    for path in (root / "src" / folder).glob("*.luau"):
        name = path.name.split(".")[0]
        kind = {".client": "LocalScript", ".server": "Script"}.get(Path(path.stem).suffix, "ModuleScript")
        scripts[prefix + name] = (kind, path)
assert {k for k, v in nodes.items() if v.get("class") in {"ModuleScript", "Script", "LocalScript"}} == set(scripts)
sources = {}
for key, (kind, path) in scripts.items():
    assert nodes[key].get("class") == kind
    actual = nodes[key].findtext("Properties/string[@name='Source']")
    assert actual == path.read_text(encoding="utf-8"), path
    sources[path.name] = actual
for name in ("Phase01Floor", "Phase01Spawn"):
    assert nodes["/Workspace/" + name].findtext("Properties/bool[@name='Anchored']") == "true"
assert nodes["/Workspace/Phase01Spawn"].get("class") == "SpawnLocation"
print("PASS placement, source parity and anchored test parts", flush=True)

# Exercise actual server wiring through simulated player and remote signals.
fixture = """
local ledger = {}
local task = {spawn=function(fn,...) fn(...) end}
local function event()
    local callbacks = {}
    return {
        Connect = function(_, fn) table.insert(callbacks,fn) end,
        fire = function(...) for _, fn in callbacks do fn(...) end end,
    }
end
local alice, bob = {UserId=71}, {UserId=72}
local players = {PlayerAdded=event(), PlayerRemoving=event(), GetPlayers=function() return {alice,bob} end}
alice.Parent, bob.Parent = players, players
alice.CharacterAdded, bob.CharacterAdded = event(), event()
local storage = {DungeonShared={}}
function storage:FindFirstChild(key) return self[key] end
local serial, clock = 0, 100
local services = {RunService={IsStudio=function() return true end},Players=players, ReplicatedStorage=storage, HttpService={
    GenerateGUID=function() serial+=1; return tostring(serial) end
}}
local Enum = {CreatorType={User=1}}
local game = {GameId=12, PlaceId=123,CreatorType=1,CreatorId=71,GetService=function(_,key) return services[key] end, BindToClose=function() end}
local workspace = {GetServerTimeNow=function() return clock end}
local Random = {new=function() return {NextNumber=function() return 0.95 end} end}
local Instance = {}
function Instance.new(kind)
    local obj = {OnServerEvent=event()}
    function obj:FireClient(player,action,data,...)
        ledger[player] = {action,data,...}
    end
    return setmetatable(obj,{__newindex=function(t,key,value)
        if key=="Parent" then value[t.Name]=t end
        rawset(t,key,value)
    end})
end
local script = {Parent={Lobby=function() end, Appearance=function() end,
    CombatService=function() return {forget=function() end,stop=function() end} end}}
local function require(module) return module end
"""
for name in ("Protocol", "PlayerDataService", "Catalog", "CurrencyService", "Equipment", "CombatConfig", "StatService", "StorageConfig", "SessionStore", "RobloxStore"):
    parent = "storage.DungeonShared" if name == "Protocol" else "script.Parent"
    fixture += f"{parent}.{name} = (function()\n{sources[name+'.luau']}\nend)()\n"
fixture += sources["Bootstrap.server.luau"] + """
assert(storage.DungeonReady.Value==1)
local fire = storage.DungeonSession.OnServerEvent.fire
fire(alice,"Sync")
fire(bob,"Sync")
assert(ledger[alice][2].owner==nil and ledger[bob][2].owner==nil)\nassert(ledger[alice][2].equipped~=ledger[bob][2].equipped)
local foreign = ledger[bob][2].equipped
clock+=1
fire(alice,"Roll")
assert(ledger[alice][2].rolls==1 and ledger[bob][2].rolls==0)
local uid = ledger[alice][2].items[2].uid
for i=1,100 do fire(alice,"Roll") end
clock+=0.5
fire(alice,"Roll")
assert(ledger[alice][1]=="Error")
clock+=0.5
fire(alice,"Equip",foreign,"Weapon")
assert(ledger[alice][1]=="Error")
clock+=0.5
fire(alice,"Equip",uid,"Weapon")
assert(ledger[alice][2].equipped==uid and ledger[alice][2].rolls==1)
players.PlayerRemoving.fire(alice)
players.PlayerAdded.fire(alice)
fire(alice,"Sync")
assert(ledger[alice][2].equipped==uid and #ledger[alice][2].items==2)
local tune = storage.DungeonTuning.OnServerEvent.fire
local before = ledger[bob]
tune(bob,0.25,100,10)
assert(ledger[bob]==before and ledger[alice][1]=="Sync")
tune(alice,0.25,1,10)
assert(ledger[bob][1]=="Tuned" and ledger[alice][1]=="Tuned")
assert(ledger[bob][2].equipped==foreign and #ledger[alice][2].items==2)
clock+=1
fire(alice,"Roll")
assert(ledger[alice][1]=="Error")
clock+=1
tune(alice,0.25,200,10)
fire(alice,"Roll")
assert(ledger[alice][2].rolls==2)
clock+=0.26
fire(alice,"Roll")
assert(ledger[alice][2].rolls==3)
clock+=1
tune(alice,0,1,10)
assert(ledger[alice][1]=="Rejected")
local original=ledger[bob]
clock+=1
tune(bob,"Personal",80,100)
assert(ledger[bob]==original)
fire(alice,"Sync")
local base=ledger[alice][2].stats.damage
assert(base>0)
clock+=1
tune(alice,"Personal",32,3)
assert(ledger[alice][2].stats.damage==base*3 and ledger[alice][4].walkSpeed==32 and ledger[bob]==original)
for _,bad in {{7,1},{81,1},{16,0},{16,101},{0/0,1},{16,math.huge},{"32",2},{32,2,1}} do
    clock+=1
    tune(alice,"Personal",table.unpack(bad))
    assert(ledger[alice][1]=="Rejected")
end
clock+=1
fire(alice,"Sync")
assert(ledger[alice][2].stats.damage==base*3)
clock+=1
tune(alice,"Personal",16,1)
assert(ledger[alice][2].stats.damage==base and ledger[alice][4].walkSpeed==16)
print("PASS personal boosts, owner isolation, bounds and reset")
print("PASS simulated owner, non-owner, private updates and live cooldown")
print("PASS simulated server: private sync, spam, cooldown, ownership, equip, rejoin")
"""
with tempfile.TemporaryDirectory() as temp:
    runner = Path(temp) / "startup.luau"
    runner.write_text(fixture, encoding="utf-8")
    subprocess.run(["luau", str(runner)], check=True)
