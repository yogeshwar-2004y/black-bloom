extends RefCounted

signal finished(milestone: int)
var pages := []
var index := 0
var option := 0
var held := false
var milestone := -1

func begin(lines: Array,goal: int) -> void:
	pages = lines
	milestone = goal
	index = 0
	option = 0
	held = false

func input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		pages = []
		finished.emit(-1)
	elif event.is_action("menu_up") or event.is_action("menu_down"):
		var down := Input.is_action_pressed("menu_up") or Input.is_action_pressed("menu_down")
		if down and not held and pages[index].size()>2:
			option = 1-option
		held = down
	elif event.is_action_pressed("ui_previous_dialogue"):
		index = maxi(0,index-1)
		if pages[index].size()>2:
			pages.remove_at(index+1)
	elif event.is_action_pressed("ui_next_dialogue") or event.is_action_pressed("interact"):
		if pages[index].size()>2:
			pages.insert(index+1,["Arulvendan",pages[index][2][option]])
		index += 1
		if index>=pages.size():
			pages = []
			finished.emit(milestone)
