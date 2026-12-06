"""Reproduce the split AceConfig registry failure with the supplied real libraries."""
from pathlib import Path
import hashlib
import json
from lua_harness import runtime, ROOT, ADDON

GAME=Path(r'E:\world of warcraft 3.3.5a hd\Interface\AddOns')
lua=runtime()
lua.execute(b'''
    LibStub=nil
    function wipe(value) for key in pairs(value) do value[key]=nil end return value end
    table.wipe=wipe
    local createFrame=CreateFrame
    function CreateFrame(...)
        local frame=createFrame(...)
        function frame:GetScript(event) return self.scripts[event] end
        return frame
    end
    GameTooltip={Hide=function() end}
    function geterrorhandler() return function(error) assert(false,error) end end
''')
sources={}

def upstream(path):
    """Load unmodified user-supplied integration dependencies and record their hashes."""
    contents=path.read_bytes()
    sources[str(path.relative_to(GAME))]=hashlib.sha256(contents).hexdigest()
    lua.execute(contents,name=str(path))

upstream(GAME/'ElvUI/Libraries/Ace3/LibStub/LibStub.lua')
upstream(GAME/'ElvUI/Libraries/Ace3/CallbackHandler-1.0/CallbackHandler-1.0.lua')
lua.execute(b'LibStub:NewLibrary("AceGUI-3.0",100)')
for prefix in ['GatherMate/Libs/AceConfig-3.0','ElvUI_OptionsUI/Libraries/Ace3/AceConfig-3.0']:
    upstream(GAME/prefix/'AceConfigRegistry-3.0/AceConfigRegistry-3.0.lua')
    upstream(GAME/prefix/'AceConfigDialog-3.0/AceConfigDialog-3.0.lua')
for relative in ['Database/GatherSnapshot.lua','Help.lua','Integration.lua','Gathering/Options.lua']:
    lua.execute((ADDON/relative).read_bytes(),name=relative)

# Use the supplied engine's real load-on-demand and combat control flow.
# Only WoW addon loading and actual widget rendering are simulated below.
init=(GAME/'ElvUI/Init.lua').read_bytes()
sources['ElvUI/Init.lua']=hashlib.sha256(init).hexdigest()
toggle=init[init.index(b'local pageNodes = {}'):]
lua.execute(b'local AddOn=ElvUI[1];local AddOnName="ElvUI";'+toggle,name='ElvUI actual ToggleOptionsUI')
lua.execute(b'''
    E=MCR.E
    generic=LibStub('AceConfigDialog-3.0')
    genericRegistry=LibStub('AceConfigRegistry-3.0')
    fork=LibStub('AceConfigDialog-3.0-ElvUI')
    forkRegistry=LibStub('AceConfigRegistry-3.0-ElvUI')
    assert(generic~=fork and genericRegistry~=forkRegistry)
    opens,closes,loads,notifications,combatRequests=0,0,0,0,0
    optionsLoaded=false;optionsMode='normal';combat=false
    MCR.ready=true
    E.Options={type='group',name='ElvUI',args={}}
    E.Libs={}
    function E:Print(message) table.insert(messages,message) end
    function E:RegisterEvent(event) if event=='PLAYER_REGEN_ENABLED' then combatRequests=combatRequests+1 end end
    function fork:Open(name) self.OpenFrames[name]={};opens=opens+1 end
    function fork:Close(name) self.OpenFrames[name]=nil;closes=closes+1 end
    function InCombatLockdown() return combat end
    function IsAddOnLoaded(name) return name=='ElvUI_OptionsUI' and optionsLoaded end
    function GetAddOnInfo(name)
        return name,nil,nil,nil,optionsMode=='disabled' and 'DISABLED' or 'DEMAND_LOADED'
    end
    function GetAddOnMetadata() return '1.06' end
    function LoadAddOn(name)
        assert(name=='ElvUI_OptionsUI')
        loads=loads+1
        if optionsMode=='failed' then return nil,'DISABLED' end
        optionsLoaded=true
        E.Libs.AceConfigDialog=fork;E.Libs.AceConfigRegistry=forkRegistry
        E.Options.args={}
        forkRegistry:RegisterOptionsTable('ElvUI',E.Options)
        MCR:BuildOptions() -- the registered ElvUI plugin callback
        return true
    end
    forkRegistry.RegisterCallback({},'ConfigTableChange',function(_,name)
        if name=='ElvUI' then notifications=notifications+1 end
    end)
''')
cases=[]

def exercise(name,code):
    """Run a user-visible integration scenario against the actual registry/dialog code."""
    try:lua.execute(code.encode(),name=name)
    except Exception as error:raise AssertionError(name) from error
    cases.append(name)

exercise('reported standard-registry error reproduced',r'''
    LoadAddOn('ElvUI_OptionsUI')
    assert(not genericRegistry:GetOptionsTable('ElvUI'))
    assert(forkRegistry:GetOptionsTable('ElvUI'))
    local ok,error=pcall(generic.SelectGroup,generic,'ElvUI','carboniteRevisited')
    assert(not ok and error:find("ElvUI isn't registed with AceConfigRegistry",1,true))
''')
exercise('cold options load reacquires the ElvUI fork',r'''
    optionsLoaded=false;E.Libs={};fork.OpenFrames.ElvUI=nil
    local before=loads
    MCR:OpenOptions('Guide')
    assert(loads==before+1 and fork.OpenFrames.ElvUI)
    assert(fork.Status.ElvUI.status.groups.selected=='carboniteRevisited'..string.char(1)..MCR.optionPages.Guide[1])
    assert(fork:GetStatusTable('ElvUI',{'carboniteRevisited',MCR.optionPages.Guide[1]}).groups.selected==MCR.optionPages.Guide[2])
    assert(not generic.OpenFrames.ElvUI and not genericRegistry:GetOptionsTable('ElvUI'))
''')
exercise('open configuration stays open when changing category',r'''
    local before,closed=opens,closes
    MCR:OpenOptions('Gathering')
    assert(opens==before and closes==closed and fork.OpenFrames.ElvUI)
    assert(fork.Status.ElvUI.status.groups.selected=='carboniteRevisited'..string.char(1)..'gathering')
    MCR:OpenOptions('Gathering')
    assert(closes==closed and fork.OpenFrames.ElvUI)
''')
exercise('configuration updates notify only the ElvUI registry',r'''
    local before=notifications
    genericRegistry.NotifyChange=function() error('Wrong registry was notified') end
    MCR:RefreshConfig()
    assert(notifications==before+1)
''')
exercise('legacy menu and slash commands use the same fork',r'''
    Nx.Opt:Ope('Map')
    assert(fork.Status.ElvUI.status.groups.selected=='carboniteRevisited'..string.char(1)..MCR.optionPages.Map[1])
    assert(fork:GetStatusTable('ElvUI',{'carboniteRevisited',MCR.optionPages.Map[1]}).groups.selected==MCR.optionPages.Map[2])
    SlashCmdList.MCR('gather')
    assert(fork.Status.ElvUI.status.groups.selected=='carboniteRevisited'..string.char(1)..'gathering')
    SlashCmdList.MCR('original')
    assert(fork.Status.ElvUI.status.groups.selected=='carboniteRevisited')
    SlashCmdList.MCR('')
    assert(fork.OpenFrames.ElvUI)
''')
exercise('combat opening is queued without toggling configuration',r'''
    combat=true
    local before=notifications
    MCR:OpenOptions('Gathering')
    assert(MCR.pendingOptions and MCR.pendingOptionsPage=='Gathering' and notifications==before)
    MCR.eventFrame.scripts.OnEvent(MCR.eventFrame,'PLAYER_REGEN_ENABLED')
    assert(MCR.pendingOptions)
    combat=false
''')
exercise('missing or disabled options do not touch another registry',r'''
    optionsLoaded=false;E.Libs={};fork.OpenFrames.ElvUI=nil
    for _,mode in ipairs({'disabled','failed'}) do
        optionsMode=mode
        local before=notifications
        assert(pcall(MCR.OpenOptions,MCR,'Gathering'))
        assert(notifications==before and not fork.OpenFrames.ElvUI)
        MCR:RefreshConfig()
    end
    optionsMode='normal'
''')
exercise('standard AceConfig absent does not prevent configuration',r'''
    LibStub.libs['AceConfigDialog-3.0']=nil
    LibStub.libs['AceConfigRegistry-3.0']=nil
    MCR:OpenOptions('Gathering')
    assert(fork.OpenFrames.ElvUI)
    assert(fork.Status.ElvUI.status.groups.selected=='carboniteRevisited'..string.char(1)..'gathering')
''')

exercise('native help tree retains reader controls on parent and every chapter',r'''
    SlashCmdList.MCR('help')
    local help=E.Options.args.carboniteRevisited.args.help
    assert(help.childGroups=='tree')
    assert(help.args.reader_language.type=='select' and help.args.reader_search.type=='input')
    local count=0
    for _,topic in ipairs(MCR.helpTopics) do
        count=count+1
        local page=help.args[topic.id]
        for _,lang in ipairs({'hu','en'}) do
            page.args.language.set(nil,lang)
            page.args.title.name()
            fork:SelectGroup('ElvUI','carboniteRevisited','help',topic.id)
            assert(page.args.language.get()==lang)
            assert(page.args.search.type=='input')
            local size=0
            for key,node in pairs(page.args) do
                if node.type=='description' and not node.hidden() then size=size+#node.name() end
            end
            assert(size>500,'Empty chapter: '..topic.id)
        end
    end
    assert(count>=19)
    help.args.reader_language.set(nil,'hu')
    help.args.reader_search.set(nil,'zzznomatch')
    assert(MCR:HelpTopic()=='noResults')
    help.args.reader_search.set(nil,'')
    assert(MCR:HelpTopic()~='noResults')
''')
result={'passed':True,'lua_version':'Lua 5.1','cases':len(cases),'scenarios':cases,
    'reported_error_reproduced':True,'real_elvui_libraries_tested':True,
    'real_elvui_toggle_tested':True,'widget_rendering_simulated':True,
    'live_client_tested':False,'source_sha256':sources}
(ROOT/'carbonite_work/config_verification.json').write_text(json.dumps(result,indent=2))
print(json.dumps({key:value for key,value in result.items() if key!='source_sha256'},indent=2))
