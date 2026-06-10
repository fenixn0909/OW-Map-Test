-- ogLandmarks <Mountains, forests, extra bridges>

local M={}

M.place = function(world_)
    for i=1,4 do
        local _x=world_.rng:range(4,world_.cols-4)
        local _y=world_.rng:range(4,world_.rows-4)
        local _t=world_.grid[_y][_x]
        if _t=="land" or _t=="forest" or _t=="hill" then
            world_.grid[_y][_x]="mountain"
        end
    end

    for i=1,3 do
        local _x=world_.rng:range(4,world_.cols-4)
        local _y=world_.rng:range(4,world_.rows-4)
        local _t=world_.grid[_y][_x]
        if _t=="land" or _t=="hill" then
            world_.grid[_y][_x]="forest"
        end
    end

    for i=1,2 do
        local _x=world_.rng:range(6,world_.cols-6)
        local _y=world_.rng:range(6,world_.rows-6)
        if world_.grid[_y][_x]=="water" then
            world_.grid[_y][_x]="bridge"
        end
    end
end

return M
