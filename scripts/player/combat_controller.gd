extends Node2D

const Strike = preload("res://scripts/combat/combat_data.gd")
signal attack_started(stage: int)
signal attack_finished
@export var strikes: Array[Strike]
@export_range(0,1) var move_scale := 0.65
@export var buffer_seconds := 0.15
@export var combo_open := 0.18
@export var combo_close := 0.34
@onready var player: CharacterBody2D = get_parent()
@onready var figure: Node2D = $"../Figure"
var stage := 0
var elapsed := 0.0
var facing := 1.0
var queued := false
var pressed := false
var buffered_until := -1.0

func _ready() -> void:
	$AttackHitbox.hit_connected.connect(_connect_hit)
	attack_started.connect(func(index): Soundscape.play("swing%d" % index))

func _connect_hit(_target: Area2D) -> void:
	if _target.get_parent().is_in_group("guardian"):
		Haptics.pulse("victory" if _target.health==0 else "guardian")
	else:
		Haptics.pulse(["light","reverse","finish"][stage-1])
	Soundscape.play("finish" if stage==3 else "impact")
	Soundscape.play("straw",0.43)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack") and player.is_on_floor():
		pressed = true

func _begin(index: int, axis: float) -> void:
	stage = index
	elapsed = 0
	queued = false
	buffered_until = -1
	facing = signf(axis) if axis else signf(figure.transform.x.x)
	figure.face(facing)
	attack_started.emit(stage)

func cancel() -> void:
	$AttackHitbox.close()
	stage = 0
	elapsed = 0
	queued = false
	pressed = false
	buffered_until = -1
	figure.end_strike()
	attack_finished.emit()

func advance(delta: float, axis: float) -> void:
	var tap := pressed
	pressed = false
	if not player.is_on_floor():
		return
	if stage:
		elapsed += delta
		if elapsed + 0.00001 >= strikes[stage-1].duration():
			if queued:
				_begin(stage+1,axis)
				tap = false
			else:
				cancel()
	if not stage:
		if not tap:
			return
		_begin(1,axis)
	elif stage < strikes.size():
		if tap and elapsed <= combo_close:
			buffered_until = elapsed + buffer_seconds
		if elapsed >= combo_open and elapsed <= combo_close and elapsed <= buffered_until:
			queued = true
	var data := strikes[stage-1]
	figure.strike(stage,elapsed,data)
	if elapsed + 0.00001 >= data.startup and elapsed + 0.00001 < data.startup+data.active:
		$AttackHitbox.sweep(data,facing,player)
	else:
		$AttackHitbox.close()
