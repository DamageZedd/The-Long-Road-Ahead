-- Runs the core script against a mocked engine: lua tools/sim_travel.lua <repo path>  (Lua 5.1)
local root = arg[1]
local V={} V.__index=function(t,k) return V[k] end
function V:set(x,y,z) if type(x)=="table" then self.x,self.y,self.z=x.x,x.y,x.z else self.x,self.y,self.z=x,y,z end return self end
function V:distance_to_sqr(o) return (self.x-o.x)^2+(self.y-o.y)^2+(self.z-o.z)^2 end
function V:distance_to(o) return math.sqrt(self:distance_to_sqr(o)) end
function V:normalize() local l=math.sqrt(self.x^2+self.y^2+self.z^2); self.x,self.y,self.z=self.x/l,self.y/l,self.z/l return self end
function vector() return setmetatable({x=0,y=0,z=0},V) end
vector2=vector
Frect=function() return {set=function(s) return s end} end
unpack=unpack
now=100000 gtime=0 calls={} saved={} logs={} callbacks={} events={}
function rec(n) calls[n]=(calls[n] or 0)+1 end
function printf(f,...) local a={...} local i=0 logs[#logs+1]=(tostring(f):gsub("%%s",function() i=i+1 return tostring(a[i]) end)) end
function time_global() return now end
AC_ID=0 clsid={level_changer=1,script_restr=2,space_restrictor=3,smart_terrain=4,device_pda=5}
game={get_game_time=function() local g=gtime return {diffSec=function(_,o) return g-o.v end,v=g} end, translate_string=function(s) return s end,
 only_allow_movekeys=function(b) movekeys=b end, can_select_weapon=function() end}
LV={"l05_bar","l06_rostok","l08_yantar","l03_agroprom","zaton","jupiter","jupiter_underground","pripyat","l11_pripyat"}
curlvl=1
gg={vertex=function(_,g) return {level_id=function() assert(g and g>0,"bad gvid") return math.floor(g/100) end} end, valid_vertex_id=function(_,g) return g and g>=100 and g<1000 end}
function game_graph() return gg end
objs={}
sim={object=function(_,i) return objs[i] end, level_name=function(_,l) return LV[l] end,
 teleport_object=function(_,id,g,l,p) rec("tp") assert(l~=4294967295,"CTD invalid lvid") if objs[id] then objs[id].dead_client=true objs[id].m_game_vertex_id=g end end, iterate_objects=function() end}
function alife() return sim end function alife_object(i) return objs[i] end
function alife_create(sec,p,l,g) local id=#objs+500 while objs[id] do id=id+1 end objs[id]={id=id,position=p,m_game_vertex_id=g,clsid=function() return 5 end,section_name=function() return sec end} return objs[id] end
function alife_release(o) objs[o.id]=nil end function alife_create_item() end
badmesh=false
level={name=function() return LV[curlvl] end, vertex_id=function(p) return badmesh and 4294967295 or 7 end, _p=nil,
 vertex_position=function(l) assert(l~=4294967295,"CTD vertex_position") return vector():set(0,0,0) end, get_time_factor=function() return 10 end,rain_factor=function() return 0 end,
 map_has_object_spot=function() return 0 end,map_add_object_spot_ser=function() end,map_remove_object_spot=function() end,object_by_id=function(i) return online and online[i] end,
 show_weapon=function() end,enable_input=function() rec("input") end,change_game_time=function(d,h,m) gtime=gtime+d*86400+h*3600+m*60 end,remove_pp_effector=function() end,add_pp_effector=function() end,
 get_time_hours=function() return 12 end,get_time_minutes=function() return 0 end,get_weather=function() return "clear" end}
-- vertex ids keyed so positions survive snapping
local vid={} level.vertex_id=function(p) if badmesh then return 4294967295 end vid[#vid+1]=vector():set(p.x,p.y,p.z) return #vid end
level.vertex_position=function(l) assert(vid[l],"CTD vertex_position "..tostring(l)) return vid[l] end
apos=vector():set(0,0,0)
actor={health=1,bleeding=0,satiety=1,power=1,radiation=0,psy_health=1,position=function() return apos end,game_vertex_id=function() return curlvl*100 end,level_vertex_id=function() vid[1]=vid[1] or vector() return 1 end,
 active_slot=function() return 2 end,item_in_slot=function(_,s) return s<=3 and true or nil end,activate_slot=function(_,s) slot=s end,active_item=function() end,alive=function() return true end,money=function() return 1e6 end,give_money=function(_,n) money=(money or 0)+n end,
 set_actor_position=function(_,p) apos=p end,id=function() return 0 end,character_community=function() return "actor_stalker" end,character_rank=function() return 0 end,get_total_weight=function() return 10 end,
 change_power=function(s,d) s.power=math.min(1,s.power+d) end,change_satiety=function() end}
actor.iterate_belt=nil
db={actor=actor,storage={},offline_objects={},spawned_vertex_by_id={}}
IsStalker=function() return false end IsMonster=function(o) return o.monster end IsAnomaly=function() return false end
function save_var(_,k,v) saved[k]=v end function load_var(_,k,d) local v=saved[k] if v==nil then return d end return v end
info={} function has_alife_info(i) return info[i] end
function hide_hud_all() end function hide_hud_pda() end
function CreateTimeEvent(e,a,t,f,...) events[e..a]={t=now+t*1000,f=f,a={...}} end function RemoveTimeEvent() end
function ProcessEventQueue() for k,e in pairs(events) do if now>=e.t then if e.f(unpack(e.a)) then if events[k]==e then events[k]=nil end end end end end
function RegisterScriptCallback(n,f) callbacks[n]=f end
relation_registry={community_relation=function(c) return c=="bandit" and -5000 or 0 end}
SIMBOARD={squads={},smarts={}}
system_ini=function() return {section_exist=function() return true end} end
function ChangeLevel(p,l,g) changed={p=p,l=l,g=g} end
actor_menu={set_msg=function() end}
function exec_console_cmd() end
cfg={} ui_mcm={get=function(k) return cfg[k] end}
function load_mod(name,path) local env=setmetatable({},{__index=_G}) env._G=_G local f=assert(loadfile(path)) setfenv(f,env) _G[name]=env f() return env end
rects={l05_bar={407,1414,556,1712},l06_rostok={258,1414,407,1712},l08_yantar={101,1572,249,1720},l03_agroprom={164,1848,332,2016},zaton={291,574,473,756},jupiter={277,783,459,965},pripyat={679,718,888,927},l11_pripyat={607,762,740,909}}
ui_tlra_travel_map={get_level_global_rect=function(l) local r=rects[l] return r and {x1=r[1],z1=r[2],x2=r[3],z2=r[4]} end,
 get_level_bounds=function(l) return {x1=-500,z1=-500,x2=500,z2=500} end,close_map=function() end,
 coord_to_global_uv=function(p,l) local r=rects[l] if not r then return {x=2048,y=4096} end return {x=4*(r[1]+(p.x+500)/1000*(r[3]-r[1])),y=3.11*(r[2]+(500-p.z)/1000*(r[4]-r[2]))} end,
 global_uv_to_coord=function(u,v,l) local r=rects[l] return vector():set((u/4-r[1])/(r[3]-r[1])*1000-500,0,500-(v/3.11-r[2])/(r[4]-r[2])*1000) end}
local id=0
function door(a,b) id=id+1 local ai,bi for i,n in ipairs(LV) do if n==a then ai=i end if n==b then bi=i end end
 local o={id=id,position=vector():set(100+id,0,50),m_game_vertex_id=ai*100,m_level_vertex_id=3,dest_game_vertex_id=bi*100+5,dest_level_vertex_id=77,dest_position=vector():set(9,9,9),clsid=function() return 1 end,section_name=function() return "lc" end,name=function() return "lc_"..id end} objs[id]=o end
for _,d in ipairs{{"l05_bar","l06_rostok"},{"l06_rostok","l08_yantar"},{"l05_bar","l03_agroprom"},{"l03_agroprom","l08_yantar"},{"zaton","jupiter"},{"jupiter","jupiter_underground"},{"jupiter_underground","pripyat"}} do door(d[1],d[2]) door(d[2],d[1]) end
local S=root.."/00 - Core/gamedata/scripts/zzzz_the_long_road_ahead.script"
function fresh() events={} callbacks={} _tlra_cte_guarded=nil _tlra_peq_guarded=nil M=load_mod("zzzz_the_long_road_ahead",S) M.on_game_start() callbacks.actor_on_first_update() T=_G.tlra end
function run(sec,stop) for i=1,sec*10 do now=now+100 gtime=gtime+1 actor.power=1 ProcessEventQueue() callbacks.actor_on_update() if stop and stop() then return end end end
local n,bad=0,0
function T_(name,ok,info) n=n+1 if not ok then bad=bad+1 end print((ok and "ok   " or "FAIL ")..name..(ok and "" or "  "..tostring(info))) end
local base=CreateTimeEvent,ProcessEventQueue
local function errs() local r={} for _,l in ipairs(logs) do if l:find("ERROR") or l:find("Caught") then r[#r+1]=l end end return table.concat(r," | ") end
cfg["tlra/interruption_enabled"]=false cfg["tlra/travel_speed"]=50
fresh()
-- routing
T_("bar>yantar via rostok",table.concat(M.find_zone_path("l05_bar","l08_yantar"),">")=="l05_bar>l06_rostok>l08_yantar")
T_("north internal before scorcher",M.find_zone_path("zaton","pripyat")~=nil)
local r=M.build_cross_zone_route("jupiter","pripyat",vector(),vector())
local c=false for _,p in ipairs(r) do if p.lvl=="jupiter_underground" or (p.x==2048 and p.z==4096) then c=true end end
T_("underground not drawn",not c and #r>=2)
-- same level
T_("same-level starts",M.start_travel_sequence(vector():set(300,0,0),5,100,false,100)==true,errs())
run(60) T_("same-level arrives",not T.is_traveling and math.abs(apos.x-290)<3,apos.x.." "..errs())
T_("state cleared",saved.tlra_jt==false)
-- planned route abort position
apos=vector() T.custom_route={vector():set(0,0,400)} M.start_travel_sequence(vector():set(300,0,0),5,100,false,100)
run(60,function() return T.current_dist>T.travel_dist*0.4 end) M.abort_travel_safe() run(3)
T_("abort lands on planned route",apos.x<2 and apos.z>100,apos.x..","..apos.z)
-- error recovery
apos=vector() game_fast_travel={combat_travel_ok=function() return true end,weight_travel_ok=function() return true end,storm_travel_ok=function() return true end,damage_travel_ok=function() return true end,distance_to_duration=function() error("x") end,global_distance_between=function() return 500 end,cost_to_travel=function() error("boom") end}
run(3) T_("start error recovers",M.start_travel_sequence(vector():set(300,0,0),5,100,false,100)==false and not T.is_traveling)
game_fast_travel=nil logs={}
-- cross level + unlock after load
movekeys=true run(3)
T_("cross starts",M.start_travel_sequence(vector():set(10,0,10),42,303,true,303)==true,errs())
T_("restart blocked",M.start_travel_sequence(vector(),1,100)==false)
run(200,function() return changed end) T_("changelevel to dest",changed and changed.g==303 and changed.l==42,errs())
T_("safe during fade",M.is_safety_active()) run(2.5) T_("still safe at 2.5s",M.is_safety_active())
curlvl=3 slot=0 movekeys=true fresh() run(1) callbacks.on_loading_screen_dismissed() run(3)
T_("unlocked after load",movekeys==false and slot==2 and saved.tlra_arr==false,tostring(movekeys)..tostring(slot))
run(5) T_("protection ends",not M.is_safety_active())
-- border option
cfg["tlra/border_travel_only"]=true changed=nil curlvl=1 fresh() run(3) M.start_travel_sequence(vector():set(10,0,10),42,303,true,303) run(200,function() return changed end)
T_("final leg stops at border",changed and changed.l==77 and changed.g==305,errs()) cfg["tlra/border_travel_only"]=nil
-- stale state
fresh() saved.tlra_jt=true saved.tlra_fg=false saved.tlra_co=999 fresh() callbacks.on_loading_screen_dismissed() run(5) T_("stale journey cleared",saved.tlra_jt==false and T.journey_cost==0)
-- companions
local touched=0 online={[900]={disable_info_portion=function() end,set_npc_position=function() touched=touched+1 assert(not objs[900].dead_client,"CTD destroyed") end,id=function() return 900 end}}
local sn={clsid=function() return 9 end,section_name=function() return "x" end,name=function() return "x" end} sn.__index=sn objs[900]=setmetatable({id=900},sn) objs[901]=setmetatable({id=901},sn) local sq={id=950,commander_id=900,online=true,squad_members=function() local i=0 return function() i=i+1 if i<3 then return {id=899+i} end end end} objs[950]=setmetatable(sq,sn)
axr_companions={companion_squads={[950]=sq},companion_squad_can_teleport=function() return true end} calls.tp=0
badmesh=true M.teleport_companions(apos,4294967295,100,true) badmesh=false
T_("companion recall safe",touched==1 and calls.tp==1 and not objs[900].dead_client,touched.."/"..calls.tp)
now=now+2000 M.teleport_companions(vector(),42,303) T_("cross-level companions moved",objs[900].m_game_vertex_id==303 and touched==1)
-- ambush
cfg["tlra/travel_speed"]=10 cfg["tlra/interruption_enabled"]=true cfg["tlra/stealth_dodge_enabled"]=false online={} axr_companions=nil
local mo=true ui_tlra_travel_map.is_open=function() return mo end ui_tlra_travel_map.trigger_encounter=function(_,_,_,ev,en) CreateTimeEvent("t","fight",2,function() paused_ok=T.is_traveling and T.is_paused M.on_key_press(1) en() return true end) end DIK_keys={DIK_BACK=1,DIK_ESCAPE=2}
local sqo=newproxy(true) local e={id=960,m_game_vertex_id=100,m_level_vertex_id=3,position=vector():set(200,30,0),get_squad_community=function() return "bandit" end,clsid=function() return 9 end,section_name=function() return "x" end,name=function() return "x" end} getmetatable(sqo).__index=e objs[960]=sqo SIMBOARD.squads[960]=true
curlvl=1 apos=vector() fresh() run(3) M.start_travel_sequence(vector():set(400,0,0),5,100,false,100) changed=nil
run(60,function() return not T.is_traveling end)
T_("local ambush lands short of enemy",math.abs(apos.x-170)<6,apos.x.." "..errs())
T_("ambush window pauses trip, keys ignored",paused_ok==true)
run(4) T_("no script errors",errs()=="",errs())
print(n.." tests, "..bad.." failed") os.exit(bad==0 and 0 or 1)
