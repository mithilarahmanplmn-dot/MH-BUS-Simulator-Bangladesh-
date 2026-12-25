extends Node3D

var bus: CharacterBody3D
var camera: Camera3D
var speed_label: Label
var rpm_label: Label
var gear_label: Label
var ui_root: Control
var control_buttons: Dictionary = {}

var speed := 0.0
var rpm := 800.0
var throttle := 0.0
var braking := 0.0
var steering := 0.0
var reverse_mode := false
var cockpit_mode := false

const MAX_SPEED := 55.0
const MAX_REVERSE := 12.0
const ACCELERATION := 8.0
const BRAKE_POWER := 18.0
const FRICTION := 2.0

func _ready() -> void:
    create_world()
    create_bus()
    create_camera()
    create_ui()

func make_material(color: Color) -> StandardMaterial3D:
var material := StandardMaterial3D.new()
material.albedo_color = color
return material

func create_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
var item := MeshInstance3D.new()
var mesh := BoxMesh.new()
mesh.size = size
item.mesh = mesh
item.position = pos
item.material_override = make_material(color)
parent.add_child(item)
return item

func create_world() -> void:
var environment := WorldEnvironment.new()
var env := Environment.new()
env.background_mode = Environment.BG_SKY
var sky := Sky.new()
var sky_material := ProceduralSkyMaterial.new()
sky_material.sky_top_color = Color(0.22, 0.48, 0.85)
sky_material.sky_horizon_color = Color(0.72, 0.83, 0.92)
sky_material.ground_bottom_color = Color(0.15, 0.18, 0.12)
sky_material.ground_horizon_color = Color(0.65, 0.70, 0.60)
sky.sky_material = sky_material
env.sky = sky
env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
env.ambient_light_color = Color(0.65, 0.70, 0.80)
env.ambient_light_energy = 0.7
environment.environment = env
add_child(environment)

var sun := DirectionalLight3D.new()
sun.rotation_degrees = Vector3(-48, -30, 0)
sun.light_energy = 1.25
add_child(sun)

# Green ground
var ground := StaticBody3D.new()
ground.position.y = -0.3
add_child(ground)

var ground_mesh := BoxMesh.new()
ground_mesh.size = Vector3(600, 0.5, 600)
var ground_visual := MeshInstance3D.new()
ground_visual.mesh = ground_mesh
ground_visual.material_override = make_material(Color(0.22, 0.43, 0.18))
ground.add_child(ground_visual)

var ground_collision := CollisionShape3D.new()
var ground_shape := BoxShape3D.new()
ground_shape.size = Vector3(600, 0.5, 600)
ground_collision.shape = ground_shape
ground.add_child(ground_collision)

# Main road with collision
var road := StaticBody3D.new()
add_child(road)

var road_mesh := BoxMesh.new()
road_mesh.size = Vector3(14, 0.3, 600)

var road_visual := MeshInstance3D.new()
road_visual.mesh = road_mesh
road_visual.material_override = make_material(Color(0.12, 0.13, 0.14))
road.add_child(road_visual)

var road_collision := CollisionShape3D.new()
var road_shape := BoxShape3D.new()
road_shape.size = Vector3(14, 0.3, 600)
road_collision.shape = road_shape
road.add_child(road_collision)

# Road edge lines
for x in [-6.4, 6.4]:
    create_box(self, Vector3(0.16, 0.025, 600), Vector3(x, 0.17, 0), Color(0.95, 0.92, 0.75))

    # Dashed center line
    for z in range(-290, 300, 12):
        create_box(self, Vector3(0.18, 0.03, 5), Vector3(0, 0.18, z), Color(1.0, 0.88, 0.45))

        # Roadside trees
        for z in range(-280, 300, 18):
            create_tree(Vector3(-11, 0, z))
            create_tree(Vector3(11, 0, z + 7))

            # Roadside buildings
            for z in range(-250, 280, 65):
                create_building(Vector3(-20, 0, z), Color(0.78, 0.67, 0.48))
                create_building(Vector3(20, 0, z + 20), Color(0.70, 0.75, 0.80))

func create_tree(pos: Vector3) -> void:
var tree := Node3D.new()
tree.position = pos
add_child(tree)

var trunk := MeshInstance3D.new()
var trunk_mesh := CylinderMesh.new()
trunk_mesh.top_radius = 0.22
trunk_mesh.bottom_radius = 0.38
trunk_mesh.height = 3.0
trunk.mesh = trunk_mesh
trunk.position.y = 1.5
trunk.material_override = make_material(Color(0.32, 0.18, 0.09))
tree.add_child(trunk)

var leaves := MeshInstance3D.new()
var leaves_mesh := SphereMesh.new()
leaves_mesh.radius = 1.6
leaves_mesh.height = 3.2
leaves.mesh = leaves_mesh
leaves.position.y = 3.8
leaves.material_override = make_material(Color(0.08, 0.34, 0.12))
tree.add_child(leaves)

func create_building(pos: Vector3, color: Color) -> void:
var building := Node3D.new()
building.position = pos
add_child(building)

create_box(building, Vector3(7, 6, 8), Vector3(0, 3, 0), color)
create_box(building, Vector3(7.2, 0.3, 8.2), Vector3(0, 6.15, 0), Color(0.35, 0.25, 0.18))

for x in [-2.0, 0.0, 2.0]:
    for y in [2.0, 4.0]:
        create_box(building, Vector3(0.9, 0.9, 0.08), Vector3(x, y, -4.05), Color(0.12, 0.25, 0.35))

func create_bus() -> void:
    bus = CharacterBody3D.new()
    bus.position = Vector3(0, 0.2, 0)
    bus.floor_snap_length = 0.3
    add_child(bus)

    # Main body
    create_box(bus, Vector3(2.8, 3.3, 8.5), Vector3(0, 2.0, 0), Color(0.85, 0.07, 0.035))

    # Roof
    create_box(bus, Vector3(2.85, 0.18, 8.6), Vector3(0, 3.72, 0), Color(0.92, 0.92, 0.86))

    # Front windshield
    create_box(bus, Vector3(2.35, 1.05, 0.08), Vector3(0, 2.95, -4.3), Color(0.08, 0.22, 0.32))

    # Rear glass
    create_box(bus, Vector3(2.3, 0.9, 0.08), Vector3(0, 2.9, 4.3), Color(0.08, 0.20, 0.30))

    # Side windows
    for side in [-1.0, 1.0]:
        for z in [-2.8, -1.4, 0.0, 1.4, 2.8]:
            create_box(bus, Vector3(0.06, 0.85, 1.05), Vector3(side * 1.42, 2.85, z), Color(0.08, 0.24, 0.34))

            # Front bumper
            create_box(bus, Vector3(2.9, 0.35, 0.35), Vector3(0, 0.65, -4.4), Color(0.16, 0.16, 0.17))

            # Headlights
            for x in [-0.95, 0.95]:
                create_box(bus, Vector3(0.48, 0.32, 0.12), Vector3(x, 1.05, -4.47), Color(1.0, 0.91, 0.65))

                # Wheels
                for x in [-1.5, 1.5]:
                    for z in [-2.8, 2.8]:
var wheel := MeshInstance3D.new()
var wheel_mesh := CylinderMesh.new()
wheel_mesh.top_radius = 0.58
wheel_mesh.bottom_radius = 0.58
wheel_mesh.height = 0.38
wheel.mesh = wheel_mesh
wheel.rotation_degrees.z = 90
wheel.position = Vector3(x, 0.65, z)
wheel.material_override = make_material(Color(0.025, 0.025, 0.025))
bus.add_child(wheel)

# Collision
var collision := CollisionShape3D.new()
var shape := BoxShape3D.new()
shape.size = Vector3(2.8, 3.4, 8.5)
collision.shape = shape
collision.position.y = 1.85
bus.add_child(collision)

func create_camera() -> void:
    camera = Camera3D.new()
    camera.current = true
    camera.fov = 75
    add_child(camera)
    camera.global_position = Vector3(0, 8, 15)
    camera.look_at(bus.global_position + Vector3(0, 1.5, 0))

func create_ui() -> void:
var layer := CanvasLayer.new()
add_child(layer)

ui_root = Control.new()
ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
layer.add_child(ui_root)

speed_label = Label.new()
speed_label.add_theme_font_size_override("font_size", 25)
speed_label.add_theme_color_override("font_color", Color.WHITE)
ui_root.add_child(speed_label)

rpm_label = Label.new()
rpm_label.add_theme_font_size_override("font_size", 19)
rpm_label.add_theme_color_override("font_color", Color.WHITE)
ui_root.add_child(rpm_label)

gear_label = Label.new()
gear_label.add_theme_font_size_override("font_size", 19)
gear_label.add_theme_color_override("font_color", Color.WHITE)
ui_root.add_child(gear_label)

add_control("LEFT", "left")
add_control("RIGHT", "right")
add_control("ACCEL", "accelerate")
add_control("BRAKE", "brake")
add_control("REVERSE", "reverse")

var cam_button := Button.new()
cam_button.text = "CAMERA"
cam_button.custom_minimum_size = Vector2(110, 48)
ui_root.add_child(cam_button)
cam_button.pressed.connect(_toggle_camera)
control_buttons["camera"] = cam_button

_layout_controls()
get_viewport().size_changed.connect(_layout_controls)

func add_control(title_text: String, action: String) -> void:
var button := Button.new()
button.text = title_text
button.custom_minimum_size = Vector2(110, 62)
button.add_theme_font_size_override("font_size", 17)
ui_root.add_child(button)

button.button_down.connect(_set_action.bind(action, true))
button.button_up.connect(_set_action.bind(action, false))
control_buttons[action] = button

func _layout_controls() -> void:
    if ui_root == null:
        return

var screen := get_viewport().get_visible_rect().size

speed_label.position = Vector2(20, 18)
rpm_label.position = Vector2(20, 55)
gear_label.position = Vector2(20, 85)

control_buttons["left"].position = Vector2(20, screen.y - 145)
control_buttons["right"].position = Vector2(140, screen.y - 145)

control_buttons["accelerate"].position = Vector2(screen.x - 130, screen.y - 215)
control_buttons["brake"].position = Vector2(screen.x - 130, screen.y - 145)
control_buttons["reverse"].position = Vector2(screen.x - 130, screen.y - 75)
control_buttons["camera"].position = Vector2(screen.x - 130, 20)

func _set_action(action: String, pressed: bool) -> void:
    match action:
        "accelerate":
            throttle = 1.0 if pressed else 0.0
            "brake":
                braking = 1.0 if pressed else 0.0
                "left":
                    steering = -1.0 if pressed else 0.0
                    "right":
                        steering = 1.0 if pressed else 0.0
                        "reverse":
                            reverse_mode = pressed

func _toggle_camera() -> void:
    cockpit_mode = not cockpit_mode

func _physics_process(delta: float) -> void:
    if bus == null:
        return

var keyboard_throttle := Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
var keyboard_brake := Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
var keyboard_left := Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)
var keyboard_right := Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)

var current_throttle := maxf(throttle, 1.0 if keyboard_throttle else 0.0)
var current_brake := maxf(braking, 1.0 if keyboard_brake else 0.0)

var current_steering := steering
if keyboard_left:
    current_steering = -1.0
    elif keyboard_right:
        current_steering = 1.0

var reversing := reverse_mode or Input.is_key_pressed(KEY_R)
var direction := -1.0 if reversing else 1.0

if current_brake > 0.0:
    speed = move_toward(speed, 0.0, BRAKE_POWER * current_brake * delta)
    elif current_throttle > 0.0:
        speed += current_throttle * ACCELERATION * direction * delta
    else:
        speed = move_toward(speed, 0.0, FRICTION * delta)

        speed = clampf(speed, -MAX_REVERSE, MAX_SPEED)

        if absf(speed) > 0.5:
var steering_factor := clampf(absf(speed) / 12.0, 0.0, 1.0)
var turn_direction := 1.0 if speed >= 0.0 else -1.0
bus.rotation.y -= current_steering * delta * steering_factor * turn_direction * 0.65

var forward := -bus.global_transform.basis.z
bus.velocity.x = forward.x * speed
bus.velocity.z = forward.z * speed
bus.velocity.y = -0.5
bus.move_and_slide()

rpm = clampf(800.0 + absf(speed) * 75.0, 800.0, 5000.0)

var kmh := int(absf(speed) * 3.6)
speed_label.text = "MH BUS  |  %d KM/H" % kmh
rpm_label.text = "ENGINE RPM: %d" % int(rpm)

var gear := "R" if reversing else ("N" if kmh == 0 else str(clampi(int(absf(speed) / 5.5) + 1, 1, 10)))
gear_label.text = "GEAR: " + gear

update_camera(delta)

func update_camera(delta: float) -> void:
var target_position: Vector3

if cockpit_mode:
    target_position = bus.global_transform * Vector3(0, 2.85, -2.4)
    else:
        target_position = bus.global_position + Vector3(0, 7, 15).rotated(Vector3.UP, bus.rotation.y)

var smooth := clampf(delta * 4.0, 0.0, 1.0)
camera.global_position = camera.global_position.lerp(target_position, smooth)

if cockpit_mode:
    camera.look_at(bus.global_position + Vector3(0, 2.5, -12).rotated(Vector3.UP, bus.rotation.y))
    else:
        camera.look_at(bus.global_position + Vector3(0, 1.8, -2).rotated(Vector3.UP, bus.rotation.y))
