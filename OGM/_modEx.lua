-- modEx <Module Exports>

local M = {}
M.Ex = {}

local OgCore      = _G_OWGEN.mod_sup( (...), 'ogCore')
local OgTerrain   = _G_OWGEN.mod_sup( (...), 'ogTerrain')
local OgBiome     = _G_OWGEN.mod_sup( (...), 'ogBiome')
local OgGraph     = _G_OWGEN.mod_sup( (...), 'ogGraph')
local OgLayout    = _G_OWGEN.mod_sup( (...), 'ogLayout')
local OgPath      = _G_OWGEN.mod_sup( (...), 'ogPath')
local OgLandmarks = _G_OWGEN.mod_sup( (...), 'ogLandmarks')
local OgSecrets   = _G_OWGEN.mod_sup( (...), 'ogSecrets')
local OgSimulate  = _G_OWGEN.mod_sup( (...), 'ogSimulate')
local OgValidate  = _G_OWGEN.mod_sup( (...), 'ogValidate')
local OgRender    = _G_OWGEN.mod_sup( (...), 'ogRender')

M.Ex.new            = OgCore.new
M.Ex.generate       = OgCore.generate
M.Ex.render         = OgCore.render

M.Ex.build_terrain  = OgTerrain.generate
M.Ex.paint_biome    = OgBiome.paint
M.Ex.build_graph    = OgGraph.build
M.Ex.solve_layout   = OgLayout.solve
M.Ex.build_paths    = OgPath.build
M.Ex.place_landmarks= OgLandmarks.place
M.Ex.inject_secrets = OgSecrets.inject
M.Ex.balance        = OgSimulate.balance
M.Ex.validate       = OgValidate.fix

M.Ex.draw           = OgRender.draw

return M
