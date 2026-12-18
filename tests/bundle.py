"""Bundle repository files so the standalone Luau runner needs no file I/O."""
from pathlib import Path
import sys

def literal(s):
    fence = "="
    while f"]{fence}]" in s:
        fence += "="
    return f"[{fence}[\n{s}]{fence}]"

print("local sources = {")
for path in sorted(Path("src").glob("*.lua")):
    print(f"[ {literal(path.name)} ] = {literal(path.read_text(encoding='utf-8'))},")
print("}")
print("""
local base = getfenv()
local env = setmetatable({math=table.clone(math), os=table.clone(os)}, {__index=base})
function env.load(s, label)
    local chunk, err = loadstring(s, label)
    if chunk then setfenv(chunk, env) end
    return chunk, err
end
function env.dofile(name)
    return assert(env.load(assert(sources[name], name), "@"..name))()
end
env.io = {open=function(name)
    return {read=function(_, mode)
        assert(mode=="*a")
        return assert(sources[name], name)
    end}
end}
for name, source in pairs(sources) do
    assert(env.load(source, "@"..name))
end
""")
suite = Path(sys.argv[1])
print(f'return assert(env.load({literal(suite.read_text(encoding="utf-8"))}, "@{suite.name}"))()')
