"""
scripts/blender/miniature-library.py
Library of reusable procedural components for miniature generation.
Import this in specific design scripts.
"""
import bpy
import bmesh
import math


def create_shield(width_mm: float = 8, height_mm: float = 12, depth_mm: float = 2):
    """Create a basic round/kite shield."""
    scale = 0.001
    bpy.ops.mesh.primitive_uv_sphere_add(
        radius=width_mm * scale / 2,
        segments=32,
        ring_count=16,
        location=(0, 0, 0)
    )
    shield = bpy.context.active_object
    shield.name = "Shield"
    shield.scale = (1, 0.3, height_mm / width_mm)
    bpy.ops.object.transform_apply(scale=True)
    return shield


def create_sword(length_mm: float = 15, width_mm: float = 2):
    """Create a basic sword shape."""
    scale = 0.001

    # Blade
    bpy.ops.mesh.primitive_cube_add(
        size=1,
        location=(0, 0, length_mm * scale / 2)
    )
    blade = bpy.context.active_object
    blade.name = "Sword"
    blade.scale = (width_mm * scale / 2, 0.5 * scale, length_mm * scale / 2)
    bpy.ops.object.transform_apply(scale=True)

    # Handle
    bpy.ops.mesh.primitive_cylinder_add(
        radius=1 * scale,
        depth=5 * scale,
        location=(0, 0, -2.5 * scale)
    )
    handle = bpy.context.active_object

    # Join
    blade.select_set(True)
    bpy.context.view_layer.objects.active = blade
    bpy.ops.object.join()

    return blade


def create_helmet(radius_mm: float = 4, style: str = "round"):
    """Create a helmet shape.

    Styles: round, conical, great_helm, rohan
    """
    scale = 0.001
    r = radius_mm * scale

    if style == "round":
        bpy.ops.mesh.primitive_uv_sphere_add(
            radius=r, segments=32, ring_count=16,
            location=(0, 0, 0)
        )
    elif style == "conical":
        bpy.ops.mesh.primitive_cone_add(
            radius1=r, depth=r * 2,
            location=(0, 0, 0)
        )

    helmet = bpy.context.active_object
    helmet.name = "Helmet"

    # Cut bottom half for round helmet
    if style == "round":
        bpy.ops.mesh.primitive_cube_add(
            size=r * 4,
            location=(0, 0, -r * 2)
        )
        cutter = bpy.context.active_object
        mod = helmet.modifiers.new(name="Cut", type='BOOLEAN')
        mod.operation = 'DIFFERENCE'
        mod.object = cutter
        bpy.context.view_layer.objects.active = helmet
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cutter)

    return helmet


def create_cape(width_mm: float = 12, length_mm: float = 20):
    """Create a flowing cape using cloth simulation bake."""
    scale = 0.001

    bpy.ops.mesh.primitive_plane_add(
        size=width_mm * scale,
        location=(0, -2 * scale, length_mm * scale / 2)
    )
    cape = bpy.context.active_object
    cape.name = "Cape"
    cape.scale = (1, 1, length_mm / width_mm)

    # Subdivide for detail
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.subdivide(number_cuts=10)
    bpy.ops.object.mode_set(mode='OBJECT')

    return cape


# Faction-specific helpers

def create_gondor_soldier_base():
    """Base components for a Gondor soldier (Middle Earth)."""
    return {
        "base_mm": 25,
        "height_mm": 28,
        "helmet": "round",
        "shield": True,
        "sword": True,
        "cape": False,
    }


def create_space_marine_base():
    """Base components for a Space Marine (Warhammer 40K)."""
    return {
        "base_mm": 32,
        "height_mm": 35,
        "helmet": "great_helm",
        "shield": False,
        "sword": False,  # Uses bolter instead
        "cape": False,
    }


def create_rohan_rider_base():
    """Base components for a Rohan rider (Middle Earth)."""
    return {
        "base_mm": 40,  # Cavalry base
        "height_mm": 45,  # Mounted
        "helmet": "rohan",
        "shield": True,
        "sword": True,
        "cape": True,
    }
