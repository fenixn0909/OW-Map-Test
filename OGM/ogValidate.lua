-- ogValidate <Node clamp repair>

local M={}

M.fix = function(world_)
    for _,_n in ipairs(world_.nodes) do
        if _n.x<1 then _n.x=1 end
        if _n.y<1 then _n.y=1 end
        if _n.x>world_.cols then _n.x=world_.cols end
        if _n.y>world_.rows then _n.y=world_.rows end
    end
end

return M
