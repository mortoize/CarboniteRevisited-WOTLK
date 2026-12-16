"""Native controls, actual dock and ElvUI hide/restore on both real engines."""
from pathlib import Path
import os,zipfile,importlib,unittest
ROOT=Path(__file__).resolve().parents[1]
def data(name):
 archive=os.environ.get('MCR_SERVICES_TEST_ARCHIVE')
 if archive:
  with zipfile.ZipFile(archive)as z:return z.read('ElvUI_CarboniteRevisited/'+name)
 return (ROOT/'Source/ElvUI_CarboniteRevisited'/name).read_bytes()
def game(engine):
 v=importlib.import_module('lupa.'+engine).LuaRuntime(encoding=None,unpack_returned_tuples=True)
 for name in ['design_popup_fixture.lua','minimap_services_fixture.lua']:v.execute((ROOT/'Development'/name).read_bytes())
 v.execute(data('MinimapDock.lua'));return v
class NativeServiceTests(unittest.TestCase):
 def test_header_tracking_dropdown_difficulty_events_and_collapsed_tray(self):
  for engine in ('lua51','luajit21'):
   v=game(engine);v.execute(b'''ElvUIKill(MiniMapTracking);Nx.Map.Doc:MOI();Tick()
    local D=MCR.MinimapDock
    assert(MiniMapTracking:IsVisible()and MiniMapTracking:GetParent()==D.frame)
    assert(D.items[MiniMapInstanceDifficulty]and not MiniMapInstanceDifficulty:IsShown())
    assert(MiniMapTrackingButton.events.MINIMAP_UPDATE_TRACKING)
    MiniMapTrackingButton:Fire('OnClick');MiniMapTrackingButton:Fire('OnEvent')
    assert(DropdownOpened==1 and TrackingUpdates==1)
    InInstance=true;MiniMapInstanceDifficulty:Fire('OnEvent');assert(MiniMapInstanceDifficulty:IsVisible())
    assert(D.items[MiniMapTracking].target.x~=D.items[MiniMapInstanceDifficulty].target.x)
    D:Toggle();assert(not D.tray:IsShown()and MiniMapTracking:IsVisible()and MiniMapInstanceDifficulty:IsVisible())
    InInstance=false;MiniMapInstanceDifficulty:Fire('OnEvent');assert(not MiniMapInstanceDifficulty:IsShown())
    ElvUIKill(MiniMapTracking);assert(MiniMapTracking:IsVisible())
    assert(MiniMapTrackingButton.events.MINIMAP_UPDATE_TRACKING)''')
 def test_combat_profile_and_native_owner_handover_preserve_anchors_and_visibility(self):
  for engine in ('lua51','luajit21'):
   v=game(engine);v.execute(b'''MiniMapTracking:SetPoint('BOTTOMRIGHT',Minimap,'BOTTOMRIGHT',7,8)
    ElvUIKill(MiniMapTracking);Nx.Map.Doc:MOI();Tick()
    local D=MCR.MinimapDock;local before=D.items[MiniMapTracking].target
    Locked=true;ElvUIKill(MiniMapTracking);InInstance=true;MiniMapInstanceDifficulty:Fire('OnEvent')
    Tick();assert(D.items[MiniMapTracking].target==before and D.dirty)
    Locked=false;Tick();assert(MiniMapTracking:IsVisible())
    Options.MapMMButOwn=false;D.dirty=true;Tick()
    assert(MiniMapTracking:GetParent()==MCR.E.HiddenFrame and not MiniMapTracking:IsShown())
    assert(MiniMapTracking:GetNumPoints()==2 and MiniMapTracking:GetScale()==.9)
    assert(MiniMapInstanceDifficulty:IsShown()and MiniMapInstanceDifficulty:GetParent()==Minimap)
    Settings={dockExpanded=false};Options.MapMMButOwn=true;Tick()
    assert(MiniMapTracking:IsVisible()and not D.tray:IsShown())
    MiniMapInstanceDifficulty:ClearAllPoints();MiniMapInstanceDifficulty:SetPoint('TOPRIGHT',Minimap,'TOPRIGHT',2,3)
    MiniMapInstanceDifficulty:SetScale(.7)
    Options.MapMMButOwn=false;D.dirty=true;Tick()
    local point,parent,relative,x,y=MiniMapInstanceDifficulty:GetPoint()
    assert(point=='TOPRIGHT'and parent==Minimap and x==2 and y==3 and MiniMapInstanceDifficulty:GetScale()==.7)''')
 def test_late_clock_and_elvui_refresh_keep_independent_header_and_restore(self):
  for engine in ('lua51','luajit21'):
   v=game(engine);v.execute(b'''Nx.Map.Doc:MOI();local clock=Clock();Tick()
    local D=MCR.MinimapDock;assert(clock:IsVisible()and clock:GetParent()==D.frame)
    D:Toggle();ElvUIKill(clock);assert(clock:IsVisible()and not D.tray:IsShown())
    clock:Fire('OnClick');assert(ClockClicked)
    Options.MapMMButOwn=false;D.dirty=true;Tick()
    assert(not clock:IsShown()and clock:GetParent()==MCR.E.HiddenFrame and clock:GetWidth()==56)
    assert(clock:GetScale()==.9 and clock:GetNumPoints()==1)''')
if __name__=='__main__':unittest.main(verbosity=2)
