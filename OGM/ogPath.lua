-- ogPath V2 — A*-powered scenic roads with bridges

local M={}
local astar=_G_OWGEN.mod_sup((...),'ogAStar')

local function pave(_w,_x,_y)
    local _t=_w.grid[_y][_x]
    if _t=="water" then
        _w.grid[_y][_x]="bridge"
    elseif _t~="road" then
        _w.grid[_y][_x]="road"
    end
end

M.build = function(world_)
    for _,_n in ipairs(world_.nodes) do
        for _,_id in ipairs(_n.links) do
            local _t=world_.nodes[_id]
            local _path=astar.find(world_,_n.x,_n.y,_t.x,_t.y)
            if _path then
                for _,_p in ipairs(_path) do
                    pave(world_,_p.x,_p.y)
                end
            end
        end
    end
end

return M
