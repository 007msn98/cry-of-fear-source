import unittest
from pathlib import Path

from tests.test_coop_lake_runtime import run_lua


SCRIPT = Path(__file__).resolve().parents[1] / 'addon/lua/autorun/server/cof_coop_fences.lua'
HARNESS = """
local hooks = {}
game = {GetMap = function() return MAP end}
hook = {Add = function(event, id, callback) hooks[event] = callback end}
SOLID_OBB = 3
SOLID_VPHYSICS = 6
local model = 'models/cof_campaign/props/utomhusd/staket.mdl'
local function prop(kind, isMap, label, native)
    return {
        GetClass = function() return kind end,
        CreatedByMap = function() return isMap end,
        GetName = function() return label end,
        GetSolid = function() return native and SOLID_VPHYSICS or 0 end,
        GetModelBounds = function() return -70, 73 end,
        SetCollisionBounds = function(self, low, high) assert(low == -70 and high == 73) end,
        SetSolid = function(self, kind) assert(kind == SOLID_OBB) self.oriented = true end,
        SetNotSolid = function(self, value) self.blocking = not value end
    }
end
local items = {prop('prop_dynamic', true, ''), prop('prop_physics', true, ''),
               prop('prop_dynamic_override', false, ''), prop('prop_dynamic', true, 'gate'),
               prop('prop_dynamic', true, '', true)}
ents = {FindByModel = function(path) assert(path == model) return items end}
"""


class FenceTest(unittest.TestCase):
    def test_map_spawn_cleanup_and_scope(self):
        runtime = '(function()\n' + (SCRIPT.read_text() if SCRIPT.exists() else '') + '\nend)()\n'
        for name in ('cof_coop_start', 'c_cof_village2', 'c_cof_village1', 'gm_construct'):
            with self.subTest(map=name):
                checks = """
                for _, event in ipairs({'InitPostEntity', 'PostCleanupMap'}) do
                    assert(hooks[event], 'missing map fence collision hook')
                    items[1].blocking = nil
                    hooks[event]()
                    assert(items[1].blocking and items[1].oriented)
                    for i=2,#items do assert(not items[i].blocking and not items[i].oriented) end
                end
                """ if name != 'gm_construct' else 'assert(next(hooks) == nil)'
                run_lua('MAP="' + name + '"\n' + HARNESS + runtime + checks)
