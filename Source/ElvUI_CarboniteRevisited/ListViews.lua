local MCR=MortoizeCarboniteRevisited
if not MCR or MCR.blocked or not MCR.ListQuery then return end
local Q=MCR.ListQuery
local function field(key,label,kind,column)return {key=key,label=label,kind=kind or 'text',column=column}end
local function number(value)local n=tonumber(Q:Plain(value));return n and n==n and n or nil end
local function position(map,x,y)
    local name=Nx.MITN and Nx.MITN[map] or Nx.Map.MWI[map] and Nx.Map.MWI[map].Nam or '?'
    return {name:lower(),x or 0,y or 0,text=name..(x and string.format(' %.1f, %.1f',x,y) or '')}
end
local resultSchemas={
    quests={field('quest','Quest','text',2),field('giver','Quest giver','text',3),field('zone','Zone','enum',4),field('level','Level','number',5)},
    resource={field('name','Resource','text',2),field('zone','Zone','enum',3),field('groups','Sources','number',4),field('route','Route','enum',5)},
    service={field('name','Name','text',2),field('zone','Zone','enum',3),field('position','Position','position',4),field('route','Route','enum',5)},
    vendor={field('name','Name','text',2),field('zone','Zone','enum',3),field('position','Position','position',4),field('requirements','Requirements','text',5)},
    guild={field('name','Name','text',1),field('class','Class','enum',2),field('level','Level','number',3),field('rank','Rank','enum',4),field('zone','Zone','enum',5),field('status','Status','enum',6)},
}
resultSchemas.guild[4].order=function(row)return row.rankIndex end
resultSchemas.guild[6].order=function(row)return row.online and 0 or 1 end
function Q:Guide(guide,rows)
    local mode=guide.MCRGuideFilter=='@quests' and 'quests' or guide.MCRGuideCategory.MCRVendorKind and 'vendor' or guide.MCRGuideCategory.MCRResourceKey and 'resource' or 'service'
    local key='Guide/results/'..guide.MCRGuideFilter..'/'..(guide.MCRGuideCategory.MCRResourceKey or '')
    return self:Run(guide.Li2,rows,key,resultSchemas[mode],function(row,column)
        local k=column.key
        if k=='quest' then return row.quest elseif k=='giver' then return row.name
        elseif k=='level' then return row.level and row.level>0 and row.level or UnitLevel('player')
        elseif k=='position' then return position(row.mapID,row.x and row.x*100,row.y and row.y*100)
        elseif k=='route' then return row.resource and (row.areaOnly and 'Area only' or 'Indexed') or row.cost and 'Ready' or 'Unknown' end
        return row[k]
    end,function()MCR.Guide:Cancel(guide);MCR.Guide:Render(guide)end)
end
function Q:Folder(guide,list,rows,folder,side)
    local previous=list.MCRFolderQuery
    if previous and previous.rows==rows and previous.folder==folder and previous.side==side then
        return self:Run(list,rows,previous.key,previous.schema,previous.getter,previous.changed)
    end
    local schema={field('name','Name','text',2)};local kind='folder';local populated={}
    for _,row in ipairs(rows) do
        local item=row.item
        if type(item)=='table' then
            if item.MCRItemID then kind='items' elseif item.MId or item.IMI then kind='zones' end
            for column,key in pairs({[3]='Co21',[4]='Co3',[5]='Co4'}) do if item[key] and item[key]~='' then populated[column]=true end end
        end
    end
    if side==2 then
        if kind=='items' then
            schema[#schema+1]=field('requiredLevel','Required level','number',3);schema[#schema+1]=field('itemLevel','Item level','number',3)
            schema[#schema+1]=field('source','Source','text',4)
        elseif kind=='zones' then
            schema[#schema+1]=field('levels','Level range','range',3)
            schema[#schema+1]=field('levelKind','Level range type','enum',3)
            if populated[4] then schema[#schema+1]=field('fishing','Fishing','number',4) end
        else
            for column=3,5 do if populated[column] then schema[#schema+1]=field('info'..column,folder and folder.MCRResourceGroup and column==3 and 'Materials' or (list.Col[column].Nam or 'Info'),'text',column) end end
        end
    end
    local path={};for _,part in ipairs(guide.PaH) do path[#path+1]=self:Plain(part.Nam or '') end
    local key='Guide/folder/'..table.concat(path,'/')..'/'..side..'/'..kind
    local getter=function(row,column)
        local item=row.item;local k=column.key
        if k=='name' then return type(item)=='table' and item.Nam or row.name end
        if type(item)~='table' then return end
        if k=='requiredLevel' then return item.MCRRequiredLevel elseif k=='itemLevel' then return item.MCRItemLevel
        elseif k=='source' then return item.Co3 elseif k=='fishing' then local map=Nx.Map.MWI[item.MId or item.IMI];return map and tonumber(map.Fis)
        elseif k=='levels' or k=='levelKind' then
            local map=Nx.Map.MWI[item.MId or item.IMI]
            local native=Nx.MITN1[item.MId or item.IMI];local wire=native and Nx.Zon1[native]
            if wire then local _,lo,hi=strsplit('!',wire);lo,hi=tonumber(lo),tonumber(hi)
                if k=='levelKind' then return map and map.Cit and 'City' or lo==0 and 'Any' or lo and 'Range' or 'Unknown' end
                if lo and lo>0 and not (map and map.Cit) then return {lo,hi or lo} end
            end
        else return item[k=='info3' and 'Co21' or k=='info4' and 'Co3' or 'Co4'] end
    end
    local changed=function()MCR.Guide:Cancel(guide);guide:Upd()end
    list.MCRFolderQuery={rows=rows,folder=folder,side=side,key=key,schema=schema,getter=getter,changed=changed}
    return self:Run(list,rows,key,schema,getter,changed)
end
function Q:Guild(view,rows)
    return self:Run(view.guildPager,rows,'Social/Guild',resultSchemas.guild,function(row,column)
        if column.key=='status' then return row.online and 'Online' or 'Offline' end
        return row[column.key]
    end,function()view:ResetGuildScroll();view:GuildRows()end)
end
-- Preserve typed item metadata at the original decoder, never by parsing the UI.
local item=Nx.Map.Gui.IAI
function Nx.Map.Gui:IAI(folder,id,...)
    local result=item(self,folder,id,...);local row=folder[#folder]
    local wire=CarboniteItems and CarboniteItems.Items and CarboniteItems.Items[id]
    if row and wire then
        local data=strsplit('\t',wire);row.MCRItemID=id
        row.MCRRequiredLevel=data:byte(3)-35;row.MCRItemLevel=(data:byte(4)-35)*221+data:byte(5)-35;row.MCRQuality=data:byte(6)-35
    end
    return result
end
local function window(list)
    local frame=list.Frm
    while frame do if frame.NxW then return frame.NxW end;frame=frame:GetParent() end
end
local function restore(list)
    local source=list.MCRFullSource
    if not source then return end
    local selected=list.MCRViewIndices and list.MCRViewIndices[list.Sel] or source.selected
    list.Sel=selected or 0;list.MCRSelectedPayload=selected and source.dat[selected]
    if list.MCRSelectedPayload~=nil then
        for index=1,source.num do if index~=selected and source.dat[index]==list.MCRSelectedPayload then list.MCRSelectedPayload=nil;break end end
    end
    list.Num=source.num;list.Dat=source.dat;list.BuD=source.buttons;list.Off=source.offsets
    for i,column in ipairs(list.Col) do column.Dat=source.columns[i] end
    list.MCRFullSource=nil;list.MCRViewIndices=nil
end
local empty=Nx.Lis.Emp
local addColumn=Nx.Lis.CoA
function Nx.Lis:CoA(...)
    restore(self);self.MCRSourceDirty=true;return addColumn(self,...)
end
function Nx.Lis:Emp(...)
    restore(self);self.MCRSourceDirty=true;self.MCRSourceRevision=(self.MCRSourceRevision or 0)+1
    return empty(self,...)
end
local add=Nx.Lis.ItA
function Nx.Lis:ItA(...)
    restore(self);self.MCRSourceDirty=true;return add(self,...)
end
local set=Nx.Lis.ItS
function Nx.Lis:ItS(...)
    if not (self.MCRPager and self.MCRPager.rows) then self.MCRSourceDirty=true end
    return set(self,...)
end
local function project(data,indices,count)
    if not data then return end
    local result={};local reverse={};for new,old in ipairs(indices) do reverse[old]=new end
    for key,value in pairs(data) do
        if type(key)=='number' and key~=0 then
            local abs=math.abs(key);local row=abs%1000000;local block=abs-row;local target=reverse[row]
            if row>=1 and row<=count then if target then result[(key<0 and -1 or 1)*(block+target)]=value end
            else result[key]=value end
        else result[key]=value end
    end
    return result
end
function Q:LegacySchema(list,rows,win)
    local owner=list.Use;local name=win.Nam;local schema={};local context=name
    if name=='NxSocial' then context=context..'/'..tostring(Nx.Soc.TaS1) end
    if name=='NxQuestList' then context=context..'/'..tostring(owner and owner.TaS1) end
    local isQuest=name=='NxQuestList';local isFavorite=name=='NxFav' and owner and owner.ItL==list
    local levelById={};local header;local parentByQuest={}
    for _,row in ipairs(rows) do
        if isQuest and owner and owner.TaS1==4 then
            local wire=Nx.Que.FrQ and Nx.Que.FrQ[row.ordinal-1]
            if wire then
                local typ,id,_,_,level=strsplit('^',wire)
                if typ=='T' then row.questID=tonumber(id);row.level=tonumber(level);parentByQuest.player=row.ordinal;row.group=row.ordinal;row.parent=header
                elseif typ=='O' then row.parent=parentByQuest.player;row.group=parentByQuest.player;row.level=rows[row.parent] and rows[row.parent].level
                elseif wire:sub(1,1)=='H' then header=row.ordinal end
            end
        end
        if isQuest and type(row.payload)=='number' and row.payload>0 then
            local id=math.floor(row.payload/65536);row.questID=id
            if not levelById[id] then
                local quest=Nx.Que.ITQ[id];if quest then local title,_,level=Nx.Que:Unp(quest[1]);levelById[id]={title,level} else levelById[id]={} end
            end
            row.level=levelById[id][2];if row.level and row.level<=0 then row.level=UnitLevel('player') end
            if parentByQuest[id] then row.parent=parentByQuest[id] else parentByQuest[id]=row.ordinal;row.parent=header end
            row.group=parentByQuest[id]
        elseif isQuest and list.MCRFullSource.dat[row.ordinal+10000000] then header=row.ordinal end
        if isFavorite and owner.CuF then
            local typ,flags,title,where=owner:PaI1(owner.CuF[row.ordinal]);row.enabled=flags and bit.band(flags:byte()-35,1)>0
            row.favoriteType=typ;row.title=title
            if where and (typ=='T' or typ=='t') then local map,x,y=owner:PIT(where);row.position=position(map,x,y)
            elseif where and typ=='N' then local _,map,x,y=owner:PIN(where);row.position=position(map,x,y) end
        end
    end
    if name=='NxFav' and not isFavorite and owner and owner.Fol then
        local parents={}
        local function visit(folder,parent)parents[folder]=parent;for _,child in ipairs(folder) do if type(child)=='table' then
            parents[child]=folder;if child.T=='F' then visit(child,folder) end
        end end end
        visit(owner.Fol,nil);local ordinals={[owner.Fol]=1}
        for _,row in ipairs(rows) do if type(row.payload)=='table' then ordinals[row.payload]=row.ordinal end end
        for _,row in ipairs(rows) do if type(row.payload)=='table' then row.parent=ordinals[parents[row.payload]] end end
    end
    if name=='NxSocial' and Nx.Soc.TaS1==2 then
        local section
        for _,row in ipairs(rows) do
            if not row.payload and self:Plain(row.cells[2]):find('Active',1,true) then section=row.ordinal
            elseif section and row.payload then row.parent=section end
        end
    end
    if isQuest then
        schema={field('column2','Quest','text',2),field('level','Level','number',2)}
        if not owner or owner.TaS1~=4 then schema[#schema+1]=field('column4',owner and owner.TaS1==2 and 'Completed' or 'Tag / location',owner and owner.TaS1==2 and 'time' or 'text',4) end
    end
    for index,column in ipairs(list.Col) do
        local label=self:Plain(column.Nam or '')
        if label~='' and not isQuest then
            local lower=label:lower();local kind='text'
            if lower=='lvl' or lower=='level' or label=='#' then kind='number'
            elseif lower=='class' or lower=='zone' or lower=='rank' or lower=='status' or lower=='type' then kind='enum'
            elseif lower=='time' then kind='time' elseif lower=='position' or lower=='location' then kind='position' end
            if isQuest and owner and owner.TaS1==2 and index==4 then kind='time' end
            schema[#schema+1]=field('column'..index,label,kind,index)
        end
    end
    if name=='NxSocial' and Nx.Soc.TaS1==2 then schema[#schema+1]=field('age','Seen seconds ago','number',1) end
    if isFavorite then schema[#schema+1]=field('enabled','Enabled','boolean',1) end
    return schema,context,function(row,column)
        local key=column.key
        if key=='level' then return row.level elseif key=='enabled' then return row.enabled end
        local cell=row.cells[column.column]
        if name=='NxSocial' and Nx.Soc.TaS1==2 then
            local seen=Nx.Soc.PuA and Nx.Soc.PuA[row.payload]
            if key=='age' then return seen and GetTime()-seen.Tim1 end
            if column.column==1 then return row.parent and 'Active' or seen and 'Found' or row.payload and 'Saved' end
            if column.column==5 and seen then return Nx.MITN[seen.MId] end
        end
        if name=='NxEventsList' then
            local event=Nx.UEv.Sor and Nx.UEv.Sor[row.ordinal]
            if event then
                if column.kind=='time' then return event.NXTime elseif column.kind=='number' then return event.NXKills
                elseif column.kind=='position' then return position(event.NXMapId,event.NXX,event.NXY) end
            end
        end
        if isFavorite then
            if column.column==2 then return row.favoriteType elseif column.column==3 then return row.title elseif column.column==4 then return row.position end
        end
        if isQuest and owner and owner.TaS1==2 and column.column==4 and row.questID then local _,stamp=Nx:GeQ(row.questID);return stamp end
        if column.kind=='number' or column.kind=='time' then return number(cell) end
        return self:Plain(cell)
    end
end
function Q:Legacy(list)
    if list.MCRQueryBusy or list.ShA or list.FrD or #list.Col==0 or not list.Dat then return end
    local win=window(list);if not win then return end
    if not list.MCRFullSource or list.MCRSourceDirty then
        local source={num=list.Num,dat=list.Dat,buttons=list.BuD,offsets=list.Off,columns={},rows={},version=list.MCRSourceRevision}
        for i,column in ipairs(list.Col) do source.columns[i]=column.Dat end
        for index=1,list.Num do
            local row={ordinal=index,payload=list.Dat[index],cells={}}
            for i,column in ipairs(list.Col) do row.cells[i]=column.Dat[index] end;source.rows[index]=row
        end
        list.MCRFullSource=source;list.MCRSourceDirty=nil
        source.schema,source.context,source.getter=self:LegacySchema(list,source.rows,win)
        source.selected=list.MCRSelectedSource or list.Sel;list.MCRSelectedSource=nil
        if list.MCRSelectedPayload~=nil and list.MCRSelectedPayload~=0 then
            for i,row in ipairs(source.rows) do if row.payload==list.MCRSelectedPayload then source.selected=i;break end end
        end
        list.MCRSelectedPayload=nil
    end
    local source=list.MCRFullSource
    if #source.schema==0 then return end
    local result,state=self:Run(list,source.rows,'Native/'..source.context..'/'..tostring(#list.Col),source.schema,source.getter,nil,source.version)
    if source.applied==state.revision then return end
    source.applied=state.revision;local indices={};for i,row in ipairs(result) do indices[i]=row.ordinal end
    list.MCRViewIndices=indices;list.MCRSourceToView={};for i,index in ipairs(indices) do list.MCRSourceToView[index]=i end
    list.Num=#indices;list.Dat=project(source.dat,indices,source.num);list.BuD=project(source.buttons,indices,source.num);list.Off=project(source.offsets,indices,source.num)
    for i,column in ipairs(list.Col) do column.Dat=project(source.columns[i],indices,source.num) end
    list.SCI=nil;list.Sor=true;list.Sel=list.MCRSourceToView[source.selected] or 0
end
function Q:OriginalIndex(list,index)return list.MCRViewIndices and list.MCRViewIndices[index] or index end
local selectRow=Nx.Lis.Sel1
function Nx.Lis:Sel1(index,...)
    if self.MCRSourceDirty then self.MCRSelectedSource=index end
    return selectRow(self,index,...)
end
local favoriteSelect=Nx.Fav.OILE
function Nx.Fav:OILE(event,selected,value,click,...)
    local original=Q:OriginalIndex(self.ItL,selected)
    if not self.ItL.MCRViewIndices then return favoriteSelect(self,event,selected,value,click,...) end
    self.CII=original;self.Sid=2
    if event=='menu' then self.ItM:Show(self.CuF and true or -1);self.ItM:Ope()
    elseif event=='button' then self:SIF(original,0xfe,value and 1 or 0) end
    self:SeI1(original);self:Upd()
end
