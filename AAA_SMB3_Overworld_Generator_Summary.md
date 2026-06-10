# AAA SMB3 Overworld Generator — Feature Summary
Solar2D Procedural Nintendo-Style World Generator

---

# CORE PURPOSE

Generates:
- Super Mario Bros. 3 style overworld maps
- branching paths
- biome worlds
- castles/forts/toad houses
- roads & bridges
- secrets
- landmarks
- difficulty progression
- replayable worlds from seeds

Architecture:
- fully modular
- scalable
- deterministic
- mobile-friendly
- AAA-style layered PCG pipeline

---

# GENERATOR PIPELINE

```text
Seed
 ↓
Terrain
 ↓
Biome Paint
 ↓
Progression Graph
 ↓
Layout Solve
 ↓
Road Routing
 ↓
Landmarks
 ↓
Secrets
 ↓
Difficulty Balance
 ↓
Validation / Repair
 ↓
Render
```

---

# MODULE OVERVIEW

| Module | Responsibility |
|---|---|
| `owgen_core.lua` | Main orchestrator |
| `owgen_graph.lua` | Progression graph |
| `owgen_layout.lua` | Node placement |
| `owgen_path.lua` | Roads & bridges |
| `owgen_terrain.lua` | Cellular terrain |
| `owgen_biome.lua` | Biome painting |
| `owgen_landmarks.lua` | Special landmarks |
| `owgen_secrets.lua` | Secret routes |
| `owgen_simulate.lua` | Reward pacing |
| `owgen_validate.lua` | Repair pass |
| `owgen_render.lua` | Debug renderer |

---

# MAIN API

# Create World

```lua
local _world=owgen.new({
    seed=1337,
    cols=32,
    rows=18,
    levels=28,
    biome="grass"
})
```

## Features
✅ deterministic generation  
✅ configurable size  
✅ configurable level count  
✅ biome presets  
✅ replayable seeds  

---

# Generate Entire World

```lua
owgen.generate(_world)
```

## Automatically Executes

```text
terrain.generate()
biome.paint()
graph.build()
layout.solve()
path.build()
landmarks.place()
secrets.inject()
simulate.balance()
validate.fix()
```

---

# Render Debug World

```lua
owgen.render(_world)
```

## Renders
✅ terrain  
✅ roads  
✅ bridges  
✅ nodes  
✅ secrets  
✅ rewards  
✅ landmarks  

---

# TERRAIN SYSTEM

Module:
```text
owgen_terrain.lua
```

Uses:
- cellular automata

Generates:
- landmasses
- lakes
- islands
- coastlines

---

## Generate Terrain Only

```lua
terrain.generate(_world)
```

---

# BIOME SYSTEM

Module:
```text
owgen_biome.lua
```

Paints:
- grass
- forests
- water
- themed regions

---

## Paint Biome

```lua
biome.paint(_world)
```

---

# PROGRESSION GRAPH

Module:
```text
owgen_graph.lua
```

Generates:
- gameplay progression
- branching paths
- difficulty curve
- node connectivity

---

## Build Progression Graph

```lua
graph.build(_world)
```

---

# GENERATED NODE TYPES

| Node Type | Purpose |
|---|---|
| `start` | player spawn |
| `level` | standard stage |
| `fort` | miniboss |
| `castle` | world boss |
| `toad` | bonus house |
| `spade` | mini game |
| `pipe` | warp area |

---

# NODE STRUCTURE

```lua
{
    id=5,
    type="fort",
    x=12,
    y=7,
    difficulty=0.65,
    links={6,7},
    secret=true,
    reward=true
}
```

---

# LAYOUT SOLVER

Module:
```text
owgen_layout.lua
```

Places graph nodes:
- on land
- with spacing
- readable progression
- Nintendo-like map flow

---

## Solve Layout

```lua
layout.solve(_world)
```

---

# ROAD GENERATOR

Module:
```text
owgen_path.lua
```

Builds:
- roads
- bridges
- path connections

Supports:
✅ water crossing  
✅ branching routes  
✅ shortcuts  

---

## Build Roads

```lua
path.build(_world)
```

---

# LANDMARK SYSTEM

Module:
```text
owgen_landmarks.lua
```

Places:
- mountains
- forests
- memorable locations

Purpose:
- world identity
- visual memory
- navigation landmarks

---

## Place Landmarks

```lua
landmarks.place(_world)
```

---

# SECRET SYSTEM

Module:
```text
owgen_secrets.lua
```

Injects:
- hidden nodes
- secret paths
- optional rewards
- lock gates

---

## Inject Secrets

```lua
secrets.inject(_world)
```
