extends CharacterBody2D

@onready var fog = %Fog
@onready var artifact_menu = %Artifact_Menu
@onready var encounter_timer = %Encounter_Timer

const FOG_CLEARING_ACCELERATION = 220
const RETRACING_ACCELERATION = 950
const FOG_CLEARING_SPEED = 90
const RETRACING_SPEED = 350
const JUMP_VELOCITY = -400.0

var direction : Vector2
var acceleration = FOG_CLEARING_ACCELERATION
var speed = FOG_CLEARING_SPEED
var fog_texture

var encounter_roll_period = 1
var encounter_chance = 50
var retracing_encounter_chance_modifier = 0.7
var unsuccessful_encounter_rolls = 0


func _ready():
	fog_texture = fog.fog_texture.get_image()
	encounter_timer.wait_time = encounter_roll_period
	encounter_timer.start()

func _physics_process(delta: float) -> void:
	fog_texture = fog.fog_texture.get_image()
	if fog_texture.get_pixel(self.position.x / 4, self.position.y / 4).a < 0.05:
		acceleration = RETRACING_ACCELERATION
		speed = RETRACING_SPEED
	else:
		if self.velocity.length() <= ((FOG_CLEARING_SPEED + RETRACING_SPEED) / 2):
			if fog.Caution == false:
				acceleration = FOG_CLEARING_ACCELERATION
			else:
				acceleration = FOG_CLEARING_ACCELERATION * 1.5
		speed = FOG_CLEARING_SPEED
	
	direction = Vector2(
		Input.get_action_strength("Right") - Input.get_action_strength("Left"),
		Input.get_action_strength("Down") - Input.get_action_strength("Up")).normalized()
	if direction:
		encounter_timer.paused = false
		velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
		velocity.y = move_toward(velocity.y, direction.y * speed, acceleration * delta)
	else:
		encounter_timer.paused = true
		velocity.x = move_toward(velocity.x, 0, acceleration * delta)
		velocity.y = move_toward(velocity.y, 0, acceleration * delta)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Artifacts"):
		if artifact_menu.visible == false:
			artifact_menu.Open()
		else:
			artifact_menu.Close()
	move_and_slide()

func _on_encounter_timer_timeout():
	if unsuccessful_encounter_rolls % 2 == 0 and encounter_chance <= 10:
		encounter_chance += 1
	
	var temp_encounter_chance = encounter_chance
	if speed == RETRACING_SPEED:
		temp_encounter_chance *= retracing_encounter_chance_modifier
	
	if randi_range(0, temp_encounter_chance) == 0:
		unsuccessful_encounter_rolls = 0
		get_tree().change_scene_to_file("res://Areas/Combat/combat.tscn")
	else:
		unsuccessful_encounter_rolls += 1
