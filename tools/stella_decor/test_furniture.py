#!/usr/bin/env python3
"""Lua 5.1 regression using installed 2026 DST components/actions, mocked C++.
Run python -I tools/stella_decor/prefab_pipeline.py --check --selftest.
This is NOT a running-game or C++ physics/replication test.
"""
from __future__ import annotations
import re
import zipfile
from pathlib import Path
from collections import Counter

MOCK = r'''
DEGREES=math.pi/180;FRAMES=1/30;EQUIPSLOTS={HEAD="head",HANDS="hands"}
TUNING={SLEEP_TICK_PERIOD=1,SLEEP_HUNGER_PER_TICK=-1,SLEEP_HEALTH_PER_TICK=2,
 SLEEP_SANITY_PER_TICK=3,STACK_SIZE_SMALLITEM=40,STACK_SIZE_MEDITEM=20,CALORIES_MED=25,GOODSLEEP_SANITY=1}
MAXUINT=4294967295
function table.getkeys(t)local a={} for k in pairs(t)do a[#a+1]=k end return a end
TheWorld={ismastersim=true,components={},state={isday=false,phase="night"},walls={}}
TheWorld.Pathfinder={AddWall=function(_,x,y,z)TheWorld.walls[x..":"..z]=true end,
 RemoveWall=function(_,x,y,z)TheWorld.walls[x..":"..z]=nil end}
function TheWorld:HasTag()return false end
function TheWorld:PushEvent()end
function Vector3(x,y,z)return {x=x,y=y,z=z,Get=function(p)return p.x,p.y,p.z end}end
function GetTableSize(t)local n=0;for _ in pairs(t)do n=n+1 end;return n end
function CanEntitySeeTarget()return true end
function CanOpenCharacterSpecificContainer()return true end
function GetGameModeProperty()return false end
CONTAINER_AUTOCLOSE_DISTANCE=3;BRANCH="release";POPULATING=false
SKIN_SOUND_FX={}
local containers={params={},MAXITEMSLOTS=0}
function containers.widgetsetup(container,prefab)
 local p=assert(containers.params[prefab],"unregistered custom widget "..prefab)
 container.widget=p.widget;container.numslots=#p.widget.slotpos
 container.acceptsstacks=p.acceptsstacks;container.type=p.type
 container.itemtestfn=p.itemtestfn;container.openlimit=p.openlimit
end
package.preload.containers=function()return containers end
package.preload.prefabutil=function()return true end
ACTIONS={};for _,n in ipairs({"HAMMER","CASTSPELL","SITON","SLEEPIN","STORE","RUMMAGE","ACTIVATE","DROP"})do
 ACTIONS[n]={fn=function()return true end}
end
Assets={};PrefabFiles={};AllRecipes={};registered_atlases={}
STRINGS={UI={CRAFTING_FILTERS={}},NAMES={},RECIPE_DESC={},CHARACTERS={GENERIC={DESCRIBE={}}}}
TECH={NONE={}};CRAFTING_FILTER_DEFS={{name="TOOLS"},{name="STELLA"},{name="LIGHT"}}
CRAFTING_FILTERS={STELLA=CRAFTING_FILTER_DEFS[2]}
function AddRecipeFilter(def,index)def.recipes={};table.insert(CRAFTING_FILTER_DEFS,index,def);CRAFTING_FILTERS[def.name]=def end
function RegisterInventoryItemAtlas(a,i)registered_atlases[i]=a end
function Ingredient(m,n)return {type=m,amount=n}end
function AddRecipe2(n,ingredients,tech,config,filters)
 AllRecipes[n]={ingredients=ingredients,tech=tech,config=config,filters=filters}
 table.insert(CRAFTING_FILTERS[filters[1]].recipes,n)
end
function Asset(kind,path)return {type=kind,file=path}end
function Prefab(name,fn,assets,prefabs)return {name=name,fn=function()local i=fn();i.prefab=name;return i end,assets=assets,prefabs=prefabs}end
function MakePlacer(name,bank,build,anim)return {name=name,bank=bank,build=build,anim=anim}end
function net_bool(guid,name,event)local v=false;return {value=function()return v end,set=function(_,n)v=n end}end
function net_entity(guid,name)local v;return {value=function()return v end,set=function(_,n)v=n end}end
function net_tinybyte()return net_bool()end
function MakeObstaclePhysics(inst,r)inst.radius=r;inst.hasphysics=true end
function SpawnPrefab(name)
 if name=="berries"or name=="twigs"then return NewItem(name)end
 return {Transform={SetPosition=function()end},SetMaterial=function()end}
end
local guid=0
function CreateEntity()
 guid=guid+1
 local inst={GUID=guid,components={},replica={},tags={},tasks={},listeners={},removed=false,persists=true,rotation=0}
 local pos={x=10,y=0,z=10}
 inst.Transform={SetPosition=function(_,x,y,z)pos.x,pos.y,pos.z=x,y,z end,
  GetWorldPosition=function()return pos.x,pos.y,pos.z end,SetRotation=function(_,r)inst.rotation=r end,
  GetRotation=function()return inst.rotation end,SetNoFaced=function()end,SetFourFaced=function()end}
 inst.Physics={SetActive=function(_,a)inst.physicsactive=a end,SetDontRemoveOnSleep=function()end,
  Teleport=inst.Transform.SetPosition,Stop=function()end,SetMotorVel=function()end}
 inst.AnimState={SetBank=function(_,b)inst.bank=b end,SetBuild=function(_,b)inst.build=b end,
  PlayAnimation=function(_,a)inst.animation=a end,PushAnimation=function(_,a)inst.queuedanim=a end,
  SetFinalOffset=function(_,o)inst.finaloffset=o end,SetSkinBuild=function()end,GetSkinBuild=function()end,
  SetBankAndPlayAnimation=function(_,b,a)inst.bank=b;inst.animation=a end,GetCurrentAnimationNumFrames=function()return 12 end,
  AnimDone=function()return true end,Hide=function()end,Show=function()end,IsCurrentAnimation=function()return false end}
 inst.SoundEmitter={PlaySound=function()end,KillSound=function()end}
 inst.Light={SetRadius=function(_,r)inst.lightradius=r end,SetFalloff=function()end,SetIntensity=function()end,
  SetColour=function()end,Enable=function(_,e)inst.lightenabled=e end}
 inst.entity={AddTransform=function()end,AddAnimState=function()end,AddSoundEmitter=function()end,
  AddNetwork=function()end,AddLight=function()end,SetPristine=function()inst.pristine=true end,
  SetParent=function(_,p)inst.parent=p end,GetParent=function()return inst.parent end}
 inst.Network={SetClassifiedTarget=function(_,target)inst.classifiedtarget=target end}
 function inst:ForceOutOfLimbo(v)self.forceout=v end
 inst.entity.AddFollower=function()
  inst.Follower={FollowSymbol=function(_,owner,symbol,x,y,z)inst.follow={owner=owner,symbol=symbol,x=x,y=y}end,
   StopFollowing=function()inst.follow=nil end}
 end
 inst.DynamicShadow={Enable=function(_,v)inst.shadow=v end}
 function inst:AddTag(t)self.tags[t]=true end
 function inst:AddOrRemoveTag(t,value)if value then self:AddTag(t)else self:RemoveTag(t)end end
 function inst:RemoveTag(t)self.tags[t]=nil end
 function inst:HasTag(t)return self.tags[t]or false end
 function inst:GetPosition()return Vector3(pos.x,pos.y,pos.z)end
 function inst:GetPhysicsRadius(default)return self.radius or default end
 function inst:SetPhysicsRadiusOverride(r)self.radius=r end
 function inst:SetDeploySmartRadius(r)self.deployradius=r end
 function inst:GetCurrentPlatform()return self.platform end
 function inst:IsValid()return not self.removed end
 function inst:IsNear()return true end
 function inst:IsInLimbo()return self.inlimbo or false end
 function inst:ListenForEvent(e,fn,source)
  source=source or self;source.listeners[e]=source.listeners[e]or{}
  table.insert(source.listeners[e],{receiver=self,fn=fn})
 end
 function inst:RemoveEventCallback(e,fn,source)
  source=source or self;local l=source.listeners[e]or{}
  for i=#l,1,-1 do if l[i].receiver==self and l[i].fn==fn then table.remove(l,i)end end
 end
 function inst:PushEvent(e,data)
  local ls={};for _,l in ipairs(self.listeners[e]or{})do table.insert(ls,l)end
  for _,l in ipairs(ls)do l.fn(self,data)end
 end
 inst.PushEventImmediate=inst.PushEvent
 function inst:DoTaskInTime(delay,fn)local t={fn=fn,cancelled=false,Cancel=function(t)t.cancelled=true end};table.insert(self.tasks,t);return t end
 function inst:DoPeriodicTask(delay,fn,initial)local t=self:DoTaskInTime(delay,fn);t.periodic=true;return t end
 function inst:FlushTasks()
  local tasks=self.tasks;self.tasks={}
  for _,t in ipairs(tasks)do if not t.cancelled then t.fn(self);if t.periodic then table.insert(self.tasks,t)end end end
 end
 function inst:Remove()if self.removed then return end;self:PushEvent("onremove");self.removed=true end
 function inst:RemoveFromScene()self.inlimbo=true;self.visible=false;self.physicsactive=false end
 function inst:ReturnToScene()self.inlimbo=false;self.visible=true;self.physicsactive=true end
 function inst:AddChild(child)child.parent=self end
 function inst:RemoveChild(child)child.parent=nil end
 function inst:StartUpdatingComponent()end
 function inst:StopUpdatingComponent()end
 function inst:WatchWorldState()end
 function inst:StopWatchingWorldState()end
 function inst:GetBufferedAction()return self.bufferedaction end
 function inst:ClearBufferedAction()self.bufferedaction=nil end
 function inst:AddComponent(name)
  if name=="container" then
   self.replica.container=setmetatable({WidgetSetup=function()end},{__index=function()return function()end end})
  end
  if name=="sittable"or name=="sleepingbag"or name=="sleepingbaguser"or name=="container"or name=="activatable"or name=="savedrotation"then
   self.components[name]=require("components/"..name)(self)
  else
   local c={};self.components[name]=c
   if name=="lootdropper"then c.SetLoot=function(_,l)c.loot=l end;c.DropLoot=function()self.droppedloot=c.loot;self.lootevents=(self.lootevents or 0)+1 end
   elseif name=="workable"then
    c.SetWorkAction=function(_,a)c.action=a end;c.SetWorkLeft=function(_,n)c.workleft=n end
    c.SetOnFinishCallback=function(_,fn)c.onfinish=fn end;c.SetOnWorkCallback=function(_,fn)c.onwork=fn end
   elseif name=="activatable"then c.inactive=true end
  end
  return self.components[name]
 end
 function inst:RemoveComponent(name)
  local c=self.components[name]
  if c and c.OnRemoveFromEntity then c:OnRemoveFromEntity()end
  self.components[name]=nil
 end
 return inst
end
function NewPlayer()
 local p=CreateEntity();p.pristine=true;p:AddTag("player");p.userid="tester"
 p.components.locomotor={Stop=function()end,StopMoving=function()end,WantsToMoveForward=function()return false end}
 p.components.inventory={opencontainers={},GetEquippedItem=function()end,IsHeavyLifting=function()return false end,
  IsOpenedBy=function()return true end,GiveItem=function(_,item)item.components.inventoryitem:OnPutInInventory(p);return true end,
  GiveActiveItem=function(_,item)item.components.inventoryitem:OnPutInInventory(p);return true end}
 p.components.hunger={current=100,DoDelta=function(self,n)self.current=self.current+n end,IsStarving=function(self)return self.current<=0 end}
 p.components.health={current=50,DoDelta=function(self,n)self.current=self.current+n end}
 p.components.sanity={current=50,DoDelta=function(self,n)self.current=self.current+n end,GetPercentWithPenalty=function()return .5 end}
 p.sg={currentstate={name="start_sitting"},statemem={},HasStateTag=function(self,t)return self.currentstate.name==t or t=="sleeping"end,
  GoToState=function(self,s)self.currentstate={name=s};self.statemem={} end}
 p:AddComponent("sleepingbaguser")
 return p
end
function NewItem(name)
 local i=CreateEntity();i.prefab=name;i.pristine=true
 i.replica.inventoryitem={inst=i,SetPickupPos=function()end}
 setmetatable(i.replica.inventoryitem,{__index=NativeItemReplica})
 i.replica.stackable={StackSize=function()return i.components.stackable.stacksize end,
  SetStackSize=function()end,SetMaxSize=function()end,SetIgnoreMaxSize=function()end}
 i.components.stackable=require("components/stackable")(i)
 i.components.stackable.maxsize=TUNING.STACK_SIZE_SMALLITEM
 local c={inst=i,canbepickedup=true,cangoincontainer=true};i.components.inventoryitem=c
 function c:SetOwner(o)self.owner=o;i.replica.inventoryitem:SetOwner(o)end
 function c:ClearOwner()self.owner=nil;i.replica.inventoryitem:SetOwner(nil)end
 function c:HibernateLivingItem()end
 function c:WakeLivingItem()end
 function c:GetGrandOwner()return self.owner end
 function c:InheritMoisture()end
 function c:GetMoisture()return 0 end
 function c:IsWet()return false end
 function c:GetTemperature()return 20 end
 function c:SetTemperature()end
 function c:DiluteMoisture()end
 function c:DiluteTemperature()end
 function c:IsHeld()return self.owner~=nil end
 function c:IsSheltered()return self.owner~=nil end
 -- Ownership methods below are loaded verbatim from inventoryitem.lua.
 setmetatable(c,{__index=InventoryItem})
 function i:GetSaveRecord()return {prefab=self.prefab,GUID=self.GUID,stack=self.components.stackable:OnSave()},{}end
 return i
end
function SpawnSaveRecord(data)
 local item=NewItem(data.prefab)
 if data.stack then item.components.stackable:OnLoad(data.stack)end
 return item
end
sg_postinits={}
function AddStategraphPostInit(name,fn)sg_postinits[name]=fn end
function State(args)local events={};for _,e in pairs(args.events or{})do events[e.name]=e end;args.events=events;return args end
function EventHandler(n,fn)return {name=n,fn=fn}end
function TimeEvent(t,fn)return {time=t,fn=fn}end
function FrameEvent(t,fn)return TimeEvent(t*FRAMES,fn)end
EntityScript={is_instance=function(i)return i and i.GUID~=nil end}
function ToggleOffPhysics(i)i.sg.statemem.isphysicstoggle=true;i.Physics:SetActive(false)end
function ToggleOnPhysics(i)i.Physics:SetActive(true)end
function CancelTalk_Override()end
function GetActionPassableTestFnAt()return function()return true end end
function AttachGraph(player,graph)
 player.IsNearDanger=function()return false end
 player.OnSleepIn=function()player.sleepcalls=(player.sleepcalls or 0)+1 end
 player.OnWakeUp=function()player.wakecalls=(player.wakecalls or 0)+1 end
 player.ShowActions=function()end
 player.components.inventory.Hide=function()player.inventoryhidden=true end
 player.components.inventory.Show=function()player.inventoryhidden=false end
 player.PerformBufferedAction=function()
  local action=player.bufferedaction
  local ok=action and action.action.fn(action)
  player.bufferedaction=nil;return ok
 end
 player.sg={currentstate={name="idle"},statemem={},stategraph=graph}
 function player.sg:GoToState(name,data)
  if self.currentstate.onexit then self.currentstate.onexit(player)end
  self.statemem={};self.tags={};self.currentstate=graph.states[name]or{name=name}
  if self.currentstate.onenter then self.currentstate.onenter(player,data)end
 end
 function player.sg:HasStateTag(t)return self.tags[t] or self.currentstate.tags and self.currentstate.tags[t] end
 function player.sg:AddStateTag(t)self.tags[t]=true end
 function player.sg:RemoveStateTag(t)self.tags[t]=nil end
 function player.sg:SetTimeout(t)self.timeout=t end
end
'''


def native_function(text: str, prefix: str) -> str:
    """Return one top-level function through the next unindented declaration."""
    start = text.index(prefix)
    stop = re.search(r'\n(?:function |ACTIONS\.|local function |return )', text[start + len(prefix):])
    return text[start:] if stop is None else text[start:start + len(prefix) + stop.start()]


def native_state(text: str, name: str) -> str:
    match = re.search(r'State\s*\{\s*name\s*=\s*"' + name + r'"', text)
    if match is None:
        raise ValueError('Missing installed native state: ' + name)
    start = match.start()
    depth = 0
    quoted = None
    escaped = False
    line_comment = False
    for index in range(text.index('{', start), len(text)):
        char = text[index]
        if line_comment:
            if char == '\n':
                line_comment = False
            continue
        if quoted:
            if escaped:
                escaped = False
            elif char == '\\':
                escaped = True
            elif char == quoted:
                quoted = None
        elif text[index:index + 2] == '--':
            line_comment = True
        elif char in {'"', "'"}:
            quoted = char
        elif char == '{':
            depth += 1
        elif char == '}':
            depth -= 1
            if depth == 0:
                return 'return ' + text[start:index + 1]
    raise ValueError('Unclosed installed state: ' + name)


def run(root: Path, rows: list[dict], files: dict, pipeline) -> None:
    rt = pipeline.lua_runtime()
    archive = root.parents[1] / 'data/databundles/scripts.zip'
    with zipfile.ZipFile(archive) as z:
        native = {n: z.read(n).decode().replace('\r', '') for n in [
            'scripts/class.lua', 'scripts/components/sittable.lua', 'scripts/components/sleepingbag.lua',
            'scripts/components/sleepingbaguser.lua', 'scripts/components/container.lua',
            'scripts/components/inventoryitem.lua', 'scripts/components/inventoryitem_replica.lua', 'scripts/components/stackable.lua', 'scripts/actions.lua',
            'scripts/components/activatable.lua', 'scripts/components/savedrotation.lua',
            'scripts/stategraphs/SGwilson.lua', 'scripts/stategraphs/SGwilson_client.lua']}
    rt.execute(native['scripts/class.lua'])
    rt.execute(MOCK)
    for name in ('sittable', 'sleepingbag', 'sleepingbaguser', 'container', 'stackable', 'activatable', 'savedrotation'):
        source = native[f'scripts/components/{name}.lua']
        rt.globals().native_component_source = source
        rt.execute(f'package.preload["components/{name}"]=assert(loadstring(native_component_source))')
    # Real inventory ownership/lifecycle, no reconstructed signature guesses.
    rt.execute('InventoryItem={};NativeItemReplica={};')
    rt.execute(native_function(native['scripts/components/inventoryitem_replica.lua'], 'function InventoryItem:SetOwner(').replace('function InventoryItem:', 'function NativeItemReplica:'))
    for name in ('OnPutInInventory', 'OnRemoved', 'OnDropped', 'RemoveFromOwner'):
        rt.execute(native_function(native['scripts/components/inventoryitem.lua'], f'function InventoryItem:{name}('))
    # Physics flinging is C++; keep native OnDropped ownership and use a stub motor.
    rt.execute('function InventoryItem:DoDropPhysics(x,y,z)self.inst.Transform:SetPosition(x,y,z)end')
    for name in ('SITON', 'SLEEPIN', 'STORE', 'RUMMAGE', 'ACTIVATE'):
        rt.execute(native_function(native['scripts/actions.lua'], f'ACTIONS.{name}.fn = function'))
    rt.execute((root / 'scripts/core_stella/data/decor_containers.lua').read_text(encoding='utf-8-sig'))
    rt.execute(files[pipeline.HOOK])
    # One consolidated file returns every prefab and placer; index them by name.
    returned = rt.execute(files[pipeline.PREFAB_MODULE], 'stella_decor_furniture')
    if not isinstance(returned, tuple):
        returned = (returned,)
    by_name = {}
    for prefab in returned:
        assert prefab is not None, 'consolidated module returned nil'
        by_name[prefab.name] = prefab
    for row in rows:
        assert row['prefab'] in by_name, f'missing prefab in module: {row["prefab"]}'
        assert row['prefab'] + '_placer' in by_name, f'missing placer in module: {row["prefab"]}'
    rt.execute((root / 'scripts/core_stella/hooks/stella_furniture.lua').read_text(encoding='utf-8-sig'))
    g = rt.globals()
    same = rt.eval('rawequal')
    first = lambda value: value[0] if isinstance(value, tuple) else value
    for name in ('SetSleeperSleepState', 'SetSleeperAwakeState'):
        source = native_function(native['scripts/stategraphs/SGwilson.lua'], 'local function ' + name + '(')
        rt.execute(source.replace('local function ', 'function ', 1))
    g.native_bedroll = rt.execute(native_state(native['scripts/stategraphs/SGwilson.lua'], 'bedroll'))
    g.native_sitting = rt.execute(native_state(native['scripts/stategraphs/SGwilson.lua'], 'sitting'))
    rt.execute('servergraph={actionhandlers={[ACTIONS.SLEEPIN]={deststate=function()return "tent"end}},states={bedroll=native_bedroll,sitting=native_sitting}};sg_postinits.wilson(servergraph)')
    g.TheWorld.ismastersim = False
    rt.execute('clientgraph={actionhandlers={[ACTIONS.SLEEPIN]={deststate=function()return "tent"end}},states={}};sg_postinits.wilson_client(clientgraph)')
    g.TheWorld.ismastersim = True
    # One consolidated prefab file instead of one file per furniture entry.
    assert list(g.PrefabFiles.values()) == ['stella_decor_furniture']
    assert len(g.Assets) == 3 * len(rows)
    assert len(g.CRAFTING_FILTERS.STELLA_DECOR.recipes) == len(rows)
    counts = Counter()
    for row in rows:
        name, kind, function = row['prefab'], row['kind'], row['function']
        definition, placer = by_name[name], by_name[name + '_placer']
        assert definition.name == name and placer.name == name + '_placer'
        assert placer.bank == name and placer.build == name
        recipe = g.AllRecipes[name]
        assert recipe.config.builder_tag == 'stella'
        assert recipe.config.min_spacing == round(pipeline.recipe_spacing(row), 3)
        assert recipe.config.image == name + '.tex'
        g.TheWorld.ismastersim = False
        client = definition.fn()
        assert client.pristine and len(list(client.components.keys())) == 0
        assert client.tags.structure and client.tags['stella_furniture_' + function]
        client.FlushTasks(client)
        if function == 'light':
            assert client.lightenabled and client.lightradius == row['light_radius']
        if kind == 'gate' and not pipeline.real_gate(row):
            assert client._stella_opennet is None and client.animation == 'idle'
        client.Remove(client)
        assert client._stella_geometry_task is None
        g.TheWorld.ismastersim = True
        inst = definition.fn()
        inst.FlushTasks(inst)
        player = g.NewPlayer()
        saved = rt.table()
        inst.Transform.SetRotation(inst.Transform, 135)
        inst.OnSave(inst, saved)
        assert saved.rotation == 135
        assert inst.components.savedrotation.OnSave(inst.components.savedrotation).rotation == 135
        if function == 'seat':
            seat = inst.components.sittable
            act = rt.table(doer=player, target=inst)
            assert g.ACTIONS.SITON.fn(act) is True
            assert seat.IsOccupiedBy(seat, player)
            assert not inst.HasTag(inst, 'cansit')
            g.AttachGraph(player, g.servergraph)
            player.sg.GoToState(player.sg, 'sitting', rt.table(chair=inst))
            assert player.sg.currentstate.name == 'sitting'
            _, pose_y, _ = player.Transform.GetWorldPosition(player.Transform)
            _, ground_y, _ = inst.Transform.GetWorldPosition(inst.Transform)
            assert abs(pose_y - ground_y - inst._stella_seat_offset[2]) < .001
            player.sg.GoToState(player.sg, 'idle')
            assert not seat.IsOccupied(seat)
            player.sg.currentstate = rt.table(name='start_sitting')
            g.ACTIONS.SITON.fn(act)
            player.PushEvent(player, 'death')
            assert not seat.IsOccupied(seat) and inst.HasTag(inst, 'cansit')
            second = g.NewPlayer()
            g.ACTIONS.SITON.fn(rt.table(doer=second, target=inst))
            second.Remove(second)
            assert not seat.IsOccupied(seat)
            counts['seat'] += 1
        if function == 'bed':
            bed = inst.components.sleepingbag
            act = rt.table(doer=player, target=inst, action=g.ACTIONS.SLEEPIN)
            assert g.servergraph.actionhandlers[g.ACTIONS.SLEEPIN].deststate(player, act) == 'bedroll'
            assert g.clientgraph.actionhandlers[g.ACTIONS.SLEEPIN].deststate(player, act) == 'bedroll'
            g.AttachGraph(player, g.servergraph)
            player.bufferedaction = act
            player.sg.GoToState(player.sg, 'bedroll')
            g.servergraph.states.bedroll.events.animqueueover.fn(player, rt.table())
            assert same(bed.sleeper, player)
            assert player.sg.HasStateTag(player.sg, 'sleeping')
            assert not player.physicsactive and player.inventoryhidden
            player.components.sleepingbaguser.SleepTick(player.components.sleepingbaguser)
            assert player.components.hunger.current == 99
            assert player.components.health.current == 52 and player.components.sanity.current == 53
            task = player.components.sleepingbaguser.sleeptask
            player.PushEvent(player, 'playerdeactivated')
            assert bed.sleeper is None and task.cancelled
            assert player.sleepingbag is None
            player.sg.GoToState(player.sg, 'idle')
            assert player.physicsactive and not player.inventoryhidden
            counts['bed'] += 1
        if function in {'table', 'storage'}:
            container = inst.components.container
            expected = pipeline.table_slots(row) if function == 'table' else row['storage_slots']
            assert container.GetNumSlots(container) == expected
            food = g.NewItem('berries')
            food.components.stackable.SetStackSize(food.components.stackable, 4)
            item = g.NewItem('twigs')
            assert container.GiveItem(container, food, 1) is True
            assert container.GiveItem(container, item, 2) is True
            if function == 'table':
                assert food.visible and not food.physicsactive and not food.components.inventoryitem.canbepickedup
                assert same(food.parent, inst) and same(food.components.inventoryitem.owner, inst)
                assert same(inst._stella_tableitems[1].value(inst._stella_tableitems[1]), food)
                for opener in (None, player, None):
                    container.opencount=1 if opener is not None else 0
                    container.openlist=rt.table_from({player:True}) if opener is not None else rt.table()
                    food.replica.inventoryitem.SetOwner(food.replica.inventoryitem, inst)
                    assert food.forceout and food.classifiedtarget is None
                assert food.follow.symbol=='furniture' and food.follow.y<0
                returned = container.RemoveItemBySlot(container, 1)
                assert same(returned, food) and food.components.inventoryitem.canbepickedup
                assert not food.HasTag(food, 'NOCLICK') and food.parent is None
                assert not food.forceout and food.follow is None
                assert inst._stella_tableitems[1].value(inst._stella_tableitems[1]) is None
                container.GiveItem(container, food, 1)
            more = g.NewItem('berries')
            more.components.stackable.SetStackSize(more.components.stackable, 3)
            assert container.GiveItem(container, more, 1) is True
            assert more.removed and food.components.stackable.stacksize == 7
            split = container.RemoveItem(container, food, False)
            assert split.components.stackable.stacksize == 1 and food.components.stackable.stacksize == 6
            assert split.components.inventoryitem.owner is None
            if function == 'table':
                assert food.visible and food.HasTag(food, 'NOCLICK')
                assert split.components.inventoryitem.canbepickedup and not split.HasTag(split, 'NOCLICK')
            counts['native_stack_merge_split'] += 1
            data, refs = container.OnSave(container)
            loaded = definition.fn()
            loaded.OnLoad(loaded, saved)
            loaded.components.container.OnLoad(loaded.components.container, data, rt.table())
            assert loaded.rotation == 135
            assert loaded.components.container.NumItems(loaded.components.container) == 2
            assert loaded.components.container.GetItemInSlot(loaded.components.container, 1).components.stackable.stacksize == 6
            if function == 'table':
                fresh = loaded.components.container.GetItemInSlot(loaded.components.container, 1)
                assert fresh.GUID != food.GUID and fresh.visible
                assert same(fresh.components.inventoryitem.owner, loaded)
            loaded.Remove(loaded)
            assert loaded.components.container.IsEmpty(loaded.components.container)
            container.RemoveItemBySlot(container, 1)
            container.RemoveItemBySlot(container, 2)
            counts['container_save_load'] += 1
        if pipeline.real_gate(row):
            activate = inst.components.activatable
            assert first(activate.CanActivate(activate, player)) is True
            assert first(activate.DoActivate(activate, player)) is True
            assert activate.inactive is True
            assert inst.GetActivateVerb(inst) == 'CLOSE'
            inst.OnSave(inst, saved)
            loaded = definition.fn();loaded.OnLoad(loaded, saved);loaded.FlushTasks(loaded)
            assert loaded._stella_opennet.value(loaded._stella_opennet) and loaded.rotation == 135
            loaded.Remove(loaded)
            counts['gate'] += 1
        # Furniture carries no town lease any more; only the native hammer guard is left.
        counts['usable_no_lease'] += 1
        ordinary = definition.fn()
        finish = ordinary.components.workable.onfinish
        finish(ordinary)
        finish(ordinary)  # reentrant/stale finish callback cannot return cost twice
        assert ordinary.removed and ordinary.lootevents == 1
        assert Counter(ordinary.droppedloot.values()) == Counter({m: n for m, n in row['pickup_materials']})
        counts['hammer_refund_once'] += 1
    # Storage keeps its native capacity and survives save/load without a lease wrapper.
    row = next(row for row in rows if row['function'] == 'table')
    definition = by_name[row['prefab']]
    table = definition.fn()
    player = g.NewPlayer()
    table.components.container.currentuser = player
    stored = g.NewItem('berries')
    stored.components.stackable.SetStackSize(stored.components.stackable, 4)
    assert table.components.container.GiveItem(table.components.container, stored, 1) is True
    data, refs = table.components.container.OnSave(table.components.container)
    incoming = g.NewItem('twigs')
    incoming.components.inventoryitem.OnPutInInventory(incoming.components.inventoryitem, player)
    assert table.components.container.CanTakeItemInSlot(table.components.container, incoming, 2)
    # The native STORE action itself needs the engine's inventory RemoveItem call,
    # which this harness does not model; slot admissibility is the real invariant here.
    restored = definition.fn()
    restored.components.container.OnLoad(restored.components.container, data, rt.table())
    assert restored.components.container.GetItemInSlot(restored.components.container, 1).components.stackable.stacksize == 4
    assert restored.components.container.NumItems(restored.components.container) == 1
    table.Remove(table);restored.Remove(restored)
    counts['native_container_restore'] += 1
    print('Native Lua 5.1 regression PASS:', dict(counts))
    containers = sum(1 for r in rows if r['function'] in ('table', 'storage'))
    print(f'{len(rows)} independent prefabs/placers; {3 * len(rows)} asset registrations; {containers} distinct native containers.')
    print('Installed scripts.zip component/action code executed; C++ rendering/physics/network mocked, NOT game-tested.')
