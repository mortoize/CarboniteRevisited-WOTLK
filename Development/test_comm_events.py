"""Replay chat events through the original legacy dispatcher."""
from pathlib import Path
import unittest
from lupa import lua51, luajit21


class ChatEvents(unittest.TestCase):
    def test_event_fields(self):
        src = Path(__file__).resolve().parents[1] / "Source/ElvUI_CarboniteRevisited/Legacy/Engine.lua"
        engine = src.read_bytes().decode("latin1")
        for runtime in (lua51, luajit21):
            for api in ("nil", "{}", "{GetTime=function() return 1 end}"):
                with self.subTest(runtime=runtime.__name__, api=api):
                    vm = runtime.LuaRuntime()
                    vm.execute("WrathClassicAPI=" + api + "; Nx={Com={Nam='Crb',PlN='Self'}}")
                    for sig in ("Nx:NXOnEvent", "Nx.Com:OC__1", "Nx.Com:OCE", "Nx.Com:OC__", "Nx.Com:OMV"):
                        start = engine.index("function " + sig + "(")
                        vm.execute(engine[start:engine.index("\nfunction ", start+1)])
                    vm.execute(r"""
                        strsub, strbyte, strfind, strupper, format = string.sub,string.byte,string.find,string.upper,string.format
                        function strsplit(sep,s)
                            local i=s:find(sep,1,true)
                            if i then return s:sub(1,i-1),strsplit(sep,s:sub(i+1)) end
                            return s
                        end
                        local c=Nx.Com
                        Nx.Eve={CHAT_MSG_ADDON=c.OC__1,CHAT_MSG_CHANNEL=c.OC__,
                            CHAT_MSG_CHANNEL_JOIN=c.OCE,CHAT_MSG_CHANNEL_LEAVE=c.OCE,CHAT_MSG_CHANNEL_NOTICE=c.OCE}
                        local function fire(...) Nx:NXOnEvent(...) end
                        local log,received,timers={},0,0
                        c.Lis={AdI=function(_,k,v) log[k]=v end,Upd=function() end}
                        Nx.Tim={Sta=function() timers=timers+1 end,Sto=function() end}
                        c.CAL="A"; c.ZSt={}; c.UpC2=function() end
                        c.Dec=function() return 'V AA1.2' end; c.ICOK=function() return true end
                        Nx.VERMINOR=1; Nx.VERSION=2
                        c.RcV=function(_,n) assert(n=="Peer");received=received+1 end
                        c.ReC2=function(_,s) return s end
                        fire("CHAT_MSG_ADDON","OTHER","x","PARTY","Peer")
                        fire("CHAT_MSG_CHANNEL_NOTICE","YOU_JOINED","Peer")
                        arg1,arg2,arg4,arg9="Crb","V!","Peer","CrbWrong"
                        fire("CHAT_MSG_ADDON","Crb",nil,"PARTY","Peer")
                        fire("CHAT_MSG_ADDON","Crb","V!")
                        fire("CHAT_MSG_ADDON","Crb","V!","PARTY","Self")
                        fire("CHAT_MSG_CHANNEL","V!","Peer")
                        assert(received==0 and not next(log))
                        fire("CHAT_MSG_ADDON","Crb","L\tV!","PARTY","Peer")
                        assert(received==1 and log.Addon=="(Peer) ver 1.2")
                        local function channel(ev,a,b,name)
                            fire("CHAT_MSG_CHANNEL"..ev,a,b,nil,nil,nil,nil,nil,nil,name)
                        end
                        channel("_NOTICE","YOU_JOINED","Peer","CrbA")
                        assert(c.CAN=="CrbA" and timers==1)
                        channel("_JOIN","","Peer","CrbZ2")
                        channel("_NOTICE","YOU_JOINED","Peer","CrbZ2")
                        assert(c.ZSt[2].ChN=="CrbZ2" and log["CJ:CrbZ2"]=="Peer")
                        channel("","V!","Peer","CrbZ2")
                        assert(received==2 and log["C:CrbZ2"]=="(Peer) ver 1.2")
                        channel("_NOTICE","YOU_LEFT","Peer","CrbZ2")
                        channel("_LEAVE","","Peer","CrbZ2")
                        assert(not c.ZSt[2].ChN and log["CL:CrbZ2"]=="Peer")
                        fire("CHAT_MSG_ADDON")
                        assert(received==3 and arg9=="CrbWrong")
                    """)


if __name__ == "__main__":
    unittest.main()
