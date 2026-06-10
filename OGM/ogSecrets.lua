-- ogSecrets <Secret exits and locked nodes>

local M={}

M.inject = function(world_)
    for _,_n in ipairs(world_.nodes) do
        if world_.rng:random()<0.18 then
            _n.secret=true
        end
        if world_.rng:random()<0.10 then
            _n.locked=true
        end
        if _n.type=="fort" and world_.rng:random()<0.35 then
            _n.secret=true
        end
    end
end

return M
