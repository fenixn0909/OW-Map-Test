-- ogRender V2 — Tile map + nodes + landmarks + rewards + worldGroup

local M,m = {},{}
local mm = { aObjects = {} }

local mt_tileColors = {
    void={0.05,0.05,0.1},
    land={0.3,0.8,0.3},
    water={0.2,0.4,1},
    road={0.9,0.8,0.3},
    bridge={0.7,0.5,0.2},
    forest={0.1,0.5,0.1},
    mountain={0.5,0.5,0.5},
    hill={0.4,0.7,0.3},
    snow={1,1,1},
    ice={0.7,0.9,1},
    cactus={0.3,0.7,0.2},
    dune={0.8,0.7,0.4},
}

local mt_nodeColors = {
    start={1,1,1},
    level={0.3,0.6,1},
    fort={1,0.5,0.2},
    castle={1,0.1,0.1},
    toad={1,1,0.3},
    spade={0.6,0.3,1},
    pipe={0.1,1,0.3},
}

M.draw = function(world_)
    mm.cleanup_objects()

    local _ts=world_.tileSize or 32
    local _g=display.newGroup()
    world_.worldGroup=_g

    for y=1,world_.rows do
    for x=1,world_.cols do
        local _t=world_.grid[y][x]
        local _r=display.newRect((x-0.5)*_ts,(y-0.5)*_ts,_ts,_ts)
        local _c=mt_tileColors[_t] or {0.2,0.2,0.2}
        _r:setFillColor(unpack(_c))
        _g:insert(_r)
        mm.aObjects[#mm.aObjects+1]=_r
    end
    end

    for _,_n in ipairs(world_.nodes) do
        local _c=display.newCircle((_n.x-0.5)*_ts,(_n.y-0.5)*_ts,10)
        local _cc=mt_nodeColors[_n.type] or {1,1,1}
        _c:setFillColor(unpack(_cc))

        if _n.secret then
            _c.strokeWidth=3
            _c:setStrokeColor(1,1,0)
        end
        _g:insert(_c)
        mm.aObjects[#mm.aObjects+1]=_c

        if _n.reward then
            local _s=display.newCircle(_c.x,_c.y-18,4)
            _s:setFillColor(1,1,0)
            _g:insert(_s)
            mm.aObjects[#mm.aObjects+1]=_s
        end
    end
end

M.mod_cleanup = function()
    mm.cleanup_objects()
end

mm.cleanup_objects = function()
    for i=1,#mm.aObjects do
        mm.aObjects[i]:removeSelf()
    end
    mm.aObjects={}
end

return M
