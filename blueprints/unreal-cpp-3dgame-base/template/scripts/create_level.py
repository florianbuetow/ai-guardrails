"""One-time editor script, invoked only for a pristine project by just init."""

import unreal

level = unreal.get_editor_subsystem(unreal.LevelEditorSubsystem)
actors = unreal.get_editor_subsystem(unreal.EditorActorSubsystem)
assets = unreal.get_editor_subsystem(unreal.EditorAssetSubsystem)


def spawn(cls, label, position, yaw=0, pitch=0):
    rotation = unreal.Rotator(roll=0, pitch=pitch, yaw=yaw)
    actor = actors.spawn_actor_from_class(cls, unreal.Vector(*position), rotation)
    actor.set_actor_label(label)
    return actor


def material(name, rgb):
    tools = unreal.AssetToolsHelpers.get_asset_tools()
    instance = tools.create_asset(name, "/Game/Materials", unreal.MaterialInstanceConstant,
                                  unreal.MaterialInstanceConstantFactoryNew())
    editing = unreal.MaterialEditingLibrary
    editing.set_material_instance_parent(instance, unreal.load_asset("/Engine/BasicShapes/BasicShapeMaterial"))
    if not editing.set_material_instance_vector_parameter_value(instance, "Color", unreal.LinearColor(*rgb, 1)):
        raise RuntimeError(f"Cannot set color of {name}")
    editing.update_material_instance(instance)
    if not assets.save_loaded_asset(instance):
        raise RuntimeError(f"Cannot save material {name}")
    return instance


def shape(cls, name, position, scale, surface, mesh="Cube", yaw=0):
    actor = spawn(cls, name, position, yaw)
    component = actor.get_component_by_class(unreal.StaticMeshComponent)
    component.set_static_mesh(unreal.load_asset("/Engine/BasicShapes/" + mesh))
    component.set_material(0, surface)
    actor.set_actor_scale3d(unreal.Vector(*scale))


if not level.new_level("/Game/Maps/Cube"):
    raise RuntimeError("Cannot create Cube map")

amber = material("Amber", (1.0, 0.19, 0.025))
slate = material("Slate", (0.055, 0.095, 0.145))
ice = material("Ice", (0.23, 0.68, 0.8))
static = unreal.StaticMeshActor
shape(static, "Ground", (0, 0, -25), (1000, 1000, 0.5), slate)
shape(static, "Accent ring", (0, 0, 3), (3.4, 3.4, 0.06), ice, "Cylinder")
shape(static, "Plinth", (0, 0, 7), (3.3, 3.3, 0.08), slate, "Cylinder")
shape(unreal.load_class(None, "/Script/CubeRuntime.CubeActor"), "Rotating cube",
      (0, 0, 150), (1.5, 1.5, 1.5), amber, yaw=30)
spawn(unreal.PlayerStart, "Start", (-600, 0, 100))
sun = spawn(unreal.DirectionalLight, "Sun", (0, 0, 600), 45, -40)
sun.light_component.set_mobility(unreal.ComponentMobility.MOVABLE)
sun.light_component.set_editor_property("atmosphere_sun_light", True)
spawn(unreal.ExponentialHeightFog, "Horizon", (0, 0, 0))
spawn(unreal.SkyAtmosphere, "Sky", (0, 0, 0))
sky = spawn(unreal.SkyLight, "Fill", (0, 0, 400))
sky.light_component.set_mobility(unreal.ComponentMobility.MOVABLE)
sky.light_component.set_editor_property("real_time_capture", True)
actors.set_selected_level_actors([])
if not level.save_current_level():
    raise RuntimeError("Cannot save Cube map")
unreal.log("CUBE_LEVEL_SAVED")
