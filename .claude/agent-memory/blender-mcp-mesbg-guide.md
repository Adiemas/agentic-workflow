# Blender MCP for Middle Earth Strategy Battle Game Miniatures

Comprehensive guide to setting up and using ahujasid/blender-mcp (v1.5.5) with Claude Code for creating MESBG / Lord of the Rings miniatures.

---

## Part 1: Installation on Windows

### Prerequisites

- Blender 3.0 or newer (download from blender.org)
- Python 3.10 or newer
- The `uv` package manager

### Step 1: Install uv

Open PowerShell and run:

```powershell
powershell -c "irm https://astral.sh/uv/install.ps1 | iex"
```

Then add uv to your user PATH (restart your terminal or Claude Desktop after):

```powershell
$localBin = "$env:USERPROFILE\.local\bin"
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
[Environment]::SetEnvironmentVariable("Path", "$userPath;$localBin", "User")
```

### Step 2: Add the MCP Server to Claude Code

Run this single command in your terminal:

```bash
claude mcp add blender uvx blender-mcp
```

This registers the Blender MCP server so Claude Code can communicate with Blender.

**Note for Windows**: If using Claude Desktop instead of Claude Code, the config may need the `cmd /c` wrapper:

```json
{
    "mcpServers": {
        "blender": {
            "command": "cmd",
            "args": ["/c", "uvx", "blender-mcp"]
        }
    }
}
```

Claude Code handles this automatically with the `claude mcp add` command.

### Step 3: Install the Blender Addon

1. Download `addon.py` from https://github.com/ahujasid/blender-mcp/blob/main/addon.py
2. Open Blender
3. Go to **Edit > Preferences > Add-ons**
4. Click **"Install..."** and select the downloaded `addon.py` file
5. Enable the addon by checking the box next to **"Interface: Blender MCP"**

### Step 4: Connect Blender to Claude

1. In Blender, open the 3D View sidebar (press **N** if not visible)
2. Find the **"BlenderMCP"** tab in the sidebar
3. Enable checkboxes for the integrations you want:
   - **Poly Haven** -- for textures, HDRIs, and some models
   - **Hyper3D Rodin** -- for AI-generated 3D models
   - **Sketchfab** -- for downloading existing 3D models (requires API key)
4. Click **"Connect to Claude"**
5. The status should show a successful connection on port 9876

### Environment Variables (Optional)

If running Blender on a different host or port:

```bash
export BLENDER_HOST='localhost'
export BLENDER_PORT=9876
```

### Telemetry Control

To disable anonymous telemetry, add to your MCP config:

```json
{
    "mcpServers": {
        "blender": {
            "command": "uvx",
            "args": ["blender-mcp"],
            "env": {
                "DISABLE_TELEMETRY": "true"
            }
        }
    }
}
```

### Updating

When a new version is released:
1. Download the latest `addon.py` and replace the older one in Blender (Edit > Preferences > Add-ons, remove old, install new)
2. Remove and re-add the MCP server: `claude mcp remove blender && claude mcp add blender uvx blender-mcp`

---

## Part 2: All Available Tools and Capabilities

The Blender MCP server exposes the following tools to Claude:

### Scene Inspection

| Tool | Description | Parameters |
|------|-------------|------------|
| `get_scene_info` | Get detailed information about the current Blender scene (all objects, lights, camera, etc.) | None |
| `get_object_info` | Get detailed information about a specific object | `object_name` (string) |
| `get_viewport_screenshot` | Capture a screenshot of the current 3D viewport | `max_size` (int, default 800) -- max dimension in pixels |

### Code Execution

| Tool | Description | Parameters |
|------|-------------|------------|
| `execute_blender_code` | Execute arbitrary Python code inside Blender. This is the most powerful tool -- it can do anything Blender's Python API can do. | `code` (string) -- Python code to execute |

This is the backbone tool. When built-in tools are insufficient, Claude can write and execute raw `bpy` (Blender Python API) code to perform any operation: creating meshes vertex-by-vertex, applying modifiers, setting up armatures, exporting files, etc.

### Poly Haven Integration (requires checkbox enabled in Blender sidebar)

| Tool | Description | Key Parameters |
|------|-------------|----------------|
| `get_polyhaven_status` | Check if Poly Haven integration is enabled | None |
| `get_polyhaven_categories` | List categories for an asset type | `asset_type` ("hdris", "textures", "models", "all") |
| `search_polyhaven_assets` | Search for Poly Haven assets | `asset_type`, `categories` (comma-separated) |
| `download_polyhaven_asset` | Download and import a Poly Haven asset into Blender | `asset_id`, `asset_type`, `resolution` ("1k"/"2k"/"4k"), `file_format` |
| `set_texture` | Apply a downloaded Poly Haven texture to an object | `object_name`, `texture_id` |

**Asset types available from Poly Haven:**
- `hdris` -- environment lighting (studio, outdoor, indoor)
- `textures` -- PBR material textures (stone, wood, metal, ground, fabric, etc.)
- `models` -- 3D models (rocks, vegetation, furniture, etc.)

### Sketchfab Integration (requires API key configured in Blender sidebar)

| Tool | Description | Key Parameters |
|------|-------------|----------------|
| `get_sketchfab_status` | Check if Sketchfab integration is enabled | None |
| `search_sketchfab_models` | Search Sketchfab's model library | `query` (string), `categories`, `count` (default 20), `downloadable` (default true) |
| `get_sketchfab_model_preview` | Get a thumbnail preview of a model before downloading | `uid` (string) |
| `download_sketchfab_model` | Download and import a Sketchfab model, scaled to a target size | `uid` (string), `target_size` (float -- size in meters) |

### Hyper3D Rodin Integration (AI 3D Model Generation)

| Tool | Description | Key Parameters |
|------|-------------|----------------|
| `get_hyper3d_status` | Check if Hyper3D Rodin is enabled and which mode it uses | None |
| `generate_hyper3d_model_via_text` | Generate a 3D model from a text description | `text_prompt` (string, English), `bbox_condition` (optional, list of 3 floats for L/W/H ratio) |
| `generate_hyper3d_model_via_images` | Generate a 3D model from reference images | `input_image_paths` or `input_image_urls` (list), `bbox_condition` (optional) |
| `poll_rodin_job_status` | Check if generation is complete (polling API) | `subscription_key` or `request_id` |
| `import_generated_asset` | Import the completed generated model into Blender | `name` (string), `task_uuid` or `request_id` |

**Hyper3D workflow is a multi-step process:**
1. Generate (via text or image) -- returns a task_uuid and subscription_key
2. Poll status -- check repeatedly until status is "Done"
3. Import -- bring the finished model into the Blender scene
4. Adjust -- reposition, scale, and rotate as needed

**Free trial limits:** The built-in free trial key has a daily generation limit. For more, get your own key from hyper3d.ai or fal.ai.

### Hunyuan3D Integration (AI 3D Model Generation)

| Tool | Description | Key Parameters |
|------|-------------|----------------|
| `get_hunyuan3d_status` | Check if Hunyuan3D is enabled | None |
| `generate_hunyuan3d_model` | Generate a 3D model from text and/or image | `text_prompt` (optional), `input_image_url` (optional) |
| `poll_hunyuan_job_status` | Check if generation is complete | `job_id` |
| `import_generated_asset_hunyuan` | Import the completed model | `name`, `zip_file_url` |

### Built-in Prompt

The server includes an `asset_creation_strategy` prompt that defines the recommended order for creating assets:
1. Check scene with `get_scene_info()`
2. Check which integrations are enabled
3. Priority order: Sketchfab for specific objects, Poly Haven for generic items and textures, Hyper3D/Hunyuan3D for custom unique items
4. Fall back to Python scripting only when no suitable asset exists

---

## Part 3: Middle Earth Miniature Workflow

### Scale Considerations for MESBG

MESBG miniatures use two common scales:
- **25mm scale** (original Games Workshop style) -- a standing human figure is approximately 25mm from feet to eyes
- **28mm/32mm "heroic" scale** (modern standard) -- a standing human figure is approximately 28-32mm from feet to top of head

In Blender units (1 unit = 1 meter):
- A 28mm miniature human = **0.028 meters** (28mm) tall
- A 32mm miniature human = **0.032 meters** tall
- A typical round base is 25mm diameter = **0.025 meters**
- Cavalry bases are 40mm x 25mm or 40mm x 40mm
- Monster bases are 40mm, 50mm, or 60mm diameter

**Practical tip**: It is often easier to model at a larger scale (e.g., 1 Blender unit = 1 real-world unit at human height ~1.7m) and then scale down to miniature size at the very end before export. This avoids precision issues with very small geometry.

### Workflow Overview for a MESBG Miniature

The process combines AI-generated base shapes with manual refinement:

```
1. Generate base body shape (Hyper3D Rodin or manual sculpting)
2. Add/refine equipment details (sword, shield, armor plates)
3. Apply base texture references for visualization
4. Create the miniature base
5. Scale to 28mm/32mm
6. Check for printability (wall thickness, overhangs, supports)
7. Export as STL
```

### Step-by-Step: Creating a Gondor Soldier

#### Phase 1: Generate the Base Body

Use Hyper3D Rodin to generate a starting shape:

**Prompt to Claude with Blender MCP active:**
```
Check if Hyper3D Rodin is enabled. If so, generate a 3D model with this
text prompt: "A medieval soldier in plate armor standing upright, holding
a sword in right hand and a round shield in left hand, heroic fantasy
style, tabletop miniature proportions"

Use a bounding box ratio of [1.0, 1.0, 2.0] to make the model taller
than wide (humanoid proportions).
```

Claude will:
1. Call `get_hyper3d_status()` to verify the integration
2. Call `generate_hyper3d_model_via_text()` with the prompt
3. Poll with `poll_rodin_job_status()` until complete
4. Import with `import_generated_asset()`

#### Phase 2: Refine the Shape

After importing the AI-generated model, use `execute_blender_code` for refinements:

**Prompt to Claude:**
```
The imported model needs adjustment:
1. Get the scene info and find the imported soldier model
2. Scale it so the figure stands approximately 1.7 meters tall (we will
   scale to miniature size later)
3. Make sure the model's feet are at Z=0 (ground level)
4. Apply a Decimate modifier to reduce polygon count to about 50,000
   faces (good for 3D printing at miniature scale)
5. Apply a Remesh modifier in smooth mode at a voxel size of 0.003 to
   clean up the mesh topology
```

Claude will write and execute Python code using `bpy` to perform each step.

#### Phase 3: Add Gondor-Specific Details via Code

**Prompt to Claude:**
```
Using execute_blender_code, add these details to the soldier:
1. Create a flat circular disc (cylinder with very low height) and
   position it on the shield face to represent the White Tree of Gondor
   emblem
2. Add a cone shape on top of the helmet to represent the Gondor helm
   crest/spike
3. Boolean-union these additions to the main body mesh
```

#### Phase 4: Create the Base

**Prompt to Claude:**
```
Create a standard 25mm round base for the miniature:
1. Add a cylinder with radius 0.0125 meters (25mm diameter) and height
   0.003 meters (3mm thick)
2. Position it at the origin with the top face at Z=0
3. Apply a Poly Haven ground texture to the base -- search for "rock_ground"
   or "dirt" textures and apply one at 1k resolution
4. Make sure the soldier model is standing centered on the base
```

Claude will:
1. Execute Python code to create the cylinder
2. Call `search_polyhaven_assets()` for ground textures
3. Call `download_polyhaven_asset()` to get the texture
4. Call `set_texture()` to apply it to the base

#### Phase 5: Scale to Miniature Size

**Prompt to Claude:**
```
Now scale everything to 28mm miniature scale:
1. Select both the soldier and the base
2. The soldier should be approximately 1.7m tall currently
3. Scale both objects together so the soldier is 0.028 meters (28mm) tall
4. That means multiply all dimensions by (0.028 / 1.7) = approximately 0.01647
5. Apply the scale transformation
6. Center everything at the origin
```

#### Phase 6: Export for 3D Printing

**Prompt to Claude:**
```
Prepare the model for 3D printing and export as STL:
1. Select all objects (soldier + base)
2. Join them into a single mesh (Ctrl+J equivalent)
3. Check for non-manifold edges and try to fix them
4. Recalculate normals to point outward
5. Export as STL to my desktop: C:/Users/ethan/Desktop/gondor_soldier.stl
6. Use millimeter scale in the export settings
```

Claude will execute code like:
```python
import bpy

# Select all mesh objects
bpy.ops.object.select_all(action='DESELECT')
for obj in bpy.data.objects:
    if obj.type == 'MESH':
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj

# Join into one mesh
bpy.ops.object.join()

# Fix normals
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.normals_make_consistent(inside=False)
bpy.ops.object.mode_set(mode='OBJECT')

# Export STL
bpy.ops.wm.stl_export(
    filepath="C:/Users/ethan/Desktop/gondor_soldier.stl",
    export_selected_objects=True,
    global_scale=1000.0  # Convert meters to millimeters
)
```

### Using Poly Haven for Base Textures

Poly Haven is especially useful for miniature base decoration. The textures serve two purposes:
1. **Visualization** -- seeing what the painted base might look like
2. **Displacement** -- using height maps to add actual 3D texture to the base surface

**Useful Poly Haven texture categories for MESBG bases:**
- Ground: `rock_ground`, `gravel`, `dirt`, `grass`, `mud`
- Stone: `cobblestone`, `castle_brick`, `stone_wall` (for Minas Tirith bases)
- Nature: `forest_floor`, `moss`, `bark` (for woodland realm bases)

**Prompt example:**
```
Search Poly Haven for textures in the "ground" category, then download
"rocky_dirt" at 2k resolution. Apply it to the base object and also use
its displacement map to add subtle 3D texture to the base surface with
a displacement modifier at a strength of 0.001 meters.
```

### Using Hyper3D Rodin Effectively for Miniatures

**What works well:**
- Full character poses ("knight standing with sword raised")
- Creatures and monsters ("cave troll holding a hammer")
- Simple props ("medieval wooden cart", "stone ruins pillar")
- Mounts ("armored horse rearing up")

**What does not work well:**
- Very fine detail (individual chain mail links, tiny facial features)
- Multi-part assemblies in one generation
- Specific IP-accurate designs (it generates generic fantasy, not GW-accurate sculpts)
- Terrain or ground -- use Poly Haven or manual modeling instead

**Tips for better Hyper3D results:**
- Keep text prompts short and descriptive
- Specify the pose clearly
- Use `bbox_condition` to control proportions: `[1, 1, 2]` for humanoids, `[2, 1, 1]` for long creatures, `[1, 1, 1]` for round/cubic objects
- Generate the body and major equipment as one piece, add fine details separately in Blender

### Using Sketchfab for Existing Models

If someone has already published a suitable miniature or character model on Sketchfab, you can download and adapt it:

**Prompt example:**
```
Search Sketchfab for "gondor soldier lord of the rings" with downloadable
filter on. Show me previews of the top results. Then download the best
match at a target size of 1.7 meters (we will scale down later).
```

**Important:** Respect model licenses. Many Sketchfab models use Creative Commons licenses that require attribution. Check the license before using for anything beyond personal use.

---

## Part 4: Practical Session Guide

### Starting a Session

Every session should begin with these checks:

**Opening prompt:**
```
Connect to Blender and:
1. Get the current scene info
2. Check the status of Poly Haven, Hyper3D Rodin, and Sketchfab integrations
3. Clear the default scene (remove the default cube, light, and camera)
4. Set up a clean workspace for miniature modeling
```

### Example Prompts for MESBG Miniatures

#### Warriors of Minas Tirith
```
Generate a 3D model of a medieval soldier in full plate armor with a
tall pointed helmet, holding a spear in the right hand and a large
kite shield in the left hand. The pose should be standing at attention.
After importing, scale to 28mm miniature height and add a 25mm round base.
```

#### Mordor Orc
```
Generate a 3D model of a hunched goblin-like warrior in crude leather
armor and a rough iron helmet, carrying a curved scimitar. The figure
should look menacing and slightly crouched. Scale to 25mm (orcs are
shorter than men in MESBG). Add a 25mm round base.
```

#### Gandalf-style Wizard
```
Generate a 3D model of an elderly wizard in flowing robes and a tall
pointed hat, holding a staff in one hand. The pose should be walking
forward with robes billowing slightly. After import, scale to 32mm
(heroic scale for an important character) and add a 25mm round base.
```

#### Terrain Piece -- Ruins of Osgiliath
```
I want to create a small terrain piece representing ruined stone walls:
1. Create two broken wall segments using cube primitives, angled slightly
2. Apply a Poly Haven stone/castle texture at 2k resolution
3. Use displacement mapping for realistic surface detail
4. Add some Poly Haven rock models scattered around the base
5. Create a 100mm x 60mm rectangular base
6. Export as STL for printing
```

#### Cavalry -- Rohirrim Rider
```
Generate a 3D model of an armored horse in a galloping pose, then
separately generate a mounted warrior with a spear and round shield.
Position the rider on the horse. Scale the combined model so the rider
is 28mm tall. Create a 40mm x 25mm oval/rectangular cavalry base.
Export as STL.
```

### Iterating on Designs

The key workflow pattern is: generate, inspect, refine, repeat.

```
Step 1: "Generate a 3D model of [description]"
Step 2: "Take a viewport screenshot so I can see how it looks"
Step 3: "The proportions need work -- the arms are too long and the
         helmet is too small. Scale the arms down by 15% and scale
         the helmet up by 20% using proportional editing"
Step 4: "Take another screenshot"
Step 5: "Better. Now add [detail] and fix [issue]"
... repeat until satisfied ...
Final: "Export as STL at 28mm scale"
```

Use `get_viewport_screenshot` frequently to visually inspect progress without leaving your terminal.

### Tips for Print-Ready Output

1. **Wall thickness**: Minimum 0.8mm for resin printing, 1.2mm for FDM. At 28mm scale, that is extremely thin -- most miniature features should be at least 1mm thick in real-world size.

2. **Overhangs**: Resin printers handle overhangs better than FDM. For FDM, keep overhangs under 45 degrees or plan for supports.

3. **Manifold mesh**: The mesh must be "watertight" with no holes, non-manifold edges, or flipped normals. Ask Claude to run mesh analysis:
   ```
   Check the mesh for non-manifold geometry, fix any issues, and
   recalculate all normals pointing outward.
   ```

4. **Polygon count**: For a 28mm miniature printed on a resin printer, 50,000-200,000 triangles is a good range. More detail than that will not be visible at that scale.

5. **Base attachment**: Make sure the figure's feet overlap slightly with the base geometry, or use a Boolean union to ensure they are one solid piece.

6. **Scale verification**: Always double-check the final STL dimensions. The base should be exactly 25mm in diameter. Open the STL in your slicer and measure before printing.

7. **Hollowing**: For larger models (monsters, terrain), consider hollowing to save resin. This is typically done in the slicer, not in Blender.

### Common Blender MCP Troubleshooting

- **"Connection refused"**: Make sure you clicked "Connect to Claude" in the Blender sidebar panel first.
- **First command fails but subsequent ones work**: This is a known quirk. Just retry.
- **Timeout errors on complex operations**: Break your request into smaller steps. Instead of "create a full scene," do one object at a time.
- **Poly Haven shows disabled**: Check the checkbox in the BlenderMCP sidebar in Blender.
- **Hyper3D daily limit reached**: Wait for the next day or configure your own API key from hyper3d.ai or fal.ai.
- **Sketchfab download fails**: Ensure your API key is configured and the model is actually downloadable (some are view-only).

### Saving Your Work

Always save your Blender file frequently. The `execute_blender_code` tool can run arbitrary Python, which is powerful but can also break things:

```
Save the current Blender file as
C:/Users/ethan/Desktop/gondor_soldier_project.blend
```

Claude will execute: `bpy.ops.wm.save_as_mainfile(filepath="C:/Users/ethan/Desktop/gondor_soldier_project.blend")`

---

## Quick Reference: Tool Cheat Sheet

| Goal | Tool(s) to Use |
|------|---------------|
| See what is in the scene | `get_scene_info` |
| Inspect one object | `get_object_info` |
| See the viewport visually | `get_viewport_screenshot` |
| Create/modify objects with code | `execute_blender_code` |
| Add ground/stone/wood textures | `search_polyhaven_assets` + `download_polyhaven_asset` + `set_texture` |
| Add HDRI environment lighting | `download_polyhaven_asset` (type: hdris) |
| Generate custom 3D model from text | `generate_hyper3d_model_via_text` + `poll_rodin_job_status` + `import_generated_asset` |
| Generate custom 3D model from image | `generate_hyper3d_model_via_images` + `poll_rodin_job_status` + `import_generated_asset` |
| Find existing 3D model | `search_sketchfab_models` |
| Preview a Sketchfab model | `get_sketchfab_model_preview` |
| Download a Sketchfab model | `download_sketchfab_model` |
| Do literally anything else in Blender | `execute_blender_code` (write bpy Python) |

---

## Source Information

- Repository: https://github.com/ahujasid/blender-mcp
- Version at time of writing: 1.5.5
- License: MIT
- Setup video: https://www.youtube.com/watch?v=neoK_WMq92g
- Full tutorial video: https://www.youtube.com/watch?v=lCyQ717DuzQ
- Community Discord: https://discord.gg/z5apgR8TFU
