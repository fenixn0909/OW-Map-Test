-- ogCore V2 — Pipeline orchestrator
-- terrain -> biome -> graph -> layout -> path -> landmarks -> secrets -> simulate -> validate

local OgRng      = _G_OWGEN.mod_sup( (...), 'ogRng')
local OgTerrain  = _G_OWGEN.mod_sup( (...), 'ogTerrain')
local OgBiome    = _G_OWGEN.mod_sup( (...), 'ogBiome')
local OgGraph    = _G_OWGEN.mod_sup( (...), 'ogGraph')
local OgLayout   = _G_OWGEN.mod_sup( (...), 'ogLayout')
local OgPath     = _G_OWGEN.mod_sup( (...), 'ogPath')
local OgLandmarks= _G_OWGEN.mod_sup( (...), 'ogLandmarks')
local OgSecrets  = _G_OWGEN.mod_sup( (...), 'ogSecrets')
local OgSimulate = _G_OWGEN.mod_sup( (...), 'ogSimulate')
local OgValidate = _G_OWGEN.mod_sup( (...), 'ogValidate')
local OgRender   = _G_OWGEN.mod_sup( (...), 'ogRender')

local M,m = {},{}

M.new = function(config_)
    local _spots = config_.spots or config_.levels or 24
    local _stages = config_.stages or math.max(1, _spots - 4)
    if _stages > _spots - 2 then _stages = _spots - 2 end
    if _stages < 1 then _stages = 1 end

    local _seed = config_.seed or os.time()
    local _world = {
        seed   = _seed,
        rng    = OgRng.new(_seed),
        cols   = config_.cols or 32,
        rows   = config_.rows or 18,
        tileSize = config_.tileSize or 32,
        spots  = _spots,
        stages = _stages,
        biome  = config_.biome or "grass",
        grid   = {},
        nodes  = {},
        paths  = {},
        movers = {},
    }

    for y = 1, _world.rows do
        _world.grid[y] = {}
        for x = 1, _world.cols do
            _world.grid[y][x] = "void"
        end
    end

    return _world
end

M.generate = function(world_)
    OgTerrain.generate(world_)
    OgBiome.paint(world_)
    OgGraph.build(world_)
    OgLayout.solve(world_)
    OgPath.build(world_)
    OgLandmarks.place(world_)
    OgSecrets.inject(world_)
    OgSimulate.balance(world_)
    OgValidate.fix(world_)
end

M.render = OgRender.draw

return M
