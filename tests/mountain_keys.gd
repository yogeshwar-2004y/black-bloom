extends "res://tests/mountain.gd"

func button(code:JoyButton,down:bool) -> void:
	var k: Key = {JOY_BUTTON_X:KEY_J,JOY_BUTTON_Y:KEY_E,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_B:KEY_SHIFT}.get(code,KEY_ENTER if paused or current_scene.name=="Title" else KEY_SPACE)
	key(k,down)
	if not down and code==JOY_BUTTON_A:
		key(KEY_ENTER,false)
		key(KEY_SPACE,false)

func stick(_axis:JoyAxis,value:float) -> void:
	key(KEY_D,value>0)
	key(KEY_A,value<0)
