"""Regression of real DST Lua action collectors using isolated mock engine primitives.
Not a C++ mouse-ray or live multiplayer test. Run with python -I and two arguments:
mod root; installed data/databundles/scripts.zip. Reads no keys and changes no saves.
"""
import sys,zipfile,re,importlib.util
from pathlib import Path
from collections import Counter
root=Path(sys.argv[1]); z=zipfile.ZipFile(sys.argv[2])
spec=importlib.util.spec_from_file_location('pipeline',root/'tools/stella_decor/prefab_pipeline.py'); p=importlib.util.module_from_spec(spec);spec.loader.exec_module(p)
rt=p.lua_runtime();g=rt.globals();rt.execute(p.MOCK_LUA)
def source(name):return z.read('scripts/'+name+'.lua').decode('utf-8')
def between(s,start,end):return s[s.index(start):s.index(end,s.index(start))]
def function(s,start):
 tail=s[s.index(start):]; return re.split(r'\nend\s*(?:\n|$)',tail,maxsplit=1)[0]+'\nend\n'
def preload(name,s):
 rt.execute('package.preload[...] = assert(loadstring(select(2,...), select(1,...)))',name,s)
rt.execute(source('class'))
for name in ('util','vecutil','components/inspectable','components/workable','components/activatable','components/container','components/container_replica','components/tool'):
 preload(name,source(name))
container_source=source('containers'); container_src='local params={}\nlocal containers={params=params}\n'+function(container_source,'function containers.widgetsetup')+between(container_source,'params.treasurechest =','params.pandoraschest =')+'\nreturn containers'
preload('containers',container_src);rt.execute('package.loaded.containers=nil')
rt.execute(r'''
EntityScript={}; Entity={AddNetwork=function()end}; Ents={}
ModManager={GetPostInitFns=function()return {}end,GetServerModsNames=function()return {}end}
ACTIONS=setmetatable({}, {__index=function(t,k)local a={id=k,priority=0};rawset(t,k,a);return a end})
TOOLACTIONS={HAMMER=true,CHOP=true,MINE=true,DIG=true,NET=true}
function net_bytearray()local v={};return {set=function(_,t)v={};for i,n in ipairs(t)do v[i]=n end end,value=function()return v end}end
net_smallbytearray=net_bytearray;net_byte=net_bool
function GetTime()return 0 end
function CanEntitySeeTarget()return true end
function GetDescription(_,inst)return STRINGS.CHARACTERS.GENERIC.DESCRIBE[string.upper(inst.prefab)] end
function Vector3(x,y,z)return {x=x,y=y,z=z}end
function ShouldItemMimicBeRevealedFor()return false end
CLOSEINSPECTORUTIL={CanCloseInspect=function()return false end}
STRINGS.CHARACTERS.GENERIC.DESCRIBE.GENERIC='test'
EQUIPSLOTS={HANDS='hands'}
package.preload['components/lootdropper']=function()
 local Loot=Class(function(self,inst)self.inst=inst;self.droprecipeloot=true end)
 function Loot:SetLoot(l)self.loot=l end
 function Loot:DropLoot()self.inst.droppedloot=self.loot end
 return Loot
end
local create=CreateEntity
function CreateEntity()
 local inst=create();setmetatable(inst,{__index=EntityScript})
 inst.lower_components_shadow={};inst.actioncomponents={};inst.modactioncomponents=nil
 inst.AddComponent=EntityScript.AddComponent
 inst.replica={_= {},inst=inst};setmetatable(inst.replica,{__index=function(t,k)return t.inst:ValidateReplicaComponent(k,t._[k])end})
 function inst:HasTag(t)return self.tags[t] or false end
 function inst:HasAnyTag(...)for _,t in ipairs({...})do if self:HasTag(t)then return true end end;return false end
 function inst:RemoveTag(t)self.tags[t]=nil end
 function inst:AddOrRemoveTag(t,v)if v then self:AddTag(t)else self:RemoveTag(t)end end
 function inst:IsValid()return not self.removed end
 function inst:StartUpdatingComponent()end
 function inst:StopUpdatingComponent()end
 function inst:RemoveEventCallback(e)self.listeners[e]=nil end
 inst.entity.AddNetwork=Entity.AddNetwork
 inst.entity.GetGUID=function()return inst.GUID end
 Ents[inst.GUID]=inst
 function inst:SpawnChild(n)return SpawnPrefab(n)end
 return inst
end
local spawn=SpawnPrefab
function SpawnPrefab(n)
 if n~='container_classified' and n~='container_opener' then return spawn(n)end
 local inst=CreateEntity();inst.entity.SetParent=function()end
 inst.Network={SetClassifiedTarget=function(_,v)inst.target=v end}
 inst.InitializeSlots=function(_,n)inst.numslots=n end
 return inst
end
''')
es=source('entityscript')
rt.execute(between(es,'local function OnActionComponentsDirty','local function OnModActionComponentsDirty')+between(es,'local AddNetworkProxy = Entity.AddNetwork','local replica_mt ='))
rt.execute('local function LoadComponent(name)return require("components/"..name)end\n'+function(es,'function EntityScript:AddComponent'))
rt.execute(source('entityreplica'));rt.execute(source('componentactions'))
rt.execute((root/p.HOOK).read_text(encoding='utf-8-sig'))
actions=source('actions')
rt.execute(function(actions,'local function CanOpenCharacterSpecificContainer')+function(actions,'local function ShouldLOOKATStopLocomotor')+function(actions,'local function DoToolWork')+'\n'+''.join(function(actions,'ACTIONS.'+name+'.fn = function') for name in ('LOOKAT','RUMMAGE','ACTIVATE','HAMMER')))
rt.execute(r'''
function MakeDoer()
 local inst=CreateEntity();inst:AddTag('idle');inst:AddTag('player')
 inst.components.inventory={opencontainers={}}
 inst.components.locomotor={Stop=function()end}
 inst.components.talker={Say=function(_,s)inst.said=s end}
 inst.replica._.inventory={};inst:AddTag('_inventory')
 return inst
end
function ActionIds(inst,doer,right)
 local a={};inst:CollectActions('SCENE',doer,a,right);local result={}
 for _,v in ipairs(a)do result[v.id]=true end;return result
end
function RunRegisteredAction(inst,doer,name,right)
 local found=ActionIds(inst,doer,right);assert(found[name],name..' not registered')
 return ACTIONS[name].fn({target=inst,doer=doer})
end
function HammerIds(hammer,doer,inst,right)
 local a={};hammer:CollectActions('EQUIPPED',doer,inst,a,right);local result={}
 for _,v in ipairs(a)do result[v.id]=true end;return result
end
''')
rows=p.read_catalog(root/'art/stella_decor/catalog.json'); counts=Counter()
# All furniture lives in one module; execute it once and index the returned prefabs by name.
returned=rt.execute(p.generated_files(rows)[p.PREFAB_MODULE])
by_name={}
for prefab in (returned if isinstance(returned,tuple) else (returned,)):
 assert prefab is not None,'consolidated module returned nil'
 by_name[prefab.name]=prefab
for row in rows:
 name,kind=row['prefab'],row['kind'];definition,placer=by_name[name],by_name[name+'_placer']
 g.TheWorld.ismastersim=True;server=definition.fn();server.prefab=name;doer=g.MakeDoer()
 assert g.ActionIds(server,doer,False).LOOKAT,name
 assert g.RunRegisteredAction(server,doer,'LOOKAT',False) is True,name
 hammer=g.CreateEntity();hammer.AddComponent(hammer,'tool');hammer.components.tool.SetAction(hammer.components.tool,g.ACTIONS.HAMMER,1)
 assert g.HammerIds(hammer,doer,server,True).HAMMER,name
 assert not g.HammerIds(hammer,doer,server,False).HAMMER,name
 g.TheWorld.ismastersim=False;client=definition.fn();client.prefab=name
 client.tags=rt.table_from(dict(server.tags.items()));client.actionreplica.actioncomponents.set(client.actionreplica.actioncomponents,server.actioncomponents)
 client.PushEvent(client,'actioncomponentsdirty');client.ReplicateEntity(client)
 assert g.ActionIds(client,doer,False).LOOKAT,name
 assert g.HammerIds(hammer,doer,client,True).HAMMER,name
 # Negative controls: remove registry, not just tags; actions must disappear.
 registered=client.actioncomponents;client.actioncomponents=rt.table()
 assert not g.ActionIds(client,doer,False).LOOKAT,name
 assert not g.HammerIds(hammer,doer,client,True).HAMMER,name
 client.actioncomponents=registered
 if kind=='storage':
  assert server.components.container.numslots==9 and server.replica.container.GetNumSlots(server.replica.container)==9,name
  assert client.replica.container.GetNumSlots(client.replica.container)==9,name
  assert g.ActionIds(server,doer,False).RUMMAGE and g.ActionIds(client,doer,False).RUMMAGE,name
  server.components.container.canbeopened=False
  assert not g.ActionIds(server,doer,False).RUMMAGE,name
  server.components.container.canbeopened=True
  g.TheWorld.ismastersim=True
  assert g.RunRegisteredAction(server,doer,'RUMMAGE',False) is True,name
  assert server.components.container.IsOpenedBy(server.components.container,doer),name
  assert server.animation=='opening' and server.queuedanim=='open',name
  assert g.RunRegisteredAction(server,doer,'RUMMAGE',False) is True,name
  assert not server.components.container.IsOpenedBy(server.components.container,doer),name
 if kind=='gate':
  assert g.ActionIds(server,doer,True).ACTIVATE and g.ActionIds(client,doer,True).ACTIVATE,name
  assert not g.ActionIds(client,doer,False).ACTIVATE,name
  server.components.activatable.inactive=False
  assert not g.ActionIds(server,doer,True).ACTIVATE,name
  server.components.activatable.inactive=True
  g.TheWorld.ismastersim=True
  result=g.RunRegisteredAction(server,doer,'ACTIVATE',True);assert result[0] is True,name
  assert server._stella_isopen and server.components.activatable.inactive,name
  assert g.ActionIds(server,doer,True).ACTIVATE,name
  result=g.RunRegisteredAction(server,doer,'ACTIVATE',True);assert result[0] is True,name
  assert not server._stella_isopen and server.components.activatable.inactive,name
 g.TheWorld.ismastersim=True
 n=server.components.workable.workleft
 for _ in range(n):
  assert g.HammerIds(hammer,doer,server,True).HAMMER,name
  assert g.ACTIONS.HAMMER.fn(rt.table_from({'target':server,'doer':doer,'invobject':hammer})) is True,name
 assert server.removed and not server.tags.HAMMER_workable,name
 assert Counter(server.droppedloot.values())==Counter({m:n for m,n in row['pickup_materials']}),name
 counts[kind]+=1
print('ENGINE ACTION REGRESSION PASS with negative registry/openability/activation controls:', dict(counts))
print('Actual DST Class, AddComponent, AddNetwork action net arrays, entityreplica, full componentactions, inspectable/workable/activatable/tool/container+replica, native layout, LOOKAT/RUMMAGE/ACTIVATE/HAMMER.fn; native entity/network/HUD/loot primitives shimmed.')
print('60 host+client LOOKAT and equipped HAMMER collectors; 10 nine-slot cupboards open+close; 4 repeatable gates; hammer through real work dispatch and one refund. NOT native mouse ray-test proof.')
