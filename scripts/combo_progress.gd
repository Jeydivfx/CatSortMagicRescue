extends RefCounted
## Star progress units only. This never modifies the wallet or leaderboard.
const MAX_UNITS=30
const BASE_UNITS=20
const TIERS={4:2,7:3,10:5}
const CLEAR_PREVIEW_CAP=19
const MoveBudget=preload("res://scripts/move_budget.gd")
var thresholds:Array[int]=[10,20,30]
var streak:=0
var setup_moves:=0
var finished:=false
var bonus_units:=0
var base_units:=0
var initial_pairs:=0
var maximum_pairs:=1
var best_pairs:=0
var claimed:Dictionary={}
var seen_states:Dictionary={}
var high_states:Dictionary={}
func pairs(state:Array)->int:
 var result=0
 for tube in state:
  for i in range(1,tube.size()):
   if tube[i]==tube[i-1]:result+=1
 return result
func state_key(state:Array,canonical:bool=false)->String:
 var rows:Array[String]=[]
 for tube in state:rows.append(str(tube))
 if canonical:rows.sort()
 return "|".join(rows)
func reset(state:Array)->void:
 setup_moves=0
 finished=false
 streak=0;bonus_units=0;base_units=0;claimed.clear();seen_states.clear();high_states.clear()
 initial_pairs=pairs(state);best_pairs=initial_pairs
 var counts:Dictionary={}
 for tube in state:
  for cat in tube:counts[cat]=int(counts.get(cat,0))+1
 maximum_pairs=0
 for value in counts.values():maximum_pairs+=maxi(0,int(value)-ceili(float(value)/4))
 maximum_pairs=maxi(initial_pairs+1,maximum_pairs)
 seen_states[state_key(state)]=true;high_states[state_key(state,true)]=true
func units()->int:
 return mini(MAX_UNITS if finished else CLEAR_PREVIEW_CAP,base_units+bonus_units)
func stars()->int:
 var count=0
 for threshold in thresholds:
  if units()>=threshold:count+=1
 return count
func on_move(before:Array,after:Array,src:int,dst:int)->Dictionary:
 var previous=pairs(before);var current=pairs(after)
 var key=state_key(after);var canonical=state_key(after,true)
 var matching=not before[dst].is_empty() and before[src].back()==before[dst].back()
 var kind="neutral"
 if current<previous or seen_states.has(key):
  kind="bad"
  streak=0
  setup_moves=0
 elif matching and current>best_pairs and not high_states.has(canonical):
  kind="good"
  streak=mini(10,streak+1)
  setup_moves=0
 elif streak>0:
  # Allow one setup move between merges so clearing space can be part of a combo.
  setup_moves+=1
  if setup_moves>1:
   streak=0
   setup_moves=0
 best_pairs=maxi(best_pairs,current)
 base_units=clampi(floori(float(best_pairs-initial_pairs)*BASE_UNITS/maxi(1,maximum_pairs-initial_pairs)),0,BASE_UNITS)
 seen_states[key]=true;high_states[canonical]=true
 var reward=0;var tier=0
 if kind=="good" and TIERS.has(streak) and not claimed.has(streak):
  tier=streak;claimed[tier]=true
  reward=int(TIERS[tier])
  bonus_units+=reward
 return {"kind":kind,"tier":tier,"bonus":reward,"units":units(),"streak":streak}
func undo(state:Array)->void:
 # Earned progress and claimed milestones survive Undo; the chain does not.
 setup_moves=0
 streak=0;seen_states[state_key(state)]=true;high_states[state_key(state,true)]=true
func finish(moves:int, target:int)->void:
 var budget=MoveBudget.limits(target)
 finished=true
 if moves<=budget.x:
  base_units=MAX_UNITS
 elif moves<=budget.y:
  base_units=20
 else:
  base_units=10
