"""Portable provider fixture with exact shipped legacy wire decoders.

Native map and API inputs are deterministic models. No historical archives,
developer tree, UI renderer, or installed client is needed.
"""
from pathlib import Path
from lupa.lua51 import LuaRuntime

ROOT=Path(__file__).resolve().parents[1]
SOURCE=ROOT/'Source/ElvUI_CarboniteRevisited'

def setup(faction=b'Alliance'):
    l=LuaRuntime(encoding=None,unpack_returned_tuples=True)
    l.globals().FACTION=faction
    l.execute(br'''
      MCR={ready=true};MortoizeCarboniteRevisited=MCR;Nx={Que={QId1={}},Map={NTMI={},MWI={}},MITN1={[4003]=2}}
      player={RMI=4003,PlX=42,PlY=60};testTime=10;liveLog={};serverComplete={};knownSpells={}
      function GetTime()return testTime end;function GetLocale()return 'enUS'end
      function UnitFactionGroup()return FACTION end
      function UnitRace()local r=FACTION=='Horde'and'Orc'or'Human';return r,r end
      function UnitClass()return 'Death Knight','DEATHKNIGHT'end;function UnitLevel()return 80 end
      function GetNumQuestLogEntries()return #liveLog end
      function GetQuestLogTitle(i)return 'Quest',1,nil,nil,false,false,0,nil,liveLog[i]end
      function GetNumQuestLeaderBoards()return 0 end
      function GetQuestsCompleted(t)for id,v in pairs(serverComplete)do t[id]=v end end
      function QueryQuestsCompleted()end
      function GetItemCount()return 0 end
      function IsSpellKnown(id)return knownSpells[id]end
      function GetNumSkillLines()return 0 end;function GetNumFactions()return 0 end
      function GetSpellInfo(id)return tostring(id)end
      function GetNumBattlefieldVehicles()return 0 end
      function Nx.Map:GeM()return player end;function Nx.Map:GWP(_,x,y)return x,y end
      for zone=0,255 do Nx.Map.NTMI[zone]=zone;Nx.Map.MWI[zone]={Con=1,Nam='zone'..zone}end
      function CreateFrame()local f={}
       function f:Hide()self.hidden=true end;function f:Show()self.hidden=false end
       function f:RegisterEvent()end;function f:SetScript(k,v)self[k]=v end
       function f:Fire(k,...)if self[k]then return self[k](self,...)end end
       return f
      end
      bit={};function bit.band(a,b)
       local result,power=0,1
       while a>0 and b>0 do
        if a%2==1 and b%2==1 then result=result+power end
        a=math.floor(a/2);b=math.floor(b/2);power=power*2
       end;return result
      end
      strbyte=string.byte;strsub=string.sub;floor=math.floor
    ''')
    engine=(SOURCE/'Legacy/Engine.lua').read_bytes()
    for name in ['Unp','UnO','ULPO','ULPR','ULR','GOP']:
        start=engine.index(('function Nx.Que:'+name+'(').encode())
        end=engine.index(b'\nfunction ',start)
        l.execute(engine[start:end],name='@Legacy/Engine.lua:'+name)
    for name in ['Database/QuestieSnapshot.lua','Database/QuestGiverSnapshot.lua','Compat/FactionIds.lua','Database/Provider.lua','QuestGivers.lua']:
        l.execute((SOURCE/name).read_bytes(),name='@'+name)
    l.execute(b'db=MCR.Database;keys=MCR.QuestieKeys;records=MCR.QuestieRecords;db:Prepare(Nx)')
    return l
