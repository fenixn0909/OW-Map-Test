-- ogAStar <Terrain-aware pathfinder>

local M={}

local function heuristic(_ax,_ay,_bx,_by)
    return math.abs(_ax-_bx)+math.abs(_ay-_by)
end

local function cost(_w,_x,_y)
    local _t=_w.grid[_y] and _w.grid[_y][_x] or "void"
    if _t=="land" or _t=="road" or _t=="bridge" then return 1 end
    if _t=="forest" then return 2 end
    if _t=="hill" then return 3 end
    if _t=="water" then return 8 end
    if _t=="void" then return 99 end
    return 1
end

function M.find(_w,_sx,_sy,_ex,_ey)
    local _open={}
    local _closed={}
    local _g={}
    local _f={}
    local _prev={}

    local function _key(_x,_y) return _x..",".._y end

    local _sk=_key(_sx,_sy)
    _open[_sk]=true
    _g[_sk]=0
    _f[_sk]=heuristic(_sx,_sy,_ex,_ey)

    while true do
        local _ck,_cf
        for _k in pairs(_open) do
            if not _ck or (_f[_k] or 99999)<_cf then
                _ck=_k
                _cf=_f[_k] or 99999
            end
        end

        if not _ck then return nil end
        if _ck==_key(_ex,_ey) then
            local _path={}
            local _cur=_ck
            while _cur do
                local _px,_py=_cur:match("^(%d+),(%d+)")
                table.insert(_path,1,{x=tonumber(_px),y=tonumber(_py)})
                _cur=_prev[_cur]
            end
            return _path
        end

        _open[_ck]=nil
        _closed[_ck]=true

        local _cx,_cy=_ck:match("^(%d+),(%d+)")
        _cx,_cy=tonumber(_cx),tonumber(_cy)

        for _,_d in ipairs({{-1,0},{1,0},{0,-1},{0,1}}) do
            local _nx,_ny=_cx+_d[1],_cy+_d[2]
            if _nx>=1 and _nx<=_w.cols and _ny>=1 and _ny<=_w.rows then
                local _nk=_key(_nx,_ny)
                if not _closed[_nk] then
                    local _tg=_g[_ck]+cost(_w,_nx,_ny)
                    if not _g[_nk] or _tg<_g[_nk] then
                        _g[_nk]=_tg
                        _f[_nk]=_tg+heuristic(_nx,_ny,_ex,_ey)
                        _prev[_nk]=_ck
                        _open[_nk]=true
                    end
                end
            end
        end
    end
end

return M
