-- Standalone grid character for the overworld map.
-- Arrow keys walk across grid terrain toward the nearest stage.
-- Tap/click auto-walks to the nearest node via BFS on the graph.
-- Camera follows character, clamped to world bounds.

local M={}

local _ts
local _animSpd=0.06
local _sw=display.contentWidth
local _sh=display.contentHeight
local _sx=_sw*0.5
local _sy=_sh*0.5

local _char
local _world
local _currentId=1
local _path={}
local _gridPath={}
local _onGrid=false
local _progress=1
local _fromX,_fromY=0,0
local _toX,_toY=0,0
local _adj={}

local function buildAdj()
    _adj={}
    for _,_n in ipairs(_world.nodes) do
        if not _adj[_n.id] then _adj[_n.id]={} end
        for _,_lid in ipairs(_n.links) do
            if not _adj[_lid] then _adj[_lid]={} end
            _adj[_n.id][_lid]=true
            _adj[_lid][_n.id]=true
        end
    end
end

local function isWalkable(_c)
    return _c=="land" or _c=="road" or _c=="bridge"
end

local function gridBFS(_sx,_sy,_tx,_ty)
    if _sx==_tx and _sy==_ty then return {} end
    local _visited={}
    local _prev={}
    local _queue={{x=_sx,y=_sy}}
    _visited[_sx..",".._sy]=true
    while #_queue>0 do
        local _cur=table.remove(_queue,1)
        for _,d in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
            local _nx,_ny=_cur.x+d[1],_cur.y+d[2]
            local _key=_nx..",".._ny
            if not _visited[_key] and _nx>=1 and _nx<=_world.cols and _ny>=1 and _ny<=_world.rows then
                if (_nx==_tx and _ny==_ty) or isWalkable(_world.grid[_ny][_nx]) then
                    _visited[_key]=true
                    _prev[_key]={x=_cur.x,y=_cur.y}
                    if _nx==_tx and _ny==_ty then
                        local _p={}
                        local _cx,_cy=_tx,_ty
                        while _cx~=_sx or _cy~=_sy do
                            table.insert(_p,1,{x=_cx,y=_cy})
                            local _pp=_prev[_cx..",".._cy]
                            _cx,_cy=_pp.x,_pp.y
                        end
                        return _p
                    end
                    table.insert(_queue,{x=_nx,y=_ny})
                end
            end
        end
    end
end

local function advance()
    local _from=_world.nodes[_currentId]
    _fromX=(_from.x-0.5)*_ts
    _fromY=(_from.y-0.5)*_ts
    if #_path==0 then return end
    local _to=_world.nodes[_path[1]]
    _toX=(_to.x-0.5)*_ts
    _toY=(_to.y-0.5)*_ts
    _progress=0
end

local function advanceGrid()
    if #_gridPath==0 then _onGrid=false; return end
    local _next=_gridPath[1]
    _toX=(_next.x-0.5)*_ts
    _toY=(_next.y-0.5)*_ts
    _progress=0
end

local function bfs(_start,_end)
    if _start==_end then return {} end
    local _visited={}
    local _prev={}
    local _queue={_start}
    _visited[_start]=true
    while #_queue>0 do
        local _cur=table.remove(_queue,1)
        for _nb in pairs(_adj[_cur] or {}) do
            if not _visited[_nb] then
                _visited[_nb]=true
                _prev[_nb]=_cur
                if _nb==_end then
                    local _p={}
                    local _id=_end
                    while _id~=_start do
                        table.insert(_p,1,_id)
                        _id=_prev[_id]
                    end
                    return _p
                end
                table.insert(_queue,_nb)
            end
        end
    end
end

local function walkInDir(_dx,_dy)
    if _progress<1 then return end
    _gridPath={}
    _onGrid=false
    _path={}

    local _node=_world.nodes[_currentId]
    local _target

    for _,_n in ipairs(_world.nodes) do
        if _n.id~=_currentId and (_n.type=="level" or _n.type=="fort" or _n.type=="castle") then
            local _dxn,_dyn=_n.x-_node.x,_n.y-_node.y
            local _aligned=false
            if _dx>0 and _dxn>0 and _dyn==0 then _aligned=true end
            if _dx<0 and _dxn<0 and _dyn==0 then _aligned=true end
            if _dy>0 and _dyn>0 and _dxn==0 then _aligned=true end
            if _dy<0 and _dyn<0 and _dxn==0 then _aligned=true end
            if _aligned then
                if not _target or math.abs(_dxn)+math.abs(_dyn)<math.abs(_target.x-_node.x)+math.abs(_target.y-_node.y) then
                    _target=_n
                end
            end
        end
    end

    if _target then
        local _gp=gridBFS(_node.x,_node.y,_target.x,_target.y)
        if _gp and #_gp>0 then
            -- Reject path if any intermediate tile (not the destination node itself)
            -- is non-walkable — that tile gap blocks movement in this direction.
            local _blocked=false
            for _i=1,#_gp-1 do
                local _step=_gp[_i]
                if not isWalkable(_world.grid[_step.y][_step.x]) then
                    _blocked=true
                    break
                end
            end
            if not _blocked then
                _gridPath=_gp
            end
        end
    end

    if #_gridPath>0 then
        _onGrid=true
        _fromX=(_node.x-0.5)*_ts
        _fromY=(_node.y-0.5)*_ts
        advanceGrid()
    end
end

local function cameraFollow()
    local _g=_world.worldGroup
    if not _g then return end
    local _ww=_world.cols*_ts
    local _wh=_world.rows*_ts

    if _ww>_sw then
        _g.x=math.max(_sw-_ww, math.min(0, _sx-_char.x))
    else
        _g.x=(_sw-_ww)*0.5
    end

    if _wh>_sh then
        _g.y=math.max(_sh-_wh, math.min(0, _sy-_char.y))
    else
        _g.y=(_sh-_wh)*0.5
    end
end

local function onKey(_e)
    if _e.phase~="down" then return end
    if _progress<1 then return end

    local _dx,_dy=0,0
    if _e.keyName=="right" then _dx=1
    elseif _e.keyName=="left" then _dx=-1
    elseif _e.keyName=="up" then _dy=-1
    elseif _e.keyName=="down" then _dy=1
    else return end

    walkInDir(_dx,_dy)
end

local function onTap(_e)
    if _progress<1 then return end
    local _gx=math.floor((_e.x-_world.worldGroup.x)/_ts)+1
    local _gy=math.floor((_e.y-_world.worldGroup.y)/_ts)+1

    local _bestId,_bestDist
    for _,_n in ipairs(_world.nodes) do
        local _d=(_n.x-_gx)^2+(_n.y-_gy)^2
        if not _bestDist or _d<_bestDist then
            _bestDist=_d
            _bestId=_n.id
        end
    end

    if _bestId and _bestId~=_currentId then
        local _p=bfs(_currentId,_bestId)
        if _p then
            _onGrid=false
            _gridPath={}
            _path=_p
            advance()
        end
    end
end

local function onFrame()
    if _progress>=1 then
        if _onGrid then
            local _cell=table.remove(_gridPath,1)
            if _cell then
                _fromX=_toX
                _fromY=_toY
                for _,_n in ipairs(_world.nodes) do
                    if _n.x==_cell.x and _n.y==_cell.y then
                        _currentId=_n.id
                        break
                    end
                end
            end
            _char.x=_fromX
            _char.y=_fromY
            advanceGrid()
        else
            if #_path>0 then
                _currentId=table.remove(_path,1)
                advance()
            end
            _char.x=_fromX
            _char.y=_fromY
        end
        cameraFollow()
        return
    end

    _progress=_progress+_animSpd
    if _progress>1 then _progress=1 end
    _char.x=_fromX+(_toX-_fromX)*_progress
    _char.y=_fromY+(_toY-_fromY)*_progress
    cameraFollow()
end

function M.create(_w)
    _world=_w
    _ts=_w.tileSize or 32
    local _node=_w.nodes[1]
    _currentId=_node.id
    _fromX=(_node.x-0.5)*_ts
    _fromY=(_node.y-0.5)*_ts

    buildAdj()

    _char=display.newCircle(_fromX,_fromY,14)
    _char:setFillColor(1,0,0)
    _char.strokeWidth=3
    _char:setStrokeColor(1,1,0)

    if _w.worldGroup then
        _w.worldGroup:insert(_char)
    end
    _char:toFront()

    cameraFollow()

    Runtime:addEventListener("key",onKey)
    Runtime:addEventListener("tap",onTap)
    Runtime:addEventListener("enterFrame",onFrame)
end

function M.cleanup()
    Runtime:removeEventListener("key",onKey)
    Runtime:removeEventListener("tap",onTap)
    Runtime:removeEventListener("enterFrame",onFrame)

    if _char then
        _char:removeSelf()
        _char=nil
    end

    _world=nil
    _adj={}
    _path={}
    _gridPath={}
    _onGrid=false
    _progress=1
end

return M
