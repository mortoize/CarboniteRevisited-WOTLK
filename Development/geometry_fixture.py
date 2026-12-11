"""Actual static farm area/Render/Refresh chain with capability-shaped native map."""
import os,zipfile
from pathlib import Path
from resource_fixture import machine,plain
HERE=Path(__file__).parent

def game(reference=False,shipped=False):
    v=machine(shipped=shipped)
    if reference:text=(HERE/'tests/display_s44_before.lua').read_text('utf-8-sig')
    elif os.environ.get('MCR_RESOURCE_TEST_ARCHIVE'):
        with zipfile.ZipFile(os.environ['MCR_RESOURCE_TEST_ARCHIVE'])as z:text=z.read('ElvUI_CarboniteRevisited/Gathering/Display.lua').decode('utf-8-sig')
    else:text=(Path(os.environ.get('MCR_RESOURCE_TEST_SOURCE',HERE.parent/'Source/ElvUI_CarboniteRevisited'))/'Gathering/Display.lua').read_text('utf-8-sig')
    v.execute('''
      Builds=0;NativeBuild=MCR.Areas.Build
      CountedBuild=function(self,points)Builds=Builds+1;return NativeBuild(self,points)end
      MCR.Areas.Build=CountedBuild
      function GetNumSkillLines()return 0 end;function GetSpellInfo(id)return tostring(id)end
      function Copy(t)if type(t)~='table'then return t end;local o={};for k,v in pairs(t)do o[k]=Copy(v)end;return o end
      function DrawBook(mapID)
       local out={pins={},areas={}}
       MCR.Gathering:DrawFarmMap(mapID or 1,Settings,function(kind,id,x,y,tip,alpha,entry,detail,area)
        out.pins[#out.pins+1]={kind=kind,id=id,x=x,y=y,tip=tip,alpha=alpha,name=entry.name,detail=detail,area=area}
       end,function(region,tip)out.areas[#out.areas+1]={region=region,tip=tip};if AreaHook then AreaHook(region)end end)
       return out
      end
      Map.GOp={MapIconGatherAtScale=0};Guide={Map=Map,ShF={}};Map.Gui=Guide;Nx.Map.Map1={Map}
      function Guide:UMI1()MCR.Gathering:Render(self)end
      function Map:GCMI()return self.RMI end
      function Map:IIT()self.Icons={}end;function Map:SITC()end;function Map:SITAS()end
      function Map:AIP(_,x,y,_,texture)
       local icon={x=x,y=y,texture=texture};self.Icons[#self.Icons+1]=icon
       icon.tex={SetVertexColor=function(_,r,g,b,a)icon.rgba={r,g,b,a}end};return icon
      end
      function Map:SIT(icon,tip)icon.tip=tip end
      function RenderBook()
       MCR.Gathering:Render(Guide);local out={pins={},areas=Copy(Map.MCRGatherAreas)}
       for _,icon in ipairs(Map.Icons or {})do local p={};for k,v in pairs(icon)do if k~='tex'then p[k]=Copy(v)end end;out.pins[#out.pins+1]=p end
       return out
      end
      function Sources(count,baseCount,packedCount,spread)
       local A=MCR.FarmAtlas;local fields={};Settings.showS=true;Settings.showD=false
       A.farmNodePoints[1]={}
       for id=1,count do
        A.mapSourceInfo.S[id]={id,0,''};A.farmSources[id]='Creature'..id
        for i=1,baseCount do fields[#fields+1]=('%d,1000,1000'):format(id)end
        local packed={};for i=1,packedCount do
         local x=spread and 50+math.floor((i-1)/64)*150 or 1000
         local y=spread and 50+(i-1)%64*150 or 1000
         packed[#packed+1]=('%04x%04x'):format(x,y)
        end
        A.farmNodePoints[1][-id]=table.concat(packed)
       end
       A.mapSources.zone1.S=table.concat(fields,';')
      end
    ''')
    v.execute(text[:text.index('local updateIcons=')],name='@Gathering/Display.lua:draw/render/refresh')
    if not shipped:
        v.execute('''Seed(2,3);Settings.mode='custom';Settings.showS=true;Settings.showD=true
          MCR.GatherLegacyIDs={H={H1=1,H2=2},M={M1=1,M2=2}}
        ''')
    return v
