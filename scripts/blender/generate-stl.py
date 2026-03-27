"""
scripts/blender/generate-stl.py
Base Blender headless script for generating STL files.
Run: blender --background --python scripts/blender/generate-stl.py -- [args]

This script provides the framework for procedural miniature generation.
Specific designs are created by the blender-designer agent.
"""
import bpy
import bmesh
import sys
import os
import math
import json
from pathlib import Path

# Parse arguments after "--"
argv = sys.argv
args = argv[argv.index("--") + 1:] if "--" in argv else []


def clear_scene():
    """Remove all objects from the scene."""
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()


def create_base(diameter_mm: float = 25, height_mm: float = 3) -> bpy.types.Object:
    """Create a circular miniature base.

    Standard sizes:
    - 25mm: infantry (Warhammer, LOTR warriors)
    - 32mm: larger infantry (Primaris, heroes)
    - 40mm: larger models (Terminators, cavalry)
    - 50mm: monsters
    - 60mm+: large monsters, vehicles
    """
    scale = 0.001  # mm to Blender units (meters)
    radius = (diameter_mm / 2) * scale
    height = height_mm * scale

    bpy.ops.mesh.primitive_cylinder_add(
        radius=radius,
        depth=height,
        location=(0, 0, height / 2),
        vertices=64
    )
    base = bpy.context.active_object
    base.name = "Base"
    return base


def create_humanoid_armature(height_mm: float = 28) -> bpy.types.Object:
    """Create a basic humanoid armature for posing.

    Args:
        height_mm: Total height of the miniature (28mm or 32mm standard)
    """
    scale = 0.001
    h = height_mm * scale

    bpy.ops.object.armature_add(location=(0, 0, 3 * scale))
    armature = bpy.context.active_object
    armature.name = "Armature"

    bpy.ops.object.mode_set(mode='EDIT')

    # Basic humanoid skeleton proportions
    bones = armature.data.edit_bones
    spine = bones['Bone']
    spine.name = 'Spine'
    spine.head = (0, 0, 0)
    spine.tail = (0, 0, h * 0.4)

    # Add more bones for posing
    chest = bones.new('Chest')
    chest.head = spine.tail
    chest.tail = (0, 0, h * 0.6)
    chest.parent = spine

    head_bone = bones.new('Head')
    head_bone.head = chest.tail
    head_bone.tail = (0, 0, h * 0.85)
    head_bone.parent = chest

    bpy.ops.object.mode_set(mode='OBJECT')
    return armature


def apply_subdivision(obj: bpy.types.Object, levels: int = 2):
    """Apply subdivision surface modifier for smoother meshes."""
    mod = obj.modifiers.new(name="Subdivision", type='SUBSURF')
    mod.levels = levels
    mod.render_levels = levels
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=mod.name)


def boolean_union(target: bpy.types.Object, tool: bpy.types.Object):
    """Combine two objects using boolean union."""
    mod = target.modifiers.new(name="Boolean", type='BOOLEAN')
    mod.operation = 'UNION'
    mod.object = tool
    bpy.context.view_layer.objects.active = target
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(tool)


def export_stl(filepath: str, scale: float = 1000.0):
    """Export scene to STL file.

    Args:
        filepath: Output path for STL file
        scale: Scale factor (1000 = mm units, Blender default is meters)
    """
    output_path = Path(filepath)
    output_path.parent.mkdir(parents=True, exist_ok=True)

    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_mesh.stl(
        filepath=str(output_path),
        check_existing=False,
        use_selection=True,
        global_scale=scale,
        ascii=False
    )
    print(f"Exported STL to: {output_path}")
    print(f"File size: {output_path.stat().st_size / 1024:.1f} KB")


def main():
    """Main entry point - override this for specific designs."""
    if not args:
        print("Usage: blender --background --python generate-stl.py -- <design_json>")
        print("  design_json: path to JSON file describing the miniature")
        return

    design_file = args[0]
    with open(design_file) as f:
        design = json.load(f)

    clear_scene()

    # Create base
    base_size = design.get("base_mm", 25)
    create_base(diameter_mm=base_size)

    # Export
    output = design.get("output", "output/stl/miniature.stl")
    export_stl(output)


if __name__ == "__main__":
    main()
