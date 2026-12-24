extends Area2D
class_name ShopStand

const ADAPTATION_IDS: Array[String] = ["blood_clot", "roid_rage", "screw", "cat_o_nine_tails", "growth_hormones"]
const ECONOMY_IDS: Array[String] = ["green_bounty", "patient_zero", "contagious_shot", "steam_sale", "lab_coupon"]
const ATTACK_IDS: Array[String] = ["crickets_body", "spoon_bender", "rubber_cement", "twenty_twenty", "soy_milk", "proptosis", "lord_of_the_pit"]

static var _active_offer_stand: ShopStand

@export_range(0, 2) var category := 0

var player_inside := false
var current_item: ItemData

@onready var offer_panel: PanelContainer = $OfferLayer/OfferPanel
@onready var offer_label: Label = $OfferLayer/OfferPanel/OfferLabel

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	EventBus.shop_restocked.connect(_on_shop_restocked)
	_load_offer()
	offer_panel.visible = false
	_refresh_label()

func _process(_delta: float) -> void:
	if player_inside:
		_refresh_label()
		if Input.is_action_just_pressed("interact"):
			purchase()

func get_allowed_ids() -> Array[String]:
	match category:
		0: return ADAPTATION_IDS
		1: return ECONOMY_IDS
		_: return ATTACK_IDS

func _load_offer() -> void:
	var item_id := Global.ensure_shop_offer(category, get_allowed_ids())
	current_item = load("res://items/data/%s.tres" % item_id) as ItemData if item_id != "" else null

func get_display_price() -> int:
	if category < 0 or category >= Global.shop_prices.size():
		return 0
	var price := Global.get_effective_shop_cost(Global.shop_prices[category])
	if Global.lab_coupon_uses_remaining > 0 and price > 0:
		price -= 1
	return max(0, price)

func purchase() -> bool:
	_load_offer()
	if current_item == null or not is_instance_valid(current_item):
		return false
	var price := get_display_price()
	if Global.drops < price:
		_refresh_label()
		return false
	var player := get_tree().get_first_node_in_group("player") as Player
	if player == null or player.inventory == null:
		return false

	Global.drops -= price
	if Global.lab_coupon_uses_remaining > 0 and Global.get_effective_shop_cost(Global.shop_prices[category]) > 0:
		Global.lab_coupon_uses_remaining -= 1
	var purchased_item := current_item.duplicate(true) as ItemData
	player.inventory.add_passive_item(purchased_item)
	var old_item_id := purchased_item.id
	Global.shop_prices[category] += 1
	var new_item_id := Global.restock_shop_offer(category, get_allowed_ids())
	current_item = load("res://items/data/%s.tres" % new_item_id) as ItemData if new_item_id != "" else null
	_refresh_label()
	EventBus.emit_shop_purchase({
		"shop_node": self,
		"shop_name": name,
		"category": category,
		"cost": price,
		"remaining_drops": Global.drops,
		"item_id": old_item_id,
		"item_name": purchased_item.name,
		"next_item_id": new_item_id
	})
	EventBus.emit_shop_restocked({"shop_node": self, "shop_name": name, "category": category, "item_id": new_item_id})
	return true

func _refresh_label() -> void:
	if offer_label == null:
		return
	var category_name: String = ["Adaptations", "Economy / Infection", "Attack Mutations"][category]
	if current_item == null:
		offer_label.text = "%s\nOferta no disponible" % category_name
		return
	var price := get_display_price()
	var instruction := "[E] Comprar"
	if Global.drops < get_display_price():
		instruction = "Saldo insuficiente: %d / %d monedas" % [Global.drops, price]
	offer_label.text = "%s\n%s\n%s\nPrecio: %d monedas\n%s" % [category_name, current_item.name, current_item.description, price, instruction]

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	player_inside = true
	_show_offer_panel()
	_refresh_label()
	EventBus.emit_shop_opened({"shop_node": self, "shop_name": name, "category": category, "item_id": current_item.id if current_item else "", "cost": get_display_price()})

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_inside = false
		_hide_offer_panel()

func _on_shop_restocked(payload: Dictionary) -> void:
	if not bool(payload.get("floor_reset", false)) and int(payload.get("category", -1)) != category:
		return
	_load_offer()
	_refresh_label()

func _show_offer_panel() -> void:
	if is_instance_valid(_active_offer_stand) and _active_offer_stand != self:
		_active_offer_stand.player_inside = false
		_active_offer_stand.offer_panel.visible = false
	_active_offer_stand = self
	offer_panel.visible = true

func _hide_offer_panel() -> void:
	offer_panel.visible = false
	if _active_offer_stand == self:
		_active_offer_stand = null
