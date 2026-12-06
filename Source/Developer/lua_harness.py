"""Shared Lua 5.1 host for deterministic addon tests; never starts a WoW client."""
import ast
from pathlib import Path
import sys

ROOT=Path(__file__).resolve().parent.parent
ADDON=ROOT/'ElvUI_CarboniteRevisited'
sys.path.insert(0,str(ROOT/'ui_work/test_deps'))
from lupa.lua51 import LuaRuntime

def runtime(load_snapshot=False):
    """Load the real addon engine with explicit simulated client API boundaries."""
    tree=ast.parse((ROOT/'carbonite_work/test_addon.py').read_text())
    prelude=next(node.value.args[0].value for node in tree.body
        if isinstance(node,ast.Expr) and isinstance(node.value,ast.Call)
        and isinstance(node.value.func,ast.Attribute) and node.value.func.attr=='execute')
    lua=LuaRuntime(encoding=None,unpack_returned_tuples=True)
    lua.execute(prelude)
    lua.execute((ADDON/'Bootstrap.lua').read_bytes(),b'ElvUI_CarboniteRevisited',lua.table())
    for relative in ['Legacy/Localization.lua','Legacy/Engine.lua']:
        lua.execute((ADDON/relative).read_bytes(),name=relative)
    if load_snapshot:
        for relative in ['Database/QuestieSnapshot.lua','Compat/FactionIds.lua','Database/Provider.lua']:
            lua.execute((ADDON/relative).read_bytes(),name=relative)
    lua.execute(b'MCR=MortoizeCarboniteRevisited')
    return lua

if __name__=='__main__':
    lua=runtime()
    print('Mine catalogue:',[(key,entry[3]) for key,entry in lua.globals().Nx.GaI1[b'M'].items()])
    print('Remapping:',[(category,dict(entries.items())) for category,entries in lua.globals().Nx.GaR.items()])
    print('Map tables:',[(key, str(type(value))) for key,value in lua.globals().Nx.Map.items() if not callable(value)][:22])
