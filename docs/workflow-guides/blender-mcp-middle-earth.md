# Blender MCP Guide: Middle Earth Miniature Design

A complete guide to setting up and using the Blender MCP server with Claude Code for designing and 3D printing Middle Earth Strategy Battle Game (MESBG) miniatures.

---

## 1. Installation

### Prerequisites
- **Blender 4.0+** installed ([blender.org/download](https://www.blender.org/download/))
- **Python 3.10+** with `uv` or `pip` (Blender bundles its own Python, but the MCP server needs system Python)
- **Claude Code** CLI installed

### Install Blender MCP Server

```bash
# Add to Claude Code (recommended - uses uvx for on-demand install)
claude mcp add blender -- uvx blender-mcp

# Or install globally
pip install blender-mcp
```

### Install Blender Addon

1. Download `addon.py` from [github.com/ahujasid/blender-mcp](https://github.com/ahujasid/blender-mcp)
2. Open Blender > **Edit > Preferences > Add-ons**
3. Click **Install...** and select the downloaded `addon.py`
4. Enable **"Interface: Blender MCP"** in the addon list
5. In the 3D Viewport, press **N** to open the sidebar
6. Click the **BlenderMCP** tab
7. Click **Start MCP Server** (default: localhost:9876)

### Verify Connection

Start a Claude Code session:
```bash
claude
```
Claude should now have access to Blender tools. Test with:
```
Create a simple cube in Blender
```

---

## 2. Blender MCP Capabilities

### Core Tools

| Tool | What It Does |
|------|-------------|
| **create_object** | Create primitives (cube, sphere, cylinder, cone, torus, plane) |
| **modify_object** | Move, rotate, scale, rename objects |
| **delete_object** | Remove objects from the scene |
| **get_scene_info** | Inspect all objects, their transforms, and materials |
| **set_material** | Apply colors and materials to objects |
| **execute_blender_code** | Run arbitrary Python (bpy) code inside Blender |
| **get_screenshot** | Capture the current viewport for visual feedback |

### Asset Integration

| Feature | Description |
|---------|-------------|
| **Poly Haven** | Free HDRIs, PBR textures, and 3D models. Great for base textures (grass, stone, dirt) |
| **Hyper3D Rodin** | AI-powered 3D model generation from text descriptions. Good for generating rough shapes |
| **Sketchfab** | Search and download 3D models. Useful for reference poses and equipment |

### Key Limitation
The MCP server communicates with Blender via a socket connection. Blender must be running with the addon active. Claude sends commands, Blender executes them, and results come back. This means:
- Blender GUI stays open (you can see changes in real-time)
- You can manually adjust things in Blender between Claude commands
- Complex operations use `execute_blender_code` for full Python API access

---

## 3. Middle Earth Miniature Workflow

### Scale Reference

| Faction | Typical Base | Figure Height | Scale |
|---------|-------------|---------------|-------|
| Warriors (Gondor, Rohan, Mordor) | 25mm round | 28mm to eye | 1:56 |
| Heroes (Aragorn, Gandalf) | 25mm round | 30-32mm | 1:56 heroic |
| Cavalry (Riders of Rohan) | 40x60mm oval | 45mm mounted | 1:56 |
| Monsters (Balrog, Treebeard) | 60mm+ round | 60-100mm+ | Varies |

**In Blender:** Work at 100x scale (a 28mm figure = 2.8 Blender units tall), then scale down on STL export. This makes modeling much easier.

### Step-by-Step: Creating a Gondor Soldier

#### Phase 1: Scene Setup

Tell Claude:
```
Set up a fresh Blender scene for miniature design:
1. Clear all default objects
2. Set units to millimeters
3. Add a 25mm diameter, 3mm tall cylinder at origin for the base
4. Add a ground plane with a stone texture from Poly Haven for reference
5. Set up a camera angle looking down at 45 degrees
```

#### Phase 2: Body Blockout

```
Create the body blockout for a 28mm scale Gondor soldier standing at attention:
1. Create a torso using a scaled cube (shoulders wider than hips)
2. Add a sphere for the head, positioned at 28mm height
3. Add cylinder arms at the sides
4. Add cylinder legs
5. Use subdivision surface modifier (level 2) on all body parts
6. Join all body parts into a single mesh called "Soldier"

Use execute_blender_code for precise positioning. The figure should be
approximately 28mm tall from base to eye level (2.8 Blender units at 100x scale).
```

#### Phase 3: Armor and Equipment

```
Add Gondor armor details to the soldier:

1. HELMET: Create a round half-sphere helmet with a nose guard
   - Gondor helmets have a pointed top with wing-like side pieces
   - Add a crest ridge along the top

2. SHIELD: Create a large round shield (Gondor-style, flat with raised rim)
   - 12mm diameter at scale
   - Attach to left arm
   - Add the White Tree of Gondor emblem (simplified - a tree shape on the face)

3. SWORD: Create a straight sword
   - 15mm blade length at scale
   - Crossguard and grip
   - Attach to right hand

4. ARMOR: Add a breastplate and tassets
   - Thicken the torso slightly for the breastplate
   - Add rectangular plates hanging from the waist (tassets)
   - Add pauldrons (shoulder plates)

Use boolean operations to combine pieces. Keep it chunky enough for
FDM printing (minimum 0.8mm wall thickness) or detail for resin (0.3mm minimum).
```

#### Phase 4: Detail and Refinement

```
Refine the Gondor soldier with these details:

1. Add a chainmail texture to exposed areas between armor plates
   - Use a displacement modifier with a fine grid pattern

2. Smooth the transitions between body and armor
   - Use the smooth modifier selectively

3. Add a cloak/cape flowing from the shoulders
   - Create a plane, subdivide 10x, drape from shoulders
   - Shape it flowing backward slightly

4. Ensure the figure sits properly on the base
   - Feet should connect to the base
   - Use boolean union to merge figure and base into one piece

Take a screenshot so I can review the current state.
```

#### Phase 5: Print Preparation

```
Prepare the model for 3D printing:

1. Join ALL objects into a single mesh
2. Run these checks via execute_blender_code:
   - Check for non-manifold edges (must be zero)
   - Recalculate all normals to face outward
   - Remove duplicate vertices (merge by distance: 0.001)
   - Fill any holes
3. Apply all modifiers
4. Verify the mesh is watertight
5. Check minimum wall thickness (flag anything under 0.3mm for resin)
6. Export as STL to output/stl/gondor-soldier.stl
   - Scale: multiply by 0.01 (100x scale -> real 28mm)
   - Binary format (smaller file)

Report the final stats: vertex count, face count, file size, and any remaining issues.
```

#### Phase 6: Validation

```
Run the mesh validator on the exported STL:
blender --background --python scripts/blender/validate-mesh.py -- output/stl/gondor-soldier.stl
```

### Alternative: AI-Generated Base Shape

For faster results, use Hyper3D Rodin through Blender MCP:

```
Use Hyper3D Rodin to generate a 3D model of:
"A medieval knight in plate armor holding a round shield and sword,
standing in a heroic pose, low-poly game asset style"

Then:
1. Import the generated model
2. Scale to 28mm height
3. Place on a 25mm base
4. Clean up the mesh for 3D printing
5. Add Gondor-specific details (White Tree on shield, helmet crest)
6. Export as STL
```

---

## 4. Faction Design Guides

### Gondor
- **Colors:** Silver/mithril armor, black surcoats, blue accent
- **Armor:** Plate with chainmail, winged helmets, tower shields
- **Emblems:** White Tree, Seven Stars, Winged Crown
- **Key heroes:** Aragorn (ranger cloak + Anduril), Boromir (round shield + horn), Faramir (ranger gear)

### Rohan
- **Colors:** Green, gold, brown leather
- **Armor:** Scale mail and leather, horse-mane crested helmets
- **Emblems:** Horse/sun motifs, interlocking knotwork
- **Key heroes:** Theoden (crowned helm), Eomer (tall crest), Eowyn (lighter armor)
- **Special:** Riders need oval 40x60mm cavalry bases

### Mordor/Isengard
- **Colors:** Black, dark iron, red accents
- **Armor:** Crude plate, spiked helmets, irregular shields
- **Orcs:** Hunched posture, oversized weapons, varied armor scraps
- **Uruk-hai:** Upright posture, heavy plate, White Hand emblem, pike or sword/shield

### Elves
- **Colors:** Gold, silver, deep blue/green
- **Armor:** Flowing curves, leaf motifs, no hard angles
- **Helmets:** Open-faced with sweeping curves
- **Key:** Elven weapons have distinctive curved/leaf-blade shapes

### Dwarves
- **Colors:** Iron, bronze, deep reds
- **Armor:** Heavy plate, geometric patterns, rune inscriptions
- **Weapons:** Axes (single and double), mattocks, rarely swords
- **Beards:** Prominent feature, braided, sometimes armored

---

## 5. Tips and Best Practices

### Modeling for Print
1. **Thick is better than thin** - At 28mm scale, a real sword blade would be paper-thin. Make weapons 1-2mm thick
2. **Flat contact points** - Where the model touches the base, make it flat for good adhesion
3. **Consider support removal** - Design poses that minimize overhangs (arms close to body)
4. **Separate pieces** - For complex models, design arm/weapon/head as separate STLs that slot together
5. **Test with a simple print** - Print the base first to verify scale before the full model

### Using Claude Effectively
1. **Show screenshots** - Ask Claude to take screenshots after each major step so you can review
2. **Iterate in phases** - Don't try to get everything right in one prompt. Blockout -> Detail -> Refine
3. **Use execute_blender_code** - For precise operations, have Claude write Python scripts
4. **Save checkpoints** - Save your .blend file at each phase so you can revert
5. **Combine AI + manual** - Use Blender MCP for the bulk of work, then touch up manually in Blender

### Printing Recommendations
| Printer Type | Layer Height | Best For |
|-------------|-------------|----------|
| Resin (SLA/MSLA) | 0.025-0.05mm | Character miniatures, fine detail |
| FDM (0.2mm nozzle) | 0.08-0.12mm | Terrain, buildings, large monsters |
| FDM (0.4mm nozzle) | 0.12-0.16mm | Terrain only at this scale |

**Resin is strongly recommended for 28mm character miniatures.** FDM cannot resolve facial features, belt buckles, or chainmail texture at this scale.

---

## 6. Example Session Prompts

### Quick Start
```
I want to create a Rohan Royal Guard miniature for MESBG.
28mm scale, 25mm round base. He should be standing with spear
and shield, wearing horse-crested helmet and green cloak.
Design for resin printing.
```

### Batch Production
```
Create a set of 5 different Gondor warrior poses for MESBG:
1. Sword and shield, defensive stance
2. Sword raised overhead, charging
3. Spear and shield, thrusting
4. Archer drawing bow
5. Standard bearer with flag

All 28mm scale on 25mm bases. Export each as separate STL files.
Use the same base body mesh and vary the poses and equipment.
```

### Terrain
```
Create a Minas Tirith ruined wall section for MESBG terrain:
- 100mm x 60mm base
- Partial stone wall with archway (40mm tall)
- Rubble and fallen stones around the base
- Weathered/damaged stone texture
- Export as STL for FDM printing at 0.12mm layer height
```

### Hero Model
```
Create Gandalf the White for MESBG:
- 28mm scale, 25mm round base
- Flowing robes and long beard
- Staff in right hand (Glamdring optional)
- Calm, powerful stance
- Robes should have flowing fabric detail but be thick enough for printing
- Export as STL for resin printing
```
