local function __m(value) local L=_G["ElvUI_CarboniteRevisited_DocumentationLocale"];return L and L:Source(value)or value end
local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked then return end
local G={owner={}}
MCR.Guide=G
local U=MCR.UI
local questNonce=0
local function questInput()
    local q=MCR.QuestGivers
    if not q or q.queryInputVersion~=1 or type(q.InputToken)~='function'then return nil,false end
    local ok,input=pcall(q.InputToken,q)
    if ok and type(input)=='table'and getmetatable(input)==nil then return input,true end
    return nil,true
end
local function questJobChanged(job)
    local db=MCR.Database
    return db~=job.questDatabase or job.questRevision~=(db and db.revision)
        or job.questContext~=(db and db.context)or job.questOffer~=(db and db.CanOffer)
        or job.questAccepted~=(db and db.accepted)or job.questAvailable~=(db and db.available)
        or job.questCompleted~=(db and db.completed)or job.questReady~=(db and db.completionReady)
        or job.questInput and questInput()~=job.questInput
end
local function finite(value) return type(value)=='number' and value==value and value>-math.huge and value<math.huge end
local function filterFor(guide,folder)
    if type(folder)=='table' and folder.MCRVendorKind then return '@vendor/'..folder.MCRVendorKind end
    if type(folder)=='table' and folder.MCRResourceKey then return '@resource' end
    if type(folder)~='table' or folder[1] or folder.Ite then return end
    local filter=guide:CaT2(folder)
    if type(filter)~='string' then return end
    local mode=filter:byte()
    if mode==38 then return '@quests' end
    if mode==40 or mode==41 or mode and mode>42 then return filter end
end
local function context(guide)
    local map=guide.Map
    local age=finite(map.MCRMapSampleAt) and GetTime()-map.MCRMapSampleAt
    local policy=MCR.GatherSettings and MCR:GatherSettings() or {}
    local skills=MCR.Gathering and MCR.Gathering.skills or {}
    local resource=guide.MCRGuideFilter=='@resource' or guide.MCRGuideGroup
    local quests=guide.MCRGuideFilter=='@quests'
    local input,known
    if quests then input,known=questInput()end
    if known and not input then questNonce=questNonce+1;input=questNonce end
    return table.concat({tostring(map.RMI),tostring(map.MCRPositionReady),tostring(map.MCRPositionIssue),
        tostring(age and age>=0 and age<=3),tostring(Nx.Tra.GOp and Nx.Tra.GOp.MapRouteUse),
        tostring(resource and MCR.Gathering and MCR.Gathering.revision),tostring(quests and MCR.Database and MCR.Database.revision),
        tostring(quests and MCR.Database and MCR.Database.completionReady),tostring(input),tostring(resource and policy.builtin),tostring(resource and policy.observedOnly),tostring(resource and policy.skillFilter),
        tostring(resource and skills.H),tostring(resource and skills.M),tostring(resource and skills.F),tostring(resource and skills.S),tostring(resource and skills.G)},':')
end
local function continentMaps(guide)
    if guide.SAC~=false then return end
    local continent=Nx.Map:ITCZ(guide.Map.RMI);local maps={}
    for id,zone in pairs(Nx.Map.MWI) do if type(zone)=='table' and zone.Con==continent then maps[id]=true end end
    return maps
end

-- Decode the original service data, not the quest/warehouse database. These
-- identifiers are private legacy guide indexes, not creature entry IDs.
function G:Candidates(guide,filter)
    if filter:sub(1,8)=='@vendor/' and MCR.GuideVendors then return MCR.GuideVendors:Candidates(guide,filter:sub(9)) end
    if filter=='@quests' then
        local maps=continentMaps(guide);local rows={}
        for _,row in ipairs(MCR.QuestGivers and MCR.QuestGivers:Candidates() or {}) do
            if not maps or maps[row.mapID] then rows[#rows+1]=row end
        end
        return rows
    end
    if filter=='@resource' then
        local folder=guide.MCRGuideCategory
        return MCR.Resources:Zones(folder.MCRResourceKind,folder.MCRResourceKey,{maps=continentMaps(guide)})
    end
    local result,seen={},{}
    local map=Nx.Map
    local excluded=guide:GHF()
    local continent=guide.SAC==false and math.floor((guide.Map.RMI or 0)/1000)
    local function add(id,name,mapID,x,y,faction,spawn)
        local zone=map.MWI[mapID]
        if not zone or not zone.Con or not finite(x) or not finite(y) or x<0 or y<0 or x>100 or y>100
            or x==0 and y==0 or faction==excluded or continent and zone.Con~=continent then return end
        local key=table.concat({mapID,x,y,name},':')
        if seen[key] then return end
        seen[key]=true
        result[#result+1]={id=id,name=name,zone=zone.Nam,floor=zone.MaL1 or 0,x=x/100,y=y/100,
            faction=faction==1 and 'Alliance' or faction==2 and 'Horde' or 'Neutral',
            mapID=mapID,spawn=spawn,key=key}
    end
    local mode=filter:byte()
    if mode==40 or mode==41 then
        local folder=guide.MCRGuideCategory
        local records=MCRLegacyData.NXVendorV or {}
        local function vendor(key,position,index)
            if type(position)~='string' then return end
            local mapID,x,y=strsplit('^',position)
            local _,name=strsplit('~',key)
            add(index,name or key,tonumber(mapID),tonumber(x),tonumber(y),0,1)
        end
        if mode==40 then vendor(folder.Nam,folder.VeP1,1)
        else
            local index=0
            for name in (folder.ItS1 or ''):gmatch('[^^]+') do
                index=index+1;vendor(name,records[name] and records[name].POS,index)
            end
        end
        return result
    end
    for continent=1,map.CoC do
        local data=Nx.GuD[filter] and Nx.GuD[filter][continent] or ''
        if data:byte()==32 then
            for offset=2,#data-5,6 do
                local faction,zone=data:byte(offset,offset+1)
                local x,y=Nx.Que:UnL(data:sub(offset+2,offset+5),true)
                add(1000000+offset,guide.MCRGuideCategory.Nam,map.NTMI[zone-35],x,y,faction-35,offset)
            end
        elseif data:byte()~=33 then
            for offset=1,#data-1,2 do
                local a,b=data:byte(offset,offset+1)
                local id=(a-35)*221+b-35
                local wire=Nx.NPCD[id]
                if wire then
                    local object=wire:sub(2)
                    local name,zone,location=Nx.Que:UnO(object)
                    if location and object:byte(location)==32 then
                        for point=location+1,#object-3,4 do
                            local x,y=Nx.Que:ULPO(object,point)
                            add(id,name,map.NTMI[zone],x,y,wire:byte()-35,point-location)
                        end
                    end
                end
            end
        end
    end
    return result
end

function G:Ensure(guide)
    if guide.MCRGuideUI or not U or not guide.Win1 or not guide.Li2 then return end
    local parent=guide.Win1.Frm
    local ui={}
    guide.MCRGuideUI=ui
    ui.nearest=U:NewButton(parent,'Navigate nearest',function() G:Navigate(guide) end)
    ui.selected=U:NewButton(parent,'Navigate selected',function() G:Navigate(guide,guide.MCRGuideSelected) end)
    ui.favorite=U:NewButton(parent,'Save to Favourites',function()
        if not MCR.FavoritesWindow then return end
        local point,err=MCR.Favorites:GuidePoint(guide)
        if point then MCR.FavoritesWindow:ImportPoint(point)else G:Status(guide,err)end
    end)
    ui.vendor=U:NewButton(parent,'Vendor details',function()if MCR.GuideVendors then MCR.GuideVendors:Details(guide)end end)
    ui.vendor:Hide()
    ui.status=U:Label(parent,'Choose a service category, then click a destination.',11)
    ui.empty=U:Label(guide.Li2.Frm,'',12,'blue')
    ui.empty:SetAllPoints(guide.Li2.Frm);ui.empty:SetJustifyH('CENTER');ui.empty:SetJustifyV('MIDDLE');ui.empty:Hide()
    parent:HookScript('OnUpdate',function(_,elapsed)
        if guide.MCRGuideJob then G:Step(guide) end
        ui.elapsed=(ui.elapsed or 0)+(elapsed or 0)
        if ui.elapsed>=.5 then
            ui.elapsed=0
            if (guide.MCRGuideCategory or guide.MCRGuideGroup) and not guide.MCRGuideJob and ui.context~=context(guide) then guide:Upd() end
        end
    end)
    parent:HookScript('OnHide',function()G:Cancel(guide);if MCR.GuideVendors then MCR.GuideVendors:Hide(guide)end end)
end
function G:Status(guide,text)
    guide.MCRGuideStatus=text
    if guide.MCRGuideUI then guide.MCRGuideUI.status:SetText(text) end
end
function G:Render(guide)
    self:Ensure(guide)
    local folder=guide.MCRGuideCategory
    if not folder then
        if MCR.GuideVendors then MCR.GuideVendors:Hide(guide)end
        if guide.MCRGuideUI then guide.MCRGuideUI.vendor:Hide()end
        if guide.MCRGuideUI then
            local ui=guide.MCRGuideUI;ui.selected:Disable();ui.empty:Hide();ui.context=context(guide)
            if guide.MCRGuideGroup and MCR.Resources then
                local rows=guide.Li2.MCRPager and guide.Li2.MCRPager.rows
                if rows and #rows==0 then ui.nearest:Disable() else ui.nearest:Enable() end
                self:Status(guide,(guide.MCRGuideGroup.Nam or 'Gather')..': choose a resource, or Navigate nearest. Recorded locations are possible spawns.')
            else ui.nearest:Disable();self:Status(guide,'Choose a service or Gather category, then a destination.') end
            if guide.MCRGuideJob then ui.nearest:Disable() end
        end
        return
    end
    local search=(guide.EdB:GetText() or ''):lower()
    local cacheKey=table.concat({tostring(folder),search,tostring(guide.SAC),tostring(guide:GHF()),context(guide),tostring(guide.MCRGuideSort)},'|')
    local cached=guide.MCRGuideCache
    local reusable=cached and cached.key==cacheKey and guide.MCRGuideFilter:byte()~=40 and guide.MCRGuideFilter:byte()~=41
    local rows=reusable and cached.source or self:Candidates(guide,guide.MCRGuideFilter)
    local visible,costs={},{}
    local quests=guide.MCRGuideFilter=='@quests'
    local map=guide.Map
    local position=map.MCRPositionReady and not map.MCRPositionIssue and finite(map.MCRMapSampleAt)
        and GetTime()-map.MCRMapSampleAt>=0 and GetTime()-map.MCRMapSampleAt<=3
    if reusable then visible=cached.rows else
    for _,row in ipairs(rows) do
        local matches=quests and tonumber(search) and row.questID==tonumber(search)
            or not (quests and tonumber(search)) and (search=='' or (row.name..' '..row.zone..' '..(row.quest or '')..' '..(row.searchText or '')):lower():find(search,1,true))
        if matches then
            row.cost=nil
            if not quests and not row.resource and position and MCR.Travel and Nx.Tra.GOp and Nx.Tra.GOp.MapRouteUse then
                local key=table.concat({row.mapID,row.x,row.y},':')
                if costs[key]==nil then
                    local wx,wy=map:GWP(row.mapID,row.x*100,row.y*100)
                    costs[key]=MCR.Travel:Estimate(map.RMI,map.PlX,map.PlY,row.mapID,wx,wy) or false
                end
                row.cost=costs[key] or nil
            end
            visible[#visible+1]=row
        end
    end
    table.sort(visible,function(a,b)
        local column=guide.MCRGuideSort
        if column then
            local key=column==2 and (quests and 'quest' or 'name') or column==3 and (quests and 'name' or 'zone')
                or column==4 and (quests and 'zone' or 'groups') or column==5 and (quests and 'level' or 'cost')
            local av,bv=key and a[key],key and b[key]
            if av~=bv and type(av)==type(bv) and (type(av)=='string' or type(av)=='number') then return av<bv end
        end
        if (a.cost or math.huge)~=(b.cost or math.huge) then return (a.cost or math.huge)<(b.cost or math.huge) end
        if quests and (a.mapID==map.RMI)~=(b.mapID==map.RMI) then return a.mapID==map.RMI end
        if quests and a.quest~=b.quest then return a.quest<b.quest end
        if a.name~=b.name then return a.name<b.name end
        if a.quest and a.quest~=b.quest then return a.quest<b.quest end
        if a.resource and a.zone~=b.zone then return a.zone<b.zone end
        return a.key<b.key
    end)
    guide.MCRGuideCache={key=cacheKey,source=rows,rows=visible}
    guide.MCRGuideBuilds=(guide.MCRGuideBuilds or 0)+1
    end
    if MCR.ListQuery then visible=MCR.ListQuery:Guide(guide,visible) end
    guide.MCRGuideRows=visible
    local list=guide.Li2
    local labels=quests and {'','Quest','Quest giver','Zone','Level'}
        or folder.MCRVendorKind and {'','Name','Zone','Position','Requirements'}
        or folder.MCRResourceKey and {'','Resource','Zone','Sources','Route'} or {'','Name','Zone','Position','Route'}
    if guide.MCRCountRows~=visible then
        local ids,count,byKey={},0,{}
        for _,row in ipairs(visible) do
            byKey[row.key]=row
            if row.questID and not ids[row.questID] then ids[row.questID]=true;count=count+1 end
        end
        guide.MCRCountRows=visible;guide.MCRQuestCount=count;guide.MCRRowsByKey=byKey
    end
    local selected=guide.MCRGuideSelected and guide.MCRRowsByKey[guide.MCRGuideSelected.key]
    guide.MCRGuideSelected=selected
    local function draw(list,row)
        list:ItS(2,quests and row.quest or row.name);list:ItS(3,quests and row.name or row.zone)
        list:ItS(4,quests and row.zone or row.resource and tostring(row.groups) or string.format('%.1f, %.1f',row.x*100,row.y*100))
        list:ItS(5,quests and tostring(row.level or '?') or row.vendor and row.requirements or row.resource and (row.areaOnly and 'Area only' or 'Indexed') or row.cost and 'Ready' or 'Unknown')
        local tooltip=row.name..' - '..row.zone
        if quests then tooltip=row.quest..' (#'..row.questID..')\n'..row.giverType..': '..tooltip..string.format(' (%.1f, %.1f)\nAvailable to accept',row.x*100,row.y*100) end
        if row.vendor then tooltip=tooltip..'\n'..row.requirements..'\nClick to navigate and view items / requirements.' end
        list:ISB('Guide',false,'Interface\\Icons\\'..(folder.Tx or 'INV_Misc_QuestionMark'),tooltip)
    end
    for index,label in ipairs(labels) do
        local column=list.Col[index]
        if column then column.Nam=label;if column.FSt then column.FSt:SetText(label) end end
    end
    if MCR.Pagination then
        MCR.Pagination:Bind(list,visible,tostring(folder)..'|'..search..'|'..tostring(guide.SAC)..'|'..tostring(guide.MCRGuideSort),draw,
            function(row)return guide.MCRGuideSelected and guide.MCRGuideSelected.key==row.key end)
    else
        list:Emp();for index,row in ipairs(visible) do list:ItA(index);draw(list,row);if selected==row then list.Sel=index end end;list:Upd()
    end
    if MCR.ListQuery then MCR.ListQuery:Header(list) end
    if guide.MCRGuideUI then
        local ui=guide.MCRGuideUI
        ui.context=context(guide)
        if #visible>0 then ui.nearest:Enable();ui.empty:Hide()
        else
            ui.nearest:Disable()
            ui.empty:SetText(quests and not (MCR.Database and MCR.Database.completionReady) and 'Waiting for completed quest history from the server.'
                or #rows>0 and 'No destinations match this search.'
                or quests and 'No available quests with a mapped giver match this character and continent.\nCompleted, accepted and unmet requirements are excluded.'
                or folder.MCRResourceKey and 'No locations match the current source and skill filters.\n/mcr gather changes these filters.'
                or guide.SAC==false and 'No verified destinations on this continent.\nEnable Show On All Continents in the Guide menu.'
                or __m('No verified destinations in this category.'))
            ui.empty:Show()
        end
        if selected then ui.selected:Enable() else ui.selected:Disable() end
        if folder.MCRVendorKind then
            ui.vendor:Show();if selected then ui.vendor:Enable()else ui.vendor:Disable()end
        else ui.vendor:Hide()end
        if MCR.GuideVendors then MCR.GuideVendors:Sync(guide,selected)end
        if MCR.Favorites and MCR.Favorites:GuidePoint(guide)then ui.favorite:Enable()else ui.favorite:Disable()end
        if guide.MCRGuideJob then ui.nearest:Disable();ui.selected:Disable() end
    end
    guide.Win1:SeT('Guide - '..folder.Nam)
    if quests then
        self:Status(guide,not (MCR.Database and MCR.Database.completionReady) and 'Waiting for completed quest history from the server.'
            or string.format('%d available quests / %d giver locations. %s',guide.MCRQuestCount,#visible,position and 'Search quest, giver, zone or quest ID. Click to navigate.' or 'Waiting for player position.'))
        return
    end
    self:Status(guide,string.format('%s: %d destinations. %s',folder.Nam,#visible,
        position and (folder.MCRResourceKey and 'Choose a zone; navigation scans every recorded coordinate.' or 'Click a destination or Navigate nearest.') or 'Waiting for player position.'))
end
function G:Cancel(guide)
    guide.MCRGuideJob=nil
end
function G:Complete(guide,result)
    if guide.MCRGuideUI and guide.MCRGuideUI.favorite then
        if MCR.Favorites and MCR.Favorites:GuidePoint(guide)then guide.MCRGuideUI.favorite:Enable()else guide.MCRGuideUI.favorite:Disable()end
    end
    if result.state~='active' then
        self:Status(guide,result.message or 'No verified route to this destination.')
        MCR:Print(__m('Guide: ')..guide.MCRGuideStatus)
        if guide.MCRGuideUI then guide.MCRGuideUI.nearest:Enable() end
        return false
    end
    guide.Map:GoP()
    if guide.MCRGuideSelected and guide.MCRGuideSelected.vendor and MCR.GuideVendors then
        MCR.GuideVendors:Details(guide,guide.MCRGuideSelected)
        if guide.MCRGuideUI then guide.MCRGuideUI.vendor:Enable()end
    end
    local issue=guide.Map.MCRRouteIssue
    self:Status(guide,issue and ('Destination set; route unavailable: '..issue)
        or ('Navigating to '..result.name..' - '..result.mapName..(result.targetType=='resource' and ' (possible location)' or '')))
    if guide.MCRGuideUI then
        guide.MCRGuideUI.nearest:Enable()
        if guide.MCRGuideSelected then guide.MCRGuideUI.selected:Enable() end
    end
    return not issue
end
function G:Step(guide)
    local job=guide.MCRGuideJob
    if not job then return end
    if job.candidates and questJobChanged(job)then guide.MCRGuideJob=nil;return end
    local ok,result=coroutine.resume(job.thread)
    if not ok then if guide.MCRGuideJob==job then guide.MCRGuideJob=nil end;error(result,0) end
    if guide.MCRGuideJob~=job then return end
    if result=='abort' then
        guide.MCRGuideJob=nil
        return self:Complete(guide,{state='failed',message='Position or gathering filters changed; choose the destination again.'})
    end
    if coroutine.status(job.thread)=='dead' then
        guide.MCRGuideJob=nil
        if result.state=='active' then
            if job.candidates then guide.MCRGuideSelected=job.candidates[result.candidateIndex]
            else for _,row in ipairs(guide.MCRGuideRows or {}) do if row.mapID==result.mapID then guide.MCRGuideSelected=row;break end end end
        end
        return self:Complete(guide,result)
    end
    self:Status(guide,(job.candidates and 'Searching quest giver routes... ' or 'Searching recorded gathering locations... ')..job.work)
end
function G:NavigateResource(guide,row)
    local folder=guide.MCRGuideCategory or guide.MCRGuideGroup
    if not folder or not MCR.Resources then return false end
    if not MCR.Navigation then self:Status(guide,'Navigation is not ready.');return false end
    local maps=continentMaps(guide)
    local keys
    if row then maps=row.mapID and {[row.mapID]=true} or {}
    elseif folder.MCRResourceKey then
        maps={};for _,zone in ipairs(guide.MCRGuideRows or {}) do if zone.mapID then maps[zone.mapID]=true end end
    elseif guide.MCRGuideGroup and guide.Li2.MCRPager and guide.Li2.MCRPager.rows then
        keys={}
        local function include(item)
            if type(item)~='table' then return end
            if item.MCRResourceKey then keys[item.MCRResourceKind..':'..item.MCRResourceKey]=true
            else for _,child in ipairs(item) do include(child) end end
        end
        for _,entry in ipairs(guide.Li2.MCRPager.rows) do include(entry.item) end
    end
    local job={work=0,map=guide.Map.RMI,revision=MCR.Gathering.revision,search=guide.EdB:GetText(),continents=guide.SAC}
    guide.MCRGuideJob=job
    job.thread=coroutine.create(function()
        local started=debugprofilestop and debugprofilestop() or 0;local chunk=0
        return MCR.Navigation:Resource(folder.MCRResourceKind,folder.MCRResourceKey,{owner=self.owner,maps=maps,keys=keys,stableFilters=true,checkpoint=function()
            job.work=job.work+1;chunk=chunk+1
            if guide.Map.RMI~=job.map or MCR.Gathering.revision~=job.revision then coroutine.yield('abort') end
            if chunk>=4096 or debugprofilestop and debugprofilestop()-started>=4 then
                coroutine.yield();chunk=0;started=debugprofilestop and debugprofilestop() or 0
            end
        end})
    end)
    if guide.MCRGuideUI then guide.MCRGuideUI.nearest:Disable();guide.MCRGuideUI.selected:Disable() end
    self:Step(guide)
    return true
end
function G:Navigate(guide,row)
    if guide.MCRGuideGroup or guide.MCRGuideCategory and guide.MCRGuideCategory.MCRResourceKey then return self:NavigateResource(guide,row) end
    if row and row.vendor and MCR.GuideVendors then
        MCR.GuideVendors:Details(guide,row)
        if row.point.battleground and guide.Map.RMI~=row.mapID then
            self:Status(guide,'This vendor is inside Alterac Valley. Use Thanthaldis Snowgleam (Alliance) or Jekyll Flandring (Horde) outside.');return false
        end
    end
    local candidates=row and {row} or guide.MCRGuideRows or {}
    if guide.MCRGuideFilter=='@quests' then
        local current={};local db=MCR.Database
        db:ReadPlayerContext();db:ReadAccepted()
        for _,candidate in ipairs(candidates) do if db:CanOffer(candidate.questID,true) then current[#current+1]=candidate end end
        candidates=current
        if #candidates==0 then
            MCR.QuestGivers.revision=nil;guide.MCRGuideCache=nil;guide:Upd()
            self:Status(guide,'This quest is no longer available to accept. The previous destination is preserved.')
            return false
        end
    end
    if not guide.MCRGuideCategory or #candidates==0 then return false end
    if not MCR.Navigation then self:Status(guide,'Navigation is not ready.');return false end
    if #candidates>100 then
        local db=MCR.Database
        local job={candidates=candidates,work=0,map=guide.Map.RMI,questRevision=db and db.revision,
            questDatabase=db,questContext=db and db.context,questOffer=db and db.CanOffer,questInput=questInput(),
            questAccepted=db and db.accepted,questAvailable=db and db.available,
            questCompleted=db and db.completed,questReady=db and db.completionReady,
            search=guide.EdB:GetText(),continents=guide.SAC}
        guide.MCRGuideJob=job
        job.thread=coroutine.create(function()
            local started=debugprofilestop and debugprofilestop() or 0;local chunk=0
            return MCR.Navigation:NPC(candidates,{owner=self.owner,checkpointEvery=1,checkpoint=function()
                job.work=job.work+1;chunk=chunk+1
                if guide.Map.RMI~=job.map or (MCR.Database and MCR.Database.revision)~=job.questRevision then coroutine.yield('abort') end
                local pause=chunk>=32 or debugprofilestop and debugprofilestop()-started>=4
                if (pause or job.work>=#candidates)and questJobChanged(job)then coroutine.yield('abort')end
                if pause then
                    coroutine.yield();chunk=0;started=debugprofilestop and debugprofilestop() or 0
                end
            end})
        end)
        guide.MCRGuideUI.nearest:Disable();guide.MCRGuideUI.selected:Disable();self:Step(guide);return true
    end
    local result=MCR.Navigation:NPC(candidates,{owner=self.owner})
    if result.state=='active' then guide.MCRGuideSelected=candidates[result.candidateIndex] end
    return self:Complete(guide,result)
end
function G:Layout(guide,left,top,right,height)
    self:Ensure(guide)
    local ui=guide.MCRGuideUI
    if not ui then return end
    local parent=guide.Win1.Frm
    local function place(frame,x,y,width,h)
        frame:ClearAllPoints();frame:SetPoint('TOPLEFT',parent,'TOPLEFT',x,-y);frame:SetWidth(math.max(1,width));frame:SetHeight(math.max(1,h))
    end
    local width=math.floor((right-6)/2)
    local font=MCR.E.db.general.fontSize or 11
    local buttonHeight,statusHeight=math.max(24,font+10),math.max(34,font*2+8)
    local inset=30+buttonHeight*2+8+statusHeight+6
    place(ui.nearest,left+16,top+30,width,buttonHeight);place(ui.selected,left+22+width,top+30,width,buttonHeight)
    local vendors=guide.MCRGuideCategory and guide.MCRGuideCategory.MCRVendorKind
    place(ui.favorite,left+16,top+34+buttonHeight,vendors and width or right,buttonHeight)
    place(ui.vendor,left+22+width,top+34+buttonHeight,width,buttonHeight)
    place(ui.status,left+16,top+38+buttonHeight*2,right,statusHeight)
    place(guide.Li2.Frm,left+16,top+inset,right,height-inset)
    MCR.LegacyUI:List(guide.Li2,right,math.max(1,height-inset),guide.MCRGuideFilter=='@quests' and {28,.36,.28,.26,1}
        or vendors and {28,.28,.22,65,1} or guide.MCRGuideCategory and {28,.36,.27,65,1} or {28,.42,.15,.15,1})
    if MCR.GuideVendors then MCR.GuideVendors:Layout(guide)end
end

-- Keep folder/item identity in the original hierarchy, but format only one page.
local folderUpdate=Nx.Map.Gui.UpL1
function Nx.Map.Gui:UpL1(list,depth,side)
    local P=MCR.Pagination
    if not P then return folderUpdate(self,list,depth,side) end
    if list==self.Li2 and self.MCRGuideCategory then return end
    local folder=self.PaH[depth]
    if folder and folder.Ite then self:IUF(folder) end
    local search=side==1 and '' or (self.EdB:GetText() or ''):lower()
    local key=table.concat({tostring(folder),tostring(folder and #folder),tostring(folder and folder[1]),search,tostring(self:GHF()),tostring(list.MCRPageSort)},'|')
    local cache=list.MCRFolderCache
    if not cache or cache.key~=key then
        local rows={}
        for index,item in ipairs(folder or {}) do
            local name
            if type(item)=='number' then
                if search~='' or list.MCRPageSort then name=GetItemInfo(item) end
                name=name or tostring(item)
            elseif not item.T or self:CaT2(item) then
                name=item.FiT1 or item.Nam or ''
                if name:byte()==64 then name=Nx.GuA[name:sub(2)] or name end
            end
            if name and (search=='' or name:lower():find(search,1,true)) then rows[#rows+1]={id=index,item=item,name=name} end
        end
        if list.MCRPageSort then
            local column=list.MCRPageSort
            table.sort(rows,function(a,b)
                local function value(row)
                    local item=row.item;local text=column==2 and row.name or type(item)=='table' and (column==3 and item.Co21 or column==4 and item.Co3 or item.Co4) or ''
                    return tostring(text or ''):gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''):lower()
                end
                local av,bv=value(a),value(b)
                if av~=bv then return av<bv end
                return a.id<b.id
            end)
        end
        cache={key=key,rows=rows};list.MCRFolderCache=cache
    end
    local display=MCR.ListQuery and MCR.ListQuery:Folder(self,list,cache.rows,folder,side) or cache.rows
    P:Bind(list,display,key..':'..tostring(self.MCRCheckboxRevision),function(target,row)
        local item=row.item;target.Dat[target.Num]=row.id
        if type(item)=='number' then
            Nx.Ite:Loa1(item)
            local name,link,_,_,_,_,_,_,_,texture=GetItemInfo(item)
            target:ItS(2,name and ((link and link:sub(1,10) or '')..name) or (item..'?'))
            target:ISB('Guide',false,texture or 'Interface\\Icons\\INV_Misc_QuestionMark',link and ('!'..link))
        else
            local name=item.Nam or ''
            if name:byte()==64 then name=Nx.GuA[name:sub(2)] or name end
            local branch=item[1] or item.Ite
            target:ItS(2,(branch and '|cff8fdf8f' or '|cffdfdfdf')..name..(branch and '  |cffbf6f6f>>' or ''))
            if side==2 then
                target:ItS(3,item.Co21 or '');target:ItS(4,item.Co3 or '');target:ItS(5,item.Co4 or '')
                if search~='' and item.FiT1 and not item.Co4 then
                    local match=item.FiT1:lower():find(search,1,true)
                    if match then for index=match,10,-1 do
                        if item.FiT1:byte(index)==10 or index==10 then
                            target:ItS(5,item.FiT1:sub(index+1,item.FiT1:find('\n',index+1,true)));break
                        end
                    end end
                end
            end
            local texture=item.Tx
            if not texture then for index=#self.PaH,1,-1 do texture=self.PaH[index].Tx;if texture then break end end end
            target:ISB('Guide',self:ISF2(item),'Interface\\Icons\\'..(texture or 'INV_Misc_QuestionMark'),item.Lin and ('!'..item.Lin..'^'..(item.Tip or '')) or item.Tip)
        end
    end)
end

-- Selection checks recurse through the full folder tree. Cache both false and
-- true until a map selection or tree mutation actually changes that state.
function G:InvalidateChecks(guide)
    guide.MCRCheckboxRevision=(guide.MCRCheckboxRevision or 0)+1
    guide.MCRChecks=nil
end
local isSelected=Nx.Map.Gui.ISF2
function Nx.Map.Gui:ISF2(folder)
    if self.MCRCheckSource~=self.ShF then G:InvalidateChecks(self);self.MCRCheckSource=self.ShF end
    self.MCRChecks=self.MCRChecks or setmetatable({},{__mode='k'})
    local value=self.MCRChecks[folder]
    if value==nil then value=isSelected(self,folder) and true or false;self.MCRChecks[folder]=value end
    return value
end
local selectFolder=Nx.Map.Gui.ASF
function Nx.Map.Gui:ASF(...)
    local nested=self.MCRSelecting;self.MCRSelecting=true
    if not nested then G:InvalidateChecks(self) end
    selectFolder(self,...);self.MCRSelecting=nested
end
local clearSelections=Nx.Map.Gui.CSF
function Nx.Map.Gui:CSF(...)
    G:InvalidateChecks(self);return clearSelections(self,...)
end
local update=Nx.Map.Gui.Upd
function Nx.Map.Gui:Upd(...)
    local job=self.MCRGuideJob
    if job and (job.search~=self.EdB:GetText() or job.continents~=self.SAC
        or job.candidates and questJobChanged(job)
        or not job.candidates and job.revision~=(MCR.Gathering and MCR.Gathering.revision)) then G:Cancel(self) end
    if MCR.Resources then MCR.Resources:Install(self) end
    if MCR.GuideVendors then MCR.GuideVendors:Install(self)end
    update(self,...);G:Render(self)
end
local selectRow=Nx.Map.Gui.OLED
function Nx.Map.Gui:OLED(list,event,selected,value,click,...)
    if event~='sort' then G:Cancel(self) end
    if event=='sort' and MCR.Pagination and not (list==self.Li2 and self.MCRGuideCategory) then
        if MCR.ListQuery and MCR.ListQuery.states[list] then return MCR.ListQuery:Sort(list,value) end
        list.MCRPageSort=list.MCRPageSort~=value and value or nil;self:Upd();return
    end
    if list==self.Li2 and self.MCRGuideCategory then
        local row=self.MCRGuideRows and self.MCRGuideRows[list:IGD(selected)]
        if (event=='select' or event=='mid' or event=='button') and row then
            self.MCRGuideSelected=row
            if self.MCRGuideUI and MCR.Favorites then
                if MCR.Favorites:GuidePoint(self)then self.MCRGuideUI.favorite:Enable()else self.MCRGuideUI.favorite:Disable()end
            end
            return G:Navigate(self,row)
        elseif event=='sort' then
            if MCR.ListQuery then MCR.ListQuery:Sort(list,value)
            elseif MCR.Pagination then self.MCRGuideSort=self.MCRGuideSort~=value and value or nil;G:Render(self)
            else list:CoS2(value);list:Upd() end
            return
        elseif event=='menu' then return self:OpM(self.MCRGuideCategory) end
    end
    local depth=list==self.Li2 and #self.PaH or math.max(#self.PaH-1,1)
    local parent=self.PaH[depth]
    local folder=parent and parent[list:IGD(selected)]
    local filter=filterFor(self,folder)
    if filter and (event=='select' or event=='mid' or event=='button') then
        self.PHS[depth]=selected;self.MCRGuideCategory=folder;self.MCRGuideFilter=filter;self.MCRGuideSelected=nil;self.MCRGuideGroup=nil
        if event=='button' and folder.MCRResourceKey and folder.T then self:ASF(folder,not value) end
        self:Upd()
        if MCR.LegacyUI then MCR.LegacyUI:Style(self.Win1) end
        -- Category icons control map visibility; navigation is an explicit action.
        if event=='button' and not folder.MCRResourceKey and folder.Per then self:ASF(folder,not value);self:UMI1() end
        return
    end
    self.MCRGuideCategory=nil;self.MCRGuideFilter=nil;self.MCRGuideRows=nil;self.MCRGuideSelected=nil
    self.MCRGuideGroup=type(folder)=='table' and folder.MCRResourceGroup and folder or nil
    if event=='button' and self.MCRGuideGroup then
        self:ASF(folder,not value);self:Upd();return
    end
    for index,label in ipairs({'','Name','Info','Info2','Info3'}) do
        local column=self.Li2.Col[index]
        if column then column.Nam=label;if column.FSt then column.FSt:SetText(label) end end
    end
    return selectRow(self,list,event,selected,value,click,...)
end
local back=Nx.Map.Gui.Bac
function Nx.Map.Gui:Bac(...)
    G:Cancel(self)
    local resource=self.MCRGuideCategory and self.MCRGuideCategory.MCRResourceKey
    self.MCRGuideCategory=nil;self.MCRGuideFilter=nil;self.MCRGuideRows=nil;self.MCRGuideSelected=nil
    if resource then
        local folder=self.PaH[#self.PaH];self.MCRGuideGroup=folder and folder.MCRResourceGroup and folder or nil
        self:Upd();return
    end
    local parent=self.PaH[#self.PaH-1];self.MCRGuideGroup=parent and parent.MCRResourceGroup and parent or nil
    return back(self,...)
end

function MCR:OpenGuide(toggle,guide)
    local map=Nx.Map:GeM(1)
    guide=guide or map and map.Gui
    if not self.ready or not guide or not guide.Win1 then
        self:Print(__m('Guide is not ready. Check the first Lua error.'));return false
    end
    local show=not (toggle and guide.Win1:IsShown())
    if show then guide:Upd() end
    if not guide.MCRGuideCategory then guide.Win1:SeT('Guide') end
    guide.Win1:Show(show)
    if show and self.LegacyUI then self.LegacyUI:Style(guide.Win1) end
    return true
end
function Nx.Map.Gui:TS_() return MCR:OpenGuide(true,self) end
function Nx.Map:OBTG() return MCR:OpenGuide(true,self.Gui) end
function Nx:NXGuideKeyToggleShow() return MCR:OpenGuide(true) end
