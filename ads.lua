-- Toggles via the mod keybind registered in mod.txt ('ads_toggle').
-- With no key set, defaults to the "H" key.
local function _ads_toggle_key()
    local keybind = BLT and BLT.Keybinds and BLT.Keybinds:get_keybind("ads_toggle")
    if keybind and keybind:HasKey() then
        return keybind:Key()
    end
    return "h"
end

local mod_enabled = true -- true = original behavior (hide viewmodel in ADS)
local key_down = false   -- previous frame key state, for edge detection

Hooks:PostHook(PlayerStandard, 'update', 'ads', function(self)
    -- Toggle key check (edge triggered, so holding the key doesn't spam toggles)
    local keyboard = Input:keyboard()
    if keyboard then
        local pressed = keyboard:pressed(Idstring(_ads_toggle_key()))
        if pressed and not key_down then
            mod_enabled = not mod_enabled
        end
        key_down = pressed
    end

    local cam = self._camera_unit
    local ads = self:in_steelsight() and mod_enabled
    for _, data in pairs(cam:spawn_manager():spawned_units()) do
        data.unit:set_visible(not ads)
    end

    if cam:visible() == ads then
        local inv = self._ext_inventory
        inv[ads and 'hide_equipped_unit' or 'show_equipped_unit'](inv)
        cam:set_visible(not ads)
    end
end)
