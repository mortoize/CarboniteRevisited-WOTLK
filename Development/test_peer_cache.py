"""Original legacy producer -> map/receiver/sender paths, with mocked native APIs."""
import json,os,re,unittest,zipfile
from pathlib import Path
from lupa.lua51 import LuaRuntime,lua_type
W=Path(__file__).parent

def machine(old=False,trace=False):
 if old:
  original=json.loads((W/'tests/peer_roster_rc6.json').read_text(encoding='utf-8'))
  engine,fixes=original['engine'],original['fixes']
 else:
  archive=os.environ.get('PEER_CACHE_TEST_ARCHIVE')
  if archive:
   with zipfile.ZipFile(archive)as z:
    engine=z.read('ElvUI_CarboniteRevisited/Legacy/Engine.lua').decode('latin1')
    fixes=z.read('ElvUI_CarboniteRevisited/CoreFixes.lua').decode('utf-8-sig')
  else:
   source=W.parent/'Source/ElvUI_CarboniteRevisited'
   engine=(source/'Legacy/Engine.lua').read_bytes().decode('latin1')
   fixes=(source/'CoreFixes.lua').read_text(encoding='utf-8-sig')
 v=LuaRuntime(unpack_returned_tuples=True);v.globals().TraceEnabled=trace
 v.execute('''Now=100;Clock=0;Rows={};GuildCount=0;Friends={};GuildReads=0;FriendReads=0;CountReads=0
   Errors={};Packets={};ChannelPackets={};RenderLog={};Frames={};Bomb={kind='native marker'}
   Nx={Com={},Map={MWI={[1]={}},InI1={}},Que={},MITN={[1]='Zone'},MOTMI={testzone=1},Frm={RegisterEvent=function()end}}
   MCR={Punks={Blocked=function()return true end}};MortoizeCarboniteRevisited=MCR;Fixes={};MCR.Fixes=Fixes
   MortoizeStabilityMonitor={running=TraceEnabled,trace={},samples={frames=0},generation=1}
   function GetTime()return Now end;function debugprofilestop()return Clock end
   function geterrorhandler()return function(e)Errors[#Errors+1]=e end end
   function GetNumGuildMembers(...)assert(select('#',...)==0);CountReads=CountReads+1;return GuildCount end
   function GetGuildRosterInfo(i)
    GuildReads=GuildReads+1;Clock=Clock+.001
    if GuildHook then GuildHook(i)end;if FailGuild then error(Bomb,0)end
    local r=Rows[i];if not r then return end
    return r.name,nil,nil,nil,nil,nil,nil,nil,r.online,nil,nil
   end
   function GetNumFriends()return #Friends end
   function GetFriendInfo(i)
    FriendReads=FriendReads+1;Clock=Clock+.002;if FailFriend==i then error(Bomb,0)end
    local r=Friends[i];return r.name,80,'Mage',nil,r.online
   end
   strsub=string.sub;strbyte=string.byte;strlower=string.lower;strchar=string.char;format=string.format
   min=math.min;max=math.max;floor=math.floor;abs=math.abs;tremove=table.remove
   function strsplit(sep,s)local r={};for part in s:gmatch('[^'..sep..']+')do r[#r+1]=part end;return unpack(r)end
   bit={band=function(a,b)local r,p=0,1;while a>0 and b>0 do
    if a%2==1 and b%2==1 then r=r+p end;a=math.floor(a/2);b=math.floor(b/2);p=p*2 end;return r end}
   function Nx:FACFEB()return false end
   Nx.Com={Nam='Crb',PlN='Self',PaI={},PaN={},Fri={},MeN={},Pun={},SeT2=99,SPT=Now,SeR=1,
           PSM='payload',PSN=0,PSQ={},SPM=1,SCQ={},SCT1=Now,SeB=0,SZS=1,ClN={[8]='Mage'}}
   function Nx.Com:Sen(ch,msg,target)Packets[#Packets+1]={ch,msg,target}end
   function Nx.Com:SCMF(msg,ch,target)ChannelPackets[#ChannelPackets+1]={msg,ch,target}end
   function Nx.Com:GPQS()return nil end
   function IsAltKeyDown()return false end;function UnitIsAFK()return false end
   function UnitName(unit)if not NoParty and(unit=='party1'or unit=='raid1')then return 'Peer'end end
   function GetPlayerMapPosition()if NoParty then return 0,0 end;return .5,.5 end
   function GetNumRaidMembers()return Raid and 1 or 0 end
   function GetRaidRosterInfo()return 'Peer',0,1 end
   function UnitIsUnit()return false end;function UnitInParty()return false end
   function UnitClass()return 'Mage'end;function UnitAffectingCombat()return false end
   function UnitHealth()return 80 end;function UnitHealthMax()return 100 end
   function UnitIsDeadOrGhost()return false end;function UnitLevel()return 80 end
   MAX_PARTY_MEMBERS=1;MAX_RAID_MEMBERS=1;MAX_TARGET_DEBUFFS=0
   Map={MaI=1,DZS=1,DPS=1,DPS1=1,DRS=1,ScD=1,TrP={},Lev=0}
   function Nx.Map:GeM()return Map end
   function NewFrame()
    local f={};f.tex={SetTexture=function(_,a,b,c,d)RenderLog[#RenderLog+1]={'texture',a,b,c,d}end}
    Frames[#Frames+1]=f;return f
   end
   function Map:GWP(_,x,y)return x,y end
   function Map:GeI1()return NewFrame()end;function Map:GINI()return NewFrame()end
   function Map:CFW(_,x,y,w,h)RenderLog[#RenderLog+1]={'cfw',x,y,w,h};return true end
   function Map:CFTL(_,x,y,w,h)RenderLog[#RenderLog+1]={'cftl',x,y,w,h}end
   function Fixes:PeerVisible()return Visible~=false end
   function Fill(n)
    Rows={};GuildCount=n;Friends={};for i=1,n do Rows[i]={name=i==1 and 'Peer'or 'Member'..i,online=true}end
   end
   function Info()return {Peer={T=Now,MId=1,X=30,Y=40,F=0,Tip='Peer'}}end
   function Receive(kind,name)
    arg1=kind=='S'and 'Crb'or 'LGP'
    arg2=kind=='S'and format('S%c%4x%3x%4x%c%c%c',35,1,16,32,68,115,43)
       or strchar(0x50,128,128,128,128,9)..'testzone';arg4=name
    Nx.Com:OC__1('CHAT_MSG_ADDON')
   end
 ''')
 for sig in ['Nx:RegisterEvent(eve,han)','Nx:NXOnEvent(eve,...)','Nx.Com:OF_()',
             'Nx.Com:OC__1(eve)' if old else 'Nx.Com:OC__1(eve,...)','Nx.Com:OnU(ela)','Nx.Com:PPS(nam,inf,msg)',
             'Nx.Com:PLGP(nam,msg)','Nx.Com:UPI(inf,map,icN)','Nx.Map:UpG(plX,plY)']:
  a=engine.index('function '+sig);b=engine.index('\nfunction ',a+1);v.execute(engine[a:b])
 for start,stop in [('function Fixes:IsFinite(value)','local unpackObject'),
                    ('local parsePartyStatus = Nx.Com.PPS','--- Runtime peer positions'),
                    ('function Fixes:ValidPeerPosition(info, now)','--- One traversal')]:
  a=fixes.index(start);v.execute(fixes[a:fixes.index(stop,a)])
 marker='-- The native event table marks this runtime-only view dirty.'
 if marker in fixes:v.execute(fixes[fixes.index(marker):])
 # These are the actual two expressions in the engine's event-registration table.
 friend,guild=re.search(r'"FRIENDLIST_UPDATE",([^,]+),"GUILD_ROSTER_UPDATE",([^,]+)',engine).groups()
 v.execute("Com=Nx.Com;Nx:RegisterEvent('FRIENDLIST_UPDATE',"+friend+");Nx:RegisterEvent('GUILD_ROSTER_UPDATE',"+guild+")")
 v.execute('''function Fire(event)Nx:NXOnEvent(event)end
   function Draw()
    RenderLog={};Frames={};Nx.Com:UPI(Info(),Map,'IconPlyr');Map.Nearest={Nx.Map.UpG(Map,0,0)}
   end
   function Outcome()return {names=Nx.Com.PaN,friends=Nx.Com.Fri,peers=Nx.Com.PaI,
    rendered=RenderLog,nearest=Map.Nearest,packets=Packets,channel=ChannelPackets,
    psn=Nx.Com.PSN,message=Nx.Com.PSM,lev=Map.Lev}end
 ''')
 return v

def plain(value):
 if lua_type(value)=='table':return{str(k):plain(v)for k,v in value.items()}
 return value

class PeerCacheTests(unittest.TestCase):
 def test_burst_builds_once_per_needed_read_without_changing_map_receive_send_results(self):
  for size in [0,1,80,559]:
   with self.subTest(guild_size=size):
    outcomes=[]
    for old in [True,False]:
     v=machine(old);v.globals().Size=size
     v.execute("""Fill(Size);Friends={{name='Peer',online=true},{name='Friend',online=true}}
       for i=1,563 do Fire('GUILD_ROSTER_UPDATE')end
       Draw();Receive('S','Peer');Receive('LGP','Friend');Nx.Com:OnU(.3)""")
     outcomes.append(plain(v.globals().Outcome()))
     self.assertEqual(v.globals().CountReads,563 if old else 1)
     self.assertEqual(v.globals().GuildReads,size*(563 if old else 1))
    self.assertEqual(outcomes[0],outcomes[1])

 def test_removed_guild_friend_offline_and_overlap_peers_are_fresh_before_both_receivers(self):
  for kind in ['S','LGP']:
   for peer_type in ['guild','friend']:
    v=machine();v.globals().PeerType=peer_type
    v.execute('''Fill(1);if PeerType=='friend'then Rows[1].online=false;Friends={{name='Peer',online=true}}end
      Fire('GUILD_ROSTER_UPDATE')''')
    v.globals().Receive(kind,'Peer');self.assertTrue(v.eval('Nx.Com.PaI.Peer.MId==1'))
    v.execute("Nx.Com.PaI={};Rows[1].online=false;Friends={};Fire('FRIENDLIST_UPDATE')")
    v.globals().Receive(kind,'Peer');self.assertTrue(v.eval('Nx.Com.PaI.Peer==nil'))

 def test_empty_maps_and_event_only_bursts_do_not_request_a_roster_before_actual_use(self):
  v=machine();v.execute('''Fill(559);NoParty=true
    for i=1,563 do Fire('GUILD_ROSTER_UPDATE')end
    Nx.Com:UPI({},Map,'IconPlyr');Nx.Map.UpG(Map,0,0)
    assert(CountReads==0 and GuildReads==0)
    NoParty=false;Draw();assert(CountReads==1 and GuildReads==559)''')

 def test_reentrant_read_is_blocked_and_invalidation_during_build_is_not_lost(self):
  v=machine(trace=True);v.execute('''Fill(2);Fire('GUILD_ROSTER_UPDATE')
    GuildHook=function()GuildHook=nil;NestedResult=Fixes:EnsureCommRoster()end
    assert(Fixes:EnsureCommRoster());assert(NestedResult==false and CountReads==1)
    Fire('GUILD_ROSTER_UPDATE');GuildHook=function()GuildHook=nil;Fire('FRIENDLIST_UPDATE')end
    assert(not Fixes:EnsureCommRoster());assert(Fixes:EnsureCommRoster());assert(CountReads==3)
    assert(MortoizeStabilityMonitor.trace.carbonitePeerCache.busySkips==1)''')

 def test_native_error_keeps_last_complete_pair_reports_same_object_and_retries_at_boundary(self):
  v=machine(trace=True);v.execute('''Fill(1);Friends={{name='Friend',online=true}};Nx.Com:OF_()
    HeldNames,HeldFriends=Nx.Com.PaN,Nx.Com.Fri
    Friends={{name='Other',online=true},{name='Broken',online=true}};FailFriend=2;Fire('FRIENDLIST_UPDATE')
    assert(not Fixes:EnsureCommRoster());assert(Nx.Com.PaN==HeldNames and Nx.Com.Fri==HeldFriends)
    assert(#Errors==1 and Errors[1]==Bomb);local queries=CountReads
    for i=1,100 do assert(not Fixes:EnsureCommRoster())end;assert(CountReads==queries and #Errors==1)
    Now=Now+.249;assert(not Fixes:EnsureCommRoster());assert(CountReads==queries)
    Now=Now+.001;FailFriend=nil;assert(Fixes:EnsureCommRoster());assert(CountReads==queries+1)
    assert(#Nx.Com.Fri==2 and Nx.Com.Fri[1]=='Other')''')

 def test_failed_friend_refresh_keeps_pending_recipient_index_and_other_channel_progress(self):
  v=machine();v.execute('''Fill(1);Friends={{name='Removed',online=true}};Nx.Com:OF_()
    Friends={{name='Remaining',online=true}};Fire('FRIENDLIST_UPDATE');FailGuild=true
    Nx.Com.SCQ={{Msg='other',ChN1=7}};Nx.Com.SCT1=Now-1
    Nx.Com:OnU(.3);assert(#Packets==0 and #ChannelPackets==1)
    assert(Nx.Com.PSN==0 and Nx.Com.PSM=='payload')
    FailGuild=false;Now=Now+.25;Nx.Com:OnU(.3)
    assert(#Packets==1 and Packets[1][1]=='W'and Packets[1][3]=='Remaining')''')

 def test_party_raid_and_no_members_keep_original_nearest_peer_and_icon_results(self):
  for raid in [False,True]:
   for friend in [False,True]:
    out=[]
    for old in [True,False]:
     v=machine(old);v.globals().Raid=raid;v.globals().AsFriend=friend
     v.execute('''Fill(1);if AsFriend then Rows[1].online=false;Friends={{name='Peer',online=true}}end
       Fire('GUILD_ROSTER_UPDATE');Draw()''');out.append(plain(v.globals().Outcome()))
    self.assertEqual(out[0],out[1])

 def test_trace_is_opt_in_payload_free_bounded_and_stopped_capture_is_not_written(self):
  v=machine();v.execute("Fill(1);Fire('GUILD_ROSTER_UPDATE');Draw();assert(MortoizeStabilityMonitor.trace.carbonitePeerCache==nil)")
  v=machine(trace=True);v.execute('''Fill(1)
    for frame=0,100 do MortoizeStabilityMonitor.samples.frames=frame;Fire('GUILD_ROSTER_UPDATE')end
    local m=MortoizeStabilityMonitor;local row=m.trace.carbonitePeerCache
    assert(#row.frames==8 and row.events==101)
    GuildHook=function()GuildHook=nil;SavedAttempts=row.attempts;SavedMS=row.totalMS;m.running=false end
    Fixes:EnsureCommRoster();assert(row.attempts==SavedAttempts and row.totalMS==SavedMS and row.successful==0)
    local function inspect(t)for k,v in pairs(t)do assert(v~='Peer'and k~='Peer');if type(v)=='table'then inspect(v)end end end
    inspect(row);m.running=true;m.generation=m.generation+1;m.trace={};Fixes:EnsureCommRoster()
    assert(m.trace.carbonitePeerCache.attempts==0 and row.successful==0)''')

 def test_direct_native_builder_and_missing_rows_keep_original_noarg_visibility_contract(self):
  v=machine();v.execute('''Fill(2);Nx.Com:OF_();assert(Nx.Com.PaN.Peer==true)
    Rows[1].online=false;Nx.Com:OF_();assert(Nx.Com.PaN.Peer==nil and CountReads==2)
    Rows={};GuildCount=559;Fire('GUILD_ROSTER_UPDATE');NoParty=false;Draw()
    assert(CountReads==3 and GuildReads==563 and next(Nx.Com.PaN)==nil)''')

 def test_failing_event_burst_keeps_retry_deadline_and_rejects_stale_peer_data(self):
  v=machine();v.execute('''Fill(1);Friends={{name='Friend',online=true}};Nx.Com:OF_()
    Rows[1].online=false;Friends={};FailGuild=true;Fire('GUILD_ROSTER_UPDATE');Receive('S','Peer')
    assert(CountReads==2 and #Errors==1 and Nx.Com.PaI.Peer==nil)
    for i=1,100 do Fire('GUILD_ROSTER_UPDATE');Fire('FRIENDLIST_UPDATE');Receive('S','Peer');Nx.Com:OnU(.3)end
    assert(CountReads==2 and #Errors==1 and Nx.Com.PaI.Peer==nil and #Packets==0)
    assert(Nx.Com.PSN==0 and Nx.Com.PSM=='payload')
    FailGuild=false;Rows[1].online=true;Now=Now+.25;Fire('GUILD_ROSTER_UPDATE');Receive('S','Peer')
    assert(CountReads==3 and #Errors==1 and Nx.Com.PaI.Peer.MId==1)''')

 def test_guild_and_zone_broadcasts_progress_before_failed_friend_snapshot_recovers(self):
  v=machine();v.execute('''Fill(1);Friends={{name='Removed',online=true}};Nx.Com:OF_()
    Friends={{name='Remaining',online=true}};Fire('FRIENDLIST_UPDATE');FailGuild=true
    Nx.Com.PSN=-2;Nx.Com.SPM=7
    Nx.Com:OnU(.3);assert(CountReads==1 and #Packets==1 and Packets[1][1]=='g')
    Now=Now+.25;Nx.Com:OnU(.3);assert(CountReads==1 and #Packets==2 and Packets[2][1]=='Z')
    Now=Now+.25;Nx.Com:OnU(.3);assert(CountReads==2 and #Packets==2 and #Errors==1)
    assert(Nx.Com.PSN==0 and Nx.Com.PSM=='payload')
    FailGuild=false;Now=Now+.25;Nx.Com:OnU(.3)
    assert(CountReads==3 and #Packets==3 and Packets[3][1]=='W'and Packets[3][3]=='Remaining')
    Now=Now+.25;Nx.Com:OnU(.3);assert(Nx.Com.PSM==nil and Nx.Com.PSN==-2 and #Packets==3)''')

 def test_party_map_first_reader_refreshes_and_preserves_prior_snapshot_identity(self):
  for raid in [False,True]:
   snapshots=[]
   for old in [True,False]:
    v=machine(old);v.globals().Raid=raid;v.execute('''Fill(1);Fire('GUILD_ROSTER_UPDATE')
      Map.Nearest={Nx.Map.UpG(Map,0,0)};assert(Map.Nearest[1]=='Peer');HeldNames=Nx.Com.PaN''')
    first=plain(v.globals().Outcome())
    v.execute('''Rows[1].online=false;Friends={{name='Peer',online=true}};Fire('FRIENDLIST_UPDATE')
      RenderLog={};Map.Nearest={Nx.Map.UpG(Map,0,0)}
      assert(Map.Nearest[1]=='Peer'and HeldNames.Peer==true and Nx.Com.PaN.Peer==false)''')
    second=plain(v.globals().Outcome())
    v.execute('''Friends={};Fire('GUILD_ROSTER_UPDATE');RenderLog={};Map.Nearest={Nx.Map.UpG(Map,0,0)}
      assert(next(Map.Nearest)==nil and Nx.Com.PaN.Peer==nil and CountReads==3)''')
    snapshots.append([first,second,plain(v.globals().Outcome())])
   self.assertEqual(snapshots[0],snapshots[1])

 def test_irrelevant_self_and_short_packets_do_not_force_unused_roster_work(self):
  v=machine();v.execute('''Fill(1);Fire('GUILD_ROSTER_UPDATE')
    arg1='OTHER';arg2='S123456789012345';arg4='Peer';Nx.Com:OC__1('CHAT_MSG_ADDON')
    arg1='Crb';arg4='Self';Nx.Com:OC__1('CHAT_MSG_ADDON')
    arg4='Peer';arg2='?';Nx.Com:OC__1('CHAT_MSG_ADDON')
    arg2='Sshort';Nx.Com:OC__1('CHAT_MSG_ADDON')
    assert(CountReads==0 and next(Nx.Com.PaI)==nil)
    Receive('S','Peer');assert(CountReads==1 and Nx.Com.PaI.Peer.MId==1)''')

 def test_missing_monitor_and_reset_diagnostic_clock_do_not_block_peer_updates(self):
  v=machine();v.execute('''MortoizeStabilityMonitor=nil;Fill(1);Fire('GUILD_ROSTER_UPDATE')
    Receive('S','Peer');assert(CountReads==1 and Nx.Com.PaI.Peer.MId==1)''')
  v=machine(trace=True);v.execute('''Fill(1);Fire('GUILD_ROSTER_UPDATE')
    GuildHook=function()GuildHook=nil;Clock=-10 end
    Receive('S','Peer');local r=MortoizeStabilityMonitor.trace.carbonitePeerCache
    assert(Nx.Com.PaI.Peer.MId==1 and r.successful==1 and r.invalidClock==1 and r.totalMS==0 and r.maxMS==0)''')

if __name__=='__main__':unittest.main()
