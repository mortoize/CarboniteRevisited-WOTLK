local checks=0
local function check(v,m) checks=checks+1;assert(v,m) end
local P=MCR.Punks;P:Settings().ttl=180;testTime=2000;Nx.IBG=false
function IsInInstance() return false,'none' end
function GetZonePVPInfo() return 'contested' end
local fighting=false
function InCombatLockdown() return fighting end
local names={target='Zulu',mouseover='Alpha',focus='Beta',targettarget='bob',focustarget='Bob'}
local ids={target='0x0000000000000101',mouseover='0x0000000000000102',focus='0x0000000000000103',targettarget='0x0000000000000104',focustarget='0x0000000000000105'}
function UnitName(unit) return names[unit] end
function UnitGUID(unit) return ids[unit] end
function UnitIsPlayer(unit) return names[unit]~=nil end
function UnitIsVisible() return true end
function UnitFactionGroup(unit) return unit=='player' and 'Alliance' or 'Horde' end
local classCalls=0
function GetPlayerInfoByGUID(guid) classCalls=classCalls+1;if guid==ids.target then return 'Mage','MAGE' end end
local ranges={target={5,10},mouseover={10,20},focus={10,20},targettarget={10,20},focustarget={10,20}}
function LibStub(name) if name=='LibRangeCheck-2.0' then return {GetRange=function(_,unit) return unpack(ranges[unit]) end} end end
Nx.Soc.PuA={};local hud=Nx.Soc.PHUD;hud.Pun={}
for _,name in ipairs({'Zulu','Alpha','Beta','bob','Bob','Unknown'}) do
 Nx.Soc.PuA[name]={Tim1=2000,CiT=2000,MId=4001,X=50,Y=50,DrD1=0,Lvl=80,MCRFirstSeen=name=='bob' and 10 or 20}
end
P:SortHUD()
check(table.concat(hud.Pun,',')=='Zulu,Alpha,Beta,bob,Bob,Unknown','range bracket, ABC and first detection ordering; unknown is last')
check(Nx.Soc.PuA.Zulu.Cla=='Mage','GUID class is populated without clicking or targeting API calls')
check(classCalls==5,'one native class lookup per observed unresolved GUID')
P:SortHUD();check(classCalls==5,'unresolved class retries are throttled')
for i=1,5 do testTime=testTime+5;P:SortHUD() end
check(classCalls==13,'unknown class retry budget is bounded at three per GUID')
GetPlayerInfoByGUID=function() error('unavailable client data') end
Nx.Soc.PuA.Unknown.MCRGuid='0x0000000000000199';P:Classify('0x0000000000000199','Unknown')
check(not Nx.Soc.PuA.Unknown.Cla,'class lookup failure stays unknown without propagating an error')
local previous=classCalls
P:Settings().enabled=false;P:SortHUD();check(classCalls==previous,'disabled detection does no sorting lookups');P:Settings().enabled=true
local changes=0
local function region() return {SetText=function(self,t) self.text=t end,SetWidth=function(self,v) self.width=v end,SetHeight=function(self,v) self.height=v end} end
hud.But1={};hud.NuB=5;hud.NBU=0;hud.Cha=true
for i=1,30 do
 local b={NXFStr=region(),tex={SetVertexColor=function() end}}
 b.ClearAllPoints=function() check(not fighting,'protected geometry deferred in combat');changes=changes+1 end
 b.SetPoint=function(self,...) self.point={...} end
 b.SetWidth=function(self,v) self.width=v end;b.SetHeight=function(self,v) self.height=v end
 b.SetAttribute=function() check(not fighting,'target binding remains combat-safe') end
 b.Show=function() check(not fighting,'protected show remains combat-safe') end;b.Hide=b.Show
 hud.But1[i]=b
end
hud.Win1={GCO=function() return 5,20 end,Show=function() end,SeS=function(self,w,h) self.width=w;self.height=h end,SeT=function() end,IsL=function() return false end,Loc1=function() end}
local options=MCR:PunkOptions();options.args.rows.set(nil,3)
check(Nx:GGO().PunkTWinMaxButs==3 and changes==30,'row change uses an existing bounded pool without reload')
options.args.hudWidth.set(nil,220);options.args.hudRowHeight.set(nil,18)
check(hud.But1[30].width==220 and hud.But1[30].height==18,'live width/row-height applies to every preallocated button')
hud:Upd();check(hud.NBU==3 and hud.Win1.width==224 and hud.Win1.height==58,'actual HUD honors visible rows and matching window geometry')
local first=hud.But1[1].NXName
fighting=true;ranges.target={40,50};P:SortHUD();hud:Upd()
check(hud.But1[1].NXName==first,'combat sorting does not mismatch visible target names and secure bindings')
fighting=false;hud:Upd();check(hud.But1[1].NXName=='Alpha','nearest reordered entry is bound after combat')
fighting=true;local before=changes;options.args.hudWidth.set(nil,240)
check(P.layoutPending and changes==before,'combat layout change queues without protected mutation')
fighting=false;P:Tick();check(not P.layoutPending and hud.But1[1].width==240,'queued layout applies outside combat')
MCR.GatherDatabase={count=123};MCR.Gathering={Refresh=function() end}
Nx.Opt.Opt=Nx:GGO();Nx.Opt.COp={};Nx.Opt.Upd=function() end
MCR:BuildOptions();local root=ElvUI[1].Options.args.carboniteRevisited
check(root and root.args.help and root.args.punks,'single configuration contains punk and bilingual help pages')
local forbidden={['Show in battlegrounds']=true,['Show punk detections in safe areas (sanctuary)']=true,['Show punk detections in Northrend']=true,['Max punk target buttons']=true,['Update completed quest history on login (gets from server)']=true}
local function inspect(node)
 for _,option in pairs(node.args or {}) do
  check(not forbidden[option.name],'duplicate or forbidden control is absent')
  if option.args then inspect(option) end
 end
end
inspect(root)
check(not root.args.appearance.args.advanced,'no Advanced/Legacy mode switch')
check(root.args.maps and root.args.quests and root.args.social and root.args.style and root.args.tools,'supported options have ordinary topical groups')
for _,group in pairs(root.args) do check(not group.hidden,'no settings page hidden behind an advanced flag') end
check(type(MCR.optionPages.Map)=='table' and MCR.optionPages.Map[1]=='maps','nested option page routing preserved')
local help=root.args.help
check(help.args.reader_language.get()=='hu','Hungarian help default')
local page=help.args.topic4
page.args.title.name()
local function article() local out={};for i=1,100 do local p=page.args['paragraph'..i];if p and not p.hidden() then out[#out+1]=p.name() end end;return table.concat(out,'\n\n') end
local hu=article();page.args.language.set(nil,'en');local en=article()
check(hu~=en and hu:find('Sanctuary',1,true) and en:find('Sanctuary',1,true),'help language switches actual detailed text')
check(#hu>1000 and #en>1000,'detailed help contains meaningful per-topic content')
local entries=hud.Pun
hud.Cha=false;Nx.Soc.PHUD:Add(entries[1])
check(not hud.Cha,'repeated known detection does not force another secure rebuild')
local forbiddenCalls=0
function NotifyInspect() forbiddenCalls=forbiddenCalls+1;error('not needed') end
function SendChatMessage() forbiddenCalls=forbiddenCalls+1;error('not needed') end
P:SortHUD();check(forbiddenCalls==0,'class and sorting require neither inspection nor chat')
-- Real Carbonite chrome and size functions: verify actual content bounds, not just slider values.
local win=hud.Win1
win.GCO=Nx.Win.GCO;win.SeS=Nx.Win.SeS;win.Adj=function() end
win.Frm={SetWidth=function(self,v) self.width=v end,SetHeight=function(self,v) self.height=v end}
local cases=0
for _,chrome in ipairs({{1,1,12},{2,2,20},{4,3,28}}) do
 for _,rows in ipairs({1,10,30}) do
  for _,scale in ipairs({.5,1,2}) do
   cases=cases+1
   win.BoW,win.BoH,win.TiH=unpack(chrome)
   local settings=P:Settings();settings.hudWidth=rows==1 and 100 or rows==10 and 220 or 400
   settings.hudRowHeight=rows==1 and 12 or rows==10 and 18 or 28
   P:ApplyHUDLayout()
   win:SeS(settings.hudWidth+4,math.max(15,rows*settings.hudRowHeight)+4)
   for index=1,rows do
    local button=hud.But1[index];local point=button.point
    check(point[1]=='TOPLEFT' and point[2]==win.Frm and point[3]=='TOPLEFT','row anchored explicitly to its own window')
    local left,top=point[4],-point[5]
    check(left>=win.BoW+2 and (left+button.width)*scale<=(win.Frm.width-win.BoW-2)*scale,'row horizontal bounds and scale fit inside border')
    check(top>=win.TiH+win.BoH+2 and (top+button.height)*scale<=(win.Frm.height-win.BoH-2)*scale,'row stays below header and above bottom padding')
    if index>1 then check(top==-hud.But1[index-1].point[5]+settings.hudRowHeight,'rows are evenly spaced without overlap') end
   end
  end
 end
end
check(cases==27,'27 geometry cases include 1/10/30 rows, changing chrome and multiple scales')
check(-(win.TiH+win.BoH)<win.TiH+win.BoH,'old positive header offset is outside the content area (reported bug reproduced)')
win.BoW=5;win.BoH=4;win.TiH=32;hud.Cha=false
hud:Upd()
check(hud.But1[1].point[4]==7 and hud.But1[1].point[5]==-38,'changing frame chrome automatically relayouts content')
geometryCases=cases
return checks
