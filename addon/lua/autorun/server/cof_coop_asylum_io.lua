local map = game.GetMap()
if map == "c_cof_asylum1day" then
    hook.Add("EntityKeyValue", "COF.Asylum.AudioInput", function(ent, key, value)
        if key:lower() ~= "ontrigger" or ent:GetClass() ~= "trigger_once" then return end
        local corrected, count = value:gsub("^(barnskrik[,\27])Trigger([,\27])", "%1PlaySound%2", 1)
        if count == 1 then return corrected end
    end)
elseif map == "c_cof_asylum1" then
    local exitVolumes = setmetatable({}, {__mode = "k"})
    local wired = setmetatable({}, {__mode = "k"})

    hook.Add("EntityKeyValue", "COF.Asylum.MusicExit", function(ent, key, value)
        if ent:GetClass() ~= "trigger_push" then return end
        key = key:lower()
        if key == "target" and value == "endmusik" then
            exitVolumes[ent] = true
        elseif key == "onstarttouch" and value:match("^asy_intro_music[,\27]StopSound[,\27]") then
            wired[ent] = true
        end
    end)

    local function wireMusicExit()
        for ent in pairs(exitVolumes) do
            if IsValid(ent) and not wired[ent] then
                ent:Fire("AddOutput", "OnStartTouch asy_intro_music:StopSound::0:1")
                wired[ent] = true
            end
        end
    end

    hook.Add("InitPostEntity", "COF.Asylum.MusicExit", wireMusicExit)
    hook.Add("PostCleanupMap", "COF.Asylum.MusicExit", wireMusicExit)
end
