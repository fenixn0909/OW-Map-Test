-- ogBiome V2 — Surface variety painter

local M,m = {},{}

M.paint = function(world_)
    local _theme=world_.biome or "grass"

    for y=1,world_.rows do
    for x=1,world_.cols do
        if world_.grid[y][x]=="land" then
            local _r=world_.rng:random()

            if _theme=="grass" then
                if _r<0.12 then
                    world_.grid[y][x]="forest"
                elseif _r<0.16 then
                    world_.grid[y][x]="hill"
                end
            elseif _theme=="desert" then
                if _r<0.08 then
                    world_.grid[y][x]="cactus"
                elseif _r<0.15 then
                    world_.grid[y][x]="dune"
                end
            elseif _theme=="ice" then
                if _r<0.10 then
                    world_.grid[y][x]="snow"
                elseif _r<0.18 then
                    world_.grid[y][x]="ice"
                end
            else
                if _r<0.10 then
                    world_.grid[y][x]="forest"
                end
            end
        end
    end
    end
end

return M
