"""Exercise localized Carbonite captions through the real legacy option builder."""
import ast,unittest
from pathlib import Path
from lupa.lua51 import LuaRuntime

ROOT=Path(__file__).resolve().parents[1]
ADDON=ROOT/'Source/ElvUI_CarboniteRevisited'

def setup():
 # Reuse the published synthetic frame primitives, without historical ZIPs or
 # untracked local Python helpers. Production option/legacy bodies are real.
 tree=ast.parse((ROOT/'Source/Developer/test_addon.py').read_text('utf-8-sig'))
 prelude=next(n.value.args[0].value for n in tree.body if isinstance(n,ast.Expr)and isinstance(n.value,ast.Call)and isinstance(n.value.func,ast.Attribute)and n.value.func.attr=='execute')
 v=LuaRuntime(encoding=None,unpack_returned_tuples=True);v.execute(prelude);namespace=v.table()
 for name in ['Bootstrap.lua','Legacy/Localization.lua','Legacy/Engine.lua','CoreFixes.lua','Database/MapDimensions.lua','MapRuntime.lua']:
  v.execute((ADDON/name).read_bytes(),b'ElvUI_CarboniteRevisited',namespace)
 v.execute(b'MCR=MortoizeCarboniteRevisited;Nx.Com.ClN={[1]="WARRIOR"};Nx.Map.MWI[14154]={1002/25600,100,200,100,200}')
 for name in ['social_window_setup.lua','revamp_widgets.lua']:v.execute((ROOT/'Development/tests'/name).read_bytes())
 v.execute(b'''
 local create=CreateFrame
 function CreateFrame(...)local f=create(...);f.events={};function f:RegisterEvent(event)self.events[event]=true end;return f end
 MCR.E.Options={args={}};MCR.GatherOptions=function()return{type='group',name='Gathering',args={}}end
 ''')
 for name in ['Integration.lua','UIStyle.lua','MinimapDock.lua']:v.execute((ADDON/name).read_bytes(),name=name)
 return v

class CarboniteLocaleSafetyTests(unittest.TestCase):
 def test_profile_migration_uses_saved_choice_before_elvui_defaults(self):
  for old,expected in [(None,b'auto'),(b'hu',b'huHU'),(b'en',b'enUS')]:
   with self.subTest(original=old):
    v=setup()
    for name in ['MortoizeLocale.lua','MortoizeMessages.lua','MortoizeGuide.lua','MortoizeLocaleBridge.lua']:
     v.execute((ADDON/name).read_bytes(),b'ElvUI_CarboniteRevisited',v.table())
    v.globals().old=old
    v.execute(b'''
    local L=MCR.DocumentationLocale
    function GetRealmName()return 'Realm'end
    function UnitName()return nil end
    ElvDB={profileKeys={['Character - Realm']='Custom'},profiles={Custom={carboniteRevisited={helpLanguage=old}}}}
    L.savedEvents:GetScript('OnEvent')(nil,'ADDON_LOADED',L.addon)
    before=_G[L.storageKey]
    ElvDB.profiles.Custom.carboniteRevisited.helpLanguage='hu'
    function UnitName()return 'Character'end
    L.events:GetScript('OnEvent')(nil,'PLAYER_LOGIN')
    ''')
    self.assertIsNone(v.eval(b'before'))
    self.assertEqual(v.eval(b'MCR.DocumentationLocale:Selection()'),expected)
 def test_localized_options_preserve_reset_confirmations_and_native_identifiers(self):
  v=setup()
  for name in ['MortoizeLocale.lua','MortoizeMessages.lua','MortoizeGuide.lua','MortoizeLocaleBridge.lua']:
   v.execute((ADDON/name).read_bytes(),b'ElvUI_CarboniteRevisited',v.table())
  v.execute(b'''
  local L=MCR.DocumentationLocale;L.savedReady=true
  original={};for _,category in ipairs(Nx.OpD)do
   for _,entry in ipairs(category)do if type(entry)=='table'then original[entry]={N=entry.N,V=entry.V,F=entry.F}end end
  end
  function collect(args,out)
   for _,node in pairs(args)do
    if node.type=='execute'and node.confirm then out[#out+1]=node end
    if node.args then collect(node.args,out)end
   end
  end
  ''')
  for code in ['enUS','huHU','deDE','frFR','esES','esMX','ruRU','koKR','zhCN','zhTW']:
   with self.subTest(locale=code):
    v.globals().code=code.encode()
    v.execute(b'''
    assert(MCR.DocumentationLocale:SetSelection(code));MCR:BuildOptions()
    confirmations={};collect(MCR.E.Options.args.carboniteRevisited.args,confirmations)
    for entry,old in pairs(original)do
     assert(entry.N==old.N and entry.V==old.V and entry.F==old.F,'translation changed native option identity')
    end
    ''')
    self.assertGreaterEqual(v.eval(b'#confirmations'),3)
    # Each destructive legacy action remains behind its original confirmation,
    # and its presentation callback resolves the selected language independently.
    v.execute(b'''
    local found=0
    for _,node in ipairs(confirmations)do
     local label=type(node.name)=='function'and node.name()or node.name
     for entry in pairs(original)do
      if entry.F and entry.N:find('Reset')and label==MCR.DocumentationLocale:Source(entry.N)then found=found+1 end
     end
    end
    assert(found==3,'a localized reset action lost its confirmation or caption')
    ''')

if __name__=='__main__':unittest.main()
