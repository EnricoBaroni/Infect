class_name StatusPayload extends RefCounted

var status_id := ""
var duration := 0.0
var magnitude := 0.0
var tick_interval := 0.0
var max_stacks := 1
var stack_rule := "refresh"
var visual_tint := Color.WHITE
var proc_chance := 1.0
var proc_luck_to_full := 0.0
var proc_max_chance := 1.0

func copy() -> StatusPayload:
	var cloned := StatusPayload.new()
	cloned.status_id = status_id
	cloned.duration = duration
	cloned.magnitude = magnitude
	cloned.tick_interval = tick_interval
	cloned.max_stacks = max_stacks
	cloned.stack_rule = stack_rule
	cloned.visual_tint = visual_tint
	cloned.proc_chance = proc_chance
	cloned.proc_luck_to_full = proc_luck_to_full
	cloned.proc_max_chance = proc_max_chance
	return cloned
