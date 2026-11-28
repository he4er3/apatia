_G.SCRIPT_NAME = "apatia beta"

local pui = require("neverlose/pui")
local base64 = require("neverlose/base64")
local clipboard = require("neverlose/clipboard")
local gradient = require("neverlose/gradient")

local http_ok, http = pcall(require, "neverlose/http_lib")
if not http_ok then
    http_ok, http = pcall(require, "neverlose/http")
end

local Core = {
    states = {
        "Global",
        "Standing",
        "Running",
        "Walking",
        "Crouching",
        "Air",
        "Air Crouch",
        "Manual",
        "Freestanding"
    },
    state_keys = {
        "global",
        "standing",
        "running",
        "walking",
        "crouching",
        "air",
        "aircrouch",
        "manual",
        "freestanding"
    },
    fonts = {
        small = render.load_font("Verdana", 9, "o"),
        pixel = render.load_font("Verdana", 10, "o"),
        verdana = render.load_font("Verdana", 12, "a"),
        arrow = render.load_font("Verdana", 16, "a"),
        consolas = render.load_font("Consolas", 11, "ab"),
        consolas_sm = render.load_font("Consolas", 10, "ab"),
        consolas_bold = render.load_font("Consolas", 10, "ab"),
        icon = render.load_font("Consolas", 13, "ab"),
        side = render.load_font("C:\\Windows\\Fonts\\calibrib.ttf", vector(25, 23.5, 0), "a")
    },
    refs = {
        rage = {
            doubletap = ui.find("Aimbot", "Ragebot", "Main", "Double Tap"),
            doubletap_lag = ui.find("Aimbot", "Ragebot", "Main", "Double Tap", "Lag Options"),
            doubletap_tp = ui.find("Aimbot", "Ragebot", "Main", "Double Tap", "Immediate Teleport"),
            doubletap_fl = ui.find("Aimbot", "Ragebot", "Main", "Double Tap", "Fake Lag Limit"),
            hideshots = ui.find("Aimbot", "Ragebot", "Main", "Hide Shots"),
            hideshots_opts = ui.find("Aimbot", "Ragebot", "Main", "Hide Shots", "Options"),
            peek_assist = ui.find("Aimbot", "Ragebot", "Main", "Peek Assist"),
            peek_retreat = ui.find("Aimbot", "Ragebot", "Main", "Peek Assist", "Retreat Mode"),
            dormant = ui.find("Aimbot", "Ragebot", "Main", "Enabled", "Dormant Aimbot"),
            min_dmg = ui.find("Aimbot", "Ragebot", "Selection", "Min. Damage"),
            hit_chance = ui.find("Aimbot", "Ragebot", "Selection", "Hit Chance"),
            body_aim = ui.find("Aimbot", "Ragebot", "Safety", "Body Aim"),
            safe_points = ui.find("Aimbot", "Ragebot", "Safety", "Safe Points")
        },
        antiaim = {
            enabled = ui.find("Aimbot", "Anti Aim", "Angles", "Enabled"),
            pitch = ui.find("Aimbot", "Anti Aim", "Angles", "Pitch"),
            yaw = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw"),
            yaw_base = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Base"),
            yaw_offset = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Offset"),
            avoid_backstab = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Avoid Backstab"),
            hidden = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw", "Hidden"),
            modifier = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw Modifier"),
            modifier_offset = ui.find("Aimbot", "Anti Aim", "Angles", "Yaw Modifier", "Offset"),
            body_yaw = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw"),
            inverter = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Inverter"),
            left_limit = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Left Limit"),
            right_limit = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Right Limit"),
            body_options = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Options"),
            freestanding_desync = ui.find("Aimbot", "Anti Aim", "Angles", "Body Yaw", "Freestanding"),
            extended_angles = ui.find("Aimbot", "Anti Aim", "Angles", "Extended Angles"),
            extended_pitch = ui.find("Aimbot", "Anti Aim", "Angles", "Extended Angles", "Extended Pitch"),
            extended_roll = ui.find("Aimbot", "Anti Aim", "Angles", "Extended Angles", "Extended Roll"),
            freestanding = ui.find("Aimbot", "Anti Aim", "Angles", "Freestanding"),
            disable_yaw_mod = ui.find("Aimbot", "Anti Aim", "Angles", "Freestanding", "Disable Yaw Modifiers"),
            body_freestanding = ui.find("Aimbot", "Anti Aim", "Angles", "Freestanding", "Body Freestanding"),
            fakelag = ui.find("Aimbot", "Anti Aim", "Fake Lag", "Enabled"),
            fakelag_limit = ui.find("Aimbot", "Anti Aim", "Fake Lag", "Limit"),
            fakelag_var = ui.find("Aimbot", "Anti Aim", "Fake Lag", "Variability"),
            leg_movement = ui.find("Aimbot", "Anti Aim", "Misc", "Leg Movement"),
            slow_walk = ui.find("Aimbot", "Anti Aim", "Misc", "Slow Walk"),
            fake_duck = ui.find("Aimbot", "Anti Aim", "Misc", "Fake Duck")
        },
        visuals = {
            thirdperson = ui.find("Visuals", "World", "Main", "Force Thirdperson"),
            remove_scope = ui.find("Visuals", "World", "Main", "Override Zoom", "Scope Overlay")
        },
        misc = {
            air_strafe = ui.find("Miscellaneous", "Main", "Movement", "Air Strafe"),
            fake_latency = ui.find("Miscellaneous", "Main", "Other", "Fake Latency")
        }
    }
}

local function lerp(a, b, t)
    return a + (b - a) * t
end

local function smooth_lerp(a, b, speed)
    local ft = math.min(globals.frametime, 0.1)
    local res = a + (b - a) * (ft * speed)
    if not (math.abs(b - res) >= 0.01) then
        return b
    end
    return res
end

local function clamp(val, min_v, max_v)
    return math.max(min_v, math.min(max_v, val))
end

local function to_ticks(time)
    return math.floor(time / globals.tickinterval + 0.5)
end
local function is_bind_active(ref)
    if not ref then return false end
    local binds = ui.get_binds()
    if not binds then return false end
    for _, b in pairs(binds) do
        if b.reference == ref and b.active then
            return true
        end
    end
    return false
end

local function get_ref_value(ref)
    if not ref then return nil end
    local ovr = ref.get_override and ref:get_override() or nil
    if ovr ~= nil then return ovr end
    return ref.get and ref:get() or nil
end

local function get_player_state(lp)
    if not lp or not lp:is_alive() then
        return "global"
    end
    local on_ground = bit.band(lp.m_fFlags, 1) == 1
    local crouched = lp.m_flDuckAmount > 0.5 or Core.refs.antiaim.fake_duck:get()
    local vel = lp.m_vecVelocity:length2d()

    if not on_ground then
        return crouched and "aircrouch" or "air"
    end
    if crouched then
        return "crouching"
    end
    if Core.refs.antiaim.slow_walk:get() then
        return "walking"
    end
    if vel > 5 then
        return "running"
    end
    return "standing"
end

local function draw_glass(x, y, w, h, accent, alpha, rounding)
    local r = rounding or 8
    local a = alpha or 255
    local p1 = vector(x, y)
    local p2 = vector(x + w, y + h)
    render.shadow(p1, p2, color(accent.r, accent.g, accent.b, math.max(0, a - 120)), 50, 0, r)
    render.rect(p1, p2, color(18, 20, 26, math.floor(175 * (a / 255))), r)
    render.blur(p1, p2, 0.7, a, r)
    render.rect_outline(p1, p2, color(accent.r, accent.g, accent.b, math.max(0, a - 140)), 1, r)
end

local function draw_shimmer(x, y, w, h, accent, alpha)
    local a = alpha or 255
    local phase = (globals.realtime * 0.7) % 1
    local cx = x + w * phase
    local half = w * 0.35
    local c_clear = color(accent.r, accent.g, accent.b, 0)
    local c_glow = color(accent.r, accent.g, accent.b, math.floor(200 * (a / 255)))
    local left = math.max(x, cx - half)
    local right = math.min(x + w, cx + half)
    if cx > left then
        render.gradient(vector(left, y), vector(cx, y + h), c_clear, c_glow, c_clear, c_glow)
    end
    if right > cx then
        render.gradient(vector(cx, y), vector(right, y + h), c_glow, c_clear, c_glow, c_clear)
    end
end

local DragSystem = {
    items = {},
    active_id = nil,
    block_input = false
}

function DragSystem:handle(id, pos, size)
    if not (ui.get_alpha() > 0) then
        self.active_id = nil
        self.block_input = false
        return pos
    end

    local mouse = ui.get_mouse_position()
    local down = common.is_button_down(1)
    local item = self.items[id]
    if not item then
        item = { dragging = false, offset = vector(0, 0) }
        self.items[id] = item
    end

    local hovered = mouse.x >= pos.x and not (mouse.x > pos.x + size.x) and mouse.y >= pos.y and not (mouse.y > pos.y + size.y)

    if down then
        if not item.dragging and hovered and self.active_id == nil then
            item.dragging = true
            item.offset = vector(mouse.x - pos.x, mouse.y - pos.y)
            self.active_id = id
        end
        if item.dragging and self.active_id == id then
            self.block_input = true
            local screen = render.screen_size()
            local nx = clamp(mouse.x - item.offset.x, 0, math.max(0, screen.x - size.x))
            local ny = clamp(mouse.y - item.offset.y, 0, math.max(0, screen.y - size.y))
            return vector(nx, ny)
        end
    else
        if item.dragging then
            item.dragging = false
            if self.active_id == id then
                self.active_id = nil
            end
            self.block_input = false
        end
    end

    return pos
end

local sidebar_anim = gradient.text_animate("apatia beta", 1.2, {
    color(110, 105, 175),
    color(195, 190, 255)
})

pui.sidebar(sidebar_anim:get_animated_text(), "sparkles")

local groups = {
    home = {
        banner = pui.create("Home", "apatia beta", 1),
        stats = pui.create("Home", "Statistics", 2)
    },
    antiaim = {
        nav = pui.create("Anti-Aim", "Section", 1),
        presets = pui.create("Anti-Aim", "Presets", 2),
        states = pui.create("Anti-Aim", "States", 1),
        hotkeys = pui.create("Anti-Aim", "Hotkeys", 1),
        builder = pui.create("Anti-Aim", "Builder", 2),
        other_l = pui.create("Anti-Aim", "Angles & Exploits", 1),
        other_r = pui.create("Anti-Aim", "Defensive & Mechanics", 2)
    },
    visuals = {
        hud = pui.create("Visuals", "HUD & Indicators", 1),
        world = pui.create("Visuals", "World & Effects", 2)
    },
    misc = {
        general = pui.create("Misc", "Movement & Utilities", 1),
        extras = pui.create("Misc", "Gameplay & Chat", 2)
    },
    configs = {
        main = pui.create("Configs", "Presets", 1)
    }
}

local Menu = {
    home = {},
    aa = {
        states = {}
    },
    visuals = {},
    misc = {},
    hidden = {}
}

local screen_init = render.screen_size()
Menu.hidden.wm_x = groups.home.banner:slider("wm_x", 0, 8000, 12)
Menu.hidden.wm_y = groups.home.banner:slider("wm_y", 0, 8000, 12)
Menu.hidden.kb_x = groups.home.banner:slider("kb_x", 0, 8000, 20)
Menu.hidden.kb_y = groups.home.banner:slider("kb_y", 0, 8000, math.floor(screen_init.y * 0.42))
Menu.hidden.ng_x = groups.home.banner:slider("ng_x", 0, 8000, math.floor(screen_init.x * 0.5 - 125))
Menu.hidden.ng_y = groups.home.banner:slider("ng_y", 0, 8000, math.floor(screen_init.y - 75))
Menu.hidden.ap_x = groups.home.banner:slider("ap_x", 0, 8000, math.floor(screen_init.x * 0.5 - 55))
Menu.hidden.ap_y = groups.home.banner:slider("ap_y", 0, 8000, math.floor(screen_init.y * 0.5 + 125))
Menu.hidden.ci_x = groups.home.banner:slider("ci_x", 0, 8000, math.floor(screen_init.x * 0.5))
Menu.hidden.ci_y = groups.home.banner:slider("ci_y", 0, 8000, math.floor(screen_init.y * 0.5 + 24))
Menu.hidden.logs_x = groups.home.banner:slider("logs_x", 0, 8000, math.floor(screen_init.x * 0.5))
Menu.hidden.logs_y = groups.home.banner:slider("logs_y", 0, 8000, 115)

for _, v in pairs(Menu.hidden) do
    v:visibility(false)
end

-- Home Tab
local placeholder_tex = render.load_image_rgba("\0\0\0\0", vector(1, 1))
Menu.home.banner_pic = groups.home.banner:texture(placeholder_tex, vector(260, 130))
Menu.home.banner_pic:visibility(false)

if http_ok and http and http.get then
    pcall(function()
        http.get("https://ibb.co", {}, {}, function(resp)
            local body = type(resp) == "table" and resp.body or resp
            if type(body) == "string" and #body > 0 then
                local loaded = render.load_image(body, vector(260, 130))
                if loaded then
                    Menu.home.banner_pic:set(loaded)
                    Menu.home.banner_pic:visibility(true)
                end
            end
        end)
    end)
end

Menu.home.title = groups.home.banner:label("\a9A96DBFF\f<sparkles>  \rWelcome to \a9A96DBFFapatia beta\r")
Menu.home.user_lbl = groups.home.banner:label("\a9A96DBFF\f<user>  \rUser: \aFFFFFFFF" .. common.get_username())

Menu.home.tg_btn = groups.home.banner:button("\a2AABEEFF\f<telegram>\r  Join Telegram", function()
    panorama.SteamOverlayAPI.OpenExternalBrowserURL("https://t.me")
end, true)

Menu.home.ds_btn = groups.home.banner:button("\a5865F2FF\f<discord>\r  Join Discord", function()
    panorama.SteamOverlayAPI.OpenExternalBrowserURL("https://discord.gg")
end, true)

-- Statistics
local stats_data = db.apatia_stats or { loads = 0, streak = 1, last_day = 0, kills = 0, deaths = 0, avoided = 0, time = 0 }
stats_data.kills = stats_data.kills or 0
stats_data.deaths = stats_data.deaths or 0
db.apatia_stats = stats_data

-- Match-only counters are intentionally separate from persistent profile totals.
-- They are updated from actual player_death events and reset when the map changes.
local match_stats = { kills = 0, deaths = 0, map = nil }
local function current_map_name()
    local ok, value = pcall(function() return globals.mapname end)
    if ok and type(value) == "function" then
        ok, value = pcall(value)
    end
    if ok and type(value) == "string" and value ~= "" then return value end
    return nil
end
match_stats.map = current_map_name()
local function reset_match_stats(new_map)
    match_stats.kills, match_stats.deaths = 0, 0
    match_stats.map = new_map or current_map_name()
end

stats_data.loads = (stats_data.loads or 0) + 1
local cur_day = math.floor(common.get_unixtime() / 86400)
if (stats_data.last_day or 0) == 0 then
    stats_data.streak = 1
elseif cur_day - stats_data.last_day == 1 then
    stats_data.streak = (stats_data.streak or 0) + 1
elseif cur_day - stats_data.last_day > 1 then
    stats_data.streak = 1
end
stats_data.last_day = cur_day

Menu.home.stat_loads = groups.home.stats:label("\v\f<loader>  \rLoads: \v" .. (stats_data.loads or 1))
Menu.home.stat_streak = groups.home.stats:label("\v\f<fire>   \rStreak: \v" .. (stats_data.streak or 1))
Menu.home.stat_kills = groups.home.stats:label("\v\f<skull>  \rKills: \v" .. (stats_data.kills or 0))
Menu.home.stat_avoided = groups.home.stats:label("\v\f<shield> \rAvoided Shots: \v" .. (stats_data.avoided or 0))
Menu.home.stat_time = groups.home.stats:label("\v\f<timer>  \rTime Spent: \v" .. string.format("%dh %dm", math.floor((stats_data.time or 0) / 60), (stats_data.time or 0) % 60))

-- Configs Tab (Full Menu Serializer + Custom Default)
-- Configs Tab (Compact)
local preset_storage = db.apatia_presets or {}
db.apatia_presets = preset_storage
preset_storage["7"] = nil
db.apatia_default_preset = nil

local DEFAULT_CFG = {
    ["Menu.aa.enable"] = true, ["Menu.aa.avoid_backstab"] = true, ["Menu.aa.fix_hs"] = true,
    ["Menu.aa.def_defl"] = true, ["Menu.aa.dd_side"] = "Alternate", ["Menu.aa.shot_react"] = true,
    ["Menu.aa.sh_conditions"] = { "Standing", "Crouched", "Air & Crouched", "Distance", "Knife / Taser" },
    ["Menu.aa.states.standing.override"] = true, ["Menu.aa.states.standing.yaw_mode"] = "L/R",
    ["Menu.aa.states.standing.yaw_left"] = -11, ["Menu.aa.states.standing.yaw_right"] = 11,
    ["Menu.aa.states.standing.modifier"] = "Offset", ["Menu.aa.states.standing.mod_offset"] = 22,
    ["Menu.aa.states.standing.body_mode"] = "Jitter", ["Menu.aa.states.standing.left_limit"] = 32,
    ["Menu.aa.states.standing.right_limit"] = 32, ["Menu.aa.states.standing.body_opts"] = { "Jitter" },
    ["Menu.aa.states.running.override"] = true, ["Menu.aa.states.running.yaw_mode"] = "L/R",
    ["Menu.aa.states.running.yaw_left"] = -7, ["Menu.aa.states.running.yaw_right"] = 7,
    ["Menu.aa.states.running.modifier"] = "Center", ["Menu.aa.states.running.mod_offset"] = 11,
    ["Menu.aa.states.running.body_mode"] = "Jitter", ["Menu.aa.states.running.left_limit"] = 10,
    ["Menu.aa.states.running.right_limit"] = 10, ["Menu.aa.states.running.body_opts"] = { "Randomize Jitter", "Anti Bruteforce" },
    ["Menu.aa.states.walking.override"] = true, ["Menu.aa.states.walking.yaw_mode"] = "L/R",
    ["Menu.aa.states.walking.yaw_left"] = -11, ["Menu.aa.states.walking.yaw_right"] = 11,
    ["Menu.aa.states.walking.modifier"] = "Offset", ["Menu.aa.states.walking.mod_offset"] = 5,
    ["Menu.aa.states.walking.body_mode"] = "Jitter", ["Menu.aa.states.walking.left_limit"] = 16,
    ["Menu.aa.states.walking.right_limit"] = 16,
    ["Menu.aa.states.air.override"] = true, ["Menu.aa.states.air.yaw_mode"] = "L/R",
    ["Menu.aa.states.air.yaw_left"] = -5, ["Menu.aa.states.air.yaw_right"] = 5,
    ["Menu.aa.states.air.modifier"] = "Center", ["Menu.aa.states.air.mod_offset"] = 5,
    ["Menu.visuals.island"] = false, ["Menu.visuals.watermark"] = false,
    ["Menu.visuals.center_ind"] = false, ["Menu.visuals.keybinds"] = false,
    ["Menu.visuals.aspect"] = true, ["Menu.visuals.asp_val"] = 66,
    ["Menu.visuals.log_mode"] = { "Console" },
    ["Menu.visuals.log_hit_col"] = { __col = true, r = 0, g = 150, b = 51, a = 255 },
    ["Menu.visuals.log_miss_col"] = { __col = true, r = 255, g = 0, b = 0, a = 255 },
    ["Menu.misc.clantag"] = true, ["Menu.misc.fast_ladder"] = true, ["Menu.misc.jumpscout"] = true,
    ["Menu.misc.no_fall"] = true, ["Menu.misc.super_toss"] = true, ["Menu.misc.trashtalk"] = true
}

preset_storage["Default"] = DEFAULT_CFG

local function walk_menu(fn, tbl, prefix)
    for k, v in pairs(tbl) do
        if k ~= "hidden" and k ~= "home" then
            local path = prefix .. "." .. tostring(k)
            if type(v) == "table" and v.get and v.set then fn(path, v)
            elseif type(v) == "table" then walk_menu(fn, v, path) end
        end
    end
end

local function serialize_menu()
    local out = {}
    walk_menu(function(p, v)
        local ok, val = pcall(function() return v:get() end)
        if ok and val ~= nil then
            out[p] = (type(val) == "userdata" and val.r) and { __col = true, r = val.r, g = val.g, b = val.b, a = val.a } or val
        end
    end, Menu, "Menu")
    return out
end

local function apply_menu_data(data)
    if type(data) ~= "table" then return end
    walk_menu(function(p, v)
        local s = data[p]
        if s ~= nil then pcall(function() v:set((type(s) == "table" and s.__col) and color(s.r, s.g, s.b, s.a) or s) end) end
    end, Menu, "Menu")
end

local function get_preset_names()
    local list = { "Default" }
    for name in pairs(preset_storage) do
        if name ~= "Default" then table.insert(list, name) end
    end
    return list
end

local pending_action = nil
Menu.home.preset_list = groups.configs.main:list("", get_preset_names())
Menu.home.preset_name = groups.configs.main:input("Preset Name", "")
Menu.hidden.confirm_visible = groups.configs.main:switch("Confirm State", false)
Menu.hidden.confirm_visible:visibility(false)

Menu.home.create_btn = groups.configs.main:button("\f<plus> Create", function()
    local name = Menu.home.preset_name:get()
    if not name or name == "" or name == "Default" then return end
    preset_storage[name] = serialize_menu()
    Menu.home.preset_list:update(get_preset_names())
    Menu.home.preset_name:set("")
end, true)

Menu.home.load_btn = groups.configs.main:button("\f<folder-open> Load", function()
    local sel = get_preset_names()[Menu.home.preset_list:get()]
    if sel and preset_storage[sel] then apply_menu_data(preset_storage[sel]) end
end, true)

Menu.home.save_btn = groups.configs.main:button("\f<floppy-disk> Save", function()
    local sel = get_preset_names()[Menu.home.preset_list:get()]
    if sel and sel ~= "Default" then pending_action = "save"; Menu.hidden.confirm_visible:set(true) end
end, true)

Menu.home.delete_btn = groups.configs.main:button("\aFF5555FF\f<trash> Delete", function()
    local sel = get_preset_names()[Menu.home.preset_list:get()]
    if sel and sel ~= "Default" then pending_action = "delete"; Menu.hidden.confirm_visible:set(true) end
end, true)

Menu.home.export_btn = groups.configs.main:button("\f<file-export> Export", function()
    clipboard.set(base64.encode(json.stringify(serialize_menu())))
end, true)

Menu.home.import_btn = groups.configs.main:button("\f<file-import> Import", function()
    local ok, parsed = pcall(function() return json.parse(base64.decode(clipboard.get())) end)
    if ok and type(parsed) == "table" then apply_menu_data(parsed) end
end, true)

Menu.home.cancel_btn = groups.configs.main:button("      \aFF4040FF✗\r Cancel      ", function()
    pending_action = nil; Menu.hidden.confirm_visible:set(false)
end, true):depend({ Menu.hidden.confirm_visible, true })

Menu.home.confirm_btn = groups.configs.main:button("      \v✓\r Confirm      ", function()
    local sel = get_preset_names()[Menu.home.preset_list:get()]
    if sel and sel ~= "Default" then
        if pending_action == "save" then preset_storage[sel] = serialize_menu()
        elseif pending_action == "delete" then
            preset_storage[sel] = nil
            Menu.home.preset_list:update(get_preset_names())
            Menu.home.preset_list:set(1)
        end
    end
    pending_action = nil; Menu.hidden.confirm_visible:set(false)
end, true):depend({ Menu.hidden.confirm_visible, true })

utils.execute_after(0.05, function()
    apply_menu_data(DEFAULT_CFG)
end)

-- ======================================================================
--  ANTI-AIM TAB (Presets | Builder + Hotkeys | Other)
-- ======================================================================
Menu.aa.enable = groups.antiaim.nav:switch("Enable Anti-Aim", true)
Menu.aa.tab = groups.antiaim.nav:combo("Section", { "Builder", "Presets", "Other" }):depend({ Menu.aa.enable, true })

local is_aa_presets = { { Menu.aa.enable, true }, { Menu.aa.tab, "Presets" } }
local is_aa_builder = { { Menu.aa.enable, true }, { Menu.aa.tab, "Builder" } }
local is_aa_other = { { Menu.aa.enable, true }, { Menu.aa.tab, "Other" } }

-- 1. Anti-Aim Presets (4 core presets)
local AA_PRESET_NAMES = {
    "Balanced Jitter",
    "Aggressive Jitter",
    "Maximum Unhittable",
    "Roll-Fix Safe"
}

Menu.aa.preset_sel = groups.antiaim.presets:combo("Built-in Preset", AA_PRESET_NAMES):depend(unpack(is_aa_presets))
Menu.aa.preset_roll_lock = groups.antiaim.presets:switch("Roll Lock Mode", false):depend(unpack(is_aa_presets))

local function apply_aa_preset()
    local p = Menu.aa.preset_sel:get()
    local rlock = Menu.aa.preset_roll_lock:get()

    Menu.aa.enable:set(true)
    Menu.aa.avoid_backstab:set(true)
    Menu.aa.sh_conditions:set({ "Standing", "Crouched", "Air & Crouched", "Distance", "Knife / Taser" })
    Menu.aa.on_use:set(true)
    Menu.aa.unhittable:set(true)
    Menu.aa.shot_react:set(true)
    Menu.aa.roll_lock:set(rlock)

    local g = Menu.aa.states.global
    g.yaw_mode:set("Delayed L/R")
    g.yaw_delay:set(3)
    g.body_yaw:set(true)
    g.body_opts:set({ "Avoid Overlap", "Jitter", "Randomize Jitter", "Anti Bruteforce" })

    if p == "Balanced Jitter" then
        g.yaw_left:set(-24)
        g.yaw_right:set(28)
        g.yaw_rand:set(6)
        g.modifier:set("Center")
        g.mod_offset:set(28)
        g.body_mode:set("Jitter")
        g.left_limit:set(58)
        g.right_limit:set(58)
        Menu.aa.ext_angles:set(not rlock)
        Menu.aa.ext_mode:set("When hittable")
        Menu.aa.ext_roll_mode:set("Jitter")
        Menu.aa.ext_roll:set(50)
        Menu.aa.side_yaw:set(false)
        Menu.aa.res_breaker:set(true)
    elseif p == "Aggressive Jitter" then
        g.yaw_left:set(-36)
        g.yaw_right:set(40)
        g.yaw_rand:set(10)
        g.modifier:set("Center")
        g.mod_offset:set(42)
        g.body_mode:set("Jitter")
        g.left_limit:set(60)
        g.right_limit:set(60)
        Menu.aa.ext_angles:set(not rlock)
        Menu.aa.ext_mode:set("DT off")
        Menu.aa.ext_roll_mode:set("Chaos")
        Menu.aa.ext_roll:set(85)
        Menu.aa.side_yaw:set(true)
        Menu.aa.res_breaker:set(true)
    elseif p == "Maximum Unhittable" then
        g.yaw_left:set(-42)
        g.yaw_right:set(46)
        g.yaw_rand:set(12)
        g.modifier:set("Center")
        g.mod_offset:set(54)
        g.body_mode:set("Jitter")
        g.left_limit:set(60)
        g.right_limit:set(60)
        Menu.aa.ext_angles:set(not rlock)
        Menu.aa.ext_mode:set("Always")
        Menu.aa.ext_roll_mode:set("Chaos")
        Menu.aa.ext_roll:set(90)
        Menu.aa.side_yaw:set(true)
        Menu.aa.nodt_lag:set(true)
        Menu.aa.ping_spike:set(true)
        Menu.aa.res_breaker:set(true)
    elseif p == "Roll-Fix Safe" then
        g.yaw_left:set(-32)
        g.yaw_right:set(36)
        g.yaw_rand:set(8)
        g.modifier:set("Center")
        g.mod_offset:set(36)
        g.body_mode:set("Jitter")
        g.left_limit:set(60)
        g.right_limit:set(60)
        Menu.aa.roll_lock:set(true)
        Menu.aa.ext_angles:set(true)
        Menu.aa.ext_mode:set("Always")
        Menu.aa.ext_fake:set(true)
        Menu.aa.side_yaw:set(true)
        Menu.aa.sw_random:set(true)
        Menu.aa.sw_angle:set(70)
        Menu.aa.sw_angle_max:set(90)
        Menu.aa.res_breaker:set(true)
    end

    print_raw("\a9A96DBFFapatia \aFFFFFFFF> Applied Anti-Aim preset " .. p)
    utils.console_exec("play ui\\beepclear")
end

Menu.aa.preset_apply = groups.antiaim.presets:button("\f<check> Apply Preset", apply_aa_preset, true):depend(unpack(is_aa_presets))

-- 2. Anti-Aim Builder & Hotkeys Group
Menu.aa.state_list = groups.antiaim.states:list("", Core.states):depend(unpack(is_aa_builder))

Menu.aa.freestanding = groups.antiaim.hotkeys:switch("Freestanding", false):depend(unpack(is_aa_builder))
local fs_gear = Menu.aa.freestanding:create()
Menu.aa.fs_disablers = fs_gear:selectable("Disable On", { "Air", "Air Crouch", "Crouching", "Manual" })
Menu.aa.fs_disable_mod = fs_gear:switch("Disable Yaw Modifiers", true)
Menu.aa.fs_body = fs_gear:switch("Body Freestanding", false)

Menu.aa.manual = groups.antiaim.hotkeys:combo("Manual Yaw", { "Disabled", "Left", "Right", "Back", "Forward" }):depend(unpack(is_aa_builder))
Menu.aa.on_use = groups.antiaim.hotkeys:switch("On Use AA", false):depend(unpack(is_aa_builder))

for idx, key in ipairs(Core.state_keys) do
    local s = {}
    if key ~= "global" then
        s.override = groups.antiaim.builder:switch("Override " .. Core.states[idx], false):depend({ Menu.aa.enable, true }, { Menu.aa.tab, "Builder" }, { Menu.aa.state_list, idx })
    end

    local cond = key == "global"
        and { { Menu.aa.enable, true }, { Menu.aa.tab, "Builder" }, { Menu.aa.state_list, idx } }
        or { { Menu.aa.enable, true }, { Menu.aa.tab, "Builder" }, { Menu.aa.state_list, idx }, { s.override, true } }

    s.yaw_mode = groups.antiaim.builder:combo("Yaw Mode", { "Static", "L/R", "Delayed L/R" }):depend(unpack(cond))
    local yaw_gear = s.yaw_mode:create()
    s.yaw_static = yaw_gear:slider("Offset", -180, 180, 0, 1, "°"):depend({ s.yaw_mode, "Static" })
    s.yaw_left = yaw_gear:slider("Left Offset", -180, 180, -24, 1, "°"):depend({ s.yaw_mode, function() return s.yaw_mode:get() ~= "Static" end })
    s.yaw_right = yaw_gear:slider("Right Offset", -180, 180, 28, 1, "°"):depend({ s.yaw_mode, function() return s.yaw_mode:get() ~= "Static" end })
    s.yaw_delay = yaw_gear:slider("Delay Ticks", 1, 16, 4, 1, "t"):depend({ s.yaw_mode, "Delayed L/R" })
    s.yaw_rand = yaw_gear:slider("Randomize", 0, 45, 0, 1, "°")

    s.modifier = groups.antiaim.builder:combo("Yaw Modifier", { "Disabled", "Center", "Offset", "Random", "Spin", "3-Way", "5-Way" }):depend(unpack(cond))
    local mod_gear = s.modifier:create()
    s.mod_offset = mod_gear:slider("Modifier Offset", -180, 180, 32, 1, "°"):depend({ s.modifier, function() return s.modifier:get() ~= "Disabled" end })

    s.body_yaw = groups.antiaim.builder:switch("Body Yaw", true):depend(unpack(cond))
    local body_gear = s.body_yaw:create()
    s.body_mode = body_gear:combo("Mode", { "Static", "Jitter", "Sway" })
    s.left_limit = body_gear:slider("Left Limit", 0, 60, 60, 1, "°")
    s.right_limit = body_gear:slider("Right Limit", 0, 60, 60, 1, "°")
    s.sway_speed = body_gear:slider("Sway Speed", 1, 30, 8, 1):depend({ s.body_mode, "Sway" })
    s.body_opts = body_gear:selectable("Options", { "Avoid Overlap", "Jitter", "Randomize Jitter", "Anti Bruteforce" })
    s.freestanding_body = body_gear:combo("Freestanding Body", { "Off", "Peek Fake", "Peek Real" })

    Menu.aa.states[key] = s
end

Menu.aa.sh_conditions = groups.antiaim.builder:selectable("Safe Head", {
    "Standing", "Crouched", "Air & Crouched", "Distance", "Knife / Taser"
}):depend(unpack(is_aa_builder))
-- 3. Anti-Aim Other Section
Menu.aa.unhittable = groups.antiaim.other_l:switch("Unhittable Exploit", false):depend(unpack(is_aa_other))
local unh_gear = Menu.aa.unhittable:create()
Menu.aa.unh_weapons = unh_gear:selectable("Enemy Weapons", { "Snipers", "Pistols" })
Menu.aa.unh_weapons:set({ "Snipers", "Pistols" })
Menu.aa.unh_air = unh_gear:switch("Only Moving or Air", false)
Menu.aa.unh_cd = unh_gear:slider("Cooldown", 2, 20, 5, 1, "x")

Menu.aa.ext_angles = groups.antiaim.other_l:switch("Extended Angles", false):depend(unpack(is_aa_other))
local ext_gear = Menu.aa.ext_angles:create()
Menu.aa.ext_mode = ext_gear:combo("Active", { "DT off", "Always", "When hittable" })
Menu.aa.ext_roll_mode = ext_gear:combo("Roll Mode", { "Static", "Jitter", "Sway", "Random", "Chaos", "Static switch" })
Menu.aa.ext_roll = ext_gear:slider("Roll Amount", 0, 90, 90, 1, "°")
Menu.aa.ext_roll_min = ext_gear:slider("Roll Min", 0, 90, 45, 1, "°")
Menu.aa.ext_speed = ext_gear:slider("Roll Speed", 1, 20, 4, 1)
Menu.aa.ext_pitch_mode = ext_gear:combo("Pitch Mode", { "Static", "Jitter", "Random", "Chaos" })
Menu.aa.ext_pitch = ext_gear:slider("Pitch 1", -180, 180, 89, 1, "°")
Menu.aa.ext_pitch2 = ext_gear:slider("Pitch 2", -180, 180, -89, 1, "°")
Menu.aa.ext_fake = ext_gear:switch("Max Fake", true)
Menu.aa.ext_flip = ext_gear:slider("Fake Flip", 1, 8, 2, 1, "t")
Menu.aa.ext_mod = ext_gear:slider("Modifier Offset", 0, 180, 70, 1, "°")

Menu.aa.roll_lock = groups.antiaim.other_l:switch("Roll Lock", false):depend(unpack(is_aa_other))

Menu.aa.side_yaw = groups.antiaim.other_l:switch("Side Yaw", false):depend(unpack(is_aa_other))
local sw_gear = Menu.aa.side_yaw:create()
Menu.aa.sw_states = sw_gear:selectable("States", { "walking", "running", "crouching", "standing", "air", "aircrouch" })
Menu.aa.sw_states:set({ "walking", "running", "crouching" })
Menu.aa.sw_mode = sw_gear:combo("Side", { "Negative", "Positive", "Switch", "Random" })
Menu.aa.sw_angle = sw_gear:slider("Angle", 45, 180, 90, 1, "°")
Menu.aa.sw_random = sw_gear:switch("Random Angle", false)
Menu.aa.sw_angle_max = sw_gear:slider("Angle Max", 45, 180, 90, 1, "°")
Menu.aa.sw_forward = sw_gear:slider("Forward Flick", 0, 50, 0, 1, "%")
Menu.aa.sw_delay = sw_gear:slider("Switch Delay", 1, 16, 5, 1, "t")
Menu.aa.sw_jitter = sw_gear:slider("Jitter", 0, 40, 0, 1, "°")
Menu.aa.sw_fake = sw_gear:switch("Fake Opposite", true)

Menu.aa.swk_anti = groups.antiaim.other_l:switch("Slow Walk Anti-Head", false):depend(unpack(is_aa_other))
local swk_gear = Menu.aa.swk_anti:create()
Menu.aa.swk_roll = swk_gear:slider("Roll Strength", 40, 90, 85, 1, "°")
Menu.aa.swk_pitch = swk_gear:combo("Pitch", { "Up/Down switch", "Chaos", "Static down", "Up" })
Menu.aa.swk_yaw = swk_gear:switch("Side Yaw", true)
Menu.aa.swk_fake = swk_gear:switch("Max Fake", true)

Menu.aa.res_breaker = groups.antiaim.other_l:switch("Resolver Breaker", false):depend(unpack(is_aa_other))
local rb_gear = Menu.aa.res_breaker:create()
Menu.aa.rb_min = rb_gear:slider("Fake Min", 5, 60, 18, 1, "°")
Menu.aa.rb_max = rb_gear:slider("Fake Max", 5, 60, 60, 1, "°")
Menu.aa.rb_phase = rb_gear:slider("Phase Length", 4, 64, 24, 1, "t")
Menu.aa.rb_spread = rb_gear:slider("Jitter Spread", 0, 60, 25, 1, "°")
Menu.aa.rb_choke = rb_gear:switch("Random Choke", true)
Menu.aa.rb_cmin = rb_gear:slider("Choke Min", 2, 14, 4, 1, "t")
Menu.aa.rb_cmax = rb_gear:slider("Choke Max", 2, 14, 14, 1, "t")

Menu.aa.animations = groups.antiaim.other_l:switch("Animations", false):depend(unpack(is_aa_other))
local anim_gear = Menu.aa.animations:create()
Menu.aa.anim_ground = anim_gear:combo("On Ground", { "Disabled", "Static", "Walking", "Jitter", "Kangaroo" })
Menu.aa.anim_air = anim_gear:combo("In Air", { "Disabled", "Static", "Walking", "Jitter", "Kangaroo" })
Menu.aa.anim_land = anim_gear:switch("0 Pitch on Land", false)
Menu.aa.anim_slow = anim_gear:switch("Sliding Slow Walk", false)
Menu.aa.anim_crouch = anim_gear:switch("Sliding Crouch", false)
Menu.aa.anim_quake = anim_gear:switch("Earthquake", false)
Menu.aa.anim_lean = anim_gear:slider("Move Lean", -1, 100, -1, 1)

Menu.aa.avoid_backstab = groups.antiaim.other_l:switch("Avoid Backstab", true):depend(unpack(is_aa_other))
Menu.aa.fix_hs = groups.antiaim.other_l:switch("Fix Hideshots", true):depend(unpack(is_aa_other))
Menu.aa.airlag = groups.antiaim.other_l:switch("Airlag Exploit", false):depend(unpack(is_aa_other))
Menu.aa.teleporter = groups.antiaim.other_l:switch("Teleporter Exploit", false):depend(unpack(is_aa_other))
Menu.aa.scoliosis = groups.antiaim.other_l:switch("Scoliosis Exploit", false):depend(unpack(is_aa_other))

Menu.aa.defensive = groups.antiaim.other_r:switch("Defensive AA", false):depend(unpack(is_aa_other))
local def_gear = Menu.aa.defensive:create()
Menu.aa.def_pitch_mode = def_gear:combo("Pitch Mode", { "Down", "Static", "Slow Switch", "Random" })
Menu.aa.def_pitch_static = def_gear:slider("Static Pitch", -89, 89, -89, 1, "°")
Menu.aa.def_pitch_up = def_gear:slider("Switch Up", -89, 89, -45, 1, "°")
Menu.aa.def_pitch_down = def_gear:slider("Switch Down", -89, 89, 89, 1, "°")
Menu.aa.def_pitch_delay = def_gear:slider("Switch Delay", 1, 14, 2, 1, "t")
Menu.aa.def_pitch_min = def_gear:slider("Random Min", -89, 89, -89, 1, "°")
Menu.aa.def_pitch_max = def_gear:slider("Random Max", -89, 89, 89, 1, "°")
Menu.aa.def_pitch_speed = def_gear:slider("Random Speed", 1, 9, 5, 1)
Menu.aa.def_yaw = def_gear:slider("Hidden Yaw", -180, 180, 90, 1, "°")
Menu.aa.def_invert = def_gear:switch("Invert Yaw", false)
Menu.aa.def_ticks = def_gear:slider("Force Ticks", 1, 8, 2, 1, "t")

Menu.aa.def_defl = groups.antiaim.other_r:switch("Defensive Deflection", true):depend(unpack(is_aa_other))
local dd_gear = Menu.aa.def_defl:create()
Menu.aa.dd_scale = dd_gear:slider("Deflection", 0, 100, 60, 1, "%")
Menu.aa.dd_max = dd_gear:slider("Max Yaw", 20, 180, 120, 1, "°")
Menu.aa.dd_side = dd_gear:combo("Side", { "Original", "Alternate", "Random", "Negative", "Positive" })
Menu.aa.dd_side:set("Alternate")
Menu.aa.dd_delay = dd_gear:slider("Side Delay", 1, 14, 4, 1, "t")

Menu.aa.def_choke = groups.antiaim.other_r:switch("Defensive Choke", false):depend(unpack(is_aa_other))
local dc_gear = Menu.aa.def_choke:create()
Menu.aa.dc_rand = dc_gear:switch("Randomize", false)
Menu.aa.dc_min = dc_gear:slider("Choke Min", 1, 22, 16, 1, "t")
Menu.aa.dc_max = dc_gear:slider("Choke Max", 1, 22, 16, 1, "t")

Menu.aa.shot_react = groups.antiaim.other_r:switch("Shot Reaction", true):depend(unpack(is_aa_other))
local sr_gear = Menu.aa.shot_react:create()
Menu.aa.sr_radius = sr_gear:slider("Trigger Radius", 30, 150, 70, 1, "u")
Menu.aa.sr_hold = sr_gear:slider("Arm Time", 8, 96, 32, 1, "t")
Menu.aa.sr_esc = sr_gear:slider("Escalate After", 1, 6, 2, 1)
Menu.aa.sr_sniper = sr_gear:switch("Sniper Alert", true)

Menu.aa.nodt_lag = groups.antiaim.other_r:switch("Lag Break", false):depend(unpack(is_aa_other))
local nd_gear = Menu.aa.nodt_lag:create()
Menu.aa.nd_only_off = nd_gear:switch("Only DT Off", true)
Menu.aa.nd_ground = nd_gear:switch("Ground Lag", true)
Menu.aa.nd_air = nd_gear:switch("Air Lag", true)
Menu.aa.nd_hittable = nd_gear:switch("Only When Hittable", true)
Menu.aa.nd_limit = nd_gear:slider("Lag Limit", 6, 17, 14, 1, "t")
Menu.aa.nd_speed = nd_gear:slider("Min Speed", 50, 250, 120, 1)
Menu.aa.nd_hold = nd_gear:slider("Hold", 2, 16, 8, 1, "t")
Menu.aa.nd_var = nd_gear:slider("Variance", 0, 100, 30, 1, "%")
Menu.aa.nd_cd = nd_gear:slider("Cooldown", 0, 32, 6, 1, "t")

Menu.aa.ping_spike = groups.antiaim.other_r:switch("Ping Spike", false):depend(unpack(is_aa_other))
local ps_gear = Menu.aa.ping_spike:create()
Menu.aa.ps_mode = ps_gear:combo("Active", { "When hittable", "While moving", "Always" })
Menu.aa.ps_amount = ps_gear:slider("Latency", 0, 200, 150, 1, "ms")
Menu.aa.ps_ramp = ps_gear:slider("Ramp", 5, 100, 25, 1, "ms")
Menu.aa.ps_hold = ps_gear:slider("Hold", 4, 64, 22, 1, "t")
Menu.aa.ps_only_off = ps_gear:switch("Only DT Off", true)

Menu.aa.walk_break = groups.antiaim.other_r:switch("Walk Break", false):depend(unpack(is_aa_other))
local wb_gear = Menu.aa.walk_break:create()
Menu.aa.wb_limit = wb_gear:slider("Max Lag", 8, 17, 17, 1, "t")
Menu.aa.wb_pattern = wb_gear:combo("Pattern", { "Max", "Random", "Max + burst" })
Menu.aa.wb_burst = wb_gear:slider("Burst Chance", 5, 50, 20, 1, "%")
Menu.aa.wb_speed = wb_gear:slider("Min Speed", 60, 250, 120, 1)
Menu.aa.wb_dt = wb_gear:switch("Release DT / HS", true)
Menu.aa.wb_wiggle = wb_gear:switch("Break Straight Line", true)
Menu.aa.wb_amp = wb_gear:slider("Wiggle Strength", 100, 450, 300, 1)
Menu.aa.wb_hud = wb_gear:switch("LC Indicator", true)

Menu.aa.rand_fl = groups.antiaim.other_r:switch("Random Fakelag", false):depend(unpack(is_aa_other))
local fl_gear = Menu.aa.rand_fl:create()
Menu.aa.fl_min = fl_gear:slider("Min Ticks", 1, 15, 2, 1, "t")
Menu.aa.fl_max = fl_gear:slider("Max Ticks", 1, 15, 14, 1, "t")

Menu.aa.telemetry = groups.antiaim.other_r:switch("AA Telemetry", false):depend(unpack(is_aa_other))
local tel_gear = Menu.aa.telemetry:create()
Menu.aa.tel_head = tel_gear:switch("Only Headshots", false)
Menu.aa.tel_panel = tel_gear:switch("On-Screen Summary", true)

Menu.aa.warmup_aa = groups.antiaim.other_r:switch("Modify on Warmup", false):depend(unpack(is_aa_other))
-- ======================================================================
--  VISUALS TAB
-- ======================================================================
Menu.visuals.island = groups.visuals.hud:switch("Dynamic Island", true)
Menu.visuals.watermark = groups.visuals.hud:switch("Watermark", true)
local wm_gear = Menu.visuals.watermark:create()
Menu.visuals.wm_style = wm_gear:combo("Style", { "Aethletic", "Compact", "Glass", "Desync" })
Menu.visuals.wm_grad1 = wm_gear:color_picker("Accent 1", color(154, 150, 219))
Menu.visuals.wm_grad2 = wm_gear:color_picker("Accent 2", color(220, 220, 255))
Menu.visuals.wm_padding = wm_gear:slider("Watermark Padding", -300, 300, 0, 1, "px")

Menu.visuals.center_ind = groups.visuals.hud:switch("Crosshair Indicator", true)
local ci_gear = Menu.visuals.center_ind:create()
Menu.visuals.ci_col = ci_gear:color_picker("Accent Color", color(154, 150, 219))
Menu.visuals.ci_glow = ci_gear:color_picker("Glow Color", color(154, 150, 219, 160))

Menu.visuals.keybinds = groups.visuals.hud:switch("Keybinds", true)
Menu.visuals.netgraph = groups.visuals.hud:switch("Net Graph", false)

Menu.visuals.side_ind = groups.visuals.hud:switch("Side Indicators", false)
local si_gear = Menu.visuals.side_ind:create()
Menu.visuals.si_items = si_gear:selectable("Elements", { "Double Tap", "Hide Shots", "Min Damage", "Hit Chance", "Safe Points", "Body Aim", "Fake Duck", "Ping", "Hit Ratio" })
Menu.visuals.si_items:set({ "Double Tap", "Hide Shots", "Min Damage", "Hit Chance", "Hit Ratio" })

Menu.visuals.arrows = groups.visuals.hud:switch("Manual Arrows", false)
local ar_gear = Menu.visuals.arrows:create()
Menu.visuals.ar_off = ar_gear:slider("Offset", 0, 200, 42, 1, "px")
Menu.visuals.ar_col = ar_gear:color_picker("Color", color(154, 150, 219, 255))

Menu.visuals.log_events = groups.visuals.hud:switch("Log Events", true)
local log_gear = Menu.visuals.log_events:create()
Menu.visuals.log_mode = log_gear:selectable("Output", { "Screen", "Console" })
Menu.visuals.log_mode:set({ "Screen", "Console" })
Menu.visuals.log_types = log_gear:selectable("Events", { "Aimbot", "Damage", "Purchase" })
Menu.visuals.log_types:set({ "Aimbot", "Damage", "Purchase" })
Menu.visuals.log_hit_col = log_gear:color_picker("Hit Color", color(154, 150, 219, 255))
Menu.visuals.log_miss_col = log_gear:color_picker("Miss Color", color(230, 85, 85, 255))

Menu.visuals.vel_warn = groups.visuals.hud:switch("Velocity Warning", false)
Menu.visuals.hit_marker = groups.visuals.hud:switch("Hit Marker", false)
local hm_gear = Menu.visuals.hit_marker:create()
Menu.visuals.hm_size = hm_gear:slider("Size", 2, 8, 4, 1, "px")
Menu.visuals.hm_thick = hm_gear:slider("Thickness", 1, 5, 2, 1, "px")
Menu.visuals.hm_col = hm_gear:color_picker("Color", color(154, 150, 219, 255))

Menu.visuals.hit_sound = groups.visuals.hud:switch("Hit Sound", false)
local hs_gear = Menu.visuals.hit_sound:create()
Menu.visuals.hs_mode = hs_gear:combo("Trigger", { "On Hit", "Only on Kill" })
Menu.visuals.hs_vol = hs_gear:slider("Volume", 10, 200, 150, 1, "%")
Menu.visuals.hs_snd = hs_gear:combo("Sound", {
    "ui\\beepclear.wav",
    "buttons\\arena_switch_press_02.wav",
    "physics\\metal\\metal_solid_impact_bullet2.wav",
    "resource\\warning.wav",
    "ui\\buttonclick.wav",
    "ui\\menu_accept.wav"
})

Menu.visuals.dmg_ind = groups.visuals.hud:switch("Damage Indicator", false)
local di_gear = Menu.visuals.dmg_ind:create()
Menu.visuals.di_font = di_gear:combo("Font", { "Small", "Pixel", "Bold" })
Menu.visuals.di_col = di_gear:color_picker("Color", color(255, 255, 255, 255))

-- World & Effects
Menu.visuals.scope = groups.visuals.world:switch("Better Scope Overlay", false)
local sc_gear = Menu.visuals.scope:create()
Menu.visuals.sc_len = sc_gear:slider("Length", 10, 250, 75, 1, "px")
Menu.visuals.sc_dist = sc_gear:slider("Gap", 0, 100, 12, 1, "px")
Menu.visuals.sc_inv = sc_gear:switch("Invert Gradient", false)
Menu.visuals.sc_col = sc_gear:color_picker("Color", color(154, 150, 219, 255))

Menu.visuals.aspect = groups.visuals.world:switch("Aspect Ratio", false)
local asp_gear = Menu.visuals.aspect:create()
Menu.visuals.asp_val = asp_gear:slider("Ratio", 50, 250, 133, 1, "%")

Menu.visuals.viewmodel = groups.visuals.world:switch("Viewmodel Changer", false)
local vm_gear = Menu.visuals.viewmodel:create()
Menu.visuals.vm_x = vm_gear:slider("X", -1000, 1000, 250, 1)
Menu.visuals.vm_y = vm_gear:slider("Y", -1000, 1000, 0, 1)
Menu.visuals.vm_z = vm_gear:slider("Z", -1000, 1000, -150, 1)
Menu.visuals.vm_fov = vm_gear:slider("FOV", 50, 110, 68, 1)
Menu.visuals.vm_cs2 = vm_gear:switch("CS2 Zoom", false)
Menu.visuals.vm_nobob = vm_gear:switch("Disable Bobbing", false)

Menu.visuals.grenade_rad = groups.visuals.world:switch("Grenade Radius", false)
local gr_gear = Menu.visuals.grenade_rad:create()
Menu.visuals.gr_molly = gr_gear:switch("Molotov", true)
Menu.visuals.gr_molly_col = gr_gear:color_picker("Molotov Color", color(255, 80, 40, 255))
Menu.visuals.gr_smoke = gr_gear:switch("Smoke", true)
Menu.visuals.gr_smoke_col = gr_gear:color_picker("Smoke Color", color(200, 200, 255, 255))

Menu.visuals.shaders = groups.visuals.world:switch("Shaders", false)
local shd_gear = Menu.visuals.shaders:create()
Menu.visuals.shd_bloom = shd_gear:slider("Bloom Scale", -1, 100, -1, 1)
Menu.visuals.shd_exp = shd_gear:slider("Auto Exposure", -1, 100, -1, 1)
Menu.visuals.shd_model = shd_gear:slider("Model Brightness", 0, 100, 0, 1)

Menu.visuals.vgui = groups.visuals.world:switch("VGui Color", false)
local vg_gear = Menu.visuals.vgui:create()
Menu.visuals.vgui_col = vg_gear:color_picker("Color", color(154, 150, 219, 255))

Menu.visuals.particles = groups.visuals.world:switch("Glow Particles", false)
local pt_gear = Menu.visuals.particles:create()
Menu.visuals.pt_amount = pt_gear:slider("Amount", 10, 160, 60, 1)
Menu.visuals.pt_size = pt_gear:slider("Size", 4, 40, 16, 1, "px")
Menu.visuals.pt_speed = pt_gear:slider("Speed", 1, 100, 30, 1, "%")
Menu.visuals.pt_radius = pt_gear:slider("Radius", 200, 1500, 700, 10, "u")
Menu.visuals.pt_col1 = pt_gear:color_picker("Color 1", color(120, 180, 255, 255))
Menu.visuals.pt_col2 = pt_gear:color_picker("Color 2", color(255, 140, 220, 255))
Menu.visuals.pt_twinkle = pt_gear:switch("Twinkle", true)
Menu.visuals.pt_core = pt_gear:switch("Bright Core", false)
Menu.visuals.pt_collide = pt_gear:switch("World Collision", true)
Menu.visuals.pt_minh = pt_gear:slider("Min Height", 5, 80, 15, 1, "u")
Menu.visuals.pt_maxh = pt_gear:slider("Max Height", 80, 600, 320, 5, "u")

Menu.visuals.fog = groups.visuals.world:switch("Fog", false)
local fg_gear = Menu.visuals.fog:create()
Menu.visuals.fg_density = fg_gear:slider("Density", 1, 100, 35, 1, "%")
Menu.visuals.fg_col = fg_gear:color_picker("Color", color(170, 190, 220, 255))
Menu.visuals.fg_speed = fg_gear:slider("Drift", 0, 100, 25, 1, "%")
Menu.visuals.fg_ground = fg_gear:switch("Ground Fog", true)
Menu.visuals.fg_haze = fg_gear:switch("Overall Haze", true)
Menu.visuals.fg_vignette = fg_gear:switch("Vignette", true)

Menu.visuals.keep_transp = groups.visuals.world:switch("Keep Model Transparency", false)
Menu.visuals.dis_radar = groups.visuals.world:switch("Disable Radar", false)
Menu.visuals.dyn_cam = groups.visuals.world:switch("Dynamic Camera", false)
Menu.visuals.ball_esp = groups.visuals.world:switch("de_dust Ball ESP", false)
-- ======================================================================
--  MISC TAB
-- ======================================================================
Menu.misc.ai_peek = groups.misc.general:switch("AI Peek", false)
local ap_gear = Menu.misc.ai_peek:create()
Menu.misc.ap_weapons = ap_gear:selectable("Weapons", { "SSG-08", "Deagle", "Revolver", "Pistols" })
Menu.misc.ap_weapons:set({ "SSG-08", "Deagle", "Revolver" })
Menu.misc.ap_hitboxes = ap_gear:selectable("Hitboxes", { "Head", "Chest", "Stomach", "Arms", "Legs" })
Menu.misc.ap_hitboxes:set({ "Head", "Chest", "Stomach" })
Menu.misc.ap_sim = ap_gear:slider("Simulation Steps", 5, 30, 16, 1)
Menu.misc.ap_rate = ap_gear:slider("Rate Limit", 0, 20, 4, 1)
Menu.misc.ap_range = ap_gear:slider("Max Range", 300, 3000, 1500, 50, "u")
Menu.misc.ap_retreat = ap_gear:slider("Retreat Timeout", 10, 120, 45, 1, "t")
Menu.misc.ap_hc = ap_gear:slider("Override Hitchance", 0, 100, 0, 1, "%")
Menu.misc.ap_unsafety = ap_gear:switch("Drop Safety on Peek", false)
Menu.misc.ap_visuals = ap_gear:switch("Draw Peek Point", true)
Menu.misc.ap_color = ap_gear:color_picker("Box Color", color(154, 150, 219, 255))

Menu.misc.jumpscout = groups.misc.general:switch("Jumpscout", false)
Menu.misc.super_toss = groups.misc.general:switch("Super Toss", false)
Menu.misc.fast_ladder = groups.misc.general:switch("Fast Ladder", false)
Menu.misc.edge_stop = groups.misc.general:switch("Quick Edge Stop", false)
Menu.misc.avoid_col = groups.misc.general:switch("Avoid Collisions", false)
Menu.misc.no_fall = groups.misc.general:switch("No Fall Damage", false)

Menu.misc.fake_latency = groups.misc.general:switch("Unlock Fake Latency", false)
Menu.misc.max_ticks = groups.misc.general:switch("Max User Process Ticks", false)
local mt_gear = Menu.misc.max_ticks:create()
Menu.misc.max_ticks_val = mt_gear:slider("Ticks", 8, 32, 16, 1, "t")

Menu.misc.fd_speed = groups.misc.general:switch("Unlock FD Speed", false)
Menu.misc.fd_freeze = groups.misc.general:switch("Fakeduck on Freezetime", false)

-- Gameplay & Chat
Menu.misc.clantag = groups.misc.extras:switch("Clantag", false)
local ct_gear = Menu.misc.clantag:create()
Menu.misc.ct_style = ct_gear:combo("Style", { "Default", "Typewriter" })

Menu.misc.trashtalk = groups.misc.extras:switch("Trash Talk", false)
local tt_gear = Menu.misc.trashtalk:create()
Menu.misc.tt_mode = tt_gear:combo("Mode", { "Mixed", "Classic", "Promo" })

Menu.misc.nickname = groups.misc.extras:switch("Nickname", false)
local nk_gear = Menu.misc.nickname:create()
Menu.misc.nk_mode = nk_gear:combo("Mode", { "Hidden Name Stealer", "ESP Nickname Breaker" })
Menu.misc.nk_delay = nk_gear:slider("Steal Delay", 1, 10, 2, 1, "s")

Menu.misc.teammates_aim = groups.misc.extras:switch("Teammates Aimbot", false)
Menu.misc.ball_aim = groups.misc.extras:switch("de_dust Ball Aimbot", false)

Menu.misc.fix_fps = groups.misc.extras:button("\f<wrench> Fix FPS Stutters", function()
    utils.console_exec("clear; cl_clearhinthistory; r_cleardecals; snd_async_flush")
    print_raw("\a9A96DBFFapatia \aFFFFFFFF> Cleared decals and audio cache")
end, true)

-- ======================================================================
--  ANTI-AIM ENGINE
-- ======================================================================
local AAEngine = {
    flip = false,
    last_flip_tick = 0,
    cyc = 0,
    cyc_new = true,
    ground_ticks = 0,
    hurt_tick = 0,
    okak_tick = 0,
    unh_next = 0,
    unh_hits = 0,
    react_until = 0,
    react_count = 0,
    react_last = 0,
    sw_sign = 1,
    sw_next = 0,
    sw_ang = nil,
    sw_fwd = false,
    sw_fwd_next = 0,
    ext_roll_sign = 1,
    ext_roll_next = 0,
    ext_pitch_cur = 89,
    ext_pitch_next = 0,
    ext_hold_until = 0,
    ext_cool_until = 0,
    ec = {},
    nd_hold_until = 0,
    nd_cool_until = 0,
    ps_cur = 0,
    ps_hold_until = 0,
    ps_cool_until = 0,
    rb_phase = "mirror",
    rb_left = 0,
    rb_side = false,
    rb_force = false,
    rb_vals = {},
    wb_active = false,
    wb_cur = 17,
    wb_last = nil,
    wb_dist = 0,
    wb_sign = 1,
    wb_flip_at = 0,
    defl_next = 0,
    defl_sign = 1,
    def_switch_next = 0,
    def_switch_state = false,
    def_rand_tick = 0,
    def_rand_pitch = 89,
    snap = { layer = "builder", flags = "", state = "global", speed = 0, choke = 0, dt = "off", hidden = "-" },
    tel = { hits = 0, heads = 0, by_layer = {} }
}
local anim_layer_t = ffi.typeof([[
    struct {
        float  m_flLayerAnimtime;
        float  m_flLayerFadeOuttime;
        void  *m_pDispatchedStudioHdr;
        int    m_nDispatchedSrc;
        int    m_nDispatchedDst;
        int    m_nOrder;
        int    m_nSequence;
        float  m_flPrevCycle;
        float  m_flWeight;
        float  m_flWeightDeltaRate;
        float  m_flPlaybackRate;
        float  m_flCycle;
        int    m_pOwner;
        int    m_nInvalidatePhysicsBits;
    } **
]])

function AAEngine:get_active_state_cfg(lp)
    local hk_on = Menu.aa.enable:get()
    local fs_on = hk_on and Menu.aa.freestanding:get()
    local man_dir = hk_on and Menu.aa.manual:get() or "Disabled"

    if fs_on and Menu.aa.states.freestanding.override:get() then
        return Menu.aa.states.freestanding, "freestanding"
    end
    if man_dir ~= "Disabled" and Menu.aa.states.manual.override:get() then
        return Menu.aa.states.manual, "manual"
    end

    local st = get_player_state(lp)
    if st ~= "global" and Menu.aa.states[st] and Menu.aa.states[st].override:get() then
        return Menu.aa.states[st], st
    end
    return Menu.aa.states.global, "global"
end

function AAEngine:is_hittable(lp)
    local tick = globals.tickcount
    if not (tick >= self.react_until) then return true end
    local head = lp:get_hitbox_position(4)
    if not head then return false end

    for _, en in ipairs(entity.get_players(true)) do
        if en:is_alive() and not en:is_dormant() then
            local w = en:get_player_weapon()
            local info = w and w:get_weapon_info()
            if info then
                if Menu.aa.shot_react:get() and Menu.aa.sr_sniper:get() and info.weapon_type == 5 then
                    local eye = en:get_eye_position()
                    if eye and utils.trace_line(eye, head, en).fraction > 0.95 then
                        return true
                    end
                end
                local w_ok = (info.weapon_type == 5 and Menu.aa.unh_weapons:get("Snipers")) or (info.weapon_type == 1 and Menu.aa.unh_weapons:get("Pistols"))
                if w_ok and w:get_weapon_reload() == -1 then
                    local res = en:get_resource()
                    local en_head = en:get_hitbox_position(4)
                    if res and en_head then
                        local ticks = math.max(5, to_ticks(res.m_iPing * (not (res.m_iPing > 10) and 2 or 1.75) / 1000))
                        local v = lp.m_vecVelocity
                        local pred = vector(head.x + v.x * globals.tickinterval * ticks, head.y + v.y * globals.tickinterval * ticks, head.z)
                        local dmg, tr = utils.trace_bullet(en, en_head, pred)
                        if dmg and dmg > 0 and tr and tr.entity and tr.entity:get_classname() ~= "CWorld" then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

function AAEngine:check_safe_head(lp)
    if not Menu.aa.enable:get() then return false end
    local threat = entity.get_threat()
    local wpn = lp:get_player_weapon()
    if not threat or not wpn then return false end

    local cn = wpn:get_classname()
    local is_knife = cn == "CKnife"
    local is_taser = cn == "CWeaponTaser"
    local on_ground = bit.band(lp.m_fFlags, 1) == 1
    local crouched = lp.m_flDuckAmount > 0.5
    local moving = lp.m_vecVelocity:length2d() > 5
    local d = threat:get_origin() - lp:get_origin()
    local height = -d.z
    local dist2 = d:length2dsqr()
    local cond = nil

    if on_ground then
        if (not moving or crouched) and height >= 10 and dist2 > 1000000 then cond = "Distance"
        elseif crouched and height >= 48 then cond = "Crouched"
        elseif not moving and height >= 24 then cond = "Standing" end
    elseif crouched then
        if (is_taser and height > -20 and not (dist2 >= 250000)) or (is_knife and height > -100) then
            cond = "Knife / Taser"
        elseif height > 130 then
            cond = "Air & Crouched"
        end
    end

    return cond ~= nil and Menu.aa.sh_conditions:get(cond)
end

function AAEngine:check_on_use(lp, cmd)
    if not (Menu.aa.enable:get() and Menu.aa.on_use:get() and cmd.in_use) then return false end
    if lp.m_bIsDefusing or lp.m_bIsGrabbingHostage then return false end
    local wpn = lp:get_player_weapon()
    if not wpn then return false end
    local info = wpn:get_weapon_info()
    if lp.m_bInBombZone and info and info.idx == 49 then return false end
    if lp.m_iTeamNum == 3 and cmd.view_angles.x > 25 then
        for _, bomb in ipairs(entity.get_entities("CPlantedC4") or {}) do
            if not ((bomb:get_origin() - lp:get_origin()):lengthsqr() >= 3844) then return false end
        end
    end
    local eye = lp:get_eye_position()
    local fwd = vector():angles(render.camera_angles())
    local tr = utils.trace_line(eye, eye + fwd * 128, lp)
    if tr.fraction ~= 1 and tr.entity then
        local cn = tr.entity:get_classname()
        return cn == "CWorld" or cn == "CFuncBrush" or cn == "CCSPlayer"
    end
    return true
end

function AAEngine:run_animations(lp)
    if not Menu.aa.animations:get() then
        Core.refs.antiaim.leg_movement:override()
        return
    end
    local g = Menu.aa.anim_ground:get()
    if g == "Static" then
        lp.m_flPoseParameter = 1
        Core.refs.antiaim.leg_movement:override("Sliding")
    elseif g == "Jitter" then
        if globals.tickcount % 4 > 1 then
            lp.m_flPoseParameter = 1
            lp.m_flPoseParameter = 1
        end
        Core.refs.antiaim.leg_movement:override("Sliding")
    elseif g == "Walking" then
        lp.m_flPoseParameter = 0
        Core.refs.antiaim.leg_movement:override("Walking")
    elseif g == "Kangaroo" then
        lp.m_flPoseParameter = utils.random_float(0, 1)
        Core.refs.antiaim.leg_movement:override("Sliding")
    else
        Core.refs.antiaim.leg_movement:override()
    end

    local ok, layers = pcall(function()
        return ffi.cast(anim_layer_t, ffi.cast("uintptr_t", lp) + 10640)
    end)

    local a = Menu.aa.anim_air:get()
    if a == "Static" then
        lp.m_flPoseParameter = 1
    elseif a == "Jitter" then
        lp.m_flPoseParameter = globals.tickcount % 4 > 1 and 1 or 0
    elseif a == "Kangaroo" then
        lp.m_flPoseParameter = utils.random_float(0.1, 1)
    elseif a == "Walking" and ok and layers and layers then
        layers.m_flWeight = 1
    end

    if Menu.aa.anim_land:get() then
        local st = lp:get_anim_state()
        if st and st.landing then lp.m_flPoseParameter = 0.5 end
    end
    if Menu.aa.anim_slow:get() then lp.m_flPoseParameter = 0 end
    if Menu.aa.anim_crouch:get() then lp.m_flPoseParameter = 0 end

    if ok and layers and layers then
        if Menu.aa.anim_quake:get() then
            layers.m_flWeight = utils.random_float(0, 1)
        elseif Menu.aa.anim_lean:get() ~= -1 then
            layers.m_flWeight = Menu.aa.anim_lean:get() * 0.01
        end
    end
end
function AAEngine:reset()
    local r = Core.refs.antiaim
    r.enabled:override()
    r.pitch:override()
    r.yaw_base:override()
    r.yaw_offset:override()
    r.modifier:override()
    r.modifier_offset:override()
    r.body_yaw:override()
    r.inverter:override()
    r.left_limit:override()
    r.right_limit:override()
    r.body_options:override()
    r.freestanding_desync:override()
    r.extended_angles:override()
    r.extended_pitch:override()
    r.extended_roll:override()
    r.freestanding:override()
    r.disable_yaw_mod:override()
    r.body_freestanding:override()
    r.fakelag:override()
    r.fakelag_limit:override()
    r.fakelag_var:override()
    r.fake_duck:override()
    r.hidden:override()
    r.avoid_backstab:override()
    Core.refs.rage.doubletap:override()
    Core.refs.rage.doubletap_lag:override()
    Core.refs.rage.doubletap_tp:override()
    Core.refs.rage.doubletap_fl:override()
    Core.refs.rage.hideshots:override()
    Core.refs.rage.hideshots_opts:override()
    rage.exploit:allow_charge(true)
end

function AAEngine:createmove(cmd)
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then
        self:reset()
        self.rb_force = false
        self.sw_fwd = false
        self.react_until = 0
        return
    end

    if not Menu.aa.enable:get() then
        self:reset()
        return
    end

    local r = Core.refs.antiaim
    local tick = globals.tickcount
    local on_ground = bit.band(lp.m_fFlags, 1) == 1
    self.ground_ticks = on_ground and (self.ground_ticks + 1) or 0

    if globals.choked_commands == 0 then
        self.cyc = self.cyc + 1
        self.cyc_new = true
    else
        self.cyc_new = false
    end

    r.enabled:override(true)
    r.avoid_backstab:override(Menu.aa.avoid_backstab:get())

    if Menu.aa.scoliosis:get() then
        cvar.sv_maxusrcmdprocessticks:int(0)
        r.yaw_offset:override(0)
        r.yaw_base:override("At Target")
        r.fakelag:override(false)
        Core.refs.rage.hideshots:override(false)
        Core.refs.rage.doubletap:override(false)
        r.body_yaw:override(false)
        r.modifier:override("Disabled")
        if not (cmd.choked_commands >= 15) then cmd.send_packet = false end
        r.fake_duck:override(cmd.choked_commands > 1 and not (cmd.choked_commands >= 14))
        return
    elseif Menu.aa.airlag:get() then
        r.fake_duck:override(false)
        cmd.force_defensive = false
        r.fakelag_limit:override(17)
        Core.refs.rage.doubletap:override(true)
        Core.refs.rage.doubletap_tp:override(false)
        Core.refs.rage.doubletap_fl:override(1)
        r.fakelag_var:override(0)
        r.body_yaw:override(false)
        Core.refs.rage.hideshots:override(false)
        Core.refs.rage.doubletap_lag:override("On Peek")
        local st = get_player_state(lp)
        if st == "air" or st == "aircrouch" then
            if tick % 2 ~= 1 then
                cvar.sv_maxusrcmdprocessticks:int(19)
                r.fake_duck:override(false)
            else
                cvar.sv_maxusrcmdprocessticks:int(16)
                r.fake_duck:override(true)
            end
        end
        return
    elseif Menu.aa.teleporter:get() then
        Core.refs.rage.doubletap_lag:override("On Peek")
        Core.refs.rage.doubletap:override(true)
        Core.refs.rage.doubletap_tp:override(false)
        Core.refs.rage.doubletap_fl:override(1)
        r.fakelag_var:override(0)
        r.body_yaw:override(false)
        cvar.sv_maxusrcmdprocessticks:int(19)
        local st = get_player_state(lp)
        if st == "air" or st == "aircrouch" then
            if tick % 4 ~= 0 then
                rage.exploit:allow_defensive(true)
                rage.exploit:allow_charge(true)
                rage.exploit:force_charge()
                cmd.force_defensive = true
            else
                rage.exploit:allow_defensive(false)
                rage.exploit:force_teleport()
                rage.exploit:allow_charge(false)
                cmd.force_defensive = false
            end
        end
        return
    end

    if Menu.aa.fix_hs:get() and get_ref_value(Core.refs.rage.hideshots) and not get_ref_value(Core.refs.rage.doubletap) then
        r.fakelag_limit:override(1)
    elseif Menu.aa.rand_fl:get() then
        local lo = math.min(Menu.aa.fl_min:get(), Menu.aa.fl_max:get())
        local hi = math.max(Menu.aa.fl_min:get(), Menu.aa.fl_max:get())
        r.fakelag_limit:override(utils.random_int(lo, hi))
    else
        r.fakelag_limit:override()
    end

    local gr = entity.get_game_rules()
    local special = true
    local layer = "builder"

    if Menu.aa.warmup_aa:get() and gr and gr.m_bWarmupPeriod then
        local spin = (tick * 8) % 360
        if spin > 180 then spin = spin - 360 end
        r.pitch:override("Disabled")
        r.yaw_base:override("At Target")
        r.yaw_offset:override(spin)
        r.modifier:override("Disabled")
        r.body_yaw:override(false)
        r.freestanding:override(false)
        r.hidden:override(false)
        cmd.force_defensive = false
        layer = "warmup"
    elseif self:check_on_use(lp, cmd) then
        r.pitch:override("Disabled")
        r.yaw_base:override("Local View")
        r.yaw_offset:override(180)
        r.modifier:override("Disabled")
        r.body_yaw:override(false)
        r.freestanding:override(false)
        r.hidden:override(false)
        cmd.in_use = false
        cmd.force_defensive = false
        layer = "on-use"
    elseif self:check_safe_head(lp) then
        r.pitch:override("Down")
        r.yaw_base:override("At Target")
        r.yaw_offset:override(0)
        r.modifier:override("Disabled")
        r.body_yaw:override(false)
        r.freestanding:override(false)
        r.hidden:override(false)
        cmd.force_defensive = false
        layer = "safehead"
    else
        special = false
        local cfg = self:get_active_state_cfg(lp)
        local hk_on = Menu.aa.enable:get()
        local man_dir = hk_on and Menu.aa.manual:get() or "Disabled"
        local fs_on = hk_on and Menu.aa.freestanding:get() or false
        local cur_st = get_player_state(lp)

        if (cur_st == "air" and Menu.aa.fs_disablers:get("Air"))
            or (cur_st == "aircrouch" and Menu.aa.fs_disablers:get("Air Crouch"))
            or (cur_st == "crouching" and Menu.aa.fs_disablers:get("Crouching"))
            or (man_dir ~= "Disabled" and Menu.aa.fs_disablers:get("Manual")) then
            fs_on = false
        end

        r.freestanding:override(fs_on)
        r.disable_yaw_mod:override(Menu.aa.fs_disable_mod:get())
        r.body_freestanding:override(Menu.aa.fs_body:get())
        r.pitch:override("Down")

        if man_dir ~= "Disabled" then
            r.yaw_base:override("Local View")
            local m_off = 0
            if man_dir == "Left" then m_off = -90
            elseif man_dir == "Right" then m_off = 90
            elseif man_dir == "Forward" then m_off = 180 end
            r.yaw_offset:override(m_off)
        else
            r.yaw_base:override("At Target")
            local ymode = cfg.yaw_mode:get()
            local base_off = 0
            if ymode == "Static" then
                base_off = cfg.yaw_static:get()
            elseif ymode == "L/R" then
                if self.cyc_new then self.flip = not self.flip end
                base_off = self.flip and cfg.yaw_right:get() or cfg.yaw_left:get()
            else
                if tick >= self.last_flip_tick + cfg.yaw_delay:get() then
                    self.flip = not self.flip
                    self.last_flip_tick = tick
                end
                base_off = self.flip and cfg.yaw_right:get() or cfg.yaw_left:get()
            end
            local rnd = cfg.yaw_rand:get()
            if rnd > 0 then
                base_off = base_off + utils.random_int(-rnd, rnd)
            end
            r.yaw_offset:override(clamp(base_off, -180, 180))
        end

        local mod = cfg.modifier:get()
        r.modifier:override(mod)
        if mod ~= "Disabled" then
            r.modifier_offset:override(cfg.mod_offset:get())
        end

        if cfg.body_yaw:get() then
            r.body_yaw:override(true)
            local bmode = cfg.body_mode:get()
            local opts = {}
            for _, o in ipairs({ "Avoid Overlap", "Jitter", "Randomize Jitter", "Anti Bruteforce" }) do
                if cfg.body_opts:get(o) then table.insert(opts, o) end
            end
            r.body_options:override(opts)
            r.freestanding_desync:override(cfg.freestanding_body:get())
            if bmode == "Sway" then
                local sv = 60 * math.sin(globals.realtime * cfg.sway_speed:get())
                r.left_limit:override(math.abs(sv))
                r.right_limit:override(math.abs(sv))
                r.inverter:override(not (sv >= 0))
            else
                r.left_limit:override(cfg.left_limit:get())
                r.right_limit:override(cfg.right_limit:get())
                if bmode == "Jitter" and self.cyc_new then
                    r.inverter:override(self.flip)
                end
            end
        else
            r.body_yaw:override(false)
        end
    end
    -- Defensive AA
    if Menu.aa.defensive:get() and not special then
        r.hidden:override(true)
        local pmode = Menu.aa.def_pitch_mode:get()
        local fp = 89
        if pmode == "Static" then
            fp = Menu.aa.def_pitch_static:get()
        elseif pmode == "Slow Switch" then
            if tick >= self.def_switch_next then
                self.def_switch_state = not self.def_switch_state
                self.def_switch_next = tick + Menu.aa.def_pitch_delay:get()
            end
            fp = self.def_switch_state and Menu.aa.def_pitch_up:get() or Menu.aa.def_pitch_down:get()
        elseif pmode == "Random" then
            local spd = math.max(1, 10 - Menu.aa.def_pitch_speed:get())
            if tick >= self.def_rand_tick + spd then
                self.def_rand_tick = tick
                self.def_rand_pitch = utils.random_int(Menu.aa.def_pitch_min:get(), Menu.aa.def_pitch_max:get())
            end
            fp = self.def_rand_pitch
        end
        local fy = Menu.aa.def_yaw:get()
        if Menu.aa.def_invert:get() then fy = -fy end
        if Menu.aa.def_defl:get() then
            fy = clamp(fy * (Menu.aa.dd_scale:get() / 100), -Menu.aa.dd_max:get(), Menu.aa.dd_max:get())
            local dside = Menu.aa.dd_side:get()
            if dside == "Alternate" and tick >= self.defl_next then
                self.defl_sign = -self.defl_sign
                self.defl_next = tick + Menu.aa.dd_delay:get()
                fy = fy * self.defl_sign
            elseif dside == "Random" and tick >= self.defl_next then
                self.defl_sign = utils.random_int(0, 1) == 0 and -1 or 1
                self.defl_next = tick + Menu.aa.dd_delay:get()
                fy = fy * self.defl_sign
            elseif dside == "Negative" then
                fy = -math.abs(fy)
            elseif dside == "Positive" then
                fy = math.abs(fy)
            end
        end
        rage.antiaim:override_hidden_pitch(fp)
        rage.antiaim:override_hidden_yaw_offset(fy)
        local dticks = Menu.aa.def_ticks:get()
        if Menu.aa.def_choke:get() then
            local lo = math.min(Menu.aa.dc_min:get(), Menu.aa.dc_max:get())
            local hi = math.max(Menu.aa.dc_min:get(), Menu.aa.dc_max:get())
            dticks = Menu.aa.dc_rand:get() and utils.random_int(lo, hi) or lo
        end
        cmd.force_defensive = cmd.command_number % math.max(1, dticks) == 0
    else
        r.hidden:override(false)
    end

    -- Side Yaw, Extended Angles, Slow Walk Anti-Head, Resolver Breaker
    local flags = {}
    local cur_st = get_player_state(lp)
    local man_dir = Menu.aa.enable:get() and Menu.aa.manual:get() or "Disabled"
    local side_active = false

    if not special and Menu.aa.side_yaw:get() and man_dir == "Disabled" and Menu.aa.sw_states:get(cur_st) then
        local smode = Menu.aa.sw_mode:get()
        if smode == "Negative" then self.sw_sign = -1
        elseif smode == "Positive" then self.sw_sign = 1
        elseif self.cyc >= self.sw_next then
            self.sw_sign = smode == "Switch" and -self.sw_sign or (utils.random_int(0, 1) == 0 and -1 or 1)
            self.sw_next = self.cyc + Menu.aa.sw_delay:get()
        end
        if self.cyc_new or self.sw_ang == nil then
            local lo = Menu.aa.sw_angle:get()
            local hi = Menu.aa.sw_angle_max:get()
            self.sw_ang = Menu.aa.sw_random:get() and utils.random_int(math.min(lo, hi), math.max(lo, hi)) or lo
        end
        local fwd_ch = Menu.aa.sw_forward:get()
        if fwd_ch > 0 and self.cyc >= self.sw_fwd_next then
            self.sw_fwd = not (utils.random_int(1, 100) > fwd_ch)
            self.sw_fwd_next = self.cyc + math.max(1, Menu.aa.sw_delay:get())
        elseif fwd_ch == 0 then
            self.sw_fwd = false
        end
        r.yaw_offset:override(self.sw_fwd and 180 or (self.sw_sign * self.sw_ang))
        local sjit = Menu.aa.sw_jitter:get()
        if sjit > 0 then
            r.modifier:override("Center")
            r.modifier_offset:override(sjit)
        end
        if Menu.aa.sw_fake:get() then
            r.body_yaw:override(true)
            r.left_limit:override(60)
            r.right_limit:override(60)
            r.inverter:override(self.sw_sign > 0)
        end
        side_active = true
        table.insert(flags, "side")
    end

    if not special and Menu.aa.ext_angles:get() then
        local emode = Menu.aa.ext_mode:get()
        local active = emode == "Always" or (emode == "DT off" and not get_ref_value(Core.refs.rage.doubletap))
        if emode == "When hittable" then
            if tick >= self.ext_cool_until and tick >= self.ext_hold_until and self:is_hittable(lp) then
                self.ext_hold_until = tick + 10
                self.ext_cool_until = self.ext_hold_until + 4
            end
            active = not (tick >= self.ext_hold_until)
        end
        if active then
            if self.cyc_new or self.ec.roll == nil then
                local amt = Menu.aa.ext_roll:get()
                local rm = Menu.aa.ext_roll_mode:get()
                local spd = math.max(1, Menu.aa.ext_speed:get())
                local roll = amt
                if rm == "Jitter" then roll = (math.floor(self.cyc / spd) % 2 == 0) and amt or -amt
                elseif rm == "Sway" then roll = amt * math.sin(self.cyc * spd * 0.35)
                elseif rm == "Chaos" then
                    if self.cyc >= self.ext_roll_next then
                        self.ext_roll_sign = utils.random_int(0, 1) == 0 and -1 or 1
                        self.ext_roll_next = self.cyc + utils.random_int(1, 2)
                    end
                    roll = utils.random_int(math.min(Menu.aa.ext_roll_min:get(), amt), amt) * self.ext_roll_sign
                elseif rm == "Random" then roll = utils.random_int(-amt, amt) end

                local pm = Menu.aa.ext_pitch_mode:get()
                local pitch = Menu.aa.ext_pitch:get()
                if pm == "Jitter" then pitch = (self.cyc % 2 == 0) and Menu.aa.ext_pitch:get() or Menu.aa.ext_pitch2:get()
                elseif pm == "Chaos" then
                    local bp = { 89, -89, 180, 0, 60, -60, -180 }
                    if self.cyc >= self.ext_pitch_next then
                        self.ext_pitch_cur = bp[utils.random_int(1, #bp)]
                        self.ext_pitch_next = self.cyc + utils.random_int(1, 2)
                    end
                    pitch = self.ext_pitch_cur
                elseif pm == "Random" then pitch = utils.random_int(-180, 180) end

                self.ec.roll = math.floor(roll + 0.5)
                self.ec.pitch = pitch
                self.ec.inv = (math.floor(self.cyc / math.max(1, Menu.aa.ext_flip:get())) % 2) == 0
            end
            if not Menu.aa.roll_lock:get() then
                r.extended_angles:override(true)
                r.extended_roll:override(self.ec.roll)
                r.extended_pitch:override(self.ec.pitch)
            end
            if Menu.aa.ext_fake:get() and not side_active then
                r.body_yaw:override(true)
                r.left_limit:override(60)
                r.right_limit:override(60)
                r.inverter:override(self.ec.inv)
                r.modifier:override("Center")
                r.modifier_offset:override(Menu.aa.ext_mod:get())
            end
            table.insert(flags, "ext")
        end
    end

    if not special and Menu.aa.swk_anti:get() and cur_st == "walking" and man_dir == "Disabled" then
        local sgn = utils.random_int(0, 1) == 0 and -1 or 1
        if not Menu.aa.roll_lock:get() then
            r.extended_angles:override(true)
            r.extended_roll:override(utils.random_int(Menu.aa.swk_roll:get(), 90) * sgn)
            local pm = Menu.aa.swk_pitch:get()
            local wp = pm == "Up/Down switch" and (sgn > 0 and 89 or -89) or (pm == "Static down" and 89 or (pm == "Up" and -89 or ({ 89, -89, 0, 180 })[utils.random_int(1, 4)]))
            r.extended_pitch:override(wp)
        end
        if Menu.aa.swk_yaw:get() then r.yaw_offset:override(sgn * utils.random_int(70, 90)) end
        if Menu.aa.swk_fake:get() then
            r.body_yaw:override(true)
            r.left_limit:override(60)
            r.right_limit:override(60)
            r.inverter:override(sgn > 0)
        end
        table.insert(flags, "slow")
    end

    if not special and Menu.aa.res_breaker:get() then
        if self.cyc_new or self.rb_vals.l == nil then
            self.rb_left = self.rb_left - 1
            if self.rb_force or not (self.rb_left > 0) then
                local phases = { "mirror", "same", "max", "micro" }
                self.rb_phase = phases[utils.random_int(1, #phases)]
                self.rb_left = utils.random_int(4, Menu.aa.rb_phase:get())
                self.rb_side = utils.random_int(0, 1) == 0
                self.rb_force = false
            end
            local lo = math.min(Menu.aa.rb_min:get(), Menu.aa.rb_max:get())
            local hi = math.max(Menu.aa.rb_min:get(), Menu.aa.rb_max:get())
            if self.rb_phase == "mirror" then
                self.rb_vals.l, self.rb_vals.r, self.rb_vals.inv = utils.random_int(lo, hi), utils.random_int(lo, hi), utils.random_int(0, 1) == 0
            elseif self.rb_phase == "same" then
                local v = utils.random_int(lo, hi)
                self.rb_vals.l, self.rb_vals.r, self.rb_vals.inv = v, v, self.rb_side
            elseif self.rb_phase == "max" then
                self.rb_vals.l, self.rb_vals.r, self.rb_vals.inv = 60, 60, self.rb_side
            else
                local v = utils.random_int(8, 22)
                self.rb_vals.l, self.rb_vals.r, self.rb_vals.inv = v, v, utils.random_int(0, 1) == 0
            end
            self.rb_vals.choke = utils.random_int(math.min(Menu.aa.rb_cmin:get(), Menu.aa.rb_cmax:get()), math.max(Menu.aa.rb_cmin:get(), Menu.aa.rb_cmax:get()))
        end
        r.body_yaw:override(true)
        r.left_limit:override(self.rb_vals.l)
        r.right_limit:override(self.rb_vals.r)
        if not side_active then r.inverter:override(self.rb_vals.inv) end
        if Menu.aa.rb_choke:get() then r.fakelag_limit:override(self.rb_vals.choke) end
        table.insert(flags, "breaker")
    end

    if Menu.aa.roll_lock:get() then
        r.extended_angles:override(false)
    end

    if Menu.aa.ping_spike:get() then
        local want = false
        if not (Menu.aa.ps_only_off:get() and get_ref_value(Core.refs.rage.doubletap)) then
            local pmode = Menu.aa.ps_mode:get()
            if pmode == "Always" then want = true
            elseif pmode == "While moving" then want = lp.m_vecVelocity:length2d() > 30 or not on_ground
            else
                if tick >= self.ps_cool_until and tick >= self.ps_hold_until and self:is_hittable(lp) then
                    self.ps_hold_until = tick + Menu.aa.ps_hold:get()
                    self.ps_cool_until = self.ps_hold_until + 6
                end
                want = not (tick >= self.ps_hold_until)
            end
        end
        local tgt = want and Menu.aa.ps_amount:get() or 0
        local step = Menu.aa.ps_ramp:get()
        self.ps_cur = not (self.ps_cur >= tgt) and math.min(tgt, self.ps_cur + step) or math.max(tgt, self.ps_cur - step)
        if self.ps_cur > 0 then
            cvar.sv_maxunlag:float(0.4, true)
            Core.refs.misc.fake_latency:override(math.floor(self.ps_cur))
            table.insert(flags, "ping")
        else
            Core.refs.misc.fake_latency:override()
        end
    end

    if Menu.aa.nodt_lag:get() and not (Menu.aa.nd_only_off:get() and get_ref_value(Core.refs.rage.doubletap)) then
        local cond = (not on_ground and Menu.aa.nd_air:get()) or (on_ground and Menu.aa.nd_ground:get() and lp.m_vecVelocity:length2d() >= Menu.aa.nd_speed:get())
        local act = false
        if cond then
            if Menu.aa.nd_hittable:get() then
                if tick >= self.nd_cool_until and tick >= self.nd_hold_until and self:is_hittable(lp) then
                    self.nd_hold_until = tick + Menu.aa.nd_hold:get()
                    self.nd_cool_until = self.nd_hold_until + Menu.aa.nd_cd:get()
                end
                act = not (tick >= self.nd_hold_until)
            else
                act = true
            end
        end
        if act then
            local lim = Menu.aa.nd_limit:get()
            r.fakelag:override(true)
            r.fakelag_limit:override(lim)
            r.fakelag_var:override(Menu.aa.nd_var:get())
            cvar.sv_maxusrcmdprocessticks:int(math.max(16, lim + 2))
            table.insert(flags, "lagbreak")
        end
    end

    if Menu.aa.unhittable:get() and get_ref_value(Core.refs.rage.doubletap) and rage.exploit:get() == 1 then
        local air_ok = not Menu.aa.unh_air:get() or (not (self.ground_ticks > 5) and lp.m_vecVelocity:length() >= 100)
        if air_ok and self:is_hittable(lp) and globals.realtime > self.unh_next then
            self.unh_hits = self.unh_hits + 1
            if self.unh_hits >= 2 then
                self.unh_next = globals.realtime + Menu.aa.unh_cd:get() / 10
                self.unh_hits = 0
                rage.exploit:force_teleport()
                rage.exploit:allow_charge(false)
            end
        else
            self.unh_hits = 0
            rage.exploit:allow_charge(true)
        end
    end

    self.wb_active = false
    if Menu.aa.walk_break:get() then
        local speed = lp.m_vecVelocity:length2d()
        local plain_w = cmd.in_forward and not (cmd.in_back or cmd.in_moveleft or cmd.in_moveright)
        if on_ground and plain_w and not cmd.in_duck and not cmd.in_speed and speed >= Menu.aa.wb_speed:get() then
            self.wb_active = true
            local max_lag = Menu.aa.wb_limit:get()
            if self.cyc_new then
                local o = lp:get_origin()
                if self.wb_last then self.wb_dist = (o - self.wb_last):length2d() end
                self.wb_last = vector(o.x, o.y, o.z)
                local pat = Menu.aa.wb_pattern:get()
                if pat == "Random" then self.wb_cur = utils.random_int(math.max(8, max_lag - 3), max_lag)
                elseif pat == "Max + burst" and not (utils.random_int(1, 100) > Menu.aa.wb_burst:get()) then self.wb_cur = utils.random_int(2, 5)
                else self.wb_cur = max_lag end
            end
            r.fakelag:override(true)
            r.fakelag_limit:override(self.wb_cur)
            r.fakelag_var:override(0)
            cvar.sv_maxusrcmdprocessticks:int(math.max(16, self.wb_cur + 2))
            if Menu.aa.wb_dt:get() then
                Core.refs.rage.doubletap:override(false)
                Core.refs.rage.hideshots:override(false)
            end
            if Menu.aa.wb_wiggle:get() then
                if tick >= self.wb_flip_at then
                    self.wb_sign = -self.wb_sign
                    self.wb_flip_at = tick + utils.random_int(3, 7)
                end
                cmd.sidemove = self.wb_sign * Menu.aa.wb_amp:get()
            end
            table.insert(flags, "walk")
        end
    end

    self.snap = {
        layer = layer,
        flags = table.concat(flags, "+"),
        state = cur_st,
        speed = math.floor(lp.m_vecVelocity:length2d()),
        choke = globals.choked_commands,
        dt = get_ref_value(Core.refs.rage.doubletap) and "on" or "off",
        hidden = r.hidden:get() and "def" or "-"
    }
end
-- ======================================================================
--  VISUALS ENGINE (Island, Native Watermark, Center Indicator, Native Keybinds)
-- ======================================================================
local Visuals = {
    island = {
        w = 0, h = 0, alpha = 0, glow = 0,
        icon_alpha = 0, icon_slide = 15,
        icons = { dt = 0, md = 0, hc = 0, osaa = 0, fs = 0 },
        queue = {}, active = {}, last_origin = nil,
        phase = 0, load_time = 0, init = false
    },
    ci = { sx = nil, gx = nil, gy = 0, px = nil, py = 0 },
    kb_anim = {},
    kb_panel = 0
}

function Visuals:push_island(id, title, msg, icon, dur)
    if not Menu.visuals.island:get() then return end
    local text = (icon and (ui.get_icon(icon) .. "  ") or "") .. title .. (msg ~= "" and ("  " .. msg) or "")
    for _, v in ipairs(self.island.active) do
        if v.id == id then
            v.text = text
            v.start = globals.realtime * 1000
            v.duration = (dur or 2) * 1000
            return
        end
    end
    for _, v in ipairs(self.island.queue) do
        if v.id == id then
            v.text = text
            return
        end
    end
    table.insert(self.island.queue, { id = id, text = text, start = 0, duration = (dur or 2) * 1000, y_off = -12, op = 0 })
end

function Visuals:render_island()
    local st = self.island
    local now = globals.realtime * 1000
    if not st.init then
        st.load_time = now
        st.init = true
        return
    end

    local enabled = Menu.visuals.island:get()
    if enabled and st.phase == 0 then
        st.phase = 1
        st.load_time = now
    end

    if st.phase == 1 then
        if now - st.load_time >= 1400 then st.phase = 4 end
    end

    local lp = entity.get_local_player()
    if lp and lp:is_alive() then
        local org = lp:get_origin()
        if enabled and st.phase >= 4 and st.last_origin and org:dist(st.last_origin) > 64 then
            self:push_island("lc", "LagComp", "Broken", "link", 2)
        end
        st.last_origin = org
    end

    if not enabled then
        st.active = {}
        st.queue = {}
    else
        while not (#st.active >= 3) and #st.queue > 0 do
           local item = table.remove(st.queue, 1)
            item.start = now
            table.insert(st.active, item)
        end
    end

    for i = #st.active, 1, -1 do
        if now - st.active[i].start > st.active[i].duration then
            table.remove(st.active, i)
        end
    end

    local mode = #st.active > 0 and "notify" or "normal"
    local tw = enabled and 148 or 0
    local th = enabled and 28 or 0

    if enabled and mode == "notify" and st.phase >= 4 then
        th = 28 + (#st.active - 1) * 18
        for _, v in ipairs(st.active) do
            tw = math.max(tw, render.measure_text(Core.fonts.consolas_sm, nil, v.text).x + 28)
        end
    end

    st.w = smooth_lerp(st.w, tw, 18)
    st.h = smooth_lerp(st.h, th, 18)
    st.alpha = smooth_lerp(st.alpha, enabled and 1 or 0, 10)
    st.glow = smooth_lerp(st.glow, (enabled and st.phase >= 4) and 1 or 0, 8)
    st.icon_alpha = smooth_lerp(st.icon_alpha, (mode == "normal" and enabled and st.phase >= 4) and 1 or 0, 12)
    st.icon_slide = smooth_lerp(st.icon_slide, (mode == "normal" and enabled and st.phase >= 4) and 0 or 12, 10)

    if not (st.alpha >= 0.01) or not (st.w >= 2) then return end

    local cx = render.screen_size().x * 0.5
    local y0 = 14
    local p1 = vector(cx - st.w * 0.5, y0)
    local p2 = vector(cx + st.w * 0.5, y0 + st.h)
    local acc = ui.get_style("Link Active")
    local act_txt = ui.get_style("Active Text")
    local dis_txt = ui.get_style("Disabled Text")
    local a255 = math.floor(255 * st.alpha)

    if st.glow > 0.01 then
        render.shadow(p1, p2, color(acc.r, acc.g, acc.b, math.floor(135 * st.alpha * st.glow)), 55, 0, 14)
    end
    render.rect(p1, p2, color(18, 20, 26, math.floor(175 * st.alpha)), 14)
    render.blur(p1, p2, 0.7, a255, 14)
    render.rect_outline(p1, p2, color(acc.r, acc.g, acc.b, math.floor(115 * st.alpha)), 1, 14)

    render.push_clip_rect(p1, p2)
    local mid_y = y0 + 14
    if not (st.phase >= 4) then
        local wtxt = "Welcome " .. common.get_username()
        local wsz = render.measure_text(Core.fonts.consolas_sm, nil, wtxt)
        render.text(Core.fonts.consolas_sm, vector(cx - wsz.x * 0.5, mid_y - wsz.y * 0.5), color(act_txt.r, act_txt.g, act_txt.b, a255), nil, wtxt)
    elseif mode == "notify" then
        for i, v in ipairs(st.active) do
            v.y_off = smooth_lerp(v.y_off, 0, 14)
            v.op = smooth_lerp(v.op, 1, 14)
            local ny = mid_y + (i - 1) * 18
            local nsz = render.measure_text(Core.fonts.consolas_sm, nil, v.text)
            render.text(Core.fonts.consolas_sm, vector(cx - nsz.x * 0.5, ny - nsz.y * 0.5 + v.y_off), color(act_txt.r, act_txt.g, act_txt.b, math.floor(a255 * v.op)), nil, v.text)
        end
    elseif st.icon_alpha > 0.01 then
        local list = {
            { k = "dt", on = get_ref_value(Core.refs.rage.doubletap), ic = ui.get_icon("circle-nodes") },
            { k = "md", on = is_bind_active(Core.refs.rage.min_dmg), ic = ui.get_icon("binary-slash") },
            { k = "hc", on = is_bind_active(Core.refs.rage.hit_chance), ic = ui.get_icon("bolt") },
            { k = "osaa", on = get_ref_value(Core.refs.rage.hideshots), ic = ui.get_icon("code-compare") },
            { k = "fs", on = Menu.aa.enable:get() and Menu.aa.freestanding:get(), ic = ui.get_icon("code-pull-request") }
        }
        local start_x = cx - (#list - 1) * 24 * 0.5
        for i, item in ipairs(list) do
            st.icons[item.k] = smooth_lerp(st.icons[item.k], item.on and 1 or 0, 15)
            local t = st.icons[item.k]
            local isz = render.measure_text(Core.fonts.icon, nil, item.ic)
            local col = color(
                math.floor(dis_txt.r + (act_txt.r - dis_txt.r) * t),
                math.floor(dis_txt.g + (act_txt.g - dis_txt.g) * t),
                math.floor(dis_txt.b + (act_txt.b - dis_txt.b) * t),
                math.floor((dis_txt.a + (act_txt.a - dis_txt.a) * t) * st.icon_alpha * st.alpha)
            )
            render.text(Core.fonts.icon, vector(start_x + (i - 1) * 24 - isz.x * 0.5, mid_y - isz.y * 0.5 + st.icon_slide), col, nil, item.ic)
        end
    end
    render.pop_clip_rect()
end

local function get_match_scoreboard_stats()
    local lp = entity.get_local_player()
    if lp then
        local ok, kills, deaths = pcall(function()
            local resource = entity.get_player_resource()
            local index = lp:get_index()
            if not resource or not index then return nil, nil end
            return entity.get_prop(resource, "m_iKills", index), entity.get_prop(resource, "m_iDeaths", index)
        end)
        if ok and type(kills) == "number" and type(deaths) == "number" then
            return math.max(0, kills), math.max(0, deaths)
        end
    end
    return match_stats.kills, match_stats.deaths
end

function Visuals:render_watermark()
    if not Menu.visuals.watermark:get() then return end

    local style = Menu.visuals.wm_style:get()
    local c1, c2 = Menu.visuals.wm_grad1:get(), Menu.visuals.wm_grad2:get()
    local steam_name = nil
    local ok_name, name_result = pcall(function() return panorama.MyPersonaAPI.GetName() end)
    if ok_name and type(name_result) == "string" and name_result ~= "" then steam_name = name_result end
    local user = steam_name or common.get_username() or "user"
    local initial = string.upper(string.sub(user, 1, 1))
    local fps = math.floor(1 / math.max(0.001, globals.absoluteframetime))
    local nc = utils.net_channel()
    local latency = nc and nc.latency or 0
    if type(latency) == "table" then latency = latency.outgoing or latency[1] or 0 end
    local ping = math.floor((tonumber(latency) or 0) * 1000 + 0.5)
    local sys_t = common.get_system_time()
    local time_str = type(sys_t) == "table"
        and string.format("%02d:%02d", sys_t.hours or 0, sys_t.minutes or 0)
        or string.format("%02d:%02d", math.floor((common.get_unixtime() % 86400) / 3600), math.floor((common.get_unixtime() % 3600) / 60))

    -- Match KD is calculated from kill/death game events, never from lifetime profile totals.
    local match_kills, match_deaths = get_match_scoreboard_stats()
    local kd = string.format("%.2f", match_kills / math.max(1, match_deaths))
    local match_record = string.format("%d/%d", match_kills, match_deaths)
    local pos = vector(Menu.hidden.wm_x:get(), Menu.hidden.wm_y:get())

    if style == "Aethletic" then
        local label = string.format("APATIA [BETA]  •  %s  •  KD %s (%s)  •  %d ms  •  %s", user, kd, match_record, ping, time_str)
        local sz = render.measure_text(Core.fonts.consolas_sm, nil, label)
        local sc = render.screen_size()
        local padding = Menu.visuals.wm_padding:get()
        local w, h = sz.x + 18, 24
        local x = clamp(sc.x * 0.46 + 2 + padding, 4, math.max(4, sc.x - w - 4))
        local p = DragSystem:handle("wm_drag", vector(x, 12), vector(w, h))
        Menu.hidden.wm_x:set(p.x); Menu.hidden.wm_y:set(p.y)
        render.text(Core.fonts.consolas_sm, vector(p.x + 9, p.y + 6), color(155, 145, 220, 255), nil, label)
    elseif style == "Compact" then
        local info = string.format("apatia  /  %s  /  KD %s (%s)  /  %d ms  /  %s", user, kd, match_record, ping, time_str)
        local sz = render.measure_text(Core.fonts.consolas_sm, nil, info)
        local w, h = sz.x + 18, 24
        local p = DragSystem:handle("wm_drag", pos, vector(w, h))
        Menu.hidden.wm_x:set(p.x); Menu.hidden.wm_y:set(p.y)
        render.rect(vector(p.x, p.y + 2), vector(p.x + 2, p.y + h - 2), c1, 1)
        render.text(Core.fonts.consolas_sm, vector(p.x + 9, p.y + 6), color(238, 241, 248, 255), nil, info)
    elseif style == "Desync" then
        local brand = "✦  apatia"
        local details = string.format("  %s  •  KD %s (%s)  •  %d FPS  •  %d ms  •  %s", user, kd, match_record, fps, ping, time_str)
        local bsz = render.measure_text(Core.fonts.consolas_sm, nil, brand)
        local dsz = render.measure_text(Core.fonts.consolas_sm, nil, details)
        local w, h = bsz.x + dsz.x + 26, 26
        local p = DragSystem:handle("wm_drag", pos, vector(w, h))
        Menu.hidden.wm_x:set(p.x); Menu.hidden.wm_y:set(p.y)
        render.shadow(p, p + vector(w, h), color(0, 0, 0, 145), 22, 0, 5)
        render.rect(p, p + vector(w, h), color(10, 12, 18, 225), 4)
        render.gradient(vector(p.x + 1, p.y), vector(p.x + w - 1, p.y + 2), c1, c2, c1, c2)
        render.rect_outline(p, p + vector(w, h), color(65, 69, 88, 210), 1, 4)
        render.circle(vector(p.x + 13, p.y + 13), color(c1.r, c1.g, c1.b, 255), 8, 0, 1)
        render.text(Core.fonts.consolas_sm, vector(p.x + 10, p.y + 7), color(255, 255, 255, 255), nil, initial)
        render.text(Core.fonts.consolas_sm, vector(p.x + 25, p.y + 7), c1, nil, brand)
        render.text(Core.fonts.consolas_sm, vector(p.x + 25 + bsz.x, p.y + 7), color(230, 234, 242, 255), nil, details)
    else
        local brand = "apatia"
        local details = string.format("  %s  |  KD %s (%s)  |  %d fps  |  %d ms  |  %s", user, kd, match_record, fps, ping, time_str)
        local bsz = render.measure_text(Core.fonts.consolas_sm, nil, brand)
        local dsz = render.measure_text(Core.fonts.consolas_sm, nil, details)
        local w, h = bsz.x + dsz.x + 32, 30
        local p = DragSystem:handle("wm_drag", pos, vector(w, h))
        Menu.hidden.wm_x:set(p.x); Menu.hidden.wm_y:set(p.y)
        render.shadow(p, p + vector(w, h), color(0, 0, 0, 140), 25, 0, 5)
        render.blur(p, p + vector(w, h), 0.65, 235, 5)
        render.rect(p, p + vector(w, h), color(13, 16, 23, 220), 5)
        render.rect_outline(p, p + vector(w, h), color(40, 46, 61, 220), 1, 5)
        render.gradient(vector(p.x + 1, p.y), vector(p.x + w - 1, p.y + 2), c1, c2, c1, c2)
        render.circle(vector(p.x + 15, p.y + 15), color(c1.r, c1.g, c1.b, 255), 9, 0, 1)
        render.text(Core.fonts.consolas_sm, vector(p.x + 12, p.y + 9), color(255, 255, 255, 255), nil, initial)
        render.text(Core.fonts.consolas_sm, vector(p.x + 29, p.y + 9), c1, nil, brand)
        render.text(Core.fonts.consolas_sm, vector(p.x + 29 + bsz.x, p.y + 9), color(230, 234, 242, 255), nil, details)
    end
end

function Visuals:render_center_indicator()
    if not Menu.visuals.center_ind:get() then return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end

    local sc = render.screen_size()
    local scoped = lp.m_bIsScoped == true or lp.m_bIsScoped == 1
    local target_x = sc.x * 0.5 + (scoped and 30 or 0)
    local target_y = sc.y * 0.5 + 24
    self.ci.sx = self.ci.sx and smooth_lerp(self.ci.sx, target_x, 15) or target_x
    self.ci.gy = smooth_lerp(self.ci.gy or target_y, target_y, 15)

    local accent = Menu.visuals.ci_col:get()
    local muted = color(115, 118, 130, 210)
    local active = color(accent.r, accent.g, accent.b, accent.a)
    local dt = is_bind_active(Core.refs.rage.doubletap)
    local hs = is_bind_active(Core.refs.rage.hideshots)
    local qp = is_bind_active(Core.refs.rage.peek_assist)
    local md = get_ref_value(Core.refs.rage.min_dmg)
    local hc = get_ref_value(Core.refs.rage.hit_chance)

    local entries = {
        { "DT", dt },
        { "HS", hs },
        { "QP", qp },
        { "MD " .. tostring(md or "-") , false },
        { "HC " .. tostring(hc or "-") .. "%", false }
    }
    local gap, total = 8, 0
    local widths = {}
    for i, item in ipairs(entries) do
        widths[i] = render.measure_text(Core.fonts.consolas_sm, nil, item[1]).x
        total = total + widths[i]
        if i > 1 then total = total + gap end
    end
    local x = self.ci.sx - total * 0.5
    local y = self.ci.gy
    local panel = vector(x - 9, y - 5)
    local panel_size = vector(total + 18, 20)
    render.shadow(panel, panel + panel_size, Menu.visuals.ci_glow:get(), 24, 0, 5)
    render.rect(panel, panel + panel_size, color(10, 12, 18, 155), 4)
    render.rect_outline(panel, panel + panel_size, color(60, 64, 82, 150), 1, 4)

    for i, item in ipairs(entries) do
        local col = (i <= 3 and item[2]) and active or (i <= 3 and muted or color(225, 228, 238, 235))
        render.text(Core.fonts.consolas_sm, vector(x, y), col, nil, item[1])
        x = x + widths[i] + gap
    end
end

function Visuals:render_keybinds()
    if not Menu.visuals.keybinds:get() then
        self.kb_anim = {}
        self.kb_panel = 0
        return
    end
    local binds = ui.get_binds() or {}
    local seen = {}
    for _, b in pairs(binds) do
        seen[b.name] = true
        local entry = self.kb_anim[b.name]
        if not entry then
            entry = { a = 0, mode = b.mode or 1 }
            self.kb_anim[b.name] = entry
        end
        entry.mode = b.mode or entry.mode
        entry.a = smooth_lerp(entry.a, b.active and 1 or 0, 14)
    end
    for name, entry in pairs(self.kb_anim) do
        if not seen[name] then
            entry.a = smooth_lerp(entry.a, 0, 14)
        end
    end

    local rows = {}
    for name, entry in pairs(self.kb_anim) do
        if entry.a > 0.03 then
            local mtxt = entry.mode == 2 and "[hold]" or (entry.mode == 1 and "[toggle]" or "[on]")
            table.insert(rows, { name = name, mode = mtxt, a = entry.a })
        end
    end
    table.sort(rows, function(a, b) return not (a.name >= b.name) end)

    local open = ui.get_alpha() > 0
    self.kb_panel = smooth_lerp(self.kb_panel, (#rows > 0 or open) and 1 or 0, 12)
    if not (self.kb_panel >= 0.02) then return end

    local acc = ui.get_style("Link Active")
    local pa = math.floor(255 * self.kb_panel)
    local w = 168
    for _, r in ipairs(rows) do
        local nw = render.measure_text(Core.fonts.consolas_sm, nil, r.name).x
        local mw = render.measure_text(Core.fonts.consolas_sm, nil, r.mode).x
        w = math.max(w, nw + mw + 34)
    end

    local header_h = 24
    local body_h = #rows > 0 and (#rows * 18 + 6) or 0
    local h = header_h + body_h
    local pos = vector(Menu.hidden.kb_x:get(), Menu.hidden.kb_y:get())
    local p = DragSystem:handle("kb_drag", pos, vector(w, h))
    Menu.hidden.kb_x:set(p.x)
    Menu.hidden.kb_y:set(p.y)

    render.shadow(p, p + vector(w, h), color(0, 0, 0, math.floor(130 * self.kb_panel)), 25, 0, 4)
    render.rect(p, p + vector(w, header_h), color(13, 16, 23, math.floor(225 * self.kb_panel)), 4)
    render.blur(p, p + vector(w, h), 0.6, pa, 4)
    if body_h > 0 then
        render.rect(vector(p.x, p.y + header_h), p + vector(w, h), color(16, 20, 28, math.floor(195 * self.kb_panel)), 4)
    end
    render.rect_outline(p, p + vector(w, h), color(35, 42, 56, math.floor(200 * self.kb_panel)), 1, 4)
    render.gradient(vector(p.x + 1, p.y), vector(p.x + w - 1, p.y + 2), color(acc.r, acc.g, acc.b, pa), color(acc.r, acc.g, acc.b, math.floor(pa * 0.4)), color(acc.r, acc.g, acc.b, pa), color(acc.r, acc.g, acc.b, math.floor(pa * 0.4)))

    local htxt = ui.get_icon("keyboard") .. "  KEYBINDS"
    local count_txt = tostring(#rows)
    render.text(Core.fonts.consolas_sm, vector(p.x + 9, p.y + 6), color(240, 244, 250, pa), nil, htxt)
    local count_w = render.measure_text(Core.fonts.consolas_sm, nil, count_txt).x
    render.text(Core.fonts.consolas_sm, vector(p.x + w - 9 - count_w, p.y + 6), color(acc.r, acc.g, acc.b, pa), nil, count_txt)

    for i, r in ipairs(rows) do
        local ry = p.y + header_h + 4 + (i - 1) * 18
        local ra = math.floor(pa * r.a)
        local slide = (1 - r.a) * 8
        render.text(Core.fonts.consolas_sm, vector(p.x + 9 - slide, ry), color(235, 238, 245, ra), nil, r.name)
        local mw = render.measure_text(Core.fonts.consolas_sm, nil, r.mode).x
        render.text(Core.fonts.consolas_sm, vector(p.x + w - 9 - mw + slide, ry), color(acc.r, acc.g, acc.b, ra), nil, r.mode)
    end
end

Visuals.ng = { fps = 0, var = 0, ft = {}, charge = 0 }
function Visuals:render_netgraph()
    if not Menu.visuals.netgraph:get() or not globals.is_in_game then return end
    local d = self.ng
    d.fps = lerp(d.fps, 1 / math.max(0.001, globals.absoluteframetime), 0.05)
    table.insert(d.ft, globals.absoluteframetime * 1000)
    if #d.ft > 128 then table.remove(d.ft, 1) end
    if #d.ft > 1 then
        local sum, sq = 0, 0
        for _, v in ipairs(d.ft) do sum = sum + v end
        local avg = sum / #d.ft
        for _, v in ipairs(d.ft) do sq = sq + (v - avg) ^ 2 end
        d.var = math.sqrt(sq / (#d.ft - 1))
    end

    local nc = utils.net_channel()
    local ping = nc and math.floor((nc.latency or 0) * 1000) or 0
    local loss = nc and math.floor((nc.loss or 0) * 100 + 0.5) or 0
    local srv = nc and nc:get_server_info() or {}
    local tick = globals.tickinterval > 0 and math.floor(1 / globals.tickinterval) or 0
    local exp = (rage and rage.exploit and rage.exploit:get() or 0) * 100
    d.charge = math.floor(lerp(d.charge, exp, 0.15) + 0.5)

    local rows = {
        { { "fps: ", tostring(math.floor(d.fps)) }, { "var: ", string.format("%.1f ms", d.var) }, { "ping: ", ping .. " ms" } },
        { { "loss: ", loss .. " %" }, { "choke: ", tostring(globals.choked_commands) }, { "charge: ", d.charge .. "%" } },
        { { "tick: ", tostring(tick) }, { "sv: ", string.format("%.1f s", srv.frame_time or 0) }, { "var: ", string.format("%.3f s", srv.deviation or 0) } }
    }

    local w, h = 258, 52
    local pos = vector(Menu.hidden.ng_x:get(), Menu.hidden.ng_y:get())
    local p = DragSystem:handle("ng_drag", pos, vector(w, h))
    Menu.hidden.ng_x:set(p.x)
    Menu.hidden.ng_y:set(p.y)

    local acc = ui.get_style("Link Active")
    draw_glass(p.x, p.y, w, h, acc, 255)
    local c_lbl = color(clamp(acc.r + 35, 0, 255), clamp(acc.g + 35, 0, 255), clamp(acc.b + 35, 0, 255), 255)
    local c_val = color(255, 255, 255, 255)
    local cols = { 10, 92, 174 }

    for r = 1, 3 do
        local ry = p.y + 7 + (r - 1) * 13
        for c = 1, 3 do
            local cx = p.x + cols[c]
            local lbl, val = rows[r][c], rows[r][c]
            render.text(Core.fonts.consolas, vector(cx, ry), c_lbl, nil, lbl)
            local lw = render.measure_text(Core.fonts.consolas, nil, lbl).x
            render.text(Core.fonts.consolas, vector(cx + lw, ry), c_val, nil, val)
        end
    end
end
-- Hysteria-style logger, adapted to Neverlose events and Apatia controls.
local Logger = {
    list = {},
    stack = {},
    colors = {
        hit = { 154, 150, 219 },
        miss = { 230, 85, 85 },
        harm = { 230, 85, 85 },
        damage = { 230, 85, 85 },
        purchase = { 154, 150, 219 }
    }
}

function Logger:push(event, text, col)
    if not Menu.visuals.log_events:get() then return end
    col = col or Menu.visuals.log_hit_col:get()
    if Menu.visuals.log_mode:get("Console") then
        local hex = string.format("%02X%02X%02XFF", col.r, col.g, col.b)
        print_raw("\a" .. hex .. "apatia > \aFFFFFFFF" .. tostring(text))
    end
    if Menu.visuals.log_mode:get("Screen") then
        table.insert(self.list, 1, {
            event = event,
            text = tostring(text),
            color = col,
            time = globals.realtime,
            t = globals.realtime,
            progress = { 0 }
        })
        if #self.list > 6 then table.remove(self.list) end
    end
end

function Logger:invent(event, main, add, col)
    local out = {}
    for i = 1, #main do
        local item = main[i]
        if item ~= nil then
            if type(item) == "table" then
                for j = 1, #item do
                    if item[j] ~= nil then out[#out + 1] = tostring(item[j]) end
                end
            else
                out[#out + 1] = tostring(item)
            end
        end
    end
    if type(add) == "table" then
        local extra = {}
        for i = 1, #add do
            local item = add[i]
            if item ~= nil then
                if type(item) == "table" then
                    local part = {}
                    for j = 1, #item do
                        if item[j] ~= nil then part[#part + 1] = tostring(item[j]) end
                    end
                    if #part > 0 then extra[#extra + 1] = table.concat(part) end
                else
                    extra[#extra + 1] = tostring(item)
                end
            end
        end
        if #extra > 0 then out[#out + 1] = " | " .. table.concat(extra, " | ") end
    end
    self:push(event, table.concat(out), col)
end

Logger.events = {
    hit = function(e)
        local target = e.target and (e.target:get_name() or "Enemy") or "Enemy"
        local hitgroups = { [0] = "body", [1] = "head", [2] = "chest", [3] = "stomach", [4] = "left arm", [5] = "right arm", [6] = "left leg", [7] = "right leg" }
        local hg = hitgroups[tonumber(e.hitgroup) or -1] or "hit"
        local damage = tonumber(e.damage) or 0
        local hc = tonumber(e.hitchance)
        Logger:invent("hit", { "Hit ", target, " in ", hg, " for ", damage, " hp" }, hc and { "hc: ", math.floor(hc + 0.5), "%" } or nil, Menu.visuals.log_hit_col:get())
    end,
    miss = function(e)
        local target = e.target and (e.target:get_name() or "Enemy") or "Enemy"
        local reason = tostring(e.state or "?")
        local hc = tonumber(e.hitchance)
        Logger:invent("miss", { "Missed ", target, " due to ", reason }, hc and { "hc: ", math.floor(hc + 0.5), "%" } or nil, Menu.visuals.log_miss_col:get())
    end,
    receive = function(e, attacker)
        local name = attacker and (attacker:get_name() or "Enemy") or "Enemy"
        local damage = tonumber(e.dmg_health) or 0
        Logger:invent("harm", { "Harmed by ", name, " for ", damage, " hp" }, nil, Menu.visuals.log_miss_col:get())
    end,
    harm = function(e, target)
        local name = target and (target:get_name() or "Enemy") or "Enemy"
        local damage = tonumber(e.dmg_health) or 0
        Logger:invent("damage", { "Harmed ", name, " for ", damage, " hp" }, nil, Menu.visuals.log_hit_col:get())
    end,
    damage = function(e)
        local lp = entity.get_local_player()
        if not lp then return end
        local victim = entity.get(e.userid, true)
        local attacker = entity.get(e.attacker, true)
        if victim == lp and attacker and attacker ~= lp and Menu.visuals.log_types:get("Damage") then
            Logger.events.receive(e, attacker)
        elseif attacker == lp and victim and victim ~= lp and Menu.visuals.log_types:get("Damage") then
            Logger.events.harm(e, victim)
        end
    end
}

Visuals.logs = Logger.list
function Visuals:push_log(text, col, event)
    Logger:push(event or "info", text, col)
end

function Visuals:render_logs()
    if not Menu.visuals.log_events:get() or not Menu.visuals.log_mode:get("Screen") then
        for i = #self.logs, 1, -1 do self.logs[i] = nil end
        return
    end
    local now = globals.realtime
    while #self.logs > 0 and now - self.logs[#self.logs].t >= 3.2 do
        table.remove(self.logs)
    end
    if #self.logs == 0 then return end

    local acc = ui.get_style("Link Active")
    local cx = Menu.hidden.logs_x:get()
    local cy = Menu.hidden.logs_y:get()

    for i, item in ipairs(self.logs) do
        local age = now - item.t
        local alpha = not (age >= 0.15) and (age / 0.15) or (age > 2.9 and math.max(0, (3.2 - age) / 0.3) or 1)
        local a255 = math.floor(255 * alpha)
        if a255 > 4 then
            local tw = render.measure_text(Core.fonts.consolas_sm, nil, item.text).x
            local w, h = tw + 26, 22
            local px = cx - w * 0.5
            if i == 1 then
                local p = DragSystem:handle("logs_drag", vector(px, cy), vector(w, h))
                px = p.x
                cy = p.y
                Menu.hidden.logs_x:set(px + w * 0.5)
                Menu.hidden.logs_y:set(cy)
            end
            draw_glass(px, cy, w, h, acc, a255, 6)
            render.circle(vector(px + 10, cy + h * 0.5), color(item.color.r, item.color.g, item.color.b, a255), 3.5, 0, 1)
            render.text(Core.fonts.consolas_sm, vector(px + 18, cy + 5), color(255, 255, 255, a255), nil, item.text)
            cy = cy + h + 6
        end
    end
end

Visuals.shots = 0
Visuals.hits = 0
Visuals.hit_ratio = 100
Visuals.marks = {}
Visuals.scope_alpha = 0
Visuals.cur_asp = cvar.r_aspectratio:float() or 0
Visuals.base_asp = Visuals.cur_asp
Visuals.cur_vm = {
    x = cvar.viewmodel_offset_x:float() or 2.5,
    y = cvar.viewmodel_offset_y:float() or 0,
    z = cvar.viewmodel_offset_z:float() or -1.5,
    fov = cvar.viewmodel_fov:float() or 68
}
Visuals.base_vm = { x = Visuals.cur_vm.x, y = Visuals.cur_vm.y, z = Visuals.cur_vm.z, fov = Visuals.cur_vm.fov }
Visuals.base_bob = {
    vert = cvar.cl_bobamt_vert:float() or 0.98,
    lat = cvar.cl_bobamt_lat:float() or 0.4,
    lower = cvar.cl_bob_lower_amt:int() or 21,
    up = cvar.cl_bobup:float() or 0.5,
    cycle = cvar.cl_bobcycle:float() or 0.98
}
Visuals.base_ambient = cvar.r_modelAmbientMin:float() or 0
Visuals.lean = 0
Visuals.lat_vel = 0

function Visuals:render_side_indicators()
    if not Menu.visuals.side_ind:get() then return end
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end

    local list = {}
    local acc = ui.get_style("Link Active")
    local chk = Menu.visuals.si_items

    if chk:get("Double Tap") and get_ref_value(Core.refs.rage.doubletap) then
        local ready = rage.exploit:get() == 1
        table.insert(list, { text = "DT", col = ready and acc or color(230, 80, 80, 255) })
    end
    if chk:get("Hide Shots") and get_ref_value(Core.refs.rage.hideshots) and not get_ref_value(Core.refs.rage.doubletap) then
        table.insert(list, { text = "OSAA", col = acc })
    end
    if chk:get("Min Damage") and is_bind_active(Core.refs.rage.min_dmg) then
        table.insert(list, { text = "MD", col = acc })
    end
    if chk:get("Hit Chance") and is_bind_active(Core.refs.rage.hit_chance) then
        table.insert(list, { text = "HC", col = acc })
    end
    if chk:get("Safe Points") and get_ref_value(Core.refs.rage.safe_points) == "Force" then
        table.insert(list, { text = "SAFE", col = acc })
    end
    if chk:get("Body Aim") and get_ref_value(Core.refs.rage.body_aim) == "Force" then
        table.insert(list, { text = "BODY", col = acc })
    end
    if chk:get("Fake Duck") and get_ref_value(Core.refs.antiaim.fake_duck) then
        table.insert(list, { text = "DUCK", col = acc })
    end
    if chk:get("Ping") and Core.refs.misc.fake_latency:get() > 0 then
        table.insert(list, { text = "PING", col = acc })
    end
    if chk:get("Hit Ratio") then
        table.insert(list, { text = self.hit_ratio .. "%", col = acc })
    end

    local y = render.screen_size().y * 0.5 - (#list * 24) * 0.5
    for _, v in ipairs(list) do
        local sz = render.measure_text(Core.fonts.side, nil, v.text)
        render.gradient(vector(4, y), vector(18 + sz.x, y + 20), color(0, 0, 0, 140), color(0, 0, 0, 0), color(0, 0, 0, 140), color(0, 0, 0, 0))
        render.text(Core.fonts.side, vector(11, y + 2), color(0, 0, 0, 180), nil, v.text)
        render.text(Core.fonts.side, vector(10, y + 1), v.col, nil, v.text)
        y = y + 24
    end
end

function Visuals:render_misc_hud()
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end
    local sc = render.screen_size()
    local c = sc * 0.5

    if Menu.visuals.arrows:get() and Menu.aa.enable:get() then
        local dir = Menu.aa.manual:get()
        local off = Menu.visuals.ar_off:get()
        local col = Menu.visuals.ar_col:get()
        if dir == "Left" then
            render.text(Core.fonts.arrow, vector(c.x - off - 12, c.y - 9), col, "s", "\226\157\174")
        elseif dir == "Right" then
            render.text(Core.fonts.arrow, vector(c.x + off, c.y - 9), col, "s", "\226\157\175")
        end
    end

    if Menu.visuals.dmg_ind:get() then
        local txt = tostring(Core.refs.rage.min_dmg:get())
        local f = Core.fonts.small
        local fmode = Menu.visuals.di_font:get()
        if fmode == "Pixel" then f = Core.fonts.pixel elseif fmode == "Bold" then f = Core.fonts.consolas_sm end
        local sz = render.measure_text(f, nil, txt)
        render.text(f, vector(c.x + 5, c.y - sz.y - 4), Menu.visuals.di_col:get(), nil, txt)
    end

    if Menu.visuals.vel_warn:get() and not (lp.m_flVelocityModifier >= 0.99) then
        local pct = math.floor(lp.m_flVelocityModifier * 100)
        local txt = "Slowed " .. pct .. "%"
        render.text(Core.fonts.verdana, vector(c.x, c.y - 95), color(235, 95, 95, 255), "c", txt)
    end

    if not Menu.visuals.hit_marker:get() then
        self.marks = {}
    end
    if Menu.visuals.hit_marker:get() then
        local ft = globals.frametime
        for i = #self.marks, 1, -1 do
            self.marks[i].t = self.marks[i].t - ft
            if not (self.marks[i].t > 0) then table.remove(self.marks, i) end
        end
        local th = Menu.visuals.hm_thick:get() * 0.5
        local sz = Menu.visuals.hm_size:get() + th
        local mc = Menu.visuals.hm_col:get()
        for _, m in ipairs(self.marks) do
            local p = render.world_to_screen(m.pos)
            if p then
                local cc = color(mc.r, mc.g, mc.b, math.floor(mc.a * clamp(m.t, 0, 1)))
                render.rect(p - vector(th, sz), p + vector(th, sz), cc)
                render.rect(p - vector(sz, th), p + vector(sz, th), cc)
            end
        end
    end
end
function Visuals:update_world()
    local lp = entity.get_local_player()

    -- Better Scope Overlay
    if Menu.visuals.scope:get() and lp and lp:is_alive() then
        Core.refs.visuals.remove_scope:override("Remove All")
        self.scope_alpha = lerp(self.scope_alpha, lp.m_bIsScoped and 1 or 0, 0.08)
        if self.scope_alpha > 0.01 then
            local sc = render.screen_size()
            local cx, cy = sc.x * 0.5, sc.y * 0.5
            local len = Menu.visuals.sc_len:get()
            local gap = Menu.visuals.sc_dist:get()
            local inv = Menu.visuals.sc_inv:get()
            local col = Menu.visuals.sc_col:get()
            local c1 = color(col.r, col.g, col.b, math.floor(col.a * self.scope_alpha))
            local c0 = color(col.r, col.g, col.b, 0)
            local a, b = inv and c0 or c1, inv and c1 or c0
            render.gradient(vector(cx, cy - gap - len), vector(cx + 1, cy - gap), b, b, a, a)
            render.gradient(vector(cx, cy + gap), vector(cx + 1, cy + gap + len), a, a, b, b)
            render.gradient(vector(cx - gap - len, cy), vector(cx - gap, cy + 1), b, a, b, a)
            render.gradient(vector(cx + gap, cy), vector(cx + gap + len, cy + 1), a, b, a, b)
        end
    else
        Core.refs.visuals.remove_scope:override()
    end

    -- Aspect Ratio
    if Menu.visuals.aspect:get() then
        self.cur_asp = lerp(self.cur_asp, Menu.visuals.asp_val:get() / 100, 0.08)
        cvar.r_aspectratio:float(clamp(self.cur_asp, 0.1, 2.5))
    elseif math.abs(self.cur_asp - self.base_asp) > 0.001 then
        self.cur_asp = lerp(self.cur_asp, self.base_asp, 0.12)
        cvar.r_aspectratio:float(self.cur_asp)
    end

    -- Viewmodel Changer + CS2 Zoom + Disable Bobbing
    if Menu.visuals.viewmodel:get() then
        local tx = Menu.visuals.vm_x:get() / 100
        local ty = Menu.visuals.vm_y:get() / 100
        local tz = Menu.visuals.vm_z:get() / 100
        local tfov = Menu.visuals.vm_fov:get()
        if Menu.visuals.vm_nobob:get() then
            cvar.cl_bobamt_vert:float(0.001, true)
            cvar.cl_bobamt_lat:float(0.001, true)
            cvar.cl_bob_lower_amt:int(0, true)
            cvar.cl_bobup:float(0, true)
            cvar.cl_bobcycle:float(0, true)
            local st = get_player_state(lp)
            if st == "air" or st == "aircrouch" then tz = tz + 0.78 end
        else
            cvar.cl_bobamt_vert:float(self.base_bob.vert, true)
            cvar.cl_bobamt_lat:float(self.base_bob.lat, true)
            cvar.cl_bob_lower_amt:int(self.base_bob.lower, true)
            cvar.cl_bobup:float(self.base_bob.up, true)
            cvar.cl_bobcycle:float(self.base_bob.cycle, true)
        end
        if lp and lp.m_bIsScoped and Menu.visuals.vm_cs2:get() then
            tx, ty, tz, tfov = -2, -6.5, -1.2, 90
        end
        self.cur_vm.x = lerp(self.cur_vm.x, tx, 0.08)
        self.cur_vm.y = lerp(self.cur_vm.y, ty, 0.08)
        self.cur_vm.z = lerp(self.cur_vm.z, tz, 0.12)
        self.cur_vm.fov = lerp(self.cur_vm.fov, tfov, 0.08)
        cvar.viewmodel_offset_x:float(self.cur_vm.x, true)
        cvar.viewmodel_offset_y:float(self.cur_vm.y, true)
        cvar.viewmodel_offset_z:float(self.cur_vm.z, true)
        cvar.viewmodel_fov:float(self.cur_vm.fov, true)
    else
        self.cur_vm.x = lerp(self.cur_vm.x, self.base_vm.x, 0.12)
        self.cur_vm.y = lerp(self.cur_vm.y, self.base_vm.y, 0.12)
        self.cur_vm.z = lerp(self.cur_vm.z, self.base_vm.z, 0.12)
        self.cur_vm.fov = lerp(self.cur_vm.fov, self.base_vm.fov, 0.12)
        cvar.viewmodel_offset_x:float(self.cur_vm.x, true)
        cvar.viewmodel_offset_y:float(self.cur_vm.y, true)
        cvar.viewmodel_offset_z:float(self.cur_vm.z, true)
        cvar.viewmodel_fov:float(self.cur_vm.fov, true)
        cvar.cl_bobamt_vert:float(self.base_bob.vert, true)
        cvar.cl_bobamt_lat:float(self.base_bob.lat, true)
        cvar.cl_bob_lower_amt:int(self.base_bob.lower, true)
        cvar.cl_bobup:float(self.base_bob.up, true)
        cvar.cl_bobcycle:float(self.base_bob.cycle, true)
    end

    -- VGui Color
    local vgui_mats = { "vgui_white", "vgui/hud/800corner1", "vgui/hud/800corner2", "vgui/hud/800corner3", "vgui/hud/800corner4" }
    local vc = Menu.visuals.vgui:get() and Menu.visuals.vgui_col:get() or color(255, 255, 255, 255)
    for _, mname in ipairs(vgui_mats) do
        local m = materials.get(mname)
        if m then
            m:alpha_modulate(vc.a / 255)
            m:color_modulate(vc)
        end
    end

    -- Shaders
    if Menu.visuals.shaders:get() and globals.is_in_game then
        local mb = Menu.visuals.shd_model:get()
        cvar.r_modelAmbientMin:float(mb * 0.05)
        local bl = Menu.visuals.shd_bloom:get()
        local ex = Menu.visuals.shd_exp:get()
        for _, tc in ipairs(entity.get_entities("CEnvTonemapController") or {}) do
            if bl >= 0 then
                tc.m_bUseCustomBloomScale = 1
                tc.m_flCustomBloomScale = bl * 0.01
            else
                tc.m_bUseCustomBloomScale = 0
            end
            if ex >= 0 then
                tc.m_bUseCustomAutoExposureMin = 1
                tc.m_bUseCustomAutoExposureMax = 1
                tc.m_flCustomAutoExposureMin = math.max(0, ex * 0.001)
                tc.m_flCustomAutoExposureMax = math.max(0, ex * 0.001)
            else
                tc.m_bUseCustomAutoExposureMin = 0
                tc.m_bUseCustomAutoExposureMax = 0
            end
        end
    else
        cvar.r_modelAmbientMin:float(self.base_ambient)
        if globals.is_in_game then
            for _, tc in ipairs(entity.get_entities("CEnvTonemapController") or {}) do
                tc.m_bUseCustomBloomScale = 0
                tc.m_bUseCustomAutoExposureMin = 0
                tc.m_bUseCustomAutoExposureMax = 0
            end
        end
    end

    -- Grenade Radius & Dust2 Ball ESP
    if Menu.visuals.grenade_rad:get() and lp then
        if Menu.visuals.gr_molly:get() then
            local mc = Menu.visuals.gr_molly_col:get()
            entity.get_entities("CInferno", nil, function(e)
                render.circle_3d_outline(e:get_origin(), color(mc.r, mc.g, mc.b, math.floor(mc.a * e:get_bbox().alpha)), 125, 0, 1, 1.5)
            end)
        end
        if Menu.visuals.gr_smoke:get() then
            local sc = Menu.visuals.gr_smoke_col:get()
            entity.get_entities("CSmokeGrenadeProjectile", nil, function(e)
                if e.m_bDidSmokeEffect then
                    render.circle_3d_outline(e:get_origin(), color(sc.r, sc.g, sc.b, math.floor(sc.a * e:get_bbox().alpha)), 125, 0, 1, 1.5)
                end
            end)
        end
    end

    if Menu.visuals.ball_esp:get() then
        entity.get_entities(nil, true, function(e)
            if e:get_model_name() == "props/de_dust/hr_dust/dust_soccerball/dust_soccer_ball001.mdl" then
                local sp = render.world_to_screen(e:get_origin() + vector(0, 0, 18))
                if sp then
                    render.text(Core.fonts.consolas_sm, sp, color(255, 255, 255, 255), "c", e:is_visible() and "Ball HIT" or "Ball")
                end
                return true
            end
        end)
    end
end
-- Atmosphere (Glow Particles + Fog)
local Atmosphere = {
    parts = {},
    blobs = {},
    tex_glow = nil,
    tex_fog = nil
}

do
    local function make_tex(size, falloff, core)
        local px, c = {}, (size - 1) / 2
        for y = 0, size - 1 do
            for x = 0, size - 1 do
                local d = math.sqrt((x - c) ^ 2 + (y - c) ^ 2) / c
                local a = 0
                if not (d >= 1) then
                    a = math.exp(-d * d * falloff) * (1 - d * d) + core * math.exp(-d * d * falloff * 6)
                    if a > 1 then a = 1 end
                end
                table.insert(px, string.char(255, 255, 255, math.floor(a * 255 + 0.5)))
            end
        end
        local ok, img = pcall(render.load_image_rgba, table.concat(px), vector(size, size))
        return ok and img or nil
    end
    Atmosphere.tex_glow = make_tex(64, 5.5, 0.55)
    Atmosphere.tex_fog = make_tex(96, 3.0, 0)
end

function Atmosphere:draw_tex(img, center, size, col)
    if img then
        render.texture(img, center - vector(size * 0.5, size * 0.5), vector(size, size), col)
    else
        render.circle(center, col, size * 0.25, 0, 1)
    end
end

function Atmosphere:render()
    local lp = entity.get_local_player()
    if not lp then return end
    local w, h = render.screen_size().x, render.screen_size().y
    local cam_ang = render.camera_angles()
    local cam_pos = render.camera_position()
    local dt = math.min(globals.frametime, 0.05)
    local now = globals.realtime

    -- Fog
    if Menu.visuals.fog:get() and cam_ang then
        local dens = Menu.visuals.fg_density:get() * 0.01
        local fc = Menu.visuals.fg_col:get()
        local drift = Menu.visuals.fg_speed:get() * 0.06
        if Menu.visuals.fg_haze:get() then
            render.rect(vector(0, 0), vector(w, h), color(fc.r, fc.g, fc.b, math.floor(fc.a * dens * 0.10)))
        end
        local ppd = w / 100
        for i = 1, 16 do
            local b = self.blobs[i]
            if not b then
                b = {
                    yaw = utils.random_float(-180, 180),
                    pitch = utils.random_float(-6, 22),
                    size = utils.random_float(500, 1200),
                    v = utils.random_float(0.4, 1.4) * (not (math.random() >= 0.5) and -1 or 1),
                    phase = utils.random_float(0, 6.283),
                    a = utils.random_float(0.5, 1)
                }
                self.blobs[i] = b
            end
            b.yaw = ((b.yaw + b.v * drift * dt + 180) % 360) - 180
            local dy = ((b.yaw - cam_ang.y + 180) % 360) - 180
            if not (math.abs(dy) >= 100) then
                local x = w * 0.5 - dy * ppd
                local y = h * 0.5 + (b.pitch - cam_ang.x) * ppd
                local pulse = 0.8 + 0.2 * math.sin(now * 0.3 + b.phase)
                self:draw_tex(self.tex_fog, vector(x, y), b.size, color(fc.r, fc.g, fc.b, math.floor(fc.a * dens * 0.22 * b.a * pulse)))
            end
        end
        if Menu.visuals.fg_ground:get() then
            render.gradient(vector(0, h * 0.55), vector(w, h), color(fc.r, fc.g, fc.b, 0), color(fc.r, fc.g, fc.b, 0), color(fc.r, fc.g, fc.b, math.floor(fc.a * dens * 0.55)), color(fc.r, fc.g, fc.b, math.floor(fc.a * dens * 0.55)))
        end
        if Menu.visuals.fg_vignette:get() then
            local edge = color(0, 0, 0, math.floor(120 * dens))
            local clear = color(0, 0, 0, 0)
            local e = w * 0.12
            render.gradient(vector(0, 0), vector(e, h), edge, clear, edge, clear)
            render.gradient(vector(w - e, 0), vector(w, h), clear, edge, clear, edge)
        end
    end

    -- Glow Particles
    if Menu.visuals.particles:get() and cam_pos then
        local n = Menu.visuals.pt_amount:get()
        local R = Menu.visuals.pt_radius:get()
        local R2 = (R * 1.1) ^ 2
        local spd = Menu.visuals.pt_speed:get() * 0.6
        local base = Menu.visuals.pt_size:get()
        local c1, c2 = Menu.visuals.pt_col1:get(), Menu.visuals.pt_col2:get()
        local collide = Menu.visuals.pt_collide:get()
        local spawns, checks = 4, 6

        for i = 1, n do
            local p = self.parts[i]
            if not p then p = { alive = false }; self.parts[i] = p end
            if not p.alive then
                if spawns > 0 then
                    spawns = spawns - 1
                    local ang = utils.random_float(0, 6.2832)
                    local rad = R * math.sqrt(math.random())
                    local x = cam_pos.x + math.cos(ang) * rad
                    local y = cam_pos.y + math.sin(ang) * rad
                    local z = cam_pos.z + utils.random_float(-R * 0.3, R * 0.5)
                    local ok = true
                    if collide then
                        local gt = utils.trace_line(vector(x, y, cam_pos.z + 48), vector(x, y, cam_pos.z - 700), lp)
                        if gt.fraction >= 1 or not (gt.fraction > 0) then
                            ok = false
                        else
                            z = gt.end_pos.z + utils.random_float(Menu.visuals.pt_minh:get(), math.max(Menu.visuals.pt_minh:get() + 1, Menu.visuals.pt_maxh:get()))
                            if not (utils.trace_line(cam_pos, vector(x, y, z), lp).fraction >= 0.99) then ok = false end
                        end
                    end
                    if ok then
                        p.alive = true
                        p.x, p.y, p.z = x, y, z
                        p.vx, p.vy, p.vz = utils.random_float(-1, 1), utils.random_float(-1, 1), utils.random_float(0.15, 1)
                        p.life = utils.random_float(7, 15)
                        p.age = utils.random_float(0, p.life * 0.5)
                        p.k = utils.random_float(0.5, 1.25)
                        p.phase = utils.random_float(0, 6.283)
                        p.t = math.random()
                        p.vis = 1
                        p.nextc = now + utils.random_float(0.1, 0.4)
                    end
                end
            else
                p.age = p.age + dt
                p.x = p.x + p.vx * spd * dt + math.sin(now * 0.7 + p.phase) * 10 * dt
                p.y = p.y + p.vy * spd * dt + math.cos(now * 0.5 + p.phase * 1.3) * 10 * dt
                p.z = p.z + p.vz * spd * dt
                local d2 = (p.x - cam_pos.x) ^ 2 + (p.y - cam_pos.y) ^ 2 + (p.z - cam_pos.z) ^ 2
                if p.age >= p.life or d2 > R2 then
                    p.alive = false
                else
                    if collide and now >= p.nextc and checks > 0 then
                        checks = checks - 1
                        p.nextc = now + utils.random_float(0.25, 0.5)
                        p.seen = utils.trace_line(cam_pos, vector(p.x, p.y, p.z), lp).fraction >= 0.99
                    end
                    p.vis = lerp(p.vis, (collide and p.seen == false) and 0 or 1, 0.15)
                    local dist = math.sqrt(d2)
                    if p.vis > 0.02 and dist > 20 then
                        local fade = math.min(p.age / 1.5, 1) * math.min((p.life - p.age) / 1.5, 1)
                        local tw = Menu.visuals.pt_twinkle:get() and (0.65 + 0.35 * math.sin(now * 3 + p.phase)) or 1
                        local alpha = fade * (1 - d2 / (R * R)) * tw * p.vis
                        local sp = render.world_to_screen(vector(p.x, p.y, p.z))
                        if sp and alpha > 0.02 then
                            local s = base * p.k * clamp(260 / dist, 0.25, 3)
                            local r = c1.r + (c2.r - c1.r) * p.t
                            local g = c1.g + (c2.g - c1.g) * p.t
                            local b = c1.b + (c2.b - c1.b) * p.t
                            self:draw_tex(self.tex_glow, sp, s * 4, color(r, g, b, math.floor(255 * alpha * 0.55)))
                            if Menu.visuals.pt_core:get() then
                                self:draw_tex(self.tex_glow, sp, s * 1.4, color(255, 255, 255, math.floor(255 * alpha)))
                            end
                        end
                    end
                end
            end
        end
    end
end
-- ======================================================================
--  AI PEEK & MISC MODULES
-- ======================================================================
local AIPeek = {
    GROUPS = { Head = { 0 }, Chest = { 5 }, Stomach = { 3 }, Arms = { 17, 15 }, Legs = { 8, 7, 10, 9 } },
    ORDER = { "Head", "Chest", "Stomach", "Arms", "Legs" },
    peek = nil,
    retreat_pos = nil,
    cooldown = 0,
    overriding = false,
    state = "idle",
    anim = 0,
    refs = nil
}

function AIPeek:get_refs()
    if not self.refs then
        local function sel(name)
            return {
                head = ui.find("Aimbot", "Ragebot", "Selection", name, "Multipoint", "Head Scale"),
                body = ui.find("Aimbot", "Ragebot", "Selection", name, "Multipoint", "Body Scale"),
                hc = ui.find("Aimbot", "Ragebot", "Selection", name, "Hit Chance"),
                ba = ui.find("Aimbot", "Ragebot", "Safety", name, "Body Aim"),
                sp = ui.find("Aimbot", "Ragebot", "Safety", name, "Safe Points")
            }
        end
        self.refs = {
            weapons = { sel("SSG-08"), sel("Desert Eagle"), sel("Pistols") },
            dt = Core.refs.rage.doubletap,
            pa = Core.refs.rage.peek_assist,
            pa_retreat = Core.refs.rage.peek_retreat,
            min_dmg = Core.refs.rage.min_dmg
        }
    end
    return self.refs
end

function AIPeek:ovr(on)
    local r = self:get_refs()
    if not on then
        if not self.overriding then return end
        self.overriding = false
        pcall(function()
            r.dt:override()
            r.pa_retreat:override()
            for _, w in ipairs(r.weapons) do
                w.head:override(); w.body:override(); w.hc:override(); w.ba:override(); w.sp:override()
            end
        end)
        return
    end
    self.overriding = true
    local hc = Menu.misc.ap_hc:get()
    pcall(function()
        r.pa_retreat:override("On Shot")
        for _, w in ipairs(r.weapons) do
            w.head:override(100); w.body:override(100)
            if hc > 0 then w.hc:override(hc) end
            if Menu.misc.ap_unsafety:get() then w.ba:override("Default"); w.sp:override("Default") end
        end
    end)
end

function AIPeek:clear()
    self.peek = nil
    self.retreat_pos = nil
    self.cooldown = 0
    self:ovr(false)
    self.state = "idle"
end

function AIPeek:move_to(cmd, lp, pos)
    local d = pos - lp:get_origin()
    local vel = lp.m_vecVelocity
    if not (d:length2dsqr() >= 25) then
        local a = math.rad(vel:angles().y - cmd.view_angles.y)
        cmd.forwardmove = math.cos(a) * (-vel:length())
        cmd.sidemove = -math.sin(a) * (-vel:length())
        return true
    end
    local a = math.rad(d:angles().y - cmd.view_angles.y)
    cmd.forwardmove = math.cos(a) * 450
    cmd.sidemove = -math.sin(a) * 450
    return false
end

function AIPeek:createmove(cmd)
    local lp = entity.get_local_player()
    if not Menu.misc.ai_peek:get() or not lp or not lp:is_alive() or not self:get_refs().pa:get() then
        self:clear()
        return
    end
    local wpn = lp:get_player_weapon()
    local info = wpn and wpn:get_weapon_info()
    if not info then return end
    local idx = wpn:get_weapon_index()
    local wkey = idx == 40 and "SSG-08" or (idx == 1 and "Deagle" or (idx == 64 and "Revolver" or (info.weapon_type == 1 and "Pistols" or nil)))
    if not wkey or not Menu.misc.ap_weapons:get(wkey) then
        self:clear()
        return
    end

    local ready = info.max_clip1 > 0 and wpn.m_iClip1 > 0 and globals.curtime >= lp.m_flNextAttack and globals.curtime >= wpn.m_flNextPrimaryAttack
    local min_dmg = self:get_refs().min_dmg:get()

    if not self.peek then
        if not ready or cmd.in_forward or cmd.in_back or cmd.in_moveleft or cmd.in_moveright then
            self.state = "idle"
            return
        end
        if self.cooldown > 0 then
            self.cooldown = self.cooldown - globals.frametime
            return
        end
        self.cooldown = Menu.misc.ap_rate:get() * 0.01

        local ids = {}
        for _, name in ipairs(self.ORDER) do
            if Menu.misc.ap_hitboxes:get(name) then
                for _, id in ipairs(self.GROUPS[name]) do table.insert(ids, id) end
            end
        end
        if #ids == 0 then return end

        local max_r2 = Menu.misc.ap_range:get() ^ 2
        local steps = Menu.misc.ap_sim:get()
        local my_org = lp:get_origin()

        for _, en in ipairs(entity.get_players(true)) do
            if en:is_alive() and not en:is_dormant() and not ((en:get_origin() - my_org):length2dsqr() > max_r2) then
                local targets = {}
                for _, id in ipairs(ids) do
                    local pos = en:get_hitbox_position(id)
                    if pos then table.insert(targets, pos) end
                end
                if #targets > 0 then
                    local to_en = (en:get_origin() - my_org):angles().y
                    for _, side in ipairs({ 90, -90 }) do
                        local ctx = lp:simulate_movement()
                        for s = 1, steps do
                            cmd.view_angles.y = to_en + side
                            ctx:think(1)
                            if bit.band(ctx.flags, 1) == 0 then break end
                            local eye = ctx.origin + vector(0, 0, ctx.view_offset)
                            local hit = false
                            for _, tpos in ipairs(targets) do
                                local dmg = utils.trace_bullet(lp, eye, tpos, function(e) return e ~= lp and e:is_enemy() end)
                                if dmg and (dmg >= min_dmg or dmg >= en.m_iHealth) then hit = true; break end
                            end
                            if hit then
                                self.retreat_pos = my_org:clone()
                                self.peek = { target = en, origin = ctx.origin:clone(), mins = lp.m_vecMins:clone(), maxs = lp.m_vecMaxs:clone(), retreat = 0 }
                                break
                            end
                        end
                        if self.peek then break end
                    end
                end
            end
            if self.peek then break end
        end
    end

    if not self.peek then
        self.state = "idle"
        return
    end

    local pk = self.peek
    if not ready then
        self:clear()
        return
    end

    cmd.in_duck = false; cmd.in_jump = false; cmd.in_speed = false; cmd.in_forward = true
    self:ovr(true)

    if pk.retreat == 0 then
        local arrived = self:move_to(cmd, lp, pk.origin)
        self.state = "peek"
        if arrived then pk.retreat = 1 end
    else
        pk.retreat = pk.retreat + 1
        if self.retreat_pos then
            local home = self:move_to(cmd, lp, self.retreat_pos)
            self.state = "retreat"
            if home or pk.retreat > Menu.misc.ap_retreat:get() then self:clear() end
        else
            self:clear()
        end
    end
end

function AIPeek:render()
    local lp = entity.get_local_player()
    local armed = Menu.misc.ai_peek:get() and lp and lp:is_alive() and self:get_refs().pa:get()
    self.anim = smooth_lerp(self.anim, armed and 1 or 0, 10)
    if not (self.anim >= 0.02) then return end

    local acc = ui.get_style("Link Active")
    local a = math.floor(255 * self.anim)
    if Menu.misc.ap_visuals:get() and self.peek then
        local c = Menu.misc.ap_color:get()
        local o, mn, mx = self.peek.origin, self.peek.mins, self.peek.maxs
        local pts = {}
        for i = 0, 7 do
            pts[i] = render.world_to_screen(vector(o.x + ((i % 2 == 0) and mn.x or mx.x), o.y + ((math.floor(i / 2) % 2 == 0) and mn.y or mx.y), o.z + ((not (i >= 4)) and mn.z or mx.z)))
        end
        for _, edge in ipairs({ { 0, 1 }, { 1, 3 }, { 3, 2 }, { 2, 0 }, { 4, 5 }, { 5, 7 }, { 7, 6 }, { 6, 4 }, { 0, 4 }, { 1, 5 }, { 2, 6 }, { 3, 7 } }) do
            local p1, p2 = pts[edge[1]], pts[edge[2]]
            if p1 and p2 then
                render.line(p1, p2, color(c.r, c.g, c.b, math.floor(a * 0.9)))
            end
        end
    end

    local lbl = self.state == "peek" and "PEEKING" or (self.state == "retreat" and "RETREAT" or "ARMED")
    local txt = "AI PEEK   " .. lbl
    local sz = render.measure_text(Core.fonts.consolas_sm, nil, txt)
    local w, h = sz.x + 20, sz.y + 10
    local p = DragSystem:handle("ap_drag", vector(Menu.hidden.ap_x:get(), Menu.hidden.ap_y:get()), vector(w, h))
    Menu.hidden.ap_x:set(p.x)
    Menu.hidden.ap_y:set(p.y)
    draw_glass(p.x, p.y, w, h, acc, a)
    render.text(Core.fonts.consolas_sm, vector(p.x + 10, p.y + 5), color(255, 255, 255, a), nil, txt)
end
-- ======================================================================
--  MISC ENGINE (Jumpscout, Super Toss, Movement, Clantag, Trash Talk, Nickname)
-- ======================================================================
local Misc = {
    ct_last = "",
    ct_default = { "a", "ap", "apa", "apat", "apati", "apatia", "apatia", "apati", "apat", "apa", "ap", "a", "" },
    ct_type = { "~", "~a", "~ap", "~apa", "~apat", "~apati", "~apatia", "~apatia", "~apati", "~apat", "~apa", "~ap", "~a", "~", "" },
    tt_classic = {
        "1",
        "sit dog",
        "too slow",
        "nice resolver",
        "why so quiet",
        "better luck next round",
        "get good get apatia",
        "easy",
        "try harder",
        "owned"
    },
    tt_promo = {
        "apatia owns you",
        "get good get apatia t me apatiaLUA",
        "owned by apatia discord gg 26qBEHVPG",
        "imagine not using apatia",
        "apatia on top join t me apatiaLUA",
        "join discord gg 26qBEHVPG for apatia",
        "cant hit apatia aa",
        "apatia lua superior"
    },
    nick_orig = nil,
    nick_saved = false,
    nick_state = 0,
    nick_t = 0
}

function Misc:run_clantag()
    if not Menu.misc.clantag:get() then
        if self.ct_last ~= "" then
            common.set_clan_tag("")
            self.ct_last = ""
        end
        return
    end
    local seq = Menu.misc.ct_style:get() == "Typewriter" and self.ct_type or self.ct_default
    local idx = (math.floor(globals.tickcount / 20) % #seq) + 1
    local tag = seq[idx]
    if tag ~= self.ct_last then
        common.set_clan_tag(tag)
        self.ct_last = tag
    end
end

function Misc:run_nickname()
    if not globals.is_in_game or not Menu.misc.nickname:get() then
        if self.nick_state ~= 0 and self.nick_saved and self.nick_orig then
            common.set_name(self.nick_orig)
        end
        self.nick_state = 0
        self.nick_saved = false
        return
    end
    local lp = entity.get_local_player()
    if not lp then return end
    local now = common.get_unixtime()
    if self.nick_state == 0 then
        local nm = lp:get_name()
        if nm and nm ~= "" and not self.nick_saved then
            self.nick_orig = nm
            self.nick_saved = true
        end
        common.set_name("\n" .. string.rep(string.char(128, 191), 4))
        self.nick_state = 1
        self.nick_t = now
    elseif self.nick_state == 1 and now >= self.nick_t + 2 then
        common.set_name("\n")
        self.nick_state = 2
    elseif self.nick_state == 2 then
        if Menu.misc.nk_mode:get() == "ESP Nickname Breaker" then
            common.set_name(("\n"):rep(80) .. ("W"):rep(800))
        elseif now % Menu.misc.nk_delay:get() == 0 then
            local ent = entity.get(utils.random_int(1, globals.max_players), false)
            if ent and ent ~= lp then
                local ename = ent:get_name()
                if ename and ename ~= "" then
                    common.set_name(ename .. "\226\128\139")
                end
            end
        end
    end
end

function Misc:super_toss_angle(vel_throw, vel_lp, ang, move_yaw)
    local lp = entity.get_local_player()
    if not lp then return end
    local wpn = lp:get_player_weapon()
    if not wpn then return end
    if move_yaw and not wpn.m_bPinPulled and not (wpn.m_fThrowTime > 0) then return end
    local fwd = vector():angles(vector(ang.x, ang.y))
    local spd = vel_lp:length()
    local dot = fwd:dot(-vel_lp:normalized())
    local disc = 25 * dot * dot * spd * spd + 16 * vel_throw * vel_throw - 25 * spd * spd
    if not (disc >= 0) then return end
    local res = (fwd * ((math.sqrt(disc) - 5 * spd * dot) * 0.25) - vel_lp * 1.25) * (1 / vel_throw)
    if res.x == res.x and res.y == res.y then
        local out = res:angles()
        ang.x = out.x
        ang.y = out.y
    end
end

function Misc:createmove(cmd)
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then
        Core.refs.misc.air_strafe:override()
        return
    end

    if Menu.misc.jumpscout:get() then
        local wasd = common.is_button_down(87) or common.is_button_down(65) or common.is_button_down(83) or common.is_button_down(68)
        local st = get_player_state(lp)
        if wasd then
            Core.refs.misc.air_strafe:override(true)
        elseif st ~= "air" and st ~= "aircrouch" then
            Core.refs.misc.air_strafe:override(false)
        end
    else
        Core.refs.misc.air_strafe:override()
    end

    if Menu.misc.fast_ladder:get() and lp.m_MoveType == 9 then
        local cam = render.camera_angles()
        cmd.view_angles.y = math.floor(0.5 + cmd.view_angles.y)
        cmd.view_angles.z = 0
        if cmd.forwardmove > 0 and not (cam.y >= 45) then
            cmd.view_angles.x = 89
            cmd.in_moveright = 1; cmd.in_moveleft = 0; cmd.in_forward = 0; cmd.in_back = 1
            if cmd.sidemove == 0 then cmd.view_angles.y = cmd.view_angles.y + 90
            elseif not (cmd.sidemove >= 0) then cmd.view_angles.y = cmd.view_angles.y + 150
            elseif cmd.sidemove > 0 then cmd.view_angles.y = cmd.view_angles.y + 30 end
        elseif not (cmd.forwardmove >= 0) and not (cam.y >= 45) then
            cmd.view_angles.x = 89
            cmd.in_moveleft = 1; cmd.in_moveright = 0; cmd.in_forward = 1; cmd.in_back = 0
            if cmd.sidemove == 0 then cmd.view_angles.y = cmd.view_angles.y + 90
            elseif cmd.sidemove > 0 then cmd.view_angles.y = cmd.view_angles.y + 150
            elseif not (cmd.sidemove >= 0) then cmd.view_angles.y = cmd.view_angles.y + 30 end
        end
    end

    if Menu.misc.edge_stop:get() then
        local sim = lp:simulate_movement()
        sim:think(5)
        if not (sim.velocity.z >= 0) then cmd.block_movement = 2 end
    end

    if Menu.misc.no_fall:get() and bit.band(lp.m_fFlags, 1) == 0 and not (lp.m_vecVelocity.z >= -400) then
        local org = lp:get_origin()
        if not (utils.trace_line(org, org - vector(0, 0, 65), lp).fraction >= 1) then
            cmd.in_duck = true
        end
    end

    if Menu.misc.super_toss:get() then
        local wpn = lp:get_player_weapon()
        local info = wpn and wpn:get_weapon_info()
        if info and info.weapon_type == 9 and (wpn.m_fThrowTime or 0) ~= 0 then
            local sim = lp:simulate_movement()
            sim:think()
            local tv = math.clamp(info.throw_velocity * 0.9, 15, 750) * ((wpn.m_flThrowStrength or 0) * 0.7 + 0.3)
            self:super_toss_angle(tv, sim.velocity:clone(), cmd.view_angles, cmd.move_yaw)
        end
    end

    if Menu.misc.fd_speed:get() and Core.refs.antiaim.fake_duck:get() then
        cmd.in_speed = false
    end
    if Menu.misc.fd_freeze:get() then
        local gr = entity.get_game_rules()
        if gr and gr.m_bFreezePeriod and Core.refs.antiaim.fake_duck:get() then
            cmd.in_duck = true
        end
    end

    if Menu.misc.ball_aim:get() then
        entity.get_entities(nil, true, function(e)
            if e:get_model_name() == "props/de_dust/hr_dust/dust_soccerball/dust_soccer_ball001.mdl" and e:is_visible() then
                local dir = (e:get_origin() - lp:get_eye_position()):normalized()
                cmd.view_angles = vector(-math.deg(math.asin(dir.z)), math.deg(math.atan2(dir.y, dir.x)), 0)
                return true
            end
        end)
    end
end
-- ======================================================================
--  EVENTS REGISTRATION
-- ======================================================================
local session_start = globals.realtime
local base_minutes = stats_data.time or 0
local last_saved_min = 0

events.render:set(function()
    sidebar_anim:animate()
    pui.sidebar(sidebar_anim:get_animated_text(), "sparkles")

    Visuals:render_island()
    Visuals:render_watermark()
    Visuals:render_center_indicator()
    Visuals:render_keybinds()
    Visuals:render_netgraph()
    Visuals:render_logs()
    Visuals:render_side_indicators()
    Visuals:render_misc_hud()
    Visuals:update_world()
    Atmosphere:render()
    AIPeek:render()

    if AAEngine.wb_active and Menu.aa.walk_break:get() and Menu.aa.wb_hud:get() then
        local sc = render.screen_size()
        local broken = AAEngine.wb_dist > 64
        render.text(Core.fonts.consolas, vector(sc.x * 0.5, sc.y * 0.5 + 110), broken and color(120, 255, 140, 255) or color(255, 200, 90, 255), "c", string.format("WALK BREAK   %s   %d u", broken and "LC BROKEN" or "LC intact", math.floor(AAEngine.wb_dist)))
    end

    if Menu.aa.telemetry:get() and Menu.aa.tel_panel:get() and AAEngine.tel.hits > 0 then
        local rows = {}
        for k, n in pairs(AAEngine.tel.by_layer) do table.insert(rows, { key = k, n = n }) end
        table.sort(rows, function(a, b) return a.n > b.n end)
        local lines = { string.format("AA telemetry   head %d / hits %d", AAEngine.tel.heads, AAEngine.tel.hits) }
        for i = 1, math.min(5, #rows) do table.insert(lines, string.format("%2d  %s", rows[i].n, rows[i].key)) end
        local w, h = 150, 12 + #lines * 14
        local sc = render.screen_size()
        draw_glass(20, sc.y * 0.62, w, h, ui.get_style("Link Active"), 255)
        for i, l in ipairs(lines) do
            render.text(Core.fonts.consolas, vector(30, sc.y * 0.62 + 6 + (i - 1) * 14), color(255, 255, 255, 255), nil, l)
        end
    end

    local smin = math.floor((globals.realtime - session_start) / 60)
    if smin > last_saved_min then
        stats_data.time = base_minutes + smin
        last_saved_min = smin
        Menu.home.stat_time:name("\v\f<timer>  \rTime Spent: \v" .. string.format("%dh %dm", math.floor(stats_data.time / 60), stats_data.time % 60))
    end
end)

events.createmove:set(function(cmd)
    local max_t = Menu.misc.max_ticks:get() and Menu.misc.max_ticks_val:get() or 16
    cvar.sv_maxusrcmdprocessticks:int(max_t)
    cvar.sv_maxunlag:float(Menu.misc.fake_latency:get() and 0.4 or 0.2, true)
    cvar.mp_teammates_are_enemies:int(Menu.misc.teammates_aim:get() and 1 or 0)
    utils.console_exec(Menu.visuals.dis_radar:get() and "cl_drawhud_force_radar -1" or "cl_drawhud_force_radar 0")

    if DragSystem.block_input then
        cmd.in_attack = false
        cmd.in_attack2 = false
    end

    local cam_ang = render.camera_angles()
    local cam_lp = entity.get_local_player()
    if Menu.visuals.dyn_cam:get() and cam_lp and cam_lp:is_alive() then
        local rad = math.rad(cam_ang.y)
        local lat = cam_lp.m_vecVelocity.x * (-math.sin(rad)) + cam_lp.m_vecVelocity.y * math.cos(rad)
        if not (math.abs(lat) >= 12.5) then lat = 0 end
        Visuals.lat_vel = Visuals.lat_vel + (lat - Visuals.lat_vel) * 10 * globals.frametime
        Visuals.lean = clamp(Visuals.lean + (-Visuals.lat_vel * 0.04 - Visuals.lean) * 40 * globals.frametime, -15, 15)
        render.camera_angles(vector(cam_ang.x, cam_ang.y, Visuals.lean))
    elseif Visuals.lean ~= 0 or Visuals.lat_vel ~= 0 then
        Visuals.lean = 0
        Visuals.lat_vel = 0
        render.camera_angles(vector(cam_ang.x, cam_ang.y, 0))
    end

    AAEngine:createmove(cmd)
    AIPeek:createmove(cmd)
    Misc:createmove(cmd)
end)

events.post_update_clientside_animation:set(function(lp)
    if lp == entity.get_local_player() then
        pcall(function() AAEngine:run_animations(lp) end)
    end
end)

events.grenade_override_view:set(function(e)
    if not Menu.misc.super_toss:get() then return end
    local lp = entity.get_local_player()
    local wpn = lp and lp:get_player_weapon()
    local info = wpn and wpn:get_weapon_info()
    if info and info.weapon_type == 9 then
        local tv = math.clamp(info.throw_velocity * 0.9, 15, 750) * ((wpn.m_flThrowStrength or 0) * 0.7 + 0.3)
        Misc:super_toss_angle(tv, e.velocity, e.angles, nil)
    end
end)

events.net_update_end:set(function()
    Misc:run_clantag()
    Misc:run_nickname()
end)

events.aim_fire:set(function(e)
    if AIPeek.peek then AIPeek:clear() end
end)

events.aim_ack:set(function(e)
    if not e then return end
    if e.state ~= "death" and e.state ~= "player death" and e.state ~= "unregistered shot" then
        Visuals.shots = Visuals.shots + 1
        if e.state == nil then Visuals.hits = Visuals.hits + 1 end
        Visuals.hit_ratio = math.floor(Visuals.hits / math.max(1, Visuals.shots) * 100)
    end

    if e.aim and Menu.visuals.hit_marker:get() then
        table.insert(Visuals.marks, { pos = e.aim, t = 3 })
    end

    if e.state == nil and Menu.visuals.hit_sound:get() then
        local kill_only = Menu.visuals.hs_mode:get() == "Only on Kill"
        if not kill_only or (e.target and not e.target:is_alive()) then
            local vol = Menu.visuals.hs_vol:get() / 100
            local snd = Menu.visuals.hs_snd:get()
            if vol > 1.0 then
                utils.console_exec(string.format("playvol %s 1.0; playvol %s %.2f", snd, snd, math.min(1.0, vol - 1.0)))
            else
                utils.console_exec(string.format("playvol %s %.2f", snd, vol))
            end
        end
    end

    if Menu.visuals.log_events:get() and Menu.visuals.log_types:get("Aimbot") then
        if e.state == nil then
            Logger.events.hit(e)
        else
            Logger.events.miss(e)
        end
    end
end)

events.player_hurt:set(function(e)
    local lp = entity.get_local_player()
    if not lp then return end
    local vic = entity.get(e.userid, true)
    local att = entity.get(e.attacker, true)
    if vic == lp and att and att ~= lp then
        AAEngine.hurt_tick = globals.tickcount
        if Menu.aa.telemetry:get() then
            AAEngine.tel.hits = AAEngine.tel.hits + 1
            if e.hitgroup == 1 then
                AAEngine.tel.heads = AAEngine.tel.heads + 1
                local k = AAEngine.snap.layer .. (AAEngine.snap.flags ~= "" and ("+" .. AAEngine.snap.flags) or "")
                AAEngine.tel.by_layer[k] = (AAEngine.tel.by_layer[k] or 0) + 1
            end
        end
    end
    if Menu.visuals.log_events:get() and Menu.visuals.log_types:get("Damage") then
        Logger.events.damage(e)
    end
end)

events.bullet_impact:set(function(e)
    local lp = entity.get_local_player()
    if not lp or not lp:is_alive() then return end
    local en = entity.get(e.userid, true)
    if not en or en:is_dormant() or not en:is_enemy() then return end
    local p0 = en:get_eye_position()
    local head = lp:get_hitbox_position(4)
    if not p0 or not head then return end

    local dx, dy, dz = e.x - p0.x, e.y - p0.y, e.z - p0.z
    local len2 = math.max(dx * dx + dy * dy + dz * dz, 0.0001)
    local t = clamp(((head.x - p0.x) * dx + (head.y - p0.y) * dy + (head.z - p0.z) * dz) / len2, 0, 1)
    local dist = math.sqrt((head.x - (p0.x + dx * t)) ^ 2 + (head.y - (p0.y + dy * t)) ^ 2 + (head.z - (p0.z + dz * t)) ^ 2)

    if Menu.aa.shot_react:get() and not (dist > Menu.aa.sr_radius:get()) then
        local tick = globals.tickcount
        AAEngine.react_until = tick + Menu.aa.sr_hold:get()
        if tick - AAEngine.react_last > 192 then AAEngine.react_count = 0 end
        AAEngine.react_count = AAEngine.react_count + 1
        AAEngine.react_last = tick
        AAEngine.rb_force = true
        AAEngine.sw_sign = -AAEngine.sw_sign
        AAEngine.ext_roll_sign = -AAEngine.ext_roll_sign
        if AAEngine.react_count >= Menu.aa.sr_esc:get() then
            AAEngine.sw_fwd = true
            AAEngine.sw_fwd_next = AAEngine.cyc + 2
            AAEngine.react_count = 0
        end
    end

    if not (dist >= 64) and globals.tickcount ~= AAEngine.okak_tick and not en:is_bot() then
        local tc = globals.tickcount
        utils.execute_after(0.01, function()
            if tc - AAEngine.hurt_tick ~= 0 then
                stats_data.avoided = (stats_data.avoided or 0) + 1
                Menu.home.stat_avoided:name("\v\f<shield> \rAvoided Shots: \v" .. stats_data.avoided)
            end
        end)
        AAEngine.okak_tick = tc
    end
end)

events.player_death:set(function(e)
    local lp = entity.get_local_player()
    if not lp then return end
    local current_map = current_map_name()
    if current_map and match_stats.map and current_map ~= match_stats.map then
        reset_match_stats(current_map)
    elseif current_map and not match_stats.map then
        match_stats.map = current_map
    end
    local vic = entity.get(e.userid, true)
    local att = entity.get(e.attacker, true)
    if vic == lp then
        match_stats.deaths = match_stats.deaths + 1
        stats_data.deaths = (stats_data.deaths or 0) + 1
    end
    if att == lp and vic and vic ~= lp then
        match_stats.kills = match_stats.kills + 1
        Visuals:push_island("kill_" .. (vic:get_name() or ""), "Kill", vic:get_name() or "", "skull", 2)
        if not vic:is_bot() then
            stats_data.kills = (stats_data.kills or 0) + 1
            Menu.home.stat_kills:name("\v\f<skull>  \rKills: \v" .. stats_data.kills)
        end
        if Menu.misc.trashtalk:get() then
            local mode = Menu.misc.tt_mode:get()
            local pool = {}
            if mode ~= "Promo" then
                for _, s in ipairs(Misc.tt_classic) do table.insert(pool, s) end
            end
            if mode ~= "Classic" then
                for _, s in ipairs(Misc.tt_promo) do table.insert(pool, s) end
            end
            if #pool > 0 then
                utils.console_exec("say " .. pool[utils.random_int(1, #pool)])
            end
        end
    end
end)

events.item_purchase:set(function(e)
    if not Menu.visuals.log_events:get() or not Menu.visuals.log_types:get("Purchase") then return end
    local pl = entity.get(e.userid, true)
    if pl and pl:is_enemy() then
        Logger:invent("purchase", { (pl:get_name() or "Enemy"), " bought ", tostring(e.weapon):gsub("weapon_", "") }, nil, ui.get_style("Link Active"))
    end
end)

pcall(function()
    events.game_newmap:set(function()
        reset_match_stats(current_map_name())
    end)
end)
pcall(function()
    events.cs_game_disconnected:set(function()
        reset_match_stats(nil)
    end)
end)

events.shutdown:set(function()
    AAEngine:reset()
    AIPeek:clear()
    Core.refs.visuals.remove_scope:override()
    Core.refs.misc.air_strafe:override()
    Core.refs.misc.fake_latency:override()
    Core.refs.antiaim.leg_movement:override()
    cvar.r_aspectratio:float(Visuals.base_asp or 0)
    cvar.viewmodel_offset_x:float(Visuals.base_vm.x, true)
    cvar.viewmodel_offset_y:float(Visuals.base_vm.y, true)
    cvar.viewmodel_offset_z:float(Visuals.base_vm.z, true)
    cvar.viewmodel_fov:float(Visuals.base_vm.fov, true)
    cvar.cl_bobamt_vert:float(Visuals.base_bob.vert, true)
    cvar.cl_bobamt_lat:float(Visuals.base_bob.lat, true)
    cvar.cl_bob_lower_amt:int(Visuals.base_bob.lower, true)
    cvar.cl_bobup:float(Visuals.base_bob.up, true)
    cvar.cl_bobcycle:float(Visuals.base_bob.cycle, true)
    cvar.r_modelAmbientMin:float(Visuals.base_ambient)
    cvar.sv_maxunlag:float(0.2, true)
    cvar.sv_maxusrcmdprocessticks:int(16)
    cvar.mp_teammates_are_enemies:int(0)
    utils.console_exec("cl_drawhud_force_radar 0")
    if Misc.ct_last ~= "" then common.set_clan_tag("") end
    if Misc.nick_state ~= 0 and Misc.nick_saved and Misc.nick_orig then
        common.set_name(Misc.nick_orig)
    end
    for _, mname in ipairs({ "vgui_white", "vgui/hud/800corner1", "vgui/hud/800corner2", "vgui/hud/800corner3", "vgui/hud/800corner4" }) do
        local m = materials.get(mname)
        if m then m:alpha_modulate(1); m:color_modulate(color(255, 255, 255, 255)) end
    end
    db.apatia_stats = stats_data
end)
