extends RefCounted
class_name InventorySystem
const SLOT_LIMIT := 24
const ITEMS := {
 "wood":{"name":"Доски","max_stack":50},"scrap":{"name":"Металлолом","max_stack":40},
 "cloth":{"name":"Ткань","max_stack":30},"canned_food":{"name":"Консервы","max_stack":20},
 "water":{"name":"Бутылка воды","max_stack":20},"ammo":{"name":"Патроны","max_stack":60},
 "bandage":{"name":"Бинт","max_stack":10},"seed":{"name":"Семена","max_stack":20},
 "medkit":{"name":"Аптечка","max_stack":5}
}
var slot_limit:int
var slots:Array[Dictionary]=[]
func _init(max_slots:int=SLOT_LIMIT)->void:
 slot_limit=clampi(max_slots,1,100)
 slots.resize(slot_limit)
 for i in range(slot_limit): slots[i]={}
func add_item(item_id:String,amount:int=1)->int:
 if not ITEMS.has(item_id) or amount<=0: return amount
 var remaining:=amount
 var cap:int=ITEMS[item_id]["max_stack"]
 for slot in slots:
  if not slot.is_empty() and slot.get("id","")==item_id:
   var moved:int=mini(cap-int(slot.get("amount",0)),remaining)
   slot["amount"]=int(slot["amount"])+moved
   remaining-=moved
   if remaining==0: return 0
 for i in range(slots.size()):
  if slots[i].is_empty():
   var moved:int=mini(cap,remaining)
   slots[i]={"id":item_id,"amount":moved}
   remaining-=moved
   if remaining==0: return 0
 return remaining
func count_item(item_id:String)->int:
 var total:=0
 for slot in slots:
  if not slot.is_empty() and slot.get("id","")==item_id: total+=int(slot.get("amount",0))
 return total
func remove_item(item_id:String,amount:int=1)->bool:
 if amount<=0 or count_item(item_id)<amount: return false
 var remaining:=amount
 for i in range(slots.size()):
  if slots[i].is_empty() or slots[i].get("id","")!=item_id: continue
  var taken:int=mini(int(slots[i]["amount"]),remaining)
  slots[i]["amount"]=int(slots[i]["amount"])-taken
  remaining-=taken
  if int(slots[i]["amount"])<=0: slots[i]={}
  if remaining==0: return true
 return true
func clear()->void:
 for i in range(slots.size()): slots[i]={}
func to_save_data()->Array[Dictionary]:
 return slots.duplicate(true)
func from_save_data(data:Variant)->void:
 clear()
 if typeof(data)!=TYPE_ARRAY: return
 for raw in data:
  if typeof(raw)!=TYPE_DICTIONARY: continue
  var item_id:=str(raw.get("id",""))
  var amount_value:Variant=raw.get("amount",0)
  if not ITEMS.has(item_id) or (typeof(amount_value)!=TYPE_INT and typeof(amount_value)!=TYPE_FLOAT): continue
  var amount:=clampi(int(amount_value),0,int(ITEMS[item_id]["max_stack"]))
  if amount>0: add_item(item_id,amount)
func describe()->String:
 var lines:PackedStringArray=[]
 for i in range(slots.size()):
  var slot:=slots[i]
  if slot.is_empty(): continue
  var item_id:=str(slot.get("id",""))
  lines.append("%02d. %s × %d" % [i+1,str(ITEMS[item_id]["name"]),int(slot["amount"])])
 return "\n".join(lines) if not lines.is_empty() else "Пусто"
