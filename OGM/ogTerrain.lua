-- ogTerrain <Cellular automata land/water generation>

local M,m = {},{}

local function countLand(_w,_x,_y)
    local _n=0
    for _yy=-1,1 do
    for _xx=-1,1 do
        if not(_xx==0 and _yy==0) then
            local _tx,_ty=_x+_xx,_y+_yy
            if _w.grid[_ty] and _w.grid[_ty][_tx] and _w.grid[_ty][_tx]=="land" then
                _n=_n+1
            end
        end
    end
    end
    return _n
end

M.generate = function(world_)
    for y=1,world_.rows do
    for x=1,world_.cols do
        world_.grid[y][x]=world_.rng:random()<0.52 and "land" or "water"
    end
    end

    for _step=1,5 do
        local _new={}
        for y=1,world_.rows do
            _new[y]={}
            for x=1,world_.cols do
                _new[y][x]=countLand(world_,x,y)>=5 and "land" or "water"
            end
        end
        world_.grid=_new
    end
end

return M
