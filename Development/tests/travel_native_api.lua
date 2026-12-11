-- Owned native API model, extracted once from the maintained historical host.

    frames={}; messages={}; SlashCmdList={}; testTime=10
    function CreateFrame(_,name)
        local f={events={},scripts={},name=name}
        function f:RegisterEvent(event) self.events[event]=true end
        function f:SetScript(event,fun) self.scripts[event]=fun end
        function f:Hide() self.hidden=true end
        function f:Show() self.hidden=false end
        function f:IsShown() return not self.hidden end
        function f:CreateTexture() return {SetTexture=function() return 1 end} end
        table.insert(frames,f); return f
    end
    DEFAULT_CHAT_FRAME={AddMessage=function(_,message) table.insert(messages,message) end}
    function GetTime() return testTime end
    function GetBuildInfo() return '3.3.5','12340','Jun 24 2010',30300 end
    function GetLocale() return 'enUS' end
    function IsAddOnLoaded() return false end
    function UnitFactionGroup() return 'Alliance' end
    function UnitRace() return 'Human','Human' end
    function UnitClass() return 'Warrior','WARRIOR' end
    function UnitLevel() return 80 end
    function GetNumSkillLines() return 0 end
    function GetNumFactions() return 0 end
    function GetItemCount() return 0 end
    function IsSpellKnown() return false end
    function InCombatLockdown() return false end
    function GetNumQuestLeaderBoards() return #liveObjectives end
    function GetQuestLogLeaderBoard(index) return unpack(liveObjectives[index]) end
    function GetQuestsCompleted(target) for id in pairs(serverComplete) do target[id]=true end return target end
    function GetSpellInfo() return nil end
    function hooksecurefunc() end
    function LibStub() return nil end
    function strsplit(delimiter,text)
        local result={}; local start=1
        while true do
            local pos=string.find(text,delimiter,start,true)
            if not pos then table.insert(result,string.sub(text,start));break end
            table.insert(result,string.sub(text,start,pos-1));start=pos+#delimiter
        end
        return unpack(result)
    end
    strsub=string.sub;strbyte=string.byte;strchar=string.char;strfind=string.find
    strmatch=string.match;strlower=string.lower;strupper=string.upper
    gsub=string.gsub;format=string.format;tinsert=table.insert;tremove=table.remove
    sort=table.sort;floor=math.floor;ceil=math.ceil;min=math.min;max=math.max
    abs=math.abs;sin=math.sin;cos=math.cos;PI=math.pi;time=os.time
    bit={}
    function bit.band(a,b)
        local result,mask=0,1;a=a%4294967296;b=b%4294967296
        for _=1,32 do
            if a%2==1 and b%2==1 then result=result+mask end
            a=floor(a/2);b=floor(b/2);mask=mask*2
        end
        return result
    end
    function bit.bor(a,b) return a+b-bit.band(a,b) end
    function bit.bxor(a,b) return bit.bor(a,b)-bit.band(a,b) end
    function bit.rshift(a,b) return floor((a%4294967296)/2^b) end
    function bit.lshift(a,b) return (a*2^b)%4294967296 end
    ElvUI={{Options={args={}},db={},media={normFont='font.ttf',blankTex='blank.tga'}},{},{},{},{}}
    liveObjectives={};serverComplete={}
