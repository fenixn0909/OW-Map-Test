-- ogLayout V2 — Node placement on land cells

local M,m = {},{}

M.solve = function(world_)
    local _n=#world_.nodes
    local _spacing=(world_.cols-6)/(_n-1)
    local _y=math.floor(world_.rows*0.5)

    local function gapOK(_node,_x,_y)
        if _node.type~="level" and _node.type~="fort" and _node.type~="castle" then
            return true
        end
        for _,_n in ipairs(world_.nodes) do
            if _n.id<_node.id and (_n.type=="level" or _n.type=="fort" or _n.type=="castle") then
                if math.abs(_n.x-_x)<=1 and math.abs(_n.y-_y)<=1 then
                    return false
                end
            end
        end
        return true
    end

    for i,_node in ipairs(world_.nodes) do
        local _targetX=3+math.floor((i-1)*_spacing)
        local _tries=0
        repeat
            local _ox=world_.rng:range(-1,1)
            local _oy=world_.rng:range(-1,1)
            _node.x=_targetX+_ox
            _node.y=_y+_oy
            if _node.x<3 then _node.x=3 end
            if _node.x>world_.cols-2 then _node.x=world_.cols-2 end
            if _node.y<3 then _node.y=3 end
            if _node.y>world_.rows-2 then _node.y=world_.rows-2 end
            _tries=_tries+1
        until (world_.grid[_node.y][_node.x]== "land" and gapOK(_node,_node.x,_node.y)) or _tries>60

        if world_.grid[_node.y][_node.x]~="land" or not gapOK(_node,_node.x,_node.y) then
            local _placed=false
            for _dy=-2,2 do
                for _dx=-2,2 do
                    local _nx,_ny=_node.x+_dx,_node.y+_dy
                    if _nx>=3 and _nx<=world_.cols-2 and _ny>=3 and _ny<=world_.rows-2
                    and world_.grid[_ny][_nx]=="land" and gapOK(_node,_nx,_ny) then
                        _node.x,_node.y=_nx,_ny
                        _placed=true
                        break
                    end
                end
                if _placed then break end
            end
        end

        _y=_node.y+world_.rng:range(-1,1)
        if _y<3 then _y=3 end
        if _y>world_.rows-2 then _y=world_.rows-2 end
    end
end

return M
