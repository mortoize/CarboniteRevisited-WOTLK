local M=MortoizeCarboniteRevisited
if not M or M.blocked then return end
local F={revision=1,cache=setmetatable({},{__mode='k'}),owner={}}
M.Favorites=F
local legacy=Nx.Fav
local function finite(v)return type(v)=='number' and v==v and v>-math.huge and v<math.huge end
local function copy(value,seen)
    if type(value)~='table' then return value end
    seen=seen or {};if seen[value] then return seen[value] end
    local result={};seen[value]=result;for k,v in pairs(value)do result[k]=copy(v,seen)end;return result
end
F.Copy=copy
function F:T(en,hu)return M:Settings().favoritesLanguage=='hu' and hu or en end
function F:Root()return legacy.Fol or MCRLegacyData and MCRLegacyData.NXFav end
function F:Library()
    if self.libraryRevision==self.revision and self.libraryRoot==self:Root()then return self.library end
    local rows,seen,byValue={},{},{}
    local function walk(parent,depth)
        if type(parent)~='table' or seen[parent]then return end;seen[parent]=true
        for index,value in ipairs(parent)do if type(value)=='table' then
            rows[#rows+1]={value=value,parent=parent,index=index,depth=depth,folder=value.T=='F',name=value.Name or '?'}
            byValue[value]=rows[#rows]
            if value.T=='F' then walk(value,depth+1)end
        end end
    end
    walk(self:Root(),0);self.library=rows;self.libraryRoot=self:Root();self.libraryByValue=byValue;self.libraryRevision=self.revision;return rows
end
function F:Attached(value)
    if value==self:Root() then return value~=nil end
    self:Library();local row=self.libraryByValue[value];return row~=nil,row
end
function F:Collection(value)return type(value)=='table' and value.T~='F' and value~=self:Root() and self:Attached(value)end
function F:Changed(collection,index)
    self.revision=self.revision+1;legacy.Dra1=false
    if collection then self.collection=collection;legacy.CuF=collection;legacy.CII=index end
    if M.FavoritesWindow then M.FavoritesWindow:Refresh(index)end
end
function F:Name(value)
    value=type(value)=='string' and value:match('^%s*(.-)%s*$')or ''
    if value==''or value:find('[~^\r\n]')then return nil,self:T('Enter a name without ~ or ^.','Adj meg nevet ~ és ^ jelek nélkül.')end
    return value
end
function F:Point(id,x,y,name)
    local map=Nx.Map;id=tonumber(id);x=tonumber(x);y=tonumber(y)
    if not finite(id)or not finite(x)or not finite(y)or not map.MWI[id]or not Nx.MITN1[id]
        or not M.Fixes:ValidPeerXY(id,x,y)then return nil,self:T('Unknown map, floor or coordinates.','Ismeretlen térkép, emelet vagy koordináták.')end
    return {mapID=id,x=x,y=y,name=name or '',zone=map.MWI[id].Nam or Nx.MITN[id]or tostring(id),floor=id>=10000 and math.floor(y/100)+1 or map.MWI[id].MaL1 or 0}
end
function F:Resolve(zone,floor,x,y,name)
    floor=tonumber(floor)or 0;local id=tonumber(zone);local found
    if id and Nx.Map.MWI[id]then
        found=id
        if id<10000 and floor~=(Nx.Map.MWI[id].MaL1 or 0)then return nil,self:T('The floor does not match this map ID.','Az emelet nem egyezik a térképazonosítóval.')end
    else
        local key=type(zone)=='string'and zone:lower()or ''
        for mid,entry in pairs(Nx.Map.MWI)do
            if type(entry)=='table'and ((entry.Nam or ''):lower()==key or (entry.Ove1 or ''):lower()==key)
                and (mid>=10000 or (entry.MaL1 or 0)==floor)then
                if found and found~=mid then return nil,self:T('Choose a unique map ID and floor.','Adj meg egyértelmű térképazonosítót és emeletet.')end;found=mid
            end
        end
    end
    x,y=tonumber(x),tonumber(y)
    if not finite(x)or not finite(y)or x<0 or x>100 or y<0 or y>100 or floor<0 or floor%1~=0 then return nil,self:T('Coordinates must be between 0 and 100.','A koordináták 0 és 100 közé essenek.')end
    if found and found>=10000 then if floor<1 then return nil,self:T('Choose the dungeon floor.','Add meg a dungeon emeletét.')end;y=math.min(y,99.99)+(floor-1)*100 end
    return self:Point(found,x,y,name)
end
function F:Current()
    local map=Nx.Map:GeM(1);if not map then return nil,self:T('Player position unavailable.','A játékos helyzete nem ismert.')end
    local id,x,y=M.Fixes:CommunicationPosition(map)
    if not id or GetTime()<(map.MCRPositionAt or 0)or x==0 and y==0 then return nil,self:T('Wait for a reliable player position.','Várj a játékos helyzetének pontosítására.')end
    return self:Point(id,x*100,y*100,self:T('My position','Saját helyzetem'))
end
function F:Target()
    local map=Nx.Map:GeM(1);local target=map and map.Tar and map.Tar[1]
    if not target or not finite(target.TMX)or not finite(target.TMY)or not target.MaI then return nil,self:T('No navigation destination.','Nincs navigációs célpont.')end
    local x,y=map:GZP(target.MaI,target.TMX,target.TMY);return self:Point(target.MaI,x,y,target.TaN1)
end
function F:GuidePoint(guide)
    local row=guide and guide.MCRGuideSelected
    if not row or row.resource or not finite(row.x)or not finite(row.y)then return nil,self:T('Select a specific destination first.','Előbb válassz konkrét úticélt.')end
    return self:Point(row.mapID,row.x*100,row.y*100,row.name)
end
function F:Decode(wire)
    if type(wire)~='string'then return {kind='legacy',name=tostring(wire),wire=wire}end
    local typ,flags,name,dat=legacy:PaI1(wire);local row={kind=typ==''and 'comment'or typ=='N'and 'place'or typ=='T'and 'route'or 'legacy',name=name or '?',wire=wire,typ=typ,flags=flags}
    if type(flags)~='string'or #flags~=1 or flags:byte()<35 then row.kind='legacy';return row end
    local ok,icon,id,x,y
    if typ=='N'then ok,icon,id,x,y=pcall(legacy.PIN,legacy,dat or '')
    elseif typ=='T'or typ=='t'then ok,id,x,y=pcall(legacy.PIT,legacy,dat or '')end
    if ok then row.point=self:Point(id,x,y,row.name);row.icon=icon
        if row.point then row.point.wire=wire;row.point.flags=flags and flags:byte()-35 or 0 end
    end
    if (typ=='N'or typ=='T'or typ=='t')and not row.point then row.kind='legacy'end
    return row
end
function F:Rows(collection)
    if not self:Collection(collection)then return {}end
    local old=self.cache[collection];if old and old.revision==self.revision then return old.rows end
    local rows={};local index=1
    while index<=#collection do
        local row=self:Decode(collection[index]);row.collection=collection;row.index=index;row.last=index;row.wires={collection[index]}
        if row.kind=='route'then
            row.stops={row.point}
            while row.last<#collection do
                local nextRow=self:Decode(collection[row.last+1]);if nextRow.typ~='t'or not nextRow.point then break end
                row.last=row.last+1;row.wires[#row.wires+1]=collection[row.last];row.stops[#row.stops+1]=nextRow.point
            end
        end
        local meta=collection.MCRFavorites and collection.MCRFavorites[index]
        if type(meta)=='table'and meta.wire==row.wire then
            row.description=type(meta.description)=='string'and meta.description or nil
            row.metaName=type(meta.name)=='string'and meta.name or nil
            if row.kind=='route'and type(meta.name)=='string'then row.name=meta.name end
        end
        row.zone=row.point and row.point.zone or ''
        local search={row.name,row.zone,row.description or ''}
        if row.stops then
            local zones,seen={},{}
            for _,point in ipairs(row.stops)do search[#search+1]=point.name;search[#search+1]=point.zone;if not seen[point.zone]then seen[point.zone]=true;zones[#zones+1]=point.zone end end
            row.zone=table.concat(zones,', ')
        end
        row.searchText=table.concat(search,' '):lower();rows[#rows+1]=row;index=row.last+1
    end
    self.cache[collection]={revision=self.revision,rows=rows};self.decodeBuilds=(self.decodeBuilds or 0)+1;return rows
end
function F:Valid(row)
    if not row or not self:Collection(row.collection)then return false end
    for i,wire in ipairs(row.wires)do if row.collection[row.index+i-1]~=wire then return false end end
    local meta=row.collection.MCRFavorites and row.collection.MCRFavorites[row.index]
    local bound=type(meta)=='table'and meta.wire==row.wire
    local name=bound and type(meta.name)=='string'and meta.name or nil
    local description=bound and type(meta.description)=='string'and meta.description or nil
    if name~=row.metaName or description~=row.description then return false end
    return true
end
function F:Checkpoint(...)
    local saved={}
    for _,tableValue in ipairs({...})do if not saved[tableValue]then
        local array={};for i,v in ipairs(tableValue)do array[i]=v end
        saved[tableValue]={array=array,metadata=copy(tableValue.MCRFavorites),name=tableValue.Name}
    end end
    self.undo={saved=saved,collection=self.collection}
end
function F:Undo()
    local undo=self.undo;if not undo then return end
    for target,saved in pairs(undo.saved)do
        for i=#target,1,-1 do target[i]=nil end
        for i,v in ipairs(saved.array)do target[i]=v end
        target.MCRFavorites=copy(saved.metadata);target.Name=saved.name
    end
    self.undo=nil;self.collection=undo.collection;self:Changed();return true
end
function F:Splice(collection,index,count,wires,metadata)
    local shifted={};local delta=#wires-count
    for pos,meta in pairs(collection.MCRFavorites or {})do
        if type(pos)~='number'then shifted[pos]=meta end
        if type(pos)=='number'and type(meta)=='table'and meta.wire==collection[pos]then
            if pos<index then shifted[pos]=meta elseif pos>=index+count then shifted[pos+delta]=meta end
        end
    end
    for i=1,count do table.remove(collection,index)end
    for i=#wires,1,-1 do table.insert(collection,index,wires[i])end
    if metadata and #wires>0 then metadata.wire=wires[1];shifted[index]=metadata end
    collection.MCRFavorites=next(shifted)and shifted or nil
    self:Changed(collection,index)
end
function F:Save(collection,row,kind,name,point,description)
    local err;name,err=self:Name(name);if not name then return nil,err end
    if not self:Collection(collection)or row and not self:Valid(row)then return nil,self:T('The entry changed. Reopen it before saving.','Az elem megváltozott. Nyisd meg újra mentés előtt.')end
    if kind~='place'and kind~='comment'then return nil,'Invalid item type'end
    local flags=row and row.flags and row.flags:byte()-35 or 0;local wire
    if kind=='place'then
        point=point and self:Point(point.mapID,point.x,point.y,name);if not point then return nil,self:T('Choose a valid location.','Válassz érvényes helyet.')end
        wire=legacy:CrI('N',flags,name,row and row.icon or 1,point.mapID,point.x,point.y)
    else wire=legacy:CrI('',flags,name)end
    self:Checkpoint(collection);self:Splice(collection,row and row.index or #collection+1,row and #row.wires or 0,{wire},{description=description})
    return true
end
function F:SaveRoute(collection,row,name,stops,description)
    local err;name,err=self:Name(name);if not name then return nil,err end
    if not self:Collection(collection)or row and not self:Valid(row)then return nil,self:T('The route changed. Reopen it.','Az útvonal megváltozott. Nyisd meg újra.')end
    if not stops or #stops==0 then return nil,self:T('Add at least one stop.','Adj hozzá legalább egy megállót.')end
    local wires={}
    for i,stop in ipairs(stops)do
        local p=self:Point(stop.mapID,stop.x,stop.y,stop.name);local stopName=self:Name(stop.name)
        if not p or not stopName then return nil,self:T('A stop has invalid coordinates or name.','Egy megálló neve vagy helye érvénytelen.')end
        local old=stop.wire and self:Decode(stop.wire)
        if old and old.point and old.point.mapID==p.mapID and old.point.x==p.x and old.point.y==p.y and old.name==stopName and (old.typ=='T'or old.typ=='t')then
            wires[i]=(i==1 and 'T'or 't')..stop.wire:sub(2)
        else wires[i]=legacy:CrI(i==1 and 'T'or 't',stop.flags or 0,stopName,p.mapID,p.x,p.y)end
    end
    self:Checkpoint(collection);self:Splice(collection,row and row.index or #collection+1,row and #row.wires or 0,wires,{name=name,description=description})
    return true
end
function F:Delete(row)
    if not self:Valid(row)then return nil,self:T('The entry changed.','Az elem megváltozott.')end
    self:Checkpoint(row.collection);self:Splice(row.collection,row.index,#row.wires,{});return true
end
function F:Create(parent,name,folder)
    local err;name,err=self:Name(name);if not name then return nil,err end
    if not self:Attached(parent)or parent~=self:Root()and parent.T~='F'then return nil,'Choose a folder'end
    self:Checkpoint(parent);local value={Name=name,T=folder and 'F'or nil};parent[#parent+1]=value;self:Changed(folder and nil or value);return value
end
function F:Manage(value,action,destination,name)
    local attached,row=self:Attached(value);if not attached or not row then return nil,'Select a collection or folder'end
    if action=='rename'then
        local err;name,err=self:Name(name);if not name then return nil,err end
        self:Checkpoint(value);value.Name=name
    elseif action=='delete'then self:Checkpoint(row.parent);table.remove(row.parent,row.index);if value==self.collection then self.collection=nil end
    elseif action=='copy'or action=='move'then
        if not self:Attached(destination)or destination~=self:Root()and destination.T~='F'then return nil,'Choose a destination folder'end
        local parent=destination;local seen={}
        while parent and not seen[parent]do
            if parent==value then return nil,'Cannot move a folder into itself'end;seen[parent]=true
            local _,p=self:Attached(parent);parent=p and p.parent
        end
        self:Checkpoint(row.parent,destination)
        if action=='move'then table.remove(row.parent,row.index)end
        destination[#destination+1]=action=='copy'and copy(value)or value
    else return nil,'Unknown operation'end
    self:Changed();return true
end
function F:Navigate(row,index,snapshot)
    if not M.Navigation or not M.Navigation.Point then return nil,'Navigation is not ready.'end
    if not snapshot and not self:Valid(row)then return nil,'The entry changed.'end
    local stops=snapshot or row.stops or row.point and {row.point}
    index=index or 1;local point=stops and stops[index];if not point then return nil,'Choose a destination.'end
    local result=M.Navigation:Point(point,{owner=self.owner})
    if result.state~='active'then return nil,result.message end
    self.active={name=row.name,stops=copy(stops),index=index};return true
end
function F:Step(delta)
    local active=self.active;if not active then return end
    local index=active.index+delta;if index<1 or index>#active.stops then return end
    return self:Navigate(active,index,active.stops)
end
function F:Stop()if M.Navigation then M.Navigation:Stop(self.owner)end;self.active=nil end

-- Keep inherited data/map-note consumers; disable implicit global recording and
-- the old select-to-navigate path. Only explicit save/navigation buttons write.
legacy.SeR1=function(self)self.Rec=nil end
legacy.UpT=function()end
legacy.Rec1=function(self,typ,name,id,x,y)
    if typ~='Note'then return end
    local point,err=F:Point(id,x,y,name)
    if point and M.FavoritesWindow then M.FavoritesWindow:ImportPoint(point)elseif M.Print then M:Print(err or '')end
end
legacy.Upd=function()F:Changed()end
legacy.UpI1=function()if M.FavoritesWindow then M.FavoritesWindow:Refresh()end end
legacy.SeI1=function(self,index)
    self.CII=index
    if M.FavoritesWindow then M.FavoritesWindow:SelectOriginal(self.CuF,index)end
end
legacy.SeC1=function()if M.FavoritesWindow then M.FavoritesWindow:Refresh()end end
legacy.SIN1=function(self,icon)
    local collection,index=Nx.Map:GIFD(icon)
    if M.FavoritesWindow then M.FavoritesWindow:Open();M.FavoritesWindow:SelectOriginal(collection,index)end
end
local addMenu=Nx.Men.AdI1
function Nx.Men:AdI1(index,label,...)
    if label=='Add Note'then label=F:T('Save to Favourites','Mentés a kedvencekhez')end
    return addMenu(self,index,label,...)
end
