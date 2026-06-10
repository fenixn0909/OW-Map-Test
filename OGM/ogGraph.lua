-- ogGraph V2 — Progression graph with configurable spots and stages

local M,m = {},{}

local function node(_id,_type)
    return {id=_id,type=_type,links={},difficulty=0,x=1,y=1}
end

M.build = function(world_)
    local _nodes={}
    local _spots=world_.spots
    local _stages=world_.stages

    table.insert(_nodes,node(1,"start"))

    local _stageSlots={}
    for i=1,_spots-2 do
        _stageSlots[i]=i
    end
    local _nSpots=_spots-2
    while _nSpots>_stages do
        local _rm=world_.rng:range(1,_nSpots)
        table.remove(_stageSlots,_rm)
        _nSpots=_nSpots-1
    end
    local _stageSet={}
    for _,_v in ipairs(_stageSlots) do
        _stageSet[_v]=true
    end

    for i=2,_spots-1 do
        local _t
        if _stageSet[i-1] then
            _t="level"
        else
            local _r=world_.rng:random()
            if _r<0.30 then _t="fort"
            elseif _r<0.55 then _t="toad"
            elseif _r<0.80 then _t="spade"
            else _t="pipe" end
        end

        local _n=node(i,_t)
        _n.difficulty=(i-1)/(_spots-1)
        table.insert(_nodes,_n)
    end

    table.insert(_nodes,node(_spots,"castle"))

    for i=1,#_nodes-1 do
        table.insert(_nodes[i].links,i+1)
        if world_.rng:random()<0.25 and i<#_nodes-2 then
            table.insert(_nodes[i].links,i+2)
        end
    end

    world_.nodes=_nodes
end

return M
