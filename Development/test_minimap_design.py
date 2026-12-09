"""Minimap adapter preserves native direct clicks and replaces its menu action."""
from pathlib import Path
import unittest
import xml.etree.ElementTree as ET
from lupa.lua51 import LuaRuntime
class MinimapDesignTests(unittest.TestCase):
    def test_carbonite_minimap_right_click_opens_options_with_native_clicks_preserved(self):
        vm=LuaRuntime(unpack_returned_tuples=True)
        vm.execute('''Nx={NXMiniMapBut={}};local B=Nx.NXMiniMapBut
        B.NXOnClick=function(self,button,down)self.native=button;self.down=down;return 'native'end
        MCR={OpenOptions=function(self)self.opened=(self.opened or 0)+1 end,Text=function(_,en)return en end}
        GameTooltip={SetOwner=function(self,o)self.owner=o end,SetText=function(self,s)self.title=s end,
          AddLine=function(self,s)self.lines=self.lines or{};table.insert(self.lines,s)end,Show=function()end}
        MortoizeCarboniteRevisited=MCR;MCR_NXMiniMapBut={};this=MCR_NXMiniMapBut
        function IsShiftKeyDown()return shift end
        D={enabled=true,Toggle=function(self)self.toggled=(self.toggled or 0)+1 end};MCR.MinimapDock=D''')
        p=Path(__file__).resolve().parents[1]/'Source/ElvUI_CarboniteRevisited/LegacyUI.lua'
        text=p.read_text('utf-8-sig');start=text.index('-- Keep historical commands');end=text.index('local initialize=Nx.NXMiniMapBut.Ini',start)
        dock=(p.parent/'MinimapDock.lua').read_text('utf-8-sig')
        vm.execute('local D=D\n'+dock[dock.index('local nativeClick=Nx.NXMiniMapBut.NXOnClick'):])
        vm.execute('local MCR=MCR\n'+text[start:end])
        xml=ET.fromstring((p.parent/'Legacy/Frames.xml').read_bytes())
        click=next(e.text for e in xml.iter()if e.tag.endswith('OnClick') and e.text and 'NXOnClick' in e.text)
        vm.globals().click=vm.eval('function(button,down)\n'+click+'\nend')
        vm.execute('''local B=Nx.NXMiniMapBut
        click('RightButton');assert(MCR.opened==1 and not B.native)
        assert(B:NXOnClick('LeftButton',true)=='native' and B.native=='LeftButton' and B.down==true)
        B:NXOnClick('MiddleButton',false);assert(B.native=='MiddleButton' and B.down==false)
        B:NXOnEnter();assert(GameTooltip.owner==MCR_NXMiniMapBut and GameTooltip.lines[3]=='Right click: settings')
        assert(GameTooltip.lines[4]=='Shift-left: button dock | Alt-left: Quest tracker')
        shift=true;click('LeftButton');assert(D.toggled==1 and B.native=='MiddleButton')
        assert(GameTooltip.title=="|cff76b8e7Mortoize's|r |cffd7b56dCarbonite Revisited|r")''')

    def test_existing_tools_keep_callbacks_checked_state_and_combat_guard(self):
        vm=LuaRuntime(unpack_returned_tuples=True)
        vm.execute('''local checkbox={Tex='Show Auction Buyout Per Item',Fun=function(owner,item,again)
          assert(owner=='owner' and again==owner);callbackItem=item;callbacks=(callbacks or 0)+1 end,Use='owner',Che1=true,Che=false,ShS=1}
        checkbox.SetChecked=function(self,v)self.Che=v end
        Nx={Men={ChU=function(_,entry)changed=entry end},NXMiniMapBut={Men={Ite1={
          {Tex='Show Map',ShS=1,Fun=function()opened=true end},checkbox,{Tex='Show Info 1 2',Spa=true}}}}}
        MCR={Text=function(_,en)return en end};E={Config_CloseWindow=function()closed=true end}
        function combat()return locked end''')
        p=Path(__file__).resolve().parents[1]/'Source/ElvUI_CarboniteRevisited/LegacyUI.lua'
        text=p.read_text('utf-8-sig');start=text.index('function MCR:LauncherToolsOptions()');end=text.index('local menuUpdate=',start)
        vm.execute('local MCR,E=MCR,E;local function __m(s)return s end\n'+text[start:end])
        vm.execute('''local g=MCR:LauncherToolsOptions();assert(g.inline and g.args.tool1 and g.args.tool2 and not g.args.tool3)
        g.args.tool1.func();assert(opened and closed)
        local toggle=g.args.tool2;assert(not toggle.get());toggle.set(nil,true)
        assert(toggle.get() and callbacks==1 and changed==callbackItem)
        toggle.set(nil,true);assert(callbacks==1)
        locked=true;assert(toggle.disabled());toggle.set(nil,false);assert(toggle.get() and callbacks==1)
        locked=false;toggle.set(nil,false);assert(not toggle.get() and callbacks==2)''')

    def test_native_context_menu_uses_opaque_profile_style_above_workspace(self):
        vm=LuaRuntime(unpack_returned_tuples=True)
        repo=Path(__file__).resolve().parents[1]
        vm.execute((repo/'Development/design_popup_fixture.lua').read_text('utf-8'))
        vm.execute('''local W=getmetatable(UIParent);function W:GetEffectiveScale()return 1 end
        function GetCursorPosition()return 700,500 end
        E=ElvUI[1];E.db.general.fontSize=24;Nx={Men={},NXMiniMapBut={}}
        function Nx:GGO()return{}end
        GameTooltip={SetOwner=function(self,o)self.owner=o end,GetOwner=function(self)return self.owner end,
          SetText=function(self,s)self.text=s end,Show=function(self)self.shown=true end,Hide=function(self)self.shown=false end}
        U={Frame=function(_,f)f:SetTemplate('Default')end,Font=function(_,f)f:FontTemplate(nil,E.db.general.fontSize)end}
        L={EnhanceMenu=function()end};function combat()return false end
        Nx.Men.Upd=function()return 30 end
        local f=CreateFrame('Frame',nil,UIParent);menu={MaF=f,Wid=210,Ite1={}}
        local item={ShS=1,Tex=string.rep('Long caption ',10),Frm=CreateFrame('Frame',nil,f)}
        item.TFS1=item.Frm:CreateFontString();menu.Ite1[1]=item;setmetatable(menu,{__index=Nx.Men})''')
        source=repo/'Source/ElvUI_CarboniteRevisited'
        native=(source/'Legacy/Engine.lua').read_bytes().decode('latin-1')
        vm.execute(native[native.index('function Nx.Men:Ope()'):native.index('function Nx.Com1:OnE1')])
        text=(source/'LegacyUI.lua').read_text('utf-8-sig')
        rect=text[text.index('local function rect'):text.index('function L:Owned')]
        vm.execute('local U,E,L=U,E,L\n'+rect+text[text.index('local menuUpdate='):text.index('local menuMouseDown=')])
        vm.execute('''UIParent:SetSize(800,600);menu:Ope()
        assert(menu.MaF.template=='Default' and menu.MaF.background[4]==1)
        assert(menu.MaF:GetFrameStrata()=='FULLSCREEN_DIALOG' and menu.MaF:GetFrameLevel()==180)
        assert(menu.MaF:GetWidth()==776 and menu.MaF.clamped)
        assert(menu.Ite1[1].TFS1.fontSize==24 and menu.Ite1[1].Frm:GetHeight()==34)
        assert(menu.Ite1[1].TFS1:GetNumPoints()==1)
        local item=menu.Ite1[1];item.Frm:Fire('OnEnter');assert(GameTooltip.shown and GameTooltip.text==item.Tex)
        item.Frm:Fire('OnLeave');assert(not GameTooltip.shown)''')
if __name__=='__main__':unittest.main()
