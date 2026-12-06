local M=MortoizeCarboniteRevisited
if not M or M.blocked then return end
local V={}
M.GuideVendors=V
local function finite(n)return type(n)=='number' and n==n and n>-math.huge and n<math.huge end
local function includes(kind,item)
    return item.kind==kind or item.kind=='tcg' or item.kind=='random_container'
        or kind=='mount' and item.kind=='recipe' or kind=='pet' and item.kind=='pet_service_upgrade'
end
function V:Install(guide)
    if not M.GuideVendorData or not Nx.GuI then return end
    for _,kind in ipairs({'mount','pet'})do
        local found
        for _,folder in ipairs(Nx.GuI)do if folder.MCRVendorKind==kind then found=true;break end end
        if not found then
            Nx.GuI[#Nx.GuI+1]={Nam=kind=='mount' and 'Mount vendor' or 'Pet vendor',MCRVendorKind=kind,
                Tx=kind=='mount' and 'Ability_Mount_RidingHorse' or 'INV_Box_PetCarrier_01'}
            if M.Guide then M.Guide:InvalidateChecks(guide)end
        end
    end
end
function V:Index()
    local data=M.GuideVendorData
    if self.mapSource==Nx.Map.MWI and self.revision==data.revision then return end
    self.mapSource,self.revision=Nx.Map.MWI,data.revision
    local maps={}
    for id,map in pairs(Nx.Map.MWI)do
        if type(map)=='table' and map.Con and map.Ove1 then maps[map.Ove1:lower()..':'..(map.MaL1 or 0)]=id end
    end
    maps['alteracvalley:0']=9003
    self.rows={mount={},pet={}}
    for _,vendor in ipairs(data.vendors)do
        for _,kind in ipairs({'mount','pet'})do
            local items={}
            for _,item in ipairs(vendor.items)do if includes(kind,item)then items[#items+1]=item end end
            if #items>0 then for _,point in ipairs(vendor.points)do
                local mapID=maps[point.zone..':'..point.floor];local map=mapID and Nx.Map.MWI[mapID]
                if map and finite(point.x) and finite(point.y) and point.x>=0 and point.x<=1 and point.y>=0 and point.y<=1 then
                    local summary=vendor.gate
                    if summary=='See item requirements' then
                        summary=items[1].requirements:match('^(.-);') or items[1].requirements
                        if summary=='' then summary='Gold purchase' end
                    end
                    if point.events~='' then summary=point.events end
                    if vendor.legacy then summary='Legacy Brewfest unlock' end
                    local special=items[1].kind
                    if special=='recipe' then summary='Recipe: '..summary
                    elseif special=='random_container' then summary='Random egg: '..summary
                    elseif special=='pet_service_upgrade' then summary='Companion upgrade: '..summary end
                    local row={id=vendor.id,name=vendor.name,mapID=mapID,zone=map.Nam,floor=point.floor,x=point.x,y=point.y,
                        spawn=point.spawn,faction=vendor.faction,vendor=vendor,vendorKind=kind,items=items,
                        requirements=summary,point=point,key=table.concat({'vendor',kind,vendor.id,point.spawn,mapID},':')}
                    local search={vendor.name,vendor.place,vendor.gate,vendor.note,summary,map.Nam,tostring(vendor.id)}
                    for _,item in ipairs(items)do search[#search+1]=table.concat({item.name,tostring(item.id),item.price,item.requirements,item.note},' ')end
                    row.searchText=table.concat(search,' ');self.rows[kind][#self.rows[kind]+1]=row
                end
            end end
        end
    end
end
function V:Candidates(guide,kind)
    self:Index()
    local excluded=guide:GHF();local continent=guide.SAC==false and Nx.Map:ITCZ(guide.Map.RMI)
    local result={}
    for _,row in ipairs(self.rows[kind] or {})do
        local faction=row.faction=='Alliance' and 1 or row.faction=='Horde' and 2 or 0
        if faction~=excluded and (not continent or Nx.Map.MWI[row.mapID].Con==continent)then
            local copy={};for k,v in pairs(row)do copy[k]=v end;result[#result+1]=copy
        end
    end
    return result
end
function V:Text(row)
    local vendor,point=row.vendor,row.point
    local lines={vendor.name..' - '..row.zone,string.format('%.1f, %.1f',row.x*100,row.y*100)..' | '..vendor.place,
        '', '|cffd7b56dVendor access|r',vendor.gate}
    if point.events~='' then lines[#lines+1]='Event: '..point.events end
    if point.battleground then lines[#lines+1]='Inside Alterac Valley only. Use the outside AV vendor when not in this battleground.' end
    if point.moving then lines[#lines+1]='Moving vendor: this point is a route reference.' end
    if vendor.note~='' then lines[#lines+1]=vendor.note end
    lines[#lines+1]='';lines[#lines+1]='|cffd7b56dItems and requirements|r'
    for _,item in ipairs(row.items)do
        lines[#lines+1]='';lines[#lines+1]='|cff76b8e7'..item.name..'|r';lines[#lines+1]='Price: '..item.price
        if item.requirements~='' then lines[#lines+1]='Requires: '..item.requirements end
        if item.note~='' then lines[#lines+1]=item.note end
    end
    lines[#lines+1]='';lines[#lines+1]='Gold prices are before reputation discounts. Event, stock and realm availability can vary.'
    return table.concat(lines,'\n')
end
function V:Hide(guide)if guide.MCRVendorDetails then guide.MCRVendorDetails:Hide()end end
function V:Layout(guide)
    local frame=guide.MCRVendorDetails
    if not frame or not frame:IsShown()then return end
    local U=M.UI;local w,h=U:PlaceSidekick(frame,guide.Win1.Frm,360,math.max(280,guide.Win1.Frm:GetHeight()))
    frame:SetFrameStrata(guide.Win1.Frm:GetFrameStrata());frame:SetFrameLevel(guide.Win1.Frm:GetFrameLevel()+10)
    U:Frame(frame);U:Frame(frame.section);frame.section:SetFrameLevel(frame:GetFrameLevel()+1)
    frame.section:SetBackdropBorderColor(unpack(U.colors.gold))
    U:Font(frame.text,11,'body');U:Font(frame.title,12,'gold');U:Font(frame.section.title,11,'gold');U:Button(frame.close)
    local font=M.E.db.general.fontSize or 11
    local titleHeight=U:TextHeight(frame.title,'Vendor details',w-24)
    local headingHeight=U:TextHeight(frame.section.title,'Purchase requirements',w-36)
    local top,bottom=titleHeight+24,math.max(24,font+10)+20
    local sectionHeight=math.max(48,h-top-bottom);local scrollTop=headingHeight+16
    frame.section:ClearAllPoints();frame.section:SetPoint('TOPLEFT',frame,'TOPLEFT',10,-top);frame.section:SetWidth(w-20);frame.section:SetHeight(sectionHeight)
    frame.scroll:ClearAllPoints();frame.scroll:SetPoint('TOPLEFT',frame.section,'TOPLEFT',8,-scrollTop)
    frame.scroll:SetWidth(w-58);frame.scroll:SetHeight(math.max(1,sectionHeight-scrollTop-8));frame.scroll:SetFrameLevel(frame.section:GetFrameLevel()+1)
    frame.body:SetFrameLevel(frame.scroll:GetFrameLevel()+1);frame.body:SetWidth(w-62)
    local height=U:TextHeight(frame.text,frame.content or '',w-62)
    frame.body:SetHeight(math.max(height,frame.scroll:GetHeight()));frame.scroll:UpdateScrollChildRect()
    frame.close:ClearAllPoints();frame.close:SetPoint('BOTTOMRIGHT',frame,'BOTTOMRIGHT',-10,10);frame.close:SetWidth(90)
    frame.close:SetHeight(math.max(24,font+10))
end
function V:Details(guide,row)
    row=row or guide.MCRGuideSelected
    if not row or not row.vendor then return end
    local U=M.UI;local frame=guide.MCRVendorDetails
    if not frame then
        frame=CreateFrame('Frame',nil,guide.Win1.Frm);guide.MCRVendorDetails=frame;U:Frame(frame)
        frame.title=U:Label(frame,'Vendor details',12,'gold');frame.title:SetPoint('TOPLEFT',12,-12)
        frame.section=CreateFrame('Frame',nil,frame);U:Frame(frame.section);frame.section:EnableMouse(false)
        frame.section.ignoreBackdropColors=true;frame.section.ignoreBorderColors=true;frame.section.ignoreFrameTemplates=true
        frame.section.title=U:Label(frame.section,'Purchase requirements',11,'gold');frame.section.title:SetPoint('TOPLEFT',8,-8)
        self.serial=(self.serial or 0)+1;local name='MCRGuideVendorScroll'..self.serial
        frame.scroll=CreateFrame('ScrollFrame',name,frame,'UIPanelScrollFrameTemplate')
        local skin=M.E.GetModule and M.E:GetModule('Skins',true);local bar=_G[name..'ScrollBar']
        if skin and skin.HandleScrollBar and bar then skin:HandleScrollBar(bar)end
        frame.body=CreateFrame('Frame',nil,frame.scroll);frame.scroll:SetScrollChild(frame.body)
        frame.text=U:Label(frame.body,'',11,'body');frame.text:SetPoint('TOPLEFT',0,0)
        frame.close=U:NewButton(frame,'Close',function()frame:Hide()end)
    end
    local changed=frame.row~=row.key
    frame.row,frame.content=row.key,self:Text(row);frame:Show();self:Layout(guide)
    if changed then frame.scroll:SetVerticalScroll(0)end
end
function V:Sync(guide,row)
    local frame=guide.MCRVendorDetails
    if frame and frame:IsShown()then if row and row.vendor then self:Details(guide,row)else self:Hide(guide)end end
end
