local ADDON_NAME, P = ...
-- A sound when new mail arrives. Off until you switch it on; pick the sound in the options (Alt-click the minimap
-- button). Your own sound: save it as Media\mysound.ogg (or .mp3) in the Postage folder and pick "Your own sound".
local S = {}
P.Sounds = S
local MEDIA = "Interface\\AddOns\\Postage\\Media\\"

-- the sound files that ship with the add-on, then the game's own sounds
S.LIST = {
    { key = "mail_chime", name = "Mail chime", files = { "mailsnd_mail_chime.ogg" } },
    { key = "doorbell", name = "Doorbell", files = { "mailsnd_doorbell.ogg" } },
    { key = "typewriter_bell", name = "Typewriter bell", files = { "mailsnd_typewriter_bell.ogg" } },
    { key = "letter_swish", name = "Letter swish and ding", files = { "mailsnd_letter_swish.ogg" } },
    { key = "glass", name = "Glass ting", files = { "mailsnd_glass.ogg" } },
    { key = "arpeggio_up", name = "Marimba, going up", files = { "mailsnd_arpeggio_up.ogg" } },
    { key = "arpeggio_down", name = "Marimba, going down", files = { "mailsnd_arpeggio_down.ogg" } },
    { key = "xylophone", name = "Xylophone", files = { "mailsnd_xylophone.ogg" } },
    { key = "harp", name = "Harp sweep", files = { "mailsnd_harp.ogg" } },
    { key = "sparkle", name = "Sparkle", files = { "mailsnd_sparkle.ogg" } },
    { key = "fanfare", name = "Little fanfare", files = { "mailsnd_fanfare.ogg" } },
    { key = "coins", name = "Coins", files = { "mailsnd_coins.ogg" } },
    { key = "double_blip", name = "Two blips", files = { "mailsnd_double_blip.ogg" } },
    { key = "pop", name = "Pop", files = { "mailsnd_pop.ogg" } },
    { key = "soft_gong", name = "Soft gong", files = { "mailsnd_soft_gong.ogg" } },
    { key = "cash_register", name = "Cash register", files = { "cash_register.ogg", "kaching.mp3" } },
    { key = "money", name = "Money", files = { "money.ogg", "money.mp3" } },
    { key = "iceyay", name = "Yay Yayee", files = { "iceyay.ogg", "iceyay.mp3" } },
    { key = "yeahboy", name = "Yeah Boyyy", files = { "yeahboy.ogg", "yeahboy.mp3" } },
    { key = "sonic", name = "Sonic coin", files = { "soniccoin.ogg", "soniccoin.mp3" } },
    { key = "register", name = "Cash register (synth)", files = { "register_synth.ogg" } },
    { key = "soft", name = "Soft register ding", files = { "register_soft.ogg" } },
    { key = "bell", name = "Bell ding", files = { "bell_ding.ogg" } },
    { key = "clink", name = "Single coin clink", files = { "coin_clink.ogg" } },
    { key = "jingle", name = "Coins jingling", files = { "coin_jingle.ogg" } },
    { key = "pour", name = "Pile of coins", files = { "coin_pour.ogg" } },
    { key = "tell", name = "Game: whisper", kit = "TELL_MESSAGE", id = 3081 },
    { key = "coin_sell", name = "Game: vendor coins", kit = "LOOT_WINDOW_COIN_SELL", id = 891 },
    { key = "quest_done", name = "Game: quest complete", kit = "IG_QUEST_LIST_COMPLETE", id = 878 },
    { key = "levelup", name = "Game: level up", kit = "LEVELUP", id = 888 },
    { key = "ready", name = "Game: ready check", kit = "READY_CHECK", id = 8960 },
    { key = "raidwarn", name = "Game: raid warning", kit = "RAID_WARNING", id = 8959 },
    { key = "ah_open", name = "Game: auction house bell", kit = "AUCTION_WINDOW_OPEN", id = 5274 },
    { key = "ah_close", name = "Game: auction house close", kit = "AUCTION_WINDOW_CLOSE", id = 5275 },
    { key = "ping", name = "Game: map ping", kit = "MAP_PING", id = 3175 },
    { key = "check_on", name = "Game: checkbox click", kit = "IG_MAINMENU_OPTION_CHECKBOX_ON", id = 856 },
    { key = "mine", name = "Your own sound (Media\\mysound.ogg or .mp3)", files = { "mysound.ogg", "mysound.mp3" } },
}

local NAMES, ORDER = {}, {}
for _, e in ipairs(S.LIST) do NAMES[e.key] = e.name ORDER[#ORDER + 1] = e.key end
S.NAMES, S.ORDER = NAMES, ORDER

local function Find(key) for _, e in ipairs(S.LIST) do if e.key == key then return e end end return S.LIST[1] end
function S.Current() return Find(P.db and P.db.mailSoundKey or "mail_chime") end

-- extra sounds added by another file (PersonalSounds.lua keeps the ones you copied in yourself)
function S.Add(key, name, file)
    if NAMES[key] then return end
    local e = { key = key, name = name, file = file, dir = "personal\\" }
    table.insert(S.LIST, #S.LIST, e)      -- before "Your own sound", which stays last
    NAMES[key] = name
    table.insert(ORDER, #ORDER, key)
end

function S.PlayEntry(e)
    local files = e.files or (e.file and { e.file })
    if files then
        for _, f in ipairs(files) do
            local ok, will = pcall(PlaySoundFile, MEDIA .. (e.dir or "") .. f, "Master")
            if ok and will ~= false then return true end   -- some clients return nothing for a file that plays fine
        end
        return false
    end
    local id = (SOUNDKIT and SOUNDKIT[e.kit]) or e.id
    local ok = id and pcall(PlaySound, id, "Master")
    return ok and true or false
end

-- says why nothing is heard when you press "Play it": a file the game does not have (new files need a full restart of the
-- game, not just a reload) or the game's sound effects switched off
local function Explain(e, ok)
    if not P.Print then return end
    local sfxOff = GetCVar and GetCVar("Sound_EnableSFX") == "0"
    if not ok then
        if e.key == "mine" then P.Print("no sound found: save yours as Media\\mysound.ogg or mysound.mp3 in the Postage folder")
        else P.Print("the game could not play \"" .. tostring(e.name) .. "\". A sound file added while the game was running is only found after you quit and restart the game (a reload is not enough).") end
    end
    if sfxOff then P.Print("Sound effects are switched off in the game's sound settings, which can keep this silent.") end
end

function S.Play(key, verbose)
    local e = key and Find(key) or S.Current()
    if verbose and P.Print then
        -- say exactly what is asked of the game, so a silent button can be told apart from a button that does nothing
        local files = e.files or (e.file and { e.file })
        P.Print("playing: " .. tostring(e.name) .. (files and (" (" .. MEDIA .. (e.dir or "") .. files[1] .. ")") or (" (game sound " .. tostring(e.kit or e.id) .. ")")))
    end
    local ok = S.PlayEntry(e)
    if not ok then S.PlayEntry(Find("tell")) end
    if verbose or not ok then Explain(e, ok) end
end

local last = 0
local f = CreateFrame("Frame")
f:RegisterEvent("UPDATE_PENDING_MAIL")
f:SetScript("OnEvent", function()
    if not (P.db and P.db.mailSound) then return end
    if HasNewMail and not HasNewMail() then return end
    if MailFrame and MailFrame:IsShown() then return end         -- you are at the mailbox already
    local now = GetTime()
    if now - last < 3 then return end
    last = now
    pcall(S.Play)
end)
