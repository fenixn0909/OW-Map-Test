-- ogSimulate <Reward pacing and difficulty balance>

local M={}

M.balance = function(world_)
    local _rewardGap=0

    for _,_n in ipairs(world_.nodes) do
        _rewardGap=_rewardGap+1

        if _n.type=="fort" then
            _rewardGap=0
        end

        if _rewardGap>=4 and _n.type=="level" then
            _n.reward=true
            _rewardGap=0
        end

        if _n.difficulty>0.7 and world_.rng:random()<0.20 then
            _n.reward=true
        end
    end
end

return M
