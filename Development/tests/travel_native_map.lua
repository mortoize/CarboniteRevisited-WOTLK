-- Deterministic native startup/map/taxi inputs; actual shipped engine methods run.

        MCR=MortoizeCarboniteRevisited
        function GetMapZones(cont)
            local names={}
            for i=1,999 do
                local v=Nx.Map.MWI[cont*1000+i]; if not v then break end
                if v.Nam~="Gates of Ahn'Qiraj" and v.Nam~="Plaguelands: The Scarlet Enclave"
                    and v.Nam~="Dalaran Underbelly" then table.insert(names,v.Nam) end
            end
            return unpack(names)
        end
        Nx.V30=true; Nx.Map:InT1()
        function Nx:GGO() return {MapRouteUse=true} end
        MCRCharacterData={Taxi={}}; MCRLegacyData={NXTravel={TaxiTime={}}}
        Nx.War.SkR=150
        MCR.PlayerContext={RidingRank=function()return Nx.War.SkR or 0 end}
        function UnitOnTaxi() return false end
        Nx.Tra:Ini()
        player=setmetatable({MCRPositionReady=true, RMI=4003, UTD1=0, UTD=0, Lev=1, Tar={}, Tra1={}, GOp=Nx.Tra.GOp},{__index=Nx.Map})
        Nx.Map.Map1={player}
        function pos(id,x,y) local a,b=Nx.Map:GWP(id,x,y); player.RMI=id;player.PlX=a;player.PlY=b end
        function target(id,x,y,name) local a,b=Nx.Map:GWP(id,x,y)
            player.Tar={{TaT='Guide',TaN1=name or 'vendor',MaI=id,TMX=a,TMY=b,TX1=a,TX2=a,TY1=b,TY2=b}} end
        function taxiMap(rows)
            function NumTaxiNodes() return #rows end
            function TaxiNodeName(i) return rows[i][1] end
            function TaxiNodeGetType(i) return rows[i][2] end
            Nx.Tra:CaT4()
        end
        pos(4003,41,62);target(2020,77.5,53.5,'Kendor Kabonka')
        function plan(sm,x,y,dm,u,v)
            local a,b=Nx.Map:GWP(sm,x,y);local c,d=Nx.Map:GWP(dm,u,v)
            return MCR.Travel:Plan(sm,a,b,dm,c,d)
        end
        function labels(r)
            local text={}; for _,e in ipairs(r or {}) do text[#text+1]=e.label end
            return table.concat(text,' -> ')
        end
    