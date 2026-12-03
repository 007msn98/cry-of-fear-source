local villageMaps = {cof_coop_start = true, c_cof_village2 = true, c_cof_village1 = true}
if not villageMaps[game.GetMap()] then return end

local fenceModel = "models/cof_campaign/props/utomhusd/staket.mdl"

local function solidifyFences()
    for _, prop in ipairs(ents.FindByModel(fenceModel)) do
        local class = prop:GetClass()
        if (class == "prop_dynamic" or class == "prop_dynamic_override")
            and prop:CreatedByMap() and prop:GetName() == "" and prop:GetSolid() ~= SOLID_VPHYSICS then
            -- The compiled fence is a straight panel, about 2 x 143 x 34 units.
            prop:SetSolid(SOLID_OBB)
            prop:SetCollisionBounds(prop:GetModelBounds())
            prop:SetNotSolid(false)
        end
    end
end

hook.Add("InitPostEntity", "COF.Coop.FenceCollision", solidifyFences)
hook.Add("PostCleanupMap", "COF.Coop.FenceCollision", solidifyFences)
