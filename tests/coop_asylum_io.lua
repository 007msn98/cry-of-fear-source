local hooks, map = {}, "c_cof_asylum1day"
game = {GetMap = function() return map end}
hook = {Add = function(event, _, callback) hooks[event] = callback end}
IsValid = function(ent) return ent.valid end

local function entity(class)
    return {
        valid = true,
        calls = {},
        GetClass = function() return class end,
        Fire = function(self, input, value)
            table.insert(self.calls, {input, value})
        end
    }
end

local function loadFor(name)
    map, hooks = name, {}
    dofile("addon/lua/autorun/server/cof_coop_asylum_io.lua")
end

loadFor("c_cof_asylum1day")
local once = entity("trigger_once")
local key = hooks.EntityKeyValue
assert(key(once, "OnTrigger", "barnskrik,Trigger,,0,1") == "barnskrik,PlaySound,,0,1")
local sep = string.char(27)
assert(key(once, "OnTrigger", table.concat({"barnskrik","Trigger","","1.2","1"}, sep)) ==
    table.concat({"barnskrik","PlaySound","","1.2","1"}, sep))
assert(key(once, "OnTrigger", "barnskrik,PlaySound,,0,1") == nil)
assert(key(once, "OnTrigger", "other,Trigger,,0,1") == nil)
assert(key(entity("logic_relay"), "OnTrigger", "barnskrik,Trigger,,0,1") == nil)

loadFor("c_cof_asylum1")
local push, unrelated, native = entity("trigger_push"), entity("trigger_push"), entity("trigger_push")
key = hooks.EntityKeyValue
key(push, "target", "endmusik")
key(unrelated, "target", "other")
key(native, "target", "endmusik")
key(native, "OnStartTouch", "asy_intro_music,StopSound,,0,1")
hooks.InitPostEntity()
assert(#push.calls == 1 and push.calls[1][1] == "AddOutput")
assert(push.calls[1][2] == "OnStartTouch asy_intro_music:StopSound::0:1")
assert(#unrelated.calls == 0 and #native.calls == 0)
hooks.PostCleanupMap()
assert(#push.calls == 1)
push.valid = false
local recreated = entity("trigger_push")
key(recreated, "target", "endmusik")
hooks.PostCleanupMap()
assert(#push.calls == 1 and #recreated.calls == 1)

loadFor("gm_construct")
assert(next(hooks) == nil)
