"""Actual gathering reader, storage, navigation and Guide workers; native API model.

Synthetic coordinates exercise all source/provenance paths. The old reader is
an independently frozen source oracle, not a second implementation. No client,
SavedVariables file, old installer or private developer input is read.
"""
import os, zipfile
from pathlib import Path
from lupa.lua51 import LuaRuntime, lua_type

HERE = Path(__file__).parent


def machine(reference=False, shipped=False):
    archive = os.environ.get('MCR_RESOURCE_TEST_ARCHIVE')
    source = Path(os.environ.get('MCR_RESOURCE_TEST_SOURCE', HERE.parent/'Source/ElvUI_CarboniteRevisited'))
    def read(name):
        encoding = 'latin1' if name=='Legacy/Engine.lua' else 'utf-8-sig'
        if archive:
            with zipfile.ZipFile(archive) as z:
                return z.read('ElvUI_CarboniteRevisited/'+name).decode(encoding)
        return (source/name).read_text(encoding)
    v = LuaRuntime(unpack_returned_tuples=True)
    v.execute('''
      MCR={ready=true,Fixes={},FarmAtlas={},GatherCatalog={},GatherDatabase={nodes={}}}
      MortoizeCarboniteRevisited=MCR;Nx={Map={MWI={}},Tra={GOp={MapRouteUse=false}},GaI1={H={},M={}}}
      Settings={builtin=true,observedOnly=false,skillFilter=false};Now=100;Clock=0;ClockStep=0
      function GetRealmName()return 'Test realm'end;function GetLocale()return 'enUS'end
      function GetTime()return Now end;function time()return 123 end
      function UnitFactionGroup()return 'Alliance'end
      function debugprofilestop()Clock=Clock+ClockStep;return Clock end
      function MCR:GatherSettings()return Settings end
      Messages={};function MCR:Print(s)Messages[#Messages+1]=s end
      function MCR.Fixes:IsFinite(x)return type(x)=='number'and x==x and x>-math.huge and x<math.huge end
      function Nx:HNTI(x)return x end;function Nx:MNTI(x)return x end
      function Nx:CMXY(x,y)return string.format('%03x%03x',math.floor(x*40.9),math.floor(y*40.9))end
      for _,k in ipairs({'H','M','F','W','S','D','G','T'})do
       MCR.GatherCatalog[k]={}
       for id=1,2 do MCR.GatherCatalog[k][id]={id=id,name=k..id,skill=id==1 and 1 or 450,legacy=k..id,names={}}end
      end
      Map={MWI=Nx.Map.MWI,Tar={},RMI=1,PlX=0,PlY=0,MCRPositionReady=true,MCRMapSampleAt=Now}
      function Nx.Map:GeM()return Map end;function Nx.Map:ITCZ(id)return self.MWI[id].Con end
      function Map:GWP(id,x,y)return id*200+x,y end
      function Map:STXY(id,x,y,label)local t={MaI=id,TMX=x,TMY=y,TaN1=label};self.Tar[#self.Tar+1]=t;return t end
      function Map:CTO(i)self.selected=i end;function Map:GoP()self.focused=true end
      function Seed(maps,n)
       MCRGatherDB=nil;MCRLegacyData={NXGather={NXHerb={},NXMine={},Misc={}}}
       local A=MCR.FarmAtlas;A.mapSourceInfo={};A.farmSources={};A.fishingAreas={};A.mapSources={}
       A.farmNodePoints={};A.farmDropPoints={};MCR.GatherDatabase.nodes={}
       for _,kind in ipairs({'H','M','F','W','S','D','G','T'})do
        A.mapSourceInfo[kind]={};MCR.GatherDatabase.nodes[kind]={}
        for id=1,2 do
         local farm=1000+string.byte(kind)*10+id
         A.farmSources[farm]=kind..id;A.mapSourceInfo[kind][farm]={farm,id==1 and 1 or 450,'Loot '..kind..id}
         if kind=='W'then A.fishingAreas[farm]={kind..id,''}end
        end
       end
       local state=MCR.Gathering:State()
       for m=1,maps do
        Nx.Map.MWI[m]={[1]=1,[4]=m*200,[5]=0,Con=m%2+1,Nam='Zone'..m,Ove1='zone'..m,MaL1=0}
        local records={zone=m};A.mapSources['zone'..m]=records;A.farmNodePoints[m]={};A.farmDropPoints[m]={}
        for _,kind in ipairs({'H','M','F','W','S','D','G','T'})do
         state.observed[kind]=state.observed[kind]or{};state.imported[kind]=state.imported[kind]or{}
         state.observed[kind][m]={};state.imported[kind][m]={};MCR.GatherDatabase.nodes[kind][m]={}
         local category=kind=='H'and'NXHerb'or kind=='M'and'NXMine'or(kind=='G'or kind=='T')and'Misc'
         if category then MCRLegacyData.NXGather[category][m]=MCRLegacyData.NXGather[category][m]or{}end
         local fields={};if kind=='W'then records[kind]={}end
         for id=1,2 do
          local farm=1000+string.byte(kind)*10+id
          state.observed[kind][m][id]={};state.imported[kind][m][id]={};MCR.GatherDatabase.nodes[kind][m][id]={}
          local legacy={};if category then MCRLegacyData.NXGather[category][m][kind..id]=legacy end
          for p=1,n do
           local delta=p%200/100
           state.observed[kind][m][id][p]={x=10+delta,y=11+id}
           legacy[p]=Nx:CMXY(20+delta,21+id)
           state.imported[kind][m][id][(3000+p%200)*10000+3100+id]=true
           MCR.GatherDatabase.nodes[kind][m][id][p]=((4000+p%200)*10000+4100+id)*8+3
          end
          if kind=='W'then
           records[kind][#records[kind]+1]=farm
           A.fishingAreas[farm][2]=A.fishingAreas[farm][2]..('zone%d,5500,%d;'):format(m,5600+id)
          else fields[#fields+1]=('%d,5000,%d'):format(farm,5100+id)end
          local pool=kind=='D'and A.farmDropPoints[m]or A.farmNodePoints[m]
          pool[kind=='S'and-farm or farm]=string.format('%04x%04x%04x%04x',6000,6100+id,6050,6150+id)
         end
         if kind~='W'then records[kind]=table.concat(fields,';')end
        end
       end
       MCR.Resources.catalog=nil;MCR.Gathering.revision=1;MCR.Gathering.skills={H=450,M=450,F=450,W=450,S=450,G=450}
      end
    ''')
    if shipped:
        for name in ['Database/FarmSites.lua','Database/FishingAreas.lua','Database/GatherSnapshot.lua']:
            v.execute(read(name),name='@'+name)
        # Exact shipped map IDs/names/textures/coordinates. The native startup's
        # continent/calibration availability is modelled, not a live Map:InT1.
        engine=read('Legacy/Engine.lua');start=engine.index('Map.BXO=');stop=engine.index('\nMap.',engine.index('Map.MWI=')+1)
        v.execute('local Map=Nx.Map;'+engine[start:stop],name='@Legacy/Engine.lua:MWI')
        v.execute('''Map.MWI=Nx.Map.MWI;MCRLegacyData={NXGather={NXHerb={},NXMine={},Misc={}}}
          for id,info in pairs(Nx.Map.MWI)do if type(info)=='table'then
           info.Con=info.Con or 1;info[4]=info[4]or 0;info[5]=info[5]or 0
          end end
        ''')
    v.execute(read('Gathering/Store.lua'), name='@Gathering/Store.lua')
    # Counts wrap the actual pure helpers before the reader captures its owners.
    v.execute('''DecodeCounts={legacy=0,imported=0,builtin=0,valid=0}
      for field,counter in pairs({Decode='legacy',DecodeGatherMate='imported',DecodeBuiltIn='builtin',Valid='valid'})do
       local old=MCR.Gathering[field]
       MCR.Gathering[field]=function(self,...)DecodeCounts[counter]=DecodeCounts[counter]+1;return old(self,...)end
      end
      function MCR.Gathering:ReadSkills()self.skills={H=1,M=1,F=1,W=1,S=1,G=1}end
    ''')
    reader = (HERE/'tests/resources_s43_before.lua').read_text('utf-8-sig') if reference else read('Gathering/Resources.lua')
    v.execute(reader, name='@Gathering/Resources.lua')
    fixes = read('CoreFixes.lua')
    a = fixes.index('local Areas={questCache=')
    b = fixes.index('function Areas:Quest(', a)
    v.execute('local MCR=MortoizeCarboniteRevisited;local Fixes=MCR.Fixes;'+fixes[a:b], name='@CoreFixes.lua:Areas')
    v.execute(read('Gathering/FarmNavigation.lua'), name='@Gathering/FarmNavigation.lua')
    guide = read('Guide.lua')
    v.execute(guide[:guide.index('-- Decode the original service data')]+guide[guide.index('function G:Cancel('):guide.index('function G:Navigate(guide,row)')], name='@Guide.lua:workers')
    v.execute('''
      function MCR.Guide:Status(guide,text)guide.MCRGuideStatus=text end
      function Collect(kind,key,options)
       local result={};MCR.FarmAtlas:VisitResources(kind,key,function(p)result[#result+1]=p end,options);return result
      end
      function GuideFor(kind,key)
       return {Map=Map,EdB={GetText=function()return 'search'end},SAC=true,Li2={},
        MCRGuideCategory={MCRResourceKind=kind,MCRResourceKey=key},MCRGuideRows={{mapID=1},{mapID=2}}}
      end
      function FinishGuide(g)
       local ticks=0;while g.MCRGuideJob do ticks=ticks+1;assert(ticks<20000,'guide did not finish');MCR.Guide:Step(g)end
       return MCR.Navigation:GetActive(MCR.Guide.owner),ticks
      end
    ''')
    return v


def plain(value):
    if lua_type(value) == 'table':
        return {str(k): plain(v) for k, v in value.items()}
    return value
