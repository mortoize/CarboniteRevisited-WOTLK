"""Real provider, own CoreFixes, Guide render/hooks and native NPC navigation."""
from pathlib import Path
from rebuild_fixture import game as rebuild_game,data,plain
HERE=Path(__file__).parent
def game(reference=False):
 v=rebuild_game(reference='quest_provider_s51_before.lua'if reference else False,native_fixes=True)
 if reference:v.execute((HERE/'tests/quest_givers_s51_before.lua').read_bytes(),name='@frozen-QuestGivers.lua')
 v.execute(b'''
  function Widget()
   local w={enabled=true,shown=true,anchors={}}
   function w:Enable()self.enabled=true end;function w:Disable()self.enabled=false end
   function w:Show()self.shown=true end;function w:Hide()self.shown=false end
   function w:SetText(value)self.text=value end
   function w:SetAllPoints(parent)self.allPoints=parent end
   function w:SetJustifyH(value)self.justifyH=value end;function w:SetJustifyV(value)self.justifyV=value end
   function w:ClearAllPoints()self.anchors={}end
   function w:SetPoint(...)self.anchors[#self.anchors+1]={...}end
   function w:SetWidth(value)self.width=value end;function w:SetHeight(value)self.height=value end
   function w:HookScript(name,fn)self.hooks=self.hooks or{};local hooks=self.hooks[name]or{};self.hooks[name]=hooks;hooks[#hooks+1]=fn end
   function w:Fire(name,...)for _,fn in ipairs(self.hooks and self.hooks[name]or{})do fn(self,...)end end
   return w
  end
  MCR.UI={}
  function MCR.UI:NewButton(parent,text,callback)local w=Widget();w.text=text;w.callback=callback;return w end
  function MCR.UI:Label(parent,text)local w=Widget();w.text=text;return w end
  function MCR:Print(text)self.lastPrint=text end
  MCR.Gathering={revision=0,skills={}};MCR.FarmAtlas={}
  Nx.Tra={GOp={MapRouteUse=false}}
  player.RMI=2;Nx.MITN1[2]=2;player.MWI=Nx.Map.MWI;player.Tar={};player.MCRPositionReady=true
  player.MCRMapSampleAt=GetTime();player.MCRDistanceKnown=true;player.TrD=0;player.TDY=0
  for id,m in pairs(Nx.Map.MWI)do m.Ove1=m.Nam;m[1]=100;m[4]=0;m[5]=0 end
  function player:GWP(_,x,y)return x,y end
  function player:STXY(id,x,y,name)
   self.setCalls=(self.setCalls or 0)+1;local target={MaI=id,TMX=x,TMY=y,TaN1=name}
   self.Tar[#self.Tar+1]=target;return target
  end
  function player:CTO(index)
   if index<0 then index=#self.Tar end
   local target=table.remove(self.Tar,index);if target then table.insert(self.Tar,1,target)end
  end
  function player:GoP()self.goCalls=(self.goCalls or 0)+1 end
  function Nx.Map:ITCZ()return 1 end
  Nx.Map.Gui={}
  local C=Nx.Map.Gui
  function C:UpL1()end;function C:ISF2()return false end;function C:ASF()end;function C:CSF()end
  function C:Upd()self.legacyUpdates=(self.legacyUpdates or 0)+1 end
  function C:OLED()end;function C:Bac()end
 ''')
 v.execute(data('Gathering/FarmNavigation.lua'),name='@Gathering/FarmNavigation.lua')
 v.execute((HERE/'tests/quest_guide_s51_before.lua').read_bytes()if reference else data('Guide.lua'),name='@Guide.lua')
 v.execute(b'''
  Guide=setmetatable({Map=player,MCRGuideCategory={Nam='Available Quests'},MCRGuideFilter='@quests',SAC=true}, {__index=Nx.Map.Gui})
  Guide.EdB={text=''};function Guide.EdB:GetText()return self.text end
  Guide.Win1={Frm=Widget(),shown=true};function Guide.Win1:SeT(text)self.title=text end
  function Guide.Win1:Show(value)self.shown=value end;function Guide.Win1:IsShown()return self.shown end
  function Guide:GHF()return 0 end
  Guide.Li2={Col={},Frm=Widget(),items={}}
  for i=1,5 do Guide.Li2.Col[i]={FSt=Widget()}end
  function Guide.Li2:Emp()self.items={};self.Sel=nil end
  function Guide.Li2:ItA(index)self.current=index;self.items[index]={cells={}}end
  function Guide.Li2:ItS(column,text)self.items[self.current].cells[column]=text end
  function Guide.Li2:ISB(kind,flag,icon,tooltip)local row=self.items[self.current];row.kind=kind;row.flag=flag;row.icon=icon;row.tooltip=tooltip end
  function Guide.Li2:Upd()self.updates=(self.updates or 0)+1 end
  player.Gui=Guide
  function GuideBook()
   local columns={};for i,c in ipairs(Guide.Li2.Col)do columns[i]=c.FSt.text end
   return {rows=Guide.MCRGuideRows,items=Guide.Li2.items,columns=columns,title=Guide.Win1.title,status=Guide.MCRGuideStatus,
    selected=Guide.MCRGuideSelected and Guide.MCRGuideSelected.key,count=Guide.MCRQuestCount,
    nearest=Guide.MCRGuideUI.nearest.enabled,selectedEnabled=Guide.MCRGuideUI.selected.enabled}
  end
  function StepGuide(ticks)
   for i=1,ticks do testTime=testTime+.016;player.MCRMapSampleAt=testTime;Guide.Win1.Frm:Fire('OnUpdate',.016)end
  end
  function HasQuest(rows,id)for _,row in ipairs(rows or{})do if row.questID==id then return true end end;return false end
 ''')
 return v
