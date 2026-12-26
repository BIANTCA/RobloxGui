--[==[
================================================================================
 HubGui  v7.0  -  Multi-skin Roblox UI library
 One API, five visual styles: "bulb", "luaCxre", "luzara", "nova", "jh".
================================================================================

 TABLE OF CONTENTS
   1. Quick start
   2. Hub:Init(config)  - every configuration option
   3. Key system (custom key / keyless)
   4. Splash (loading) screen
   5. Window behaviour: snap, clamp, mobile anti-overlap
   6. Tabs
   7. Sections
   8. Elements: Button, Toggle, Slider, Dropdown, Input, Keybind, Paragraph
   9. Settings tab helpers (CreateSettings*)
  10. Notifications and confirmation dialogs
  11. Window / utility methods
  12. Flags and config saving
  13. Languages and themes
  14. Argument aliases / forgiving calls
  15. Notes

--------------------------------------------------------------------------------
 1. QUICK START
--------------------------------------------------------------------------------
   local Hub = loadstring(game:HttpGet("<url of this file>"))()

   Hub:Init({
       Name  = "My Script",
       Style = "luaCxre",          -- bulb | luaCxre | luzara | nova | jh
       keySystem = "Anjay",        -- optional. Omit it and the script is keyless.
   })

   local tab = Hub:CreateTab({Name = "Main", Icon = 4483362458})
   tab:CreateSection({Name = "Combat"})
   tab:CreateToggle({
       Name = "Aimbot", Flag = "aim", CurrentValue = false,
       Callback = function(state) print("Aimbot:", state) end,
   })
   tab:CreateSlider({
       Name = "FOV", Range = {30, 120}, Increment = 1, CurrentValue = 70, Suffix = " deg",
       Callback = function(v) print(v) end,
   })

 Hub:Init(...) must be called before any Create* method. Hub:Init yields while the
 key window is open (key system only). The splash screen does NOT block the script:
 tabs and elements can be created while it is playing.

--------------------------------------------------------------------------------
 2. Hub:Init(config)   (config may also be a plain string = Name)
--------------------------------------------------------------------------------
 Option names are case-insensitive (keySystem == KeySystem == keysystem).

 Identity
   Name              string    Window / brand title. Default depends on the style.
   Subtitle          string    Small text under the title (style dependent).
   Badge             string    Version badge text (style dependent). Default "v<version>".
   Icon              number|string  Roblox asset id for the brand / launcher icon.
   Style             string    "bulb" | "luaCxre" | "luzara" | "nova" | "jh".
                               Aliases: Skin, UIStyle. Unknown value -> "bulb".
   Theme             string    Theme name (each style has its own list; see the Theme
                               dropdown in Settings). Saved choice wins if Theme is omitted.

 Window
   Size              UDim2     Only the Offset part is used (width/height in pixels).
   InitialScale      number    Scale applied to the base size (style dependent default).
   Resizable         boolean   Show the resize handle. Default true.
   Draggable         boolean   Drag the window by its header. Default true.
   Search            boolean   Show the search box (Ctrl+K focuses it). Default true.
   StartHidden       boolean   Create the window closed (only the launcher button shows).
   ShowStats         boolean   Show FPS / ping on the launcher pill while closed. Default true.
   ToggleButton      boolean   Show the round launcher button. Default true.
   ToggleButtonPosition  UDim2 Initial position of the launcher button.
   ToggleKey         Enum.KeyCode  Key that shows / hides the window. Default RightShift.
                               (Can be rebound by the user in Settings.)
   DefaultTab        string|number  Tab (name or index) selected when it is created.
   HoldToDelete      boolean   Hold a tab button to delete it. Default true.
   HoldDeleteTime    number    Seconds to hold. Default 0.8.
   Version           number    Required GUI version (see notes). Default = current (6).

 Window behaviour (new, also exposed in the Settings tab)
   SnapToEdges       boolean   Window sticks to screen edges / center while dragging. Default true.
   SnapDistance      number    Snap range in pixels (2-60). Default 12.
   ClampWindow       boolean   Keep the window inside the screen. Default true.
   MobileAntiOverlap boolean   Mobile layout protection (see section 5). Default true.

 Notifications
   NotifyPosition    string    "topright", "topleft", "bottomright", "bottomleft"
                               (nova / luzara also accept "topcenter" / "bottomcenter").
   LoadedNotification boolean  Show the "loaded" toast after startup. Default true.
   NotifyTitle, NotifyContent, NotifyDuration, NotifyImage   Customise that toast.

 Language / translation
   Language          string    "Default (Script)", "English" or "Indonesian".
   SourceLanguage    string    Language code of your script text (default autodetect).
   TranslateEmail    string    Optional e-mail for a higher MyMemory translation quota.

 Config saving
   ConfigSaving      boolean   Save flags to a JSON file (needs writefile). Default true.
   FolderName        string    Config folder. Default depends on the style.
   FileName          string    Config file.   Default "default.json".

 Startup
   keySystem         see section 3.
   Splash            see section 4 (boolean or table).
   SplashTitle, SplashSubtitle, SplashDuration, SplashIcon    see section 4.

 Returns the Hub table. Other Hub functions:
   Hub:GetStyle()            -> string, the active style name.
   Hub:GetStyles()           -> {"bulb","luaCxre","luzara","nova","jh"}
   Hub:SetSplashStatus(text) -> boolean, replace the splash status line (section 4).

--------------------------------------------------------------------------------
 3. KEY SYSTEM
--------------------------------------------------------------------------------
 No keySystem option  ->  keyless, the window opens normally.

 Hub:Init({keySystem = "Anjay"})                       -- one custom key
 Hub:Init({keySystem = {"Anjay", "Vip-2026"}})         -- several valid keys
 Hub:Init({keySystem = function(key) return key == "x" end})   -- custom validator
 Hub:Init({keySystem = {                               -- full configuration
     Key           = "Anjay",            -- string or {"a","b"}  (alias: Keys)
     Validate      = function(key)       -- optional; return true, or false, "error text"
                         return key == "Anjay"
                     end,
     Title         = "My Script",        -- key window title (default: Name)
     Subtitle      = "Key System",
     Note          = "Get your key from our Discord.",
     Link          = "https://discord.gg/xxxx",   -- adds a "Get Key" button (copies link)
     SaveKey       = true,               -- remember a valid key (default true)
     MaxAttempts   = 0,                  -- 0 = unlimited
     CaseSensitive = true,
 }})

 Behaviour
   * The key window is shown BEFORE the main window; Hub:Init yields until it is done.
   * Valid key  -> splash screen (if enabled) -> main window.
   * Cancel / too many attempts -> the GUI is destroyed and Hub:Init raises an error
     ("Script stopped"), so the rest of your script does not run.
   * A saved key is checked silently on the next launch (no window if still valid).
   * Settings tab gets a "Forget Saved Key" button when SaveKey is on.

--------------------------------------------------------------------------------
 4. SPLASH (LOADING) SCREEN
--------------------------------------------------------------------------------
 Shown after the key check (if any). Displays the script title, an icon, a progress
 bar and a status line, then fades out and reveals the main window.

   Splash          boolean | table   false = disabled. Default true.
                   Table form: {Title=, Subtitle=, Duration=, Icon=}
   SplashTitle     string    Default: Name.
   SplashSubtitle  string    Default: Subtitle, or "Loading script...".
   SplashDuration  number    Seconds (0.5 - 15). Default 2.2.
   SplashIcon      number    Asset id. Default: Icon, or the built-in icon.

   Hub:SetSplashStatus("Loading ESP...")   -- change the status line while it is visible

 Users can turn the splash off permanently with "Show Splash Screen" in Settings.

--------------------------------------------------------------------------------
 5. WINDOW BEHAVIOUR  (all options also live in the Settings tab)
--------------------------------------------------------------------------------
   Snap to Edges      While dragging, the window snaps to the screen edges and to the
                      screen center when closer than SnapDistance pixels.
   Snap Distance      Slider, 4 - 40 px.
   Keep Window On Screen (clamp)
                      The window can never be dragged / resized outside the visible
                      screen (the Roblox top bar area is respected). It is also
                      re-fitted when the screen size or orientation changes.
   Mobile Anti-Overlap (touch devices)
                      * Window size is capped to the screen, top bar excluded.
                      * The window moves up while the on-screen keyboard is open
                        (when a TextBox inside the GUI is focused) and returns after.
                      * The launcher button is hidden while the window is open so it
                        does not cover the UI.
                      * Notifications are narrowed and moved below the top bar.
   Reset Window       Button: center the window and restore the default size.
   Show Splash Screen Toggle (applies on next launch).

--------------------------------------------------------------------------------
 6. TABS
--------------------------------------------------------------------------------
   local tab = Hub:CreateTab("Main", 4483362458)
   local tab = Hub:CreateTab({Name = "Main", Icon = 4483362458, Description = "...", Expanded = true})

   Config: Name, Icon (asset id), Description, Expanded (select this tab immediately).
   Returned tab object:
     tab.Name, tab.TabContent, tab.Frame
     tab:Select()   tab:Delete(confirm?)   tab:Destroy()   tab:Exists()
     tab:Create<Anything>(...)   every element method below works on a tab object.
   Holding a tab button deletes it (if HoldToDelete is true) after a confirmation.

   Hub:DeleteTab(tabOrNameOrIndex, confirm)   -> boolean
   Hub:GetTab(nameOrIndex)  Hub:GetTabs()  Hub:SelectTab(tabOrNameOrIndex)

--------------------------------------------------------------------------------
 7. SECTIONS
--------------------------------------------------------------------------------
   local root, sec = tab:CreateSection({Name = "Combat", Description = "...", Icon = 123, Expanded = true})
   Config: Name, Description, Icon, Expanded (default true) / Collapsed.
   Every element created after CreateSection goes into that section until the next
   CreateSection or tab:EndSection() / Hub:EndSection({Parent = tab.TabContent}).
   sec: Frame, Body, Collapse(), Expand(), Toggle(), IsCollapsed(), Destroy()

--------------------------------------------------------------------------------
 8. ELEMENTS
--------------------------------------------------------------------------------
 Common to every element: Name, Description, Version, Parent (advanced).
 Every returned object also has :Destroy() and :SetVisible(bool).

 CreateButton
   Interact      string    Text on the button (default "Execute").
   Callback      function()
   Hold          function()    Long-press callback.   HoldDuration (default 0.6).
   DeleteMode    "none" | "instant" | "confirm"   (button removes itself when clicked)
   DeleteTitle, DeleteMessage, ConfirmText, OnDelete
   Returns: {Frame, Button, Label, Set(_, "Name"|"Interact"|"Visible"|"Callback"|"Hold", value)}

 CreateToggle
   CurrentValue  boolean   Flag  string   Callback  function(state)
   Hold          function()   HoldDuration
   Returns: {State(), Set(bool), SetCallback(fn), SetHold(fn), Frame, Button, Label}

 CreateSlider
   Range {min,max} (or Min / Max)   Increment (default 1)   CurrentValue
   Suffix string   Flag   Callback function(value)
   Returns: {Get(), Set(value)}   (Set does not fire the callback)
   The value box accepts typed numbers.

 CreateDropdown
   Options {..}   CurrentOption   MultipleOptions boolean   Flag
   Callback function(option)  -- multi mode: function({[option] = true, ...})
   Returns: {State(), Set(value), Add(opt), Remove(opt), Clear(), Refresh(list, keepCurrent)}

 CreateInput
   PlaceholderText   CurrentValue   RemoveTextAfterFocusLost   Flag
   Callback function(text)   -- fires while typing and on focus lost
   Returns: {Get(), Set(text), Box, Label}

 CreateKeybind
   CurrentKeybind  Enum.KeyCode or name string (default F)
   HoldToInteract  boolean  -- callback(true) on press, callback(false) on release
   Flag   Callback function()
   Returns: {Key(), Set(Enum.KeyCode)}

 CreateParagraph   (alias: CreateLabel, CreateText)
   Title    string
   Content  string | table
            string : lines of "Key: Value" (or  key (number) = 12 ).
            table  : {Key = value, ...}  or  { {Name=, Value=, Max=, Type=, Icon=, Color=,
                      Pill=, PillColor=, Group=}, ... }
            Values are auto-formatted: booleans / on / off -> status, "5/10" or Value+Max ->
            progress bar, "a, b, c" or "a|b" or JSON -> chips, big numbers -> 1.5M, etc.
   Icon, Copyable (selectable text), Compact, Plain (no parsing), Grid, Pair (default true),
   Columns, Layout ("list" | "tiles"), Source (Instance; mirrors its attributes live),
   Search (filter box), Group (true/false), GroupCollapsed, HideEmpty, NoTranslate
   Returns: frame, titleLabel, rowsFrame, controller
   controller: Set(title, content), SetTitle, SetContent, SetValue(key, value, extra),
               Remove(key), Refresh(), Get()

--------------------------------------------------------------------------------
 9. SETTINGS TAB HELPERS
--------------------------------------------------------------------------------
   Hub:CreateSettingsSection / Toggle / Slider / Dropdown / Button / Paragraph / Input / Keybind
   Same configuration as the normal elements, but they are placed in the built-in
   Settings tab. Built-in settings: Information, Language, Theme, UI Toggle Key,
   Snap to Edges, Snap Distance, Keep Window On Screen, Mobile Anti-Overlap,
   Show Splash Screen, Reset Window (+ Forget Saved Key when a key system is used).

--------------------------------------------------------------------------------
 10. NOTIFICATIONS AND DIALOGS
--------------------------------------------------------------------------------
   Hub:Notify({Title = "Hi", Content = "Text", Duration = 3, Image = 10723434711})
   Hub:Notify("Just text")
   Hub:ConfirmationAction({
       Title = "Delete", Message = "Are you sure?",
       ConfirmText = "Yes", CancelText = "No",
       OnConfirm = function() end, OnCancel = function() end,
       Single = false,      -- true = one OK button (information dialog)
   })

--------------------------------------------------------------------------------
 11. WINDOW / UTILITY METHODS
--------------------------------------------------------------------------------
   Hub:Show()  Hub:Hide()  Hub:ToggleUI()  Hub:IsVisible() -> boolean
   Hub:ResetWindow()               -> center the window and restore the default size
   Hub:SetTheme("Theme Name")
   Hub:SetLanguage("English")      Hub:GetLanguage()
   Hub:GetStats()                  -> fps, ping
   Hub:GetFlag(key)  Hub:SetFlag(key, value)
   Hub:GetVersion()                -> guiVersion, activeVersion, scriptVersion
   Hub:GetGuiVersion()  Hub:GetActiveVersion()  Hub:GetScriptVersion()
   Hub:Destroy()                   -> remove the GUI and disconnect everything
   Hub:GetStyle()  Hub:GetStyles()  Hub:SetSplashStatus(text)

--------------------------------------------------------------------------------
 12. FLAGS AND CONFIG SAVING
--------------------------------------------------------------------------------
   Give an element a Flag = "name" and its value is saved automatically and restored
   on the next launch. Internal flags start with "_" (window size, theme, language,
   snap options, saved key...). Hub:GetFlag("name") / Hub:SetFlag("name", value).

--------------------------------------------------------------------------------
 13. LANGUAGES AND THEMES
--------------------------------------------------------------------------------
   Languages: "Default (Script)", "English", "Indonesian". Strings you pass are
   translated on the fly with a cache; add NoTranslate = true to skip a paragraph.
   Themes: chosen in Settings > Theme or via Init({Theme = "..."}) / Hub:SetTheme().
   Examples: "Obsidian Cyber", "Royal Violet", "Golden Noir", "Aurora Teal" ...
   (nova also has light themes: "Sandstone", "Paper Mint", "Glacier").

--------------------------------------------------------------------------------
 14. ARGUMENT ALIASES
--------------------------------------------------------------------------------
   Method names are case-insensitive. Common aliases are mapped automatically:
     title/text/label -> Name        desc/tooltip -> Description
     onclick/func/action/onchange -> Callback
     default/value/state -> CurrentValue      id -> Flag
     items/list/values -> Options             step -> Increment
   Positional calls also work:
     tab:CreateButton("Name", function() end)
     tab:CreateToggle("Name", true, function(v) end)
     tab:CreateSlider("Name", 0, 100, 50, function(v) end)
   A failing element never crashes the script: the error is printed with warn() and
   a harmless Null object is returned.

--------------------------------------------------------------------------------
 15. NOTES
--------------------------------------------------------------------------------
   * GUI version: functions may require a minimum GUI version (Version = n). Asking for
     more than the library supports shows a "Version Not Supported" dialog.
   * Hold-to-delete for tabs is controlled only by the HoldToDelete init option.
   * Window position / size are stored in the config file when ConfigSaving is on.
   * Executor functions used when available: writefile/readfile/isfile/isfolder/makefolder
     (config), setclipboard (key link), request/http_request/HttpGet (translation).
================================================================================
]==]

local TweenService = game:GetService("TweenService")

local Players = game:GetService("Players")

local UIS = game:GetService("UserInputService")

local CoreGui = game:GetService("CoreGui")

local TextService = game:GetService("TextService")

local HttpService = game:GetService("HttpService")

local RunService = game:GetService("RunService")

local Stats = game:GetService("Stats")
local GuiService = game:GetService("GuiService")

local TVersion = 7.0

local GUI_VERSION = 6

local FUNC_VERSION = {}

for _, fname in ipairs({
	"CreateTab", "CreateSection", "CreateButton", "CreateToggle", "CreateSlider", "CreateDropdown",
	"CreateInput", "CreateKeybind", "CreateParagraph", "CreateLabel", "CreateText",
	"CreateSettingsSection", "CreateSettingsToggle", "CreateSettingsSlider", "CreateSettingsDropdown",
	"CreateSettingsButton", "CreateSettingsParagraph", "CreateSettingsInput", "CreateSettingsKeybind",
	"Notify", "ConfirmationAction", "DeleteTab", "GetTab", "GetTabs", "SelectTab", "EndSection",
	"SetTheme", "Show", "Hide", "ToggleUI", "IsVisible", "GetStats", "Destroy", "GetFlag", "SetFlag",
	"SetLanguage", "GetLanguage",
}) do
	FUNC_VERSION[fname] = 6
end

local T = {}
local function resetT(t0)
	for k in pairs(T) do T[k] = nil end
	for k, v in pairs(t0) do T[k] = v end
end

local bindings = {}

local function bind(inst, prop, src)
	local fn = type(src) == "function" and src or function() return T[src] end
	inst[prop] = fn()
	bindings[#bindings + 1] = {inst, prop, fn}
end


local setPaletteHook = function() end
local BulbGui = nil
local LEFT = Enum.TextXAlignment.Left
local function noop() end
local Null = setmetatable({}, {
	__index = function() return function() return nil end end,
	__call = function() return nil end,
})

local function safe(f, ...)
	if type(f) == "function" then
		local ok, err = pcall(f, ...)
		if not ok then warn("[HubGui] callback error:", err) end
	end
end

local function toStr(v, d)
	if v == nil then return d end
	return tostring(v)
end

local function toNum(v, d)
	return tonumber(v) or d
end

local function toBool(v, d)
	if v == nil then return d end
	if type(v) == "string" then
		local l = string.lower(v)
		return l == "true" or l == "on" or l == "1" or l == "yes"
	end
	return v and true or false
end

local function toFn(v)
	if type(v) == "function" then return v end
	return noop
end

local function smoothTween(obj, props, duration)
	local info = TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	TweenService:Create(obj, info, props):Play()
end

local function applyPalette(def, animate)
	setPaletteHook(def)
	for i = #bindings, 1, -1 do
		local b = bindings[i]
		local inst = b[1]
		if inst and inst:IsDescendantOf(game) then
			local ok, v = pcall(b[3])
			if ok then
				if animate and typeof(v) ~= "ColorSequence" then
					local ok2 = pcall(function() smoothTween(inst, {[b[2]] = v}, 0.3) end)
					if not ok2 then pcall(function() inst[b[2]] = v end) end
				else
					pcall(function() inst[b[2]] = v end)
				end
			end
		else
			table.remove(bindings, i)
		end
	end
end

local function corner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = inst
	return c
end

local function stroke(inst, src, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	bind(s, "Color", src or "border")
	s.Parent = inst
	return s
end

local function label(parent, props, colorSrc)
	local L = Instance.new("TextLabel")
	L.BackgroundTransparency = 1
	L.BorderSizePixel = 0
	for k, v in pairs(props) do L[k] = v end
	bind(L, "TextColor3", colorSrc or "text")
	L.Parent = parent
	return L
end

local function escapePattern(str)
	return (str:gsub("%p", "%%%0"))
end

local function fmt(v)
	if type(v) ~= "number" then return tostring(v) end
	return tostring(math.floor(v * 1000 + 0.5) / 1000)
end

local function measure(str, size, font)
	local ok, res = pcall(function()
		return TextService:GetTextSize(tostring(str), size, font, Vector2.new(1000, 40)).X
	end)
	if ok then return res end
	return #tostring(str) * size * 0.55
end

local function wrapH(text, size, font, w)
	local ok, res = pcall(function()
		return TextService:GetTextSize(tostring(text), size, font, Vector2.new(math.max(w, 10), 10000)).Y
	end)
	if ok then return res end
	return size + 2
end

local DEFAULT_LANG = "Default (Script)"

local LANG_CODES = {[DEFAULT_LANG] = "", English = "en", Indonesian = "id"}

local LANG_LIST = {DEFAULT_LANG, "English", "Indonesian"}

local LANG_ALIASES = {
	default = DEFAULT_LANG,
	script = DEFAULT_LANG,
	original = DEFAULT_LANG,
	["default (script)"] = DEFAULT_LANG,
	english = "English",
	en = "English",
	inggris = "English",
	indonesian = "Indonesian",
	indonesia = "Indonesian",
	id = "Indonesian",
	["bahasa indonesia"] = "Indonesian",
}

local function normalizeLang(l)
	if type(l) ~= "string" then return DEFAULT_LANG end
	if LANG_CODES[l] ~= nil then return l end
	return LANG_ALIASES[string.lower(l)] or DEFAULT_LANG
end

local currentLang = DEFAULT_LANG

local function isDefaultLang(l)
	return LANG_CODES[l] == nil or LANG_CODES[l] == ""
end

local BATCH_ITEMS = 4

local BATCH_BYTES = 450

local CHUNK_BYTES = 450

local MAX_TEXT = 2500

local CACHE_LIMIT = 2000

local PRESET = {
	id = {
		["Settings"] = "Pengaturan",
		["Manage theme, shortcuts and interface preferences."] = "Kelola tema, pintasan, dan preferensi antarmuka.",
		["Language"] = "Bahasa",
		["Select the interface language"] = "Pilih bahasa antarmuka",
		["Theme"] = "Tema",
		["Switch the interface color skin"] = "Ganti skin warna antarmuka",
		["UI Toggle Key"] = "Tombol Buka/Tutup UI",
		["Show or hide the window"] = "Tampilkan atau sembunyikan jendela",
		["Hold Tab to Delete"] = "Tahan Tab untuk Menghapus",
		["Hold a tab button to delete it"] = "Tahan tombol tab untuk menghapusnya",
		["Information"] = "Informasi",
		["Load Script"] = "Memuat Skrip",
		["Notification"] = "Notifikasi",
		["This is a notification"] = "Ini adalah notifikasi",
		["Tab Deleted"] = "Tab Dihapus",
		["Main"] = "Utama",
		["Tab"] = "Tab",
		["Button"] = "Tombol",
		["Toggle"] = "Sakelar",
		["Slider"] = "Penggeser",
		["Dropdown"] = "Dropdown",
		["Input"] = "Input",
		["Keybind"] = "Tombol Pintas",
		["Section"] = "Bagian",
		["Paragraph"] = "Paragraf",
		["Confirmation"] = "Konfirmasi",
		["Are you sure?"] = "Apakah Anda yakin?",
		["Yes"] = "Ya",
		["No"] = "Tidak",
		["Delete"] = "Hapus",
		["Cancel"] = "Batal",
		["Delete Tab"] = "Hapus Tab",
		["Delete Button"] = "Hapus Tombol",
	},
}

local KNOWN_EN, KNOWN_ID = {}, {}

for en, id in pairs(PRESET.id) do
	KNOWN_EN[en] = true
	KNOWN_ID[id] = true
end

local transCache = {}

local transDirty = false

local translatables = {}

local transQueue = {}

local transWorking = false

local transBackoff = 0

local transEmail = nil

local transSource = "Autodetect"

local function httpFetch(url)
	local req = (typeof(syn) == "table" and syn.request) or http_request or request
	if type(req) == "function" then
		local ok, res = pcall(req, {Url = url, Method = "GET"})
		if ok and type(res) == "table" and type(res.Body) == "string" and res.Body ~= "" then
			return res.Body
		end
	end
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and type(body) == "string" and body ~= "" then return body end
	ok, body = pcall(function() return HttpService:GetAsync(url) end)
	if ok and type(body) == "string" and body ~= "" then return body end
	return nil
end

local function decodeEntities(s)
	s = s:gsub("&#(%d+);", function(n)
		local ok, ch = pcall(utf8.char, tonumber(n))
		return ok and ch or ""
	end)
	s = s:gsub("&quot;", '"')
	s = s:gsub("&lt;", "<")
	s = s:gsub("&gt;", ">")
	s = s:gsub("&amp;", "&")
	return s
end

local function lookupTrans(code, text)
	if code == "en" and KNOWN_EN[text] then return text end
	if code == "id" then
		if KNOWN_ID[text] then return text end
		local p = PRESET.id[text]
		if p then return p end
	end
	return transCache[code .. "|" .. text]
end

local function needsTranslate(text)
	return type(text) == "string" and #text > 0 and #text <= MAX_TEXT and string.find(text, "%a") ~= nil
end

local function requestMM(q, code)
	if transSource == code then return q, false end
	local url = "https://api.mymemory.translated.net/get?q=" .. HttpService:UrlEncode(q)
		.. "&langpair=" .. HttpService:UrlEncode(transSource) .. "%7C" .. code
	if transEmail then url = url .. "&de=" .. HttpService:UrlEncode(transEmail) end
	local body = httpFetch(url)
	if not body then return nil, false end
	local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
	if not ok or type(data) ~= "table" then return nil, false end
	local status = tonumber(data.responseStatus)
	local t = type(data.responseData) == "table" and data.responseData.translatedText or nil
	if type(t) == "string" and string.find(string.upper(t), "DISTINCT LANGUAGES", 1, true) then
		return q, false
	end
	if status == 429 or (type(t) == "string" and string.find(t, "MYMEMORY WARNING", 1, true)) then
		return nil, true
	end
	if type(t) == "string" and t ~= "" and (status == nil or status == 200) then
		return decodeEntities(t), false
	end
	return nil, false
end

local function splitLines(s, n)
	local out = {}
	for line in (s .. "\n"):gmatch("(.-)\n") do
		line = (line:gsub("^%s+", ""))
		line = (line:gsub("%s+$", ""))
		out[#out + 1] = line
	end
	if #out ~= n then return nil end
	for _, l in ipairs(out) do
		if l == "" then return nil end
	end
	return out
end

local function chunkText(s, limit)
	local pieces = {}
	for line in (s .. "\n"):gmatch("(.-)\n") do
		if #line <= limit then
			pieces[#pieces + 1] = {line, "\n"}
		else
			local buf = ""
			for sent in line:gmatch("[^%.%!%?]+[%.%!%?]*%s*") do
				while #sent > limit do
					if buf ~= "" then
						pieces[#pieces + 1] = {buf, ""}
						buf = ""
					end
					local cut = limit
					local sp = sent:sub(1, limit):match("^.*()%s")
					if sp and sp > 1 then cut = sp end
					while cut > 1 and sent:byte(cut + 1) and sent:byte(cut + 1) >= 128 and sent:byte(cut + 1) < 192 do
						cut -= 1
					end
					pieces[#pieces + 1] = {sent:sub(1, cut), ""}
					sent = sent:sub(cut + 1)
				end
				if #buf + #sent > limit and buf ~= "" then
					pieces[#pieces + 1] = {buf, ""}
					buf = ""
				end
				buf = buf .. sent
			end
			if buf ~= "" then
				pieces[#pieces + 1] = {buf, "\n"}
			elseif #pieces > 0 then
				pieces[#pieces][2] = "\n"
			end
		end
	end
	return pieces
end

local function translateOne(text, code)
	if #text <= CHUNK_BYTES then return requestMM(text, code) end
	local pieces = chunkText(text, CHUNK_BYTES)
	local out = {}
	for _, p in ipairs(pieces) do
		local r = p[1]
		if p[1]:find("%S") and needsTranslate(p[1]) then
			local quota
			r, quota = requestMM(p[1], code)
			if quota then return nil, true end
			if not r then return nil, false end
			task.wait(0.3)
		end
		out[#out + 1] = r .. p[2]
	end
	return (table.concat(out):gsub("\n$", "")), false
end

local function translateBatch(texts, code)
	if #texts > 1 then
		local res, quota = requestMM(table.concat(texts, "\n"), code)
		if quota then return nil, true end
		if res then
			local parts = splitLines(res, #texts)
			if parts then return parts, false end
		end
		task.wait(0.3)
	end
	local results = {}
	for i, t in ipairs(texts) do
		local r, quota = translateOne(t, code)
		if quota then return results, true end
		results[i] = r
		if i < #texts then task.wait(0.3) end
	end
	return results, false
end

local function saveTransCache()
	if not transDirty then return end
	transDirty = false
	local n = 0
	for _ in pairs(transCache) do n += 1 end
	if n > CACHE_LIMIT then transCache = {} end
	if BulbGui._savedFlags then
		BulbGui._savedFlags["_TransCache"] = transCache
		if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
	end
end

local function isShown(inst)
	local p = inst
	while p and p:IsA("GuiObject") do
		if not p.Visible then return false end
		p = p.Parent
	end
	return true
end

local function clearQueue()
	for _, e in ipairs(transQueue) do e.queued = nil end
	table.clear(transQueue)
end

local function put(e, v)
	pcall(function()
		e.inst[e.prop] = e.xf and e.xf(v) or v
	end)
end

local function upper(s)
	return string.upper(s)
end

local function markUpper(s)
	return "▌" .. string.upper(s)
end

local function pumpTranslations()
	if transWorking then return end
	transWorking = true
	task.spawn(function()
		task.wait(0.35)
		pcall(function()
			table.sort(transQueue, function(a, b)
				local sa = (a.inst and a.inst.Parent and isShown(a.inst)) and 0 or 1
				local sb = (b.inst and b.inst.Parent and isShown(b.inst)) and 0 or 1
				return sa < sb
			end)
		end)
		while #transQueue > 0 do
			local lang = currentLang
			local code = LANG_CODES[lang]
			if not code or code == "" then
				clearQueue()
				break
			end
			local texts, map, bytes, lastMulti = {}, {}, 0, false
			while #transQueue > 0 and #texts < BATCH_ITEMS do
				local e = transQueue[1]
				if not e.inst or not e.inst.Parent then
					table.remove(transQueue, 1)
					e.queued = nil
				else
					local o = e.orig
					local hit = lookupTrans(code, o)
					if hit then
						table.remove(transQueue, 1)
						e.queued = nil
						put(e, hit)
					elseif map[o] then
						table.remove(transQueue, 1)
						table.insert(map[o], e)
					else
						local multi = string.find(o, "\n", 1, true) ~= nil or #o > BATCH_BYTES
						if #texts > 0 and (multi or lastMulti or bytes + #o + 1 > BATCH_BYTES) then break end
						table.remove(transQueue, 1)
						texts[#texts + 1] = o
						map[o] = {e}
						bytes += #o + 1
						lastMulti = multi
					end
				end
			end
			if #texts > 0 then
				local results, quota = translateBatch(texts, code)
				for i, o in ipairs(texts) do
					local r = results and results[i]
					if r then
						transCache[code .. "|" .. o] = r
						transDirty = true
					end
					for _, e in ipairs(map[o]) do
						e.queued = nil
						if r and currentLang == lang and e.inst and e.inst.Parent then
							put(e, r)
						end
					end
				end
				if quota then
					transBackoff = tick() + 60
					clearQueue()
					break
				end
				task.wait(0.3)
			end
		end
		transWorking = false
		saveTransCache()
		if #transQueue > 0 then pumpTranslations() end
	end)
end

local function applyEntry(e)
	local inst = e.inst
	if not inst or not inst.Parent then return end
	if isDefaultLang(currentLang) then
		put(e, e.orig)
		return
	end
	local code = LANG_CODES[currentLang]
	local hit = lookupTrans(code, e.orig)
	if hit then
		put(e, hit)
		return
	end
	put(e, e.orig)
	if not needsTranslate(e.orig) then return end
	if tick() < transBackoff then return end
	if e.queued then return end
	e.queued = true
	table.insert(transQueue, e)
	pumpTranslations()
end

local function trk(inst, prop, text, xf)
	local e = {inst = inst, prop = prop, orig = tostring(text), xf = xf}
	translatables[#translatables + 1] = e
	if not isDefaultLang(currentLang) then applyEntry(e) end
	return e
end

local function tl(text)
	if isDefaultLang(currentLang) then return text end
	local hit = lookupTrans(LANG_CODES[currentLang], text)
	return hit or text
end

local CANON = {
	"Name", "Description", "Callback", "Hold", "HoldDuration", "CurrentValue", "Flag", "Interact", "Icon",
	"Parent", "Range", "Min", "Max", "Increment", "Suffix", "Options", "CurrentOption", "MultipleOptions",
	"CurrentKeybind", "PlaceholderText", "HoldToInteract", "RemoveTextAfterFocusLost", "Expanded", "Collapsed",
	"Title", "Content", "Copyable", "DeleteMode", "DeleteTitle", "DeleteMessage", "OnDelete", "ConfirmText",
	"CancelText", "Message", "OnConfirm", "OnCancel", "Duration", "Image", "ListLayer", "Version", "NoTranslate",
}

local ALIAS_BASE = {
	title = "Name", tittle = "Name", text = "Name", label = "Name", caption = "Name", header = "Name",
	desc = "Description", subtext = "Description", tooltip = "Description",
	onclick = "Callback", click = "Callback", onpress = "Callback", press = "Callback", func = "Callback",
	fn = "Callback", action = "Callback", onchange = "Callback", changed = "Callback", onselect = "Callback",
	["function"] = "Callback", run = "Callback", execute = "Callback", handler = "Callback",
	onhold = "Hold", longpress = "Hold", onlongpress = "Hold",
	default = "CurrentValue", value = "CurrentValue", state = "CurrentValue", enabled = "CurrentValue",
	current = "CurrentValue", initial = "CurrentValue", toggled = "CurrentValue",
	id = "Flag", saveid = "Flag",
	buttontext = "Interact", btntext = "Interact",
	step = "Increment", unit = "Suffix",
	items = "Options", list = "Options", values = "Options",
	selected = "CurrentOption", defaultoption = "CurrentOption",
	multi = "MultipleOptions", multiple = "MultipleOptions",
	keybind = "CurrentKeybind", key = "CurrentKeybind", bind = "CurrentKeybind", keycode = "CurrentKeybind",
	defaultkey = "CurrentKeybind",
	placeholder = "PlaceholderText",
	ver = "Version", requiredversion = "Version", minversion = "Version", guiversion = "Version",
}

local function buildMap(extra)
	local m = {}
	for _, c in ipairs(CANON) do m[string.lower(c)] = c end
	for k, v in pairs(ALIAS_BASE) do m[k] = v end
	if extra then
		for k, v in pairs(extra) do m[k] = v end
	end
	return m
end

local MAPS = {
	default = buildMap(),
	paragraph = buildMap({
		title = "Title", name = "Title", tittle = "Title", header = "Title", label = "Title", caption = "Title",
		content = "Content", text = "Content", body = "Content", message = "Content",
		description = "Content", desc = "Content",
	}),
	notify = buildMap({
		title = "Title", name = "Title", tittle = "Title", header = "Title",
		content = "Content", text = "Content", message = "Content", body = "Content",
		description = "Content", desc = "Content",
		time = "Duration", length = "Duration", icon = "Image",
	}),
	confirm = buildMap({
		title = "Title", name = "Title", tittle = "Title", header = "Title",
		message = "Message", content = "Message", text = "Message", description = "Message", desc = "Message",
		onyes = "OnConfirm", yes = "OnConfirm", callback = "OnConfirm", onclick = "OnConfirm",
		onno = "OnCancel", no = "OnCancel",
		yestext = "ConfirmText", notext = "CancelText",
	}),
}

local STR_SLOTS = {
	default = {"Name", "Description"},
	paragraph = {"Title", "Content"},
	notify = {"Title", "Content"},
	confirm = {"Title", "Message"},
}

local FN_SLOTS = {
	default = {"Callback", "Hold"},
	confirm = {"OnConfirm", "OnCancel"},
}

local function normalize(kind, ...)
	local n = select("#", ...)
	local args = {...}
	local map = MAPS[kind] or MAPS.default
	local strSlots = STR_SLOTS[kind] or STR_SLOTS.default
	local fnSlots = FN_SLOTS[kind] or FN_SLOTS.default
	local cfg = {}

	local function merge(t)
		local rest = {}
		for k, v in pairs(t) do
			if type(k) == "string" then
				if map[string.lower(k)] == k then
					cfg[k] = v
				else
					rest[#rest + 1] = {k, v}
				end
			end
		end
		for _, kv in ipairs(rest) do
			local k, v = kv[1], kv[2]
			local canon = map[string.lower(k)] or k
			if cfg[canon] == nil then cfg[canon] = v end
		end
	end

	local si, fi, nums = 0, 0, {}
	for i = 1, n do
		local v = args[i]
		local t = type(v)
		if t == "table" then
			local isDict = (i == 1 and next(v) == nil)
			if not isDict then
				for k in pairs(v) do
					if type(k) == "string" then isDict = true break end
				end
			end
			if isDict then
				merge(v)
			elseif kind == "dropdown" then
				cfg.Options = cfg.Options or v
			elseif kind == "slider" then
				cfg.Range = cfg.Range or v
			end
		elseif t == "string" then
			si += 1
			local slot = strSlots[si]
			if slot and cfg[slot] == nil then cfg[slot] = v end
		elseif t == "function" then
			fi += 1
			local slot = fnSlots[fi]
			if slot and cfg[slot] == nil then cfg[slot] = v end
		elseif t == "number" then
			if kind == "slider" then
				nums[#nums + 1] = v
			elseif kind == "notify" then
				cfg.Duration = cfg.Duration or v
			elseif kind == "tab" and si >= 1 then
				cfg.Icon = cfg.Icon or v
			elseif i == 1 then
				si += 1
				if cfg[strSlots[1]] == nil then cfg[strSlots[1]] = tostring(v) end
			end
		elseif t == "boolean" then
			if kind == "toggle" then
				if cfg.CurrentValue == nil then cfg.CurrentValue = v end
			elseif kind == "section" or kind == "tab" then
				if cfg.Expanded == nil then cfg.Expanded = v end
			end
		elseif typeof(v) == "EnumItem" then
			if cfg.CurrentKeybind == nil then cfg.CurrentKeybind = v end
		end
	end
	if kind == "slider" and #nums > 0 then
		if #nums == 1 then
			cfg.CurrentValue = cfg.CurrentValue or nums[1]
		else
			cfg.Range = cfg.Range or {nums[1], nums[2]}
			cfg.CurrentValue = cfg.CurrentValue or nums[3]
		end
	end
	return cfg
end

local function method(name, impl, kind, fb)
	return function(a, ...)
		local self, args
		if type(a) == "table" and a.__bulb == true then
			self = a
			args = table.pack(...)
		else
			self = BulbGui._lastTab or BulbGui
			args = table.pack(a, ...)
		end
		local ok, r1, r2, r3, r4 = pcall(function()
			local fv = FUNC_VERSION[name]
			if fv and not BulbGui:_allowVersion(name, fv) then
				if fb then return fb[1] end
				return Null, Null, Null, Null
			end
			if kind then
				local cfg = normalize(kind, table.unpack(args, 1, args.n))
				if cfg.Version ~= nil and not BulbGui:_allowVersion(name, cfg.Version) then
					if fb then return fb[1] end
					return Null, Null, Null, Null
				end
				return impl(self, cfg)
			end
			return impl(self, table.unpack(args, 1, args.n))
		end)
		if ok then return r1, r2, r3, r4 end
		warn("[HubGui] " .. name .. " failed: " .. tostring(r1))
		if fb then return fb[1] end
		return Null, Null, Null, Null
	end
end

local function finish(obj, frame)
	obj.Destroy = function() pcall(function() frame:Destroy() end) end
	obj.SetVisible = function(_, v) pcall(function() frame.Visible = v and true or false end) end
	return obj
end

local function attachHold(obj, holdFn, duration)
	local state = {fired = false}
	if holdFn == noop then return state end
	local timer
	obj.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		state.fired = false
		if timer then task.cancel(timer) end
		timer = task.delay(duration, function()
			timer = nil
			state.fired = true
			safe(holdFn)
		end)
	end)
	obj.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if timer then task.cancel(timer) timer = nil end
		end
	end)
	return state
end

local currentBody = setmetatable({}, {__mode = "k"})

local function alive(inst)
	return typeof(inst) == "Instance" and inst:IsDescendantOf(game)
end

local function getParent(self, config)
	local container = config and config.Parent
	if typeof(container) ~= "Instance" then container = nil end
	if not container then
		local tc = self.TabContent
		if typeof(tc) == "Instance" then container = tc end
	end
	if not container then
		local lt = BulbGui._lastTab
		if lt and typeof(lt.TabContent) == "Instance" then container = lt.TabContent end
	end
	if not container and BulbGui.Pages then
		local tab = BulbGui:CreateTab("Main")
		if tab and typeof(tab.TabContent) == "Instance" then container = tab.TabContent end
	end
	if not alive(container) then return nil end
	local body = currentBody[container]
	if body and alive(body) then return body, container end
	return container, container
end

local function makeParagraph(S)
	local K = S.K
	local F_B, F_M, F_R, F_C = S.F_B, S.F_M, S.F_R, S.F_C
	local tsd = S.tsd or 0
	local function TS(n) return n + tsd end
	local function corner(inst, r) return S.corner(inst, r) end
	local function stroke(inst, src, th, tr) return S.stroke(inst, src, th, tr) end
	local panelKey = S.panelKey
	local titleFmt = S.titleFmt or string.upper

	local Stat = {}

	Stat.ON = {on = true, enable = true, enabled = true, active = true, yes = true, ["true"] = true}

	Stat.OFF = {off = true, disable = true, disabled = true, inactive = true, no = true, ["false"] = true}

	Stat.WORD = {on = true, off = true, enable = true, enabled = true, disable = true, disabled = true, ["true"] = true, ["false"] = true}

	Stat.ALIAS = {green = "ok", success = "ok", yellow = "warn", orange = "warn", warning = "warn", danger = "red", error = "red", accent = "acc"}

	Stat.DEFAULT_ICON = 4483362458

	Stat.GAP = 6

	Stat.SUFFIX = {"", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc"}

	Stat.PAIR = {"Need", "Max", "Goal", "Required", "Target", "Cap"}

	function Stat.trim(s)
		return (tostring(s):match("^%s*(.-)%s*$"))
	end

	function Stat.norm(k)
		return (string.lower(tostring(k)):gsub("[%s_%-]+", ""))
	end

	function Stat.prettyKey(k)
		k = Stat.trim(k)
		if k == "" or k:find("%s") then return k end
		k = k:gsub("[_%-]+", " ")
		k = k:gsub("(%l)(%u)", "%1 %2")
		k = k:gsub("(%u+)(%u%l)", "%1 %2")
		k = k:gsub("(%a)(%d)", "%1 %2")
		return k:sub(1, 1):upper() .. k:sub(2)
	end

	function Stat.groupInfo(rawKey)
		local part, rest = rawKey:match("^([^_]+)_(.+)$")
		if part then
			return Stat.prettyKey(part), rest
		end
		local word = Stat.prettyKey(rawKey):match("^(%S+)")
		if not word then return nil, rawKey end
		if rawKey:sub(1, #word):lower() == word:lower() and #rawKey > #word then
			return word, rawKey:sub(#word + 1)
		end
		return word, rawKey
	end

	function Stat.commas(intStr)
		local out = intStr:reverse():gsub("(%d%d%d)", "%1,"):reverse()
		return (out:gsub("^,", ""))
	end

	function Stat.formatNumber(n, exact)
		if n ~= n or n == math.huge or n == -math.huge then return tostring(n) end
		local sign = n < 0 and "-" or ""
		local a = math.abs(n)
		if (not exact) and a >= 1e6 then
			local i = math.min(math.floor(math.log10(a) / 3), #Stat.SUFFIX - 1)
			local v = string.format("%.2f", a / (10 ^ (3 * i)))
			v = v:gsub("0+$", ""):gsub("%.$", "")
			return sign .. v .. Stat.SUFFIX[i + 1]
		end
		if a > 0 and a < 0.01 then
			return sign .. string.format("%.4g", a)
		end
		local str = string.format("%.2f", a)
		local ip, fp = str:match("^(%d+)%.(%d+)$")
		if not ip then return sign .. str end
		fp = fp:gsub("0+$", "")
		if fp ~= "" then
			return sign .. Stat.commas(ip) .. "." .. fp
		end
		return sign .. Stat.commas(ip)
	end

	function Stat.isThousands(s)
		local body = s:match("^[%-%+]?%$?%s*([%d,%.]+)$")
		if not body then return false end
		local intPart = body:match("^[^%.]*")
		local parts = {}
		for p in (intPart .. ","):gmatch("([^,]*),") do
			parts[#parts + 1] = p
		end
		if #parts < 2 then return false end
		if not parts[1]:match("^%d%d?%d?$") then return false end
		for i = 2, #parts do
			if not parts[i]:match("^%d%d%d$") then return false end
		end
		return true
	end

	function Stat.chipList(src)
		local out = {}
		if type(src) == "table" then
			for _, x in ipairs(src) do
				local t = Stat.trim(x)
				if t ~= "" then out[#out + 1] = t end
			end
		else
			for item in tostring(src):gmatch("[^,]+") do
				item = Stat.trim(item)
				if item ~= "" then out[#out + 1] = item end
			end
		end
		for i, c in ipairs(out) do
			out[i] = (c:gsub("^([^:]-)%s*:%s*(.+)$", "%1: %2"))
		end
		return out
	end

	function Stat.summary(v)
		local t = type(v)
		if t == "table" then
			local n = 0
			for _ in pairs(v) do n = n + 1 end
			if #v > 0 or n == 0 then return "[" .. n .. "]" end
			return "{" .. n .. "}"
		end
		if t == "number" then return Stat.formatNumber(v) end
		local s = tostring(v)
		if #s > 18 then s = s:sub(1, 16) .. ".." end
		return s
	end

	function Stat.chipsFromValue(v, limit)
		limit = limit or 24
		local items = {}
		if type(v) ~= "table" then return items end
		if #v > 0 then
			for _, x in ipairs(v) do
				items[#items + 1] = Stat.summary(x)
			end
		else
			local named = {}
			for k, x in pairs(v) do
				named[#named + 1] = {tostring(k), x}
			end
			table.sort(named, function(a, b) return a[1] < b[1] end)
			for _, p in ipairs(named) do
				items[#items + 1] = p[1] .. ": " .. Stat.summary(p[2])
			end
		end
		if #items > limit then
			local extra = #items - limit
			for i = #items, limit + 1, -1 do
				items[i] = nil
			end
			items[#items + 1] = "+" .. extra
		end
		return items
	end

	function Stat.tryJSON(s)
		local c = s:sub(1, 1)
		if (c ~= "[" and c ~= "{") or #s > 20000 then return nil end
		local ok, res = pcall(function() return HttpService:JSONDecode(s) end)
		if ok and type(res) == "table" then return res end
		return nil
	end

	function Stat.setStatus(spec, state, word)
		spec.kind = "status"
		spec.status = state
		spec.word = word
		if Stat.WORD[word] then
			spec.text = state and "ENABLED" or "DISABLED"
		else
			spec.text = string.upper(word)
		end
		if spec.pill == nil then
			spec.pill = state and "ON" or "OFF"
			spec.pillAuto = true
		end
	end

	function Stat.setProgress(spec, a, b, cur, mx)
		spec.kind = "progress"
		spec.text = a .. " / " .. b
		spec.tail = a .. "/" .. b
		spec.pct = mx > 0 and math.max(0, math.min(1, cur / mx)) or 0
	end

	function Stat.setChips(spec, list)
		if #list == 0 then
			spec.text = "-"
			spec.empty = true
			return
		end
		spec.kind = "chips"
		spec.list = list
	end

	function Stat.setEmpty(spec)
		spec.text = "-"
		spec.empty = true
	end

	function Stat.setNumber(spec, n)
		local k = string.lower(spec.rawKey or "")
		if n >= 1e9 and n <= 4.2e9 and (k:find("ends?$") or k:find("expire") or k:find("until") or k:find("time$") or k:find("date$") or k:find("stamp")) then
			local ok, d = pcall(os.date, "%d %b %Y %H:%M", math.floor(n))
			if ok and type(d) == "string" then
				spec.text = d
				return
			end
		end
		if (k:find("pct$") or k:find("percent$")) and n >= 0 and n <= 1 then
			spec.kind = "progress"
			spec.pct = n
			spec.text = math.floor(n * 100 + 0.5) .. "%"
			spec.tail = ""
			return
		end
		spec.text = Stat.formatNumber(n, spec.exactNum)
	end

	function Stat.classify(spec, v)
		if v == nil then return Stat.setEmpty(spec) end
		local tv = type(v)
		if tv == "boolean" then
			return Stat.setStatus(spec, v, v and "enabled" or "disabled")
		end
		if tv == "number" then return Stat.setNumber(spec, v) end
		if tv == "table" then
			return Stat.setChips(spec, Stat.chipsFromValue(v))
		end
		if tv ~= "string" then v = tostring(v) end

		local s = Stat.trim(v)
		if s == "" then return Stat.setEmpty(spec) end
		local low = string.lower(s)
		if Stat.ON[low] then return Stat.setStatus(spec, true, low) end
		if Stat.OFF[low] then return Stat.setStatus(spec, false, low) end

		local a, b = s:match("^([%d,%.]+)%s*/%s*([%d,%.]+)$")
		if a then
			local cur = tonumber((a:gsub(",", "")))
			local mx = tonumber((b:gsub(",", "")))
			if cur and mx then
				return Stat.setProgress(spec, a, b, cur, mx)
			end
		end

		local json = Stat.tryJSON(s)
		if json then
			local list = Stat.chipsFromValue(json)
			if #list > 0 then return Stat.setChips(spec, list) end
			spec.text = s
			return
		end

		if s:find("|", 1, true) then
			local segs = {}
			for seg in s:gmatch("[^|;]+") do
				seg = Stat.trim(seg)
				if seg ~= "" then segs[#segs + 1] = seg end
			end
			if #segs >= 2 then return Stat.setChips(spec, Stat.chipList(segs)) end
			if #segs == 1 then
				spec.text = segs[1]
				return
			end
		end

		local inner = s:match("^[%[%{%(](.*)[%]%}%)]$") or s
		if inner:find(",", 1, true) and not Stat.isThousands(s) then
			local list = Stat.chipList(inner)
			local ok = #list >= 2
			for _, c in ipairs(list) do
				local _, spaces = c:gsub("%s+", " ")
				if #c > 28 or spaces > 2 then
					ok = false
					break
				end
			end
			if ok then return Stat.setChips(spec, list) end
		end

		spec.text = s
		if spec.color == nil and s:match("^[%-%+]?%$%s*%d") then
			spec.color = "ok"
		end
	end

	function Stat.sig(spec)
		return table.concat({
			spec.kind, spec.text or "", spec.tail or "", tostring(spec.pct), tostring(spec.status), tostring(spec.word),
			tostring(spec.pill), tostring(spec.pillColor), tostring(spec.icon), tostring(spec.iconColor),
			tostring(spec.color), tostring(spec.empty), spec.list and table.concat(spec.list, "\1") or "",
		}, "\2")
	end

	function Stat.makeSpec(key, val, o, exact)
		o = o or {}
		local rawKey = tostring(key)
		local spec = {
			kind = "text", text = "-", rawKey = rawKey, nkey = Stat.norm(rawKey),
			key = exact and Stat.trim(rawKey) or Stat.prettyKey(rawKey), exact = exact,
			icon = o.Icon, iconColor = o.IconColor, color = o.Color, pill = o.Pill, pillColor = o.PillColor,
			group = o.Group, exactNum = o.Exact,
		}
		local forced = o.Type and string.lower(tostring(o.Type)) or nil
		local num, mx = tonumber(val), tonumber(o.Max)
		if num and mx then
			Stat.setProgress(spec, Stat.formatNumber(num, o.Exact), Stat.formatNumber(mx, o.Exact), num, mx)
			if o.PairPct then
				spec.tail = math.floor(spec.pct * 100 + 0.5) .. "%"
			end
		elseif forced == "text" then
			local s = val ~= nil and tostring(val) or ""
			if s == "" then
				Stat.setEmpty(spec)
			else
				spec.text = s
			end
		elseif o.List ~= nil or o.Chips ~= nil then
			Stat.setChips(spec, Stat.chipList(o.List ~= nil and o.List or o.Chips))
		else
			Stat.classify(spec, val)
		end
		spec.sig = Stat.sig(spec)
		return spec
	end

	function Stat.note(text)
		return {kind = "note", text = text, key = "", sig = "note\2" .. text}
	end

	function Stat.entryFromLine(line)
		local k, ty, v = line:match("^%s*([%w_%.%-]+)%s*%((%a+)%)%s*=%s*(.-)%s*$")
		if k then
			local value = v
			if ty == "number" then
				value = tonumber(v) or v
			elseif ty == "boolean" then
				value = (v == "true")
			end
			return {key = k, value = value, opts = {}}
		end
		local k2, v2 = line:match("^%s*([^:]-)%s*:%s*(.-)%s*$")
		if k2 and k2 ~= "" then
			return {key = k2, value = v2, opts = {}}
		end
		return {note = Stat.trim(line)}
	end

	function Stat.entryFromTable(item)
		local key = item.Name or item.Key or item.Label or item.Title or item[1]
		local val = item.Value
		if val == nil then val = item.Content end
		if val == nil then val = item[2] end
		if key == nil then
			return {note = val ~= nil and tostring(val) or ""}
		end
		return {key = tostring(key), value = val, opts = item, exact = true}
	end

	function Stat.byKey(a, b)
		return string.lower(a.key or "") < string.lower(b.key or "")
	end

	function Stat.parseEntries(content, plain)
		local entries = {}
		if content == nil then return entries end
		if type(content) == "table" then
			if #content == 0 and next(content) ~= nil then
				for k, v in pairs(content) do
					entries[#entries + 1] = {key = tostring(k), value = v, opts = {}}
				end
				table.sort(entries, Stat.byKey)
				entries.sorted = true
				return entries
			end
			for _, item in ipairs(content) do
				if type(item) == "table" then
					entries[#entries + 1] = Stat.entryFromTable(item)
				elseif item ~= nil then
					entries[#entries + 1] = Stat.entryFromLine(tostring(item))
				end
			end
			return entries
		end
		local text = tostring(content)
		if plain then
			if text ~= "" then entries[1] = {note = text} end
			return entries
		end
		for line in (text .. "\n"):gmatch("(.-)\r?\n") do
			if line:find("%S") then
				entries[#entries + 1] = Stat.entryFromLine(line)
			end
		end
		return entries
	end

	function Stat.buildSpecs(entries, pairOn)
		local specs, consumed, byNorm, seen = {}, {}, {}, {}
		for _, e in ipairs(entries) do
			if e.key then byNorm[Stat.norm(e.key)] = e end
		end
		for _, e in ipairs(entries) do
			local spec
			if e.note then
				spec = Stat.note(e.note)
			elseif not consumed[e] then
				local o = e.opts or {}
				if pairOn and type(e.value) == "number" and o.Max == nil then
					for _, suf in ipairs(Stat.PAIR) do
						local p = byNorm[Stat.norm(e.key .. suf)]
						if p and p ~= e and not consumed[p] and type(p.value) == "number" and p.value > 0 then
							local o2 = {}
							for k, v in pairs(o) do o2[k] = v end
							o2.Max = p.value
							o2.PairPct = true
							o = o2
							consumed[p] = true
							break
						end
					end
				end
				spec = Stat.makeSpec(e.key, e.value, o, e.exact)
			end
			if spec then
				local base = spec.nkey or "note"
				seen[base] = (seen[base] or 0) + 1
				spec.uid = base .. "#" .. seen[base]
				specs[#specs + 1] = spec
			end
		end
		return specs
	end

	function Stat.toText(specs)
		local out = {}
		for _, s in ipairs(specs) do
			local v = s.text
			if s.kind == "chips" then
				v = table.concat(s.list, ", ")
			elseif s.kind == "progress" then
				v = (s.tail ~= nil and s.tail ~= "") and s.tail or s.text
			end
			out[#out + 1] = (s.kind == "note") and s.text or ((s.key or "") .. ": " .. tostring(v))
		end
		return table.concat(out, "\n")
	end

	function Stat.colorFn(c, default)
		if typeof(c) == "Color3" then
			return function() return c end
		end
		if type(c) == "string" then
			local n = string.lower(c)
			n = Stat.ALIAS[n] or n
			if typeof(T[n]) == "Color3" then
				return function() return T[n] end
			end
		end
		return function() return T[default] end
	end

	function Stat.asset(id)
		local s = tostring(id)
		if s:find("rbxassetid://", 1, true) or s:find("rbxasset://", 1, true) or s:find("http", 1, true) then
			return s
		end
		return "rbxassetid://" .. s
	end

	function Stat.tileStatusText(spec)
		local w = spec.word or ""
		if Stat.WORD[w] then
			return spec.status and "On" or "Off"
		end
		return w:sub(1, 1):upper() .. w:sub(2)
	end

	function Stat.metrics(mode, compact)
		if mode == "tiles" then
			if compact then
				return {padY = 6, padX = 8, gap = 2, labelH = 12, labelSize = TS(10), valSize = TS(13), valH = 16, pillH = 16, chipH = 22, tileH = 40}
			end
			return {padY = 7, padX = 10, gap = 2, labelH = 13, labelSize = TS(11), valSize = TS(15), valH = 18, pillH = 18, chipH = 24, tileH = 48}
		end
		if compact then
			return {padY = 5, padX = 0, gap = 2, labelH = 13, labelSize = TS(11), valSize = TS(13), valH = 16, pillH = 16, chipH = 22, tileH = 0}
		end
		return {padY = 9, padX = 0, gap = 3, labelH = 15, labelSize = TS(12), valSize = TS(17), valH = 20, pillH = 20, chipH = 26, tileH = 0}
	end

	function Stat.newRow(M, mode)
		local row = {dyn = {}, mode = mode}

		local Frame = Instance.new("Frame")
		Frame.Name = "Stat"
		Frame.Size = UDim2.new(1, 0, 0, M.tileH)
		Frame.AutomaticSize = Enum.AutomaticSize.Y
		Frame.BorderSizePixel = 0

		local Stack = Instance.new("Frame")
		Stack.Name = "Stack"
		Stack.Size = UDim2.new(1, 0, 0, 0)
		Stack.AutomaticSize = Enum.AutomaticSize.Y
		Stack.BackgroundTransparency = 1
		Stack.BorderSizePixel = 0

		local SL = Instance.new("UIListLayout")
		SL.Padding = UDim.new(0, M.gap)
		SL.SortOrder = Enum.SortOrder.LayoutOrder
		SL.Parent = Stack

		local SP = Instance.new("UIPadding")
		SP.PaddingTop = UDim.new(0, M.padY)
		SP.PaddingBottom = UDim.new(0, M.padY)
		SP.PaddingLeft = UDim.new(0, M.padX)
		SP.PaddingRight = UDim.new(0, M.padX)
		SP.Parent = Stack

		if mode == "tiles" then
			bind(Frame, "BackgroundColor3", K.inset)
			corner(Frame, 8)
			stroke(Frame, K.border, 1)
			Stack.Parent = Frame
		else
			Frame.BackgroundTransparency = 1
			local FL = Instance.new("UIListLayout")
			FL.SortOrder = Enum.SortOrder.LayoutOrder
			FL.Parent = Frame

			local Div = Instance.new("Frame")
			Div.Name = "Divider"
			Div.Size = UDim2.new(1, 0, 0, 1)
			Div.BorderSizePixel = 0
			Div.LayoutOrder = 1
			bind(Div, "BackgroundColor3", K.border)
			Div.Parent = Frame
			row.Div = Div

			Stack.LayoutOrder = 2
			Stack.Parent = Frame
		end

		row.Frame = Frame
		row.Stack = Stack
		row.Label = label(Stack, {
			Name = "Key", Size = UDim2.new(1, 0, 0, M.labelH), Text = "", Font = F_R, TextSize = M.labelSize,
			TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1,
		}, "dim")
		return row
	end

	function Stat.buildValue(row, spec, M, copyable)
		for _, obj in ipairs(row.dyn) do
			pcall(function() obj:Destroy() end)
		end
		row.dyn = {}
		local Stack = row.Stack
		local kind = spec.kind
		local tiles = row.mode == "tiles"

		if kind == "chips" then
			local Flow = Instance.new("Frame")
			Flow.Name = "Chips"
			Flow.Size = UDim2.new(1, 0, 0, 0)
			Flow.AutomaticSize = Enum.AutomaticSize.Y
			Flow.BackgroundTransparency = 1
			Flow.BorderSizePixel = 0
			Flow.LayoutOrder = 2
			Flow.Parent = Stack
			row.dyn[#row.dyn + 1] = Flow

			local FL = Instance.new("UIListLayout")
			FL.FillDirection = Enum.FillDirection.Horizontal
			FL.Wraps = true
			FL.Padding = UDim.new(0, 6)
			FL.SortOrder = Enum.SortOrder.LayoutOrder
			FL.Parent = Flow

			local chipColor = Stat.colorFn(spec.color, "text")
			for i, text in ipairs(spec.list) do
				local Chip = Instance.new("TextLabel")
				Chip.Size = UDim2.new(0, math.min(measure(text, TS(12), F_M) + 22, 220), 0, M.chipH)
				Chip.LayoutOrder = i
				Chip.BorderSizePixel = 0
				Chip.Text = text
				Chip.Font = F_M
				Chip.TextSize = TS(12)
				Chip.TextTruncate = Enum.TextTruncate.AtEnd
				bind(Chip, "BackgroundColor3", K.soft)
				bind(Chip, "TextColor3", chipColor)
				Chip.Parent = Flow
				corner(Chip, 8)
				stroke(Chip, K.accBorder, 1, 0.3)
			end
			return
		end

		local hasPill = spec.pill ~= nil and spec.pill ~= false and tostring(spec.pill) ~= ""
		if tiles and spec.pillAuto then hasPill = false end
		local hasIcon = (not hasPill) and spec.icon ~= nil and spec.icon ~= false
		local pillText = hasPill and tostring(spec.pill) or ""
		local accW = 0
		if hasPill then
			accW = math.floor(measure(pillText, TS(10), F_B)) + 30
		elseif hasIcon then
			accW = 20
		end
		local gap = accW > 0 and (accW + 10) or 0

		local isNote = kind == "note"
		local isStatus = kind == "status"
		local minH = isNote and 14 or M.valH
		local dotW = (tiles and isStatus and not hasPill) and 12 or 0

		local offKey = tiles and "dim" or "red"
		local statusKey = spec.status and "ok" or offKey
		local defaultCol = K.white
		if isStatus then
			defaultCol = statusKey
		elseif isNote then
			defaultCol = "dim"
		elseif spec.empty then
			defaultCol = K.dim2
		end
		local valueFn = Stat.colorFn(spec.color, defaultCol)
		local text = (tiles and isStatus) and Stat.tileStatusText(spec) or spec.text

		local Line = Instance.new("Frame")
		Line.Name = "ValueLine"
		Line.Size = UDim2.new(1, 0, 0, minH)
		Line.AutomaticSize = Enum.AutomaticSize.Y
		Line.BackgroundTransparency = 1
		Line.BorderSizePixel = 0
		Line.LayoutOrder = 2
		Line.Parent = Stack
		row.dyn[#row.dyn + 1] = Line

		if dotW > 0 then
			local Dot = Instance.new("Frame")
			Dot.Name = "Dot"
			Dot.Size = UDim2.new(0, 7, 0, 7)
			Dot.Position = UDim2.new(0, 0, 0, minH / 2)
			Dot.AnchorPoint = Vector2.new(0, 0.5)
			Dot.BorderSizePixel = 0
			bind(Dot, "BackgroundColor3", valueFn)
			Dot.Parent = Line
			corner(Dot, 4)
		end

		local V
		if copyable then
			V = Instance.new("TextBox")
			V.TextEditable = false
			V.ClearTextOnFocus = false
			V.MultiLine = true
		else
			V = Instance.new("TextLabel")
		end
		V.Name = "Value"
		V.Size = UDim2.new(1, -(gap + dotW), 0, minH)
		V.Position = UDim2.new(0, dotW, 0, 0)
		V.AutomaticSize = Enum.AutomaticSize.Y
		V.BackgroundTransparency = 1
		V.BorderSizePixel = 0
		V.Text = text
		V.Font = isNote and F_R or F_B
		V.TextSize = isNote and TS(12) or M.valSize
		V.TextXAlignment = LEFT
		V.TextYAlignment = isNote and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
		V.TextWrapped = true
		bind(V, "TextColor3", valueFn)
		V.Parent = Line

		if hasPill then
			local pcol = Stat.colorFn(spec.pillColor, isStatus and (spec.status and "ok" or "red") or "dim")
			local Pill = Instance.new("Frame")
			Pill.Name = "Pill"
			Pill.Size = UDim2.new(0, accW, 0, M.pillH)
			Pill.Position = UDim2.new(1, 0, 0, minH / 2)
			Pill.AnchorPoint = Vector2.new(1, 0.5)
			Pill.BorderSizePixel = 0
			bind(Pill, "BackgroundColor3", function() return T[K.inset]:Lerp(pcol(), 0.16) end)
			Pill.Parent = Line
			corner(Pill, 10)
			stroke(Pill, function() return T[K.inset]:Lerp(pcol(), 0.6) end, 1, 0)

			local Dot = Instance.new("Frame")
			Dot.Size = UDim2.new(0, 6, 0, 6)
			Dot.Position = UDim2.new(0, 9, 0.5, 0)
			Dot.AnchorPoint = Vector2.new(0, 0.5)
			Dot.BorderSizePixel = 0
			bind(Dot, "BackgroundColor3", pcol)
			Dot.Parent = Pill
			corner(Dot, 3)

			label(Pill, {
				Size = UDim2.new(1, -18, 1, 0), Position = UDim2.new(0, 18, 0, 0), Text = pillText,
				Font = F_B, TextSize = TS(10), TextXAlignment = LEFT,
			}, pcol)
		elseif hasIcon then
			local Img = Instance.new("ImageLabel")
			Img.Name = "Icon"
			Img.Size = UDim2.new(0, 20, 0, 20)
			Img.Position = UDim2.new(1, 0, 0, minH / 2)
			Img.AnchorPoint = Vector2.new(1, 0.5)
			Img.BackgroundTransparency = 1
			Img.Image = Stat.asset(spec.icon)
			bind(Img, "ImageColor3", Stat.colorFn(spec.iconColor, "acc"))
			Img.Parent = Line
		end

		if kind == "progress" then
			local tail = spec.tail or ""
			local tailW = tail ~= "" and (math.ceil(measure(tail, TS(11), F_R)) + 4) or 0

			local Bar = Instance.new("Frame")
			Bar.Name = "Progress"
			Bar.Size = UDim2.new(1, -gap, 0, 14)
			Bar.BackgroundTransparency = 1
			Bar.BorderSizePixel = 0
			Bar.LayoutOrder = 3
			Bar.Parent = Stack
			row.dyn[#row.dyn + 1] = Bar

			local Track = Instance.new("Frame")
			Track.Size = UDim2.new(1, -(tailW > 0 and (tailW + 10) or 0), 0, 6)
			Track.Position = UDim2.new(0, 0, 0.5, 0)
			Track.AnchorPoint = Vector2.new(0, 0.5)
			Track.BorderSizePixel = 0
			bind(Track, "BackgroundColor3", K.border)
			Track.Parent = Bar
			corner(Track, 3)

			local Fill = Instance.new("Frame")
			Fill.Size = UDim2.new(spec.pct, 0, 1, 0)
			Fill.BackgroundColor3 = Color3.new(1, 1, 1)
			Fill.BorderSizePixel = 0
			Fill.Parent = Track
			corner(Fill, 3)
			if spec.pct > 0 then
				local minW = Instance.new("UISizeConstraint")
				minW.MinSize = Vector2.new(6, 0)
				minW.Parent = Fill
			end
			local FG = Instance.new("UIGradient")
			bind(FG, "Color", function() return ColorSequence.new(T.acc, T.acc2) end)
			FG.Parent = Fill

			if tailW > 0 then
				label(Bar, {
					Size = UDim2.new(0, tailW, 1, 0), Position = UDim2.new(1, 0, 0, 0), AnchorPoint = Vector2.new(1, 0),
					Text = tail, Font = F_R, TextSize = TS(11), TextXAlignment = Enum.TextXAlignment.Right,
				}, "dim")
			end
		end
	end

	local function CreateParagraph(self, cfg)
		local title = cfg.Title ~= nil and tostring(cfg.Title) or nil
		if title == "" then title = nil end
		local icon = cfg.Icon
		if icon == nil then icon = Stat.DEFAULT_ICON end
		local copyable = toBool(cfg.Copyable, false)
		local compact = toBool(cfg.Compact, false)
		local plain = toBool(cfg.Plain, false)
		local wantGrid = toBool(cfg.Grid, false)
		local pairOn = toBool(cfg.Pair, true)
		local fixedCols = tonumber(cfg.Columns)
		local mode = cfg.Layout ~= nil and string.lower(tostring(cfg.Layout)) or nil
		if mode ~= "list" and mode ~= "tiles" then mode = nil end

		local parent, container = getParent(self, cfg)
		if not parent then return Null, Null, Null, Null end
		if S.beforeAdd then S.beforeAdd(parent) end
		local host, outer = parent, nil
		if S.host then host, outer = S.host(parent) end

		local source = typeof(cfg.Source) == "Instance" and cfg.Source or nil
		local entries
		if source then
			local okA, attrs = pcall(function() return source:GetAttributes() end)
			entries = Stat.parseEntries(okA and attrs or {}, false)
			entries.sorted = true
		else
			entries = Stat.parseEntries(cfg.Content, plain)
		end
		local noTranslate = toBool(cfg.NoTranslate, entries.sorted == true or #entries > 30)
		local hideEmpty = toBool(cfg.HideEmpty, entries.sorted == true)

		local headH = compact and 24 or 28
		local padTop = compact and 8 or 12

		local ParaFrame = Instance.new("Frame")
		ParaFrame.Name = "Paragraph"
		ParaFrame.Size = UDim2.new(1, S.inset or 0, 0, 0)
		if S.layoutOrder then ParaFrame.LayoutOrder = S.layoutOrder end
		ParaFrame.AutomaticSize = Enum.AutomaticSize.Y
		ParaFrame.BorderSizePixel = 0
		bind(ParaFrame, "BackgroundColor3", panelKey(parent))
		ParaFrame.Parent = host
		corner(ParaFrame, 12)
		local PStroke = stroke(ParaFrame, K.border, 1)
		ParaFrame.MouseEnter:Connect(function() smoothTween(PStroke, {Color = T[K.accBorder]}, 0.15) end)
		ParaFrame.MouseLeave:Connect(function() smoothTween(PStroke, {Color = T[K.border]}, 0.15) end)

		local PPad = Instance.new("UIPadding")
		PPad.PaddingLeft = UDim.new(0, 14)
		PPad.PaddingRight = UDim.new(0, 14)
		PPad.Parent = ParaFrame

		local PL = Instance.new("UIListLayout")
		PL.SortOrder = Enum.SortOrder.LayoutOrder
		PL.Parent = ParaFrame

		local Head = Instance.new("Frame")
		Head.Name = "Header"
		Head.Size = UDim2.new(1, 0, 0, headH)
		Head.BackgroundTransparency = 1
		Head.BorderSizePixel = 0
		Head.LayoutOrder = 1
		Head.Parent = ParaFrame

		local textX = 0
		if icon then
			local HImg = Instance.new("ImageLabel")
			HImg.Size = UDim2.new(0, 18, 0, 18)
			HImg.Position = UDim2.new(0, 0, 0.5, 0)
			HImg.AnchorPoint = Vector2.new(0, 0.5)
			HImg.BackgroundTransparency = 1
			HImg.Image = Stat.asset(icon)
			bind(HImg, "ImageColor3", "acc")
			HImg.Parent = Head
			textX = 26
		end

		local TitleLabel = label(Head, {
			Size = UDim2.new(1, -textX, 1, 0), Position = UDim2.new(0, textX, 0, 0), Text = "", Font = F_B,
			TextSize = TS(compact and 13 or 15), TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "acc")
		local Count = label(Head, {
			Size = UDim2.new(0, 60, 1, 0), Position = UDim2.new(1, 0, 0, 0), AnchorPoint = Vector2.new(1, 0), Text = "",
			Font = F_C, TextSize = TS(11), TextXAlignment = Enum.TextXAlignment.Right, Visible = false,
		}, "dim")
		local TitleSrc = label(Head, {Size = UDim2.new(0, 0, 0, 0), Text = title or "", Visible = false}, "dim")
		local titleEntry = trk(TitleSrc, "Text", title or "")
		local function syncTitle()
			TitleLabel.Text = titleFmt(TitleSrc.Text)
		end
		TitleSrc:GetPropertyChangedSignal("Text"):Connect(syncTitle)
		syncTitle()

		local HLine = Instance.new("Frame")
		HLine.Name = "HeaderLine"
		HLine.Size = UDim2.new(1, 0, 0, 2)
		HLine.BorderSizePixel = 0
		HLine.LayoutOrder = 2
		bind(HLine, "BackgroundColor3", "acc")
		HLine.Parent = ParaFrame
		corner(HLine, 1)
		local HG = Instance.new("UIGradient")
		HG.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.85)})
		HG.Parent = HLine

		local Tools = Instance.new("Frame")
		Tools.Name = "Tools"
		Tools.Size = UDim2.new(1, 0, 0, 34)
		Tools.BackgroundTransparency = 1
		Tools.BorderSizePixel = 0
		Tools.LayoutOrder = 3
		Tools.Visible = false
		Tools.Parent = ParaFrame

		local btnW = math.floor(measure("Hide empty", TS(10), F_M)) + 20
		local FilterBox = Instance.new("TextBox")
		FilterBox.Name = "Filter"
		FilterBox.Size = UDim2.new(1, -(btnW + 8), 0, 24)
		FilterBox.Position = UDim2.new(0, 0, 0.5, 2)
		FilterBox.AnchorPoint = Vector2.new(0, 0.5)
		FilterBox.Text = ""
		FilterBox.PlaceholderText = "Filter..."
		FilterBox.ClearTextOnFocus = false
		FilterBox.Font = F_R
		FilterBox.TextSize = TS(12)
		FilterBox.TextXAlignment = LEFT
		FilterBox.BorderSizePixel = 0
		bind(FilterBox, "BackgroundColor3", K.inset)
		bind(FilterBox, "TextColor3", "text")
		bind(FilterBox, "PlaceholderColor3", K.dim2)
		FilterBox.Parent = Tools
		corner(FilterBox, 8)
		local FStroke = stroke(FilterBox, K.border, 1)
		local FPad = Instance.new("UIPadding")
		FPad.PaddingLeft = UDim.new(0, 9)
		FPad.PaddingRight = UDim.new(0, 9)
		FPad.Parent = FilterBox
		FilterBox.Focused:Connect(function() smoothTween(FStroke, {Color = T.acc}, 0.15) end)
		FilterBox.FocusLost:Connect(function() smoothTween(FStroke, {Color = T[K.border]}, 0.15) end)

		local EmptyBtn = Instance.new("TextButton")
		EmptyBtn.Name = "HideEmpty"
		EmptyBtn.Size = UDim2.new(0, btnW, 0, 24)
		EmptyBtn.Position = UDim2.new(1, 0, 0.5, 2)
		EmptyBtn.AnchorPoint = Vector2.new(1, 0.5)
		EmptyBtn.Text = "Hide empty"
		EmptyBtn.Font = F_M
		EmptyBtn.TextSize = TS(10)
		EmptyBtn.AutoButtonColor = false
		EmptyBtn.BorderSizePixel = 0
		bind(EmptyBtn, "BackgroundColor3", function() return hideEmpty and T[K.soft] or T[K.inset] end)
		bind(EmptyBtn, "TextColor3", function() return hideEmpty and T.acc or T.dim end)
		EmptyBtn.Parent = Tools
		corner(EmptyBtn, 8)
		local EStroke = stroke(EmptyBtn, function() return hideEmpty and T[K.accBorder] or T[K.border] end, 1)

		local Rows = Instance.new("Frame")
		Rows.Name = "Rows"
		Rows.Size = UDim2.new(1, 0, 0, 0)
		Rows.AutomaticSize = Enum.AutomaticSize.Y
		Rows.BackgroundTransparency = 1
		Rows.BorderSizePixel = 0
		Rows.LayoutOrder = 4
		Rows.Parent = ParaFrame

		local RL = Instance.new("UIListLayout")
		RL.SortOrder = Enum.SortOrder.LayoutOrder
		RL.Parent = Rows

	 local specs = {}
		local M = mode and Stat.metrics(mode, compact) or nil
		local cols = 1
		local groups, rowByUid, groupState = {}, {}, {}
		local filterText = ""
		local showTools = false
		local searchEntry
		local render, refreshVisibility

		local function layoutHeader()
			local has = title ~= nil
			Head.Visible = has
			HLine.Visible = has
			Count.Visible = has and showTools
			TitleLabel.Size = UDim2.new(1, -(textX + ((has and showTools) and 64 or 0)), 1, 0)
			PPad.PaddingTop = UDim.new(0, has and padTop or 2)
			PPad.PaddingBottom = UDim.new(0, 4)
			Tools.Visible = showTools
		end

		local function keyText()
			local t = {title or ""}
			for _, s in ipairs(specs) do
				t[#t + 1] = s.key or ""
			end
			return string.lower(table.concat(t, " "))
		end

		local function computeCols()
			if fixedCols then return math.max(1, math.floor(fixedCols)) end
			local W = Rows.AbsoluteSize.X
			if W <= 0 then return cols end
			local minTile = compact and 130 or 150
			return math.max(1, math.min(3, math.floor((W + Stat.GAP) / (minTile + Stat.GAP))))
		end

		local function applySpan(row, s)
			if mode ~= "tiles" then return end
			local long = (s.kind == "text" or s.kind == "progress") and #(s.text or "") > 14
			local full = cols <= 1 or s.kind == "chips" or s.kind == "note" or long
			if full then
				row.Frame.Size = UDim2.new(1, 0, 0, M.tileH)
			else
				row.Frame.Size = UDim2.new(1 / cols, -Stat.GAP, 0, M.tileH)
			end
		end

		local function relayoutCols()
			for _, row in pairs(rowByUid) do
				if row.spec then applySpan(row, row.spec) end
			end
		end

		Rows:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if mode ~= "tiles" then return end
			local n = computeCols()
			if n ~= cols then
				cols = n
				relayoutCols()
			end
		end)

		local function ensureGroup(name)
			local g = groups[name]
			if g then return g end
			g = {name = name}

			local GF = Instance.new("Frame")
			GF.Name = "Group"
			GF.Size = UDim2.new(1, 0, 0, 0)
			GF.AutomaticSize = Enum.AutomaticSize.Y
			GF.BackgroundTransparency = 1
			GF.BorderSizePixel = 0
			GF.Parent = Rows
			local GLay = Instance.new("UIListLayout")
			GLay.SortOrder = Enum.SortOrder.LayoutOrder
			GLay.Parent = GF

			local GH = Instance.new("TextButton")
			GH.Name = "GroupHead"
			GH.Size = UDim2.new(1, 0, 0, 26)
			GH.BackgroundTransparency = 1
			GH.BorderSizePixel = 0
			GH.Text = ""
			GH.AutoButtonColor = false
			GH.LayoutOrder = 1
			GH.Visible = name ~= ""
			GH.Parent = GF

			local GArrow = label(GH, {Size = UDim2.new(0, 14, 1, 0), Text = ">", Font = F_B, TextSize = TS(12), Rotation = 90}, "acc")
			label(GH, {
				Size = UDim2.new(1, -64, 1, 0), Position = UDim2.new(0, 20, 0, 0), Text = name, Font = F_B, TextSize = TS(12),
				TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
			}, "text")
			local GCount = label(GH, {
				Size = UDim2.new(0, 40, 1, 0), Position = UDim2.new(1, 0, 0, 0), AnchorPoint = Vector2.new(1, 0), Text = "",
				Font = F_C, TextSize = TS(11), TextXAlignment = Enum.TextXAlignment.Right,
			}, "dim")

			local GLine = Instance.new("Frame")
			GLine.Name = "GroupLine"
			GLine.Size = UDim2.new(1, 0, 0, 1)
			GLine.BorderSizePixel = 0
			GLine.LayoutOrder = 2
			GLine.Visible = name ~= ""
			bind(GLine, "BackgroundColor3", K.border)
			GLine.Parent = GF

			local Items = Instance.new("Frame")
			Items.Name = "Items"
			Items.Size = UDim2.new(1, 0, 0, 0)
			Items.AutomaticSize = Enum.AutomaticSize.Y
			Items.BackgroundTransparency = 1
			Items.BorderSizePixel = 0
			Items.LayoutOrder = 3
			Items.Parent = GF
			local IL = Instance.new("UIListLayout")
			IL.SortOrder = Enum.SortOrder.LayoutOrder
			if mode == "tiles" then
				IL.FillDirection = Enum.FillDirection.Horizontal
				IL.Wraps = true
				IL.Padding = UDim.new(0, Stat.GAP)
				local IP = Instance.new("UIPadding")
				IP.PaddingTop = UDim.new(0, 8)
				IP.PaddingBottom = UDim.new(0, 8)
				IP.Parent = Items
			end
			IL.Parent = Items

			if name ~= "" then
				if groupState[name] == nil then
					groupState[name] = toBool(cfg.GroupCollapsed, false)
				end
				local function applyCollapse()
					local c = groupState[name] == true
					Items.Visible = not c
					smoothTween(GArrow, {Rotation = c and 0 or 90}, 0.15)
				end
				GH.MouseButton1Click:Connect(function()
					groupState[name] = not (groupState[name] == true)
					applyCollapse()
				end)
				applyCollapse()
			end

			g.Frame, g.Items, g.Count = GF, Items, GCount
			groups[name] = g
			return g
		end

		local function updateRow(row, spec)
			local isNote = spec.kind == "note"
			row.Label.Visible = not isNote
			if not isNote and row.keyText ~= spec.key then
				row.keyText = spec.key
				if row.entry then
					row.entry.orig = spec.key
					applyEntry(row.entry)
				else
					row.Label.Text = spec.key
				end
			end
			if row.sig ~= spec.sig then
				row.sig = spec.sig
				Stat.buildValue(row, spec, M, copyable)
			end
		end

		function refreshVisibility()
			local q = filterText
			local total, shown = 0, 0
			local perGroup = {}
			for _, s in ipairs(specs) do
				local row = rowByUid[s.uid]
				if row then
					total = total + 1
					local vis = true
					if hideEmpty and s.empty then vis = false end
					if vis and q ~= "" then
						vis = string.find(string.lower(s.key or ""), q, 1, true) ~= nil
							or string.find(string.lower(s.text or ""), q, 1, true) ~= nil
					end
					row.Frame.Visible = vis
					if vis then
						shown = shown + 1
						perGroup[s.gname] = (perGroup[s.gname] or 0) + 1
					end
				end
			end
			for name, g in pairs(groups) do
				local n = perGroup[name] or 0
				g.Frame.Visible = n > 0
				g.Count.Text = tostring(n)
			end
			Count.Text = (shown == total) and tostring(total) or (shown .. "/" .. total)
		end

		local function wantGroups()
			if cfg.Group == false then return false end
			if cfg.Group == true then return true end
			for _, s in ipairs(specs) do
				if s.group ~= nil then return true end
			end
			return #specs >= 14
		end

		function render()
			specs = Stat.buildSpecs(entries, pairOn)

			local wantTools = cfg.Search == true or (cfg.Search ~= false and #specs >= 14)
			if wantTools ~= showTools then
				showTools = wantTools
			end
			layoutHeader()

			local grouping = wantGroups()
			if not mode and #specs > 0 then
				mode = (grouping or #specs > 8 or entries.sorted == true) and "tiles" or "list"
				M = Stat.metrics(mode, compact)
				if mode == "tiles" then cols = computeCols() end
			end

			local counts = {}
			if grouping then
				for _, s in ipairs(specs) do
					if s.group == nil and s.rawKey then
						local g, rest = Stat.groupInfo(s.rawKey)
						s.auto, s.rest = g, rest
						if g then counts[g] = (counts[g] or 0) + 1 end
					end
				end
			end
			local order, seen = {}, {}
			for _, s in ipairs(specs) do
				local gname = ""
				if grouping and s.rawKey then
					if s.group ~= nil then
						gname = tostring(s.group)
					elseif s.auto and counts[s.auto] >= 3 then
						gname = s.auto
						if not s.exact then
							local r = Stat.prettyKey(Stat.trim(s.rest or ""))
							if r ~= "" then s.key = r end
						end
					else
						gname = "General"
					end
				end
				s.gname = gname
				if not seen[gname] then
					seen[gname] = true
					if gname ~= "General" then order[#order + 1] = gname end
				end
			end
			if seen["General"] then order[#order + 1] = "General" end

			local alive, perGroup = {}, {}
			for _, s in ipairs(specs) do
				local g = ensureGroup(s.gname)
				perGroup[s.gname] = (perGroup[s.gname] or 0) + 1
				local row = rowByUid[s.uid]
				if not row then
					row = Stat.newRow(M, mode)
					if not noTranslate then
						row.entry = trk(row.Label, "Text", "")
					end
					rowByUid[s.uid] = row
				end
				alive[s.uid] = true
				if row.Frame.Parent ~= g.Items then row.Frame.Parent = g.Items end
				row.Frame.LayoutOrder = perGroup[s.gname]
				if row.Div then row.Div.Visible = perGroup[s.gname] > 1 end
				row.spec = s
				updateRow(row, s)
				applySpan(row, s)
			end
			for uid, row in pairs(rowByUid) do
				if not alive[uid] then
					pcall(function() row.Frame:Destroy() end)
					rowByUid[uid] = nil
				end
			end
			for i, name in ipairs(order) do
				if groups[name] then groups[name].Frame.LayoutOrder = i end
			end
			for name, g in pairs(groups) do
				if not seen[name] then
					pcall(function() g.Frame:Destroy() end)
					groups[name] = nil
				end
			end

			refreshVisibility()
			if searchEntry then searchEntry.key = keyText() end
		end

		FilterBox:GetPropertyChangedSignal("Text"):Connect(function()
			filterText = string.lower(Stat.trim(FilterBox.Text))
			refreshVisibility()
		end)
		EmptyBtn.MouseButton1Click:Connect(function()
			hideEmpty = not hideEmpty
			smoothTween(EmptyBtn, {BackgroundColor3 = hideEmpty and T[K.soft] or T[K.inset], TextColor3 = hideEmpty and T.acc or T.dim}, 0.15)
			smoothTween(EStroke, {Color = hideEmpty and T[K.accBorder] or T[K.border]}, 0.15)
			refreshVisibility()
		end)

		layoutHeader()
		render()

		local function upsert(key, value, extra)
			local n = Stat.norm(key)
			for _, e in ipairs(entries) do
				if e.key and Stat.norm(e.key) == n then
					e.value = value
					if extra then
						local o = {}
						for k, v in pairs(e.opts or {}) do o[k] = v end
						for k, v in pairs(extra) do o[k] = v end
						e.opts = o
					end
					return true
				end
			end
			entries[#entries + 1] = {key = tostring(key), value = value, opts = extra or {}}
			if entries.sorted then table.sort(entries, Stat.byKey) end
			return false
		end

		local function removeKey(key)
			local n = Stat.norm(key)
			for i, e in ipairs(entries) do
				if e.key and Stat.norm(e.key) == n then
					table.remove(entries, i)
					return true
				end
			end
			return false
		end

		local controller = {}
		function controller:Set(newTitle, newContent)
			if newTitle ~= nil then
				title = tostring(newTitle)
				if title == "" then title = nil end
				titleEntry.orig = title or ""
				applyEntry(titleEntry)
				layoutHeader()
			end
			if newContent ~= nil then
				local sorted = entries.sorted
				entries = Stat.parseEntries(newContent, plain)
				if sorted and not entries.sorted then entries.sorted = true end
				render()
			elseif searchEntry then
				searchEntry.key = keyText()
			end
		end
		function controller:SetTitle(newTitle)
			controller:Set(newTitle, nil)
		end
		function controller:SetContent(newContent)
			controller:Set(nil, newContent)
		end
		function controller:SetValue(key, value, extra)
			if value == nil then
				local removed = removeKey(key)
				render()
				return removed
			end
			local existed = upsert(key, value, extra)
			render()
			return existed
		end
		function controller:Remove(key)
			local removed = removeKey(key)
			render()
			return removed
		end
		function controller:Refresh()
			if not source then return end
			local okA, attrs = pcall(function() return source:GetAttributes() end)
			entries = Stat.parseEntries(okA and attrs or {}, false)
			entries.sorted = true
			render()
		end
		function controller:Get()
			return TitleSrc.Text, Stat.toText(specs)
		end
		controller.Frame = outer or ParaFrame
		controller.TitleLabel = TitleLabel
		controller.Rows = Rows
		finish(controller, outer or ParaFrame)

		if source then
			local pending, scheduled, conn = {}, false, nil
			conn = BulbGui:_conn(source.AttributeChanged, function(name)
				pending[name] = true
				if scheduled then return end
				scheduled = true
				task.defer(function()
					scheduled = false
					if not ParaFrame.Parent then
						if conn then conn:Disconnect() end
						return
					end
					for n in pairs(pending) do
						local v = source:GetAttribute(n)
						if v == nil then removeKey(n) else upsert(n, v) end
					end
					table.clear(pending)
					render()
				end)
			end)
		end

		task.defer(function()
			if mode == "tiles" then
				local n = computeCols()
				if n ~= cols then
					cols = n
					relayoutCols()
				end
			end
		end)

		local shown = outer or ParaFrame
		local page = container and S.gridPage and S.gridPage(container) or nil
		if wantGrid and page and parent == container and page.AddCard then
			page.AddCard({
				Name = title or "Stats",
				Frame = shown,
				Weight = function() return #specs + 2 end,
				Key = keyText,
			})
		else
			local entry = S.reg(parent, shown, title or "Stats")
			if entry and parent == container then
				searchEntry = entry
				if searchEntry.frame ~= shown then searchEntry = nil end
				if searchEntry then searchEntry.key = keyText() end
			end
		end

		return outer or ParaFrame, TitleLabel, Rows, controller
	end
	return CreateParagraph
end

local function installShared(obj, hooks)
	local BulbGui = obj
	local removeTab = hooks.removeTab

	function obj:_allowVersion(name, required)
		if self._gate == false then return true end
		local need = toNum(required, nil)
		if need == nil then return true end
		need = math.max(0, math.floor(need))
		local gui = self._version or GUI_VERSION
		if gui == 0 then return true end
		local message
		if need == 0 then
			message = name .. " is a beta function (version 0) and can only run when the GUI version is 0. The current GUI version is " .. gui .. "."
		elseif need > gui then
			message = name .. " requires GUI version " .. need .. ", but the current GUI version is " .. gui .. ". This function cannot be executed."
		else
			return true
		end
		warn("[HubGui] " .. message)
		local prev = self._gate
		self._gate = false
		pcall(function()
			self:ConfirmationAction({
				Title = need == 0 and "Beta Function" or "Version Not Supported",
				Message = message,
				ConfirmText = "OK",
				Single = true,
			})
		end)
		self._gate = prev
		return false
	end

	function obj:_conn(signal, fn)
		local c = signal:Connect(fn)
		BulbGui._conns = BulbGui._conns or {}
		table.insert(BulbGui._conns, c)
		return c
	end

	function obj:_viewport()
		local cam = workspace.CurrentCamera
		return cam and cam.ViewportSize or Vector2.new(1280, 720)
	end

	function obj:_isMobile()
		local vp = self:_viewport()
		return UIS.TouchEnabled and (not UIS.KeyboardEnabled or vp.X < 900)
	end

	function obj:_insets()
		local top = 0
		pcall(function() top = GuiService:GetGuiInset().Y end)
		local m = self:_isMobile() and 4 or 0
		return {l = m, t = top + m, r = m, b = m}
	end

	function obj:_pad()
		return self._edgePad or {l = 12, t = 12, r = 12, b = 12}
	end

	function obj:_limits()
		local minW, minH = self._minSize.X, self._minSize.Y
		local maxW, maxH = self._maxSize.X, self._maxSize.Y
		local initW, initH = self._initSize.X, self._initSize.Y
		local o = self._wopts or {}
		if o.clamp ~= false or (o.mobileFit ~= false and self:_isMobile()) then
			local vp, ins, pad = self:_viewport(), self:_insets(), self:_pad()
			local availW = vp.X - ins.l - ins.r + pad.l + pad.r
			local availH = vp.Y - ins.t - ins.b + pad.t + pad.b
			maxW, maxH = math.min(maxW, availW), math.min(maxH, availH)
			initW, initH = math.min(initW, maxW), math.min(initH, maxH)
			minW, minH = math.min(minW, maxW), math.min(minH, maxH)
		end
		return minW, minH, maxW, maxH, initW, initH
	end

	-- Clamp (and optionally snap) a window rectangle to the visible screen.
	function obj:_clampXY(x, y, w, h, snap)
		local o = self._wopts or {}
		local vp, ins, pad = self:_viewport(), self:_insets(), self:_pad()
		local minX, minY = ins.l - pad.l, ins.t - pad.t
		local maxX, maxY = vp.X - ins.r - w + pad.r, vp.Y - ins.b - h + pad.b
		if snap and o.snap ~= false then
			local d = o.snapDist or 12
			local cx, cy = math.floor((vp.X - w) / 2), math.floor((vp.Y - h) / 2)
			if math.abs(x - minX) <= d then x = minX
			elseif math.abs(x - maxX) <= d then x = maxX
			elseif math.abs(x - cx) <= d then x = cx end
			if math.abs(y - minY) <= d then y = minY
			elseif math.abs(y - maxY) <= d then y = maxY
			elseif math.abs(y - cy) <= d then y = cy end
		end
		if o.clamp ~= false then
			x = (maxX < minX) and minX or math.clamp(x, minX, maxX)
			y = (maxY < minY) and minY or math.clamp(y, minY, maxY)
		end
		return math.floor(x + 0.5), math.floor(y + 0.5)
	end

	function obj:_applyClamp(animate)
		local S = self.Shadow
		if not S or not S.Parent or self._animating or not S.Visible then return end
		local x, y = S.AbsolutePosition.X, S.AbsolutePosition.Y
		local nx, ny = self:_clampXY(x, y, S.AbsoluteSize.X, S.AbsoluteSize.Y, false)
		if nx ~= x or ny ~= y then
			local pos = UDim2.new(0, nx, 0, ny)
			if animate then smoothTween(S, {Position = pos}, 0.2) else S.Position = pos end
		end
	end

	function obj:_fitNotifHolder()
		local H = self.NotifHolder
		if not H or not H.Parent then return end
		self._notifW = self._notifW or H.Size.X.Offset
		local vp = self:_viewport()
		local w = math.min(self._notifW, vp.X - 24)
		local topAnchor = H.AnchorPoint.Y == 0
		local fit = (self._wopts or {}).mobileFit ~= false and self:_isMobile()
		local extra = (topAnchor and fit) and self:_insets().t or 0
		H.Size = UDim2.new(0, w, 1, -(24 + extra))
		if topAnchor then
			H.Position = UDim2.new(H.Position.X.Scale, H.Position.X.Offset, 0, 12 + extra)
		end
	end

	function obj:_refit()
		local S = self.Shadow
		if not S or not S.Parent or not S.Visible or self._animating then return end
		local minW, minH, maxW, maxH = self:_limits()
		local w = math.clamp(S.AbsoluteSize.X, minW, maxW)
		local h = self._minimized and S.AbsoluteSize.Y or math.clamp(S.AbsoluteSize.Y, minH, maxH)
		if w ~= S.AbsoluteSize.X or h ~= S.AbsoluteSize.Y then
			S.Size = UDim2.new(0, w, 0, h)
		end
		self:_applyClamp(false)
		self:_fitNotifHolder()
	end

	function obj:_syncToggleVis()
		local b = self.ToggleBtn
		if not b then return end
		local want = self._toggleWanted ~= false
		if self._gating then want = false end
		local o = self._wopts or {}
		if want and self._open and o.mobileFit ~= false and self:_isMobile() then want = false end
		b.Visible = want
	end

	function obj:ResetWindow()
		local S = self.Shadow
		if not S or not S.Parent then return false end
		if self._minimized then self:_setMinimized(false) end
		local _, _, _, _, w, h = self:_limits()
		local vp = self:_viewport()
		local pos = UDim2.new(0, math.floor((vp.X - w) / 2), 0, math.floor((vp.Y - h) / 2))
		smoothTween(S, {Size = UDim2.new(0, w, 0, h), Position = pos}, 0.3)
		if self._savedFlags then
			self._savedFlags["_WindowWidth"] = w
			self._savedFlags["_WindowHeight"] = h
			if self._saveConfig then pcall(function() self:_saveConfig() end) end
		end
		return true
	end

	function obj:_initWindowTools()
		self._notifW = nil
		self._kbPrev = nil
		local S = self.Shadow
		if not S then return end
		self:_conn(S:GetPropertyChangedSignal("AbsoluteSize"), function()
			if (self._wopts or {}).clamp ~= false then self:_applyClamp(false) end
		end)
		local cam = workspace.CurrentCamera
		if cam then
			self:_conn(cam:GetPropertyChangedSignal("ViewportSize"), function() self:_refit() end)
		end
		-- Mobile: lift the window above the on-screen keyboard while typing.
		self:_conn(UIS.TextBoxFocused, function(box)
			local o = self._wopts or {}
			local W = self.Shadow
			if o.mobileFit == false or not self:_isMobile() or not W or not W.Visible then return end
			if not box:IsDescendantOf(W) then return end
			local vp = self:_viewport()
			if W.AbsolutePosition.Y + W.AbsoluteSize.Y <= vp.Y * 0.5 then return end
			if not self._kbPrev then
				self._kbPrev = UDim2.new(0, W.AbsolutePosition.X, 0, W.AbsolutePosition.Y)
			end
			local ins, pad = self:_insets(), self:_pad()
			smoothTween(W, {Position = UDim2.new(0, W.AbsolutePosition.X, 0, ins.t - pad.t)}, 0.2)
		end)
		self:_conn(UIS.TextBoxFocusReleased, function()
			local prev = self._kbPrev
			if not prev then return end
			self._kbPrev = nil
			local W = self.Shadow
			if W and W.Parent then smoothTween(W, {Position = prev}, 0.2) end
		end)
		self:_fitNotifHolder()
	end

	function obj:_savedSizeOrDefault()
		local minW, minH, maxW, maxH, initW, initH = self:_limits()
		local sw = self._savedFlags and self._savedFlags["_WindowWidth"]
		local sh = self._savedFlags and self._savedFlags["_WindowHeight"]
		if type(sw) == "number" and type(sh) == "number" and sw >= minW and sw <= maxW and sh >= minH and sh <= maxH then
			return sw, sh
		end
		return initW, initH
	end

	function obj:_saveWindowState()
		if not self._savedFlags or not self.Shadow then return end
		local S = self.Shadow
		self._savedFlags["_WindowWidth"] = S.AbsoluteSize.X
		self._savedFlags["_WindowHeight"] = (self._minimized and self._restoreH) or S.AbsoluteSize.Y
		self._savedFlags["_WindowPosX"] = S.AbsolutePosition.X
		self._savedFlags["_WindowPosY"] = S.AbsolutePosition.Y
		if self._saveConfig then pcall(function() self:_saveConfig() end) end
	end

	function obj:_launcherCenter()
		local b = self.ToggleBtn
		if b and b.Parent then
			return b.AbsolutePosition + b.AbsoluteSize / 2
		end
		local vp = workspace.CurrentCamera.ViewportSize
		return Vector2.new(vp.X / 2, vp.Y / 2)
	end

	function obj:_toggleWindow()
		if self.Shadow and self.Shadow.Visible then self:_hideWindow() else self:_showWindow() end
	end

	function obj:_createScreenGui()
		local ScreenGui = Instance.new("ScreenGui")
		ScreenGui.Name = "HubGui"
		ScreenGui.ResetOnSpawn = false
		ScreenGui.IgnoreGuiInset = true
		ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		ScreenGui.Parent = CoreGui
		return ScreenGui
	end

	function obj:_setupDraggableWindow(handles, Shadow)
		local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
		for _, handle in ipairs(handles) do
			handle.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					dragStart = input.Position
					startPos = UDim2.new(0, Shadow.AbsolutePosition.X, 0, Shadow.AbsolutePosition.Y)
					input.Changed:Connect(function()
						if input.UserInputState == Enum.UserInputState.End then
							dragging = false
							if self._savedFlags then
								self._savedFlags["_WindowPosX"] = Shadow.AbsolutePosition.X
								self._savedFlags["_WindowPosY"] = Shadow.AbsolutePosition.Y
								if self._saveConfig then pcall(function() self:_saveConfig() end) end
							end
						end
					end)
				end
			end)
			handle.InputChanged:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
					dragInput = input
				end
			end)
		end
		self:_conn(UIS.InputChanged, function(input)
			if input == dragInput and dragging then
				local delta = input.Position - dragStart
				local nx, ny = self:_clampXY(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y, Shadow.AbsoluteSize.X, Shadow.AbsoluteSize.Y, true)
				Shadow.Position = UDim2.new(0, nx, 0, ny)
			end
		end)
	end

	function obj:_showLoadNotification(config, name)
		if config.LoadedNotification ~= false then
			task.spawn(function()
				task.wait(0.1)
				local prev = self._gate
				self._gate = false
				self:Notify({
					Title = config.NotifyTitle or "Load Script",
					Content = config.NotifyContent or (name .. " on initialisation!"),
					Duration = config.NotifyDuration or 3,
					Image = config.NotifyImage or "10723434711"
				})
				self._gate = prev
			end)
		end
	end

	function obj:SetLanguage(lang)
		lang = normalizeLang(lang)
		currentLang = lang
		self._lang = lang
		transBackoff = 0
		clearQueue()
		local live = {}
		for _, e in ipairs(translatables) do
			if e.inst and e.inst.Parent then live[#live + 1] = e end
		end
		translatables = live
		for _, e in ipairs(live) do
			applyEntry(e)
		end
		if self._savedFlags then
			self._savedFlags["_Language"] = lang
			if self._saveConfig then pcall(function() self:_saveConfig() end) end
		end
		return true
	end

	function obj:GetLanguage()
		return currentLang
	end

	function obj:Show() self:_showWindow() end

	function obj:Hide() self:_hideWindow() end

	function obj:ToggleUI() self:_toggleWindow() end

	function obj:IsVisible() return self.Shadow ~= nil and self.Shadow.Visible end

	function obj:GetStats() return self._fps or 0, self._ping or 0 end

	function obj:GetFlag(key)
		return self._savedFlags and self._savedFlags[key]
	end

	function obj:SetFlag(key, value)
		if not self._savedFlags or key == nil then return false end
		self._savedFlags[key] = value
		if self._saveConfig then pcall(function() self:_saveConfig() end) end
		return true
	end

	function obj:GetVersion()
		return GUI_VERSION, BulbGui._version or GUI_VERSION, TVersion
	end

	function obj:GetGuiVersion()
		return GUI_VERSION
	end

	function obj:GetActiveVersion()
		return BulbGui._version or GUI_VERSION
	end

	function obj:GetScriptVersion()
		return TVersion
	end

	local function resolveTab(target)
		local tabs = BulbGui.Tabs
		if type(tabs) ~= "table" then return nil end
		if type(target) == "table" then
			local e = rawget(target, "_entry")
			if e then return e end
			for _, t in ipairs(tabs) do
				if t == target then return t end
			end
			target = rawget(target, "Name")
		end
		if type(target) == "string" then
			local l = string.lower(target)
			for _, t in ipairs(tabs) do
				if string.lower(t.Name) == l then return t end
			end
		elseif type(target) == "number" then
			return tabs[target]
		end
		return nil
	end

	function obj:DeleteTab(target, confirm)
		local entry = resolveTab(target)
		if not entry then return false end
		if confirm == true then
			self:ConfirmationAction({
				Title = "Delete Tab",
				Message = "Delete tab '" .. entry.Name .. "'?",
				ConfirmText = "Delete",
				CancelText = "Cancel",
				OnConfirm = function()
					if removeTab(entry) then
						BulbGui:Notify({Title = "Tab Deleted", Content = "Tab '" .. entry.Name .. "' deleted", Duration = 2})
					end
				end
			})
			return true
		end
		return removeTab(entry)
	end

	function obj:GetTab(target)
		local entry = resolveTab(target)
		return entry and entry.Proxy or nil
	end

	function obj:GetTabs()
		local out = {}
		for _, e in ipairs(self.Tabs or {}) do table.insert(out, e.Proxy or e) end
		return out
	end

	function obj:SelectTab(target)
		local entry = resolveTab(target)
		if not entry then return false end
		self:_selectTab(entry)
		return true
	end

	function obj:EndSection(config)
		local container = type(config) == "table" and config.Parent or nil
		if typeof(container) ~= "Instance" then
			container = self.TabContent
			if typeof(container) ~= "Instance" and BulbGui._lastTab then container = BulbGui._lastTab.TabContent end
		end
		if container then currentBody[container] = nil end
	end

end

local function finalizeAPI(BulbGui, Impl)
	local KINDS = {
		CreateTab = "tab",
		CreateSection = "section",
		CreateButton = "button",
		CreateToggle = "toggle",
		CreateSlider = "slider",
		CreateDropdown = "dropdown",
		CreateInput = "input",
		CreateKeybind = "keybind",
		CreateParagraph = "paragraph",
		CreateLabel = "paragraph",
		CreateText = "paragraph",
	}
	local IMPL_OF = {
		CreateLabel = "CreateParagraph",
		CreateText = "CreateParagraph",
	}
	for name, kind in pairs(KINDS) do
		BulbGui[name] = method(name, Impl[IMPL_OF[name] or name], kind)
	end
	local SETTINGS = {
		Section = "CreateSection",
		Toggle = "CreateToggle",
		Slider = "CreateSlider",
		Dropdown = "CreateDropdown",
		Button = "CreateButton",
		Paragraph = "CreateParagraph",
		Input = "CreateInput",
		Keybind = "CreateKeybind",
	}
	for suffix, base in pairs(SETTINGS) do
		local full = "CreateSettings" .. suffix
		BulbGui[full] = method(full, function(self, cfg)
			cfg.Parent = BulbGui.SettingsContent
			return Impl[base](self, cfg)
		end, KINDS[base])
	end
	BulbGui.Init = method("Init", BulbGui.Init, nil)
	BulbGui.Notify = method("Notify", BulbGui.Notify, "notify", {nil})
	BulbGui.ConfirmationAction = method("ConfirmationAction", BulbGui.ConfirmationAction, "confirm", {nil})
	BulbGui.DeleteTab = method("DeleteTab", BulbGui.DeleteTab, nil, {false})
	BulbGui.GetTab = method("GetTab", BulbGui.GetTab, nil, {nil})
	BulbGui.GetTabs = method("GetTabs", BulbGui.GetTabs, nil, {{}})
	BulbGui.SelectTab = method("SelectTab", BulbGui.SelectTab, nil, {false})
	BulbGui.EndSection = method("EndSection", BulbGui.EndSection, nil, {nil})
	BulbGui.SetTheme = method("SetTheme", BulbGui.SetTheme, nil, {nil})
	BulbGui.SetLanguage = method("SetLanguage", BulbGui.SetLanguage, nil, {false})
	BulbGui.GetLanguage = method("GetLanguage", BulbGui.GetLanguage, nil, {DEFAULT_LANG})
	BulbGui.Show = method("Show", BulbGui.Show, nil, {nil})
	BulbGui.Hide = method("Hide", BulbGui.Hide, nil, {nil})
	BulbGui.ToggleUI = method("ToggleUI", BulbGui.ToggleUI, nil, {nil})
	BulbGui.IsVisible = method("IsVisible", BulbGui.IsVisible, nil, {false})
	BulbGui.GetStats = method("GetStats", BulbGui.GetStats, nil, {0})
	BulbGui.Destroy = method("Destroy", BulbGui.Destroy, nil, {nil})
	BulbGui.GetFlag = method("GetFlag", BulbGui.GetFlag, nil, {nil})
	BulbGui.SetFlag = method("SetFlag", BulbGui.SetFlag, nil, {false})
	BulbGui.GetVersion = method("GetVersion", BulbGui.GetVersion, nil, {GUI_VERSION})
	BulbGui.GetGuiVersion = method("GetGuiVersion", BulbGui.GetGuiVersion, nil, {GUI_VERSION})
	BulbGui.GetActiveVersion = method("GetActiveVersion", BulbGui.GetActiveVersion, nil, {GUI_VERSION})
	BulbGui.GetScriptVersion = method("GetScriptVersion", BulbGui.GetScriptVersion, nil, {TVersion})
	local methodLower = {}
	for k, v in pairs(BulbGui) do
		if type(k) == "string" and type(v) == "function" then
			methodLower[string.lower(k)] = v
		end
	end
	setmetatable(BulbGui, {
		__index = function(_, k)
			if type(k) ~= "string" then return nil end
			local m = methodLower[string.lower(k)]
			if m then return m end
			local l = string.lower(k)
			if string.sub(l, 1, 6) == "create" or string.sub(l, 1, 3) == "add" then
				return function() return Null, Null, Null, Null end
			end
			return nil
		end
	})
end

local Styles = {}

Styles.bulb = function()
	local STYLE_NAME = "bulb"
	local BulbGui = {}
	BulbGui.__bulb = true
	BulbGui.__style = STYLE_NAME

	local THEMES = {
		{Name = "Obsidian Cyber", bg950 = "#050810", bg900 = "#0A0F1C", bg850 = "#0F1629", bg800 = "#141D35", border = "#1E293B", acc = "#06B6D4", acc2 = "#6366F1"},
		{Name = "Emerald Matrix", bg950 = "#040A08", bg900 = "#08120F", bg850 = "#0D1B17", bg800 = "#12251F", border = "#1B362D", acc = "#10B981", acc2 = "#14B8A6"},
		{Name = "Midnight Crimson", bg950 = "#0B0507", bg900 = "#14090D", bg850 = "#1D0E14", bg800 = "#27131B", border = "#3B1D29", acc = "#F43F5E", acc2 = "#F59E0B"},
		{Name = "Royal Violet", bg950 = "#08060F", bg900 = "#0F0B1C", bg850 = "#161129", bg800 = "#1E1736", border = "#2E2450", acc = "#A855F7", acc2 = "#EC4899"},
		{Name = "Sunset Amber", bg950 = "#0A0705", bg900 = "#130D08", bg850 = "#1C130C", bg800 = "#261A11", border = "#3A2818", acc = "#F59E0B", acc2 = "#EF4444"},
		{Name = "Ocean Deep", bg950 = "#040A12", bg900 = "#08111D", bg850 = "#0C1828", bg800 = "#112035", border = "#1B3250", acc = "#3B82F6", acc2 = "#06B6D4"},
		{Name = "Rose Quartz", bg950 = "#0C0609", bg900 = "#160B11", bg850 = "#20101A", bg800 = "#2B1523", border = "#43213A", acc = "#EC4899", acc2 = "#A855F7"},
		{Name = "Arctic Frost", bg950 = "#060B10", bg900 = "#0B131B", bg850 = "#101C27", bg800 = "#162636", border = "#223A50", acc = "#7DD3FC", acc2 = "#A5B4FC"},
		{Name = "Toxic Lime", bg950 = "#060A04", bg900 = "#0C1308", bg850 = "#131D0D", bg800 = "#1A2812", border = "#2A3F1C", acc = "#84CC16", acc2 = "#FACC15"},
		{Name = "Neon Magenta", bg950 = "#0A040C", bg900 = "#130718", bg850 = "#1C0B24", bg800 = "#260F31", border = "#3D1A4E", acc = "#D946EF", acc2 = "#22D3EE"},
		{Name = "Graphite Mono", bg950 = "#060606", bg900 = "#0E0E0F", bg850 = "#151516", bg800 = "#1D1D1F", border = "#2C2C2F", acc = "#E4E4E7", acc2 = "#A1A1AA"},
		{Name = "Golden Noir", bg950 = "#090705", bg900 = "#120E08", bg850 = "#1B150C", bg800 = "#251D11", border = "#3A2E19", acc = "#EAB308", acc2 = "#F97316"},
		{Name = "Crimson Blood", bg950 = "#0A0404", bg900 = "#140808", bg850 = "#1E0C0C", bg800 = "#281111", border = "#401B1B", acc = "#DC2626", acc2 = "#F97316"},
		{Name = "Mint Breeze", bg950 = "#050A0A", bg900 = "#0A1313", bg850 = "#0F1C1C", bg800 = "#152626", border = "#213B3B", acc = "#5EEAD4", acc2 = "#86EFAC"},
		{Name = "Indigo Night", bg950 = "#05060F", bg900 = "#0A0C1C", bg850 = "#0F1229", bg800 = "#151937", border = "#232A56", acc = "#6366F1", acc2 = "#8B5CF6"},
		{Name = "Cherry Blossom", bg950 = "#0B0709", bg900 = "#150E12", bg850 = "#1F151B", bg800 = "#291C24", border = "#40293A", acc = "#F9A8D4", acc2 = "#FDA4AF"},
		{Name = "Copper Rust", bg950 = "#0A0605", bg900 = "#140D0A", bg850 = "#1D1410", bg800 = "#281C16", border = "#3F2C22", acc = "#FB923C", acc2 = "#D97706"},
		{Name = "Cyber Yellow", bg950 = "#0A0A04", bg900 = "#131308", bg850 = "#1C1C0D", bg800 = "#262612", border = "#3D3D1B", acc = "#FDE047", acc2 = "#22D3EE"},
		{Name = "Aurora Teal", bg950 = "#040B0D", bg900 = "#08141A", bg850 = "#0D1E26", bg800 = "#122831", border = "#1D3F4D", acc = "#2DD4BF", acc2 = "#818CF8"},
		{Name = "Slate Steel", bg950 = "#070A0E", bg900 = "#0D121A", bg850 = "#131A25", bg800 = "#1A2332", border = "#2A374B", acc = "#94A3B8", acc2 = "#38BDF8"},
	}

	local T0 = {
		text = Color3.fromHex("E2E8F0"),
		white = Color3.fromHex("F8FAFC"),
		dim = Color3.fromHex("94A3B8"),
		dim2 = Color3.fromHex("64748B"),
		ok = Color3.fromHex("34D399"),
		warn = Color3.fromHex("FBBF24"),
		red = Color3.fromHex("F43F5E"),
		redDark = Color3.fromHex("BE123C"),
	}
	resetT(T0)

	local function setPalette(def)
		for _, k in ipairs({"bg950", "bg900", "bg850", "bg800", "border", "acc", "acc2"}) do
			T[k] = Color3.fromHex(def[k])
		end
		T.soft = T.bg900:Lerp(T.acc, 0.14)
		T.accBorder = T.bg900:Lerp(T.acc, 0.4)
		T.accDark = T.acc:Lerp(Color3.new(0, 0, 0), 0.25)
		T.hover = T.bg850:Lerp(T.acc, 0.08)
	end

	local function findTheme(name)
		for _, def in ipairs(THEMES) do
			if def.Name == name then return def end
		end
		return THEMES[1]
	end

	setPalette(THEMES[1])

	local P = 12

	local SB_W, SB_RAIL = 118, 40

	local TOP_H = 52

	local NAV_Y = TOP_H + 8

	local SET_H = 44

	local F_B, F_M, F_R, F_C = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham, Enum.Font.Code

	local function makeRow(parent, height)
		local F = Instance.new("Frame")
		F.Size = UDim2.new(1, 0, 0, height)
		F.BorderSizePixel = 0
		bind(F, "BackgroundColor3", parent:GetAttribute("BulbCard") and "bg900" or "bg850")
		F.Parent = parent
		corner(F, 10)
		local S = stroke(F, "border", 1)
		F.MouseEnter:Connect(function() smoothTween(S, {Color = T.accBorder}, 0.15) end)
		F.MouseLeave:Connect(function() smoothTween(S, {Color = T.border}, 0.15) end)
		return F, S
	end

	local flowOf = setmetatable({}, {__mode = "k"})

	local function getFlow(parent)
		local f = flowOf[parent]
		if f and f.Frame.Parent == parent then return f end
		f = {items = {}, rows = {}, lastW = -1}
		local Frame = Instance.new("Frame")
		Frame.Name = "Flow"
		Frame.Size = UDim2.new(1, 0, 0, 0)
		Frame.AutomaticSize = Enum.AutomaticSize.Y
		Frame.BackgroundTransparency = 1
		Frame:SetAttribute("BulbCard", parent:GetAttribute("BulbCard"))
		Frame.Parent = parent
		local FL = Instance.new("UIListLayout")
		FL.Padding = UDim.new(0, 6)
		FL.SortOrder = Enum.SortOrder.LayoutOrder
		FL.Parent = Frame
		f.Frame = Frame

		function f.Relayout()
			local W = Frame.AbsoluteSize.X
			if W <= 0 then return end
			f.lastW = W
			local live = {}
			for _, it in ipairs(f.items) do
				if it.frame.Parent then table.insert(live, it) end
			end
			f.items = live
			local idx, rowIdx = 1, 0
			while idx <= #live do
				local n = 1
				for _, c in ipairs({3, 2}) do
					if idx + c - 1 <= #live then
						local cw = (W - (c - 1) * 6) / c
						local ok = true
						for k = idx, idx + c - 1 do
							if live[k].textW * 1.12 + 34 > cw then ok = false; break end
						end
						if ok then n = c; break end
					end
				end
				rowIdx += 1
				local row = f.rows[rowIdx]
				if not row then
					row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 0)
					row.AutomaticSize = Enum.AutomaticSize.Y
					row.BackgroundTransparency = 1
					local RL2 = Instance.new("UIListLayout")
					RL2.FillDirection = Enum.FillDirection.Horizontal
					RL2.Padding = UDim.new(0, 6)
					RL2.SortOrder = Enum.SortOrder.LayoutOrder
					RL2.Parent = row
					f.rows[rowIdx] = row
				end
				row.LayoutOrder = rowIdx
				row.Parent = Frame
				for k = 0, n - 1 do
					local it = live[idx + k]
					it.frame.LayoutOrder = k
					it.frame.Parent = row
					it.set(n)
				end
				idx += n
			end
			for i = #f.rows, rowIdx + 1, -1 do
				f.rows[i]:Destroy()
				table.remove(f.rows, i)
			end
		end
		function f.Add(frame, textW, set)
			table.insert(f.items, {frame = frame, textW = textW, set = set})
			f.lastW = -1
			task.defer(f.Relayout)
		end
		Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Frame.AbsoluteSize.X ~= f.lastW then f.Relayout() end
		end)
		flowOf[parent] = f
		return f
	end

	local function addDescription(frame, lbl, description)
		if not description or description == "" then return end
		frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, frame.Size.Y.Offset + 14)
		lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, 18)
		lbl.Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset, 0, 6)
		local Desc = label(frame, {
			Name = "Description",
			Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset - 2, 0, 13),
			Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset + 2, 0, 25),
			Text = description,
			Font = F_R,
			TextSize = 10,
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, "dim")
		trk(Desc, "Text", description)
		return Desc
	end

	local function fitRow(frame, lbl, desc, baseH, extra)
		extra = extra or 0
		lbl.TextWrapped = true
		if desc then desc.TextWrapped = true end
		local lastW, busy = -1, false
		local function upd()
			if busy then return end
			local stacked = frame:GetAttribute("Stacked") == true
			lbl.TextWrapped = not stacked
			if stacked then return end
			local w = lbl.AbsoluteSize.X
			if w <= 0 then return end
			busy = true
			local lh = wrapH(lbl.Text, lbl.TextSize, lbl.Font, w)
			local h
			if desc then
				local dw = math.max(desc.AbsoluteSize.X, w - 2)
				local dh = wrapH(desc.Text, desc.TextSize, desc.Font, dw)
				lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, lh)
				desc.Position = UDim2.new(desc.Position.X.Scale, desc.Position.X.Offset, 0, 6 + lh + 2)
				desc.Size = UDim2.new(desc.Size.X.Scale, desc.Size.X.Offset, 0, dh)
				h = math.max(baseH, 6 + lh + 2 + dh + (extra > 0 and extra or 8))
			elseif extra > 0 then
				lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, math.max(20, lh))
				h = math.max(baseH, 6 + lh + extra)
			else
				h = math.max(baseH, lh + 16)
			end
			if frame.Size.Y.Offset ~= h then
				frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, h)
			end
			busy = false
		end
		lbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			local w = lbl.AbsoluteSize.X
			if w ~= lastW then
				lastW = w
				upd()
			end
		end)
		lbl:GetPropertyChangedSignal("Text"):Connect(upd)
		frame:GetAttributeChangedSignal("Stacked"):Connect(function() task.defer(upd) end)
		task.defer(upd)
	end

	local cardByBody = setmetatable({}, {__mode = "k"})

	local pageByLoose = setmetatable({}, {__mode = "k"})

	local function reg(parent, frame, name)
		local card = cardByBody[parent]
		if card then
			card.AddItem(tostring(name))
			return
		end
		local page = pageByLoose[parent]
		if page then page.AddLoose(frame, tostring(name)) end
	end

	local function styleScroll(sf)
		sf.BackgroundTransparency = 1
		sf.BorderSizePixel = 0
		sf.ScrollBarThickness = 4
		sf.ScrollBarImageTransparency = 0.3
		bind(sf, "ScrollBarImageColor3", "acc")
		sf.CanvasSize = UDim2.new(0, 0, 0, 0)
		sf.AutomaticCanvasSize = Enum.AutomaticSize.Y

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 12)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = sf

		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 14)
		pad.PaddingRight = UDim.new(0, 14)
		pad.PaddingTop = UDim.new(0, 12)
		pad.PaddingBottom = UDim.new(0, 30)
		pad.Parent = sf
		return layout
	end

	local function buildPage(parent, title, desc)
		local page = {Cards = {}, LooseEntries = {}, Compact = false}

		local Scroll = Instance.new("ScrollingFrame")
		Scroll.Name = "Page_" .. title
		Scroll.Size = UDim2.new(1, 0, 1, 0)
		Scroll.Visible = false
		Scroll.Parent = parent
		styleScroll(Scroll)

		local Head = Instance.new("Frame")
		Head.Name = "PageHead"
		Head.Size = UDim2.new(1, 0, 0, 40)
		Head.BackgroundTransparency = 1
		Head.LayoutOrder = 1
		Head.Parent = Scroll

		local PageTitleLbl = label(Head, {
			Size = UDim2.new(1, 0, 0, 20), Text = title, Font = F_B, TextSize = 17,
			TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "white")
		trk(PageTitleLbl, "Text", title)
		local Sub = label(Head, {
			Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, 23), Text = desc or "",
			Font = F_R, TextSize = 11, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "dim")
		if desc and desc ~= "" then trk(Sub, "Text", desc) end

		local Loose = Instance.new("Frame")
		Loose.Name = "Loose"
		Loose.Size = UDim2.new(1, 0, 0, 0)
		Loose.AutomaticSize = Enum.AutomaticSize.Y
		Loose.BackgroundTransparency = 1
		Loose.LayoutOrder = 2
		Loose.Parent = Scroll
		local LL = Instance.new("UIListLayout")
		LL.Padding = UDim.new(0, 6)
		LL.SortOrder = Enum.SortOrder.LayoutOrder
		LL.Parent = Loose

		local Grid = Instance.new("Frame")
		Grid.Name = "Grid"
		Grid.Size = UDim2.new(1, 0, 0, 0)
		Grid.AutomaticSize = Enum.AutomaticSize.Y
		Grid.BackgroundTransparency = 1
		Grid.LayoutOrder = 3
		Grid.Parent = Scroll
		local GL = Instance.new("UIListLayout")
		GL.FillDirection = Enum.FillDirection.Horizontal
		GL.Padding = UDim.new(0, 8)
		GL.SortOrder = Enum.SortOrder.LayoutOrder
		GL.Parent = Grid

		local function makeCol(order)
			local C = Instance.new("Frame")
			C.Size = UDim2.new(0.5, -4, 0, 0)
			C.AutomaticSize = Enum.AutomaticSize.Y
			C.BackgroundTransparency = 1
			C.LayoutOrder = order
			C.Parent = Grid
			local L = Instance.new("UIListLayout")
			L.Padding = UDim.new(0, 8)
			L.SortOrder = Enum.SortOrder.LayoutOrder
			L.Parent = C
			return C
		end
		local ColL, ColR = makeCol(1), makeCol(2)

		pageByLoose[Loose] = page
		page.Scroll, page.Loose, page.LooseLayout, page.Sub = Scroll, Loose, LL, Sub
		page.Desc = desc

		function page.GetCount()
			return #page.Cards > 0 and #page.Cards or #page.LooseEntries
		end
		function page.UpdateCount()
			if page.OnCount then page.OnCount(page.GetCount()) end
			if not page.Desc or page.Desc == "" then
				local names = {}
				for _, c in ipairs(page.Cards) do table.insert(names, c.Name) end
				Sub.Text = table.concat(names, "  •  ")
			end
		end

		function page.Relayout()
			local visibleCount = 0
			for _, card in ipairs(page.Cards) do
				if card.Frame.Parent and card.Frame.Visible then visibleCount += 1 end
			end
			local single = page.Compact or visibleCount <= 1
			local cols = {ColL, ColR}
			local weights = {0, 0}
			for i, card in ipairs(page.Cards) do
				if card.Frame.Parent then
					local idx = 1
					if not single and card.Frame.Visible and weights[1] > weights[2] then idx = 2 end
					if card.Frame.Visible then weights[idx] += card.Weight() end
					card.Frame.Parent = cols[idx]
					card.Frame.LayoutOrder = i
				end
			end
			ColR.Visible = not single
			ColL.Size = single and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -4, 0, 0)
			ColR.Size = UDim2.new(0.5, -4, 0, 0)
		end
		local pending = false
		function page.Request()
			if pending then return end
			pending = true
			task.defer(function()
				pending = false
				pcall(page.Relayout)
			end)
		end
		function page.SetCompact(state)
			if page.Compact == state then return end
			page.Compact = state
			page.Relayout()
		end

		function page.AddLoose(frame, name)
			table.insert(page.LooseEntries, {frame = frame, key = string.lower(name)})
			page.UpdateCount()
		end
		function page.AddCard(card)
			table.insert(page.Cards, card)
			card.Frame.Parent = ColL
			page.UpdateCount()
			page.Request()
		end

		function page.Filter(q)
			local n = 0
			for _, e in ipairs(page.LooseEntries) do
				if e.frame.Parent then
					local show = q == "" or string.find(e.key, q, 1, true) ~= nil
					e.frame.Visible = show
					if show then n += 1 end
				end
			end
			for _, c in ipairs(page.Cards) do
				local show = q == "" or string.find(c.Key(), q, 1, true) ~= nil
				c.Frame.Visible = show
				if show then n += 1 end
			end
			page.Request()
			return n
		end

		return page
	end

	local function buildCard(page, o)
		local collapsed = o.Collapsed == true
		local items = {}
		local card = {Name = o.Text}
		local hasDesc = o.Description ~= nil and o.Description ~= ""

		local Root = Instance.new("Frame")
		Root.Name = "Section"
		Root.Size = UDim2.new(1, 0, 0, 0)
		Root.AutomaticSize = Enum.AutomaticSize.Y
		Root.BorderSizePixel = 0
		bind(Root, "BackgroundColor3", "bg850")
		corner(Root, 14)
		local RStroke = stroke(Root, "border", 1)

		local RL = Instance.new("UIListLayout")
		RL.SortOrder = Enum.SortOrder.LayoutOrder
		RL.HorizontalAlignment = Enum.HorizontalAlignment.Center
		RL.Parent = Root

		local Head = Instance.new("TextButton")
		Head.Name = "Head"
		Head.Size = UDim2.new(1, 0, 0, 52)
		Head.BackgroundTransparency = 1
		Head.Text = ""
		Head.AutoButtonColor = false
		Head.LayoutOrder = 1
		Head.Parent = Root

		local Tile = Instance.new("Frame")
		Tile.Size = UDim2.new(0, 32, 0, 32)
		Tile.Position = UDim2.new(0, 12, 0.5, 0)
		Tile.AnchorPoint = Vector2.new(0, 0.5)
		Tile.BorderSizePixel = 0
		bind(Tile, "BackgroundColor3", "soft")
		Tile.Parent = Head
		corner(Tile, 9)
		stroke(Tile, "accBorder", 1)
		if o.Icon then
			local Img = Instance.new("ImageLabel")
			Img.Size = UDim2.new(0, 16, 0, 16)
			Img.Position = UDim2.new(0.5, 0, 0.5, 0)
			Img.AnchorPoint = Vector2.new(0.5, 0.5)
			Img.BackgroundTransparency = 1
			Img.Image = "rbxassetid://" .. tostring(o.Icon)
			bind(Img, "ImageColor3", "acc")
			Img.Parent = Tile
		else
			label(Tile, {
				Size = UDim2.new(1, 0, 1, 0), Text = string.upper(string.sub(o.Text, 1, 1)),
				Font = F_B, TextSize = 14,
			}, "acc")
		end

		local TextBox = Instance.new("Frame")
		TextBox.Name = "Texts"
		TextBox.Size = UDim2.new(1, -120, 0, 0)
		TextBox.AutomaticSize = Enum.AutomaticSize.Y
		TextBox.Position = UDim2.new(0, 54, 0.5, 0)
		TextBox.AnchorPoint = Vector2.new(0, 0.5)
		TextBox.BackgroundTransparency = 1
		TextBox.Parent = Head
		local TL = Instance.new("UIListLayout")
		TL.Padding = UDim.new(0, 2)
		TL.SortOrder = Enum.SortOrder.LayoutOrder
		TL.Parent = TextBox

		local CardTitle = label(TextBox, {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = o.Text,
			Font = F_B, TextSize = 13, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true, LayoutOrder = 1,
		}, "white")
		trk(CardTitle, "Text", o.Text)

		local Sub
		if hasDesc then
			Sub = label(TextBox, {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = o.Description,
				Font = F_R, TextSize = 11, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true, LayoutOrder = 2,
			}, "dim")
			trk(Sub, "Text", o.Description)
		else
			Sub = label(TextBox, {
				Size = UDim2.new(1, 0, 0, 14), Text = "", Font = F_R, TextSize = 11, TextXAlignment = LEFT,
				TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2, Visible = false,
			}, "dim")
		end

		local function fitHead()
			local h = math.max(52, TextBox.AbsoluteSize.Y + 20)
			if Head.Size.Y.Offset ~= h then
				Head.Size = UDim2.new(1, 0, 0, h)
			end
		end
		TextBox:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitHead)
		task.defer(fitHead)

		local Badge = label(Head, {
			Size = UDim2.new(0, 26, 0, 18), Position = UDim2.new(1, -60, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
			Text = "0", Font = F_C, TextSize = 11, BackgroundTransparency = 0, Visible = false,
		}, "dim")
		bind(Badge, "BackgroundColor3", "bg950")
		corner(Badge, 9)

		local Arrow = label(Head, {
			Size = UDim2.new(0, 22, 1, 0), Position = UDim2.new(1, -30, 0, 0), Text = ">",
			Font = F_B, TextSize = 14, Rotation = collapsed and 0 or 90,
		}, "acc")

		local Div = Instance.new("Frame")
		Div.Size = UDim2.new(1, -24, 0, 1)
		Div.BorderSizePixel = 0
		Div.LayoutOrder = 2
		Div.Visible = not collapsed
		bind(Div, "BackgroundColor3", "border")
		Div.Parent = Root

		local Body = Instance.new("Frame")
		Body.Name = "Body"
		Body.Size = UDim2.new(1, 0, 0, 0)
		Body.AutomaticSize = Enum.AutomaticSize.Y
		Body.BackgroundTransparency = 1
		Body.LayoutOrder = 3
		Body.Visible = not collapsed
		Body:SetAttribute("BulbCard", true)
		Body.Parent = Root

		local BL = Instance.new("UIListLayout")
		BL.Padding = UDim.new(0, 6)
		BL.SortOrder = Enum.SortOrder.LayoutOrder
		BL.Parent = Body
		local BP = Instance.new("UIPadding")
		BP.PaddingLeft = UDim.new(0, 10)
		BP.PaddingRight = UDim.new(0, 10)
		BP.PaddingTop = UDim.new(0, 10)
		BP.PaddingBottom = UDim.new(0, 10)
		BP.Parent = Body

		local function setCollapsed(state)
			collapsed = state and true or false
			Body.Visible = not collapsed
			Div.Visible = not collapsed
			smoothTween(Arrow, {Rotation = collapsed and 0 or 90}, 0.2)
			page.Request()
		end
		Head.MouseButton1Click:Connect(function() setCollapsed(not collapsed) end)
		Head.MouseEnter:Connect(function() smoothTween(RStroke, {Color = T.accBorder}, 0.15) end)
		Head.MouseLeave:Connect(function() smoothTween(RStroke, {Color = T.border}, 0.15) end)

		function card.Weight() return collapsed and 2 or (#items + 2) end
		function card.Key()
			return string.lower(o.Text .. " " .. (o.Description or "") .. " " .. table.concat(items, " "))
		end
		function card.AddItem(n)
			table.insert(items, n)
			Badge.Text = tostring(#items)
			Badge.Visible = true
			if not hasDesc then
				Sub.Text = table.concat(items, "  •  ")
				Sub.Visible = true
			end
			page.Request()
		end
		function card.IsCollapsed() return collapsed end

		card.Frame = Root
		card.Body = Body
		card.SetCollapsed = setCollapsed
		cardByBody[Body] = card
		page.AddCard(card)

		return Root, card
	end

	function BulbGui:_initConfigSystem(config)
		self._savedFlags = {}
		self._configSaving = toBool(config.ConfigSaving, true)
		local folderName = tostring(config.FolderName or "TumblrConfigs")
		local fileName = tostring(config.FileName or "default.json")
		if self._configSaving and isfolder and makefolder then
			pcall(function()
				if not isfolder(folderName) then makefolder(folderName) end
			end)
		end
		local filePath = folderName .. "/" .. fileName

		function self:_saveConfig()
			if not BulbGui._configSaving or not writefile then return end
			local success, result = pcall(function()
				return writefile(filePath, HttpService:JSONEncode(BulbGui._savedFlags))
			end)
			if not success then
				warn("[HubGui] Failed to save config:", result)
			end
		end

		function self:_loadConfig()
			if not BulbGui._configSaving then return end
			if not (isfile and readfile) then return end
			local exists = false
			pcall(function() exists = isfile(filePath) end)
			if not exists then return end
			local success, result = pcall(function()
				return HttpService:JSONDecode(readfile(filePath))
			end)
			if success and type(result) == "table" then
				for key, value in pairs(result) do
					BulbGui._savedFlags[key] = value
				end
			else
				warn("[HubGui] Failed to load config:", result)
			end
		end

		self:_loadConfig()
	end

	function BulbGui:_calculateSize(config)
		local viewport = workspace.CurrentCamera.ViewportSize
		local desktop = viewport.Y > 1000 and viewport.X > 1000
		local winW, winH
		if typeof(config.Size) == "UDim2" then
			winW, winH = config.Size.X.Offset, config.Size.Y.Offset
		elseif desktop then
			winW, winH = 680, 520
		else
			winW, winH = math.min(viewport.X - 100, 680), math.min(viewport.Y - 60, 520)
		end
		local maxW, maxH = winW + P * 2, winH + P * 2
		local scale = toNum(config.InitialScale, 0.6)
		local initW, initH = math.floor(maxW * scale), math.floor(maxH * scale)
		self._maxSize = Vector2.new(maxW, maxH)
		self._initSize = Vector2.new(initW, initH)
		self._minSize = Vector2.new(math.min(250 + P * 2, initW), math.min(190 + P * 2, initH))
		return self._initSize
	end

	function BulbGui:_setBodyVisible(vis)
		local ui = self._ui
		if not ui then return end
		ui.NavList.Visible = vis
		ui.SettingsHolder.Visible = vis
		ui.SetLine.Visible = vis
		self.Pages.Visible = vis
	end

	function BulbGui:_updateLauncher()
		local ui = self._ui
		if not ui or not ui.Dot then return end
		smoothTween(ui.Dot, {BackgroundColor3 = self._open and T.ok or T.dim2}, 0.2)
		ui.Pill.Visible = (not self._open) and (self._showStats ~= false)
	end

	function BulbGui:_hideWindow()
		local S = self.Shadow
		if not S or not S.Visible or self._animating then return end
		self._animating = true
		self._open = false
		self:_saveWindowState()
		self:_updateLauncher()
		local c = self:_launcherCenter()
		TweenService:Create(S, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0, c.X, 0, c.Y),
			ImageTransparency = 1,
		}):Play()
		task.delay(0.37, function()
			S.Visible = false
			S.ImageTransparency = 0.45
			self._animating = false
		end)
	end

	function BulbGui:_showWindow()
		local S = self.Shadow
		if not S or S.Visible or self._animating then return end
		self._animating = true
		self._open = true
		self:_updateLauncher()
		if self._minimized then
			self._minimized = false
			self.ResizeHandle.Visible = self._resizable ~= false
			self:_setBodyVisible(true)
		end
		local targetW, targetH = self:_savedSizeOrDefault()
		local viewport = workspace.CurrentCamera.ViewportSize
		local cx = math.floor((viewport.X - targetW) / 2)
		local cy = math.floor((viewport.Y - targetH) / 2)
		local c = self:_launcherCenter()
		S.Visible = true
		S.ImageTransparency = 1
		S.Size = UDim2.new(0, 0, 0, 0)
		S.Position = UDim2.new(0, c.X, 0, c.Y)
		TweenService:Create(S, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, targetW, 0, targetH),
			Position = UDim2.new(0, cx, 0, cy),
			ImageTransparency = 0.45,
		}):Play()
		task.delay(0.42, function()
			self._animating = false
			self:_applyLayout()
		end)
	end

	function BulbGui:_setMinimized(state)
		local S = self.Shadow
		if not S or self._animating or self._minimized == state then return end
		self._minimized = state
		local w = S.AbsoluteSize.X
		if state then
			self._restoreH = S.AbsoluteSize.Y
			self.ResizeHandle.Visible = false
			self:_setBodyVisible(false)
			smoothTween(S, {Size = UDim2.new(0, w, 0, TOP_H + P * 2)}, 0.3)
		else
			smoothTween(S, {Size = UDim2.new(0, w, 0, self._restoreH or self._initSize.Y)}, 0.3)
			task.delay(0.3, function()
				if self._minimized then return end
				self.ResizeHandle.Visible = self._resizable ~= false
				self:_setBodyVisible(true)
			end)
		end
	end

	function BulbGui:_applyLayout()
		if self._animating or not self.Main then return end
		local w = self.Main.AbsoluteSize.X
		if w <= 0 then return end
		local rail = w < 360
		self._rail = rail
		local sbW = rail and SB_RAIL or SB_W
		local ww = w - sbW

		self.Sidebar.Size = UDim2.new(0, sbW, 1, 0)
		self.Workspace.Position = UDim2.new(0, sbW, 0, 0)
		self.Workspace.Size = UDim2.new(1, -sbW, 1, 0)

		local u = self._ui
		u.BrandText.Visible = not rail
		u.BrandIcon.Position = rail and UDim2.new(0.5, 0, 0, 13) or UDim2.new(0, 8, 0, 13)
		u.BrandIcon.AnchorPoint = rail and Vector2.new(0.5, 0) or Vector2.new(0, 0)
		self.NavList.Size = UDim2.new(1, -12, 1, -(NAV_Y + SET_H))

		for _, e in ipairs(self._entries) do e.SetRail(rail) end

		local showPill = ww >= 390
		local ctrlW = showPill and 190 or 68
		u.Perf.Visible = showPill
		u.Controls.Size = UDim2.new(0, ctrlW, 1, 0)
		u.SearchBar.Size = UDim2.new(1, -(ctrlW + 28), 0, 32)
		local hint = (ww >= 330) and not UIS.TouchEnabled
		u.Hint.Visible = hint
		u.SearchBox.Size = UDim2.new(1, hint and -84 or -38, 1, 0)

		local compact = ww < 480
		for _, e in ipairs(self._entries) do e.Page.SetCompact(compact) end
	end

	function BulbGui:_createShadow(ScreenGui, size)
		local Shadow = Instance.new("ImageLabel")
		Shadow.Name = "Shadow"
		Shadow.BackgroundTransparency = 1
		Shadow.Image = "rbxassetid://5554236805"
		Shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
		Shadow.ImageTransparency = 0.45
		Shadow.ScaleType = Enum.ScaleType.Slice
		Shadow.SliceCenter = Rect.new(23, 23, 277, 277)
		Shadow.Parent = ScreenGui
		local viewport = workspace.CurrentCamera.ViewportSize
		Shadow.Size = UDim2.new(0, size.X, 0, size.Y)
		Shadow.Position = UDim2.new(0, math.floor((viewport.X - size.X) / 2), 0, math.floor((viewport.Y - size.Y) / 2))
		return Shadow
	end

	function BulbGui:_createMainFrame(Shadow)
		local Main = Instance.new("Frame")
		Main.Name = "Main"
		Main.Size = UDim2.new(1, -P * 2, 1, -P * 2)
		Main.Position = UDim2.new(0.5, 0, 0.5, 0)
		Main.AnchorPoint = Vector2.new(0.5, 0.5)
		Main.BorderSizePixel = 0
		Main.Active = true
		Main.ClipsDescendants = true
		bind(Main, "BackgroundColor3", "bg900")
		Main.Parent = Shadow
		corner(Main, 14)
		stroke(Main, "border", 1)
		return Main
	end

	function BulbGui:_createToggleButton(ScreenGui)
		local Btn = Instance.new("TextButton")
		Btn.Name = "ToggleBtn"
		Btn.Size = UDim2.new(0, 48, 0, 48)
		Btn.Position = UDim2.new(0, 16, 0, 64)
		Btn.Text = ""
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		Btn.ZIndex = 50
		bind(Btn, "BackgroundColor3", "bg900")
		Btn.Parent = ScreenGui
		corner(Btn, 24)
		stroke(Btn, "acc", 2)

		local Grad = Instance.new("UIGradient")
		Grad.Rotation = 45
		bind(Grad, "Color", function() return ColorSequence.new(T.bg850, T.soft) end)
		Grad.Parent = Btn

		local Scale = Instance.new("UIScale")
		Scale.Parent = Btn

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 22, 0, 22)
		Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
		Icon.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://10723434711"
		Icon.ZIndex = 51
		bind(Icon, "ImageColor3", "acc")
		Icon.Parent = Btn

		local Dot = Instance.new("Frame")
		Dot.Size = UDim2.new(0, 11, 0, 11)
		Dot.Position = UDim2.new(1, -1, 0, 1)
		Dot.AnchorPoint = Vector2.new(1, 0)
		Dot.BorderSizePixel = 0
		Dot.BackgroundColor3 = T.ok
		Dot.ZIndex = 52
		Dot.Parent = Btn
		corner(Dot, 6)
		stroke(Dot, "bg900", 2)

		local Pill = Instance.new("Frame")
		Pill.Size = UDim2.new(0, 96, 0, 18)
		Pill.Position = UDim2.new(0.5, 0, 1, 8)
		Pill.AnchorPoint = Vector2.new(0.5, 0)
		Pill.BorderSizePixel = 0
		Pill.Visible = false
		Pill.ZIndex = 51
		bind(Pill, "BackgroundColor3", "bg900")
		Pill.Parent = Btn
		corner(Pill, 9)
		stroke(Pill, "border", 1)
		local PillText = label(Pill, {
			Size = UDim2.new(1, 0, 1, 0), Text = "", Font = F_C, TextSize = 9, RichText = true, ZIndex = 52,
		}, "text")

		local ui = self._ui
		ui.Dot, ui.Pill, ui.PillText = Dot, Pill, PillText

		local hovering = false
		Btn.MouseButton1Click:Connect(function()
			if self._toggleMoved then
				self._toggleMoved = false
				return
			end
			self:_toggleWindow()
		end)
		Btn.MouseEnter:Connect(function()
			hovering = true
			smoothTween(Scale, {Scale = 1.1}, 0.15)
			smoothTween(Icon, {Rotation = 15}, 0.2)
			smoothTween(Grad, {Rotation = 225}, 0.4)
		end)
		Btn.MouseLeave:Connect(function()
			hovering = false
			smoothTween(Scale, {Scale = 1}, 0.15)
			smoothTween(Icon, {Rotation = 0}, 0.2)
			smoothTween(Grad, {Rotation = 45}, 0.4)
		end)
		Btn.MouseButton1Down:Connect(function() smoothTween(Scale, {Scale = 0.9}, 0.08) end)
		Btn.MouseButton1Up:Connect(function() smoothTween(Scale, {Scale = hovering and 1.1 or 1}, 0.12) end)

		local dragging = false
		local dragInput, dragStart, startPos
		Btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				self._toggleMoved = false
				dragStart = input.Position
				startPos = Btn.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		Btn.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		self:_conn(UIS.InputChanged, function(input)
			if input == dragInput and dragging then
				local delta = input.Position - dragStart
				if delta.Magnitude > 6 then self._toggleMoved = true end
				if self._toggleMoved then
					local vp = workspace.CurrentCamera.ViewportSize
					local nx = math.clamp(startPos.X.Offset + delta.X, 0, math.max(0, vp.X - 48))
					local ny = math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(0, vp.Y - 48))
					Btn.Position = UDim2.new(0, nx, 0, ny)
				end
			end
		end)
		return Btn
	end

	function BulbGui:_createNotifHolder(ScreenGui, position)
		local pos = string.lower(tostring(position or "topright"))
		local bottom = string.find(pos, "bottom", 1, true) ~= nil
		local left = string.find(pos, "left", 1, true) ~= nil

		local Holder = Instance.new("Frame")
		Holder.Name = "NotifHolder"
		Holder.Size = UDim2.new(0, 260, 1, -24)
		Holder.Position = UDim2.new(left and 0 or 1, left and 12 or -12, bottom and 1 or 0, bottom and -12 or 12)
		Holder.AnchorPoint = Vector2.new(left and 0 or 1, bottom and 1 or 0)
		Holder.BackgroundTransparency = 1
		Holder.BorderSizePixel = 0
		Holder.ZIndex = 200
		Holder.Parent = ScreenGui

		local Layout = Instance.new("UIListLayout")
		Layout.Padding = UDim.new(0, 8)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.HorizontalAlignment = left and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right
		Layout.VerticalAlignment = bottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
		Layout.Parent = Holder
		return Holder
	end

	function BulbGui:_createResizeHandle(Shadow)
		local Handle = Instance.new("TextButton")
		Handle.Name = "ResizeHandle"
		Handle.Size = UDim2.new(0, 22, 0, 22)
		Handle.Position = UDim2.new(1, -P - 4, 1, -P - 4)
		Handle.AnchorPoint = Vector2.new(1, 1)
		Handle.BackgroundTransparency = 0.3
		Handle.BorderSizePixel = 0
		Handle.Text = ""
		Handle.AutoButtonColor = false
		Handle.ZIndex = 10
		bind(Handle, "BackgroundColor3", "acc")
		Handle.Parent = Shadow
		corner(Handle, 6)

		local function bar(w, x, y)
			local B = Instance.new("Frame")
			B.Size = UDim2.new(0, w, 0, 2)
			B.Position = UDim2.new(0, x, 0, y)
			B.BorderSizePixel = 0
			B.Rotation = -45
			B.ZIndex = 11
			bind(B, "BackgroundColor3", "bg950")
			B.Parent = Handle
		end
		bar(12, 5, 10)
		bar(7, 10, 14)

		Handle.MouseEnter:Connect(function()
			smoothTween(Handle, {BackgroundTransparency = 0}, 0.15)
			UIS.MouseIcon = "rbxasset://SystemCursors/SizeNWSE"
		end)
		Handle.MouseLeave:Connect(function()
			smoothTween(Handle, {BackgroundTransparency = 0.3}, 0.15)
			UIS.MouseIcon = ""
		end)

		local resizing = false
		local startPos, startSize
		Handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				resizing = true
				startPos = input.Position
				startSize = Shadow.AbsoluteSize
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						resizing = false
						UIS.MouseIcon = ""
						if self._saveConfig then pcall(function() self:_saveConfig() end) end
					end
				end)
			end
		end)
		self:_conn(UIS.InputChanged, function(input)
			if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - startPos
				local minW, minH, maxW, maxH = self:_limits()
				local newWidth = math.clamp(startSize.X + delta.X, minW, maxW)
				local newHeight = math.clamp(startSize.Y + delta.Y, minH, maxH)
				Shadow.Size = UDim2.new(0, newWidth, 0, newHeight)
				if self._savedFlags then
					self._savedFlags["_WindowWidth"] = newWidth
					self._savedFlags["_WindowHeight"] = newHeight
				end
			end
		end)
		return Handle
	end

	function BulbGui:_registerNav(name, icon, page, order, holder, autoClick)
		local active = false
		local Btn = Instance.new("TextButton")
		Btn.Name = "Nav_" .. name
		Btn.Size = UDim2.new(1, 0, 0, 28)
		Btn.Text = ""
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		Btn.LayoutOrder = order
		bind(Btn, "BackgroundColor3", function() return active and T.soft or T.bg850 end)
		Btn.BackgroundTransparency = 1
		Btn.Parent = holder or self.NavList
		corner(Btn, 8)
		local S = stroke(Btn, function() return active and T.accBorder or T.border end, 1, 1)

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 14, 0, 14)
		Icon.Position = UDim2.new(0, 9, 0.5, 0)
		Icon.AnchorPoint = Vector2.new(0, 0.5)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://" .. tostring(icon or 4483362458)
		bind(Icon, "ImageColor3", function() return active and T.acc or T.dim end)
		Icon.Parent = Btn

		local Label = label(Btn, {
			Size = UDim2.new(1, -52, 1, 0), Position = UDim2.new(0, 28, 0, 0), Text = name,
			Font = F_M, TextSize = 11, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, function() return active and T.acc or T.dim end)
		trk(Label, "Text", name)

		local Badge = label(Btn, {
			Size = UDim2.new(0, 20, 0, 14), Position = UDim2.new(1, -5, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
			Text = "", Font = F_C, TextSize = 9, BackgroundTransparency = 0, Visible = false,
		}, "dim")
		bind(Badge, "BackgroundColor3", "bg950")
		corner(Badge, 7)

		local entry = {Name = name, Page = page, Btn = Btn, Label = Label, Icon = Icon, Badge = Badge, Frame = page.Scroll}

		function entry.SetActive(on)
			active = on
			smoothTween(Btn, {BackgroundTransparency = on and 0 or 1, BackgroundColor3 = on and T.soft or T.bg850}, 0.2)
			smoothTween(S, {Transparency = on and 0 or 1, Color = on and T.accBorder or T.border}, 0.2)
			smoothTween(Icon, {ImageColor3 = on and T.acc or T.dim}, 0.2)
			smoothTween(Label, {TextColor3 = on and T.acc or T.dim}, 0.2)
			Label.Font = on and F_B or F_M
		end
		function entry.SetRail(rail)
			Label.Visible = not rail
			Badge.Visible = (not rail) and page.GetCount() > 0
			Icon.Position = rail and UDim2.new(0.5, 0, 0.5, 0) or UDim2.new(0, 9, 0.5, 0)
			Icon.AnchorPoint = rail and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5)
		end

		page.OnCount = function(n)
			Badge.Text = tostring(n)
			Badge.Visible = n > 0 and not self._rail
		end
		page.UpdateCount()

		Btn.MouseEnter:Connect(function()
			if not active then smoothTween(Btn, {BackgroundTransparency = 0.5}, 0.12) end
		end)
		Btn.MouseLeave:Connect(function()
			if not active then smoothTween(Btn, {BackgroundTransparency = 1}, 0.12) end
		end)

		if autoClick then
			Btn.MouseButton1Click:Connect(function() self:_selectTab(entry) end)
		end

		table.insert(self._entries, entry)
		return entry
	end

	function BulbGui:_selectTab(entry)
		if not entry or not self._entries then return end
		local changed = self._activeTab ~= entry
		self._activeTab = entry
		for _, e in ipairs(self._entries) do
			local on = e == entry
			e.SetActive(on)
			if on then
				e.Page.Scroll.Visible = true
				if changed then
					e.Page.Scroll.Position = UDim2.new(0, 0, 0, 10)
					smoothTween(e.Page.Scroll, {Position = UDim2.new(0, 0, 0, 0)}, 0.25)
				end
				e.Page.Filter(self._query or "")
			else
				e.Page.Scroll.Visible = false
			end
		end
	end

	function BulbGui:_search(q)
		q = string.lower(q or "")
		self._query = q
		local counts = {}
		for _, e in ipairs(self._entries) do
			counts[e] = e.Page.Filter(q)
		end
		if q ~= "" and self._activeTab and counts[self._activeTab] == 0 then
			for _, e in ipairs(self._entries) do
				if counts[e] > 0 then
					self:_selectTab(e)
					break
				end
			end
		end
	end

	function BulbGui:Init(config)
		if type(config) == "string" then
			config = {Name = config}
		elseif type(config) ~= "table" then
			config = {}
		end
		if CoreGui:FindFirstChild("HubGui") then
			CoreGui.HubGui:Destroy()
		end
		if self._conns then
			for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
		end
		self._conns = {}
		table.clear(bindings)
		self:_initConfigSystem(config)

		local savedLang = normalizeLang(config.Language or self._savedFlags["_Language"])
		self._savedFlags["_Language"] = savedLang
		currentLang = savedLang
		self._lang = savedLang
		translatables = {}
		table.clear(transQueue)
		transWorking = false
		transBackoff = 0
		transEmail = config.TranslateEmail and tostring(config.TranslateEmail) or nil
		transSource = "Autodetect"
		if type(config.SourceLanguage) == "string" and config.SourceLanguage ~= "" then
			local sl = normalizeLang(config.SourceLanguage)
			if LANG_CODES[sl] and LANG_CODES[sl] ~= "" then
				transSource = LANG_CODES[sl]
			elseif string.lower(config.SourceLanguage) ~= "autodetect" and #config.SourceLanguage <= 5 then
				transSource = string.lower(config.SourceLanguage)
			end
		end
		local savedCache = self._savedFlags["_TransCache"]
		transCache = type(savedCache) == "table" and savedCache or {}
		transDirty = false

		local reqVer = toNum(config.Version, nil)
		local ver = GUI_VERSION
		if reqVer ~= nil and reqVer == reqVer then
			ver = math.max(0, math.floor(reqVer))
			if ver > GUI_VERSION then
				warn("[HubGui] Version " .. ver .. " exceeds GUI version " .. GUI_VERSION .. ", using " .. GUI_VERSION .. " instead.")
				ver = GUI_VERSION
			end
		end
		self._version = ver
		self._gate = false

		local themeDef = findTheme(config.Theme or self._savedFlags["_Theme"])
		setPalette(themeDef)
		self._themeName = themeDef.Name

		self._holdDelete = toBool(config.HoldToDelete, true)
		self._holdTime = math.max(0.2, toNum(config.HoldDeleteTime, 0.8))
		self._resizable = toBool(config.Resizable, true)
		self._searchEnabled = toBool(config.Search, true)
		self._defaultTab = config.DefaultTab

		self._entries, self._activeTab, self._query = {}, nil, ""
		self._minimized, self._animating, self._rail = false, false, nil
		self._open = true
		self._lastTab = nil
		self._showStats = config.ShowStats ~= false
		self._fps, self._ping = 0, 0
		self.Tabs = {}
		self.ActiveNotifs = {}

		local name = tostring(config.Name or "BulbGui")
		self:_showLoadNotification(config, name)
		local size = self:_calculateSize(config)
		local ScreenGui = self:_createScreenGui()
		local Shadow = self:_createShadow(ScreenGui, size)

		do
			local viewport = workspace.CurrentCamera.ViewportSize
			local w, h = self:_savedSizeOrDefault()
			Shadow.Size = UDim2.new(0, w, 0, h)
			Shadow.Position = UDim2.new(0, math.floor((viewport.X - w) / 2), 0, math.floor((viewport.Y - h) / 2))
		end

		local Main = self:_createMainFrame(Shadow)
		local ui = {}
		self._ui = ui

		local Glow = Instance.new("Frame")
		Glow.Size = UDim2.new(1, -40, 0, 1)
		Glow.Position = UDim2.new(0, 20, 0, 0)
		Glow.BackgroundTransparency = 0.5
		Glow.BorderSizePixel = 0
		Glow.ZIndex = 5
		bind(Glow, "BackgroundColor3", "acc")
		Glow.Parent = Main

		local Sidebar = Instance.new("Frame")
		Sidebar.Name = "Sidebar"
		Sidebar.Size = UDim2.new(0, SB_W, 1, 0)
		Sidebar.BorderSizePixel = 0
		bind(Sidebar, "BackgroundColor3", "bg950")
		Sidebar.Parent = Main

		local SideLine = Instance.new("Frame")
		SideLine.Size = UDim2.new(0, 1, 1, 0)
		SideLine.Position = UDim2.new(1, -1, 0, 0)
		SideLine.BorderSizePixel = 0
		bind(SideLine, "BackgroundColor3", "border")
		SideLine.Parent = Sidebar

		local Brand = Instance.new("Frame")
		Brand.Name = "Brand"
		Brand.Size = UDim2.new(1, 0, 0, TOP_H)
		Brand.BackgroundTransparency = 1
		Brand.Parent = Sidebar

		local BrandLine = Instance.new("Frame")
		BrandLine.Size = UDim2.new(1, -16, 0, 1)
		BrandLine.Position = UDim2.new(0, 8, 1, -1)
		BrandLine.BorderSizePixel = 0
		bind(BrandLine, "BackgroundColor3", "border")
		BrandLine.Parent = Brand

		local BrandIcon = Instance.new("Frame")
		BrandIcon.Size = UDim2.new(0, 26, 0, 26)
		BrandIcon.Position = UDim2.new(0, 8, 0, 13)
		BrandIcon.BorderSizePixel = 0
		bind(BrandIcon, "BackgroundColor3", "soft")
		BrandIcon.Parent = Brand
		corner(BrandIcon, 8)
		stroke(BrandIcon, "accBorder", 1)
		local BIcon = Instance.new("ImageLabel")
		BIcon.Size = UDim2.new(0, 14, 0, 14)
		BIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
		BIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		BIcon.BackgroundTransparency = 1
		BIcon.Image = "rbxassetid://" .. tostring(config.Icon or "10723434711")
		bind(BIcon, "ImageColor3", "acc")
		BIcon.Parent = BrandIcon

		local BrandText = Instance.new("Frame")
		BrandText.Size = UDim2.new(1, -40, 1, 0)
		BrandText.Position = UDim2.new(0, 40, 0, 0)
		BrandText.BackgroundTransparency = 1
		BrandText.Parent = Brand
		label(BrandText, {
			Size = UDim2.new(1, -4, 0, 16), Position = UDim2.new(0, 0, 0, 11), Text = name,
			Font = F_B, TextSize = 12, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "white")
		local badgeText = tostring(config.Badge or ("v" .. TVersion))
		if config.Subtitle then badgeText = badgeText .. " · " .. tostring(config.Subtitle) end
		label(BrandText, {
			Size = UDim2.new(1, -4, 0, 12), Position = UDim2.new(0, 0, 0, 28), Text = badgeText,
			Font = F_C, TextSize = 9, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "acc")

		local NavList = Instance.new("ScrollingFrame")
		NavList.Name = "NavList"
		NavList.Size = UDim2.new(1, -12, 1, -(NAV_Y + SET_H))
		NavList.Position = UDim2.new(0, 6, 0, NAV_Y)
		NavList.BackgroundTransparency = 1
		NavList.BorderSizePixel = 0
		NavList.ScrollBarThickness = 0
		NavList.CanvasSize = UDim2.new(0, 0, 0, 0)
		NavList.AutomaticCanvasSize = Enum.AutomaticSize.Y
		NavList.Parent = Sidebar
		local NL = Instance.new("UIListLayout")
		NL.Padding = UDim.new(0, 3)
		NL.SortOrder = Enum.SortOrder.LayoutOrder
		NL.Parent = NavList

		local toggleKey = config.ToggleKey
		if typeof(toggleKey) ~= "EnumItem" then toggleKey = Enum.KeyCode.RightShift end
		local SetLine = Instance.new("Frame")
		SetLine.Size = UDim2.new(1, -16, 0, 1)
		SetLine.Position = UDim2.new(0, 8, 1, -(SET_H - 2))
		SetLine.BorderSizePixel = 0
		bind(SetLine, "BackgroundColor3", "border")
		SetLine.Parent = Sidebar
		local SettingsHolder = Instance.new("Frame")
		SettingsHolder.Name = "SettingsHolder"
		SettingsHolder.Size = UDim2.new(1, -12, 0, 28)
		SettingsHolder.Position = UDim2.new(0, 6, 1, -36)
		SettingsHolder.BackgroundTransparency = 1
		SettingsHolder.Parent = Sidebar

		local Workspace = Instance.new("Frame")
		Workspace.Name = "Workspace"
		Workspace.Size = UDim2.new(1, -SB_W, 1, 0)
		Workspace.Position = UDim2.new(0, SB_W, 0, 0)
		Workspace.BackgroundTransparency = 1
		Workspace.Parent = Main

		local TopBar = Instance.new("Frame")
		TopBar.Name = "TopBar"
		TopBar.Size = UDim2.new(1, 0, 0, TOP_H)
		TopBar.BackgroundTransparency = 1
		TopBar.Parent = Workspace
		local TopLine = Instance.new("Frame")
		TopLine.Size = UDim2.new(1, 0, 0, 1)
		TopLine.Position = UDim2.new(0, 0, 1, -1)
		TopLine.BorderSizePixel = 0
		bind(TopLine, "BackgroundColor3", "border")
		TopLine.Parent = TopBar

		local SearchBar = Instance.new("Frame")
		SearchBar.Size = UDim2.new(1, -218, 0, 32)
		SearchBar.Position = UDim2.new(0, 14, 0.5, 0)
		SearchBar.AnchorPoint = Vector2.new(0, 0.5)
		SearchBar.BorderSizePixel = 0
		SearchBar.Visible = self._searchEnabled
		bind(SearchBar, "BackgroundColor3", "bg950")
		SearchBar.Parent = TopBar
		corner(SearchBar, 10)
		local SStroke = stroke(SearchBar, "border", 1)

		local Ring = Instance.new("Frame")
		Ring.Size = UDim2.new(0, 10, 0, 10)
		Ring.Position = UDim2.new(0, 11, 0.5, -6)
		Ring.BackgroundTransparency = 1
		Ring.Parent = SearchBar
		corner(Ring, 5)
		stroke(Ring, "acc", 1.5)
		local SHandle = Instance.new("Frame")
		SHandle.Size = UDim2.new(0, 5, 0, 2)
		SHandle.Position = UDim2.new(0, 19, 0.5, 5)
		SHandle.Rotation = 45
		SHandle.BorderSizePixel = 0
		bind(SHandle, "BackgroundColor3", "acc")
		SHandle.Parent = SearchBar

		local SearchBox = Instance.new("TextBox")
		SearchBox.Size = UDim2.new(1, -84, 1, 0)
		SearchBox.Position = UDim2.new(0, 32, 0, 0)
		SearchBox.BackgroundTransparency = 1
		SearchBox.Text = ""
		SearchBox.PlaceholderText = "Search modules, toggles..."
		SearchBox.ClearTextOnFocus = false
		SearchBox.Font = F_R
		SearchBox.TextSize = 12
		SearchBox.TextXAlignment = LEFT
		bind(SearchBox, "TextColor3", "text")
		bind(SearchBox, "PlaceholderColor3", "dim2")
		SearchBox.Parent = SearchBar
		SearchBox.Focused:Connect(function() smoothTween(SStroke, {Color = T.acc}, 0.15) end)
		SearchBox.FocusLost:Connect(function() smoothTween(SStroke, {Color = T.border}, 0.15) end)
		SearchBox:GetPropertyChangedSignal("Text"):Connect(function() self:_search(SearchBox.Text) end)

		local Hint = label(SearchBar, {
			Size = UDim2.new(0, 46, 0, 18), Position = UDim2.new(1, -8, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
			Text = "Ctrl+K", Font = F_C, TextSize = 10, BackgroundTransparency = 0,
		}, "dim")
		bind(Hint, "BackgroundColor3", "bg850")
		corner(Hint, 5)

		local Controls = Instance.new("Frame")
		Controls.Size = UDim2.new(0, 190, 1, 0)
		Controls.Position = UDim2.new(1, -12, 0, 0)
		Controls.AnchorPoint = Vector2.new(1, 0)
		Controls.BackgroundTransparency = 1
		Controls.Parent = TopBar
		local CL = Instance.new("UIListLayout")
		CL.FillDirection = Enum.FillDirection.Horizontal
		CL.HorizontalAlignment = Enum.HorizontalAlignment.Right
		CL.VerticalAlignment = Enum.VerticalAlignment.Center
		CL.Padding = UDim.new(0, 6)
		CL.SortOrder = Enum.SortOrder.LayoutOrder
		CL.Parent = Controls

		local Perf = Instance.new("Frame")
		Perf.Size = UDim2.new(0, 118, 0, 28)
		Perf.LayoutOrder = 1
		Perf.BorderSizePixel = 0
		bind(Perf, "BackgroundColor3", "bg950")
		Perf.Parent = Controls
		corner(Perf, 10)
		stroke(Perf, "border", 1)
		local Bars = {}
		local barH = {5, 8, 11, 14}
		for i = 1, 4 do
			local b = Instance.new("Frame")
			b.Size = UDim2.new(0, 3, 0, barH[i])
			b.AnchorPoint = Vector2.new(0, 1)
			b.Position = UDim2.new(0, 9 + (i - 1) * 5, 1, -7)
			b.BorderSizePixel = 0
			bind(b, "BackgroundColor3", "border")
			b.Parent = Perf
			corner(b, 1)
			Bars[i] = b
		end
		local PerfText = label(Perf, {
			Size = UDim2.new(1, -34, 1, 0), Position = UDim2.new(0, 32, 0, 0), Text = "", Font = F_C,
			TextSize = 10, RichText = true, TextXAlignment = LEFT,
		}, "text")

		local function ctrlBtn(text, order, hoverBg, hoverText, size)
			local B = Instance.new("TextButton")
			B.Size = UDim2.new(0, 28, 0, 28)
			B.Text = text
			B.Font = F_B
			B.TextSize = size or 13
			B.AutoButtonColor = false
			B.BorderSizePixel = 0
			B.LayoutOrder = order
			bind(B, "BackgroundColor3", "bg850")
			bind(B, "TextColor3", "dim")
			B.Parent = Controls
			corner(B, 10)
			stroke(B, "border", 1)
			B.MouseEnter:Connect(function() smoothTween(B, {BackgroundColor3 = hoverBg(), TextColor3 = hoverText()}, 0.15) end)
			B.MouseLeave:Connect(function() smoothTween(B, {BackgroundColor3 = T.bg850, TextColor3 = T.dim}, 0.15) end)
			return B
		end
		local MinBtn = ctrlBtn("-", 2, function() return T.soft end, function() return T.acc end, 16)
		local CloseBtn = ctrlBtn("X", 3, function() return T.bg850:Lerp(T.red, 0.25) end, function() return T.red end, 12)
		MinBtn.MouseButton1Click:Connect(function() self:_setMinimized(not self._minimized) end)
		CloseBtn.MouseButton1Click:Connect(function() self:_hideWindow() end)

		local Pages = Instance.new("Frame")
		Pages.Name = "Pages"
		Pages.Size = UDim2.new(1, 0, 1, -TOP_H)
		Pages.Position = UDim2.new(0, 0, 0, TOP_H)
		Pages.BackgroundTransparency = 1
		Pages.ClipsDescendants = true
		Pages.Parent = Workspace

		ui.BrandText, ui.BrandIcon = BrandText, BrandIcon
		ui.Perf, ui.Controls, ui.SearchBar, ui.SearchBox, ui.Hint = Perf, Controls, SearchBar, SearchBox, Hint
		ui.NavList, ui.SettingsHolder, ui.SetLine = NavList, SettingsHolder, SetLine

		local ToggleBtn = self:_createToggleButton(ScreenGui)
		ToggleBtn.Visible = toBool(config.ToggleButton, true)
		if typeof(config.ToggleButtonPosition) == "UDim2" then
			ToggleBtn.Position = config.ToggleButtonPosition
		end
		if toBool(config.Draggable, true) then
			self:_setupDraggableWindow({Brand, TopBar}, Shadow)
		end
		local ResizeHandle = self:_createResizeHandle(Shadow)
		ResizeHandle.Visible = self._resizable

		self.ScreenGui = ScreenGui
		self.Main = Main
		self.Shadow = Shadow
		self.Sidebar = Sidebar
		self.Workspace = Workspace
		self.Pages = Pages
		self.NavList = NavList
		self.Content = Pages
		self.TabScroll = NavList
		self.ToggleBtn = ToggleBtn
		self.ResizeHandle = ResizeHandle
		self.SearchBox = SearchBox
		self.NotifHolder = self:_createNotifHolder(ScreenGui, config.NotifyPosition)

		self:_conn(Main:GetPropertyChangedSignal("AbsoluteSize"), function() self:_applyLayout() end)

		local frames, acc = 0, 0
		self:_conn(RunService.RenderStepped, function(dt)
			frames += 1
			acc += dt
			if acc >= 0.5 then
				local fps = math.floor(frames / acc + 0.5)
				frames, acc = 0, 0
				local ping = 0
				pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
				self._fps, self._ping = fps, ping
				local fc = fps >= 50 and T.ok or (fps >= 30 and T.warn or T.red)
				local pc = ping <= 0 and T.dim2 or (ping < 100 and T.ok or (ping < 180 and T.warn or T.red))
				local n = 0
				if ping > 0 then
					n = ping < 60 and 4 or (ping < 110 and 3 or (ping < 180 and 2 or 1))
				end
				local msText = ping > 0 and (ping .. "ms") or "--"
				local rich = string.format(
					'<font color="#%s">%d fps</font>  <font color="#%s">%s</font>',
					fc:ToHex(), fps, pc:ToHex(), msText
				)
				if Shadow.Visible and Perf.Visible then
					PerfText.Text = rich
					for i, b in ipairs(Bars) do
						b.BackgroundColor3 = i <= n and pc or T.border
					end
				end
				if ui.PillText and ui.Pill.Visible then
					ui.PillText.Text = rich
				end
			end
		end)

		self:_conn(UIS.InputBegan, function(input, gpe)
			if self._searchEnabled and input.KeyCode == Enum.KeyCode.K and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
				if Shadow.Visible then
					task.defer(function()
						SearchBox:CaptureFocus()
						SearchBox.Text = self._query or ""
					end)
				end
			end
		end)

		local SettingsPage = buildPage(Pages, "Settings", "Manage theme, shortcuts and interface preferences.")
		self.SettingsContent = SettingsPage.Loose
		self.SettingsEntry = self:_registerNav("Settings", 10723407389, SettingsPage, 10000, SettingsHolder, true)

		local gameName = "Unknown"
		pcall(function()
			gameName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
		end)
		self:CreateSettingsParagraph({
			Title = "Information",
			Compact = true,
			NoTranslate = true,
			Content = {
				{Name = "HubGui Version", Value = tostring(TVersion), Type = "text"},
				{Name = "Style", Value = STYLE_NAME, Type = "text"},
				{Name = "GUI Version", Value = tostring(GUI_VERSION), Type = "text"},
				{Name = "Active Version", Value = tostring(self._version), Type = "text"},
				{Name = "Current User", Value = Players.LocalPlayer.Name, Type = "text"},
				{Name = "Game", Value = gameName, Type = "text"},
			},
		})

		self:CreateSettingsDropdown({
			Name = "Language",
			Description = "Select the interface language",
			Options = LANG_LIST,
			CurrentOption = currentLang,
			Flag = "_Language",
			Callback = function(opt)
				if type(opt) == "string" then BulbGui:SetLanguage(opt) end
			end
		})

		local themeNames = {}
		for _, def in ipairs(THEMES) do table.insert(themeNames, def.Name) end
		self:CreateSettingsDropdown({
			Name = "Theme",
			Description = "Switch the interface color skin",
			Options = themeNames,
			CurrentOption = self._themeName,
			Flag = "_Theme",
			Callback = function(opt)
				if type(opt) == "string" then BulbGui:SetTheme(opt) end
			end
		})
		self:CreateSettingsKeybind({
			Name = "UI Toggle Key",
			Description = "Show or hide the window",
			CurrentKeybind = toggleKey,
			Flag = "_ToggleKey",
			Callback = function() BulbGui:_toggleWindow() end
		})

		if toBool(config.StartHidden, false) then
			self._open = false
			Shadow.Visible = false
		end

		self:_updateLauncher()
		task.defer(function() self:_applyLayout() end)
		self._gate = true
		return self
	end

	function BulbGui:SetTheme(name)
		local def = findTheme(name)
		self._themeName = def.Name
		applyPalette(def, true)
		if self._savedFlags then
			self._savedFlags["_Theme"] = def.Name
			if self._saveConfig then pcall(function() self:_saveConfig() end) end
		end
	end

	function BulbGui:Destroy()
		if BulbGui._conns then
			for _, c in ipairs(BulbGui._conns) do pcall(function() c:Disconnect() end) end
		end
		BulbGui._conns = {}
		table.clear(bindings)
		clearQueue()
		translatables = {}
		if BulbGui.ScreenGui then pcall(function() BulbGui.ScreenGui:Destroy() end) end
		BulbGui.ScreenGui, BulbGui.Main, BulbGui.Shadow, BulbGui.NotifHolder = nil, nil, nil, nil
		BulbGui.Tabs, BulbGui._entries, BulbGui._lastTab, BulbGui.Pages = {}, {}, nil, nil
	end

	function BulbGui:Notify(config)
		config = config or {}
		if type(config) == "string" then config = {Content = config} end
		if config.Title and not config.Content then
			config.Content = config.Title
			config.Title = nil
		end
		local title = toStr(config.Title, "Notification")
		local content = toStr(config.Content, "This is a notification")
		local duration = toNum(config.Duration, 3)
		local image = toStr(config.Image, "10723434711")
		if not self.NotifHolder or not alive(self.NotifHolder) then return end

		local list = BulbGui.ActiveNotifs
		list.n = (list.n or 0) + 1
		local id = list.n
		table.insert(list, id)

		local Notif = Instance.new("Frame")
		Notif.Name = "Notif_" .. id
		Notif.Size = UDim2.new(1, 0, 0, 0)
		Notif.AutomaticSize = Enum.AutomaticSize.Y
		Notif.BorderSizePixel = 0
		Notif.LayoutOrder = id
		Notif.ZIndex = 200
		bind(Notif, "BackgroundColor3", "bg850")
		Notif.Parent = self.NotifHolder
		corner(Notif, 12)
		stroke(Notif, "accBorder", 1)

		local Scale = Instance.new("UIScale")
		Scale.Scale = 0.7
		Scale.Parent = Notif
		TweenService:Create(Scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

		local NPad = Instance.new("UIPadding")
		NPad.PaddingLeft = UDim.new(0, 12)
		NPad.PaddingRight = UDim.new(0, 12)
		NPad.PaddingTop = UDim.new(0, 10)
		NPad.PaddingBottom = UDim.new(0, 10)
		NPad.Parent = Notif

		local NLayout = Instance.new("UIListLayout")
		NLayout.Padding = UDim.new(0, 5)
		NLayout.SortOrder = Enum.SortOrder.LayoutOrder
		NLayout.Parent = Notif

		local TitleRow = Instance.new("Frame")
		TitleRow.Size = UDim2.new(1, 0, 0, 18)
		TitleRow.BackgroundTransparency = 1
		TitleRow.LayoutOrder = 1
		TitleRow.Parent = Notif

		local NIcon = Instance.new("ImageLabel")
		NIcon.Size = UDim2.new(0, 16, 0, 16)
		NIcon.Position = UDim2.new(0, 0, 0.5, 0)
		NIcon.AnchorPoint = Vector2.new(0, 0.5)
		NIcon.BackgroundTransparency = 1
		NIcon.Image = "rbxassetid://" .. image
		bind(NIcon, "ImageColor3", "acc")
		NIcon.ZIndex = 201
		NIcon.Parent = TitleRow

		local NTitleLbl = label(TitleRow, {
			Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 24, 0, 0), Text = title, Font = F_B,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 201,
		}, "white")
		trk(NTitleLbl, "Text", title)

		local NContentLbl = label(Notif, {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = content, Font = F_R,
			TextSize = 12, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
			LayoutOrder = 2, ZIndex = 201,
		}, "dim")
		trk(NContentLbl, "Text", content)

		local ProgressBg = Instance.new("Frame")
		ProgressBg.Size = UDim2.new(1, 0, 0, 3)
		ProgressBg.BorderSizePixel = 0
		ProgressBg.LayoutOrder = 3
		ProgressBg.ZIndex = 201
		bind(ProgressBg, "BackgroundColor3", "border")
		ProgressBg.Parent = Notif
		corner(ProgressBg, 2)

		local ProgressFill = Instance.new("Frame")
		ProgressFill.Size = UDim2.new(1, 0, 1, 0)
		ProgressFill.BorderSizePixel = 0
		ProgressFill.ZIndex = 202
		bind(ProgressFill, "BackgroundColor3", "acc")
		ProgressFill.Parent = ProgressBg
		corner(ProgressFill, 2)
		TweenService:Create(ProgressFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 1, 0)}):Play()

		task.delay(duration, function()
			pcall(function()
				TweenService:Create(Scale, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0}):Play()
			end)
			task.wait(0.22)
			pcall(function() Notif:Destroy() end)
			local idx = table.find(list, id)
			if idx then table.remove(list, idx) end
		end)
	end

	function BulbGui:ConfirmationAction(config)
		config = config or {}
		if not self.ScreenGui or not alive(self.ScreenGui) then return end
		local title = tl(toStr(config.Title, "Confirmation"))
		local message = tl(toStr(config.Message, "Are you sure?"))
		local confirmText = tl(toStr(config.ConfirmText, "Yes"))
		local cancelText = tl(toStr(config.CancelText, "No"))
		local onConfirm = toFn(config.OnConfirm)
		local onCancel = toFn(config.OnCancel)

		local Overlay = Instance.new("Frame")
		Overlay.Size = UDim2.new(1, 0, 1, 0)
		Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		Overlay.BackgroundTransparency = 1
		Overlay.BorderSizePixel = 0
		Overlay.ZIndex = 100
		Overlay.Active = true
		Overlay.Parent = self.ScreenGui
		smoothTween(Overlay, {BackgroundTransparency = 0.5}, 0.2)

		local dialogW = 300
		local okSize, msgSize = pcall(function()
			return TextService:GetTextSize(message, 13, F_R, Vector2.new(dialogW - 32, 1000))
		end)
		if not okSize then msgSize = Vector2.new(dialogW - 32, 40) end
		local dialogH = 48 + msgSize.Y + 14 + 34 + 16

		local Dialog = Instance.new("Frame")
		Dialog.Size = UDim2.new(0, dialogW, 0, dialogH)
		Dialog.Position = UDim2.new(0.5, 0, 0.5, 0)
		Dialog.AnchorPoint = Vector2.new(0.5, 0.5)
		Dialog.BorderSizePixel = 0
		Dialog.ZIndex = 101
		bind(Dialog, "BackgroundColor3", "bg850")
		Dialog.Parent = Overlay
		corner(Dialog, 14)
		stroke(Dialog, "accBorder", 1)

		local DScale = Instance.new("UIScale")
		DScale.Scale = 0.75
		DScale.Parent = Dialog
		TweenService:Create(DScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 20, 0, 20)
		Icon.Position = UDim2.new(0, 16, 0, 14)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://10723407389"
		Icon.ZIndex = 102
		bind(Icon, "ImageColor3", "acc")
		Icon.Parent = Dialog

		label(Dialog, {
			Size = UDim2.new(1, -60, 0, 20), Position = UDim2.new(0, 44, 0, 14), Text = title, Font = F_B,
			TextSize = 15, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 102,
		}, "white")

		label(Dialog, {
			Size = UDim2.new(1, -32, 0, msgSize.Y), Position = UDim2.new(0, 16, 0, 46), Text = message, Font = F_R,
			TextSize = 13, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 102,
		}, "dim")

		local ButtonContainer = Instance.new("Frame")
		ButtonContainer.Size = UDim2.new(1, -32, 0, 34)
		ButtonContainer.Position = UDim2.new(0, 16, 1, -50)
		ButtonContainer.BackgroundTransparency = 1
		ButtonContainer.ZIndex = 102
		ButtonContainer.Parent = Dialog

		local ButtonLayout = Instance.new("UIListLayout")
		ButtonLayout.FillDirection = Enum.FillDirection.Horizontal
		ButtonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		ButtonLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ButtonLayout.Padding = UDim.new(0, 8)
		ButtonLayout.Parent = ButtonContainer

		local function makeBtn(text, bg, hover, order)
			local B = Instance.new("TextButton")
			B.Size = UDim2.new(0, 84, 0, 34)
			B.BackgroundColor3 = bg
			B.Text = text
			B.TextColor3 = T.white
			B.Font = F_B
			B.TextSize = 13
			B.TextTruncate = Enum.TextTruncate.AtEnd
			B.AutoButtonColor = false
			B.LayoutOrder = order
			B.ZIndex = 102
			B.Parent = ButtonContainer
			corner(B, 10)
			B.MouseEnter:Connect(function() smoothTween(B, {BackgroundColor3 = hover}, 0.15) end)
			B.MouseLeave:Connect(function() smoothTween(B, {BackgroundColor3 = bg}, 0.15) end)
			return B
		end

		local single = config.Single == true
		local CancelBtn = (not single) and makeBtn(cancelText, T.border, T.border:Lerp(T.acc, 0.3), 0) or nil
		local ConfirmBtn = single and makeBtn(confirmText, T.acc, T.accDark, 1) or makeBtn(confirmText, T.red, T.redDark, 1)

		local closed = false
		local function closeDialog()
			if closed then return end
			closed = true
			smoothTween(Overlay, {BackgroundTransparency = 1}, 0.15)
			TweenService:Create(DScale, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0.8}):Play()
			task.wait(0.16)
			Overlay:Destroy()
		end

		if CancelBtn then
			CancelBtn.MouseButton1Click:Connect(function()
				safe(onCancel)
				closeDialog()
			end)
		end
		ConfirmBtn.MouseButton1Click:Connect(function()
			safe(onConfirm)
			closeDialog()
		end)
		Overlay.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local mp = input.Position
				local dp, ds = Dialog.AbsolutePosition, Dialog.AbsoluteSize
				if mp.X < dp.X or mp.X > dp.X + ds.X or mp.Y < dp.Y or mp.Y > dp.Y + ds.Y then
					safe(onCancel)
					closeDialog()
				end
			end
		end)
	end

	local function removeTab(entry)
		if not entry or entry.Removed then return false end
		entry.Removed = true
		pcall(function() entry.Btn:Destroy() end)
		pcall(function() entry.Page.Scroll:Destroy() end)
		for i, tab in ipairs(BulbGui.Tabs or {}) do
			if tab == entry then table.remove(BulbGui.Tabs, i) break end
		end
		for i, e in ipairs(BulbGui._entries or {}) do
			if e == entry then table.remove(BulbGui._entries, i) break end
		end
		if BulbGui._lastTab and rawget(BulbGui._lastTab, "_entry") == entry then
			BulbGui._lastTab = nil
		end
		if BulbGui._activeTab == entry then
			BulbGui._activeTab = nil
			BulbGui:_selectTab(BulbGui.Tabs[1] or BulbGui.SettingsEntry)
		end
		pcall(function() BulbGui:_applyLayout() end)
		return true
	end

	local Impl = {}

	function Impl.CreateTab(self, cfg)
		if not BulbGui.Pages or not BulbGui.Tabs then
			error("call Init first")
		end
		local name = toStr(cfg.Name, "Tab")
		local icon = cfg.Icon or 4483362458

		local page = buildPage(BulbGui.Pages, name, cfg.Description and tostring(cfg.Description) or nil)
		local entry = BulbGui:_registerNav(name, icon, page, #BulbGui.Tabs + 1)
		entry.Content = page.Loose
		table.insert(BulbGui.Tabs, entry)

		local held = false
		local holdTimer = nil

		entry.Btn.MouseButton1Click:Connect(function()
			if held then
				held = false
				return
			end
			BulbGui:_selectTab(entry)
		end)
		entry.Btn.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if not BulbGui._holdDelete then return end
			if holdTimer then task.cancel(holdTimer) end
			holdTimer = task.delay(BulbGui._holdTime or 0.8, function()
				holdTimer = nil
				if not BulbGui._holdDelete then return end
				held = true
				BulbGui:DeleteTab(entry, true)
			end)
		end)
		entry.Btn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				if holdTimer then task.cancel(holdTimer); holdTimer = nil end
			end
		end)

		local isDefault = false
		local dt = BulbGui._defaultTab
		if dt ~= nil then
			if type(dt) == "number" then
				isDefault = (#BulbGui.Tabs == dt)
			else
				isDefault = string.lower(tostring(dt)) == string.lower(name)
			end
			if isDefault then BulbGui._defaultTab = nil end
		end

		if toBool(cfg.Expanded, false) or BulbGui._activeTab == nil or isDefault then
			BulbGui:_selectTab(entry)
		end
		BulbGui._rail = nil
		BulbGui:_applyLayout()

		local proxy = setmetatable({
			Name = name,
			TabContent = page.Loose,
			ContentLayout = page.LooseLayout,
			Frame = page.Scroll,
			Body = page.Loose,
			_entry = entry,
			Select = function() BulbGui:_selectTab(entry) end,
			Delete = function(a, b) return BulbGui:DeleteTab(entry, a == true or b == true) end,
			Destroy = function() return BulbGui:DeleteTab(entry, false) end,
			Exists = function() return not entry.Removed end,
			Collapse = noop,
			Expand = function() BulbGui:_selectTab(entry) end,
			Toggle = function() BulbGui:_selectTab(entry) end,
			IsCollapsed = function() return BulbGui._activeTab ~= entry end,
		}, {
			__index = BulbGui
		})
		entry.Proxy = proxy
		BulbGui._lastTab = proxy
		return proxy
	end

	function Impl.CreateSection(self, cfg)
		local text = toStr(cfg.Name, "Section")
		local description = cfg.Description and tostring(cfg.Description) or nil
		local _, container = getParent(self, cfg)
		if not container then return Null, Null end
		local page = pageByLoose[container]
		if not page then return Null, Null end
		local collapsed = false
		if cfg.Collapsed ~= nil then
			collapsed = toBool(cfg.Collapsed, false)
		elseif cfg.Expanded ~= nil then
			collapsed = not toBool(cfg.Expanded, true)
		end

		local Root, card = buildCard(page, {
			Text = text,
			Description = description,
			Icon = cfg.Icon,
			Collapsed = collapsed,
		})
		currentBody[container] = card.Body

		return Root, {
			Frame = Root,
			Body = card.Body,
			Collapse = function() card.SetCollapsed(true) end,
			Expand = function() card.SetCollapsed(false) end,
			Toggle = function() card.SetCollapsed(not card.IsCollapsed()) end,
			IsCollapsed = function() return card.IsCollapsed() end,
			Destroy = function()
				pcall(function() Root:Destroy() end)
				page.Request()
			end,
		}
	end

	function Impl.CreateButton(self, cfg)
		local text = toStr(cfg.Name, "Button")
		local callback = toFn(cfg.Callback)
		local hold = toFn(cfg.Hold)
		local onDelete = toFn(cfg.OnDelete)
		local deleteTitle = toStr(cfg.DeleteTitle, "Delete Button")
		local deleteMessage = toStr(cfg.DeleteMessage, "Are you sure you want to delete button '" .. text .. "'?")
		local deleteMode = toStr(cfg.DeleteMode, "none")
		local interactText = toStr(cfg.Interact, "Execute")
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local compact = not (description and description ~= "")
		local holder, flow = parent, nil
		if compact then
			flow = getFlow(parent)
			holder = flow.Frame
		else
			flowOf[parent] = nil
		end
		local ButtonFrame = makeRow(holder, 40)
		local function measureBtn(str)
			return math.clamp(measure(str, 12, F_B) + 24, 70, 170)
		end
		local adjustedWidth = measureBtn(interactText)
		local stacked = false

		local ButtonLabel = label(ButtonFrame, {
			Size = UDim2.new(1, -(adjustedWidth + 28), 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text,
			Font = F_M, TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		local nameEntry = trk(ButtonLabel, "Text", text)
		local bDesc = addDescription(ButtonFrame, ButtonLabel, description)
		fitRow(ButtonFrame, ButtonLabel, bDesc, ButtonFrame.Size.Y.Offset, 0)

		local Btn = Instance.new("TextButton")
		Btn.Size = UDim2.new(0, adjustedWidth, 0, 28)
		Btn.Position = UDim2.new(1, -adjustedWidth - 8, 0.5, 0)
		Btn.AnchorPoint = Vector2.new(0, 0.5)
		Btn.Text = interactText
		Btn.Font = F_B
		Btn.TextSize = 12
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		bind(Btn, "BackgroundColor3", "acc")
		bind(Btn, "TextColor3", "bg950")
		Btn.Parent = ButtonFrame
		corner(Btn, 10)

		local function applyMode(n)
			if not compact then return end
			stacked = n > 1
			ButtonFrame:SetAttribute("Stacked", stacked)
			if stacked then
				ButtonFrame.Size = UDim2.new(1 / n, -(6 * (n - 1) / n), 0, 66)
				ButtonLabel.Size = UDim2.new(1, -12, 0, 18)
				ButtonLabel.Position = UDim2.new(0, 6, 0, 8)
				ButtonLabel.TextXAlignment = Enum.TextXAlignment.Center
				Btn.AnchorPoint = Vector2.new(0.5, 0)
				Btn.Position = UDim2.new(0.5, 0, 0, 32)
				Btn.Size = UDim2.new(1, -16, 0, 26)
			else
				ButtonFrame.Size = UDim2.new(1, 0, 0, 40)
				ButtonLabel.Size = UDim2.new(1, -(adjustedWidth + 28), 1, 0)
				ButtonLabel.Position = UDim2.new(0, 14, 0, 0)
				ButtonLabel.TextXAlignment = LEFT
				Btn.AnchorPoint = Vector2.new(0, 0.5)
				Btn.Position = UDim2.new(1, -adjustedWidth - 8, 0.5, 0)
				Btn.Size = UDim2.new(0, adjustedWidth, 0, 28)
			end
		end
		if flow then
			flow.Add(ButtonFrame, math.max(measure(text, 13, F_M), measure(interactText, 12, F_B) + 4), applyMode)
		end

		local holdState = attachHold(Btn, hold, toNum(cfg.HoldDuration, 0.6))

		Btn.MouseEnter:Connect(function() smoothTween(Btn, {BackgroundColor3 = T.accDark}, 0.12) end)
		Btn.MouseLeave:Connect(function() smoothTween(Btn, {BackgroundColor3 = T.acc}, 0.12) end)
		Btn.MouseButton1Down:Connect(function()
			if not stacked then smoothTween(Btn, {Size = UDim2.new(0, adjustedWidth - 4, 0, 25)}, 0.08) end
		end)
		Btn.MouseButton1Up:Connect(function()
			if not stacked then smoothTween(Btn, {Size = UDim2.new(0, adjustedWidth, 0, 28)}, 0.12) end
		end)
		Btn.MouseButton1Click:Connect(function()
			if holdState.fired then
				holdState.fired = false
				return
			end
			if deleteMode == "instant" then
				safe(onDelete)
				ButtonFrame:Destroy()
			elseif deleteMode == "confirm" then
				BulbGui:ConfirmationAction({
					Title = deleteTitle,
					Message = deleteMessage,
					ConfirmText = toStr(cfg.ConfirmText, "Delete"),
					CancelText = "Cancel",
					OnConfirm = function()
						safe(onDelete)
						ButtonFrame:Destroy()
					end
				})
			else
				safe(callback)
			end
		end)

		reg(parent, ButtonFrame, text)
		return finish({
			Frame = ButtonFrame,
			Button = Btn,
			Label = ButtonLabel,
			Set = function(_, property, value)
				if property == "Name" then
					nameEntry.orig = tostring(value)
					applyEntry(nameEntry)
				elseif property == "Interact" then
					value = tostring(value)
					Btn.Text = value
					local aw = measureBtn(value)
					adjustedWidth = aw
					if not stacked then
						ButtonLabel.Size = UDim2.new(1, -(aw + 28), 1, 0)
						smoothTween(Btn, {
							Size = UDim2.new(0, aw, 0, 28),
							Position = UDim2.new(1, -aw - 8, 0.5, 0)
						}, 0.25)
					end
				elseif property == "Visible" then
					ButtonFrame.Visible = value and true or false
				elseif property == "Callback" then
					callback = toFn(value)
				elseif property == "Hold" then
					hold = toFn(value)
				end
			end
		}, ButtonFrame)
	end

	local ParaSkin = {
		F_B = F_B, F_M = F_M, F_R = F_R, F_C = F_C,
		K = {inset = "bg950", border = "border", accBorder = "accBorder", soft = "soft", white = "white", dim2 = "dim2"},
		panelKey = function(parent) return parent:GetAttribute("BulbCard") and "bg900" or "bg850" end,
		corner = corner, stroke = stroke,
		beforeAdd = function(parent) flowOf[parent] = nil end,
		reg = function(parent, frame, name)
			local card = cardByBody[parent]
			if card then
				card.AddItem(tostring(name))
				return nil
			end
			local page = pageByLoose[parent]
			if page then
				page.AddLoose(frame, tostring(name))
				return page.LooseEntries[#page.LooseEntries]
			end
			return nil
		end,
		gridPage = function(container) return pageByLoose[container] end,
	}
	Impl.CreateParagraph = makeParagraph(ParaSkin)

	function Impl.CreateInput(self, cfg)
		local text = toStr(cfg.Name, "Input")
		local placeholder = toStr(cfg.PlaceholderText, "Enter text...")
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		local removeTextAfterFocusLost = toBool(cfg.RemoveTextAfterFocusLost, false)
		local currentValue = toStr(cfg.CurrentValue, "")
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			currentValue = tostring(BulbGui._savedFlags[flag])
		end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local InputFrame = makeRow(parent, 40)
		local InputLabel = label(InputFrame, {
			Size = UDim2.new(0.35, 0, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(InputLabel, "Text", text)
		local iDesc = addDescription(InputFrame, InputLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(InputFrame, InputLabel, iDesc, InputFrame.Size.Y.Offset, 0)

		local InputBox = Instance.new("TextBox")
		InputBox.Size = UDim2.new(0.6, -12, 0, 28)
		InputBox.Position = UDim2.new(0.4, 0, 0.5, 0)
		InputBox.AnchorPoint = Vector2.new(0, 0.5)
		InputBox.Text = currentValue
		InputBox.PlaceholderText = placeholder
		InputBox.Font = F_R
		InputBox.TextSize = 12
		InputBox.TextXAlignment = LEFT
		InputBox.ClearTextOnFocus = false
		InputBox.BorderSizePixel = 0
		bind(InputBox, "BackgroundColor3", "bg950")
		bind(InputBox, "PlaceholderColor3", "dim2")
		bind(InputBox, "TextColor3", "text")
		InputBox.Parent = InputFrame
		corner(InputBox, 8)
		local IStroke = stroke(InputBox, "border", 1)

		local InputPadding = Instance.new("UIPadding")
		InputPadding.PaddingLeft = UDim.new(0, 9)
		InputPadding.PaddingRight = UDim.new(0, 9)
		InputPadding.Parent = InputBox

		local function saveValue(value)
			currentValue = value
			if flag then
				BulbGui._savedFlags[flag] = value
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		InputBox.Focused:Connect(function()
			smoothTween(IStroke, {Color = T.acc})
		end)
		InputBox.FocusLost:Connect(function()
			smoothTween(IStroke, {Color = T.border})
			local inputValue = InputBox.Text
			saveValue(inputValue)
			safe(callback, inputValue)
			if removeTextAfterFocusLost then
				InputBox.Text = ""
			end
		end)
		if not removeTextAfterFocusLost then
			InputBox:GetPropertyChangedSignal("Text"):Connect(function()
				local inputValue = InputBox.Text
				saveValue(inputValue)
				safe(callback, inputValue)
			end)
		end

		reg(parent, InputFrame, text)
		return finish({
			Frame = InputFrame,
			Box = InputBox,
			Label = InputLabel,
			Set = function(_, newValue)
				InputBox.Text = tostring(newValue)
				saveValue(tostring(newValue))
				safe(callback, tostring(newValue))
			end,
			Get = function()
				return currentValue
			end
		}, InputFrame)
	end

	function Impl.CreateToggle(self, cfg)
		local text = toStr(cfg.Name, "Toggle")
		local flag = cfg.Flag
		local callback = toFn(cfg.Callback)
		local hold = toFn(cfg.Hold)
		local current = toBool(cfg.CurrentValue, false)
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			current = toBool(BulbGui._savedFlags[flag], current)
		end
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local compact = not (description and description ~= "")
		local holder, flow = parent, nil
		if compact then
			flow = getFlow(parent)
			holder = flow.Frame
		else
			flowOf[parent] = nil
		end
		local ToggleFrame = makeRow(holder, 40)

		local ToggleLabel = label(ToggleFrame, {
			Size = UDim2.new(1, -72, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, function() return current and T.text or T.dim end)
		trk(ToggleLabel, "Text", text)
		local tDesc = addDescription(ToggleFrame, ToggleLabel, description)
		fitRow(ToggleFrame, ToggleLabel, tDesc, ToggleFrame.Size.Y.Offset, 0)

		local ToggleBtn = Instance.new("TextButton")
		ToggleBtn.Size = UDim2.new(0, 38, 0, 20)
		ToggleBtn.Position = UDim2.new(1, -50, 0.5, 0)
		ToggleBtn.AnchorPoint = Vector2.new(0, 0.5)
		ToggleBtn.Text = ""
		ToggleBtn.AutoButtonColor = false
		ToggleBtn.BorderSizePixel = 0
		bind(ToggleBtn, "BackgroundColor3", function() return current and T.acc or T.border end)
		ToggleBtn.Parent = ToggleFrame
		corner(ToggleBtn, 10)

		local Circle = Instance.new("Frame")
		Circle.Size = UDim2.new(0, 14, 0, 14)
		Circle.Position = current and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		Circle.AnchorPoint = Vector2.new(0, 0.5)
		Circle.BorderSizePixel = 0
		bind(Circle, "BackgroundColor3", function() return current and T.white or T.dim end)
		Circle.Parent = ToggleBtn
		corner(Circle, 7)

		local function applyMode(n)
			if not compact then return end
			ToggleFrame:SetAttribute("Stacked", n > 1)
			if n > 1 then
				ToggleFrame.Size = UDim2.new(1 / n, -(6 * (n - 1) / n), 0, 58)
				ToggleLabel.Size = UDim2.new(1, -12, 0, 18)
				ToggleLabel.Position = UDim2.new(0, 6, 0, 8)
				ToggleLabel.TextXAlignment = Enum.TextXAlignment.Center
				ToggleBtn.AnchorPoint = Vector2.new(0.5, 0)
				ToggleBtn.Position = UDim2.new(0.5, 0, 0, 32)
			else
				ToggleFrame.Size = UDim2.new(1, 0, 0, 40)
				ToggleLabel.Size = UDim2.new(1, -72, 1, 0)
				ToggleLabel.Position = UDim2.new(0, 14, 0, 0)
				ToggleLabel.TextXAlignment = LEFT
				ToggleBtn.AnchorPoint = Vector2.new(0, 0.5)
				ToggleBtn.Position = UDim2.new(1, -50, 0.5, 0)
			end
		end
		if flow then flow.Add(ToggleFrame, measure(text, 13, F_M), applyMode) end

		local function setState(state)
			state = state and true or false
			current = state
			smoothTween(ToggleBtn, {BackgroundColor3 = state and T.acc or T.border}, 0.2)
			smoothTween(Circle, {
				Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = state and T.white or T.dim,
			}, 0.2)
			smoothTween(ToggleLabel, {TextColor3 = state and T.text or T.dim}, 0.2)
			if flag then
				BulbGui._savedFlags[flag] = current
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
			safe(callback, current)
		end

		local holdState = attachHold(ToggleBtn, hold, toNum(cfg.HoldDuration, 0.6))
		ToggleBtn.MouseButton1Click:Connect(function()
			if holdState.fired then
				holdState.fired = false
				return
			end
			setState(not current)
		end)
		if current then
			task.defer(function() setState(true) end)
		end

		reg(parent, ToggleFrame, text)
		return finish({
			Frame = ToggleFrame,
			Button = ToggleBtn,
			Label = ToggleLabel,
			State = function() return current end,
			Set = function(_, v)
				if type(_) == "boolean" and v == nil then v = _ end
				setState(toBool(v, false))
			end,
			SetCallback = function(_, f) callback = toFn(f) end,
			SetHold = function(_, f) hold = toFn(f) end,
		}, ToggleFrame)
	end

	function Impl.CreateSlider(self, cfg)
		local text = toStr(cfg.Name, "Slider")
		local range = type(cfg.Range) == "table" and cfg.Range or {}
		local min = toNum(range[1], toNum(cfg.Min, 0))
		local max = toNum(range[2], toNum(cfg.Max, 100))
		if max <= min then max = min + 1 end
		local increment = toNum(cfg.Increment, 1)
		if increment <= 0 then increment = 1 end
		local callback = toFn(cfg.Callback)
		local suffix = toStr(cfg.Suffix, "")
		local flag = cfg.Flag
		local value = toNum(cfg.CurrentValue, min)
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			value = toNum(BulbGui._savedFlags[flag], value)
		end
		value = math.clamp(value, min, max)

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local SliderFrame = makeRow(parent, 54)
		local SliderLabel = label(SliderFrame, {
			Size = UDim2.new(1, -92, 0, 20), Position = UDim2.new(0, 14, 0, 6), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(SliderLabel, "Text", text)
		local sDesc = addDescription(SliderFrame, SliderLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(SliderFrame, SliderLabel, sDesc, SliderFrame.Size.Y.Offset, 28)

		local ValueBox = Instance.new("TextBox")
		ValueBox.Size = UDim2.new(0, 66, 0, 22)
		ValueBox.Position = UDim2.new(1, -76, 0, 6)
		ValueBox.Text = fmt(value) .. suffix
		ValueBox.Font = F_C
		ValueBox.TextSize = 12
		ValueBox.TextXAlignment = Enum.TextXAlignment.Center
		ValueBox.ClearTextOnFocus = false
		ValueBox.BorderSizePixel = 0
		bind(ValueBox, "BackgroundColor3", "bg950")
		bind(ValueBox, "TextColor3", "acc")
		ValueBox.Parent = SliderFrame
		corner(ValueBox, 7)

		local Hit = Instance.new("Frame")
		Hit.Size = UDim2.new(1, -28, 0, 24)
		Hit.Position = UDim2.new(0, 14, 1, -28)
		Hit.BackgroundTransparency = 1
		Hit.Parent = SliderFrame

		local SliderBg = Instance.new("Frame")
		SliderBg.Size = UDim2.new(1, 0, 0, 5)
		SliderBg.Position = UDim2.new(0, 0, 0.5, 0)
		SliderBg.AnchorPoint = Vector2.new(0, 0.5)
		SliderBg.BorderSizePixel = 0
		bind(SliderBg, "BackgroundColor3", "border")
		SliderBg.Parent = Hit
		corner(SliderBg, 3)

		local SliderFill = Instance.new("Frame")
		SliderFill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
		SliderFill.BorderSizePixel = 0
		bind(SliderFill, "BackgroundColor3", "acc")
		SliderFill.Parent = SliderBg
		corner(SliderFill, 3)

		local SliderButton = Instance.new("Frame")
		SliderButton.Size = UDim2.new(0, 15, 0, 15)
		SliderButton.Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0)
		SliderButton.AnchorPoint = Vector2.new(0.5, 0.5)
		SliderButton.BorderSizePixel = 0
		SliderButton.ZIndex = 5
		bind(SliderButton, "BackgroundColor3", "acc")
		SliderButton.Parent = SliderBg
		corner(SliderButton, 8)
		stroke(SliderButton, "bg900", 2)

		local dragging = false
		local function updateValue(newValue, skipCallback)
			newValue = math.round(newValue / increment) * increment
			newValue = math.clamp(newValue, min, max)
			value = newValue
			local percent = (value - min) / (max - min)
			SliderFill.Size = UDim2.new(percent, 0, 1, 0)
			SliderButton.Position = UDim2.new(percent, 0, 0.5, 0)
			ValueBox.Text = fmt(value) .. suffix
			if flag then
				BulbGui._savedFlags[flag] = value
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
			if not skipCallback then
				safe(callback, value)
			end
		end

		local function updateFromX(x)
			local w = SliderBg.AbsoluteSize.X
			if w <= 0 then return end
			local percent = math.clamp((x - SliderBg.AbsolutePosition.X) / w, 0, 1)
			updateValue(min + (max - min) * percent)
		end

		Hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				smoothTween(SliderButton, {Size = UDim2.new(0, 20, 0, 20)}, 0.1)
				updateFromX(input.Position.X)
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						smoothTween(SliderButton, {Size = UDim2.new(0, 15, 0, 15)}, 0.15)
					end
				end)
			end
		end)
		BulbGui:_conn(UIS.InputChanged, function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromX(input.Position.X)
			end
		end)
		ValueBox.FocusLost:Connect(function()
			local cleaned = ValueBox.Text
			if suffix ~= "" then
				cleaned = cleaned:gsub(escapePattern(suffix), "")
			end
			cleaned = cleaned:gsub("%s+", "")
			local typed = tonumber(cleaned)
			if typed then
				updateValue(typed, false)
			else
				ValueBox.Text = fmt(value) .. suffix
			end
		end)
		updateValue(value, false)

		reg(parent, SliderFrame, text)
		return finish({
			Frame = SliderFrame,
			Get = function() return value end,
			Set = function(_, newValue)
				updateValue(toNum(newValue, value), true)
			end
		}, SliderFrame)
	end

	function Impl.CreateDropdown(self, cfg)
		local text = toStr(cfg.Name, "Dropdown")
		local options = {}
		if type(cfg.Options) == "table" then
			for _, o in ipairs(cfg.Options) do table.insert(options, tostring(o)) end
		end
		if #options == 0 then options = {"Option 1", "Option 2"} end
		local multipleOptions = toBool(cfg.MultipleOptions, false)
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		local currentOption = cfg.CurrentOption
		if currentOption == nil then currentOption = cfg.CurrentValue end
		if type(currentOption) == "table" then currentOption = currentOption[1] end
		currentOption = currentOption ~= nil and tostring(currentOption) or options[1]
		local current = multipleOptions and {} or currentOption
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			current = BulbGui._savedFlags[flag]
		end
		if multipleOptions then
			if type(current) ~= "table" then
				current = (type(current) == "string" and current ~= "") and {[current] = true} or {}
			end
		elseif type(current) == "table" then
			current = current[1]
		end
		if not multipleOptions and type(current) ~= "string" then current = options[1] end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local Wrap = Instance.new("Frame")
		Wrap.Size = UDim2.new(1, 0, 0, 0)
		Wrap.AutomaticSize = Enum.AutomaticSize.Y
		Wrap.BackgroundTransparency = 1
		Wrap:SetAttribute("BulbCard", parent:GetAttribute("BulbCard"))
		Wrap.Parent = parent
		local WL = Instance.new("UIListLayout")
		WL.Padding = UDim.new(0, 4)
		WL.SortOrder = Enum.SortOrder.LayoutOrder
		WL.Parent = Wrap

		local DropdownFrame = makeRow(Wrap, 40)
		DropdownFrame.LayoutOrder = 1
		local Label = label(DropdownFrame, {
			Size = UDim2.new(0.42, -14, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(Label, "Text", text)
		local dDesc = addDescription(DropdownFrame, Label, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(DropdownFrame, Label, dDesc, DropdownFrame.Size.Y.Offset, 0)

		local DropBtn = Instance.new("TextButton")
		DropBtn.Size = UDim2.new(0.55, -10, 0, 28)
		DropBtn.Position = UDim2.new(0.45, 0, 0.5, 0)
		DropBtn.AnchorPoint = Vector2.new(0, 0.5)
		DropBtn.Text = ""
		DropBtn.AutoButtonColor = false
		DropBtn.BorderSizePixel = 0
		bind(DropBtn, "BackgroundColor3", "bg950")
		DropBtn.Parent = DropdownFrame
		corner(DropBtn, 8)
		local DropStroke = stroke(DropBtn, "border", 1)

		local DropLabel = label(DropBtn, {
			Size = UDim2.new(1, -30, 1, 0), Position = UDim2.new(0, 10, 0, 0),
			Text = multipleOptions and "None" or (current or ""), Font = F_R, TextSize = 12,
			TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")

		local Arrow = label(DropBtn, {
			Size = UDim2.new(0, 18, 1, 0), Position = UDim2.new(1, -22, 0, 0), Text = "v", Font = F_B, TextSize = 12,
		}, "dim")

		local OptionFrame = Instance.new("Frame")
		OptionFrame.Size = UDim2.new(1, 0, 0, 0)
		OptionFrame.AutomaticSize = Enum.AutomaticSize.Y
		OptionFrame.BorderSizePixel = 0
		OptionFrame.Visible = false
		OptionFrame.LayoutOrder = 2
		bind(OptionFrame, "BackgroundColor3", "bg950")
		OptionFrame.Parent = Wrap
		corner(OptionFrame, 10)
		stroke(OptionFrame, "border", 1)

		local Layout = Instance.new("UIListLayout")
		Layout.FillDirection = Enum.FillDirection.Horizontal
		Layout.Wraps = true
		Layout.Padding = UDim.new(0, 6)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Parent = OptionFrame

		local Padding = Instance.new("UIPadding")
		Padding.PaddingTop = UDim.new(0, 8)
		Padding.PaddingBottom = UDim.new(0, 8)
		Padding.PaddingLeft = UDim.new(0, 8)
		Padding.PaddingRight = UDim.new(0, 8)
		Padding.Parent = OptionFrame

		local optionButtons = {}
		local expanded = false

		local function saveFlag()
			if flag then
				BulbGui._savedFlags[flag] = current
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		local function updateDisplay()
			if multipleOptions then
				local count = 0
				for _ in pairs(current) do count = count + 1 end
				DropLabel.Text = count > 0 and count .. " Selected" or "None"
			else
				DropLabel.Text = current or ""
			end
		end

		local function setExpanded(state)
			expanded = state
			if state then
				OptionFrame.Visible = true
				for _, d in pairs(optionButtons) do
					d.button.BackgroundTransparency = 1
					d.button.TextTransparency = 1
					smoothTween(d.button, {BackgroundTransparency = 0, TextTransparency = 0}, 0.25)
				end
			else
				OptionFrame.Visible = false
			end
			smoothTween(Arrow, {Rotation = state and 180 or 0}, 0.2)
			smoothTween(DropStroke, {Color = state and T.acc or T.border}, 0.15)
		end

		local function selectOption(opt)
			if multipleOptions then
				if current[opt] then current[opt] = nil else current[opt] = true end
				updateDisplay()
				saveFlag()
				safe(callback, current)
			else
				current = opt
				updateDisplay()
				setExpanded(false)
				saveFlag()
				safe(callback, current)
			end
		end

		local function isSel(opt)
			if multipleOptions then return current[opt] and true or false end
			return opt == current
		end

		local function createOptionButton(opt)
			local OptBtn = Instance.new("TextButton")
			OptBtn.Size = UDim2.new(0, measure(opt, 12, F_R) + 24, 0, 26)
			OptBtn.Text = opt
			OptBtn.Font = F_R
			OptBtn.TextSize = 12
			OptBtn.AutoButtonColor = false
			OptBtn.BorderSizePixel = 0
			bind(OptBtn, "BackgroundColor3", function() return isSel(opt) and T.acc or T.border end)
			bind(OptBtn, "TextColor3", function() return isSel(opt) and T.bg950 or T.text end)
			OptBtn.Parent = OptionFrame
			corner(OptBtn, 13)

			local function refreshSelected(sel)
				smoothTween(OptBtn, {BackgroundColor3 = sel and T.acc or T.border, TextColor3 = sel and T.bg950 or T.text}, 0.15)
			end

			OptBtn.MouseEnter:Connect(function()
				if not isSel(opt) then smoothTween(OptBtn, {BackgroundColor3 = T.border:Lerp(T.acc, 0.25)}, 0.12) end
			end)
			OptBtn.MouseLeave:Connect(function()
				if not isSel(opt) then smoothTween(OptBtn, {BackgroundColor3 = T.border}, 0.12) end
			end)
			OptBtn.MouseButton1Click:Connect(function()
				selectOption(opt)
				for k, btnData in pairs(optionButtons) do
					btnData.refresh(isSel(k))
				end
			end)
			optionButtons[opt] = {button = OptBtn, refresh = refreshSelected}
			return OptBtn
		end

		for _, opt in ipairs(options) do
			createOptionButton(opt)
		end

		DropBtn.MouseButton1Click:Connect(function()
			setExpanded(not expanded)
		end)
		updateDisplay()

		reg(parent, Wrap, text)
		return finish({
			Frame = Wrap,
			Button = DropBtn,
			Label = Label,
			State = function() return current end,
			Set = function(_, value)
				if multipleOptions then
					if type(value) == "table" then
						current = value
					elseif value ~= nil then
						selectOption(tostring(value))
					end
				else
					if value ~= nil and table.find(options, tostring(value)) then
						current = tostring(value)
					end
				end
				updateDisplay()
				saveFlag()
				for k, btnData in pairs(optionButtons) do
					btnData.refresh(isSel(k))
				end
				safe(callback, current)
			end,
			Add = function(_, newOption)
				newOption = tostring(newOption)
				if table.find(options, newOption) then return end
				table.insert(options, newOption)
				createOptionButton(newOption)
			end,
			Remove = function(_, optionToRemove)
				optionToRemove = tostring(optionToRemove)
				local index = table.find(options, optionToRemove)
				if not index then return end
				table.remove(options, index)
				if optionButtons[optionToRemove] then
					optionButtons[optionToRemove].button:Destroy()
					optionButtons[optionToRemove] = nil
				end
				if multipleOptions then
					current[optionToRemove] = nil
					updateDisplay()
				else
					if current == optionToRemove and #options > 0 then
						selectOption(options[1])
					end
				end
				saveFlag()
			end,
			Clear = function(_)
				for _, btnData in pairs(optionButtons) do
					btnData.button:Destroy()
				end
				options = {}
				optionButtons = {}
				if multipleOptions then current = {} else current = nil end
				updateDisplay()
				saveFlag()
			end,
			Refresh = function(_, newOptions, keepCurrent)
				for _, btnData in pairs(optionButtons) do
					btnData.button:Destroy()
				end
				optionButtons = {}
				if type(newOptions) == "table" then
					options = {}
					for _, o in ipairs(newOptions) do table.insert(options, tostring(o)) end
				end
				if multipleOptions then
					if not keepCurrent then current = {} end
				else
					if not keepCurrent or current == nil or not table.find(options, current) then
						current = options[1] or nil
					end
				end
				for _, opt in ipairs(options) do
					createOptionButton(opt)
				end
				updateDisplay()
				saveFlag()
			end
		}, Wrap)
	end

	function Impl.CreateKeybind(self, cfg)
		local text = toStr(cfg.Name, "Keybind")
		local currentKey = Enum.KeyCode.F
		local requested = cfg.CurrentKeybind
		if typeof(requested) == "EnumItem" and requested.EnumType == Enum.KeyCode then
			currentKey = requested
		elseif type(requested) == "string" then
			local ok, k = pcall(function() return Enum.KeyCode[requested] end)
			if ok and k then currentKey = k end
		end
		local holdToInteract = toBool(cfg.HoldToInteract, false)
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		if flag and BulbGui._savedFlags and type(BulbGui._savedFlags[flag]) == "string" then
			local ok, saved = pcall(function() return Enum.KeyCode[BulbGui._savedFlags[flag]] end)
			if ok and saved then currentKey = saved end
		end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local KeyFrame = makeRow(parent, 40)
		local KeyLabel = label(KeyFrame, {
			Size = UDim2.new(1, -118, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(KeyLabel, "Text", text)
		local kDesc = addDescription(KeyFrame, KeyLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(KeyFrame, KeyLabel, kDesc, KeyFrame.Size.Y.Offset, 0)

		local waitingForKey = false
		local KeyButton = Instance.new("TextButton")
		KeyButton.Size = UDim2.new(0, 96, 0, 26)
		KeyButton.Position = UDim2.new(1, -104, 0.5, 0)
		KeyButton.AnchorPoint = Vector2.new(0, 0.5)
		KeyButton.Text = "[" .. currentKey.Name .. "]"
		KeyButton.Font = F_C
		KeyButton.TextSize = 12
		KeyButton.AutoButtonColor = false
		KeyButton.BorderSizePixel = 0
		bind(KeyButton, "BackgroundColor3", function() return waitingForKey and T.border or T.soft end)
		bind(KeyButton, "TextColor3", function() return waitingForKey and T.text or T.acc end)
		KeyButton.Parent = KeyFrame
		corner(KeyButton, 8)
		stroke(KeyButton, "accBorder", 1)

		local function setKey(newKey)
			if typeof(newKey) ~= "EnumItem" then return end
			currentKey = newKey
			waitingForKey = false
			KeyButton.Text = "[" .. newKey.Name .. "]"
			smoothTween(KeyButton, {BackgroundColor3 = T.soft, TextColor3 = T.acc}, 0.15)
			if flag then
				BulbGui._savedFlags[flag] = newKey.Name
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		KeyButton.MouseEnter:Connect(function()
			if not waitingForKey then smoothTween(KeyButton, {BackgroundColor3 = T.accBorder}, 0.15) end
		end)
		KeyButton.MouseLeave:Connect(function()
			if not waitingForKey then smoothTween(KeyButton, {BackgroundColor3 = T.soft}, 0.15) end
		end)
		KeyButton.MouseButton1Click:Connect(function()
			if waitingForKey then return end
			waitingForKey = true
			KeyButton.Text = "Press Key..."
			smoothTween(KeyButton, {BackgroundColor3 = T.border, TextColor3 = T.text}, 0.15)
			local conn
			conn = UIS.InputBegan:Connect(function(input, gameProcessed)
				if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
					conn:Disconnect()
					setKey(input.KeyCode)
				end
			end)
		end)

		if holdToInteract then
			BulbGui:_conn(UIS.InputBegan, function(input, gpe)
				if KeyFrame:IsDescendantOf(game) and not gpe and not waitingForKey and input.KeyCode == currentKey then
					safe(callback, true)
				end
			end)
			BulbGui:_conn(UIS.InputEnded, function(input)
				if KeyFrame:IsDescendantOf(game) and not waitingForKey and input.KeyCode == currentKey then
					safe(callback, false)
				end
			end)
		else
			BulbGui:_conn(UIS.InputBegan, function(input, gpe)
				if KeyFrame:IsDescendantOf(game) and not gpe and not waitingForKey and input.KeyCode == currentKey then
					safe(callback)
				end
			end)
		end

		reg(parent, KeyFrame, text)
		return finish({
			Frame = KeyFrame,
			Button = KeyButton,
			Label = KeyLabel,
			Key = function() return currentKey end,
			Set = function(_, k) setKey(k) end
		}, KeyFrame)
	end

	installShared(BulbGui, {removeTab = removeTab})
	finalizeAPI(BulbGui, Impl)

	BulbGui._activate = function()
		resetT(T0)
		setPaletteHook = setPalette
	end
	return BulbGui
end

Styles.nova = function()
	local STYLE_NAME = "nova"
	local BulbGui = {}
	BulbGui.__bulb = true
	BulbGui.__style = STYLE_NAME

	local THEMES = {
		{Name = "Ember Deck",     bg = "#0B090C", surface = "#151116", raised = "#201A20", line = "#35292F", acc = "#FF7A59", acc2 = "#FFB84D", text = "#F7EEE9", dim = "#B8A6A1", mute = "#7E6E6B", on = "black"},
		{Name = "Lagoon",         bg = "#060D0E", surface = "#0E1819", raised = "#162426", line = "#25403F", acc = "#2DD4BF", acc2 = "#38BDF8", text = "#E8F7F5", dim = "#9DBDBA", mute = "#668582", on = "black"},
		{Name = "Orchid Haze",    bg = "#0B0810", surface = "#150F1D", raised = "#201729", line = "#382A4C", acc = "#C084FC", acc2 = "#F472B6", text = "#F3EAFB", dim = "#B5A4C8", mute = "#7C6C92", on = "black"},
		{Name = "Cobalt Pulse",   bg = "#070A12", surface = "#0E1322", raised = "#161D33", line = "#26335A", acc = "#5B8CFF", acc2 = "#8B5CFF", text = "#E8EEFF", dim = "#9FADD0", mute = "#67739A", on = "white"},
		{Name = "Moss Terminal",  bg = "#070A07", surface = "#0F150F", raised = "#172017", line = "#2A3B2A", acc = "#A3E635", acc2 = "#4ADE80", text = "#EAF5E4", dim = "#A3B79B", mute = "#6D8066", on = "black"},
		{Name = "Rosewood",       bg = "#0D0708", surface = "#181012", raised = "#231719", line = "#402830", acc = "#FB7185", acc2 = "#FDBA74", text = "#FBEDEE", dim = "#BDA2A6", mute = "#84686C", on = "black"},
		{Name = "Neon Grid",      bg = "#04050A", surface = "#0A0C14", raised = "#11141F", line = "#20263A", acc = "#00E5FF", acc2 = "#FF2E97", text = "#E6F6FF", dim = "#93A7C0", mute = "#5F7189", on = "black"},
		{Name = "Twilight",       bg = "#0A0914", surface = "#131124", raised = "#1C1A33", line = "#312E57", acc = "#818CF8", acc2 = "#F0ABFC", text = "#ECEBFF", dim = "#A9A8D0", mute = "#706F9A", on = "black"},
		{Name = "Citrus Noir",    bg = "#0A0A06", surface = "#14140D", raised = "#1E1E14", line = "#38381F", acc = "#FACC15", acc2 = "#FB923C", text = "#F8F6E3", dim = "#B8B598", mute = "#807D61", on = "black"},
		{Name = "Crimson Night",  bg = "#0A0506", surface = "#150A0C", raised = "#201013", line = "#3C1B21", acc = "#EF4444", acc2 = "#F97316", text = "#FBEAEA", dim = "#BBA0A0", mute = "#836767", on = "white"},
		{Name = "Graphite",       bg = "#08090B", surface = "#121418", raised = "#1B1E24", line = "#2C313A", acc = "#E5E7EB", acc2 = "#94A3B8", text = "#F3F4F6", dim = "#A1A8B3", mute = "#6B7280", on = "black"},
		{Name = "Sandstone",      bg = "#E9E1D2", surface = "#FBF8F2", raised = "#F0E9DC", line = "#D8CDB9", acc = "#D9622B", acc2 = "#E8A33D", text = "#2B241B", dim = "#6D6050", mute = "#9C8F7B", on = "white"},
		{Name = "Paper Mint",     bg = "#E3EEE9", surface = "#F7FBF9", raised = "#E9F2EE", line = "#C9DBD2", acc = "#0F9D77", acc2 = "#2BB3C0", text = "#11231C", dim = "#4A6458", mute = "#7C9788", on = "white"},
		{Name = "Glacier",        bg = "#E0EAF4", surface = "#F5F9FD", raised = "#E8F0F8", line = "#C3D3E4", acc = "#2563EB", acc2 = "#06B6D4", text = "#0F1E33", dim = "#46607C", mute = "#7A92AB", on = "white"},
	}

	local T0 = {
		white = Color3.fromHex("FFFFFF"),
		ok = Color3.fromHex("22C55E"),
		warn = Color3.fromHex("F59E0B"),
		red = Color3.fromHex("EF4444"),
		redDark = Color3.fromHex("B91C1C"),
	}
	resetT(T0)

	local function setPalette(def)
		for _, k in ipairs({"bg", "surface", "raised", "line", "acc", "acc2", "text", "dim", "mute"}) do
			T[k] = Color3.fromHex(def[k])
		end
		T.tint = T.surface:Lerp(T.acc, 0.13)
		T.accLine = T.line:Lerp(T.acc, 0.6)
		T.accDark = T.acc:Lerp(Color3.new(0, 0, 0), 0.22)
		T.accSoft = T.raised:Lerp(T.acc, 0.22)
		T.onAcc = (def.on == "white") and Color3.fromHex("FFFFFF") or Color3.fromHex("0F0D10")
	end

	local function findTheme(name)
		for _, def in ipairs(THEMES) do
			if def.Name == name then return def end
		end
		return THEMES[1]
	end

	setPalette(THEMES[1])

	local P = 12

	local HEAD_H, TAB_H, FOOT_H = 46, 38, 26

	local DECK_H = HEAD_H + TAB_H

	local F_R, F_M, F_B, F_C = Enum.Font.SourceSans, Enum.Font.SourceSansSemibold, Enum.Font.SourceSansBold, Enum.Font.RobotoMono

	local function stroke(inst, src, thickness, transparency)
		local s = Instance.new("UIStroke")
		s.Thickness = thickness or 1
		s.Transparency = transparency or 0
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		bind(s, "Color", src or "line")
		s.Parent = inst
		return s
	end

	local function grad(inst, a, b, rot)
		local g = Instance.new("UIGradient")
		g.Rotation = rot or 0
		bind(g, "Color", function() return ColorSequence.new(T[a], T[b]) end)
		g.Parent = inst
		return g
	end

	local groupHook = setmetatable({}, {__mode = "k"})

	local hookedGroup = setmetatable({}, {__mode = "k"})

	local pendingGroup = setmetatable({}, {__mode = "k"})

	local function regroup(container)
		if not container or not container.Parent then return end
		local first, n = true, 0
		for _, ch in ipairs(container:GetChildren()) do
			if ch:IsA("GuiObject") and ch:GetAttribute("NRow") and ch.Visible then
				local d = ch:FindFirstChild("NDivider", true)
				if d then d.Visible = not first end
				first = false
				n += 1
			end
		end
		local hook = groupHook[container]
		if hook then hook(n) end
	end

	local function scheduleRegroup(container)
		if not container or pendingGroup[container] then return end
		pendingGroup[container] = true
		task.defer(function()
			pendingGroup[container] = nil
			pcall(regroup, container)
		end)
	end

	local function hookRow(F, parent)
		if not hookedGroup[parent] then
			hookedGroup[parent] = true
			parent.ChildRemoved:Connect(function() scheduleRegroup(parent) end)
		end
		F:GetPropertyChangedSignal("Visible"):Connect(function() scheduleRegroup(parent) end)
		scheduleRegroup(parent)
	end

	local function decorate(F, withNotch)
		local Div = Instance.new("Frame")
		Div.Name = "NDivider"
		Div.Size = UDim2.new(1, -28, 0, 1)
		Div.Position = UDim2.new(0, 14, 0, 0)
		Div.BorderSizePixel = 0
		Div.BackgroundTransparency = 0.35
		Div.Visible = false
		bind(Div, "BackgroundColor3", "line")
		Div.Parent = F

		if withNotch then
			local Notch = Instance.new("Frame")
			Notch.Name = "Notch"
			Notch.Size = UDim2.new(0, 3, 0.5, 0)
			Notch.Position = UDim2.new(0, 0, 0.5, 0)
			Notch.AnchorPoint = Vector2.new(0, 0.5)
			Notch.BackgroundColor3 = T.white
			Notch.BackgroundTransparency = 1
			Notch.BorderSizePixel = 0
			corner(Notch, 2)
			grad(Notch, "acc", "acc2", 90)
			Notch.Parent = F
			F.MouseEnter:Connect(function() smoothTween(Notch, {BackgroundTransparency = 0}, 0.15) end)
			F.MouseLeave:Connect(function() smoothTween(Notch, {BackgroundTransparency = 1}, 0.15) end)
		end
		return Div
	end

	local function makeRow(parent, height)
		local F = Instance.new("Frame")
		F.Name = "Row"
		F.Size = UDim2.new(1, 0, 0, height)
		F.BackgroundTransparency = 1
		F.BorderSizePixel = 0
		F:SetAttribute("NRow", true)
		F.Parent = parent
		decorate(F, true)
		hookRow(F, parent)
		return F
	end

	local function addDescription(frame, lbl, description)
		if not description or description == "" then return end
		frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, frame.Size.Y.Offset + 14)
		lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, 20)
		lbl.Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset, 0, 8)
		local Desc = label(frame, {
			Name = "Description",
			Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset - 2, 0, 14),
			Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset + 2, 0, 29),
			Text = description,
			Font = F_R,
			TextSize = 13,
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, "dim")
		trk(Desc, "Text", description)
		return Desc
	end

	local function fitRow(frame, lbl, desc, baseH, extra)
		extra = extra or 0
		lbl.TextWrapped = true
		if desc then desc.TextWrapped = true end
		local lastW, busy = -1, false
		local function upd()
			if busy then return end
			local w = lbl.AbsoluteSize.X
			if w <= 0 then return end
			busy = true
			local lh = math.max(18, wrapH(lbl.Text, lbl.TextSize, lbl.Font, w))
			local h
			if desc then
				local dw = math.max(desc.AbsoluteSize.X, w - 2)
				local dh = wrapH(desc.Text, desc.TextSize, desc.Font, dw)
				lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, lh)
				desc.Position = UDim2.new(desc.Position.X.Scale, desc.Position.X.Offset, 0, 8 + lh + 2)
				desc.Size = UDim2.new(desc.Size.X.Scale, desc.Size.X.Offset, 0, dh)
				h = math.max(baseH, 8 + lh + 2 + dh + (extra > 0 and extra or 10))
			elseif extra > 0 then
				lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, math.max(20, lh))
				h = math.max(baseH, 8 + lh + extra)
			else
				h = math.max(baseH, lh + 22)
			end
			if frame.Size.Y.Offset ~= h then
				frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, h)
			end
			busy = false
		end
		lbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			local w = lbl.AbsoluteSize.X
			if w ~= lastW then
				lastW = w
				upd()
			end
		end)
		lbl:GetPropertyChangedSignal("Text"):Connect(upd)
		task.defer(upd)
	end

	local cardByBody = setmetatable({}, {__mode = "k"})
	local pageByLoose = setmetatable({}, {__mode = "k"})

	local function reg(parent, frame, name, desc)
		local key = string.lower(tostring(name) .. " " .. tostring(desc or ""))
		local card = cardByBody[parent]
		if card then
			card.AddRow(frame, key)
			return
		end
		local page = pageByLoose[parent]
		if page then page.AddLoose(frame, key) end
	end

	local function buildPage(parent, title, desc)
		local page = {Sections = {}, LooseEntries = {}}

		local Scroll = Instance.new("ScrollingFrame")
		Scroll.Name = "Page_" .. title
		Scroll.Size = UDim2.new(1, 0, 1, 0)
		Scroll.Visible = false
		Scroll.BackgroundTransparency = 1
		Scroll.BorderSizePixel = 0
		Scroll.ScrollBarThickness = 4
		Scroll.ScrollBarImageTransparency = 0.25
		Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		bind(Scroll, "ScrollBarImageColor3", "acc")
		Scroll.Parent = parent

		local SL = Instance.new("UIListLayout")
		SL.Padding = UDim.new(0, 10)
		SL.SortOrder = Enum.SortOrder.LayoutOrder
		SL.Parent = Scroll

		local SP = Instance.new("UIPadding")
		SP.PaddingLeft = UDim.new(0, 12)
		SP.PaddingRight = UDim.new(0, 14)
		SP.PaddingTop = UDim.new(0, 12)
		SP.PaddingBottom = UDim.new(0, 36)
		SP.Parent = Scroll

		local hasDesc = desc ~= nil and desc ~= ""
		local Sub = label(Scroll, {
			Name = "PageDesc", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
			Text = desc or "", Font = F_R, TextSize = 14, TextXAlignment = LEFT,
			TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, LayoutOrder = 1, Visible = hasDesc,
		}, "dim")
		if hasDesc then trk(Sub, "Text", desc) end

		local Loose = Instance.new("Frame")
		Loose.Name = "Loose"
		Loose.Size = UDim2.new(1, 0, 0, 0)
		Loose.AutomaticSize = Enum.AutomaticSize.Y
		Loose.BorderSizePixel = 0
		Loose.LayoutOrder = 2
		Loose.Visible = false
		bind(Loose, "BackgroundColor3", "surface")
		corner(Loose, 12)
		stroke(Loose, "line", 1)
		Loose.Parent = Scroll
		local LL = Instance.new("UIListLayout")
		LL.SortOrder = Enum.SortOrder.LayoutOrder
		LL.Parent = Loose
		groupHook[Loose] = function(n) Loose.Visible = n > 0 end

		pageByLoose[Loose] = page
		page.Scroll, page.Loose, page.LooseLayout, page.Sub, page.Desc = Scroll, Loose, LL, Sub, desc

		function page.AddLoose(frame, key)
			table.insert(page.LooseEntries, {frame = frame, key = key})
		end

		function page.Filter(q)
			local n = 0
			for _, e in ipairs(page.LooseEntries) do
				if e.frame.Parent then
					local show = q == "" or string.find(e.key, q, 1, true) ~= nil
					e.frame.Visible = show
					if show then n += 1 end
				end
			end
			for _, s in ipairs(page.Sections) do
				if s.Frame.Parent then n += s.Filter(q) end
			end
			return n
		end

		return page
	end

	local function buildSection(page, o)
		local collapsed = o.Collapsed == true
		local rows = {}
		local card = {Name = o.Text}
		local hasDesc = o.Description ~= nil and o.Description ~= ""
		local searching, anyMatch, visRows = false, false, 0
		local titleKey = string.lower(o.Text .. " " .. (o.Description or ""))

		local Root = Instance.new("Frame")
		Root.Name = "Section"
		Root.Size = UDim2.new(1, 0, 0, 0)
		Root.AutomaticSize = Enum.AutomaticSize.Y
		Root.BorderSizePixel = 0
		Root.LayoutOrder = 10 + #page.Sections
		bind(Root, "BackgroundColor3", "surface")
		corner(Root, 12)
		local RStroke = stroke(Root, "line", 1)
		Root.Parent = page.Scroll

		local RL = Instance.new("UIListLayout")
		RL.SortOrder = Enum.SortOrder.LayoutOrder
		RL.Parent = Root

		local Head = Instance.new("TextButton")
		Head.Name = "Head"
		Head.Size = UDim2.new(1, 0, 0, 46)
		Head.BackgroundTransparency = 1
		Head.Text = ""
		Head.AutoButtonColor = false
		Head.LayoutOrder = 1
		Head.Parent = Root

		local Bar = Instance.new("Frame")
		Bar.Size = UDim2.new(0, 3, 0, 16)
		Bar.Position = UDim2.new(0, 12, 0.5, 0)
		Bar.AnchorPoint = Vector2.new(0, 0.5)
		Bar.BackgroundColor3 = T.white
		Bar.BorderSizePixel = 0
		corner(Bar, 2)
		grad(Bar, "acc", "acc2", 90)
		Bar.Parent = Head

		local textX = 26
		if o.Icon then
			local Img = Instance.new("ImageLabel")
			Img.Size = UDim2.new(0, 16, 0, 16)
			Img.Position = UDim2.new(0, 26, 0.5, 0)
			Img.AnchorPoint = Vector2.new(0, 0.5)
			Img.BackgroundTransparency = 1
			Img.Image = "rbxassetid://" .. tostring(o.Icon)
			bind(Img, "ImageColor3", "acc")
			Img.Parent = Head
			textX = 50
		end

		local TextBox = Instance.new("Frame")
		TextBox.Name = "Texts"
		TextBox.Size = UDim2.new(1, -(textX + 84), 0, 0)
		TextBox.AutomaticSize = Enum.AutomaticSize.Y
		TextBox.Position = UDim2.new(0, textX, 0.5, 0)
		TextBox.AnchorPoint = Vector2.new(0, 0.5)
		TextBox.BackgroundTransparency = 1
		TextBox.Parent = Head
		local TL = Instance.new("UIListLayout")
		TL.Padding = UDim.new(0, 1)
		TL.SortOrder = Enum.SortOrder.LayoutOrder
		TL.Parent = TextBox

		local CardTitle = label(TextBox, {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = o.Text,
			Font = F_B, TextSize = 16, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true, LayoutOrder = 1,
		}, "text")
		trk(CardTitle, "Text", o.Text)

		if hasDesc then
			local Sub = label(TextBox, {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = o.Description,
				Font = F_R, TextSize = 13, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true, LayoutOrder = 2,
			}, "dim")
			trk(Sub, "Text", o.Description)
		end

		local function fitHead()
			local h = math.max(46, TextBox.AbsoluteSize.Y + 22)
			if Head.Size.Y.Offset ~= h then
				Head.Size = UDim2.new(1, 0, 0, h)
			end
		end
		TextBox:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitHead)
		task.defer(fitHead)

		local Count = label(Head, {
			Size = UDim2.new(0, 26, 0, 18), Position = UDim2.new(1, -66, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
			Text = "0", Font = F_C, TextSize = 11, BackgroundTransparency = 0, Visible = false,
		}, "dim")
		bind(Count, "BackgroundColor3", "raised")
		corner(Count, 9)

		local Arrow = label(Head, {
			Size = UDim2.new(0, 22, 1, 0), Position = UDim2.new(1, -32, 0, 0), Text = ">",
			Font = F_B, TextSize = 18, Rotation = collapsed and 0 or 90,
		}, "acc")

		local HeadLine = Instance.new("Frame")
		HeadLine.Size = UDim2.new(1, 0, 0, 1)
		HeadLine.BorderSizePixel = 0
		HeadLine.LayoutOrder = 2
		HeadLine.Visible = false
		bind(HeadLine, "BackgroundColor3", "line")
		HeadLine.Parent = Root

		local Body = Instance.new("Frame")
		Body.Name = "Body"
		Body.Size = UDim2.new(1, 0, 0, 0)
		Body.AutomaticSize = Enum.AutomaticSize.Y
		Body.BackgroundTransparency = 1
		Body.BorderSizePixel = 0
		Body.LayoutOrder = 3
		Body.Visible = not collapsed
		Body.Parent = Root
		local BL = Instance.new("UIListLayout")
		BL.SortOrder = Enum.SortOrder.LayoutOrder
		BL.Parent = Body

		local function applyBody()
			local show = (not collapsed) or (searching and anyMatch)
			Body.Visible = show
			HeadLine.Visible = show and visRows > 0
		end
		groupHook[Body] = function(n)
			visRows = n
			Count.Text = tostring(n)
			Count.Visible = n > 0
			applyBody()
		end
		applyBody()

		local function setCollapsed(state)
			collapsed = state and true or false
			applyBody()
			smoothTween(Arrow, {Rotation = collapsed and 0 or 90}, 0.2)
		end
		Head.MouseButton1Click:Connect(function() setCollapsed(not collapsed) end)
		Head.MouseEnter:Connect(function() smoothTween(RStroke, {Color = T.accLine}, 0.15) end)
		Head.MouseLeave:Connect(function() smoothTween(RStroke, {Color = T.line}, 0.15) end)

		function card.AddRow(frame, key)
			table.insert(rows, {frame = frame, key = key})
		end
		function card.Filter(q)
			searching = q ~= ""
			local titleHit = searching and string.find(titleKey, q, 1, true) ~= nil
			local any = 0
			for _, e in ipairs(rows) do
				if e.frame.Parent then
					local show = (not searching) or titleHit or string.find(e.key, q, 1, true) ~= nil
					e.frame.Visible = show
					if show and searching then any += 1 end
				end
			end
			anyMatch = any > 0
			Root.Visible = (not searching) or titleHit or anyMatch
			applyBody()
			if not searching then return 0 end
			return titleHit and math.max(any, 1) or any
		end
		function card.IsCollapsed() return collapsed end

		card.Frame = Root
		card.Body = Body
		card.SetCollapsed = setCollapsed
		cardByBody[Body] = card
		table.insert(page.Sections, card)

		return Root, card
	end

	function BulbGui:_initConfigSystem(config)
		self._savedFlags = {}
		self._configSaving = toBool(config.ConfigSaving, true)
		local folderName = tostring(config.FolderName or "NovaConfigs")
		local fileName = tostring(config.FileName or "default.json")
		if self._configSaving and isfolder and makefolder then
			pcall(function()
				if not isfolder(folderName) then makefolder(folderName) end
			end)
		end
		local filePath = folderName .. "/" .. fileName

		function self:_saveConfig()
			if not BulbGui._configSaving or not writefile then return end
			local success, result = pcall(function()
				return writefile(filePath, HttpService:JSONEncode(BulbGui._savedFlags))
			end)
			if not success then
				warn("[HubGui] Failed to save config:", result)
			end
		end

		function self:_loadConfig()
			if not BulbGui._configSaving then return end
			if not (isfile and readfile) then return end
			local exists = false
			pcall(function() exists = isfile(filePath) end)
			if not exists then return end
			local success, result = pcall(function()
				return HttpService:JSONDecode(readfile(filePath))
			end)
			if success and type(result) == "table" then
				for key, value in pairs(result) do
					BulbGui._savedFlags[key] = value
				end
			else
				warn("[HubGui] Failed to load config:", result)
			end
		end

		self:_loadConfig()
	end

	function BulbGui:_calculateSize(config)
		local viewport = workspace.CurrentCamera.ViewportSize
		local desktop = viewport.Y > 1000 and viewport.X > 1000
		local winW, winH
		if typeof(config.Size) == "UDim2" then
			winW, winH = config.Size.X.Offset, config.Size.Y.Offset
		elseif desktop then
			winW, winH = 700, 500
		else
			winW, winH = math.min(viewport.X - 100, 700), math.min(viewport.Y - 60, 500)
		end
		local maxW, maxH = winW + P * 2, winH + P * 2
		local scale = toNum(config.InitialScale, desktop and 0.8 or 1)
		local initW, initH = math.floor(maxW * scale), math.floor(maxH * scale)
		self._maxSize = Vector2.new(maxW, maxH)
		self._initSize = Vector2.new(initW, initH)
		self._minSize = Vector2.new(math.min(300 + P * 2, initW), math.min(240 + P * 2, initH))
		return self._initSize
	end

	function BulbGui:_setBodyVisible(vis)
		local ui = self._ui
		if not ui then return end
		ui.TabBar.Visible = vis
		ui.DeckLine.Visible = vis
		self.Pages.Visible = vis
		ui.Footer.Visible = vis
	end

	function BulbGui:_updateLauncher()
		local ui = self._ui
		if not ui or not ui.Dot then return end
		smoothTween(ui.Dot, {BackgroundColor3 = self._open and T.ok or T.mute}, 0.2)
		ui.Pill.Visible = (not self._open) and (self._showStats ~= false)
	end

	function BulbGui:_hideWindow()
		local S = self.Shadow
		if not S or not S.Visible or self._animating then return end
		self._animating = true
		self._open = false
		self:_saveWindowState()
		self:_updateLauncher()
		local c = self:_launcherCenter()
		TweenService:Create(S, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0, c.X, 0, c.Y),
			ImageTransparency = 1,
		}):Play()
		task.delay(0.37, function()
			S.Visible = false
			S.ImageTransparency = 0.45
			self._animating = false
		end)
	end

	function BulbGui:_showWindow()
		local S = self.Shadow
		if not S or S.Visible or self._animating then return end
		self._animating = true
		self._open = true
		self:_updateLauncher()
		if self._minimized then
			self._minimized = false
			self.ResizeHandle.Visible = self._resizable ~= false
			self:_setBodyVisible(true)
		end
		local targetW, targetH = self:_savedSizeOrDefault()
		local viewport = workspace.CurrentCamera.ViewportSize
		local cx = math.floor((viewport.X - targetW) / 2)
		local cy = math.floor((viewport.Y - targetH) / 2)
		local c = self:_launcherCenter()
		S.Visible = true
		S.ImageTransparency = 1
		S.Size = UDim2.new(0, 0, 0, 0)
		S.Position = UDim2.new(0, c.X, 0, c.Y)
		TweenService:Create(S, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, targetW, 0, targetH),
			Position = UDim2.new(0, cx, 0, cy),
			ImageTransparency = 0.45,
		}):Play()
		task.delay(0.42, function()
			self._animating = false
			self:_applyLayout()
		end)
	end

	function BulbGui:_setMinimized(state)
		local S = self.Shadow
		if not S or self._animating or self._minimized == state then return end
		self._minimized = state
		local w = S.AbsoluteSize.X
		if state then
			self._restoreH = S.AbsoluteSize.Y
			self.ResizeHandle.Visible = false
			self:_setBodyVisible(false)
			smoothTween(S, {Size = UDim2.new(0, w, 0, HEAD_H + P * 2)}, 0.3)
		else
			smoothTween(S, {Size = UDim2.new(0, w, 0, self._restoreH or self._initSize.Y)}, 0.3)
			task.delay(0.3, function()
				if self._minimized then return end
				self.ResizeHandle.Visible = self._resizable ~= false
				self:_setBodyVisible(true)
			end)
		end
	end

	function BulbGui:_applyLayout()
		if self._animating or not self.Main then return end
		local w = self.Main.AbsoluteSize.X
		if w <= 0 then return end
		local u = self._ui

		local wide = w >= 500
		local brandW = wide and 150 or 30
		u.BrandText.Visible = wide
		u.Brand.Size = UDim2.new(0, brandW, 1, 0)
		local sx = 82 + brandW + 8
		u.SearchBar.Position = UDim2.new(0, sx, 0.5, 0)
		u.SearchBar.Size = UDim2.new(1, -(sx + 14), 0, 28)
		local hint = (w >= 560) and not UIS.TouchEnabled
		u.Hint.Visible = hint
		u.SearchBox.Size = UDim2.new(1, hint and -88 or -42, 1, 0)

		local narrow = w < 430
		self._narrow = narrow
		for _, e in ipairs(self._entries) do e.SetCompact(narrow) end

		u.Crumb.Size = UDim2.new(1, w >= 400 and -190 or -50, 1, 0)
		u.Stats.Visible = w >= 340
	end

	function BulbGui:_createShadow(ScreenGui, size)
		local Shadow = Instance.new("ImageLabel")
		Shadow.Name = "Shadow"
		Shadow.BackgroundTransparency = 1
		Shadow.Image = "rbxassetid://5554236805"
		Shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
		Shadow.ImageTransparency = 0.45
		Shadow.ScaleType = Enum.ScaleType.Slice
		Shadow.SliceCenter = Rect.new(23, 23, 277, 277)
		Shadow.Parent = ScreenGui
		local viewport = workspace.CurrentCamera.ViewportSize
		Shadow.Size = UDim2.new(0, size.X, 0, size.Y)
		Shadow.Position = UDim2.new(0, math.floor((viewport.X - size.X) / 2), 0, math.floor((viewport.Y - size.Y) / 2))
		return Shadow
	end

	function BulbGui:_createMainFrame(Shadow)
		local Main = Instance.new("Frame")
		Main.Name = "Main"
		Main.Size = UDim2.new(1, -P * 2, 1, -P * 2)
		Main.Position = UDim2.new(0.5, 0, 0.5, 0)
		Main.AnchorPoint = Vector2.new(0.5, 0.5)
		Main.BorderSizePixel = 0
		Main.Active = true
		Main.ClipsDescendants = true
		bind(Main, "BackgroundColor3", "surface")
		Main.Parent = Shadow
		corner(Main, 12)
		stroke(Main, "line", 1)
		return Main
	end

	function BulbGui:_createToggleButton(ScreenGui)
		local Btn = Instance.new("TextButton")
		Btn.Name = "ToggleBtn"
		Btn.Size = UDim2.new(0, 46, 0, 46)
		Btn.Position = UDim2.new(0, 16, 0, 64)
		Btn.Text = ""
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		Btn.ZIndex = 50
		Btn.BackgroundColor3 = T.white
		Btn.Parent = ScreenGui
		corner(Btn, 14)
		local Grad = grad(Btn, "acc", "acc2", 45)
		stroke(Btn, "accLine", 2)

		local Scale = Instance.new("UIScale")
		Scale.Parent = Btn

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 22, 0, 22)
		Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
		Icon.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://" .. tostring(self._launcherIcon or "10723434711")
		Icon.ZIndex = 51
		bind(Icon, "ImageColor3", "onAcc")
		Icon.Parent = Btn

		local Dot = Instance.new("Frame")
		Dot.Size = UDim2.new(0, 11, 0, 11)
		Dot.Position = UDim2.new(1, 2, 0, -2)
		Dot.AnchorPoint = Vector2.new(1, 0)
		Dot.BorderSizePixel = 0
		Dot.BackgroundColor3 = T.ok
		Dot.ZIndex = 52
		Dot.Parent = Btn
		corner(Dot, 6)
		stroke(Dot, "surface", 2)

		local Pill = Instance.new("Frame")
		Pill.Size = UDim2.new(0, 100, 0, 18)
		Pill.Position = UDim2.new(0.5, 0, 1, 8)
		Pill.AnchorPoint = Vector2.new(0.5, 0)
		Pill.BorderSizePixel = 0
		Pill.Visible = false
		Pill.ZIndex = 51
		bind(Pill, "BackgroundColor3", "surface")
		Pill.Parent = Btn
		corner(Pill, 9)
		stroke(Pill, "line", 1)
		local PillText = label(Pill, {
			Size = UDim2.new(1, 0, 1, 0), Text = "", Font = F_C, TextSize = 10, RichText = true, ZIndex = 52,
		}, "text")

		local ui = self._ui
		ui.Dot, ui.Pill, ui.PillText = Dot, Pill, PillText

		local hovering = false
		Btn.MouseButton1Click:Connect(function()
			if self._toggleMoved then
				self._toggleMoved = false
				return
			end
			self:_toggleWindow()
		end)
		Btn.MouseEnter:Connect(function()
			hovering = true
			smoothTween(Scale, {Scale = 1.08}, 0.15)
			smoothTween(Icon, {Rotation = 90}, 0.3)
			smoothTween(Grad, {Rotation = 225}, 0.4)
		end)
		Btn.MouseLeave:Connect(function()
			hovering = false
			smoothTween(Scale, {Scale = 1}, 0.15)
			smoothTween(Icon, {Rotation = 0}, 0.3)
			smoothTween(Grad, {Rotation = 45}, 0.4)
		end)
		Btn.MouseButton1Down:Connect(function() smoothTween(Scale, {Scale = 0.92}, 0.08) end)
		Btn.MouseButton1Up:Connect(function() smoothTween(Scale, {Scale = hovering and 1.08 or 1}, 0.12) end)

		local dragging = false
		local dragInput, dragStart, startPos
		Btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				self._toggleMoved = false
				dragStart = input.Position
				startPos = Btn.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		Btn.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		self:_conn(UIS.InputChanged, function(input)
			if input == dragInput and dragging then
				local delta = input.Position - dragStart
				if delta.Magnitude > 6 then self._toggleMoved = true end
				if self._toggleMoved then
					local vp = workspace.CurrentCamera.ViewportSize
					local nx = math.clamp(startPos.X.Offset + delta.X, 0, math.max(0, vp.X - 46))
					local ny = math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(0, vp.Y - 46))
					Btn.Position = UDim2.new(0, nx, 0, ny)
				end
			end
		end)
		return Btn
	end

	function BulbGui:_createNotifHolder(ScreenGui, position)
		local pos = string.lower(tostring(position or "bottomcenter"))
		local bottom = string.find(pos, "bottom", 1, true) ~= nil
		if not bottom and string.find(pos, "top", 1, true) == nil then bottom = true end
		local left = string.find(pos, "left", 1, true) ~= nil
		local right = string.find(pos, "right", 1, true) ~= nil
		local hAlign = left and 0 or (right and 1 or 0.5)

		local Holder = Instance.new("Frame")
		Holder.Name = "NotifHolder"
		Holder.Size = UDim2.new(0, 300, 1, -24)
		Holder.Position = UDim2.new(hAlign, left and 12 or (right and -12 or 0), bottom and 1 or 0, bottom and -12 or 12)
		Holder.AnchorPoint = Vector2.new(hAlign, bottom and 1 or 0)
		Holder.BackgroundTransparency = 1
		Holder.BorderSizePixel = 0
		Holder.ZIndex = 200
		Holder.Parent = ScreenGui

		local Layout = Instance.new("UIListLayout")
		Layout.Padding = UDim.new(0, 8)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.HorizontalAlignment = left and Enum.HorizontalAlignment.Left
			or (right and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Center)
		Layout.VerticalAlignment = bottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
		Layout.Parent = Holder
		return Holder
	end

	function BulbGui:_createResizeHandle(Shadow)
		local Handle = Instance.new("TextButton")
		Handle.Name = "ResizeHandle"
		Handle.Size = UDim2.new(0, 22, 0, 22)
		Handle.Position = UDim2.new(1, -P - 4, 1, -P - 4)
		Handle.AnchorPoint = Vector2.new(1, 1)
		Handle.BackgroundTransparency = 1
		Handle.BorderSizePixel = 0
		Handle.Text = ""
		Handle.AutoButtonColor = false
		Handle.ZIndex = 10
		Handle.Parent = Shadow

		local dots = {}
		for _, p in ipairs({{15, 15}, {9, 15}, {15, 9}, {3, 15}, {9, 9}, {15, 3}}) do
			local D = Instance.new("Frame")
			D.Size = UDim2.new(0, 3, 0, 3)
			D.Position = UDim2.new(0, p[1], 0, p[2])
			D.BorderSizePixel = 0
			D.ZIndex = 11
			bind(D, "BackgroundColor3", "mute")
			D.Parent = Handle
			corner(D, 2)
			dots[#dots + 1] = D
		end

		Handle.MouseEnter:Connect(function()
			for _, d in ipairs(dots) do smoothTween(d, {BackgroundColor3 = T.acc}, 0.15) end
			UIS.MouseIcon = "rbxasset://SystemCursors/SizeNWSE"
		end)
		Handle.MouseLeave:Connect(function()
			for _, d in ipairs(dots) do smoothTween(d, {BackgroundColor3 = T.mute}, 0.15) end
			UIS.MouseIcon = ""
		end)

		local resizing = false
		local startPos, startSize
		Handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				resizing = true
				startPos = input.Position
				startSize = Shadow.AbsoluteSize
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						resizing = false
						UIS.MouseIcon = ""
						if self._saveConfig then pcall(function() self:_saveConfig() end) end
					end
				end)
			end
		end)
		self:_conn(UIS.InputChanged, function(input)
			if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - startPos
				local minW, minH, maxW, maxH = self:_limits()
				local newWidth = math.clamp(startSize.X + delta.X, minW, maxW)
				local newHeight = math.clamp(startSize.Y + delta.Y, minH, maxH)
				Shadow.Size = UDim2.new(0, newWidth, 0, newHeight)
				if self._savedFlags then
					self._savedFlags["_WindowWidth"] = newWidth
					self._savedFlags["_WindowHeight"] = newHeight
				end
			end
		end)
		return Handle
	end

	function BulbGui:_registerNav(name, icon, page, order)
		local active = false
		local narrow = self._narrow == true

		local Btn = Instance.new("TextButton")
		Btn.Name = "Tab_" .. name
		Btn.Size = UDim2.new(0, 38, 0, 34)
		Btn.Text = ""
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		Btn.LayoutOrder = order
		Btn.BackgroundTransparency = 1
		bind(Btn, "BackgroundColor3", "tint")
		Btn.Parent = self.TabList
		corner(Btn, 9)

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 15, 0, 15)
		Icon.Position = UDim2.new(0, 12, 0.5, 0)
		Icon.AnchorPoint = Vector2.new(0, 0.5)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://" .. tostring(icon or 4483362458)
		bind(Icon, "ImageColor3", function() return active and T.acc or T.dim end)
		Icon.Parent = Btn

		local Label = label(Btn, {
			Size = UDim2.new(1, -40, 1, 0), Position = UDim2.new(0, 34, 0, 0), Text = name,
			Font = F_M, TextSize = 15, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, function() return active and T.acc or T.dim end)
		trk(Label, "Text", name)

		local Underline = Instance.new("Frame")
		Underline.Size = UDim2.new(1, -20, 0, 2)
		Underline.Position = UDim2.new(0.5, 0, 1, 0)
		Underline.AnchorPoint = Vector2.new(0.5, 1)
		Underline.BackgroundColor3 = T.white
		Underline.BackgroundTransparency = 1
		Underline.BorderSizePixel = 0
		corner(Underline, 1)
		grad(Underline, "acc", "acc2", 0)
		Underline.Parent = Btn

		local Badge = label(Btn, {
			Size = UDim2.new(0, 16, 0, 14), Position = UDim2.new(1, -1, 0, 0), AnchorPoint = Vector2.new(1, 0),
			Text = "", Font = F_C, TextSize = 10, BackgroundTransparency = 0, Visible = false, ZIndex = 3,
		}, "onAcc")
		bind(Badge, "BackgroundColor3", "acc")
		corner(Badge, 7)

		local entry = {Name = name, Page = page, Btn = Btn, Label = Label, Icon = Icon, Frame = page.Scroll}

		function entry.GetTitle() return Label.Text end

		function entry.UpdateWidth()
			local show = (not narrow) or active
			Label.Visible = show
			if show then
				Icon.Position = UDim2.new(0, 12, 0.5, 0)
				Icon.AnchorPoint = Vector2.new(0, 0.5)
			else
				Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
				Icon.AnchorPoint = Vector2.new(0.5, 0.5)
			end
			local w = show and math.min(math.ceil(measure(Label.Text, 15, F_B)) + 48, 200) or 38
			smoothTween(Btn, {Size = UDim2.new(0, w, 0, 34)}, 0.18)
		end

		function entry.SetActive(on)
			active = on and true or false
			smoothTween(Btn, {BackgroundTransparency = active and 0.55 or 1}, 0.2)
			smoothTween(Label, {TextColor3 = active and T.acc or T.dim}, 0.2)
			smoothTween(Icon, {ImageColor3 = active and T.acc or T.dim}, 0.2)
			smoothTween(Underline, {BackgroundTransparency = active and 0 or 1}, 0.2)
			Label.Font = active and F_B or F_M
			entry.UpdateWidth()
		end

		function entry.SetCompact(n)
			n = n and true or false
			if n == narrow then return end
			narrow = n
			entry.UpdateWidth()
		end

		function entry.SetBadge(n)
			if n and n > 0 then
				Badge.Text = tostring(n)
				Badge.Visible = true
			else
				Badge.Visible = false
			end
		end

		Btn.MouseEnter:Connect(function()
			if not active then smoothTween(Btn, {BackgroundTransparency = 0.8}, 0.12) end
		end)
		Btn.MouseLeave:Connect(function()
			if not active then smoothTween(Btn, {BackgroundTransparency = 1}, 0.12) end
		end)
		Label:GetPropertyChangedSignal("Text"):Connect(function()
			entry.UpdateWidth()
			if BulbGui._activeTab == entry then BulbGui:_refreshCrumb() end
		end)

		table.insert(self._entries, entry)
		entry.UpdateWidth()
		return entry
	end

	function BulbGui:_registerSettings(page, Btn, Ring)
		local entry = {Name = "Settings", Page = page, Btn = Btn, Frame = page.Scroll, IsSettings = true}
		local Label = Instance.new("TextLabel")
		Label.Visible = false
		Label.BackgroundTransparency = 1
		Label.Text = "Settings"
		Label.Parent = Btn
		trk(Label, "Text", "Settings")
		entry.Label = Label

		function entry.GetTitle() return Label.Text end
		function entry.SetActive(on)
			smoothTween(Ring, {Transparency = on and 0.1 or 1}, 0.2)
		end
		function entry.SetCompact() end
		function entry.SetBadge() end
		function entry.UpdateWidth() end

		Btn.MouseButton1Click:Connect(function()
			if BulbGui._activeTab == entry then
				local back = BulbGui._prevTab
				if back and back ~= entry and not back.Removed and back.Btn and back.Btn.Parent then
					BulbGui:_selectTab(back)
				elseif BulbGui.Tabs[1] then
					BulbGui:_selectTab(BulbGui.Tabs[1])
				end
			else
				BulbGui:_selectTab(entry)
			end
		end)
		Label:GetPropertyChangedSignal("Text"):Connect(function()
			if BulbGui._activeTab == entry then BulbGui:_refreshCrumb() end
		end)

		table.insert(self._entries, entry)
		return entry
	end

	function BulbGui:_refreshCrumb()
		local c = self._ui and self._ui.Crumb
		if not c then return end
		local e = self._activeTab
		c.Text = (self._brandName or "") .. "  >  " .. (e and e.GetTitle() or "")
	end

	function BulbGui:_scrollToTab(entry)
		local list = self.TabList
		local btn = entry and entry.Btn
		if entry == nil or entry.IsSettings or not (list and btn and btn.Parent) then return end
		task.defer(function()
			if not (btn.Parent and list.Parent) then return end
			local cp = list.CanvasPosition.X
			local left = btn.AbsolutePosition.X - list.AbsolutePosition.X + cp
			local right = left + btn.AbsoluteSize.X
			local view = list.AbsoluteSize.X
			if left < cp + 8 then
				smoothTween(list, {CanvasPosition = Vector2.new(math.max(0, left - 12), 0)}, 0.2)
			elseif right > cp + view - 8 then
				smoothTween(list, {CanvasPosition = Vector2.new(math.max(0, right - view + 12), 0)}, 0.2)
			end
		end)
	end

	function BulbGui:_selectTab(entry)
		if not entry or not self._entries then return end
		local changed = self._activeTab ~= entry
		if changed and self._activeTab then self._prevTab = self._activeTab end
		self._activeTab = entry
		for _, e in ipairs(self._entries) do
			local on = e == entry
			e.SetActive(on)
			if on then
				e.Page.Scroll.Visible = true
				if changed then
					e.Page.Scroll.Position = UDim2.new(0, 14, 0, 0)
					smoothTween(e.Page.Scroll, {Position = UDim2.new(0, 0, 0, 0)}, 0.25)
				end
				e.Page.Filter(self._query or "")
			else
				e.Page.Scroll.Visible = false
			end
		end
		self:_refreshCrumb()
		self:_scrollToTab(entry)
	end

	function BulbGui:_search(q)
		q = string.lower(q or "")
		self._query = q
		local counts = {}
		for _, e in ipairs(self._entries) do
			counts[e] = e.Page.Filter(q)
			e.SetBadge(q ~= "" and counts[e] or nil)
		end
		if q ~= "" and self._activeTab and counts[self._activeTab] == 0 then
			for _, e in ipairs(self._entries) do
				if counts[e] > 0 then
					self:_selectTab(e)
					break
				end
			end
		end
	end

	function BulbGui:_buildHeader(Main, config)
		local ui = self._ui

		local Glow = Instance.new("Frame")
		Glow.Name = "AccentLine"
		Glow.Size = UDim2.new(1, -32, 0, 2)
		Glow.Position = UDim2.new(0, 16, 0, 0)
		Glow.BackgroundColor3 = T.white
		Glow.BorderSizePixel = 0
		Glow.ZIndex = 6
		corner(Glow, 1)
		grad(Glow, "acc", "acc2", 0)
		Glow.Parent = Main

		local Header = Instance.new("Frame")
		Header.Name = "Header"
		Header.Size = UDim2.new(1, 0, 0, HEAD_H)
		Header.BackgroundTransparency = 1
		Header.Parent = Main
		ui.Header = Header

		local function dot(nm, x, color, glyph, size)
			local D = Instance.new("TextButton")
			D.Name = nm
			D.Size = UDim2.new(0, 14, 0, 14)
			D.Position = UDim2.new(0, 14 + x, 0.5, 0)
			D.AnchorPoint = Vector2.new(0, 0.5)
			D.Text = glyph
			D.TextTransparency = 1
			D.TextSize = size or 12
			D.Font = F_B
			D.TextColor3 = Color3.fromRGB(40, 24, 24)
			D.AutoButtonColor = false
			D.BorderSizePixel = 0
			if typeof(color) == "Color3" then
				D.BackgroundColor3 = color
			else
				bind(D, "BackgroundColor3", color)
			end
			D.Parent = Header
			corner(D, 7)
			local ring = stroke(D, "text", 2, 1)
			D.MouseEnter:Connect(function() smoothTween(D, {TextTransparency = 0.05}, 0.12) end)
			D.MouseLeave:Connect(function() smoothTween(D, {TextTransparency = 1}, 0.12) end)
			return D, ring
		end
		local CloseDot = dot("Close", 0, Color3.fromRGB(255, 95, 87), "x", 12)
		local MinDot = dot("Minimize", 20, Color3.fromRGB(254, 188, 46), "-", 14)
		local SetDot, SetRing = dot("Settings", 40, "acc", "⚙", 11)

		local Brand = Instance.new("Frame")
		Brand.Name = "Brand"
		Brand.Size = UDim2.new(0, 150, 1, 0)
		Brand.Position = UDim2.new(0, 82, 0, 0)
		Brand.BackgroundTransparency = 1
		Brand.Parent = Header

		local Chip = Instance.new("Frame")
		Chip.Size = UDim2.new(0, 28, 0, 28)
		Chip.Position = UDim2.new(0, 0, 0.5, 0)
		Chip.AnchorPoint = Vector2.new(0, 0.5)
		Chip.BackgroundColor3 = T.white
		Chip.BorderSizePixel = 0
		Chip.Parent = Brand
		corner(Chip, 9)
		grad(Chip, "acc", "acc2", 45)
		local BIcon = Instance.new("ImageLabel")
		BIcon.Size = UDim2.new(0, 15, 0, 15)
		BIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
		BIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		BIcon.BackgroundTransparency = 1
		BIcon.Image = "rbxassetid://" .. tostring(config.Icon or "10723434711")
		bind(BIcon, "ImageColor3", "onAcc")
		BIcon.Parent = Chip

		local BrandText = Instance.new("Frame")
		BrandText.Size = UDim2.new(1, -36, 1, 0)
		BrandText.Position = UDim2.new(0, 36, 0, 0)
		BrandText.BackgroundTransparency = 1
		BrandText.Parent = Brand
		label(BrandText, {
			Size = UDim2.new(1, -4, 0, 18), Position = UDim2.new(0, 0, 0, 6), Text = self._brandName,
			Font = F_B, TextSize = 17, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		local badgeText = tostring(config.Badge or ("v" .. TVersion))
		if config.Subtitle then badgeText = badgeText .. " · " .. tostring(config.Subtitle) end
		label(BrandText, {
			Size = UDim2.new(1, -4, 0, 12), Position = UDim2.new(0, 0, 0, 25), Text = badgeText,
			Font = F_C, TextSize = 10, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "acc")

		local SearchBar = Instance.new("Frame")
		SearchBar.Name = "SearchBar"
		SearchBar.Size = UDim2.new(1, -250, 0, 28)
		SearchBar.Position = UDim2.new(0, 240, 0.5, 0)
		SearchBar.AnchorPoint = Vector2.new(0, 0.5)
		SearchBar.BorderSizePixel = 0
		SearchBar.Visible = self._searchEnabled
		bind(SearchBar, "BackgroundColor3", "raised")
		SearchBar.Parent = Header
		corner(SearchBar, 14)
		local SStroke = stroke(SearchBar, "line", 1)

		local Ring = Instance.new("Frame")
		Ring.Size = UDim2.new(0, 10, 0, 10)
		Ring.Position = UDim2.new(0, 12, 0.5, -6)
		Ring.BackgroundTransparency = 1
		Ring.Parent = SearchBar
		corner(Ring, 5)
		stroke(Ring, "acc", 1.5)
		local SHandle = Instance.new("Frame")
		SHandle.Size = UDim2.new(0, 5, 0, 2)
		SHandle.Position = UDim2.new(0, 20, 0.5, 5)
		SHandle.Rotation = 45
		SHandle.BorderSizePixel = 0
		bind(SHandle, "BackgroundColor3", "acc")
		SHandle.Parent = SearchBar

		local SearchBox = Instance.new("TextBox")
		SearchBox.Size = UDim2.new(1, -88, 1, 0)
		SearchBox.Position = UDim2.new(0, 34, 0, 0)
		SearchBox.BackgroundTransparency = 1
		SearchBox.Text = ""
		SearchBox.PlaceholderText = "Search..."
		SearchBox.ClearTextOnFocus = false
		SearchBox.Font = F_R
		SearchBox.TextSize = 15
		SearchBox.TextXAlignment = LEFT
		bind(SearchBox, "TextColor3", "text")
		bind(SearchBox, "PlaceholderColor3", "mute")
		SearchBox.Parent = SearchBar
		SearchBox.Focused:Connect(function() smoothTween(SStroke, {Color = T.acc}, 0.15) end)
		SearchBox.FocusLost:Connect(function() smoothTween(SStroke, {Color = T.line}, 0.15) end)
		SearchBox:GetPropertyChangedSignal("Text"):Connect(function() self:_search(SearchBox.Text) end)

		local Hint = label(SearchBar, {
			Size = UDim2.new(0, 44, 0, 18), Position = UDim2.new(1, -8, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
			Text = "Ctrl K", Font = F_C, TextSize = 10, BackgroundTransparency = 0,
		}, "dim")
		bind(Hint, "BackgroundColor3", "surface")
		corner(Hint, 6)

		ui.Brand, ui.BrandText = Brand, BrandText
		ui.SearchBar, ui.SearchBox, ui.Hint = SearchBar, SearchBox, Hint
		return CloseDot, MinDot, SetDot, SetRing
	end

	function BulbGui:_buildTabs(Main)
		local ui = self._ui

		local TabBar = Instance.new("Frame")
		TabBar.Name = "TabBar"
		TabBar.Size = UDim2.new(1, 0, 0, TAB_H)
		TabBar.Position = UDim2.new(0, 0, 0, HEAD_H)
		TabBar.BackgroundTransparency = 1
		TabBar.Parent = Main

		local TabList = Instance.new("ScrollingFrame")
		TabList.Name = "TabList"
		TabList.Size = UDim2.new(1, 0, 1, 0)
		TabList.BackgroundTransparency = 1
		TabList.BorderSizePixel = 0
		TabList.ScrollBarThickness = 0
		TabList.ScrollingDirection = Enum.ScrollingDirection.X
		TabList.CanvasSize = UDim2.new(0, 0, 0, 0)
		TabList.AutomaticCanvasSize = Enum.AutomaticSize.X
		TabList.Parent = TabBar
		local TL = Instance.new("UIListLayout")
		TL.FillDirection = Enum.FillDirection.Horizontal
		TL.VerticalAlignment = Enum.VerticalAlignment.Center
		TL.Padding = UDim.new(0, 4)
		TL.SortOrder = Enum.SortOrder.LayoutOrder
		TL.Parent = TabList
		local TP = Instance.new("UIPadding")
		TP.PaddingLeft = UDim.new(0, 12)
		TP.PaddingRight = UDim.new(0, 12)
		TP.Parent = TabList

		local DeckLine = Instance.new("Frame")
		DeckLine.Name = "DeckLine"
		DeckLine.Size = UDim2.new(1, 0, 0, 1)
		DeckLine.Position = UDim2.new(0, 0, 0, DECK_H - 1)
		DeckLine.BorderSizePixel = 0
		bind(DeckLine, "BackgroundColor3", "line")
		DeckLine.Parent = Main

		local Pages = Instance.new("Frame")
		Pages.Name = "Pages"
		Pages.Size = UDim2.new(1, 0, 1, -(DECK_H + FOOT_H))
		Pages.Position = UDim2.new(0, 0, 0, DECK_H)
		Pages.BorderSizePixel = 0
		Pages.ClipsDescendants = true
		bind(Pages, "BackgroundColor3", "bg")
		Pages.Parent = Main

		ui.TabBar, ui.DeckLine = TabBar, DeckLine
		return TabList, Pages
	end

	function BulbGui:_buildFooter(Main)
		local ui = self._ui

		local Footer = Instance.new("Frame")
		Footer.Name = "Footer"
		Footer.Size = UDim2.new(1, 0, 0, FOOT_H)
		Footer.Position = UDim2.new(0, 0, 1, -FOOT_H)
		Footer.BackgroundTransparency = 1
		Footer.Parent = Main

		local FootLine = Instance.new("Frame")
		FootLine.Size = UDim2.new(1, 0, 0, 1)
		FootLine.BorderSizePixel = 0
		bind(FootLine, "BackgroundColor3", "line")
		FootLine.Parent = Footer

		local Crumb = label(Footer, {
			Name = "Crumb", Size = UDim2.new(1, -190, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = "",
			Font = F_C, TextSize = 11, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "dim")

		local StatsText = label(Footer, {
			Name = "Stats", Size = UDim2.new(0, 150, 1, 0), Position = UDim2.new(1, -36, 0, 0), AnchorPoint = Vector2.new(1, 0),
			Text = "", Font = F_C, TextSize = 11, RichText = true, TextXAlignment = Enum.TextXAlignment.Right,
		}, "text")

		ui.Footer, ui.Crumb, ui.Stats = Footer, Crumb, StatsText
		return Footer
	end

	function BulbGui:_buildSettings(config)
		local toggleKey = config.ToggleKey
		if typeof(toggleKey) ~= "EnumItem" then toggleKey = Enum.KeyCode.RightShift end

		local gameName = "Unknown"
		pcall(function()
			gameName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
		end)
		self:CreateSettingsParagraph({
			Title = "Information",
			Compact = true,
			NoTranslate = true,
			Content = {
				{Name = "HubGui Version", Value = tostring(TVersion), Type = "text"},
				{Name = "Style", Value = STYLE_NAME, Type = "text"},
				{Name = "GUI Version", Value = tostring(GUI_VERSION), Type = "text"},
				{Name = "Active Version", Value = tostring(self._version), Type = "text"},
				{Name = "Current User", Value = Players.LocalPlayer.Name, Type = "text"},
				{Name = "Game", Value = gameName, Type = "text"},
			},
		})

		self:CreateSettingsDropdown({
			Name = "Language",
			Description = "Select the interface language",
			Options = LANG_LIST,
			CurrentOption = currentLang,
			Flag = "_Language",
			Callback = function(opt)
				if type(opt) == "string" then BulbGui:SetLanguage(opt) end
			end
		})

		local themeNames = {}
		for _, def in ipairs(THEMES) do table.insert(themeNames, def.Name) end
		self:CreateSettingsDropdown({
			Name = "Theme",
			Description = "Switch the interface color skin",
			Options = themeNames,
			CurrentOption = self._themeName,
			Flag = "_Theme",
			Callback = function(opt)
				if type(opt) == "string" then BulbGui:SetTheme(opt) end
			end
		})
		self:CreateSettingsKeybind({
			Name = "UI Toggle Key",
			Description = "Show or hide the window",
			CurrentKeybind = toggleKey,
			Flag = "_ToggleKey",
			Callback = function() BulbGui:_toggleWindow() end
		})
	end

	function BulbGui:_startLoops(Shadow)
		local ui = self._ui
		local frames, acc = 0, 0
		self:_conn(RunService.RenderStepped, function(dt)
			frames += 1
			acc += dt
			if acc >= 0.5 then
				local fps = math.floor(frames / acc + 0.5)
				frames, acc = 0, 0
				local ping = 0
				pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
				self._fps, self._ping = fps, ping
				local fc = fps >= 50 and T.ok or (fps >= 30 and T.warn or T.red)
				local pc = ping <= 0 and T.mute or (ping < 100 and T.ok or (ping < 180 and T.warn or T.red))
				local msText = ping > 0 and (ping .. "ms") or "--"
				local rich = string.format(
					'<font color="#%s">%d fps</font>  <font color="#%s">%s</font>',
					fc:ToHex(), fps, pc:ToHex(), msText
				)
				if Shadow.Visible and ui.Stats.Visible then
					ui.Stats.Text = rich
				end
				if ui.PillText and ui.Pill.Visible then
					ui.PillText.Text = rich
				end
			end
		end)

		self:_conn(UIS.InputBegan, function(input)
			if self._searchEnabled and input.KeyCode == Enum.KeyCode.K
				and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
				if Shadow.Visible then
					task.defer(function()
						ui.SearchBox:CaptureFocus()
						ui.SearchBox.Text = self._query or ""
					end)
				end
			end
		end)
	end

	function BulbGui:Init(config)
		if type(config) == "string" then
			config = {Name = config}
		elseif type(config) ~= "table" then
			config = {}
		end
		if CoreGui:FindFirstChild("HubGui") then
			CoreGui.HubGui:Destroy()
		end
		if self._conns then
			for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
		end
		self._conns = {}
		table.clear(bindings)
		self:_initConfigSystem(config)

		local savedLang = normalizeLang(config.Language or self._savedFlags["_Language"])
		self._savedFlags["_Language"] = savedLang
		currentLang = savedLang
		self._lang = savedLang
		translatables = {}
		table.clear(transQueue)
		transWorking = false
		transBackoff = 0
		transEmail = config.TranslateEmail and tostring(config.TranslateEmail) or nil
		transSource = "Autodetect"
		if type(config.SourceLanguage) == "string" and config.SourceLanguage ~= "" then
			local sl = normalizeLang(config.SourceLanguage)
			if LANG_CODES[sl] and LANG_CODES[sl] ~= "" then
				transSource = LANG_CODES[sl]
			elseif string.lower(config.SourceLanguage) ~= "autodetect" and #config.SourceLanguage <= 5 then
				transSource = string.lower(config.SourceLanguage)
			end
		end
		local savedCache = self._savedFlags["_TransCache"]
		transCache = type(savedCache) == "table" and savedCache or {}
		transDirty = false

		local reqVer = toNum(config.Version, nil)
		local ver = GUI_VERSION
		if reqVer ~= nil and reqVer == reqVer then
			ver = math.max(0, math.floor(reqVer))
			if ver > GUI_VERSION then
				warn("[HubGui] Version " .. ver .. " exceeds GUI version " .. GUI_VERSION .. ", using " .. GUI_VERSION .. " instead.")
				ver = GUI_VERSION
			end
		end
		self._version = ver
		self._gate = false

		local themeDef = findTheme(config.Theme or self._savedFlags["_Theme"])
		setPalette(themeDef)
		self._themeName = themeDef.Name
		self._savedFlags["_Theme"] = themeDef.Name

		self._holdDelete = toBool(config.HoldToDelete, true)
		self._holdTime = math.max(0.2, toNum(config.HoldDeleteTime, 0.8))
		self._resizable = toBool(config.Resizable, true)
		self._searchEnabled = toBool(config.Search, true)
		self._defaultTab = config.DefaultTab
		self._launcherIcon = config.Icon

		self._entries, self._activeTab, self._prevTab, self._query = {}, nil, nil, ""
		self._minimized, self._animating, self._narrow = false, false, false
		self._open = true
		self._lastTab = nil
		self._showStats = config.ShowStats ~= false
		self._fps, self._ping = 0, 0
		self.Tabs = {}
		self.ActiveNotifs = {}

		local name = tostring(config.Name or "NovaGui")
		self._brandName = name
		self:_showLoadNotification(config, name)
		local size = self:_calculateSize(config)
		local ScreenGui = self:_createScreenGui()
		local Shadow = self:_createShadow(ScreenGui, size)

		do
			local viewport = workspace.CurrentCamera.ViewportSize
			local w, h = self:_savedSizeOrDefault()
			Shadow.Size = UDim2.new(0, w, 0, h)
			Shadow.Position = UDim2.new(0, math.floor((viewport.X - w) / 2), 0, math.floor((viewport.Y - h) / 2))
		end

		local Main = self:_createMainFrame(Shadow)
		self._ui = {}
		local ui = self._ui

		local CloseDot, MinDot, SetDot, SetRing = self:_buildHeader(Main, config)
		local TabList, Pages = self:_buildTabs(Main)
		local Footer = self:_buildFooter(Main)

		self.ScreenGui = ScreenGui
		self.Main = Main
		self.Shadow = Shadow
		self.Pages = Pages
		self.Content = Pages
		self.TabList = TabList
		self.TabScroll = TabList
		self.NavList = TabList

		CloseDot.MouseButton1Click:Connect(function() self:_hideWindow() end)
		MinDot.MouseButton1Click:Connect(function() self:_setMinimized(not self._minimized) end)

		local ToggleBtn = self:_createToggleButton(ScreenGui)
		ToggleBtn.Visible = toBool(config.ToggleButton, true)
		if typeof(config.ToggleButtonPosition) == "UDim2" then
			ToggleBtn.Position = config.ToggleButtonPosition
		end
		self.ToggleBtn = ToggleBtn
		if toBool(config.Draggable, true) then
			self:_setupDraggableWindow({ui.Header, Footer}, Shadow)
		end
		local ResizeHandle = self:_createResizeHandle(Shadow)
		ResizeHandle.Visible = self._resizable
		self.ResizeHandle = ResizeHandle
		self.SearchBox = ui.SearchBox
		self.NotifHolder = self:_createNotifHolder(ScreenGui, config.NotifyPosition)

		self:_conn(Main:GetPropertyChangedSignal("AbsoluteSize"), function() self:_applyLayout() end)
		self:_startLoops(Shadow)

		local SettingsPage = buildPage(Pages, "Settings", "Manage theme, shortcuts and interface preferences.")
		self.SettingsContent = SettingsPage.Loose
		self.SettingsEntry = self:_registerSettings(SettingsPage, SetDot, SetRing)
		self.SettingsBtn = SetDot

		self:_buildSettings(config)

		if toBool(config.StartHidden, false) then
			self._open = false
			Shadow.Visible = false
		end

		self:_updateLauncher()
		task.defer(function() self:_applyLayout() end)
		self._gate = true
		return self
	end

	function BulbGui:SetTheme(name)
		local def = findTheme(name)
		self._themeName = def.Name
		applyPalette(def, true)
		if self._savedFlags then
			self._savedFlags["_Theme"] = def.Name
			if self._saveConfig then pcall(function() self:_saveConfig() end) end
		end
	end

	function BulbGui:Destroy()
		if BulbGui._conns then
			for _, c in ipairs(BulbGui._conns) do pcall(function() c:Disconnect() end) end
		end
		BulbGui._conns = {}
		table.clear(bindings)
		clearQueue()
		translatables = {}
		if BulbGui.ScreenGui then pcall(function() BulbGui.ScreenGui:Destroy() end) end
		BulbGui.ScreenGui, BulbGui.Main, BulbGui.Shadow, BulbGui.NotifHolder = nil, nil, nil, nil
		BulbGui.Tabs, BulbGui._entries, BulbGui._lastTab, BulbGui.Pages = {}, {}, nil, nil
	end

	function BulbGui:Notify(config)
		config = config or {}
		if type(config) == "string" then config = {Content = config} end
		if config.Title and not config.Content then
			config.Content = config.Title
			config.Title = nil
		end
		local title = toStr(config.Title, "Notification")
		local content = toStr(config.Content, "This is a notification")
		local duration = toNum(config.Duration, 3)
		local image = toStr(config.Image, "10723434711")
		if not self.NotifHolder or not alive(self.NotifHolder) then return end

		local list = BulbGui.ActiveNotifs
		list.n = (list.n or 0) + 1
		local id = list.n
		table.insert(list, id)

		local Notif = Instance.new("Frame")
		Notif.Name = "Notif_" .. id
		Notif.Size = UDim2.new(1, 0, 0, 0)
		Notif.AutomaticSize = Enum.AutomaticSize.Y
		Notif.BorderSizePixel = 0
		Notif.LayoutOrder = id
		Notif.ZIndex = 200
		bind(Notif, "BackgroundColor3", "raised")
		Notif.Parent = self.NotifHolder
		corner(Notif, 16)
		stroke(Notif, "accLine", 1)

		local Scale = Instance.new("UIScale")
		Scale.Scale = 0.8
		Scale.Parent = Notif
		TweenService:Create(Scale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

		local NPad = Instance.new("UIPadding")
		NPad.PaddingLeft = UDim.new(0, 12)
		NPad.PaddingRight = UDim.new(0, 14)
		NPad.PaddingTop = UDim.new(0, 12)
		NPad.PaddingBottom = UDim.new(0, 10)
		NPad.Parent = Notif

		local NLayout = Instance.new("UIListLayout")
		NLayout.Padding = UDim.new(0, 8)
		NLayout.SortOrder = Enum.SortOrder.LayoutOrder
		NLayout.Parent = Notif

		local Row = Instance.new("Frame")
		Row.Size = UDim2.new(1, 0, 0, 0)
		Row.AutomaticSize = Enum.AutomaticSize.Y
		Row.BackgroundTransparency = 1
		Row.LayoutOrder = 1
		Row.Parent = Notif
		local RL = Instance.new("UIListLayout")
		RL.FillDirection = Enum.FillDirection.Horizontal
		RL.Padding = UDim.new(0, 10)
		RL.SortOrder = Enum.SortOrder.LayoutOrder
		RL.Parent = Row

		local Circle = Instance.new("Frame")
		Circle.Size = UDim2.new(0, 28, 0, 28)
		Circle.BackgroundColor3 = T.white
		Circle.BorderSizePixel = 0
		Circle.LayoutOrder = 1
		Circle.Parent = Row
		corner(Circle, 14)
		grad(Circle, "acc", "acc2", 45)
		local NIcon = Instance.new("ImageLabel")
		NIcon.Size = UDim2.new(0, 14, 0, 14)
		NIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
		NIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		NIcon.BackgroundTransparency = 1
		NIcon.Image = "rbxassetid://" .. image
		bind(NIcon, "ImageColor3", "onAcc")
		NIcon.Parent = Circle

		local TextCol = Instance.new("Frame")
		TextCol.Size = UDim2.new(1, -38, 0, 0)
		TextCol.AutomaticSize = Enum.AutomaticSize.Y
		TextCol.BackgroundTransparency = 1
		TextCol.LayoutOrder = 2
		TextCol.Parent = Row
		local TCL = Instance.new("UIListLayout")
		TCL.Padding = UDim.new(0, 2)
		TCL.SortOrder = Enum.SortOrder.LayoutOrder
		TCL.Parent = TextCol

		local NTitleLbl = label(TextCol, {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = title, Font = F_B,
			TextSize = 16, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
			LayoutOrder = 1,
		}, "text")
		trk(NTitleLbl, "Text", title)

		local NContentLbl = label(TextCol, {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = content, Font = F_R,
			TextSize = 14, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
			LayoutOrder = 2,
		}, "dim")
		trk(NContentLbl, "Text", content)

		local ProgressBg = Instance.new("Frame")
		ProgressBg.Size = UDim2.new(1, 0, 0, 3)
		ProgressBg.BorderSizePixel = 0
		ProgressBg.LayoutOrder = 2
		bind(ProgressBg, "BackgroundColor3", "line")
		ProgressBg.Parent = Notif
		corner(ProgressBg, 2)

		local ProgressFill = Instance.new("Frame")
		ProgressFill.Size = UDim2.new(1, 0, 1, 0)
		ProgressFill.BackgroundColor3 = T.white
		ProgressFill.BorderSizePixel = 0
		ProgressFill.Parent = ProgressBg
		corner(ProgressFill, 2)
		grad(ProgressFill, "acc", "acc2", 0)
		TweenService:Create(ProgressFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 1, 0)}):Play()

		task.delay(duration, function()
			pcall(function()
				TweenService:Create(Scale, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0}):Play()
			end)
			task.wait(0.22)
			pcall(function() Notif:Destroy() end)
			local idx = table.find(list, id)
			if idx then table.remove(list, idx) end
		end)
	end

	function BulbGui:ConfirmationAction(config)
		config = config or {}
		if not self.ScreenGui or not alive(self.ScreenGui) then return end
		local title = tl(toStr(config.Title, "Confirmation"))
		local message = tl(toStr(config.Message, "Are you sure?"))
		local confirmText = tl(toStr(config.ConfirmText, "Yes"))
		local cancelText = tl(toStr(config.CancelText, "No"))
		local onConfirm = toFn(config.OnConfirm)
		local onCancel = toFn(config.OnCancel)
		local single = config.Single == true

		local Overlay = Instance.new("Frame")
		Overlay.Size = UDim2.new(1, 0, 1, 0)
		Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		Overlay.BackgroundTransparency = 1
		Overlay.BorderSizePixel = 0
		Overlay.ZIndex = 100
		Overlay.Active = true
		Overlay.Parent = self.ScreenGui
		smoothTween(Overlay, {BackgroundTransparency = 0.5}, 0.2)

		local dialogW = 320
		local okSize, msgSize = pcall(function()
			return TextService:GetTextSize(message, 14, F_R, Vector2.new(dialogW - 44, 1000))
		end)
		if not okSize then msgSize = Vector2.new(dialogW - 44, 40) end
		local msgY = 24 + 44 + 12 + 22 + 6
		local btnY = msgY + msgSize.Y + 20
		local dialogH = btnY + 38 + 20

		local Dialog = Instance.new("Frame")
		Dialog.Size = UDim2.new(0, dialogW, 0, dialogH)
		Dialog.Position = UDim2.new(0.5, 0, 0.5, 0)
		Dialog.AnchorPoint = Vector2.new(0.5, 0.5)
		Dialog.BorderSizePixel = 0
		Dialog.ZIndex = 101
		bind(Dialog, "BackgroundColor3", "surface")
		Dialog.Parent = Overlay
		corner(Dialog, 18)
		stroke(Dialog, "accLine", 1)

		local DScale = Instance.new("UIScale")
		DScale.Scale = 0.8
		DScale.Parent = Dialog
		TweenService:Create(DScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

		local IconCircle = Instance.new("Frame")
		IconCircle.Size = UDim2.new(0, 44, 0, 44)
		IconCircle.Position = UDim2.new(0.5, 0, 0, 24)
		IconCircle.AnchorPoint = Vector2.new(0.5, 0)
		IconCircle.BackgroundColor3 = T.white
		IconCircle.BorderSizePixel = 0
		IconCircle.ZIndex = 102
		IconCircle.Parent = Dialog
		corner(IconCircle, 22)
		grad(IconCircle, "acc", "acc2", 45)
		label(IconCircle, {
			Size = UDim2.new(1, 0, 1, 0), Text = single and "!" or "?", Font = F_B, TextSize = 26, ZIndex = 103,
		}, "onAcc")

		label(Dialog, {
			Size = UDim2.new(1, -40, 0, 22), Position = UDim2.new(0, 20, 0, 24 + 44 + 12), Text = title, Font = F_B,
			TextSize = 19, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 102,
		}, "text")

		label(Dialog, {
			Size = UDim2.new(1, -44, 0, msgSize.Y), Position = UDim2.new(0, 22, 0, msgY), Text = message, Font = F_R,
			TextSize = 14, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 102,
		}, "dim")

		local ButtonContainer = Instance.new("Frame")
		ButtonContainer.Size = UDim2.new(1, -40, 0, 38)
		ButtonContainer.Position = UDim2.new(0, 20, 0, btnY)
		ButtonContainer.BackgroundTransparency = 1
		ButtonContainer.ZIndex = 102
		ButtonContainer.Parent = Dialog

		local ButtonLayout = Instance.new("UIListLayout")
		ButtonLayout.FillDirection = Enum.FillDirection.Horizontal
		ButtonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		ButtonLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ButtonLayout.Padding = UDim.new(0, 10)
		ButtonLayout.Parent = ButtonContainer

		local function makeBtn(text, bgSrc, hoverSrc, txtSrc, order, full)
			local B = Instance.new("TextButton")
			B.Size = full and UDim2.new(1, 0, 1, 0) or UDim2.new(0.5, -5, 1, 0)
			B.Text = text
			B.Font = F_B
			B.TextSize = 16
			B.TextTruncate = Enum.TextTruncate.AtEnd
			B.AutoButtonColor = false
			B.BorderSizePixel = 0
			B.LayoutOrder = order
			B.ZIndex = 102
			bind(B, "BackgroundColor3", bgSrc)
			bind(B, "TextColor3", txtSrc)
			B.Parent = ButtonContainer
			corner(B, 11)
			B.MouseEnter:Connect(function() smoothTween(B, {BackgroundColor3 = hoverSrc()}, 0.15) end)
			B.MouseLeave:Connect(function() smoothTween(B, {BackgroundColor3 = bgSrc()}, 0.15) end)
			return B
		end

		local CancelBtn, ConfirmBtn
		if single then
			ConfirmBtn = makeBtn(confirmText, function() return T.acc end, function() return T.accDark end, "onAcc", 1, true)
		else
			CancelBtn = makeBtn(cancelText, function() return T.raised end, function() return T.accSoft end, "text", 0, false)
			ConfirmBtn = makeBtn(confirmText, function() return T.red end, function() return T.redDark end, function() return T.white end, 1, false)
		end

		local closed = false
		local function closeDialog()
			if closed then return end
			closed = true
			smoothTween(Overlay, {BackgroundTransparency = 1}, 0.15)
			TweenService:Create(DScale, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0.85}):Play()
			task.wait(0.16)
			Overlay:Destroy()
		end

		if CancelBtn then
			CancelBtn.MouseButton1Click:Connect(function()
				safe(onCancel)
				closeDialog()
			end)
		end
		ConfirmBtn.MouseButton1Click:Connect(function()
			safe(onConfirm)
			closeDialog()
		end)
		Overlay.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local mp = input.Position
				local dp, ds = Dialog.AbsolutePosition, Dialog.AbsoluteSize
				if mp.X < dp.X or mp.X > dp.X + ds.X or mp.Y < dp.Y or mp.Y > dp.Y + ds.Y then
					safe(onCancel)
					closeDialog()
				end
			end
		end)
	end

	local function removeTab(entry)
		if not entry or entry.Removed then return false end
		entry.Removed = true
		pcall(function() entry.Btn:Destroy() end)
		pcall(function() entry.Page.Scroll:Destroy() end)
		for i, tab in ipairs(BulbGui.Tabs or {}) do
			if tab == entry then table.remove(BulbGui.Tabs, i) break end
		end
		for i, e in ipairs(BulbGui._entries or {}) do
			if e == entry then table.remove(BulbGui._entries, i) break end
		end
		if BulbGui._lastTab and rawget(BulbGui._lastTab, "_entry") == entry then
			BulbGui._lastTab = nil
		end
		if BulbGui._prevTab == entry then BulbGui._prevTab = nil end
		if BulbGui._activeTab == entry then
			BulbGui._activeTab = nil
			BulbGui:_selectTab(BulbGui.Tabs[1] or BulbGui.SettingsEntry)
		end
		pcall(function() BulbGui:_applyLayout() end)
		return true
	end

	local Impl = {}

	function Impl.CreateTab(self, cfg)
		if not BulbGui.Pages or not BulbGui.Tabs then
			error("call Init first")
		end
		local name = toStr(cfg.Name, "Tab")
		local icon = cfg.Icon or 4483362458

		local page = buildPage(BulbGui.Pages, name, cfg.Description and tostring(cfg.Description) or nil)
		local entry = BulbGui:_registerNav(name, icon, page, #BulbGui.Tabs + 1)
		entry.Content = page.Loose
		table.insert(BulbGui.Tabs, entry)

		local held = false
		local holdTimer = nil

		entry.Btn.MouseButton1Click:Connect(function()
			if held then
				held = false
				return
			end
			BulbGui:_selectTab(entry)
		end)
		entry.Btn.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if not BulbGui._holdDelete then return end
			if holdTimer then task.cancel(holdTimer) end
			holdTimer = task.delay(BulbGui._holdTime or 0.8, function()
				holdTimer = nil
				if not BulbGui._holdDelete then return end
				held = true
				BulbGui:DeleteTab(entry, true)
			end)
		end)
		entry.Btn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				if holdTimer then task.cancel(holdTimer); holdTimer = nil end
			end
		end)

		local isDefault = false
		local dt = BulbGui._defaultTab
		if dt ~= nil then
			if type(dt) == "number" then
				isDefault = (#BulbGui.Tabs == dt)
			else
				isDefault = string.lower(tostring(dt)) == string.lower(name)
			end
			if isDefault then BulbGui._defaultTab = nil end
		end

		if toBool(cfg.Expanded, false) or BulbGui._activeTab == nil or isDefault then
			BulbGui:_selectTab(entry)
		end
		BulbGui:_applyLayout()

		local proxy = setmetatable({
			Name = name,
			TabContent = page.Loose,
			ContentLayout = page.LooseLayout,
			Frame = page.Scroll,
			Body = page.Loose,
			_entry = entry,
			Select = function() BulbGui:_selectTab(entry) end,
			Delete = function(a, b) return BulbGui:DeleteTab(entry, a == true or b == true) end,
			Destroy = function() return BulbGui:DeleteTab(entry, false) end,
			Exists = function() return not entry.Removed end,
			Collapse = noop,
			Expand = function() BulbGui:_selectTab(entry) end,
			Toggle = function() BulbGui:_selectTab(entry) end,
			IsCollapsed = function() return BulbGui._activeTab ~= entry end,
		}, {
			__index = BulbGui
		})
		entry.Proxy = proxy
		BulbGui._lastTab = proxy
		return proxy
	end

	function Impl.CreateSection(self, cfg)
		local text = toStr(cfg.Name, "Section")
		local description = cfg.Description and tostring(cfg.Description) or nil
		local _, container = getParent(self, cfg)
		if not container then return Null, Null end
		local page = pageByLoose[container]
		if not page then return Null, Null end
		local collapsed = false
		if cfg.Collapsed ~= nil then
			collapsed = toBool(cfg.Collapsed, false)
		elseif cfg.Expanded ~= nil then
			collapsed = not toBool(cfg.Expanded, true)
		end

		local Root, card = buildSection(page, {
			Text = text,
			Description = description,
			Icon = cfg.Icon,
			Collapsed = collapsed,
		})
		currentBody[container] = card.Body

		return Root, {
			Frame = Root,
			Body = card.Body,
			Collapse = function() card.SetCollapsed(true) end,
			Expand = function() card.SetCollapsed(false) end,
			Toggle = function() card.SetCollapsed(not card.IsCollapsed()) end,
			IsCollapsed = function() return card.IsCollapsed() end,
			Destroy = function() pcall(function() Root:Destroy() end) end,
		}
	end

	function Impl.CreateButton(self, cfg)
		local text = toStr(cfg.Name, "Button")
		local callback = toFn(cfg.Callback)
		local hold = toFn(cfg.Hold)
		local onDelete = toFn(cfg.OnDelete)
		local deleteTitle = toStr(cfg.DeleteTitle, "Delete Button")
		local deleteMessage = toStr(cfg.DeleteMessage, "Are you sure you want to delete button '" .. text .. "'?")
		local deleteMode = toStr(cfg.DeleteMode, "none")
		local interactText = toStr(cfg.Interact, "Execute")
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local Row = makeRow(parent, 44)
		local function measureBtn(str)
			return math.clamp(measure(str, 15, F_B) + 28, 72, 170)
		end
		local adjustedWidth = measureBtn(interactText)

		local ButtonLabel = label(Row, {
			Size = UDim2.new(1, -(adjustedWidth + 38), 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text,
			Font = F_M, TextSize = 16, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		local nameEntry = trk(ButtonLabel, "Text", text)
		local bDesc = addDescription(Row, ButtonLabel, description)
		fitRow(Row, ButtonLabel, bDesc, Row.Size.Y.Offset, 0)

		local Btn = Instance.new("TextButton")
		Btn.Size = UDim2.new(0, adjustedWidth, 0, 30)
		Btn.Position = UDim2.new(1, -adjustedWidth - 12, 0.5, 0)
		Btn.AnchorPoint = Vector2.new(0, 0.5)
		Btn.Text = interactText
		Btn.Font = F_B
		Btn.TextSize = 15
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		Btn.BackgroundColor3 = T.white
		bind(Btn, "TextColor3", "onAcc")
		Btn.Parent = Row
		corner(Btn, 9)
		local BGrad = grad(Btn, "acc", "acc2", 0)
		local BScale = Instance.new("UIScale")
		BScale.Parent = Btn
		local Glow = stroke(Btn, "acc", 2, 1)

		local holdState = attachHold(Btn, hold, toNum(cfg.HoldDuration, 0.6))

		Btn.MouseEnter:Connect(function()
			smoothTween(BGrad, {Rotation = 40}, 0.25)
			smoothTween(Glow, {Transparency = 0.45}, 0.15)
		end)
		Btn.MouseLeave:Connect(function()
			smoothTween(BGrad, {Rotation = 0}, 0.25)
			smoothTween(Glow, {Transparency = 1}, 0.15)
			smoothTween(BScale, {Scale = 1}, 0.12)
		end)
		Btn.MouseButton1Down:Connect(function() smoothTween(BScale, {Scale = 0.93}, 0.08) end)
		Btn.MouseButton1Up:Connect(function() smoothTween(BScale, {Scale = 1}, 0.12) end)
		Btn.MouseButton1Click:Connect(function()
			if holdState.fired then
				holdState.fired = false
				return
			end
			if deleteMode == "instant" then
				safe(onDelete)
				Row:Destroy()
			elseif deleteMode == "confirm" then
				BulbGui:ConfirmationAction({
					Title = deleteTitle,
					Message = deleteMessage,
					ConfirmText = toStr(cfg.ConfirmText, "Delete"),
					CancelText = "Cancel",
					OnConfirm = function()
						safe(onDelete)
						Row:Destroy()
					end
				})
			else
				safe(callback)
			end
		end)

		reg(parent, Row, text, description)
		return finish({
			Frame = Row,
			Button = Btn,
			Label = ButtonLabel,
			Set = function(_, property, value)
				if property == "Name" then
					nameEntry.orig = tostring(value)
					applyEntry(nameEntry)
				elseif property == "Interact" then
					value = tostring(value)
					Btn.Text = value
					local aw = measureBtn(value)
					adjustedWidth = aw
					ButtonLabel.Size = UDim2.new(1, -(aw + 38), ButtonLabel.Size.Y.Scale, ButtonLabel.Size.Y.Offset)
					smoothTween(Btn, {
						Size = UDim2.new(0, aw, 0, 30),
						Position = UDim2.new(1, -aw - 12, 0.5, 0)
					}, 0.25)
				elseif property == "Visible" then
					Row.Visible = value and true or false
				elseif property == "Callback" then
					callback = toFn(value)
				elseif property == "Hold" then
					hold = toFn(value)
				end
			end
		}, Row)
	end

	local ParaSkin = {
		F_B = F_B, F_M = F_M, F_R = F_R, F_C = F_C, tsd = 1,
		K = {inset = "bg", border = "line", accBorder = "accLine", soft = "accSoft", white = "text", dim2 = "mute"},
		panelKey = function() return "tint" end,
		corner = corner, stroke = stroke,
		inset = -20, layoutOrder = 2,
		host = function(parent)
			local Row = Instance.new("Frame")
			Row.Name = "Row"
			Row.Size = UDim2.new(1, 0, 0, 0)
			Row.AutomaticSize = Enum.AutomaticSize.Y
			Row.BackgroundTransparency = 1
			Row.BorderSizePixel = 0
			Row:SetAttribute("NRow", true)
			Row.Parent = parent
			local RLay = Instance.new("UIListLayout")
			RLay.SortOrder = Enum.SortOrder.LayoutOrder
			RLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
			RLay.Parent = Row
			local RPad = Instance.new("UIPadding")
			RPad.PaddingBottom = UDim.new(0, 10)
			RPad.Parent = Row
			local Div = decorate(Row, false)
			Div.LayoutOrder = 0
			local Gap = Instance.new("Frame")
			Gap.Size = UDim2.new(1, 0, 0, 9)
			Gap.BackgroundTransparency = 1
			Gap.LayoutOrder = 1
			Gap.Parent = Row
			hookRow(Row, parent)
			return Row, Row
		end,
		reg = function(parent, frame, name)
			reg(parent, frame, name, "")
			local page = pageByLoose[parent]
			if page then return page.LooseEntries[#page.LooseEntries] end
			return nil
		end,
	}
	Impl.CreateParagraph = makeParagraph(ParaSkin)

	function Impl.CreateInput(self, cfg)
		local text = toStr(cfg.Name, "Input")
		local placeholder = toStr(cfg.PlaceholderText, "Enter text...")
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		local removeTextAfterFocusLost = toBool(cfg.RemoveTextAfterFocusLost, false)
		local currentValue = toStr(cfg.CurrentValue, "")
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			currentValue = tostring(BulbGui._savedFlags[flag])
		end
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local Row = makeRow(parent, 44)
		local InputLabel = label(Row, {
			Size = UDim2.new(0.34, 0, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 16, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(InputLabel, "Text", text)
		local iDesc = addDescription(Row, InputLabel, description)
		fitRow(Row, InputLabel, iDesc, Row.Size.Y.Offset, 0)

		local Field = Instance.new("TextButton")
		Field.Size = UDim2.new(0.6, -14, 0, 30)
		Field.Position = UDim2.new(0.4, 0, 0.5, 0)
		Field.AnchorPoint = Vector2.new(0, 0.5)
		Field.Text = ""
		Field.AutoButtonColor = false
		Field.BorderSizePixel = 0
		bind(Field, "BackgroundColor3", "raised")
		Field.Parent = Row
		corner(Field, 8)
		local IStroke = stroke(Field, "line", 1)

		local Prompt = label(Field, {
			Size = UDim2.new(0, 18, 1, 0), Position = UDim2.new(0, 8, 0, 0), Text = ">", Font = F_B, TextSize = 16,
		}, "acc")

		local InputBox = Instance.new("TextBox")
		InputBox.Size = UDim2.new(1, -34, 1, 0)
		InputBox.Position = UDim2.new(0, 28, 0, 0)
		InputBox.BackgroundTransparency = 1
		InputBox.Text = currentValue
		InputBox.PlaceholderText = placeholder
		InputBox.Font = F_C
		InputBox.TextSize = 13
		InputBox.TextXAlignment = LEFT
		InputBox.ClearTextOnFocus = false
		InputBox.BorderSizePixel = 0
		bind(InputBox, "PlaceholderColor3", "mute")
		bind(InputBox, "TextColor3", "text")
		InputBox.Parent = Field

		local function saveValue(value)
			currentValue = value
			if flag then
				BulbGui._savedFlags[flag] = value
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		Field.MouseButton1Click:Connect(function() InputBox:CaptureFocus() end)
		InputBox.Focused:Connect(function()
			smoothTween(IStroke, {Color = T.acc, Thickness = 1.6})
			smoothTween(Prompt, {Position = UDim2.new(0, 10, 0, 0)}, 0.15)
		end)
		InputBox.FocusLost:Connect(function()
			smoothTween(IStroke, {Color = T.line, Thickness = 1})
			smoothTween(Prompt, {Position = UDim2.new(0, 8, 0, 0)}, 0.15)
			local inputValue = InputBox.Text
			saveValue(inputValue)
			safe(callback, inputValue)
			if removeTextAfterFocusLost then
				InputBox.Text = ""
			end
		end)
		if not removeTextAfterFocusLost then
			InputBox:GetPropertyChangedSignal("Text"):Connect(function()
				local inputValue = InputBox.Text
				saveValue(inputValue)
				safe(callback, inputValue)
			end)
		end

		reg(parent, Row, text, description)
		return finish({
			Frame = Row,
			Box = InputBox,
			Label = InputLabel,
			Set = function(_, newValue)
				InputBox.Text = tostring(newValue)
				saveValue(tostring(newValue))
				safe(callback, tostring(newValue))
			end,
			Get = function()
				return currentValue
			end
		}, Row)
	end

	function Impl.CreateToggle(self, cfg)
		local text = toStr(cfg.Name, "Toggle")
		local flag = cfg.Flag
		local callback = toFn(cfg.Callback)
		local hold = toFn(cfg.Hold)
		local current = toBool(cfg.CurrentValue, false)
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			current = toBool(BulbGui._savedFlags[flag], current)
		end
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local Row = makeRow(parent, 44)

		local ToggleLabel = label(Row, {
			Size = UDim2.new(1, -96, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 16, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, function() return current and T.text or T.dim end)
		trk(ToggleLabel, "Text", text)
		local tDesc = addDescription(Row, ToggleLabel, description)
		fitRow(Row, ToggleLabel, tDesc, Row.Size.Y.Offset, 0)

		local Control = Instance.new("TextButton")
		Control.Size = UDim2.new(0, 66, 0, 28)
		Control.Position = UDim2.new(1, -78, 0.5, 0)
		Control.AnchorPoint = Vector2.new(0, 0.5)
		Control.Text = ""
		Control.AutoButtonColor = false
		Control.BorderSizePixel = 0
		bind(Control, "BackgroundColor3", "raised")
		Control.Parent = Row
		corner(Control, 14)
		stroke(Control, "line", 1)

		local Thumb = Instance.new("Frame")
		Thumb.Size = UDim2.new(0, 31, 0, 22)
		Thumb.Position = current and UDim2.new(0, 33, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
		Thumb.AnchorPoint = Vector2.new(0, 0.5)
		Thumb.BackgroundTransparency = 1
		Thumb.ZIndex = 2
		Thumb.Parent = Control

		local ThumbOff = Instance.new("Frame")
		ThumbOff.Size = UDim2.new(1, 0, 1, 0)
		ThumbOff.BorderSizePixel = 0
		bind(ThumbOff, "BackgroundColor3", "line")
		ThumbOff.Parent = Thumb
		corner(ThumbOff, 11)

		local ThumbOn = Instance.new("Frame")
		ThumbOn.Size = UDim2.new(1, 0, 1, 0)
		ThumbOn.BorderSizePixel = 0
		ThumbOn.BackgroundColor3 = T.white
		ThumbOn.BackgroundTransparency = current and 0 or 1
		ThumbOn.Parent = Thumb
		corner(ThumbOn, 11)
		grad(ThumbOn, "acc", "acc2", 0)

		local OffLbl = label(Control, {
			Size = UDim2.new(0, 31, 1, 0), Position = UDim2.new(0, 2, 0, 0), Text = "OFF", Font = F_B,
			TextSize = 13, ZIndex = 3,
		}, function() return current and T.mute or T.text end)
		local OnLbl = label(Control, {
			Size = UDim2.new(0, 31, 1, 0), Position = UDim2.new(0, 33, 0, 0), Text = "ON", Font = F_B,
			TextSize = 13, ZIndex = 3,
		}, function() return current and T.onAcc or T.mute end)

		local function setState(state)
			state = state and true or false
			current = state
			smoothTween(Thumb, {Position = state and UDim2.new(0, 33, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)}, 0.22)
			smoothTween(ThumbOn, {BackgroundTransparency = state and 0 or 1}, 0.22)
			smoothTween(OffLbl, {TextColor3 = state and T.mute or T.text}, 0.2)
			smoothTween(OnLbl, {TextColor3 = state and T.onAcc or T.mute}, 0.2)
			smoothTween(ToggleLabel, {TextColor3 = state and T.text or T.dim}, 0.2)
			if flag then
				BulbGui._savedFlags[flag] = current
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
			safe(callback, current)
		end

		local holdState = attachHold(Control, hold, toNum(cfg.HoldDuration, 0.6))
		Control.MouseButton1Click:Connect(function()
			if holdState.fired then
				holdState.fired = false
				return
			end
			setState(not current)
		end)
		if current then
			task.defer(function() setState(true) end)
		end

		reg(parent, Row, text, description)
		return finish({
			Frame = Row,
			Button = Control,
			Label = ToggleLabel,
			State = function() return current end,
			Set = function(_, v)
				if type(_) == "boolean" and v == nil then v = _ end
				setState(toBool(v, false))
			end,
			SetCallback = function(_, f) callback = toFn(f) end,
			SetHold = function(_, f) hold = toFn(f) end,
		}, Row)
	end

	function Impl.CreateSlider(self, cfg)
		local text = toStr(cfg.Name, "Slider")
		local range = type(cfg.Range) == "table" and cfg.Range or {}
		local min = toNum(range[1], toNum(cfg.Min, 0))
		local max = toNum(range[2], toNum(cfg.Max, 100))
		if max <= min then max = min + 1 end
		local increment = toNum(cfg.Increment, 1)
		if increment <= 0 then increment = 1 end
		local callback = toFn(cfg.Callback)
		local suffix = toStr(cfg.Suffix, "")
		local flag = cfg.Flag
		local value = toNum(cfg.CurrentValue, min)
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			value = toNum(BulbGui._savedFlags[flag], value)
		end
		value = math.clamp(value, min, max)
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local Row = makeRow(parent, 64)
		local SliderLabel = label(Row, {
			Size = UDim2.new(1, -112, 0, 20), Position = UDim2.new(0, 14, 0, 8), Text = text, Font = F_M,
			TextSize = 16, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(SliderLabel, "Text", text)
		local sDesc = addDescription(Row, SliderLabel, description)
		fitRow(Row, SliderLabel, sDesc, Row.Size.Y.Offset, 32)

		local ValueBox = Instance.new("TextBox")
		ValueBox.Size = UDim2.new(0, 78, 0, 24)
		ValueBox.Position = UDim2.new(1, -90, 0, 8)
		ValueBox.Text = fmt(value) .. suffix
		ValueBox.Font = F_C
		ValueBox.TextSize = 12
		ValueBox.TextXAlignment = Enum.TextXAlignment.Center
		ValueBox.ClearTextOnFocus = false
		ValueBox.BorderSizePixel = 0
		bind(ValueBox, "BackgroundColor3", "raised")
		bind(ValueBox, "TextColor3", "acc")
		ValueBox.Parent = Row
		corner(ValueBox, 7)
		stroke(ValueBox, "line", 1)

		local Hit = Instance.new("Frame")
		Hit.Size = UDim2.new(1, -28, 0, 26)
		Hit.Position = UDim2.new(0, 14, 1, -32)
		Hit.BackgroundTransparency = 1
		Hit.Parent = Row

		local SliderBg = Instance.new("Frame")
		SliderBg.Size = UDim2.new(1, 0, 0, 8)
		SliderBg.Position = UDim2.new(0, 0, 0.5, 0)
		SliderBg.AnchorPoint = Vector2.new(0, 0.5)
		SliderBg.BorderSizePixel = 0
		bind(SliderBg, "BackgroundColor3", "raised")
		SliderBg.Parent = Hit
		corner(SliderBg, 4)
		stroke(SliderBg, "line", 1)

		local SliderFill = Instance.new("Frame")
		SliderFill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
		SliderFill.BackgroundColor3 = T.white
		SliderFill.BorderSizePixel = 0
		SliderFill.Parent = SliderBg
		corner(SliderFill, 4)
		grad(SliderFill, "acc", "acc2", 0)

		local Handle = Instance.new("Frame")
		Handle.Size = UDim2.new(0, 8, 0, 22)
		Handle.Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0)
		Handle.AnchorPoint = Vector2.new(0.5, 0.5)
		Handle.BorderSizePixel = 0
		Handle.ZIndex = 5
		bind(Handle, "BackgroundColor3", "text")
		Handle.Parent = SliderBg
		corner(Handle, 4)
		stroke(Handle, "acc", 2)

		local dragging = false
		local function updateValue(newValue, skipCallback)
			newValue = math.round(newValue / increment) * increment
			newValue = math.clamp(newValue, min, max)
			value = newValue
			local percent = (value - min) / (max - min)
			SliderFill.Size = UDim2.new(percent, 0, 1, 0)
			Handle.Position = UDim2.new(percent, 0, 0.5, 0)
			ValueBox.Text = fmt(value) .. suffix
			if flag then
				BulbGui._savedFlags[flag] = value
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
			if not skipCallback then
				safe(callback, value)
			end
		end

		local function updateFromX(x)
			local w = SliderBg.AbsoluteSize.X
			if w <= 0 then return end
			local percent = math.clamp((x - SliderBg.AbsolutePosition.X) / w, 0, 1)
			updateValue(min + (max - min) * percent)
		end

		Hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				smoothTween(Handle, {Size = UDim2.new(0, 10, 0, 26)}, 0.1)
				updateFromX(input.Position.X)
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						smoothTween(Handle, {Size = UDim2.new(0, 8, 0, 22)}, 0.15)
					end
				end)
			end
		end)
		BulbGui:_conn(UIS.InputChanged, function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromX(input.Position.X)
			end
		end)
		ValueBox.FocusLost:Connect(function()
			local cleaned = ValueBox.Text
			if suffix ~= "" then
				cleaned = cleaned:gsub(escapePattern(suffix), "")
			end
			cleaned = cleaned:gsub("%s+", "")
			local typed = tonumber(cleaned)
			if typed then
				updateValue(typed, false)
			else
				ValueBox.Text = fmt(value) .. suffix
			end
		end)
		updateValue(value, false)

		reg(parent, Row, text, description)
		return finish({
			Frame = Row,
			Get = function() return value end,
			Set = function(_, newValue)
				updateValue(toNum(newValue, value), true)
			end
		}, Row)
	end

	function Impl.CreateDropdown(self, cfg)
		local text = toStr(cfg.Name, "Dropdown")
		local options = {}
		if type(cfg.Options) == "table" then
			for _, o in ipairs(cfg.Options) do table.insert(options, tostring(o)) end
		end
		if #options == 0 then options = {"Option 1", "Option 2"} end
		local multipleOptions = toBool(cfg.MultipleOptions, false)
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		local description = cfg.Description and tostring(cfg.Description) or nil
		local currentOption = cfg.CurrentOption
		if currentOption == nil then currentOption = cfg.CurrentValue end
		if type(currentOption) == "table" then currentOption = currentOption[1] end
		currentOption = currentOption ~= nil and tostring(currentOption) or options[1]
		local current = multipleOptions and {} or currentOption
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			current = BulbGui._savedFlags[flag]
		end
		if multipleOptions then
			if type(current) ~= "table" then
				current = (type(current) == "string" and current ~= "") and {[current] = true} or {}
			end
		elseif type(current) == "table" then
			current = current[1]
		end
		if not multipleOptions and type(current) ~= "string" then current = options[1] end

		local parent = getParent(self, cfg)
		if not parent then return Null end

		local Wrap = Instance.new("Frame")
		Wrap.Name = "Row"
		Wrap.Size = UDim2.new(1, 0, 0, 0)
		Wrap.AutomaticSize = Enum.AutomaticSize.Y
		Wrap.BackgroundTransparency = 1
		Wrap.BorderSizePixel = 0
		Wrap:SetAttribute("NRow", true)
		Wrap.Parent = parent
		local WL = Instance.new("UIListLayout")
		WL.SortOrder = Enum.SortOrder.LayoutOrder
		WL.Parent = Wrap

		local Head = Instance.new("Frame")
		Head.Name = "Head"
		Head.Size = UDim2.new(1, 0, 0, 44)
		Head.BackgroundTransparency = 1
		Head.BorderSizePixel = 0
		Head.LayoutOrder = 1
		Head.Parent = Wrap
		decorate(Head, true)
		hookRow(Wrap, parent)

		local Label = label(Head, {
			Size = UDim2.new(0.42, -14, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 16, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(Label, "Text", text)
		local dDesc = addDescription(Head, Label, description)
		fitRow(Head, Label, dDesc, Head.Size.Y.Offset, 0)

		local DropBtn = Instance.new("TextButton")
		DropBtn.Size = UDim2.new(0.55, -14, 0, 30)
		DropBtn.Position = UDim2.new(0.45, 0, 0.5, 0)
		DropBtn.AnchorPoint = Vector2.new(0, 0.5)
		DropBtn.Text = ""
		DropBtn.AutoButtonColor = false
		DropBtn.BorderSizePixel = 0
		bind(DropBtn, "BackgroundColor3", "raised")
		DropBtn.Parent = Head
		corner(DropBtn, 8)
		local DropStroke = stroke(DropBtn, "line", 1)

		local DropLabel = label(DropBtn, {
			Size = UDim2.new(1, -34, 1, 0), Position = UDim2.new(0, 10, 0, 0),
			Text = multipleOptions and "None" or (current or ""), Font = F_R, TextSize = 15,
			TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")

		local Arrow = label(DropBtn, {
			Size = UDim2.new(0, 18, 1, 0), Position = UDim2.new(1, -24, 0, 0), Text = ">", Font = F_B, TextSize = 16,
			Rotation = 90,
		}, "acc")

		local ListHolder = Instance.new("Frame")
		ListHolder.Name = "ListHolder"
		ListHolder.Size = UDim2.new(1, 0, 0, 0)
		ListHolder.BackgroundTransparency = 1
		ListHolder.BorderSizePixel = 0
		ListHolder.ClipsDescendants = true
		ListHolder.Visible = false
		ListHolder.LayoutOrder = 2
		ListHolder.Parent = Wrap

		local OptionScroll = Instance.new("ScrollingFrame")
		OptionScroll.Size = UDim2.new(1, -28, 1, -10)
		OptionScroll.Position = UDim2.new(0, 14, 0, 0)
		OptionScroll.BorderSizePixel = 0
		OptionScroll.ScrollBarThickness = 3
		OptionScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		OptionScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		bind(OptionScroll, "BackgroundColor3", "raised")
		bind(OptionScroll, "ScrollBarImageColor3", "acc")
		OptionScroll.Parent = ListHolder
		corner(OptionScroll, 10)
		stroke(OptionScroll, "line", 1)

		local OLay = Instance.new("UIListLayout")
		OLay.Padding = UDim.new(0, 2)
		OLay.SortOrder = Enum.SortOrder.LayoutOrder
		OLay.Parent = OptionScroll
		local OPad = Instance.new("UIPadding")
		OPad.PaddingTop = UDim.new(0, 4)
		OPad.PaddingBottom = UDim.new(0, 4)
		OPad.PaddingLeft = UDim.new(0, 4)
		OPad.PaddingRight = UDim.new(0, 4)
		OPad.Parent = OptionScroll

		local optionButtons = {}
		local expanded = false

		local function listHeight()
			return math.min(#options * 32 + 8, 192)
		end

		local function saveFlag()
			if flag then
				BulbGui._savedFlags[flag] = current
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		local function updateDisplay()
			if multipleOptions then
				local count = 0
				for _ in pairs(current) do count = count + 1 end
				DropLabel.Text = count > 0 and count .. " Selected" or "None"
			else
				DropLabel.Text = current or ""
			end
		end

		local function setExpanded(state)
			expanded = state
			if state then
				ListHolder.Visible = true
				smoothTween(ListHolder, {Size = UDim2.new(1, 0, 0, listHeight() + 10)}, 0.2)
			else
				smoothTween(ListHolder, {Size = UDim2.new(1, 0, 0, 0)}, 0.15)
				task.delay(0.16, function()
					if not expanded then ListHolder.Visible = false end
				end)
			end
			smoothTween(Arrow, {Rotation = state and 270 or 90}, 0.2)
			smoothTween(DropStroke, {Color = state and T.acc or T.line}, 0.15)
		end

		local function isSel(opt)
			if multipleOptions then return current[opt] and true or false end
			return opt == current
		end

		local function selectOption(opt)
			if multipleOptions then
				if current[opt] then current[opt] = nil else current[opt] = true end
				updateDisplay()
				saveFlag()
				safe(callback, current)
			else
				current = opt
				updateDisplay()
				setExpanded(false)
				saveFlag()
				safe(callback, current)
			end
		end

		local function createOptionButton(opt)
			local OptBtn = Instance.new("TextButton")
			OptBtn.Size = UDim2.new(1, 0, 0, 30)
			OptBtn.Text = ""
			OptBtn.AutoButtonColor = false
			OptBtn.BorderSizePixel = 0
			OptBtn.BackgroundTransparency = isSel(opt) and 0.5 or 1
			bind(OptBtn, "BackgroundColor3", "accSoft")
			OptBtn.Parent = OptionScroll
			corner(OptBtn, 8)

			local Mark = Instance.new("Frame")
			Mark.Size = UDim2.new(0, 16, 0, 16)
			Mark.Position = UDim2.new(0, 10, 0.5, 0)
			Mark.AnchorPoint = Vector2.new(0, 0.5)
			Mark.BackgroundTransparency = 1
			Mark.BorderSizePixel = 0
			Mark.Parent = OptBtn
			corner(Mark, multipleOptions and 4 or 8)
			local MarkStroke = stroke(Mark, function() return isSel(opt) and T.acc or T.mute end, 1.5)

			local Fill = Instance.new("Frame")
			Fill.Size = UDim2.new(0, 8, 0, 8)
			Fill.Position = UDim2.new(0.5, 0, 0.5, 0)
			Fill.AnchorPoint = Vector2.new(0.5, 0.5)
			Fill.BorderSizePixel = 0
			Fill.BackgroundTransparency = isSel(opt) and 0 or 1
			bind(Fill, "BackgroundColor3", "acc")
			Fill.Parent = Mark
			corner(Fill, multipleOptions and 2 or 4)

			local OLbl = label(OptBtn, {
				Size = UDim2.new(1, -40, 1, 0), Position = UDim2.new(0, 34, 0, 0), Text = opt, Font = F_R,
				TextSize = 15, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
			}, function() return isSel(opt) and T.text or T.dim end)

			local function refreshSelected(sel)
				smoothTween(OptBtn, {BackgroundTransparency = sel and 0.5 or 1}, 0.15)
				smoothTween(MarkStroke, {Color = sel and T.acc or T.mute}, 0.15)
				smoothTween(Fill, {BackgroundTransparency = sel and 0 or 1}, 0.15)
				smoothTween(OLbl, {TextColor3 = sel and T.text or T.dim}, 0.15)
			end

			OptBtn.MouseEnter:Connect(function()
				if not isSel(opt) then smoothTween(OptBtn, {BackgroundTransparency = 0.8}, 0.12) end
			end)
			OptBtn.MouseLeave:Connect(function()
				if not isSel(opt) then smoothTween(OptBtn, {BackgroundTransparency = 1}, 0.12) end
			end)
			OptBtn.MouseButton1Click:Connect(function()
				selectOption(opt)
				for k, btnData in pairs(optionButtons) do
					btnData.refresh(isSel(k))
				end
			end)
			optionButtons[opt] = {button = OptBtn, refresh = refreshSelected}
			return OptBtn
		end

		for i, opt in ipairs(options) do
			createOptionButton(opt).LayoutOrder = i
		end

		local function resizeIfOpen()
			if expanded then
				ListHolder.Size = UDim2.new(1, 0, 0, listHeight() + 10)
			end
		end

		DropBtn.MouseButton1Click:Connect(function()
			setExpanded(not expanded)
		end)
		updateDisplay()

		reg(parent, Wrap, text, description)
		return finish({
			Frame = Wrap,
			Button = DropBtn,
			Label = Label,
			State = function() return current end,
			Set = function(_, value)
				if multipleOptions then
					if type(value) == "table" then
						current = value
					elseif value ~= nil then
						selectOption(tostring(value))
					end
				else
					if value ~= nil and table.find(options, tostring(value)) then
						current = tostring(value)
					end
				end
				updateDisplay()
				saveFlag()
				for k, btnData in pairs(optionButtons) do
					btnData.refresh(isSel(k))
				end
				safe(callback, current)
			end,
			Add = function(_, newOption)
				newOption = tostring(newOption)
				if table.find(options, newOption) then return end
				table.insert(options, newOption)
				createOptionButton(newOption).LayoutOrder = #options
				resizeIfOpen()
			end,
			Remove = function(_, optionToRemove)
				optionToRemove = tostring(optionToRemove)
				local index = table.find(options, optionToRemove)
				if not index then return end
				table.remove(options, index)
				if optionButtons[optionToRemove] then
					optionButtons[optionToRemove].button:Destroy()
					optionButtons[optionToRemove] = nil
				end
				if multipleOptions then
					current[optionToRemove] = nil
					updateDisplay()
				else
					if current == optionToRemove and #options > 0 then
						selectOption(options[1])
					end
				end
				saveFlag()
				resizeIfOpen()
			end,
			Clear = function(_)
				for _, btnData in pairs(optionButtons) do
					btnData.button:Destroy()
				end
				options = {}
				optionButtons = {}
				if multipleOptions then current = {} else current = nil end
				updateDisplay()
				saveFlag()
				resizeIfOpen()
			end,
			Refresh = function(_, newOptions, keepCurrent)
				for _, btnData in pairs(optionButtons) do
					btnData.button:Destroy()
				end
				optionButtons = {}
				if type(newOptions) == "table" then
					options = {}
					for _, o in ipairs(newOptions) do table.insert(options, tostring(o)) end
				end
				if multipleOptions then
					if not keepCurrent then current = {} end
				else
					if not keepCurrent or current == nil or not table.find(options, current) then
						current = options[1] or nil
					end
				end
				for i, opt in ipairs(options) do
					createOptionButton(opt).LayoutOrder = i
				end
				updateDisplay()
				saveFlag()
				resizeIfOpen()
			end
		}, Wrap)
	end

	function Impl.CreateKeybind(self, cfg)
		local text = toStr(cfg.Name, "Keybind")
		local currentKey = Enum.KeyCode.F
		local requested = cfg.CurrentKeybind
		if typeof(requested) == "EnumItem" and requested.EnumType == Enum.KeyCode then
			currentKey = requested
		elseif type(requested) == "string" then
			local ok, k = pcall(function() return Enum.KeyCode[requested] end)
			if ok and k then currentKey = k end
		end
		local holdToInteract = toBool(cfg.HoldToInteract, false)
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		local description = cfg.Description and tostring(cfg.Description) or nil
		if flag and BulbGui._savedFlags and type(BulbGui._savedFlags[flag]) == "string" then
			local ok, saved = pcall(function() return Enum.KeyCode[BulbGui._savedFlags[flag]] end)
			if ok and saved then currentKey = saved end
		end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local Row = makeRow(parent, 44)
		local KeyLabel = label(Row, {
			Size = UDim2.new(1, -134, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 16, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(KeyLabel, "Text", text)
		local kDesc = addDescription(Row, KeyLabel, description)
		fitRow(Row, KeyLabel, kDesc, Row.Size.Y.Offset, 0)

		local waitingForKey = false

		local Base = Instance.new("Frame")
		Base.Size = UDim2.new(0, 100, 0, 32)
		Base.Position = UDim2.new(1, -112, 0.5, 0)
		Base.AnchorPoint = Vector2.new(0, 0.5)
		Base.BorderSizePixel = 0
		bind(Base, "BackgroundColor3", function() return T.line:Lerp(Color3.new(0, 0, 0), 0.35) end)
		Base.Parent = Row
		corner(Base, 8)

		local Cap = Instance.new("TextButton")
		Cap.Size = UDim2.new(1, 0, 0, 28)
		Cap.Position = UDim2.new(0, 0, 0, 0)
		Cap.Text = currentKey.Name
		Cap.Font = F_C
		Cap.TextSize = 12
		Cap.TextTruncate = Enum.TextTruncate.AtEnd
		Cap.AutoButtonColor = false
		Cap.BorderSizePixel = 0
		bind(Cap, "BackgroundColor3", function() return waitingForKey and T.accSoft or T.raised end)
		bind(Cap, "TextColor3", "acc")
		Cap.Parent = Base
		corner(Cap, 8)
		local CapStroke = stroke(Cap, function() return waitingForKey and T.acc or T.accLine end, 1.2)

		local function setKey(newKey)
			if typeof(newKey) ~= "EnumItem" then return end
			currentKey = newKey
			waitingForKey = false
			Cap.Text = newKey.Name
			smoothTween(Cap, {BackgroundColor3 = T.raised, Position = UDim2.new(0, 0, 0, 0)}, 0.15)
			smoothTween(CapStroke, {Color = T.accLine}, 0.15)
			if flag then
				BulbGui._savedFlags[flag] = newKey.Name
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		Cap.MouseButton1Down:Connect(function()
			smoothTween(Cap, {Position = UDim2.new(0, 0, 0, 3)}, 0.07)
		end)
		Cap.MouseButton1Up:Connect(function()
			if not waitingForKey then smoothTween(Cap, {Position = UDim2.new(0, 0, 0, 0)}, 0.1) end
		end)
		Cap.MouseLeave:Connect(function()
			if not waitingForKey then smoothTween(Cap, {Position = UDim2.new(0, 0, 0, 0)}, 0.1) end
		end)
		Cap.MouseButton1Click:Connect(function()
			if waitingForKey then return end
			waitingForKey = true
			Cap.Text = "press key"
			smoothTween(Cap, {BackgroundColor3 = T.accSoft, Position = UDim2.new(0, 0, 0, 3)}, 0.15)
			smoothTween(CapStroke, {Color = T.acc}, 0.15)
			local conn
			conn = UIS.InputBegan:Connect(function(input, gameProcessed)
				if input.UserInputType == Enum.UserInputType.Keyboard then
					if input.KeyCode == Enum.KeyCode.Escape then
						conn:Disconnect()
						setKey(currentKey)
					elseif not gameProcessed then
						conn:Disconnect()
						setKey(input.KeyCode)
					end
				end
			end)
		end)

		if holdToInteract then
			BulbGui:_conn(UIS.InputBegan, function(input, gpe)
				if Row:IsDescendantOf(game) and not gpe and not waitingForKey and input.KeyCode == currentKey then
					safe(callback, true)
				end
			end)
			BulbGui:_conn(UIS.InputEnded, function(input)
				if Row:IsDescendantOf(game) and not waitingForKey and input.KeyCode == currentKey then
					safe(callback, false)
				end
			end)
		else
			BulbGui:_conn(UIS.InputBegan, function(input, gpe)
				if Row:IsDescendantOf(game) and not gpe and not waitingForKey and input.KeyCode == currentKey then
					safe(callback)
				end
			end)
		end

		reg(parent, Row, text, description)
		return finish({
			Frame = Row,
			Button = Cap,
			Label = KeyLabel,
			Key = function() return currentKey end,
			Set = function(_, k) setKey(k) end
		}, Row)
	end

	installShared(BulbGui, {removeTab = removeTab})
	finalizeAPI(BulbGui, Impl)

	BulbGui._activate = function()
		resetT(T0)
		setPaletteHook = setPalette
	end
	return BulbGui
end

Styles.jh = function()
	local STYLE_NAME = "jh"
	local BulbGui = {}
	BulbGui.__bulb = true
	BulbGui.__style = STYLE_NAME

	local THEMES = {
		{Name = "JH Aqua", bg950 = "#0A1519", bg900 = "#0E1E24", bg850 = "#122630", bg800 = "#163038", border = "#1E4450", acc = "#36E0C1", acc2 = "#E0FFF8", text = "#E0FFF8", white = "#F4FFFC", dim = "#82ABA6", dim2 = "#4D7570"},
		{Name = "Obsidian Cyber", bg950 = "#050810", bg900 = "#0A0F1C", bg850 = "#0F1629", bg800 = "#141D35", border = "#1E293B", acc = "#06B6D4", acc2 = "#6366F1"},
		{Name = "Emerald Matrix", bg950 = "#040A08", bg900 = "#08120F", bg850 = "#0D1B17", bg800 = "#12251F", border = "#1B362D", acc = "#10B981", acc2 = "#14B8A6"},
		{Name = "Midnight Crimson", bg950 = "#0B0507", bg900 = "#14090D", bg850 = "#1D0E14", bg800 = "#27131B", border = "#3B1D29", acc = "#F43F5E", acc2 = "#F59E0B"},
		{Name = "Royal Violet", bg950 = "#08060F", bg900 = "#0F0B1C", bg850 = "#161129", bg800 = "#1E1736", border = "#2E2450", acc = "#A855F7", acc2 = "#EC4899"},
		{Name = "Sunset Amber", bg950 = "#0A0705", bg900 = "#130D08", bg850 = "#1C130C", bg800 = "#261A11", border = "#3A2818", acc = "#F59E0B", acc2 = "#EF4444"},
		{Name = "Ocean Deep", bg950 = "#040A12", bg900 = "#08111D", bg850 = "#0C1828", bg800 = "#112035", border = "#1B3250", acc = "#3B82F6", acc2 = "#06B6D4"},
		{Name = "Rose Quartz", bg950 = "#0C0609", bg900 = "#160B11", bg850 = "#20101A", bg800 = "#2B1523", border = "#43213A", acc = "#EC4899", acc2 = "#A855F7"},
		{Name = "Arctic Frost", bg950 = "#060B10", bg900 = "#0B131B", bg850 = "#101C27", bg800 = "#162636", border = "#223A50", acc = "#7DD3FC", acc2 = "#A5B4FC"},
		{Name = "Toxic Lime", bg950 = "#060A04", bg900 = "#0C1308", bg850 = "#131D0D", bg800 = "#1A2812", border = "#2A3F1C", acc = "#84CC16", acc2 = "#FACC15"},
		{Name = "Neon Magenta", bg950 = "#0A040C", bg900 = "#130718", bg850 = "#1C0B24", bg800 = "#260F31", border = "#3D1A4E", acc = "#D946EF", acc2 = "#22D3EE"},
		{Name = "Graphite Mono", bg950 = "#060606", bg900 = "#0E0E0F", bg850 = "#151516", bg800 = "#1D1D1F", border = "#2C2C2F", acc = "#E4E4E7", acc2 = "#A1A1AA"},
		{Name = "Golden Noir", bg950 = "#090705", bg900 = "#120E08", bg850 = "#1B150C", bg800 = "#251D11", border = "#3A2E19", acc = "#EAB308", acc2 = "#F97316"},
		{Name = "Crimson Blood", bg950 = "#0A0404", bg900 = "#140808", bg850 = "#1E0C0C", bg800 = "#281111", border = "#401B1B", acc = "#DC2626", acc2 = "#F97316"},
		{Name = "Mint Breeze", bg950 = "#050A0A", bg900 = "#0A1313", bg850 = "#0F1C1C", bg800 = "#152626", border = "#213B3B", acc = "#5EEAD4", acc2 = "#86EFAC"},
		{Name = "Indigo Night", bg950 = "#05060F", bg900 = "#0A0C1C", bg850 = "#0F1229", bg800 = "#151937", border = "#232A56", acc = "#6366F1", acc2 = "#8B5CF6"},
		{Name = "Cherry Blossom", bg950 = "#0B0709", bg900 = "#150E12", bg850 = "#1F151B", bg800 = "#291C24", border = "#40293A", acc = "#F9A8D4", acc2 = "#FDA4AF"},
		{Name = "Copper Rust", bg950 = "#0A0605", bg900 = "#140D0A", bg850 = "#1D1410", bg800 = "#281C16", border = "#3F2C22", acc = "#FB923C", acc2 = "#D97706"},
		{Name = "Cyber Yellow", bg950 = "#0A0A04", bg900 = "#131308", bg850 = "#1C1C0D", bg800 = "#262612", border = "#3D3D1B", acc = "#FDE047", acc2 = "#22D3EE"},
		{Name = "Aurora Teal", bg950 = "#040B0D", bg900 = "#08141A", bg850 = "#0D1E26", bg800 = "#122831", border = "#1D3F4D", acc = "#2DD4BF", acc2 = "#818CF8"},
		{Name = "Slate Steel", bg950 = "#070A0E", bg900 = "#0D121A", bg850 = "#131A25", bg800 = "#1A2332", border = "#2A374B", acc = "#94A3B8", acc2 = "#38BDF8"},
	}

	local T0 = {
		text = Color3.fromHex("E2E8F0"),
		white = Color3.fromHex("F8FAFC"),
		dim = Color3.fromHex("94A3B8"),
		dim2 = Color3.fromHex("64748B"),
		ok = Color3.fromHex("34D399"),
		warn = Color3.fromHex("FBBF24"),
		red = Color3.fromHex("F43F5E"),
		redDark = Color3.fromHex("BE123C"),
	}
	resetT(T0)

	local TEXT_DEFAULTS = {text = T.text, white = T.white, dim = T.dim, dim2 = T.dim2}

	local function setPalette(def)
		for _, k in ipairs({"bg950", "bg900", "bg850", "bg800", "border", "acc", "acc2"}) do
			T[k] = Color3.fromHex(def[k])
		end
		for k, v in pairs(TEXT_DEFAULTS) do
			T[k] = def[k] and Color3.fromHex(def[k]) or v
		end
		T.soft = T.bg900:Lerp(T.acc, 0.14)
		T.accBorder = T.bg900:Lerp(T.acc, 0.4)
		T.accDark = T.acc:Lerp(Color3.new(0, 0, 0), 0.25)
		T.hover = T.bg850:Lerp(T.acc, 0.08)
	end

	local function findTheme(name)
		for _, def in ipairs(THEMES) do
			if def.Name == name then return def end
		end
		return THEMES[1]
	end

	setPalette(THEMES[1])

	local P = 12

	local DOCK_H, SET_W, SET_W_RAIL, DOCK_RESERVE = 54, 76, 52, 28

	local TOP_H = 52

	local NAV_Y = TOP_H + 8

	local SET_H = 44

	local F_B, F_M, F_R, F_C = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham, Enum.Font.Code

	local function makeRow(parent, height)
		local F = Instance.new("Frame")
		F.Size = UDim2.new(1, 0, 0, height)
		F.BorderSizePixel = 0
		bind(F, "BackgroundColor3", parent:GetAttribute("BulbCard") and "bg900" or "bg850")
		F.Parent = parent
		corner(F, 10)
		local S = stroke(F, "border", 1)
		F.MouseEnter:Connect(function() smoothTween(S, {Color = T.accBorder}, 0.15) end)
		F.MouseLeave:Connect(function() smoothTween(S, {Color = T.border}, 0.15) end)
		return F, S
	end

	local flowOf = setmetatable({}, {__mode = "k"})

	local function getFlow(parent)
		local f = flowOf[parent]
		if f and f.Frame.Parent == parent then return f end
		f = {items = {}, rows = {}, lastW = -1}
		local Frame = Instance.new("Frame")
		Frame.Name = "Flow"
		Frame.Size = UDim2.new(1, 0, 0, 0)
		Frame.AutomaticSize = Enum.AutomaticSize.Y
		Frame.BackgroundTransparency = 1
		Frame:SetAttribute("BulbCard", parent:GetAttribute("BulbCard"))
		Frame.Parent = parent
		local FL = Instance.new("UIListLayout")
		FL.Padding = UDim.new(0, 6)
		FL.SortOrder = Enum.SortOrder.LayoutOrder
		FL.Parent = Frame
		f.Frame = Frame

		function f.Relayout()
			local W = Frame.AbsoluteSize.X
			if W <= 0 then return end
			f.lastW = W
			local live = {}
			for _, it in ipairs(f.items) do
				if it.frame.Parent then table.insert(live, it) end
			end
			f.items = live
			local idx, rowIdx = 1, 0
			while idx <= #live do
				local n = 1
				for _, c in ipairs({3, 2}) do
					if idx + c - 1 <= #live then
						local cw = (W - (c - 1) * 6) / c
						local ok = true
						for k = idx, idx + c - 1 do
							if live[k].textW * 1.12 + 34 > cw then ok = false; break end
						end
						if ok then n = c; break end
					end
				end
				rowIdx += 1
				local row = f.rows[rowIdx]
				if not row then
					row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 0)
					row.AutomaticSize = Enum.AutomaticSize.Y
					row.BackgroundTransparency = 1
					local RL2 = Instance.new("UIListLayout")
					RL2.FillDirection = Enum.FillDirection.Horizontal
					RL2.Padding = UDim.new(0, 6)
					RL2.SortOrder = Enum.SortOrder.LayoutOrder
					RL2.Parent = row
					f.rows[rowIdx] = row
				end
				row.LayoutOrder = rowIdx
				row.Parent = Frame
				for k = 0, n - 1 do
					local it = live[idx + k]
					it.frame.LayoutOrder = k
					it.frame.Parent = row
					it.set(n)
				end
				idx += n
			end
			for i = #f.rows, rowIdx + 1, -1 do
				f.rows[i]:Destroy()
				table.remove(f.rows, i)
			end
		end
		function f.Add(frame, textW, set)
			table.insert(f.items, {frame = frame, textW = textW, set = set})
			f.lastW = -1
			task.defer(f.Relayout)
		end
		Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Frame.AbsoluteSize.X ~= f.lastW then f.Relayout() end
		end)
		flowOf[parent] = f
		return f
	end

	local function addDescription(frame, lbl, description)
		if not description or description == "" then return end
		frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, frame.Size.Y.Offset + 14)
		lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, 18)
		lbl.Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset, 0, 6)
		local Desc = label(frame, {
			Name = "Description",
			Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset - 2, 0, 13),
			Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset + 2, 0, 25),
			Text = description,
			Font = F_R,
			TextSize = 10,
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, "dim")
		trk(Desc, "Text", description)
		return Desc
	end

	local function fitRow(frame, lbl, desc, baseH, extra)
		extra = extra or 0
		lbl.TextWrapped = true
		if desc then desc.TextWrapped = true end
		local lastW, busy = -1, false
		local function upd()
			if busy then return end
			local stacked = frame:GetAttribute("Stacked") == true
			lbl.TextWrapped = not stacked
			if stacked then return end
			local w = lbl.AbsoluteSize.X
			if w <= 0 then return end
			busy = true
			local lh = wrapH(lbl.Text, lbl.TextSize, lbl.Font, w)
			local h
			if desc then
				local dw = math.max(desc.AbsoluteSize.X, w - 2)
				local dh = wrapH(desc.Text, desc.TextSize, desc.Font, dw)
				lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, lh)
				desc.Position = UDim2.new(desc.Position.X.Scale, desc.Position.X.Offset, 0, 6 + lh + 2)
				desc.Size = UDim2.new(desc.Size.X.Scale, desc.Size.X.Offset, 0, dh)
				h = math.max(baseH, 6 + lh + 2 + dh + (extra > 0 and extra or 8))
			elseif extra > 0 then
				lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, math.max(20, lh))
				h = math.max(baseH, 6 + lh + extra)
			else
				h = math.max(baseH, lh + 16)
			end
			if frame.Size.Y.Offset ~= h then
				frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, h)
			end
			busy = false
		end
		lbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			local w = lbl.AbsoluteSize.X
			if w ~= lastW then
				lastW = w
				upd()
			end
		end)
		lbl:GetPropertyChangedSignal("Text"):Connect(upd)
		frame:GetAttributeChangedSignal("Stacked"):Connect(function() task.defer(upd) end)
		task.defer(upd)
	end

	local cardByBody = setmetatable({}, {__mode = "k"})

	local pageByLoose = setmetatable({}, {__mode = "k"})

	local function reg(parent, frame, name)
		local card = cardByBody[parent]
		if card then
			card.AddItem(tostring(name))
			return
		end
		local page = pageByLoose[parent]
		if page then page.AddLoose(frame, tostring(name)) end
	end

	local function styleScroll(sf)
		sf.BackgroundTransparency = 1
		sf.BorderSizePixel = 0
		sf.ScrollBarThickness = 4
		sf.ScrollBarImageTransparency = 0.3
		bind(sf, "ScrollBarImageColor3", "acc")
		sf.CanvasSize = UDim2.new(0, 0, 0, 0)
		sf.AutomaticCanvasSize = Enum.AutomaticSize.Y

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 12)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = sf

		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 14)
		pad.PaddingRight = UDim.new(0, 14)
		pad.PaddingTop = UDim.new(0, 12)
		pad.PaddingBottom = UDim.new(0, 30)
		pad.Parent = sf
		return layout
	end

	local function buildPage(parent, title, desc)
		local page = {Cards = {}, LooseEntries = {}, Compact = false}

		local Scroll = Instance.new("ScrollingFrame")
		Scroll.Name = "Page_" .. title
		Scroll.Size = UDim2.new(1, 0, 1, 0)
		Scroll.Visible = false
		Scroll.Parent = parent
		styleScroll(Scroll)

		local Head = Instance.new("Frame")
		Head.Name = "PageHead"
		Head.Size = UDim2.new(1, 0, 0, 40)
		Head.BackgroundTransparency = 1
		Head.LayoutOrder = 1
		Head.Parent = Scroll

		local PageTitleLbl = label(Head, {
			Size = UDim2.new(1, 0, 0, 20), Text = title, Font = F_B, TextSize = 17,
			TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "white")
		trk(PageTitleLbl, "Text", title)
		local Sub = label(Head, {
			Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, 23), Text = desc or "",
			Font = F_R, TextSize = 11, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "dim")
		if desc and desc ~= "" then trk(Sub, "Text", desc) end

		local HeadLine = Instance.new("Frame")
		HeadLine.Size = UDim2.new(0, 36, 0, 2)
		HeadLine.Position = UDim2.new(0, 0, 1, -2)
		HeadLine.BorderSizePixel = 0
		bind(HeadLine, "BackgroundColor3", "acc")
		HeadLine.Parent = Head
		corner(HeadLine, 1)

		local Loose = Instance.new("Frame")
		Loose.Name = "Loose"
		Loose.Size = UDim2.new(1, 0, 0, 0)
		Loose.AutomaticSize = Enum.AutomaticSize.Y
		Loose.BackgroundTransparency = 1
		Loose.LayoutOrder = 2
		Loose.Parent = Scroll
		local LL = Instance.new("UIListLayout")
		LL.Padding = UDim.new(0, 6)
		LL.SortOrder = Enum.SortOrder.LayoutOrder
		LL.Parent = Loose

		local Grid = Instance.new("Frame")
		Grid.Name = "Grid"
		Grid.Size = UDim2.new(1, 0, 0, 0)
		Grid.AutomaticSize = Enum.AutomaticSize.Y
		Grid.BackgroundTransparency = 1
		Grid.LayoutOrder = 3
		Grid.Parent = Scroll
		local GL = Instance.new("UIListLayout")
		GL.FillDirection = Enum.FillDirection.Horizontal
		GL.Padding = UDim.new(0, 8)
		GL.SortOrder = Enum.SortOrder.LayoutOrder
		GL.Parent = Grid

		local function makeCol(order)
			local C = Instance.new("Frame")
			C.Size = UDim2.new(0.5, -4, 0, 0)
			C.AutomaticSize = Enum.AutomaticSize.Y
			C.BackgroundTransparency = 1
			C.LayoutOrder = order
			C.Parent = Grid
			local L = Instance.new("UIListLayout")
			L.Padding = UDim.new(0, 8)
			L.SortOrder = Enum.SortOrder.LayoutOrder
			L.Parent = C
			return C
		end
		local ColL, ColR = makeCol(1), makeCol(2)

		pageByLoose[Loose] = page
		page.Scroll, page.Loose, page.LooseLayout, page.Sub = Scroll, Loose, LL, Sub
		page.Desc = desc

		function page.GetCount()
			return #page.Cards > 0 and #page.Cards or #page.LooseEntries
		end
		function page.UpdateCount()
			if page.OnCount then page.OnCount(page.GetCount()) end
			if not page.Desc or page.Desc == "" then
				local names = {}
				for _, c in ipairs(page.Cards) do table.insert(names, c.Name) end
				Sub.Text = table.concat(names, "  •  ")
			end
		end

		function page.Relayout()
			local visibleCount = 0
			for _, card in ipairs(page.Cards) do
				if card.Frame.Parent and card.Frame.Visible then visibleCount += 1 end
			end
			local single = page.Compact or visibleCount <= 1
			local cols = {ColL, ColR}
			local weights = {0, 0}
			for i, card in ipairs(page.Cards) do
				if card.Frame.Parent then
					local idx = 1
					if not single and card.Frame.Visible and weights[1] > weights[2] then idx = 2 end
					if card.Frame.Visible then weights[idx] += card.Weight() end
					card.Frame.Parent = cols[idx]
					card.Frame.LayoutOrder = i
				end
			end
			ColR.Visible = not single
			ColL.Size = single and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -4, 0, 0)
			ColR.Size = UDim2.new(0.5, -4, 0, 0)
		end
		local pending = false
		function page.Request()
			if pending then return end
			pending = true
			task.defer(function()
				pending = false
				pcall(page.Relayout)
			end)
		end
		function page.SetCompact(state)
			if page.Compact == state then return end
			page.Compact = state
			page.Relayout()
		end

		function page.AddLoose(frame, name)
			table.insert(page.LooseEntries, {frame = frame, key = string.lower(name)})
			page.UpdateCount()
		end
		function page.AddCard(card)
			table.insert(page.Cards, card)
			card.Frame.Parent = ColL
			page.UpdateCount()
			page.Request()
		end

		function page.Filter(q)
			local n = 0
			for _, e in ipairs(page.LooseEntries) do
				if e.frame.Parent then
					local show = q == "" or string.find(e.key, q, 1, true) ~= nil
					e.frame.Visible = show
					if show then n += 1 end
				end
			end
			for _, c in ipairs(page.Cards) do
				local show = q == "" or string.find(c.Key(), q, 1, true) ~= nil
				c.Frame.Visible = show
				if show then n += 1 end
			end
			page.Request()
			return n
		end

		return page
	end

	local function buildCard(page, o)
		local collapsed = o.Collapsed == true
		local items = {}
		local card = {Name = o.Text}
		local hasDesc = o.Description ~= nil and o.Description ~= ""

		local Root = Instance.new("Frame")
		Root.Name = "Section"
		Root.Size = UDim2.new(1, 0, 0, 0)
		Root.AutomaticSize = Enum.AutomaticSize.Y
		Root.BorderSizePixel = 0
		bind(Root, "BackgroundColor3", "bg850")
		corner(Root, 14)
		local RStroke = stroke(Root, "border", 1)

		local RL = Instance.new("UIListLayout")
		RL.SortOrder = Enum.SortOrder.LayoutOrder
		RL.HorizontalAlignment = Enum.HorizontalAlignment.Center
		RL.Parent = Root

		local Head = Instance.new("TextButton")
		Head.Name = "Head"
		Head.Size = UDim2.new(1, 0, 0, 44)
		Head.BackgroundTransparency = 1
		Head.Text = ""
		Head.AutoButtonColor = false
		Head.LayoutOrder = 1
		Head.Parent = Root

		local Accent = Instance.new("Frame")
		Accent.Size = UDim2.new(0, 3, 0, 18)
		Accent.Position = UDim2.new(0, 0, 0.5, 0)
		Accent.AnchorPoint = Vector2.new(0, 0.5)
		Accent.BorderSizePixel = 0
		bind(Accent, "BackgroundColor3", "acc")
		Accent.Parent = Head
		corner(Accent, 2)
		local textX = 16
		if o.Icon then
			local Img = Instance.new("ImageLabel")
			Img.Size = UDim2.new(0, 16, 0, 16)
			Img.Position = UDim2.new(0, 14, 0.5, 0)
			Img.AnchorPoint = Vector2.new(0, 0.5)
			Img.BackgroundTransparency = 1
			Img.Image = "rbxassetid://" .. tostring(o.Icon)
			bind(Img, "ImageColor3", "acc")
			Img.Parent = Head
			textX = 38
		end

		local TextBox = Instance.new("Frame")
		TextBox.Name = "Texts"
		TextBox.Size = UDim2.new(1, -(textX + 64), 0, 0)
		TextBox.AutomaticSize = Enum.AutomaticSize.Y
		TextBox.Position = UDim2.new(0, textX, 0.5, 0)
		TextBox.AnchorPoint = Vector2.new(0, 0.5)
		TextBox.BackgroundTransparency = 1
		TextBox.Parent = Head
		local TL = Instance.new("UIListLayout")
		TL.Padding = UDim.new(0, 2)
		TL.SortOrder = Enum.SortOrder.LayoutOrder
		TL.Parent = TextBox

		local CardTitle = label(TextBox, {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = o.Text,
			Font = F_B, TextSize = 13, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true, LayoutOrder = 1,
		}, "white")
		trk(CardTitle, "Text", o.Text)

		local Sub
		if hasDesc then
			Sub = label(TextBox, {
				Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = o.Description,
				Font = F_R, TextSize = 11, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top,
				TextWrapped = true, LayoutOrder = 2,
			}, "dim")
			trk(Sub, "Text", o.Description)
		else
			Sub = label(TextBox, {
				Size = UDim2.new(1, 0, 0, 14), Text = "", Font = F_R, TextSize = 11, TextXAlignment = LEFT,
				TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2, Visible = false,
			}, "dim")
		end

		local function fitHead()
			local h = math.max(44, TextBox.AbsoluteSize.Y + 16)
			if Head.Size.Y.Offset ~= h then
				Head.Size = UDim2.new(1, 0, 0, h)
			end
		end
		TextBox:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitHead)
		task.defer(fitHead)

		local Badge = label(Head, {
			Size = UDim2.new(0, 26, 0, 18), Position = UDim2.new(1, -60, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
			Text = "0", Font = F_C, TextSize = 11, BackgroundTransparency = 0, Visible = false,
		}, "dim")
		bind(Badge, "BackgroundColor3", "bg950")
		corner(Badge, 9)

		local Arrow = label(Head, {
			Size = UDim2.new(0, 22, 1, 0), Position = UDim2.new(1, -30, 0, 0), Text = ">",
			Font = F_B, TextSize = 14, Rotation = collapsed and 0 or 90,
		}, "acc")

		local Div = Instance.new("Frame")
		Div.Size = UDim2.new(1, -24, 0, 1)
		Div.BorderSizePixel = 0
		Div.LayoutOrder = 2
		Div.Visible = not collapsed
		bind(Div, "BackgroundColor3", "border")
		Div.Parent = Root

		local Body = Instance.new("Frame")
		Body.Name = "Body"
		Body.Size = UDim2.new(1, 0, 0, 0)
		Body.AutomaticSize = Enum.AutomaticSize.Y
		Body.BackgroundTransparency = 1
		Body.LayoutOrder = 3
		Body.Visible = not collapsed
		Body:SetAttribute("BulbCard", true)
		Body.Parent = Root

		local BL = Instance.new("UIListLayout")
		BL.Padding = UDim.new(0, 6)
		BL.SortOrder = Enum.SortOrder.LayoutOrder
		BL.Parent = Body
		local BP = Instance.new("UIPadding")
		BP.PaddingLeft = UDim.new(0, 10)
		BP.PaddingRight = UDim.new(0, 10)
		BP.PaddingTop = UDim.new(0, 10)
		BP.PaddingBottom = UDim.new(0, 10)
		BP.Parent = Body

		local function setCollapsed(state)
			collapsed = state and true or false
			Body.Visible = not collapsed
			Div.Visible = not collapsed
			smoothTween(Arrow, {Rotation = collapsed and 0 or 90}, 0.2)
			page.Request()
		end
		Head.MouseButton1Click:Connect(function() setCollapsed(not collapsed) end)
		Head.MouseEnter:Connect(function() smoothTween(RStroke, {Color = T.accBorder}, 0.15) end)
		Head.MouseLeave:Connect(function() smoothTween(RStroke, {Color = T.border}, 0.15) end)

		function card.Weight() return collapsed and 2 or (#items + 2) end
		function card.Key()
			return string.lower(o.Text .. " " .. (o.Description or "") .. " " .. table.concat(items, " "))
		end
		function card.AddItem(n)
			table.insert(items, n)
			Badge.Text = tostring(#items)
			Badge.Visible = true
			if not hasDesc then
				Sub.Text = table.concat(items, "  •  ")
				Sub.Visible = true
			end
			page.Request()
		end
		function card.IsCollapsed() return collapsed end

		card.Frame = Root
		card.Body = Body
		card.SetCollapsed = setCollapsed
		cardByBody[Body] = card
		page.AddCard(card)

		return Root, card
	end

	function BulbGui:_initConfigSystem(config)
		self._savedFlags = {}
		self._configSaving = toBool(config.ConfigSaving, true)
		local folderName = tostring(config.FolderName or "JHConfigs")
		local fileName = tostring(config.FileName or "default.json")
		if self._configSaving and isfolder and makefolder then
			pcall(function()
				if not isfolder(folderName) then makefolder(folderName) end
			end)
		end
		local filePath = folderName .. "/" .. fileName

		function self:_saveConfig()
			if not BulbGui._configSaving or not writefile then return end
			local success, result = pcall(function()
				return writefile(filePath, HttpService:JSONEncode(BulbGui._savedFlags))
			end)
			if not success then
				warn("[HubGui] Failed to save config:", result)
			end
		end

		function self:_loadConfig()
			if not BulbGui._configSaving then return end
			if not (isfile and readfile) then return end
			local exists = false
			pcall(function() exists = isfile(filePath) end)
			if not exists then return end
			local success, result = pcall(function()
				return HttpService:JSONDecode(readfile(filePath))
			end)
			if success and type(result) == "table" then
				for key, value in pairs(result) do
					BulbGui._savedFlags[key] = value
				end
			else
				warn("[HubGui] Failed to load config:", result)
			end
		end

		self:_loadConfig()
	end

	function BulbGui:_calculateSize(config)
		local viewport = workspace.CurrentCamera.ViewportSize
		local desktop = viewport.Y > 1000 and viewport.X > 1000
		local winW, winH
		if typeof(config.Size) == "UDim2" then
			winW, winH = config.Size.X.Offset, config.Size.Y.Offset
		elseif desktop then
			winW, winH = 680, 520
		else
			winW, winH = math.min(viewport.X - 100, 680), math.min(viewport.Y - 60, 520)
		end
		local maxW, maxH = winW + P * 2, winH + P * 2
		local scale = toNum(config.InitialScale, 1 / 1.5)
		local initW, initH = math.floor(maxW * scale), math.floor(maxH * scale)
		self._maxSize = Vector2.new(maxW, maxH)
		self._initSize = Vector2.new(initW, initH)
		self._minSize = Vector2.new(math.min(250 + P * 2, initW), math.min(190 + P * 2, initH))
		return self._initSize
	end

	function BulbGui:_setBodyVisible(vis)
		local ui = self._ui
		if not ui then return end
		ui.Dock.Visible = vis
		self.Pages.Visible = vis
	end

	function BulbGui:_updateLauncher()
		local ui = self._ui
		if not ui or not ui.Dot then return end
		smoothTween(ui.Dot, {BackgroundColor3 = self._open and T.ok or T.dim2}, 0.2)
		ui.Pill.Visible = (not self._open) and (self._showStats ~= false)
	end

	function BulbGui:_hideWindow()
		local S = self.Shadow
		if not S or not S.Visible or self._animating then return end
		self._animating = true
		self._open = false
		self:_saveWindowState()
		self:_updateLauncher()
		local c = self:_launcherCenter()
		TweenService:Create(S, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0, c.X, 0, c.Y),
			ImageTransparency = 1,
		}):Play()
		task.delay(0.37, function()
			S.Visible = false
			S.ImageTransparency = 0.45
			self._animating = false
		end)
	end

	function BulbGui:_showWindow()
		local S = self.Shadow
		if not S or S.Visible or self._animating then return end
		self._animating = true
		self._open = true
		self:_updateLauncher()
		if self._minimized then
			self._minimized = false
			self.ResizeHandle.Visible = self._resizable ~= false
			self:_setBodyVisible(true)
		end
		local targetW, targetH = self:_savedSizeOrDefault()
		local viewport = workspace.CurrentCamera.ViewportSize
		local cx = math.floor((viewport.X - targetW) / 2)
		local cy = math.floor((viewport.Y - targetH) / 2)
		local c = self:_launcherCenter()
		S.Visible = true
		S.ImageTransparency = 1
		S.Size = UDim2.new(0, 0, 0, 0)
		S.Position = UDim2.new(0, c.X, 0, c.Y)
		TweenService:Create(S, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, targetW, 0, targetH),
			Position = UDim2.new(0, cx, 0, cy),
			ImageTransparency = 0.45,
		}):Play()
		task.delay(0.42, function()
			self._animating = false
			self:_applyLayout()
		end)
	end

	function BulbGui:_setMinimized(state)
		local S = self.Shadow
		if not S or self._animating or self._minimized == state then return end
		self._minimized = state
		local w = S.AbsoluteSize.X
		if state then
			self._restoreH = S.AbsoluteSize.Y
			self.ResizeHandle.Visible = false
			self:_setBodyVisible(false)
			smoothTween(S, {Size = UDim2.new(0, w, 0, TOP_H + P * 2)}, 0.3)
		else
			smoothTween(S, {Size = UDim2.new(0, w, 0, self._restoreH or self._initSize.Y)}, 0.3)
			task.delay(0.3, function()
				if self._minimized then return end
				self.ResizeHandle.Visible = self._resizable ~= false
				self:_setBodyVisible(true)
			end)
		end
	end

	function BulbGui:_applyLayout()
		if self._animating or not self.Main then return end
		local w = self.Main.AbsoluteSize.X
		if w <= 0 then return end
		local rail = w < 360
		self._rail = rail
		local u = self._ui

		local showBrand = w >= 520
		local brandW = showBrand and 156 or 52
		u.BrandText.Visible = showBrand
		u.Brand.Size = UDim2.new(0, brandW, 1, 0)

		local setW = rail and SET_W_RAIL or SET_W
		u.SettingsHolder.Size = UDim2.new(0, setW, 1, 0)
		u.SettingsHolder.Position = UDim2.new(1, -DOCK_RESERVE, 0, 0)
		u.SetLine.Position = UDim2.new(1, -(setW + DOCK_RESERVE), 0.5, 0)
		self.NavList.Size = UDim2.new(1, -(setW + DOCK_RESERVE + 2), 1, 0)
		for _, e in ipairs(self._entries) do e.SetRail(rail) end

		local showPill = w >= 600
		local ctrlW = showPill and 190 or 68
		u.Perf.Visible = showPill
		u.Controls.Size = UDim2.new(0, ctrlW, 1, 0)
		local sw = w - (brandW + ctrlW + 24)
		u.SearchBar.Position = UDim2.new(0, brandW, 0.5, 0)
		u.SearchBar.Size = UDim2.new(1, -(brandW + ctrlW + 24), 0, 32)
		local hint = (sw >= 230) and not UIS.TouchEnabled
		u.Hint.Visible = hint
		u.SearchBox.Size = UDim2.new(1, hint and -84 or -38, 1, 0)

		local compact = w < 560
		for _, e in ipairs(self._entries) do e.Page.SetCompact(compact) end
	end

	function BulbGui:_createShadow(ScreenGui, size)
		local Shadow = Instance.new("ImageLabel")
		Shadow.Name = "Shadow"
		Shadow.BackgroundTransparency = 1
		Shadow.Image = "rbxassetid://5554236805"
		Shadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
		Shadow.ImageTransparency = 0.45
		Shadow.ScaleType = Enum.ScaleType.Slice
		Shadow.SliceCenter = Rect.new(23, 23, 277, 277)
		Shadow.Parent = ScreenGui
		local viewport = workspace.CurrentCamera.ViewportSize
		Shadow.Size = UDim2.new(0, size.X, 0, size.Y)
		Shadow.Position = UDim2.new(0, math.floor((viewport.X - size.X) / 2), 0, math.floor((viewport.Y - size.Y) / 2))
		return Shadow
	end

	function BulbGui:_createMainFrame(Shadow)
		local Main = Instance.new("Frame")
		Main.Name = "Main"
		Main.Size = UDim2.new(1, -P * 2, 1, -P * 2)
		Main.Position = UDim2.new(0.5, 0, 0.5, 0)
		Main.AnchorPoint = Vector2.new(0.5, 0.5)
		Main.BorderSizePixel = 0
		Main.Active = true
		Main.ClipsDescendants = true
		bind(Main, "BackgroundColor3", "bg900")
		Main.Parent = Shadow
		corner(Main, 14)
		stroke(Main, "border", 1)
		return Main
	end

	function BulbGui:_createToggleButton(ScreenGui)
		local Btn = Instance.new("TextButton")
		Btn.Name = "ToggleBtn"
		Btn.Size = UDim2.new(0, 48, 0, 48)
		Btn.Position = UDim2.new(0, 16, 0, 64)
		Btn.Text = ""
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		Btn.ZIndex = 50
		bind(Btn, "BackgroundColor3", "bg900")
		Btn.Parent = ScreenGui
		corner(Btn, 24)
		stroke(Btn, "acc", 2)

		local Grad = Instance.new("UIGradient")
		Grad.Rotation = 45
		bind(Grad, "Color", function() return ColorSequence.new(T.bg850, T.soft) end)
		Grad.Parent = Btn

		local Scale = Instance.new("UIScale")
		Scale.Parent = Btn

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 22, 0, 22)
		Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
		Icon.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://10723434711"
		Icon.ZIndex = 51
		bind(Icon, "ImageColor3", "acc")
		Icon.Parent = Btn

		local Dot = Instance.new("Frame")
		Dot.Size = UDim2.new(0, 11, 0, 11)
		Dot.Position = UDim2.new(1, -1, 0, 1)
		Dot.AnchorPoint = Vector2.new(1, 0)
		Dot.BorderSizePixel = 0
		Dot.BackgroundColor3 = T.ok
		Dot.ZIndex = 52
		Dot.Parent = Btn
		corner(Dot, 6)
		stroke(Dot, "bg900", 2)

		local Pill = Instance.new("Frame")
		Pill.Size = UDim2.new(0, 96, 0, 18)
		Pill.Position = UDim2.new(0.5, 0, 1, 8)
		Pill.AnchorPoint = Vector2.new(0.5, 0)
		Pill.BorderSizePixel = 0
		Pill.Visible = false
		Pill.ZIndex = 51
		bind(Pill, "BackgroundColor3", "bg900")
		Pill.Parent = Btn
		corner(Pill, 9)
		stroke(Pill, "border", 1)
		local PillText = label(Pill, {
			Size = UDim2.new(1, 0, 1, 0), Text = "", Font = F_C, TextSize = 9, RichText = true, ZIndex = 52,
		}, "text")

		local ui = self._ui
		ui.Dot, ui.Pill, ui.PillText = Dot, Pill, PillText

		local hovering = false
		Btn.MouseButton1Click:Connect(function()
			if self._toggleMoved then
				self._toggleMoved = false
				return
			end
			self:_toggleWindow()
		end)
		Btn.MouseEnter:Connect(function()
			hovering = true
			smoothTween(Scale, {Scale = 1.1}, 0.15)
			smoothTween(Icon, {Rotation = 15}, 0.2)
			smoothTween(Grad, {Rotation = 225}, 0.4)
		end)
		Btn.MouseLeave:Connect(function()
			hovering = false
			smoothTween(Scale, {Scale = 1}, 0.15)
			smoothTween(Icon, {Rotation = 0}, 0.2)
			smoothTween(Grad, {Rotation = 45}, 0.4)
		end)
		Btn.MouseButton1Down:Connect(function() smoothTween(Scale, {Scale = 0.9}, 0.08) end)
		Btn.MouseButton1Up:Connect(function() smoothTween(Scale, {Scale = hovering and 1.1 or 1}, 0.12) end)

		local dragging = false
		local dragInput, dragStart, startPos
		Btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				self._toggleMoved = false
				dragStart = input.Position
				startPos = Btn.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		Btn.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		self:_conn(UIS.InputChanged, function(input)
			if input == dragInput and dragging then
				local delta = input.Position - dragStart
				if delta.Magnitude > 6 then self._toggleMoved = true end
				if self._toggleMoved then
					local vp = workspace.CurrentCamera.ViewportSize
					local nx = math.clamp(startPos.X.Offset + delta.X, 0, math.max(0, vp.X - 48))
					local ny = math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(0, vp.Y - 48))
					Btn.Position = UDim2.new(0, nx, 0, ny)
				end
			end
		end)
		return Btn
	end

	function BulbGui:_createNotifHolder(ScreenGui, position)
		local pos = string.lower(tostring(position or "topright"))
		local bottom = string.find(pos, "bottom", 1, true) ~= nil
		local left = string.find(pos, "left", 1, true) ~= nil

		local Holder = Instance.new("Frame")
		Holder.Name = "NotifHolder"
		Holder.Size = UDim2.new(0, 260, 1, -24)
		Holder.Position = UDim2.new(left and 0 or 1, left and 12 or -12, bottom and 1 or 0, bottom and -12 or 12)
		Holder.AnchorPoint = Vector2.new(left and 0 or 1, bottom and 1 or 0)
		Holder.BackgroundTransparency = 1
		Holder.BorderSizePixel = 0
		Holder.ZIndex = 200
		Holder.Parent = ScreenGui

		local Layout = Instance.new("UIListLayout")
		Layout.Padding = UDim.new(0, 8)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.HorizontalAlignment = left and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right
		Layout.VerticalAlignment = bottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
		Layout.Parent = Holder
		return Holder
	end

	function BulbGui:_createResizeHandle(Shadow)
		local Handle = Instance.new("TextButton")
		Handle.Name = "ResizeHandle"
		Handle.Size = UDim2.new(0, 22, 0, 22)
		Handle.Position = UDim2.new(1, -P - 4, 1, -P - 4)
		Handle.AnchorPoint = Vector2.new(1, 1)
		Handle.BackgroundTransparency = 0.3
		Handle.BorderSizePixel = 0
		Handle.Text = ""
		Handle.AutoButtonColor = false
		Handle.ZIndex = 10
		bind(Handle, "BackgroundColor3", "acc")
		Handle.Parent = Shadow
		corner(Handle, 6)

		local function bar(w, x, y)
			local B = Instance.new("Frame")
			B.Size = UDim2.new(0, w, 0, 2)
			B.Position = UDim2.new(0, x, 0, y)
			B.BorderSizePixel = 0
			B.Rotation = -45
			B.ZIndex = 11
			bind(B, "BackgroundColor3", "bg950")
			B.Parent = Handle
		end
		bar(12, 5, 10)
		bar(7, 10, 14)

		Handle.MouseEnter:Connect(function()
			smoothTween(Handle, {BackgroundTransparency = 0}, 0.15)
			UIS.MouseIcon = "rbxasset://SystemCursors/SizeNWSE"
		end)
		Handle.MouseLeave:Connect(function()
			smoothTween(Handle, {BackgroundTransparency = 0.3}, 0.15)
			UIS.MouseIcon = ""
		end)

		local resizing = false
		local startPos, startSize
		Handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				resizing = true
				startPos = input.Position
				startSize = Shadow.AbsoluteSize
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						resizing = false
						UIS.MouseIcon = ""
						if self._saveConfig then pcall(function() self:_saveConfig() end) end
					end
				end)
			end
		end)
		self:_conn(UIS.InputChanged, function(input)
			if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - startPos
				local minW, minH, maxW, maxH = self:_limits()
				local newWidth = math.clamp(startSize.X + delta.X, minW, maxW)
				local newHeight = math.clamp(startSize.Y + delta.Y, minH, maxH)
				Shadow.Size = UDim2.new(0, newWidth, 0, newHeight)
				if self._savedFlags then
					self._savedFlags["_WindowWidth"] = newWidth
					self._savedFlags["_WindowHeight"] = newHeight
				end
			end
		end)
		return Handle
	end

	function BulbGui:_registerNav(name, icon, page, order, holder, autoClick)
		local active = false
		local Btn = Instance.new("TextButton")
		Btn.Name = "Nav_" .. name
		Btn.Size = UDim2.new(0, 64, 0, DOCK_H - 10)
		Btn.Text = ""
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		Btn.LayoutOrder = order
		bind(Btn, "BackgroundColor3", function() return active and T.soft or T.bg850 end)
		Btn.BackgroundTransparency = 1
		if holder then
			Btn.AnchorPoint = Vector2.new(0.5, 0.5)
			Btn.Position = UDim2.new(0.5, 0, 0.5, 0)
		end
		Btn.Parent = holder or self.NavList
		corner(Btn, 10)
		local S = stroke(Btn, function() return active and T.accBorder or T.border end, 1, 1)

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 18, 0, 18)
		Icon.Position = UDim2.new(0.5, 0, 0, 6)
		Icon.AnchorPoint = Vector2.new(0.5, 0)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://" .. tostring(icon or 4483362458)
		bind(Icon, "ImageColor3", function() return active and T.acc or T.dim end)
		Icon.Parent = Btn

		local Label = label(Btn, {
			Size = UDim2.new(1, -6, 0, 14), Position = UDim2.new(0, 3, 0, 26), Text = name,
			Font = F_M, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd,
		}, function() return active and T.acc or T.dim end)
		trk(Label, "Text", name)

		local Indicator = Instance.new("Frame")
		Indicator.Size = UDim2.new(0, 18, 0, 2)
		Indicator.Position = UDim2.new(0.5, 0, 1, -3)
		Indicator.AnchorPoint = Vector2.new(0.5, 0)
		Indicator.BorderSizePixel = 0
		Indicator.BackgroundTransparency = 1
		bind(Indicator, "BackgroundColor3", "acc")
		Indicator.Parent = Btn
		corner(Indicator, 1)

		local Badge = label(Btn, {
			Size = UDim2.new(0, 18, 0, 13), Position = UDim2.new(1, -2, 0, 2), AnchorPoint = Vector2.new(1, 0),
			Text = "", Font = F_C, TextSize = 9, BackgroundTransparency = 0, Visible = false,
		}, "dim")
		bind(Badge, "BackgroundColor3", "bg950")
		corner(Badge, 7)

		local entry = {Name = name, Page = page, Btn = Btn, Label = Label, Icon = Icon, Badge = Badge, Frame = page.Scroll}

		function entry.SetActive(on)
			active = on
			smoothTween(Btn, {BackgroundTransparency = on and 0 or 1, BackgroundColor3 = on and T.soft or T.bg850}, 0.2)
			smoothTween(S, {Transparency = on and 0 or 1, Color = on and T.accBorder or T.border}, 0.2)
			smoothTween(Icon, {ImageColor3 = on and T.acc or T.dim}, 0.2)
			smoothTween(Label, {TextColor3 = on and T.acc or T.dim}, 0.2)
			smoothTween(Indicator, {BackgroundTransparency = on and 0 or 1}, 0.2)
			Label.Font = on and F_B or F_M
		end
		function entry.SetRail(rail)
			Label.Visible = not rail
			Badge.Visible = (not rail) and page.GetCount() > 0
			Btn.Size = UDim2.new(0, rail and 42 or 64, 0, DOCK_H - 10)
			Icon.Position = rail and UDim2.new(0.5, 0, 0.5, 0) or UDim2.new(0.5, 0, 0, 6)
			Icon.AnchorPoint = rail and Vector2.new(0.5, 0.5) or Vector2.new(0.5, 0)
		end

		page.OnCount = function(n)
			Badge.Text = tostring(n)
			Badge.Visible = n > 0 and not self._rail
		end
		page.UpdateCount()

		Btn.MouseEnter:Connect(function()
			if not active then smoothTween(Btn, {BackgroundTransparency = 0.5}, 0.12) end
		end)
		Btn.MouseLeave:Connect(function()
			if not active then smoothTween(Btn, {BackgroundTransparency = 1}, 0.12) end
		end)

		if autoClick then
			Btn.MouseButton1Click:Connect(function() self:_selectTab(entry) end)
		end

		table.insert(self._entries, entry)
		return entry
	end

	function BulbGui:_selectTab(entry)
		if not entry or not self._entries then return end
		local changed = self._activeTab ~= entry
		self._activeTab = entry
		for _, e in ipairs(self._entries) do
			local on = e == entry
			e.SetActive(on)
			if on then
				e.Page.Scroll.Visible = true
				if changed then
					e.Page.Scroll.Position = UDim2.new(0, 0, 0, 10)
					smoothTween(e.Page.Scroll, {Position = UDim2.new(0, 0, 0, 0)}, 0.25)
				end
				e.Page.Filter(self._query or "")
			else
				e.Page.Scroll.Visible = false
			end
		end
	end

	function BulbGui:_search(q)
		q = string.lower(q or "")
		self._query = q
		local counts = {}
		for _, e in ipairs(self._entries) do
			counts[e] = e.Page.Filter(q)
		end
		if q ~= "" and self._activeTab and counts[self._activeTab] == 0 then
			for _, e in ipairs(self._entries) do
				if counts[e] > 0 then
					self:_selectTab(e)
					break
				end
			end
		end
	end

	function BulbGui:Init(config)
		if type(config) == "string" then
			config = {Name = config}
		elseif type(config) ~= "table" then
			config = {}
		end
		if CoreGui:FindFirstChild("HubGui") then
			CoreGui.HubGui:Destroy()
		end
		if self._conns then
			for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
		end
		self._conns = {}
		table.clear(bindings)
		self:_initConfigSystem(config)

		local savedLang = normalizeLang(config.Language or self._savedFlags["_Language"])
		self._savedFlags["_Language"] = savedLang
		currentLang = savedLang
		self._lang = savedLang
		translatables = {}
		table.clear(transQueue)
		transWorking = false
		transBackoff = 0
		transEmail = config.TranslateEmail and tostring(config.TranslateEmail) or nil
		transSource = "Autodetect"
		if type(config.SourceLanguage) == "string" and config.SourceLanguage ~= "" then
			local sl = normalizeLang(config.SourceLanguage)
			if LANG_CODES[sl] and LANG_CODES[sl] ~= "" then
				transSource = LANG_CODES[sl]
			elseif string.lower(config.SourceLanguage) ~= "autodetect" and #config.SourceLanguage <= 5 then
				transSource = string.lower(config.SourceLanguage)
			end
		end
		local savedCache = self._savedFlags["_TransCache"]
		transCache = type(savedCache) == "table" and savedCache or {}
		transDirty = false

		local reqVer = toNum(config.Version, nil)
		local ver = GUI_VERSION
		if reqVer ~= nil and reqVer == reqVer then
			ver = math.max(0, math.floor(reqVer))
			if ver > GUI_VERSION then
				warn("[HubGui] Version " .. ver .. " exceeds GUI version " .. GUI_VERSION .. ", using " .. GUI_VERSION .. " instead.")
				ver = GUI_VERSION
			end
		end
		self._version = ver
		self._gate = false

		local themeDef = findTheme(config.Theme or self._savedFlags["_Theme"])
		setPalette(themeDef)
		self._themeName = themeDef.Name

		self._holdDelete = toBool(config.HoldToDelete, true)
		self._holdTime = math.max(0.2, toNum(config.HoldDeleteTime, 0.8))
		self._resizable = toBool(config.Resizable, true)
		self._searchEnabled = toBool(config.Search, true)
		self._defaultTab = config.DefaultTab

		self._entries, self._activeTab, self._query = {}, nil, ""
		self._minimized, self._animating, self._rail = false, false, nil
		self._open = true
		self._lastTab = nil
		self._showStats = config.ShowStats ~= false
		self._fps, self._ping = 0, 0
		self.Tabs = {}
		self.ActiveNotifs = {}

		local name = tostring(config.Name or "JHGui")
		self:_showLoadNotification(config, name)
		local size = self:_calculateSize(config)
		local ScreenGui = self:_createScreenGui()
		local Shadow = self:_createShadow(ScreenGui, size)

		do
			local viewport = workspace.CurrentCamera.ViewportSize
			local w, h = self:_savedSizeOrDefault()
			Shadow.Size = UDim2.new(0, w, 0, h)
			Shadow.Position = UDim2.new(0, math.floor((viewport.X - w) / 2), 0, math.floor((viewport.Y - h) / 2))
		end

		local Main = self:_createMainFrame(Shadow)
		local ui = {}
		self._ui = ui

		local Glow = Instance.new("Frame")
		Glow.Size = UDim2.new(1, -40, 0, 1)
		Glow.Position = UDim2.new(0, 20, 0, 0)
		Glow.BackgroundTransparency = 0.5
		Glow.BorderSizePixel = 0
		Glow.ZIndex = 5
		bind(Glow, "BackgroundColor3", "acc")
		Glow.Parent = Main

		local Header = Instance.new("Frame")
		Header.Name = "Header"
		Header.Size = UDim2.new(1, 0, 0, TOP_H)
		Header.BorderSizePixel = 0
		bind(Header, "BackgroundColor3", "bg950")
		Header.Parent = Main

		local HeadLine = Instance.new("Frame")
		HeadLine.Size = UDim2.new(1, 0, 0, 1)
		HeadLine.Position = UDim2.new(0, 0, 1, -1)
		HeadLine.BorderSizePixel = 0
		bind(HeadLine, "BackgroundColor3", "border")
		HeadLine.Parent = Header

		local Brand = Instance.new("Frame")
		Brand.Name = "Brand"
		Brand.Size = UDim2.new(0, 156, 1, 0)
		Brand.BackgroundTransparency = 1
		Brand.Parent = Header

		local BrandIcon = Instance.new("Frame")
		BrandIcon.Size = UDim2.new(0, 28, 0, 28)
		BrandIcon.Position = UDim2.new(0, 12, 0.5, 0)
		BrandIcon.AnchorPoint = Vector2.new(0, 0.5)
		BrandIcon.BorderSizePixel = 0
		bind(BrandIcon, "BackgroundColor3", "soft")
		BrandIcon.Parent = Brand
		corner(BrandIcon, 8)
		stroke(BrandIcon, "accBorder", 1)
		local BIcon = Instance.new("ImageLabel")
		BIcon.Size = UDim2.new(0, 15, 0, 15)
		BIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
		BIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		BIcon.BackgroundTransparency = 1
		BIcon.Image = "rbxassetid://" .. tostring(config.Icon or "10723434711")
		bind(BIcon, "ImageColor3", "acc")
		BIcon.Parent = BrandIcon

		local BrandText = Instance.new("Frame")
		BrandText.Size = UDim2.new(1, -48, 1, 0)
		BrandText.Position = UDim2.new(0, 48, 0, 0)
		BrandText.BackgroundTransparency = 1
		BrandText.Parent = Brand
		label(BrandText, {
			Size = UDim2.new(1, -4, 0, 16), Position = UDim2.new(0, 0, 0, 10), Text = name,
			Font = F_B, TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "white")
		local badgeText = tostring(config.Badge or ("v" .. TVersion))
		if config.Subtitle then badgeText = badgeText .. " · " .. tostring(config.Subtitle) end
		label(BrandText, {
			Size = UDim2.new(1, -4, 0, 12), Position = UDim2.new(0, 0, 0, 28), Text = badgeText,
			Font = F_C, TextSize = 9, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "acc")

		local toggleKey = config.ToggleKey
		if typeof(toggleKey) ~= "EnumItem" then toggleKey = Enum.KeyCode.RightShift end

		local Dock = Instance.new("Frame")
		Dock.Name = "Dock"
		Dock.Size = UDim2.new(1, 0, 0, DOCK_H)
		Dock.Position = UDim2.new(0, 0, 1, -DOCK_H)
		Dock.BorderSizePixel = 0
		bind(Dock, "BackgroundColor3", "bg950")
		Dock.Parent = Main

		local DockLine = Instance.new("Frame")
		DockLine.Size = UDim2.new(1, 0, 0, 1)
		DockLine.BorderSizePixel = 0
		bind(DockLine, "BackgroundColor3", "border")
		DockLine.Parent = Dock

		local NavList = Instance.new("ScrollingFrame")
		NavList.Name = "NavList"
		NavList.Size = UDim2.new(1, -(SET_W + DOCK_RESERVE + 2), 1, 0)
		NavList.Position = UDim2.new(0, 0, 0, 0)
		NavList.BackgroundTransparency = 1
		NavList.BorderSizePixel = 0
		NavList.ScrollBarThickness = 0
		NavList.ScrollingDirection = Enum.ScrollingDirection.X
		NavList.CanvasSize = UDim2.new(0, 0, 0, 0)
		NavList.AutomaticCanvasSize = Enum.AutomaticSize.X
		NavList.Parent = Dock
		local NL = Instance.new("UIListLayout")
		NL.FillDirection = Enum.FillDirection.Horizontal
		NL.VerticalAlignment = Enum.VerticalAlignment.Center
		NL.Padding = UDim.new(0, 4)
		NL.SortOrder = Enum.SortOrder.LayoutOrder
		NL.Parent = NavList
		local NPadL = Instance.new("UIPadding")
		NPadL.PaddingLeft = UDim.new(0, 8)
		NPadL.PaddingRight = UDim.new(0, 8)
		NPadL.Parent = NavList
		NavList.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseWheel then
				NavList.CanvasPosition = Vector2.new(math.max(0, NavList.CanvasPosition.X - input.Position.Z * 40), 0)
			end
		end)

		local SetLine = Instance.new("Frame")
		SetLine.Size = UDim2.new(0, 1, 0, 28)
		SetLine.Position = UDim2.new(1, -(SET_W + DOCK_RESERVE), 0.5, 0)
		SetLine.AnchorPoint = Vector2.new(0.5, 0.5)
		SetLine.BorderSizePixel = 0
		bind(SetLine, "BackgroundColor3", "border")
		SetLine.Parent = Dock
		local SettingsHolder = Instance.new("Frame")
		SettingsHolder.Name = "SettingsHolder"
		SettingsHolder.Size = UDim2.new(0, SET_W, 1, 0)
		SettingsHolder.Position = UDim2.new(1, -DOCK_RESERVE, 0, 0)
		SettingsHolder.AnchorPoint = Vector2.new(1, 0)
		SettingsHolder.BackgroundTransparency = 1
		SettingsHolder.Parent = Dock

		local Sidebar = Dock
		local Workspace = Main
		local TopBar = Header

		local SearchBar = Instance.new("Frame")
		SearchBar.Size = UDim2.new(1, -218, 0, 32)
		SearchBar.Position = UDim2.new(0, 156, 0.5, 0)
		SearchBar.AnchorPoint = Vector2.new(0, 0.5)
		SearchBar.BorderSizePixel = 0
		SearchBar.Visible = self._searchEnabled
		bind(SearchBar, "BackgroundColor3", "bg850")
		SearchBar.Parent = Header
		corner(SearchBar, 16)
		local SStroke = stroke(SearchBar, "border", 1)

		local Ring = Instance.new("Frame")
		Ring.Size = UDim2.new(0, 10, 0, 10)
		Ring.Position = UDim2.new(0, 12, 0.5, -6)
		Ring.BackgroundTransparency = 1
		Ring.Parent = SearchBar
		corner(Ring, 5)
		stroke(Ring, "acc", 1.5)
		local SHandle = Instance.new("Frame")
		SHandle.Size = UDim2.new(0, 5, 0, 2)
		SHandle.Position = UDim2.new(0, 20, 0.5, 5)
		SHandle.Rotation = 45
		SHandle.BorderSizePixel = 0
		bind(SHandle, "BackgroundColor3", "acc")
		SHandle.Parent = SearchBar

		local SearchBox = Instance.new("TextBox")
		SearchBox.Size = UDim2.new(1, -84, 1, 0)
		SearchBox.Position = UDim2.new(0, 34, 0, 0)
		SearchBox.BackgroundTransparency = 1
		SearchBox.Text = ""
		SearchBox.PlaceholderText = "Search modules, toggles..."
		SearchBox.ClearTextOnFocus = false
		SearchBox.Font = F_R
		SearchBox.TextSize = 12
		SearchBox.TextXAlignment = LEFT
		bind(SearchBox, "TextColor3", "text")
		bind(SearchBox, "PlaceholderColor3", "dim2")
		SearchBox.Parent = SearchBar
		SearchBox.Focused:Connect(function() smoothTween(SStroke, {Color = T.acc}, 0.15) end)
		SearchBox.FocusLost:Connect(function() smoothTween(SStroke, {Color = T.border}, 0.15) end)
		SearchBox:GetPropertyChangedSignal("Text"):Connect(function() self:_search(SearchBox.Text) end)

		local Hint = label(SearchBar, {
			Size = UDim2.new(0, 46, 0, 18), Position = UDim2.new(1, -10, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
			Text = "Ctrl+K", Font = F_C, TextSize = 10, BackgroundTransparency = 0,
		}, "dim")
		bind(Hint, "BackgroundColor3", "bg800")
		corner(Hint, 9)

		local Controls = Instance.new("Frame")
		Controls.Size = UDim2.new(0, 190, 1, 0)
		Controls.Position = UDim2.new(1, -12, 0, 0)
		Controls.AnchorPoint = Vector2.new(1, 0)
		Controls.BackgroundTransparency = 1
		Controls.Parent = Header
		local CL = Instance.new("UIListLayout")
		CL.FillDirection = Enum.FillDirection.Horizontal
		CL.HorizontalAlignment = Enum.HorizontalAlignment.Right
		CL.VerticalAlignment = Enum.VerticalAlignment.Center
		CL.Padding = UDim.new(0, 6)
		CL.SortOrder = Enum.SortOrder.LayoutOrder
		CL.Parent = Controls

		local Perf = Instance.new("Frame")
		Perf.Size = UDim2.new(0, 118, 0, 28)
		Perf.LayoutOrder = 1
		Perf.BorderSizePixel = 0
		bind(Perf, "BackgroundColor3", "bg850")
		Perf.Parent = Controls
		corner(Perf, 14)
		stroke(Perf, "border", 1)
		local Bars = {}
		local barH = {5, 8, 11, 14}
		for i = 1, 4 do
			local b = Instance.new("Frame")
			b.Size = UDim2.new(0, 3, 0, barH[i])
			b.AnchorPoint = Vector2.new(0, 1)
			b.Position = UDim2.new(0, 11 + (i - 1) * 5, 1, -7)
			b.BorderSizePixel = 0
			bind(b, "BackgroundColor3", "border")
			b.Parent = Perf
			corner(b, 1)
			Bars[i] = b
		end
		local PerfText = label(Perf, {
			Size = UDim2.new(1, -36, 1, 0), Position = UDim2.new(0, 34, 0, 0), Text = "", Font = F_C,
			TextSize = 10, RichText = true, TextXAlignment = LEFT,
		}, "text")

		local function ctrlBtn(text, order, hoverBg, hoverText, size)
			local B = Instance.new("TextButton")
			B.Size = UDim2.new(0, 28, 0, 28)
			B.Text = text
			B.Font = F_B
			B.TextSize = size or 13
			B.AutoButtonColor = false
			B.BorderSizePixel = 0
			B.LayoutOrder = order
			bind(B, "BackgroundColor3", "bg850")
			bind(B, "TextColor3", "dim")
			B.Parent = Controls
			corner(B, 14)
			stroke(B, "border", 1)
			B.MouseEnter:Connect(function() smoothTween(B, {BackgroundColor3 = hoverBg(), TextColor3 = hoverText()}, 0.15) end)
			B.MouseLeave:Connect(function() smoothTween(B, {BackgroundColor3 = T.bg850, TextColor3 = T.dim}, 0.15) end)
			return B
		end
		local MinBtn = ctrlBtn("-", 2, function() return T.soft end, function() return T.acc end, 16)
		local CloseBtn = ctrlBtn("X", 3, function() return T.bg850:Lerp(T.red, 0.25) end, function() return T.red end, 12)
		MinBtn.MouseButton1Click:Connect(function() self:_setMinimized(not self._minimized) end)
		CloseBtn.MouseButton1Click:Connect(function() self:_hideWindow() end)

		local Pages = Instance.new("Frame")
		Pages.Name = "Pages"
		Pages.Size = UDim2.new(1, 0, 1, -(TOP_H + DOCK_H))
		Pages.Position = UDim2.new(0, 0, 0, TOP_H)
		Pages.BackgroundTransparency = 1
		Pages.ClipsDescendants = true
		Pages.Parent = Main

		ui.BrandText, ui.BrandIcon, ui.Brand, ui.Header, ui.Dock = BrandText, BrandIcon, Brand, Header, Dock
		ui.Perf, ui.Controls, ui.SearchBar, ui.SearchBox, ui.Hint = Perf, Controls, SearchBar, SearchBox, Hint
		ui.NavList, ui.SettingsHolder, ui.SetLine = NavList, SettingsHolder, SetLine

		local ToggleBtn = self:_createToggleButton(ScreenGui)
		ToggleBtn.Visible = toBool(config.ToggleButton, true)
		if typeof(config.ToggleButtonPosition) == "UDim2" then
			ToggleBtn.Position = config.ToggleButtonPosition
		end
		if toBool(config.Draggable, true) then
			self:_setupDraggableWindow({Header}, Shadow)
		end
		local ResizeHandle = self:_createResizeHandle(Shadow)
		ResizeHandle.Visible = self._resizable

		self.ScreenGui = ScreenGui
		self.Main = Main
		self.Shadow = Shadow
		self.Sidebar = Sidebar
		self.Workspace = Workspace
		self.Pages = Pages
		self.NavList = NavList
		self.Content = Pages
		self.TabScroll = NavList
		self.ToggleBtn = ToggleBtn
		self.ResizeHandle = ResizeHandle
		self.SearchBox = SearchBox
		self.NotifHolder = self:_createNotifHolder(ScreenGui, config.NotifyPosition)

		self:_conn(Main:GetPropertyChangedSignal("AbsoluteSize"), function() self:_applyLayout() end)

		local frames, acc = 0, 0
		self:_conn(RunService.RenderStepped, function(dt)
			frames += 1
			acc += dt
			if acc >= 0.5 then
				local fps = math.floor(frames / acc + 0.5)
				frames, acc = 0, 0
				local ping = 0
				pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
				self._fps, self._ping = fps, ping
				local fc = fps >= 50 and T.ok or (fps >= 30 and T.warn or T.red)
				local pc = ping <= 0 and T.dim2 or (ping < 100 and T.ok or (ping < 180 and T.warn or T.red))
				local n = 0
				if ping > 0 then
					n = ping < 60 and 4 or (ping < 110 and 3 or (ping < 180 and 2 or 1))
				end
				local msText = ping > 0 and (ping .. "ms") or "--"
				local rich = string.format(
					'<font color="#%s">%d fps</font>  <font color="#%s">%s</font>',
					fc:ToHex(), fps, pc:ToHex(), msText
				)
				if Shadow.Visible and Perf.Visible then
					PerfText.Text = rich
					for i, b in ipairs(Bars) do
						b.BackgroundColor3 = i <= n and pc or T.border
					end
				end
				if ui.PillText and ui.Pill.Visible then
					ui.PillText.Text = rich
				end
			end
		end)

		self:_conn(UIS.InputBegan, function(input, gpe)
			if self._searchEnabled and input.KeyCode == Enum.KeyCode.K and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
				if Shadow.Visible then
					task.defer(function()
						SearchBox:CaptureFocus()
						SearchBox.Text = self._query or ""
					end)
				end
			end
		end)

		local SettingsPage = buildPage(Pages, "Settings", "Manage theme, shortcuts and interface preferences.")
		self.SettingsContent = SettingsPage.Loose
		self.SettingsEntry = self:_registerNav("Settings", 10723407389, SettingsPage, 10000, SettingsHolder, true)

		local gameName = "Unknown"
		pcall(function()
			gameName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
		end)
		self:CreateSettingsParagraph({
			Title = "Information",
			Compact = true,
			NoTranslate = true,
			Content = {
				{Name = "HubGui Version", Value = tostring(TVersion), Type = "text"},
				{Name = "Style", Value = STYLE_NAME, Type = "text"},
				{Name = "GUI Version", Value = tostring(GUI_VERSION), Type = "text"},
				{Name = "Active Version", Value = tostring(self._version), Type = "text"},
				{Name = "Current User", Value = Players.LocalPlayer.Name, Type = "text"},
				{Name = "Game", Value = gameName, Type = "text"},
			},
		})

		self:CreateSettingsDropdown({
			Name = "Language",
			Description = "Select the interface language",
			Options = LANG_LIST,
			CurrentOption = currentLang,
			Flag = "_Language",
			Callback = function(opt)
				if type(opt) == "string" then BulbGui:SetLanguage(opt) end
			end
		})

		local themeNames = {}
		for _, def in ipairs(THEMES) do table.insert(themeNames, def.Name) end
		self:CreateSettingsDropdown({
			Name = "Theme",
			Description = "Switch the interface color skin",
			Options = themeNames,
			CurrentOption = self._themeName,
			Flag = "_Theme",
			Callback = function(opt)
				if type(opt) == "string" then BulbGui:SetTheme(opt) end
			end
		})
		self:CreateSettingsKeybind({
			Name = "UI Toggle Key",
			Description = "Show or hide the window",
			CurrentKeybind = toggleKey,
			Flag = "_ToggleKey",
			Callback = function() BulbGui:_toggleWindow() end
		})

		if toBool(config.StartHidden, false) then
			self._open = false
			Shadow.Visible = false
		end

		self:_updateLauncher()
		task.defer(function() self:_applyLayout() end)
		self._gate = true
		return self
	end

	function BulbGui:SetTheme(name)
		local def = findTheme(name)
		self._themeName = def.Name
		applyPalette(def, true)
		if self._savedFlags then
			self._savedFlags["_Theme"] = def.Name
			if self._saveConfig then pcall(function() self:_saveConfig() end) end
		end
	end

	function BulbGui:Destroy()
		if BulbGui._conns then
			for _, c in ipairs(BulbGui._conns) do pcall(function() c:Disconnect() end) end
		end
		BulbGui._conns = {}
		table.clear(bindings)
		clearQueue()
		translatables = {}
		if BulbGui.ScreenGui then pcall(function() BulbGui.ScreenGui:Destroy() end) end
		BulbGui.ScreenGui, BulbGui.Main, BulbGui.Shadow, BulbGui.NotifHolder = nil, nil, nil, nil
		BulbGui.Tabs, BulbGui._entries, BulbGui._lastTab, BulbGui.Pages = {}, {}, nil, nil
	end

	function BulbGui:Notify(config)
		config = config or {}
		if type(config) == "string" then config = {Content = config} end
		if config.Title and not config.Content then
			config.Content = config.Title
			config.Title = nil
		end
		local title = toStr(config.Title, "Notification")
		local content = toStr(config.Content, "This is a notification")
		local duration = toNum(config.Duration, 3)
		local image = toStr(config.Image, "10723434711")
		if not self.NotifHolder or not alive(self.NotifHolder) then return end

		local list = BulbGui.ActiveNotifs
		list.n = (list.n or 0) + 1
		local id = list.n
		table.insert(list, id)

		local Notif = Instance.new("Frame")
		Notif.Name = "Notif_" .. id
		Notif.Size = UDim2.new(1, 0, 0, 0)
		Notif.AutomaticSize = Enum.AutomaticSize.Y
		Notif.BorderSizePixel = 0
		Notif.LayoutOrder = id
		Notif.ZIndex = 200
		bind(Notif, "BackgroundColor3", "bg850")
		Notif.Parent = self.NotifHolder
		corner(Notif, 12)
		stroke(Notif, "accBorder", 1)

		local Scale = Instance.new("UIScale")
		Scale.Scale = 0.7
		Scale.Parent = Notif
		TweenService:Create(Scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

		local NPad = Instance.new("UIPadding")
		NPad.PaddingLeft = UDim.new(0, 12)
		NPad.PaddingRight = UDim.new(0, 12)
		NPad.PaddingTop = UDim.new(0, 10)
		NPad.PaddingBottom = UDim.new(0, 10)
		NPad.Parent = Notif

		local NLayout = Instance.new("UIListLayout")
		NLayout.Padding = UDim.new(0, 5)
		NLayout.SortOrder = Enum.SortOrder.LayoutOrder
		NLayout.Parent = Notif

		local TitleRow = Instance.new("Frame")
		TitleRow.Size = UDim2.new(1, 0, 0, 18)
		TitleRow.BackgroundTransparency = 1
		TitleRow.LayoutOrder = 1
		TitleRow.Parent = Notif

		local NIcon = Instance.new("ImageLabel")
		NIcon.Size = UDim2.new(0, 16, 0, 16)
		NIcon.Position = UDim2.new(0, 0, 0.5, 0)
		NIcon.AnchorPoint = Vector2.new(0, 0.5)
		NIcon.BackgroundTransparency = 1
		NIcon.Image = "rbxassetid://" .. image
		bind(NIcon, "ImageColor3", "acc")
		NIcon.ZIndex = 201
		NIcon.Parent = TitleRow

		local NTitleLbl = label(TitleRow, {
			Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 24, 0, 0), Text = title, Font = F_B,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 201,
		}, "white")
		trk(NTitleLbl, "Text", title)

		local NContentLbl = label(Notif, {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = content, Font = F_R,
			TextSize = 12, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
			LayoutOrder = 2, ZIndex = 201,
		}, "dim")
		trk(NContentLbl, "Text", content)

		local ProgressBg = Instance.new("Frame")
		ProgressBg.Size = UDim2.new(1, 0, 0, 3)
		ProgressBg.BorderSizePixel = 0
		ProgressBg.LayoutOrder = 3
		ProgressBg.ZIndex = 201
		bind(ProgressBg, "BackgroundColor3", "border")
		ProgressBg.Parent = Notif
		corner(ProgressBg, 2)

		local ProgressFill = Instance.new("Frame")
		ProgressFill.Size = UDim2.new(1, 0, 1, 0)
		ProgressFill.BorderSizePixel = 0
		ProgressFill.ZIndex = 202
		bind(ProgressFill, "BackgroundColor3", "acc")
		ProgressFill.Parent = ProgressBg
		corner(ProgressFill, 2)
		TweenService:Create(ProgressFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 1, 0)}):Play()

		task.delay(duration, function()
			pcall(function()
				TweenService:Create(Scale, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0}):Play()
			end)
			task.wait(0.22)
			pcall(function() Notif:Destroy() end)
			local idx = table.find(list, id)
			if idx then table.remove(list, idx) end
		end)
	end

	function BulbGui:ConfirmationAction(config)
		config = config or {}
		if not self.ScreenGui or not alive(self.ScreenGui) then return end
		local title = tl(toStr(config.Title, "Confirmation"))
		local message = tl(toStr(config.Message, "Are you sure?"))
		local confirmText = tl(toStr(config.ConfirmText, "Yes"))
		local cancelText = tl(toStr(config.CancelText, "No"))
		local onConfirm = toFn(config.OnConfirm)
		local onCancel = toFn(config.OnCancel)

		local Overlay = Instance.new("Frame")
		Overlay.Size = UDim2.new(1, 0, 1, 0)
		Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		Overlay.BackgroundTransparency = 1
		Overlay.BorderSizePixel = 0
		Overlay.ZIndex = 100
		Overlay.Active = true
		Overlay.Parent = self.ScreenGui
		smoothTween(Overlay, {BackgroundTransparency = 0.5}, 0.2)

		local dialogW = 300
		local okSize, msgSize = pcall(function()
			return TextService:GetTextSize(message, 13, F_R, Vector2.new(dialogW - 32, 1000))
		end)
		if not okSize then msgSize = Vector2.new(dialogW - 32, 40) end
		local dialogH = 48 + msgSize.Y + 14 + 34 + 16

		local Dialog = Instance.new("Frame")
		Dialog.Size = UDim2.new(0, dialogW, 0, dialogH)
		Dialog.Position = UDim2.new(0.5, 0, 0.5, 0)
		Dialog.AnchorPoint = Vector2.new(0.5, 0.5)
		Dialog.BorderSizePixel = 0
		Dialog.ZIndex = 101
		bind(Dialog, "BackgroundColor3", "bg850")
		Dialog.Parent = Overlay
		corner(Dialog, 14)
		stroke(Dialog, "accBorder", 1)

		local DScale = Instance.new("UIScale")
		DScale.Scale = 0.75
		DScale.Parent = Dialog
		TweenService:Create(DScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 20, 0, 20)
		Icon.Position = UDim2.new(0, 16, 0, 14)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://10723407389"
		Icon.ZIndex = 102
		bind(Icon, "ImageColor3", "acc")
		Icon.Parent = Dialog

		label(Dialog, {
			Size = UDim2.new(1, -60, 0, 20), Position = UDim2.new(0, 44, 0, 14), Text = title, Font = F_B,
			TextSize = 15, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 102,
		}, "white")

		label(Dialog, {
			Size = UDim2.new(1, -32, 0, msgSize.Y), Position = UDim2.new(0, 16, 0, 46), Text = message, Font = F_R,
			TextSize = 13, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 102,
		}, "dim")

		local ButtonContainer = Instance.new("Frame")
		ButtonContainer.Size = UDim2.new(1, -32, 0, 34)
		ButtonContainer.Position = UDim2.new(0, 16, 1, -50)
		ButtonContainer.BackgroundTransparency = 1
		ButtonContainer.ZIndex = 102
		ButtonContainer.Parent = Dialog

		local ButtonLayout = Instance.new("UIListLayout")
		ButtonLayout.FillDirection = Enum.FillDirection.Horizontal
		ButtonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		ButtonLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ButtonLayout.Padding = UDim.new(0, 8)
		ButtonLayout.Parent = ButtonContainer

		local function makeBtn(text, bg, hover, order)
			local B = Instance.new("TextButton")
			B.Size = UDim2.new(0, 84, 0, 34)
			B.BackgroundColor3 = bg
			B.Text = text
			B.TextColor3 = T.white
			B.Font = F_B
			B.TextSize = 13
			B.TextTruncate = Enum.TextTruncate.AtEnd
			B.AutoButtonColor = false
			B.LayoutOrder = order
			B.ZIndex = 102
			B.Parent = ButtonContainer
			corner(B, 10)
			B.MouseEnter:Connect(function() smoothTween(B, {BackgroundColor3 = hover}, 0.15) end)
			B.MouseLeave:Connect(function() smoothTween(B, {BackgroundColor3 = bg}, 0.15) end)
			return B
		end

		local single = config.Single == true
		local CancelBtn = (not single) and makeBtn(cancelText, T.border, T.border:Lerp(T.acc, 0.3), 0) or nil
		local ConfirmBtn = single and makeBtn(confirmText, T.acc, T.accDark, 1) or makeBtn(confirmText, T.red, T.redDark, 1)

		local closed = false
		local function closeDialog()
			if closed then return end
			closed = true
			smoothTween(Overlay, {BackgroundTransparency = 1}, 0.15)
			TweenService:Create(DScale, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0.8}):Play()
			task.wait(0.16)
			Overlay:Destroy()
		end

		if CancelBtn then
			CancelBtn.MouseButton1Click:Connect(function()
				safe(onCancel)
				closeDialog()
			end)
		end
		ConfirmBtn.MouseButton1Click:Connect(function()
			safe(onConfirm)
			closeDialog()
		end)
		Overlay.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local mp = input.Position
				local dp, ds = Dialog.AbsolutePosition, Dialog.AbsoluteSize
				if mp.X < dp.X or mp.X > dp.X + ds.X or mp.Y < dp.Y or mp.Y > dp.Y + ds.Y then
					safe(onCancel)
					closeDialog()
				end
			end
		end)
	end

	local function removeTab(entry)
		if not entry or entry.Removed then return false end
		entry.Removed = true
		pcall(function() entry.Btn:Destroy() end)
		pcall(function() entry.Page.Scroll:Destroy() end)
		for i, tab in ipairs(BulbGui.Tabs or {}) do
			if tab == entry then table.remove(BulbGui.Tabs, i) break end
		end
		for i, e in ipairs(BulbGui._entries or {}) do
			if e == entry then table.remove(BulbGui._entries, i) break end
		end
		if BulbGui._lastTab and rawget(BulbGui._lastTab, "_entry") == entry then
			BulbGui._lastTab = nil
		end
		if BulbGui._activeTab == entry then
			BulbGui._activeTab = nil
			BulbGui:_selectTab(BulbGui.Tabs[1] or BulbGui.SettingsEntry)
		end
		pcall(function() BulbGui:_applyLayout() end)
		return true
	end

	local Impl = {}

	function Impl.CreateTab(self, cfg)
		if not BulbGui.Pages or not BulbGui.Tabs then
			error("call Init first")
		end
		local name = toStr(cfg.Name, "Tab")
		local icon = cfg.Icon or 4483362458

		local page = buildPage(BulbGui.Pages, name, cfg.Description and tostring(cfg.Description) or nil)
		local entry = BulbGui:_registerNav(name, icon, page, #BulbGui.Tabs + 1)
		entry.Content = page.Loose
		table.insert(BulbGui.Tabs, entry)

		local held = false
		local holdTimer = nil

		entry.Btn.MouseButton1Click:Connect(function()
			if held then
				held = false
				return
			end
			BulbGui:_selectTab(entry)
		end)
		entry.Btn.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if not BulbGui._holdDelete then return end
			if holdTimer then task.cancel(holdTimer) end
			holdTimer = task.delay(BulbGui._holdTime or 0.8, function()
				holdTimer = nil
				if not BulbGui._holdDelete then return end
				held = true
				BulbGui:DeleteTab(entry, true)
			end)
		end)
		entry.Btn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				if holdTimer then task.cancel(holdTimer); holdTimer = nil end
			end
		end)

		local isDefault = false
		local dt = BulbGui._defaultTab
		if dt ~= nil then
			if type(dt) == "number" then
				isDefault = (#BulbGui.Tabs == dt)
			else
				isDefault = string.lower(tostring(dt)) == string.lower(name)
			end
			if isDefault then BulbGui._defaultTab = nil end
		end

		if toBool(cfg.Expanded, false) or BulbGui._activeTab == nil or isDefault then
			BulbGui:_selectTab(entry)
		end
		BulbGui._rail = nil
		BulbGui:_applyLayout()

		local proxy = setmetatable({
			Name = name,
			TabContent = page.Loose,
			ContentLayout = page.LooseLayout,
			Frame = page.Scroll,
			Body = page.Loose,
			_entry = entry,
			Select = function() BulbGui:_selectTab(entry) end,
			Delete = function(a, b) return BulbGui:DeleteTab(entry, a == true or b == true) end,
			Destroy = function() return BulbGui:DeleteTab(entry, false) end,
			Exists = function() return not entry.Removed end,
			Collapse = noop,
			Expand = function() BulbGui:_selectTab(entry) end,
			Toggle = function() BulbGui:_selectTab(entry) end,
			IsCollapsed = function() return BulbGui._activeTab ~= entry end,
		}, {
			__index = BulbGui
		})
		entry.Proxy = proxy
		BulbGui._lastTab = proxy
		return proxy
	end

	function Impl.CreateSection(self, cfg)
		local text = toStr(cfg.Name, "Section")
		local description = cfg.Description and tostring(cfg.Description) or nil
		local _, container = getParent(self, cfg)
		if not container then return Null, Null end
		local page = pageByLoose[container]
		if not page then return Null, Null end
		local collapsed = false
		if cfg.Collapsed ~= nil then
			collapsed = toBool(cfg.Collapsed, false)
		elseif cfg.Expanded ~= nil then
			collapsed = not toBool(cfg.Expanded, true)
		end

		local Root, card = buildCard(page, {
			Text = text,
			Description = description,
			Icon = cfg.Icon,
			Collapsed = collapsed,
		})
		currentBody[container] = card.Body

		return Root, {
			Frame = Root,
			Body = card.Body,
			Collapse = function() card.SetCollapsed(true) end,
			Expand = function() card.SetCollapsed(false) end,
			Toggle = function() card.SetCollapsed(not card.IsCollapsed()) end,
			IsCollapsed = function() return card.IsCollapsed() end,
			Destroy = function()
				pcall(function() Root:Destroy() end)
				page.Request()
			end,
		}
	end

	function Impl.CreateButton(self, cfg)
		local text = toStr(cfg.Name, "Button")
		local callback = toFn(cfg.Callback)
		local hold = toFn(cfg.Hold)
		local onDelete = toFn(cfg.OnDelete)
		local deleteTitle = toStr(cfg.DeleteTitle, "Delete Button")
		local deleteMessage = toStr(cfg.DeleteMessage, "Are you sure you want to delete button '" .. text .. "'?")
		local deleteMode = toStr(cfg.DeleteMode, "none")
		local interactText = toStr(cfg.Interact, "Execute")
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local compact = not (description and description ~= "")
		local holder, flow = parent, nil
		if compact then
			flow = getFlow(parent)
			holder = flow.Frame
		else
			flowOf[parent] = nil
		end
		local ButtonFrame = makeRow(holder, 40)
		local function measureBtn(str)
			return math.clamp(measure(str, 12, F_B) + 24, 70, 170)
		end
		local adjustedWidth = measureBtn(interactText)
		local stacked = false

		local ButtonLabel = label(ButtonFrame, {
			Size = UDim2.new(1, -(adjustedWidth + 28), 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text,
			Font = F_M, TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		local nameEntry = trk(ButtonLabel, "Text", text)
		local bDesc = addDescription(ButtonFrame, ButtonLabel, description)
		fitRow(ButtonFrame, ButtonLabel, bDesc, ButtonFrame.Size.Y.Offset, 0)

		local Btn = Instance.new("TextButton")
		Btn.Size = UDim2.new(0, adjustedWidth, 0, 28)
		Btn.Position = UDim2.new(1, -adjustedWidth - 8, 0.5, 0)
		Btn.AnchorPoint = Vector2.new(0, 0.5)
		Btn.Text = interactText
		Btn.Font = F_B
		Btn.TextSize = 12
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		bind(Btn, "BackgroundColor3", "acc")
		bind(Btn, "TextColor3", "bg950")
		Btn.Parent = ButtonFrame
		corner(Btn, 10)

		local function applyMode(n)
			if not compact then return end
			stacked = n > 1
			ButtonFrame:SetAttribute("Stacked", stacked)
			if stacked then
				ButtonFrame.Size = UDim2.new(1 / n, -(6 * (n - 1) / n), 0, 66)
				ButtonLabel.Size = UDim2.new(1, -12, 0, 18)
				ButtonLabel.Position = UDim2.new(0, 6, 0, 8)
				ButtonLabel.TextXAlignment = Enum.TextXAlignment.Center
				Btn.AnchorPoint = Vector2.new(0.5, 0)
				Btn.Position = UDim2.new(0.5, 0, 0, 32)
				Btn.Size = UDim2.new(1, -16, 0, 26)
			else
				ButtonFrame.Size = UDim2.new(1, 0, 0, 40)
				ButtonLabel.Size = UDim2.new(1, -(adjustedWidth + 28), 1, 0)
				ButtonLabel.Position = UDim2.new(0, 14, 0, 0)
				ButtonLabel.TextXAlignment = LEFT
				Btn.AnchorPoint = Vector2.new(0, 0.5)
				Btn.Position = UDim2.new(1, -adjustedWidth - 8, 0.5, 0)
				Btn.Size = UDim2.new(0, adjustedWidth, 0, 28)
			end
		end
		if flow then
			flow.Add(ButtonFrame, math.max(measure(text, 13, F_M), measure(interactText, 12, F_B) + 4), applyMode)
		end

		local holdState = attachHold(Btn, hold, toNum(cfg.HoldDuration, 0.6))

		Btn.MouseEnter:Connect(function() smoothTween(Btn, {BackgroundColor3 = T.accDark}, 0.12) end)
		Btn.MouseLeave:Connect(function() smoothTween(Btn, {BackgroundColor3 = T.acc}, 0.12) end)
		Btn.MouseButton1Down:Connect(function()
			if not stacked then smoothTween(Btn, {Size = UDim2.new(0, adjustedWidth - 4, 0, 25)}, 0.08) end
		end)
		Btn.MouseButton1Up:Connect(function()
			if not stacked then smoothTween(Btn, {Size = UDim2.new(0, adjustedWidth, 0, 28)}, 0.12) end
		end)
		Btn.MouseButton1Click:Connect(function()
			if holdState.fired then
				holdState.fired = false
				return
			end
			if deleteMode == "instant" then
				safe(onDelete)
				ButtonFrame:Destroy()
			elseif deleteMode == "confirm" then
				BulbGui:ConfirmationAction({
					Title = deleteTitle,
					Message = deleteMessage,
					ConfirmText = toStr(cfg.ConfirmText, "Delete"),
					CancelText = "Cancel",
					OnConfirm = function()
						safe(onDelete)
						ButtonFrame:Destroy()
					end
				})
			else
				safe(callback)
			end
		end)

		reg(parent, ButtonFrame, text)
		return finish({
			Frame = ButtonFrame,
			Button = Btn,
			Label = ButtonLabel,
			Set = function(_, property, value)
				if property == "Name" then
					nameEntry.orig = tostring(value)
					applyEntry(nameEntry)
				elseif property == "Interact" then
					value = tostring(value)
					Btn.Text = value
					local aw = measureBtn(value)
					adjustedWidth = aw
					if not stacked then
						ButtonLabel.Size = UDim2.new(1, -(aw + 28), 1, 0)
						smoothTween(Btn, {
							Size = UDim2.new(0, aw, 0, 28),
							Position = UDim2.new(1, -aw - 8, 0.5, 0)
						}, 0.25)
					end
				elseif property == "Visible" then
					ButtonFrame.Visible = value and true or false
				elseif property == "Callback" then
					callback = toFn(value)
				elseif property == "Hold" then
					hold = toFn(value)
				end
			end
		}, ButtonFrame)
	end

	local ParaSkin = {
		F_B = F_B, F_M = F_M, F_R = F_R, F_C = F_C,
		K = {inset = "bg950", border = "border", accBorder = "accBorder", soft = "soft", white = "white", dim2 = "dim2"},
		panelKey = function(parent) return parent:GetAttribute("BulbCard") and "bg900" or "bg850" end,
		corner = corner, stroke = stroke,
		beforeAdd = function(parent) flowOf[parent] = nil end,
		reg = function(parent, frame, name)
			local card = cardByBody[parent]
			if card then
				card.AddItem(tostring(name))
				return nil
			end
			local page = pageByLoose[parent]
			if page then
				page.AddLoose(frame, tostring(name))
				return page.LooseEntries[#page.LooseEntries]
			end
			return nil
		end,
		gridPage = function(container) return pageByLoose[container] end,
	}
	Impl.CreateParagraph = makeParagraph(ParaSkin)

	function Impl.CreateInput(self, cfg)
		local text = toStr(cfg.Name, "Input")
		local placeholder = toStr(cfg.PlaceholderText, "Enter text...")
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		local removeTextAfterFocusLost = toBool(cfg.RemoveTextAfterFocusLost, false)
		local currentValue = toStr(cfg.CurrentValue, "")
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			currentValue = tostring(BulbGui._savedFlags[flag])
		end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local InputFrame = makeRow(parent, 40)
		local InputLabel = label(InputFrame, {
			Size = UDim2.new(0.35, 0, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(InputLabel, "Text", text)
		local iDesc = addDescription(InputFrame, InputLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(InputFrame, InputLabel, iDesc, InputFrame.Size.Y.Offset, 0)

		local InputBox = Instance.new("TextBox")
		InputBox.Size = UDim2.new(0.6, -12, 0, 28)
		InputBox.Position = UDim2.new(0.4, 0, 0.5, 0)
		InputBox.AnchorPoint = Vector2.new(0, 0.5)
		InputBox.Text = currentValue
		InputBox.PlaceholderText = placeholder
		InputBox.Font = F_R
		InputBox.TextSize = 12
		InputBox.TextXAlignment = LEFT
		InputBox.ClearTextOnFocus = false
		InputBox.BorderSizePixel = 0
		bind(InputBox, "BackgroundColor3", "bg950")
		bind(InputBox, "PlaceholderColor3", "dim2")
		bind(InputBox, "TextColor3", "text")
		InputBox.Parent = InputFrame
		corner(InputBox, 8)
		local IStroke = stroke(InputBox, "border", 1)

		local InputPadding = Instance.new("UIPadding")
		InputPadding.PaddingLeft = UDim.new(0, 9)
		InputPadding.PaddingRight = UDim.new(0, 9)
		InputPadding.Parent = InputBox

		local function saveValue(value)
			currentValue = value
			if flag then
				BulbGui._savedFlags[flag] = value
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		InputBox.Focused:Connect(function()
			smoothTween(IStroke, {Color = T.acc})
		end)
		InputBox.FocusLost:Connect(function()
			smoothTween(IStroke, {Color = T.border})
			local inputValue = InputBox.Text
			saveValue(inputValue)
			safe(callback, inputValue)
			if removeTextAfterFocusLost then
				InputBox.Text = ""
			end
		end)
		if not removeTextAfterFocusLost then
			InputBox:GetPropertyChangedSignal("Text"):Connect(function()
				local inputValue = InputBox.Text
				saveValue(inputValue)
				safe(callback, inputValue)
			end)
		end

		reg(parent, InputFrame, text)
		return finish({
			Frame = InputFrame,
			Box = InputBox,
			Label = InputLabel,
			Set = function(_, newValue)
				InputBox.Text = tostring(newValue)
				saveValue(tostring(newValue))
				safe(callback, tostring(newValue))
			end,
			Get = function()
				return currentValue
			end
		}, InputFrame)
	end

	function Impl.CreateToggle(self, cfg)
		local text = toStr(cfg.Name, "Toggle")
		local flag = cfg.Flag
		local callback = toFn(cfg.Callback)
		local hold = toFn(cfg.Hold)
		local current = toBool(cfg.CurrentValue, false)
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			current = toBool(BulbGui._savedFlags[flag], current)
		end
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local compact = not (description and description ~= "")
		local holder, flow = parent, nil
		if compact then
			flow = getFlow(parent)
			holder = flow.Frame
		else
			flowOf[parent] = nil
		end
		local ToggleFrame = makeRow(holder, 40)

		local ToggleLabel = label(ToggleFrame, {
			Size = UDim2.new(1, -72, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, function() return current and T.text or T.dim end)
		trk(ToggleLabel, "Text", text)
		local tDesc = addDescription(ToggleFrame, ToggleLabel, description)
		fitRow(ToggleFrame, ToggleLabel, tDesc, ToggleFrame.Size.Y.Offset, 0)

		local ToggleBtn = Instance.new("TextButton")
		ToggleBtn.Size = UDim2.new(0, 38, 0, 20)
		ToggleBtn.Position = UDim2.new(1, -50, 0.5, 0)
		ToggleBtn.AnchorPoint = Vector2.new(0, 0.5)
		ToggleBtn.Text = ""
		ToggleBtn.AutoButtonColor = false
		ToggleBtn.BorderSizePixel = 0
		bind(ToggleBtn, "BackgroundColor3", function() return current and T.acc or T.border end)
		ToggleBtn.Parent = ToggleFrame
		corner(ToggleBtn, 10)

		local Circle = Instance.new("Frame")
		Circle.Size = UDim2.new(0, 14, 0, 14)
		Circle.Position = current and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		Circle.AnchorPoint = Vector2.new(0, 0.5)
		Circle.BorderSizePixel = 0
		bind(Circle, "BackgroundColor3", function() return current and T.white or T.dim end)
		Circle.Parent = ToggleBtn
		corner(Circle, 7)

		local function applyMode(n)
			if not compact then return end
			ToggleFrame:SetAttribute("Stacked", n > 1)
			if n > 1 then
				ToggleFrame.Size = UDim2.new(1 / n, -(6 * (n - 1) / n), 0, 58)
				ToggleLabel.Size = UDim2.new(1, -12, 0, 18)
				ToggleLabel.Position = UDim2.new(0, 6, 0, 8)
				ToggleLabel.TextXAlignment = Enum.TextXAlignment.Center
				ToggleBtn.AnchorPoint = Vector2.new(0.5, 0)
				ToggleBtn.Position = UDim2.new(0.5, 0, 0, 32)
			else
				ToggleFrame.Size = UDim2.new(1, 0, 0, 40)
				ToggleLabel.Size = UDim2.new(1, -72, 1, 0)
				ToggleLabel.Position = UDim2.new(0, 14, 0, 0)
				ToggleLabel.TextXAlignment = LEFT
				ToggleBtn.AnchorPoint = Vector2.new(0, 0.5)
				ToggleBtn.Position = UDim2.new(1, -50, 0.5, 0)
			end
		end
		if flow then flow.Add(ToggleFrame, measure(text, 13, F_M), applyMode) end

		local function setState(state)
			state = state and true or false
			current = state
			smoothTween(ToggleBtn, {BackgroundColor3 = state and T.acc or T.border}, 0.2)
			smoothTween(Circle, {
				Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = state and T.white or T.dim,
			}, 0.2)
			smoothTween(ToggleLabel, {TextColor3 = state and T.text or T.dim}, 0.2)
			if flag then
				BulbGui._savedFlags[flag] = current
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
			safe(callback, current)
		end

		local holdState = attachHold(ToggleBtn, hold, toNum(cfg.HoldDuration, 0.6))
		ToggleBtn.MouseButton1Click:Connect(function()
			if holdState.fired then
				holdState.fired = false
				return
			end
			setState(not current)
		end)
		if current then
			task.defer(function() setState(true) end)
		end

		reg(parent, ToggleFrame, text)
		return finish({
			Frame = ToggleFrame,
			Button = ToggleBtn,
			Label = ToggleLabel,
			State = function() return current end,
			Set = function(_, v)
				if type(_) == "boolean" and v == nil then v = _ end
				setState(toBool(v, false))
			end,
			SetCallback = function(_, f) callback = toFn(f) end,
			SetHold = function(_, f) hold = toFn(f) end,
		}, ToggleFrame)
	end

	function Impl.CreateSlider(self, cfg)
		local text = toStr(cfg.Name, "Slider")
		local range = type(cfg.Range) == "table" and cfg.Range or {}
		local min = toNum(range[1], toNum(cfg.Min, 0))
		local max = toNum(range[2], toNum(cfg.Max, 100))
		if max <= min then max = min + 1 end
		local increment = toNum(cfg.Increment, 1)
		if increment <= 0 then increment = 1 end
		local callback = toFn(cfg.Callback)
		local suffix = toStr(cfg.Suffix, "")
		local flag = cfg.Flag
		local value = toNum(cfg.CurrentValue, min)
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			value = toNum(BulbGui._savedFlags[flag], value)
		end
		value = math.clamp(value, min, max)

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local SliderFrame = makeRow(parent, 54)
		local SliderLabel = label(SliderFrame, {
			Size = UDim2.new(1, -92, 0, 20), Position = UDim2.new(0, 14, 0, 6), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(SliderLabel, "Text", text)
		local sDesc = addDescription(SliderFrame, SliderLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(SliderFrame, SliderLabel, sDesc, SliderFrame.Size.Y.Offset, 28)

		local ValueBox = Instance.new("TextBox")
		ValueBox.Size = UDim2.new(0, 66, 0, 22)
		ValueBox.Position = UDim2.new(1, -76, 0, 6)
		ValueBox.Text = fmt(value) .. suffix
		ValueBox.Font = F_C
		ValueBox.TextSize = 12
		ValueBox.TextXAlignment = Enum.TextXAlignment.Center
		ValueBox.ClearTextOnFocus = false
		ValueBox.BorderSizePixel = 0
		bind(ValueBox, "BackgroundColor3", "bg950")
		bind(ValueBox, "TextColor3", "acc")
		ValueBox.Parent = SliderFrame
		corner(ValueBox, 7)

		local Hit = Instance.new("Frame")
		Hit.Size = UDim2.new(1, -28, 0, 24)
		Hit.Position = UDim2.new(0, 14, 1, -28)
		Hit.BackgroundTransparency = 1
		Hit.Parent = SliderFrame

		local SliderBg = Instance.new("Frame")
		SliderBg.Size = UDim2.new(1, 0, 0, 5)
		SliderBg.Position = UDim2.new(0, 0, 0.5, 0)
		SliderBg.AnchorPoint = Vector2.new(0, 0.5)
		SliderBg.BorderSizePixel = 0
		bind(SliderBg, "BackgroundColor3", "border")
		SliderBg.Parent = Hit
		corner(SliderBg, 3)

		local SliderFill = Instance.new("Frame")
		SliderFill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
		SliderFill.BorderSizePixel = 0
		bind(SliderFill, "BackgroundColor3", "acc")
		SliderFill.Parent = SliderBg
		corner(SliderFill, 3)

		local SliderButton = Instance.new("Frame")
		SliderButton.Size = UDim2.new(0, 15, 0, 15)
		SliderButton.Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0)
		SliderButton.AnchorPoint = Vector2.new(0.5, 0.5)
		SliderButton.BorderSizePixel = 0
		SliderButton.ZIndex = 5
		bind(SliderButton, "BackgroundColor3", "acc")
		SliderButton.Parent = SliderBg
		corner(SliderButton, 8)
		stroke(SliderButton, "bg900", 2)

		local dragging = false
		local function updateValue(newValue, skipCallback)
			newValue = math.round(newValue / increment) * increment
			newValue = math.clamp(newValue, min, max)
			value = newValue
			local percent = (value - min) / (max - min)
			SliderFill.Size = UDim2.new(percent, 0, 1, 0)
			SliderButton.Position = UDim2.new(percent, 0, 0.5, 0)
			ValueBox.Text = fmt(value) .. suffix
			if flag then
				BulbGui._savedFlags[flag] = value
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
			if not skipCallback then
				safe(callback, value)
			end
		end

		local function updateFromX(x)
			local w = SliderBg.AbsoluteSize.X
			if w <= 0 then return end
			local percent = math.clamp((x - SliderBg.AbsolutePosition.X) / w, 0, 1)
			updateValue(min + (max - min) * percent)
		end

		Hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				smoothTween(SliderButton, {Size = UDim2.new(0, 20, 0, 20)}, 0.1)
				updateFromX(input.Position.X)
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						smoothTween(SliderButton, {Size = UDim2.new(0, 15, 0, 15)}, 0.15)
					end
				end)
			end
		end)
		BulbGui:_conn(UIS.InputChanged, function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromX(input.Position.X)
			end
		end)
		ValueBox.FocusLost:Connect(function()
			local cleaned = ValueBox.Text
			if suffix ~= "" then
				cleaned = cleaned:gsub(escapePattern(suffix), "")
			end
			cleaned = cleaned:gsub("%s+", "")
			local typed = tonumber(cleaned)
			if typed then
				updateValue(typed, false)
			else
				ValueBox.Text = fmt(value) .. suffix
			end
		end)
		updateValue(value, false)

		reg(parent, SliderFrame, text)
		return finish({
			Frame = SliderFrame,
			Get = function() return value end,
			Set = function(_, newValue)
				updateValue(toNum(newValue, value), true)
			end
		}, SliderFrame)
	end

	function Impl.CreateDropdown(self, cfg)
		local text = toStr(cfg.Name, "Dropdown")
		local options = {}
		if type(cfg.Options) == "table" then
			for _, o in ipairs(cfg.Options) do table.insert(options, tostring(o)) end
		end
		if #options == 0 then options = {"Option 1", "Option 2"} end
		local multipleOptions = toBool(cfg.MultipleOptions, false)
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		local currentOption = cfg.CurrentOption
		if currentOption == nil then currentOption = cfg.CurrentValue end
		if type(currentOption) == "table" then currentOption = currentOption[1] end
		currentOption = currentOption ~= nil and tostring(currentOption) or options[1]
		local current = multipleOptions and {} or currentOption
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			current = BulbGui._savedFlags[flag]
		end
		if multipleOptions then
			if type(current) ~= "table" then
				current = (type(current) == "string" and current ~= "") and {[current] = true} or {}
			end
		elseif type(current) == "table" then
			current = current[1]
		end
		if not multipleOptions and type(current) ~= "string" then current = options[1] end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local Wrap = Instance.new("Frame")
		Wrap.Size = UDim2.new(1, 0, 0, 0)
		Wrap.AutomaticSize = Enum.AutomaticSize.Y
		Wrap.BackgroundTransparency = 1
		Wrap:SetAttribute("BulbCard", parent:GetAttribute("BulbCard"))
		Wrap.Parent = parent
		local WL = Instance.new("UIListLayout")
		WL.Padding = UDim.new(0, 4)
		WL.SortOrder = Enum.SortOrder.LayoutOrder
		WL.Parent = Wrap

		local DropdownFrame = makeRow(Wrap, 40)
		DropdownFrame.LayoutOrder = 1
		local Label = label(DropdownFrame, {
			Size = UDim2.new(0.42, -14, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(Label, "Text", text)
		local dDesc = addDescription(DropdownFrame, Label, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(DropdownFrame, Label, dDesc, DropdownFrame.Size.Y.Offset, 0)

		local DropBtn = Instance.new("TextButton")
		DropBtn.Size = UDim2.new(0.55, -10, 0, 28)
		DropBtn.Position = UDim2.new(0.45, 0, 0.5, 0)
		DropBtn.AnchorPoint = Vector2.new(0, 0.5)
		DropBtn.Text = ""
		DropBtn.AutoButtonColor = false
		DropBtn.BorderSizePixel = 0
		bind(DropBtn, "BackgroundColor3", "bg950")
		DropBtn.Parent = DropdownFrame
		corner(DropBtn, 8)
		local DropStroke = stroke(DropBtn, "border", 1)

		local DropLabel = label(DropBtn, {
			Size = UDim2.new(1, -30, 1, 0), Position = UDim2.new(0, 10, 0, 0),
			Text = multipleOptions and "None" or (current or ""), Font = F_R, TextSize = 12,
			TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")

		local Arrow = label(DropBtn, {
			Size = UDim2.new(0, 18, 1, 0), Position = UDim2.new(1, -22, 0, 0), Text = "v", Font = F_B, TextSize = 12,
		}, "dim")

		local OptionFrame = Instance.new("Frame")
		OptionFrame.Size = UDim2.new(1, 0, 0, 0)
		OptionFrame.AutomaticSize = Enum.AutomaticSize.Y
		OptionFrame.BorderSizePixel = 0
		OptionFrame.Visible = false
		OptionFrame.LayoutOrder = 2
		bind(OptionFrame, "BackgroundColor3", "bg950")
		OptionFrame.Parent = Wrap
		corner(OptionFrame, 10)
		stroke(OptionFrame, "border", 1)

		local Layout = Instance.new("UIListLayout")
		Layout.FillDirection = Enum.FillDirection.Horizontal
		Layout.Wraps = true
		Layout.Padding = UDim.new(0, 6)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Parent = OptionFrame

		local Padding = Instance.new("UIPadding")
		Padding.PaddingTop = UDim.new(0, 8)
		Padding.PaddingBottom = UDim.new(0, 8)
		Padding.PaddingLeft = UDim.new(0, 8)
		Padding.PaddingRight = UDim.new(0, 8)
		Padding.Parent = OptionFrame

		local optionButtons = {}
		local expanded = false

		local function saveFlag()
			if flag then
				BulbGui._savedFlags[flag] = current
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		local function updateDisplay()
			if multipleOptions then
				local count = 0
				for _ in pairs(current) do count = count + 1 end
				DropLabel.Text = count > 0 and count .. " Selected" or "None"
			else
				DropLabel.Text = current or ""
			end
		end

		local function setExpanded(state)
			expanded = state
			if state then
				OptionFrame.Visible = true
				for _, d in pairs(optionButtons) do
					d.button.BackgroundTransparency = 1
					d.button.TextTransparency = 1
					smoothTween(d.button, {BackgroundTransparency = 0, TextTransparency = 0}, 0.25)
				end
			else
				OptionFrame.Visible = false
			end
			smoothTween(Arrow, {Rotation = state and 180 or 0}, 0.2)
			smoothTween(DropStroke, {Color = state and T.acc or T.border}, 0.15)
		end

		local function selectOption(opt)
			if multipleOptions then
				if current[opt] then current[opt] = nil else current[opt] = true end
				updateDisplay()
				saveFlag()
				safe(callback, current)
			else
				current = opt
				updateDisplay()
				setExpanded(false)
				saveFlag()
				safe(callback, current)
			end
		end

		local function isSel(opt)
			if multipleOptions then return current[opt] and true or false end
			return opt == current
		end

		local function createOptionButton(opt)
			local OptBtn = Instance.new("TextButton")
			OptBtn.Size = UDim2.new(0, measure(opt, 12, F_R) + 24, 0, 26)
			OptBtn.Text = opt
			OptBtn.Font = F_R
			OptBtn.TextSize = 12
			OptBtn.AutoButtonColor = false
			OptBtn.BorderSizePixel = 0
			bind(OptBtn, "BackgroundColor3", function() return isSel(opt) and T.acc or T.border end)
			bind(OptBtn, "TextColor3", function() return isSel(opt) and T.bg950 or T.text end)
			OptBtn.Parent = OptionFrame
			corner(OptBtn, 13)

			local function refreshSelected(sel)
				smoothTween(OptBtn, {BackgroundColor3 = sel and T.acc or T.border, TextColor3 = sel and T.bg950 or T.text}, 0.15)
			end

			OptBtn.MouseEnter:Connect(function()
				if not isSel(opt) then smoothTween(OptBtn, {BackgroundColor3 = T.border:Lerp(T.acc, 0.25)}, 0.12) end
			end)
			OptBtn.MouseLeave:Connect(function()
				if not isSel(opt) then smoothTween(OptBtn, {BackgroundColor3 = T.border}, 0.12) end
			end)
			OptBtn.MouseButton1Click:Connect(function()
				selectOption(opt)
				for k, btnData in pairs(optionButtons) do
					btnData.refresh(isSel(k))
				end
			end)
			optionButtons[opt] = {button = OptBtn, refresh = refreshSelected}
			return OptBtn
		end

		for _, opt in ipairs(options) do
			createOptionButton(opt)
		end

		DropBtn.MouseButton1Click:Connect(function()
			setExpanded(not expanded)
		end)
		updateDisplay()

		reg(parent, Wrap, text)
		return finish({
			Frame = Wrap,
			Button = DropBtn,
			Label = Label,
			State = function() return current end,
			Set = function(_, value)
				if multipleOptions then
					if type(value) == "table" then
						current = value
					elseif value ~= nil then
						selectOption(tostring(value))
					end
				else
					if value ~= nil and table.find(options, tostring(value)) then
						current = tostring(value)
					end
				end
				updateDisplay()
				saveFlag()
				for k, btnData in pairs(optionButtons) do
					btnData.refresh(isSel(k))
				end
				safe(callback, current)
			end,
			Add = function(_, newOption)
				newOption = tostring(newOption)
				if table.find(options, newOption) then return end
				table.insert(options, newOption)
				createOptionButton(newOption)
			end,
			Remove = function(_, optionToRemove)
				optionToRemove = tostring(optionToRemove)
				local index = table.find(options, optionToRemove)
				if not index then return end
				table.remove(options, index)
				if optionButtons[optionToRemove] then
					optionButtons[optionToRemove].button:Destroy()
					optionButtons[optionToRemove] = nil
				end
				if multipleOptions then
					current[optionToRemove] = nil
					updateDisplay()
				else
					if current == optionToRemove and #options > 0 then
						selectOption(options[1])
					end
				end
				saveFlag()
			end,
			Clear = function(_)
				for _, btnData in pairs(optionButtons) do
					btnData.button:Destroy()
				end
				options = {}
				optionButtons = {}
				if multipleOptions then current = {} else current = nil end
				updateDisplay()
				saveFlag()
			end,
			Refresh = function(_, newOptions, keepCurrent)
				for _, btnData in pairs(optionButtons) do
					btnData.button:Destroy()
				end
				optionButtons = {}
				if type(newOptions) == "table" then
					options = {}
					for _, o in ipairs(newOptions) do table.insert(options, tostring(o)) end
				end
				if multipleOptions then
					if not keepCurrent then current = {} end
				else
					if not keepCurrent or current == nil or not table.find(options, current) then
						current = options[1] or nil
					end
				end
				for _, opt in ipairs(options) do
					createOptionButton(opt)
				end
				updateDisplay()
				saveFlag()
			end
		}, Wrap)
	end

	function Impl.CreateKeybind(self, cfg)
		local text = toStr(cfg.Name, "Keybind")
		local currentKey = Enum.KeyCode.F
		local requested = cfg.CurrentKeybind
		if typeof(requested) == "EnumItem" and requested.EnumType == Enum.KeyCode then
			currentKey = requested
		elseif type(requested) == "string" then
			local ok, k = pcall(function() return Enum.KeyCode[requested] end)
			if ok and k then currentKey = k end
		end
		local holdToInteract = toBool(cfg.HoldToInteract, false)
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		if flag and BulbGui._savedFlags and type(BulbGui._savedFlags[flag]) == "string" then
			local ok, saved = pcall(function() return Enum.KeyCode[BulbGui._savedFlags[flag]] end)
			if ok and saved then currentKey = saved end
		end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local KeyFrame = makeRow(parent, 40)
		local KeyLabel = label(KeyFrame, {
			Size = UDim2.new(1, -118, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(KeyLabel, "Text", text)
		local kDesc = addDescription(KeyFrame, KeyLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(KeyFrame, KeyLabel, kDesc, KeyFrame.Size.Y.Offset, 0)

		local waitingForKey = false
		local KeyButton = Instance.new("TextButton")
		KeyButton.Size = UDim2.new(0, 96, 0, 26)
		KeyButton.Position = UDim2.new(1, -104, 0.5, 0)
		KeyButton.AnchorPoint = Vector2.new(0, 0.5)
		KeyButton.Text = "[" .. currentKey.Name .. "]"
		KeyButton.Font = F_C
		KeyButton.TextSize = 12
		KeyButton.AutoButtonColor = false
		KeyButton.BorderSizePixel = 0
		bind(KeyButton, "BackgroundColor3", function() return waitingForKey and T.border or T.soft end)
		bind(KeyButton, "TextColor3", function() return waitingForKey and T.text or T.acc end)
		KeyButton.Parent = KeyFrame
		corner(KeyButton, 8)
		stroke(KeyButton, "accBorder", 1)

		local function setKey(newKey)
			if typeof(newKey) ~= "EnumItem" then return end
			currentKey = newKey
			waitingForKey = false
			KeyButton.Text = "[" .. newKey.Name .. "]"
			smoothTween(KeyButton, {BackgroundColor3 = T.soft, TextColor3 = T.acc}, 0.15)
			if flag then
				BulbGui._savedFlags[flag] = newKey.Name
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		KeyButton.MouseEnter:Connect(function()
			if not waitingForKey then smoothTween(KeyButton, {BackgroundColor3 = T.accBorder}, 0.15) end
		end)
		KeyButton.MouseLeave:Connect(function()
			if not waitingForKey then smoothTween(KeyButton, {BackgroundColor3 = T.soft}, 0.15) end
		end)
		KeyButton.MouseButton1Click:Connect(function()
			if waitingForKey then return end
			waitingForKey = true
			KeyButton.Text = "Press Key..."
			smoothTween(KeyButton, {BackgroundColor3 = T.border, TextColor3 = T.text}, 0.15)
			local conn
			conn = UIS.InputBegan:Connect(function(input, gameProcessed)
				if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
					conn:Disconnect()
					setKey(input.KeyCode)
				end
			end)
		end)

		if holdToInteract then
			BulbGui:_conn(UIS.InputBegan, function(input, gpe)
				if KeyFrame:IsDescendantOf(game) and not gpe and not waitingForKey and input.KeyCode == currentKey then
					safe(callback, true)
				end
			end)
			BulbGui:_conn(UIS.InputEnded, function(input)
				if KeyFrame:IsDescendantOf(game) and not waitingForKey and input.KeyCode == currentKey then
					safe(callback, false)
				end
			end)
		else
			BulbGui:_conn(UIS.InputBegan, function(input, gpe)
				if KeyFrame:IsDescendantOf(game) and not gpe and not waitingForKey and input.KeyCode == currentKey then
					safe(callback)
				end
			end)
		end

		reg(parent, KeyFrame, text)
		return finish({
			Frame = KeyFrame,
			Button = KeyButton,
			Label = KeyLabel,
			Key = function() return currentKey end,
			Set = function(_, k) setKey(k) end
		}, KeyFrame)
	end

	installShared(BulbGui, {removeTab = removeTab})
	finalizeAPI(BulbGui, Impl)

	BulbGui._activate = function()
		resetT(T0)
		setPaletteHook = setPalette
	end
	return BulbGui
end

Styles.luzara = function()
	local STYLE_NAME = "luzara"
	local BulbGui = {}
	BulbGui.__bulb = true
	BulbGui.__style = STYLE_NAME

	local THEMES = {
		{Name = "Frost Navy", bg950 = "#0B1019", bg900 = "#111824", bg850 = "#202D40", bg800 = "#2A3A52", border = "#33445E", acc = "#A5C9F5", acc2 = "#F0F6FF"},
		{Name = "Obsidian Cyber", bg950 = "#050810", bg900 = "#0A0F1C", bg850 = "#0F1629", bg800 = "#141D35", border = "#1E293B", acc = "#06B6D4", acc2 = "#6366F1"},
		{Name = "Emerald Matrix", bg950 = "#040A08", bg900 = "#08120F", bg850 = "#0D1B17", bg800 = "#12251F", border = "#1B362D", acc = "#10B981", acc2 = "#14B8A6"},
		{Name = "Midnight Crimson", bg950 = "#0B0507", bg900 = "#14090D", bg850 = "#1D0E14", bg800 = "#27131B", border = "#3B1D29", acc = "#F43F5E", acc2 = "#F59E0B"},
		{Name = "Royal Violet", bg950 = "#08060F", bg900 = "#0F0B1C", bg850 = "#161129", bg800 = "#1E1736", border = "#2E2450", acc = "#A855F7", acc2 = "#EC4899"},
		{Name = "Sunset Amber", bg950 = "#0A0705", bg900 = "#130D08", bg850 = "#1C130C", bg800 = "#261A11", border = "#3A2818", acc = "#F59E0B", acc2 = "#EF4444"},
		{Name = "Ocean Deep", bg950 = "#040A12", bg900 = "#08111D", bg850 = "#0C1828", bg800 = "#112035", border = "#1B3250", acc = "#3B82F6", acc2 = "#06B6D4"},
		{Name = "Rose Quartz", bg950 = "#0C0609", bg900 = "#160B11", bg850 = "#20101A", bg800 = "#2B1523", border = "#43213A", acc = "#EC4899", acc2 = "#A855F7"},
		{Name = "Arctic Frost", bg950 = "#060B10", bg900 = "#0B131B", bg850 = "#101C27", bg800 = "#162636", border = "#223A50", acc = "#7DD3FC", acc2 = "#A5B4FC"},
		{Name = "Toxic Lime", bg950 = "#060A04", bg900 = "#0C1308", bg850 = "#131D0D", bg800 = "#1A2812", border = "#2A3F1C", acc = "#84CC16", acc2 = "#FACC15"},
		{Name = "Neon Magenta", bg950 = "#0A040C", bg900 = "#130718", bg850 = "#1C0B24", bg800 = "#260F31", border = "#3D1A4E", acc = "#D946EF", acc2 = "#22D3EE"},
		{Name = "Graphite Mono", bg950 = "#060606", bg900 = "#0E0E0F", bg850 = "#151516", bg800 = "#1D1D1F", border = "#2C2C2F", acc = "#E4E4E7", acc2 = "#A1A1AA"},
		{Name = "Golden Noir", bg950 = "#090705", bg900 = "#120E08", bg850 = "#1B150C", bg800 = "#251D11", border = "#3A2E19", acc = "#EAB308", acc2 = "#F97316"},
		{Name = "Crimson Blood", bg950 = "#0A0404", bg900 = "#140808", bg850 = "#1E0C0C", bg800 = "#281111", border = "#401B1B", acc = "#DC2626", acc2 = "#F97316"},
		{Name = "Mint Breeze", bg950 = "#050A0A", bg900 = "#0A1313", bg850 = "#0F1C1C", bg800 = "#152626", border = "#213B3B", acc = "#5EEAD4", acc2 = "#86EFAC"},
		{Name = "Indigo Night", bg950 = "#05060F", bg900 = "#0A0C1C", bg850 = "#0F1229", bg800 = "#151937", border = "#232A56", acc = "#6366F1", acc2 = "#8B5CF6"},
		{Name = "Cherry Blossom", bg950 = "#0B0709", bg900 = "#150E12", bg850 = "#1F151B", bg800 = "#291C24", border = "#40293A", acc = "#F9A8D4", acc2 = "#FDA4AF"},
		{Name = "Copper Rust", bg950 = "#0A0605", bg900 = "#140D0A", bg850 = "#1D1410", bg800 = "#281C16", border = "#3F2C22", acc = "#FB923C", acc2 = "#D97706"},
		{Name = "Cyber Yellow", bg950 = "#0A0A04", bg900 = "#131308", bg850 = "#1C1C0D", bg800 = "#262612", border = "#3D3D1B", acc = "#FDE047", acc2 = "#22D3EE"},
		{Name = "Aurora Teal", bg950 = "#040B0D", bg900 = "#08141A", bg850 = "#0D1E26", bg800 = "#122831", border = "#1D3F4D", acc = "#2DD4BF", acc2 = "#818CF8"},
		{Name = "Slate Steel", bg950 = "#070A0E", bg900 = "#0D121A", bg850 = "#131A25", bg800 = "#1A2332", border = "#2A374B", acc = "#94A3B8", acc2 = "#38BDF8"},
	}

	local T0 = {
		text = Color3.fromHex("F0F6FF"),
		ok = Color3.fromHex("34D399"),
		warn = Color3.fromHex("FBBF24"),
		red = Color3.fromHex("F43F5E"),
	}
	resetT(T0)

	local function setPalette(def)
		for _, k in ipairs({"bg950", "bg900", "bg850", "bg800", "border", "acc", "acc2"}) do
			T[k] = Color3.fromHex(def[k])
		end
		T.bg = T.bg900
		T.side = T.bg900:Lerp(T.bg850, 0.5)
		T.panel = T.bg850
		T.note = T.bg900:Lerp(T.bg850, 0.6)
		T.dim = T.text:Lerp(T.bg850, 0.45)
		T.dim2 = T.text:Lerp(T.bg850, 0.65)
		T.line = T.bg850:Lerp(T.acc, 0.45)
		T.shade = T.bg900:Lerp(Color3.new(0, 0, 0), 0.6)
		T.accSoft = T.bg850:Lerp(T.acc, 0.2)
		T.onAcc = T.bg900
		T.onAccDim = T.bg900:Lerp(T.acc, 0.3)
		T.hot = T.text
		T.danger = Color3.fromHex("E0606A")
		T.track = T.bg850:Lerp(T.acc, 0.12)
	end

	local function findTheme(name)
		for _, def in ipairs(THEMES) do
			if def.Name == name then return def end
		end
		return THEMES[1]
	end

	setPalette(THEMES[1])

	local SH = 5

	local HEAD_H = 52

	local SIDE_W = 122

	local F_BODY = Enum.Font.Code

	local F_T = Enum.Font.Arcade

	local function stroke(inst, src, thickness, transparency)
		local s = Instance.new("UIStroke")
		s.Thickness = thickness or 2
		s.Transparency = transparency or 0
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		bind(s, "Color", src or "line")
		s.Parent = inst
		return s
	end

	local function frame(parent, props, bgSrc)
		local F = Instance.new("Frame")
		F.BorderSizePixel = 0
		for k, v in pairs(props) do F[k] = v end
		if bgSrc then
			bind(F, "BackgroundColor3", bgSrc)
		else
			F.BackgroundTransparency = 1
		end
		F.Parent = parent
		return F
	end

	local function button(parent, props, bgSrc, txtSrc)
		local B = Instance.new("TextButton")
		B.BorderSizePixel = 0
		B.AutoButtonColor = false
		for k, v in pairs(props) do B[k] = v end
		if bgSrc then
			bind(B, "BackgroundColor3", bgSrc)
		else
			B.BackgroundTransparency = 1
		end
		bind(B, "TextColor3", txtSrc or "text")
		B.Parent = parent
		return B
	end

	local function makeCard(parent, height)
		local Outer = frame(parent, {Size = UDim2.new(1, 0, 0, height + SH)})
		frame(Outer, {Name = "Shade", Position = UDim2.new(0, SH, 0, SH), Size = UDim2.new(1, -SH, 1, -SH)}, "shade")
		local Face = frame(Outer, {Name = "Face", Size = UDim2.new(1, -SH, 1, -SH)}, "panel")
		stroke(Face, "line", 2)
		Face.MouseEnter:Connect(function()
			smoothTween(Face, {Position = UDim2.new(0, -2, 0, -2)}, 0.12)
		end)
		Face.MouseLeave:Connect(function()
			smoothTween(Face, {Position = UDim2.new(0, 0, 0, 0)}, 0.12)
		end)
		return Outer, Face
	end

	local function addStrip(face, colorSrc)
		return frame(face, {Name = "Strip", Size = UDim2.new(0, 6, 1, 0)}, colorSrc or "acc")
	end

	local function addDescription(face, lbl, description)
		if not description or description == "" then return end
		local outer = face.Parent
		outer.Size = UDim2.new(outer.Size.X.Scale, outer.Size.X.Offset, 0, outer.Size.Y.Offset + 14)
		lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, 18)
		lbl.Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset, 0, 6)
		local Desc = label(face, {
			Name = "Description",
			Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset - 2, 0, 13),
			Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset + 2, 0, 25),
			Text = description,
			Font = F_BODY,
			TextSize = 11,
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, "dim")
		trk(Desc, "Text", description)
		return Desc
	end

	local function fitRow(outer, lbl, desc, extra)
		extra = extra or 0
		local baseH = outer.Size.Y.Offset - SH
		lbl.TextWrapped = true
		if desc then desc.TextWrapped = true end
		local lastW, busy = -1, false
		local function setH(h)
			local want = h + SH
			if outer.Size.Y.Offset ~= want then
				outer.Size = UDim2.new(outer.Size.X.Scale, outer.Size.X.Offset, 0, want)
			end
		end
		local function upd()
			if busy then return end
			local w = lbl.AbsoluteSize.X
			if w <= 0 then return end
			busy = true
			local lh = wrapH(lbl.Text, lbl.TextSize, lbl.Font, w)
			local h
			if desc then
				local dw = math.max(desc.AbsoluteSize.X, w - 2)
				local dh = wrapH(desc.Text, desc.TextSize, desc.Font, dw)
				lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, lh)
				desc.Position = UDim2.new(desc.Position.X.Scale, desc.Position.X.Offset, 0, 6 + lh + 2)
				desc.Size = UDim2.new(desc.Size.X.Scale, desc.Size.X.Offset, 0, dh)
				h = math.max(baseH, 6 + lh + 2 + dh + (extra > 0 and extra or 8))
			elseif extra > 0 then
				lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, math.max(20, lh))
				h = math.max(baseH, 6 + lh + extra)
			else
				h = math.max(baseH, lh + 16)
			end
			setH(h)
			busy = false
		end
		lbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			local w = lbl.AbsoluteSize.X
			if w ~= lastW then
				lastW = w
				upd()
			end
		end)
		lbl:GetPropertyChangedSignal("Text"):Connect(upd)
		task.defer(upd)
	end

	local pageOf = setmetatable({}, {__mode = "k"})

	local secOf = setmetatable({}, {__mode = "k"})

	local function reg(parent, frm, name)
		local key = string.lower(tostring(name))
		local sec = secOf[parent]
		if sec then
			table.insert(sec.items, {frame = frm, key = key})
			return
		end
		local page = pageOf[parent]
		if page then table.insert(page.Items, {frame = frm, key = key}) end
	end

	local function styleScroll(sf)
		sf.BackgroundTransparency = 1
		sf.BorderSizePixel = 0
		sf.ScrollBarThickness = 5
		bind(sf, "ScrollBarImageColor3", "acc")
		sf.CanvasSize = UDim2.new(0, 0, 0, 0)
		sf.AutomaticCanvasSize = Enum.AutomaticSize.Y

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 8)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = sf

		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 6)
		pad.PaddingRight = UDim.new(0, 12)
		pad.PaddingTop = UDim.new(0, 6)
		pad.PaddingBottom = UDim.new(0, 30)
		pad.Parent = sf
		return layout
	end

	local function buildPage(parent, title)
		local page = {Items = {}, Sections = {}}
		local Scroll = Instance.new("ScrollingFrame")
		Scroll.Name = "Page_" .. title
		Scroll.Size = UDim2.new(1, 0, 1, 0)
		Scroll.Visible = false
		Scroll.Parent = parent
		page.Layout = styleScroll(Scroll)
		page.Scroll = Scroll
		pageOf[Scroll] = page

		function page.Filter(q)
			local n = 0
			for _, it in ipairs(page.Items) do
				if it.frame.Parent then
					local show = q == "" or string.find(it.key, q, 1, true) ~= nil
					it.frame.Visible = show
					if show then n += 1 end
				end
			end
			for _, sec in ipairs(page.Sections) do
				if sec.Root.Parent then
					local own = q == "" or string.find(sec.key, q, 1, true) ~= nil
					local m = 0
					for _, it in ipairs(sec.items) do
						if it.frame.Parent then
							local show = own or string.find(it.key, q, 1, true) ~= nil
							it.frame.Visible = show
							if show then m += 1 end
						end
					end
					sec.Root.Visible = own or m > 0
					if sec.Root.Visible then n += math.max(m, 1) end
				end
			end
			return n
		end
		return page
	end

	function BulbGui:_initConfigSystem(config)
		self._savedFlags = {}
		self._configSaving = toBool(config.ConfigSaving, true)
		local folderName = tostring(config.FolderName or "LuzaraConfigs")
		local fileName = tostring(config.FileName or "default.json")
		if self._configSaving and isfolder and makefolder then
			pcall(function()
				if not isfolder(folderName) then makefolder(folderName) end
			end)
		end
		local filePath = folderName .. "/" .. fileName

		function self:_saveConfig()
			if not BulbGui._configSaving or not writefile then return end
			local success, result = pcall(function()
				return writefile(filePath, HttpService:JSONEncode(BulbGui._savedFlags))
			end)
			if not success then
				warn("[HubGui] Failed to save config:", result)
			end
		end

		function self:_loadConfig()
			if not BulbGui._configSaving then return end
			if not (isfile and readfile) then return end
			local exists = false
			pcall(function() exists = isfile(filePath) end)
			if not exists then return end
			local success, result = pcall(function()
				return HttpService:JSONDecode(readfile(filePath))
			end)
			if success and type(result) == "table" then
				for key, value in pairs(result) do
					BulbGui._savedFlags[key] = value
				end
			else
				warn("[HubGui] Failed to load config:", result)
			end
		end

		self:_loadConfig()
	end

	function BulbGui:_calculateSize(config)
		local viewport = workspace.CurrentCamera.ViewportSize
		local desktop = viewport.Y > 1000 and viewport.X > 1000
		local winW, winH
		if typeof(config.Size) == "UDim2" then
			winW, winH = config.Size.X.Offset, config.Size.Y.Offset
		elseif desktop then
			winW, winH = 560, 500
		else
			winW, winH = math.min(viewport.X - 100, 560), math.min(viewport.Y - 60, 500)
		end
		local scale = toNum(config.InitialScale, 1)
		local initW, initH = math.floor(winW * scale), math.floor(winH * scale)
		self._maxSize = Vector2.new(math.floor(winW * 1.3), math.floor(winH * 1.3))
		self._initSize = Vector2.new(initW, initH)
		self._minSize = Vector2.new(math.min(340, initW), math.min(240, initH))
		return self._initSize
	end

	function BulbGui:_setBodyVisible(vis)
		self.Sidebar.Visible = vis
		self.Pages.Visible = vis
	end

	function BulbGui:_updateLauncher()
		local ui = self._ui
		if not ui or not ui.Dot then return end
		smoothTween(ui.Dot, {BackgroundColor3 = self._open and T.ok or T.dim2}, 0.2)
		ui.Pill.Visible = (not self._open) and (self._showStats ~= false)
	end

	function BulbGui:_hideWindow()
		local S = self.Shadow
		if not S or not S.Visible or self._animating then return end
		self._animating = true
		self._open = false
		self:_saveWindowState()
		self:_updateLauncher()
		local c = self:_launcherCenter()
		TweenService:Create(S, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0, c.X, 0, c.Y),
		}):Play()
		task.delay(0.37, function()
			S.Visible = false
			self._animating = false
		end)
	end

	function BulbGui:_showWindow()
		local S = self.Shadow
		if not S or S.Visible or self._animating then return end
		self._animating = true
		self._open = true
		self:_updateLauncher()
		if self._minimized then
			self._minimized = false
			self.ResizeHandle.Visible = self._resizable ~= false
			self:_setBodyVisible(true)
		end
		local targetW, targetH = self:_savedSizeOrDefault()
		local viewport = workspace.CurrentCamera.ViewportSize
		local cx = math.floor((viewport.X - targetW) / 2)
		local cy = math.floor((viewport.Y - targetH) / 2)
		local c = self:_launcherCenter()
		S.Visible = true
		S.Size = UDim2.new(0, 0, 0, 0)
		S.Position = UDim2.new(0, c.X, 0, c.Y)
		TweenService:Create(S, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, targetW, 0, targetH),
			Position = UDim2.new(0, cx, 0, cy),
		}):Play()
		task.delay(0.42, function()
			self._animating = false
			self:_applyLayout()
		end)
	end

	function BulbGui:_setMinimized(state)
		local S = self.Shadow
		if not S or self._animating or self._minimized == state then return end
		self._minimized = state
		local w = S.AbsoluteSize.X
		if state then
			self._restoreH = S.AbsoluteSize.Y
			self.ResizeHandle.Visible = false
			self:_setBodyVisible(false)
			smoothTween(S, {Size = UDim2.new(0, w, 0, HEAD_H + 8)}, 0.3)
		else
			smoothTween(S, {Size = UDim2.new(0, w, 0, self._restoreH or self._initSize.Y)}, 0.3)
			task.delay(0.3, function()
				if self._minimized then return end
				self.ResizeHandle.Visible = self._resizable ~= false
				self:_setBodyVisible(true)
			end)
		end
	end

	function BulbGui:_applyLayout()
		if self._animating or not self.Main or not self._ui then return end
		local w = self.Main.AbsoluteSize.X
		if w <= 0 then return end
		local u = self._ui
		u.SearchBar.Visible = self._searchEnabled and w >= 470
		local hint = (w >= 560) and not UIS.TouchEnabled
		u.Hint.Visible = hint
		u.SearchBox.Size = UDim2.new(1, hint and -92 or -40, 1, 0)
	end

	function BulbGui:_createShadow(ScreenGui, size)
		local Shadow = Instance.new("Frame")
		Shadow.Name = "Shadow"
		Shadow.AnchorPoint = Vector2.new(0, 0)
		Shadow.BackgroundTransparency = 1
		Shadow.BorderSizePixel = 0
		Shadow.Parent = ScreenGui
		local viewport = workspace.CurrentCamera.ViewportSize
		Shadow.Size = UDim2.new(0, size.X, 0, size.Y)
		Shadow.Position = UDim2.new(0, math.floor((viewport.X - size.X) / 2), 0, math.floor((viewport.Y - size.Y) / 2))
		return Shadow
	end

	function BulbGui:_createMainFrame(Shadow)
		frame(Shadow, {Name = "WinShade", Position = UDim2.new(0, 8, 0, 8), Size = UDim2.new(1, -8, 1, -8)}, "shade")
		local Main = frame(Shadow, {
			Name = "Main", Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 0, 0, 0),
			Active = true, ClipsDescendants = true,
		}, "bg")
		stroke(Main, "line", 3)
		return Main
	end

	function BulbGui:_createToggleButton(ScreenGui)
		local Btn = Instance.new("TextButton")
		Btn.Name = "ToggleBtn"
		Btn.Size = UDim2.new(0, 54, 0, 54)
		Btn.Position = UDim2.new(0, 15, 0, 60)
		Btn.BackgroundTransparency = 1
		Btn.Text = ""
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		Btn.ZIndex = 50
		Btn.Parent = ScreenGui

		frame(Btn, {Position = UDim2.new(0, 4, 0, 4), Size = UDim2.new(0, 50, 0, 50), ZIndex = 50}, "shade")
		local Face = frame(Btn, {Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(0, 50, 0, 50), ZIndex = 51}, "acc")
		stroke(Face, "onAcc", 2)

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 24, 0, 24)
		Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
		Icon.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://10723434711"
		Icon.ZIndex = 52
		bind(Icon, "ImageColor3", "onAcc")
		Icon.Parent = Face

		local Dot = frame(Face, {
			Size = UDim2.new(0, 11, 0, 11), Position = UDim2.new(1, -3, 0, 3), AnchorPoint = Vector2.new(1, 0), ZIndex = 53,
		})
		Dot.BackgroundTransparency = 0
		Dot.BackgroundColor3 = T.ok
		stroke(Dot, "onAcc", 2)

		local Pill = frame(Btn, {
			Size = UDim2.new(0, 100, 0, 20), Position = UDim2.new(0.5, -2, 1, 8), AnchorPoint = Vector2.new(0.5, 0),
			Visible = false, ZIndex = 51,
		}, "bg")
		stroke(Pill, "line", 2)
		local PillText = label(Pill, {
			Size = UDim2.new(1, 0, 1, 0), Text = "", Font = F_BODY, TextSize = 10, RichText = true, ZIndex = 52,
		}, "text")

		local ui = self._ui
		ui.Dot, ui.Pill, ui.PillText = Dot, Pill, PillText

		Btn.MouseButton1Click:Connect(function()
			if self._toggleMoved then
				self._toggleMoved = false
				return
			end
			self:_toggleWindow()
		end)
		Btn.MouseEnter:Connect(function()
			smoothTween(Face, {BackgroundColor3 = T.hot, Position = UDim2.new(0, -1, 0, -1)}, 0.12)
		end)
		Btn.MouseLeave:Connect(function()
			smoothTween(Face, {BackgroundColor3 = T.acc, Position = UDim2.new(0, 0, 0, 0)}, 0.12)
		end)
		Btn.MouseButton1Down:Connect(function()
			smoothTween(Face, {Position = UDim2.new(0, 4, 0, 4)}, 0.06)
		end)
		Btn.MouseButton1Up:Connect(function()
			smoothTween(Face, {Position = UDim2.new(0, 0, 0, 0)}, 0.1)
		end)

		local dragging = false
		local dragInput, dragStart, startPos
		Btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				self._toggleMoved = false
				dragStart = input.Position
				startPos = Btn.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		Btn.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		self:_conn(UIS.InputChanged, function(input)
			if input == dragInput and dragging then
				local delta = input.Position - dragStart
				if delta.Magnitude > 6 then self._toggleMoved = true end
				if self._toggleMoved then
					local vp = workspace.CurrentCamera.ViewportSize
					local nx = math.clamp(startPos.X.Offset + delta.X, 0, math.max(0, vp.X - 54))
					local ny = math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(0, vp.Y - 54))
					Btn.Position = UDim2.new(0, nx, 0, ny)
				end
			end
		end)
		return Btn
	end

	function BulbGui:_createNotifHolder(ScreenGui, position)
		local pos = string.lower(tostring(position or "topcenter"))
		local bottom = string.find(pos, "bottom", 1, true) ~= nil
		local left = string.find(pos, "left", 1, true) ~= nil
		local right = string.find(pos, "right", 1, true) ~= nil
		local ax = left and 0 or (right and 1 or 0.5)

		local Holder = Instance.new("Frame")
		Holder.Name = "NotifHolder"
		Holder.Size = UDim2.new(0, 300, 1, -24)
		Holder.Position = UDim2.new(ax, left and 12 or (right and -12 or 0), bottom and 1 or 0, bottom and -12 or 12)
		Holder.AnchorPoint = Vector2.new(ax, bottom and 1 or 0)
		Holder.BackgroundTransparency = 1
		Holder.BorderSizePixel = 0
		Holder.ZIndex = 200
		Holder.Parent = ScreenGui

		local Layout = Instance.new("UIListLayout")
		Layout.Padding = UDim.new(0, 8)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.HorizontalAlignment = left and Enum.HorizontalAlignment.Left or (right and Enum.HorizontalAlignment.Right or Enum.HorizontalAlignment.Center)
		Layout.VerticalAlignment = bottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
		Layout.Parent = Holder
		return Holder
	end

	function BulbGui:_createResizeHandle(Shadow)
		local Handle = button(Shadow, {
			Name = "ResizeHandle", Size = UDim2.new(0, 22, 0, 22), Position = UDim2.new(1, -8, 1, -8),
			AnchorPoint = Vector2.new(1, 1), Text = "", ZIndex = 10,
		}, "panel")
		stroke(Handle, "line", 2)

		for _, d in ipairs({{14, 4}, {10, 8}, {14, 8}, {6, 12}, {10, 12}, {14, 12}}) do
			frame(Handle, {Size = UDim2.new(0, 4, 0, 4), Position = UDim2.new(0, d[1], 0, d[2]), ZIndex = 11}, "acc")
		end

		Handle.MouseEnter:Connect(function()
			smoothTween(Handle, {BackgroundColor3 = T.accSoft}, 0.15)
			UIS.MouseIcon = "rbxasset://SystemCursors/SizeNWSE"
		end)
		Handle.MouseLeave:Connect(function()
			smoothTween(Handle, {BackgroundColor3 = T.panel}, 0.15)
			UIS.MouseIcon = ""
		end)

		local resizing = false
		local startPos, startSize
		Handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				resizing = true
				startPos = input.Position
				startSize = Shadow.AbsoluteSize
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						resizing = false
						UIS.MouseIcon = ""
						if self._saveConfig then pcall(function() self:_saveConfig() end) end
					end
				end)
			end
		end)
		self:_conn(UIS.InputChanged, function(input)
			if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - startPos
				local minW, minH, maxW, maxH = self:_limits()
				local newWidth = math.clamp(startSize.X + delta.X, minW, maxW)
				local newHeight = math.clamp(startSize.Y + delta.Y, minH, maxH)
				Shadow.Size = UDim2.new(0, newWidth, 0, newHeight)
				if self._savedFlags then
					self._savedFlags["_WindowWidth"] = newWidth
					self._savedFlags["_WindowHeight"] = newHeight
				end
			end
		end)
		return Handle
	end

	function BulbGui:_updateGear()
		local gear = self.SettingsBtn
		if not gear then return end
		local on = self._settingsActive
		smoothTween(gear, {BackgroundColor3 = on and T.onAcc or T.panel, TextColor3 = on and T.acc or T.text}, 0.18)
	end

	function BulbGui:_selectTab(entry)
		if not entry or not self.Tabs then return end
		local changed = self._activeTab ~= entry
		for _, e in ipairs(self.Tabs) do
			local on = e == entry
			e.SetActive(on)
			e.Page.Scroll.Visible = on
		end
		self.SettingsPage.Scroll.Visible = false
		self._settingsActive = false
		self:_updateGear()
		self._activeTab = entry
		if changed then
			entry.Page.Scroll.Position = UDim2.new(0, 0, 0, 10)
			smoothTween(entry.Page.Scroll, {Position = UDim2.new(0, 0, 0, 0)}, 0.25)
		end
		entry.Page.Filter(self._query or "")
	end

	function BulbGui:_selectSettings()
		for _, e in ipairs(self.Tabs) do
			e.SetActive(false)
			e.Page.Scroll.Visible = false
		end
		self.SettingsPage.Scroll.Visible = true
		self.SettingsPage.Scroll.Position = UDim2.new(0, 0, 0, 10)
		smoothTween(self.SettingsPage.Scroll, {Position = UDim2.new(0, 0, 0, 0)}, 0.25)
		self._settingsActive = true
		self._activeTab = nil
		self:_updateGear()
		self.SettingsPage.Filter(self._query or "")
	end

	function BulbGui:_search(q)
		q = string.lower(q or "")
		self._query = q
		local counts = {}
		for _, e in ipairs(self.Tabs) do counts[e] = e.Page.Filter(q) end
		self.SettingsPage.Filter(q)
		if q ~= "" and not self._settingsActive and self._activeTab and counts[self._activeTab] == 0 then
			for _, e in ipairs(self.Tabs) do
				if counts[e] > 0 then
					self:_selectTab(e)
					break
				end
			end
		end
	end

	function BulbGui:Init(config)
		if type(config) == "string" then
			config = {Name = config}
		elseif type(config) ~= "table" then
			config = {}
		end
		if CoreGui:FindFirstChild("HubGui") then
			CoreGui.HubGui:Destroy()
		end
		if self._conns then
			for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
		end
		self._conns = {}
		table.clear(bindings)
		self:_initConfigSystem(config)

		local savedLang = normalizeLang(config.Language or self._savedFlags["_Language"])
		self._savedFlags["_Language"] = savedLang
		currentLang = savedLang
		self._lang = savedLang
		translatables = {}
		table.clear(transQueue)
		transWorking = false
		transBackoff = 0
		transEmail = config.TranslateEmail and tostring(config.TranslateEmail) or nil
		transSource = "Autodetect"
		if type(config.SourceLanguage) == "string" and config.SourceLanguage ~= "" then
			local sl = normalizeLang(config.SourceLanguage)
			if LANG_CODES[sl] and LANG_CODES[sl] ~= "" then
				transSource = LANG_CODES[sl]
			elseif string.lower(config.SourceLanguage) ~= "autodetect" and #config.SourceLanguage <= 5 then
				transSource = string.lower(config.SourceLanguage)
			end
		end
		local savedCache = self._savedFlags["_TransCache"]
		transCache = type(savedCache) == "table" and savedCache or {}
		transDirty = false

		local reqVer = toNum(config.Version, nil)
		local ver = GUI_VERSION
		if reqVer ~= nil and reqVer == reqVer then
			ver = math.max(0, math.floor(reqVer))
			if ver > GUI_VERSION then
				warn("[HubGui] Version " .. ver .. " exceeds GUI version " .. GUI_VERSION .. ", using " .. GUI_VERSION .. " instead.")
				ver = GUI_VERSION
			end
		end
		self._version = ver
		self._gate = false

		local themeDef = findTheme(config.Theme or self._savedFlags["_Theme"])
		setPalette(themeDef)
		self._themeName = themeDef.Name

		self._holdDelete = toBool(config.HoldToDelete, true)
		self._holdTime = math.max(0.2, toNum(config.HoldDeleteTime, 0.8))
		self._resizable = toBool(config.Resizable, true)
		self._searchEnabled = toBool(config.Search, true)
		self._defaultTab = config.DefaultTab

		self._activeTab, self._query = nil, ""
		self._minimized, self._animating = false, false
		self._settingsActive = false
		self._open = true
		self._lastTab = nil
		self._prevTab = nil
		self._showStats = config.ShowStats ~= false
		self._fps, self._ping = 0, 0
		self.Tabs = {}
		self.ActiveNotifs = {}

		local name = tostring(config.Name or "LuzaraGui")
		self:_showLoadNotification(config, name)
		local size = self:_calculateSize(config)
		local ScreenGui = self:_createScreenGui()
		local Shadow = self:_createShadow(ScreenGui, size)

		do
			local viewport = workspace.CurrentCamera.ViewportSize
			local w, h = self:_savedSizeOrDefault()
			Shadow.Size = UDim2.new(0, w, 0, h)
			Shadow.Position = UDim2.new(0, math.floor((viewport.X - w) / 2), 0, math.floor((viewport.Y - h) / 2))
		end

		local Main = self:_createMainFrame(Shadow)
		local ui = {}
		self._ui = ui

		local Header = frame(Main, {Name = "Header", Size = UDim2.new(1, 0, 0, HEAD_H)}, "acc")
		frame(Header, {Size = UDim2.new(1, 0, 0, 3), Position = UDim2.new(0, 0, 1, -3)}, "onAcc")

		local Logo = frame(Header, {
			Size = UDim2.new(0, 34, 0, 34), Position = UDim2.new(0, 12, 0.5, -1), AnchorPoint = Vector2.new(0, 0.5),
		}, "panel")
		stroke(Logo, "onAcc", 2)
		local HIcon = Instance.new("ImageLabel")
		HIcon.Size = UDim2.new(0, 20, 0, 20)
		HIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
		HIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		HIcon.BackgroundTransparency = 1
		HIcon.Image = "rbxassetid://" .. tostring(config.Icon or "10723434711")
		bind(HIcon, "ImageColor3", "acc")
		HIcon.Parent = Logo

		local TitleBox = frame(Header, {Size = UDim2.new(0.4, -58, 1, -3), Position = UDim2.new(0, 56, 0, 0)})
		label(TitleBox, {
			Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 0, 6), Text = string.upper(name), Font = F_T,
			TextSize = 16, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "onAcc")
		label(TitleBox, {
			Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, 29), Text = tostring(config.Subtitle or "Advanced UI Framework"),
			Font = F_BODY, TextSize = 11, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "onAccDim")

		local Controls = frame(Header, {
			Size = UDim2.new(0, 114, 1, -3), Position = UDim2.new(1, -10, 0, 0), AnchorPoint = Vector2.new(1, 0),
		})
		local CL = Instance.new("UIListLayout")
		CL.FillDirection = Enum.FillDirection.Horizontal
		CL.HorizontalAlignment = Enum.HorizontalAlignment.Right
		CL.VerticalAlignment = Enum.VerticalAlignment.Center
		CL.Padding = UDim.new(0, 6)
		CL.SortOrder = Enum.SortOrder.LayoutOrder
		CL.Parent = Controls

		local function ctrlBtn(text, order, size, font, bgSrc, txtSrc)
			local B = button(Controls, {
				Size = UDim2.new(0, 34, 0, 34), Text = text, Font = font, TextSize = size, LayoutOrder = order,
			}, bgSrc or "panel", txtSrc or "text")
			stroke(B, "onAcc", 2)
			return B
		end
		local SettingsBtn = ctrlBtn("⚙", 1, 16, Enum.Font.GothamBold,
			function() return BulbGui._settingsActive and T.onAcc or T.panel end,
			function() return BulbGui._settingsActive and T.acc or T.text end)
		local MinBtn = ctrlBtn("-", 2, 18, F_T)
		local CloseBtn = ctrlBtn("X", 3, 15, F_T)

		SettingsBtn.MouseEnter:Connect(function()
			if not self._settingsActive then smoothTween(SettingsBtn, {BackgroundColor3 = T.onAcc, TextColor3 = T.acc}, 0.15) end
		end)
		SettingsBtn.MouseLeave:Connect(function()
			if not self._settingsActive then smoothTween(SettingsBtn, {BackgroundColor3 = T.panel, TextColor3 = T.text}, 0.15) end
		end)
		MinBtn.MouseEnter:Connect(function() smoothTween(MinBtn, {BackgroundColor3 = T.onAcc, TextColor3 = T.acc}, 0.15) end)
		MinBtn.MouseLeave:Connect(function() smoothTween(MinBtn, {BackgroundColor3 = T.panel, TextColor3 = T.text}, 0.15) end)
		CloseBtn.MouseEnter:Connect(function() smoothTween(CloseBtn, {BackgroundColor3 = T.danger}, 0.15) end)
		CloseBtn.MouseLeave:Connect(function() smoothTween(CloseBtn, {BackgroundColor3 = T.panel}, 0.15) end)
		MinBtn.MouseButton1Click:Connect(function() self:_setMinimized(not self._minimized) end)
		CloseBtn.MouseButton1Click:Connect(function() self:_hideWindow() end)

		local SearchBar = frame(Header, {
			Size = UDim2.new(0.58, -140, 0, 28), Position = UDim2.new(0.42, 0, 0.5, -1), AnchorPoint = Vector2.new(0, 0.5),
			Visible = self._searchEnabled,
		}, "bg")
		local SStroke = stroke(SearchBar, "onAcc", 2)

		local Ring = frame(SearchBar, {Size = UDim2.new(0, 10, 0, 10), Position = UDim2.new(0, 10, 0.5, -6)})
		stroke(Ring, "acc", 2)
		frame(SearchBar, {Size = UDim2.new(0, 5, 0, 2), Position = UDim2.new(0, 18, 0.5, 5), Rotation = 45}, "acc")

		local SearchBox = Instance.new("TextBox")
		SearchBox.Size = UDim2.new(1, -92, 1, 0)
		SearchBox.Position = UDim2.new(0, 30, 0, 0)
		SearchBox.BackgroundTransparency = 1
		SearchBox.Text = ""
		SearchBox.PlaceholderText = "Search modules, toggles..."
		SearchBox.ClearTextOnFocus = false
		SearchBox.Font = F_BODY
		SearchBox.TextSize = 12
		SearchBox.TextXAlignment = LEFT
		bind(SearchBox, "TextColor3", "text")
		bind(SearchBox, "PlaceholderColor3", "dim2")
		SearchBox.Parent = SearchBar
		SearchBox.Focused:Connect(function() SStroke.Thickness = 3 end)
		SearchBox.FocusLost:Connect(function() SStroke.Thickness = 2 end)
		SearchBox:GetPropertyChangedSignal("Text"):Connect(function() self:_search(SearchBox.Text) end)

		local Hint = label(SearchBar, {
			Size = UDim2.new(0, 50, 0, 18), Position = UDim2.new(1, -6, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
			Text = "Ctrl+K", Font = F_BODY, TextSize = 10, BackgroundTransparency = 0,
		}, "dim")
		bind(Hint, "BackgroundColor3", "panel")

		local Sidebar = frame(Main, {Name = "Sidebar", Size = UDim2.new(0, SIDE_W, 1, -HEAD_H), Position = UDim2.new(0, 0, 0, HEAD_H)}, "side")
		frame(Sidebar, {Size = UDim2.new(0, 3, 1, 0), Position = UDim2.new(1, -3, 0, 0)}, "line")

		local TabScroll = Instance.new("ScrollingFrame")
		TabScroll.Name = "TabScroll"
		TabScroll.Size = UDim2.new(1, -3, 1, 0)
		TabScroll.BackgroundTransparency = 1
		TabScroll.BorderSizePixel = 0
		TabScroll.ScrollBarThickness = 0
		TabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		TabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		TabScroll.ScrollingDirection = Enum.ScrollingDirection.Y
		TabScroll.Parent = Sidebar
		local TabLayout = Instance.new("UIListLayout")
		TabLayout.Padding = UDim.new(0, 8)
		TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
		TabLayout.Parent = TabScroll
		local TabPad = Instance.new("UIPadding")
		TabPad.PaddingLeft = UDim.new(0, 8)
		TabPad.PaddingRight = UDim.new(0, 8)
		TabPad.PaddingTop = UDim.new(0, 10)
		TabPad.PaddingBottom = UDim.new(0, 10)
		TabPad.Parent = TabScroll

		local Pages = frame(Main, {
			Name = "Content", Size = UDim2.new(1, -(SIDE_W + 12), 1, -(HEAD_H + 8)), Position = UDim2.new(0, SIDE_W + 6, 0, HEAD_H + 4),
			ClipsDescendants = true,
		})

		ui.SearchBar, ui.SearchBox, ui.Hint = SearchBar, SearchBox, Hint

		local toggleKey = config.ToggleKey
		if typeof(toggleKey) ~= "EnumItem" then toggleKey = Enum.KeyCode.RightShift end

		self.ScreenGui = ScreenGui
		self.Main = Main
		self.Shadow = Shadow
		self.Header = Header
		self.Sidebar = Sidebar
		self.Pages = Pages
		self.Content = Pages
		self.TabScroll = TabScroll
		self.SearchBox = SearchBox
		self.SettingsBtn = SettingsBtn

		local ToggleBtn = self:_createToggleButton(ScreenGui)
		ToggleBtn.Visible = toBool(config.ToggleButton, true)
		if typeof(config.ToggleButtonPosition) == "UDim2" then
			ToggleBtn.Position = config.ToggleButtonPosition
		end
		if toBool(config.Draggable, true) then
			self:_setupDraggableWindow({Header}, Shadow)
		end
		local ResizeHandle = self:_createResizeHandle(Shadow)
		ResizeHandle.Visible = self._resizable
		self.ToggleBtn = ToggleBtn
		self.ResizeHandle = ResizeHandle
		self.NotifHolder = self:_createNotifHolder(ScreenGui, config.NotifyPosition)

		self:_conn(Main:GetPropertyChangedSignal("AbsoluteSize"), function() self:_applyLayout() end)

		local frames, acc = 0, 0
		self:_conn(RunService.RenderStepped, function(dt)
			frames += 1
			acc += dt
			if acc >= 0.5 then
				local fps = math.floor(frames / acc + 0.5)
				frames, acc = 0, 0
				local ping = 0
				pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
				self._fps, self._ping = fps, ping
				if ui.PillText and ui.Pill.Visible then
					local fc = fps >= 50 and T.ok or (fps >= 30 and T.warn or T.red)
					local pc = ping <= 0 and T.dim2 or (ping < 100 and T.ok or (ping < 180 and T.warn or T.red))
					local msText = ping > 0 and (ping .. "ms") or "--"
					ui.PillText.Text = string.format(
						'<font color="#%s">%d fps</font>  <font color="#%s">%s</font>',
						fc:ToHex(), fps, pc:ToHex(), msText
					)
				end
			end
		end)

		self:_conn(UIS.InputBegan, function(input, gpe)
			if self._searchEnabled and input.KeyCode == Enum.KeyCode.K and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
				if Shadow.Visible and SearchBar.Visible then
					task.defer(function()
						SearchBox:CaptureFocus()
						SearchBox.Text = self._query or ""
					end)
				end
			end
		end)

		local SettingsPage = buildPage(Pages, "Settings")
		self.SettingsPage = SettingsPage
		self.SettingsContent = SettingsPage.Scroll

		SettingsBtn.MouseButton1Click:Connect(function()
			if self._settingsActive then
				local back = self._prevTab
				if not back or back.Removed then back = self.Tabs[1] end
				if back then self:_selectTab(back) end
			else
				self._prevTab = self._activeTab
				self:_selectSettings()
			end
		end)

		local gameName = "Unknown"
		pcall(function()
			gameName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
		end)
		self:CreateSettingsParagraph({
			Title = "Information",
			Compact = true,
			NoTranslate = true,
			Content = {
				{Name = "HubGui Version", Value = tostring(TVersion), Type = "text"},
				{Name = "Style", Value = STYLE_NAME, Type = "text"},
				{Name = "GUI Version", Value = tostring(GUI_VERSION), Type = "text"},
				{Name = "Active Version", Value = tostring(self._version), Type = "text"},
				{Name = "Current User", Value = Players.LocalPlayer.Name, Type = "text"},
				{Name = "Game", Value = gameName, Type = "text"},
			},
		})

		self:CreateSettingsDropdown({
			Name = "Language",
			Description = "Select the interface language",
			Options = LANG_LIST,
			CurrentOption = currentLang,
			Flag = "_Language",
			Callback = function(opt)
				if type(opt) == "string" then BulbGui:SetLanguage(opt) end
			end
		})

		local themeNames = {}
		for _, def in ipairs(THEMES) do table.insert(themeNames, def.Name) end
		self:CreateSettingsDropdown({
			Name = "Theme",
			Description = "Switch the interface color skin",
			Options = themeNames,
			CurrentOption = self._themeName,
			Flag = "_Theme",
			Callback = function(opt)
				if type(opt) == "string" then BulbGui:SetTheme(opt) end
			end
		})
		self:CreateSettingsKeybind({
			Name = "UI Toggle Key",
			Description = "Show or hide the window",
			CurrentKeybind = toggleKey,
			Flag = "_ToggleKey",
			Callback = function() BulbGui:_toggleWindow() end
		})

		if toBool(config.StartHidden, false) then
			self._open = false
			Shadow.Visible = false
		end

		self:_updateLauncher()
		task.defer(function() self:_applyLayout() end)
		self._gate = true
		return self
	end

	function BulbGui:SetTheme(name)
		local def = findTheme(name)
		self._themeName = def.Name
		applyPalette(def, true)
		if self._savedFlags then
			self._savedFlags["_Theme"] = def.Name
			if self._saveConfig then pcall(function() self:_saveConfig() end) end
		end
	end

	function BulbGui:Destroy()
		if BulbGui._conns then
			for _, c in ipairs(BulbGui._conns) do pcall(function() c:Disconnect() end) end
		end
		BulbGui._conns = {}
		table.clear(bindings)
		clearQueue()
		translatables = {}
		if BulbGui.ScreenGui then pcall(function() BulbGui.ScreenGui:Destroy() end) end
		BulbGui.ScreenGui, BulbGui.Main, BulbGui.Shadow, BulbGui.NotifHolder = nil, nil, nil, nil
		BulbGui.Tabs, BulbGui._lastTab, BulbGui.Pages = {}, nil, nil
	end

	function BulbGui:Notify(config)
		config = config or {}
		if type(config) == "string" then config = {Content = config} end
		if config.Title and not config.Content then
			config.Content = config.Title
			config.Title = nil
		end
		local title = toStr(config.Title, "Notification")
		local content = toStr(config.Content, "This is a notification")
		local duration = toNum(config.Duration, 3)
		local image = toStr(config.Image, "10723434711")
		if not self.NotifHolder or not alive(self.NotifHolder) then return end

		local list = BulbGui.ActiveNotifs
		list.n = (list.n or 0) + 1
		local id = list.n
		table.insert(list, id)

		local Notif = frame(self.NotifHolder, {
			Name = "Notif_" .. id, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = id,
		}, "panel")
		stroke(Notif, "line", 3)

		local Scale = Instance.new("UIScale")
		Scale.Scale = 0.6
		Scale.Parent = Notif
		TweenService:Create(Scale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

		local NLayout = Instance.new("UIListLayout")
		NLayout.SortOrder = Enum.SortOrder.LayoutOrder
		NLayout.Parent = Notif

		frame(Notif, {Size = UDim2.new(1, 0, 0, 6), LayoutOrder = 1}, "acc")

		local Inner = frame(Notif, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 2})
		local IPad = Instance.new("UIPadding")
		IPad.PaddingLeft = UDim.new(0, 12)
		IPad.PaddingRight = UDim.new(0, 12)
		IPad.PaddingTop = UDim.new(0, 8)
		IPad.PaddingBottom = UDim.new(0, 10)
		IPad.Parent = Inner
		local ILayout = Instance.new("UIListLayout")
		ILayout.Padding = UDim.new(0, 6)
		ILayout.SortOrder = Enum.SortOrder.LayoutOrder
		ILayout.Parent = Inner

		local TitleRow = frame(Inner, {Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1})
		local RowLayout = Instance.new("UIListLayout")
		RowLayout.FillDirection = Enum.FillDirection.Horizontal
		RowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		RowLayout.Padding = UDim.new(0, 8)
		RowLayout.SortOrder = Enum.SortOrder.LayoutOrder
		RowLayout.Parent = TitleRow

		local NIcon = Instance.new("ImageLabel")
		NIcon.Size = UDim2.new(0, 18, 0, 18)
		NIcon.BackgroundTransparency = 1
		NIcon.Image = "rbxassetid://" .. image
		NIcon.LayoutOrder = 1
		bind(NIcon, "ImageColor3", "acc")
		NIcon.Parent = TitleRow

		local NTitle = label(TitleRow, {
			Size = UDim2.new(1, -26, 1, 0), Text = string.upper(title), Font = F_T, TextSize = 14,
			TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2,
		}, "text")
		trk(NTitle, "Text", title, upper)

		local NContent = label(Inner, {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = content, Font = F_BODY, TextSize = 12,
			TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, LayoutOrder = 2,
		}, "dim")
		trk(NContent, "Text", content)

		local ProgressBg = frame(Inner, {Size = UDim2.new(1, 0, 0, 6), LayoutOrder = 3}, "track")
		stroke(ProgressBg, "line", 1)
		local ProgressFill = frame(ProgressBg, {Size = UDim2.new(1, 0, 1, 0)}, "acc")
		TweenService:Create(ProgressFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 1, 0)}):Play()

		task.delay(duration, function()
			pcall(function()
				TweenService:Create(Scale, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0}):Play()
			end)
			task.wait(0.22)
			pcall(function() Notif:Destroy() end)
			local idx = table.find(list, id)
			if idx then table.remove(list, idx) end
		end)
	end

	function BulbGui:ConfirmationAction(config)
		config = config or {}
		if not self.ScreenGui or not alive(self.ScreenGui) then return end
		local title = tl(toStr(config.Title, "Confirmation"))
		local message = tl(toStr(config.Message, "Are you sure?"))
		local confirmText = tl(toStr(config.ConfirmText, "Yes"))
		local cancelText = tl(toStr(config.CancelText, "No"))
		local onConfirm = toFn(config.OnConfirm)
		local onCancel = toFn(config.OnCancel)

		local Overlay = frame(self.ScreenGui, {
			Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 100, Active = true,
		}, "shade")
		Overlay.BackgroundTransparency = 1
		smoothTween(Overlay, {BackgroundTransparency = 0.4}, 0.2)

		local dialogW = 340
		local okSize, msgSize = pcall(function()
			return TextService:GetTextSize(message, 13, F_BODY, Vector2.new(dialogW - 28 - SH, 1000))
		end)
		if not okSize then msgSize = Vector2.new(dialogW - 28, 40) end
		local dialogH = 38 + 14 + msgSize.Y + 16 + 34 + 16

		local Holder = frame(Overlay, {
			Size = UDim2.new(0, dialogW + SH, 0, dialogH + SH), Position = UDim2.new(0.5, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5), Active = true, ZIndex = 101,
		})

		local DScale = Instance.new("UIScale")
		DScale.Scale = 0.7
		DScale.Parent = Holder
		TweenService:Create(DScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

		frame(Holder, {
			Position = UDim2.new(0, SH + 1, 0, SH + 1), Size = UDim2.new(1, -SH - 1, 1, -SH - 1), ZIndex = 101,
		}, "shade")
		local Dialog = frame(Holder, {Size = UDim2.new(1, -SH - 1, 1, -SH - 1), ZIndex = 102}, "panel")
		stroke(Dialog, "line", 3)

		local single = config.Single == true
		local headSrc = single and "acc" or "danger"
		local DHeader = frame(Dialog, {Size = UDim2.new(1, 0, 0, 38), ZIndex = 103}, headSrc)
		frame(DHeader, {Size = UDim2.new(1, 0, 0, 3), Position = UDim2.new(0, 0, 1, -3), ZIndex = 104}, "onAcc")
		label(DHeader, {
			Size = UDim2.new(1, -28, 1, -3), Position = UDim2.new(0, 14, 0, 0), Text = "! " .. string.upper(title),
			Font = F_T, TextSize = 15, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 104,
		}, "onAcc")

		label(Dialog, {
			Size = UDim2.new(1, -28, 0, msgSize.Y), Position = UDim2.new(0, 14, 0, 52), Text = message, Font = F_BODY,
			TextSize = 13, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 103,
		}, "text")

		local ButtonContainer = frame(Dialog, {Size = UDim2.new(1, -28, 0, 34), Position = UDim2.new(0, 14, 1, -50), ZIndex = 103})
		local ButtonLayout = Instance.new("UIListLayout")
		ButtonLayout.FillDirection = Enum.FillDirection.Horizontal
		ButtonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		ButtonLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ButtonLayout.Padding = UDim.new(0, 10)
		ButtonLayout.Parent = ButtonContainer

		local function makeBtn(text, bgSrc, txtSrc, order)
			local B = button(ButtonContainer, {
				Size = UDim2.new(0, 92, 0, 34), Text = string.upper(text), Font = F_T, TextSize = 13, LayoutOrder = order, ZIndex = 104,
			}, bgSrc, txtSrc)
			stroke(B, "line", 2)
			local bg, tc = B.BackgroundColor3, B.TextColor3
			B.MouseEnter:Connect(function()
				smoothTween(B, {BackgroundColor3 = T.acc, TextColor3 = T.onAcc}, 0.12)
			end)
			B.MouseLeave:Connect(function()
				smoothTween(B, {BackgroundColor3 = bg, TextColor3 = tc}, 0.12)
			end)
			return B
		end

		local CancelBtn = (not single) and makeBtn(cancelText, "panel", "text", 0) or nil
		local ConfirmBtn = single and makeBtn(confirmText, "acc", "onAcc", 1) or makeBtn(confirmText, "danger", "onAcc", 1)

		local closed = false
		local function closeDialog()
			if closed then return end
			closed = true
			smoothTween(Overlay, {BackgroundTransparency = 1}, 0.15)
			TweenService:Create(DScale, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0.8}):Play()
			task.wait(0.16)
			Overlay:Destroy()
		end

		if CancelBtn then
			CancelBtn.MouseButton1Click:Connect(function()
				safe(onCancel)
				closeDialog()
			end)
		end
		ConfirmBtn.MouseButton1Click:Connect(function()
			safe(onConfirm)
			closeDialog()
		end)
		Overlay.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				safe(onCancel)
				closeDialog()
			end
		end)
	end

	local function removeTab(entry)
		if not entry or entry.Removed then return false end
		entry.Removed = true
		pcall(function() entry.Btn:Destroy() end)
		pcall(function() entry.Page.Scroll:Destroy() end)
		for i, tab in ipairs(BulbGui.Tabs or {}) do
			if tab == entry then table.remove(BulbGui.Tabs, i) break end
		end
		if BulbGui._lastTab and rawget(BulbGui._lastTab, "_entry") == entry then
			BulbGui._lastTab = nil
		end
		if BulbGui._prevTab == entry then BulbGui._prevTab = nil end
		if BulbGui._activeTab == entry then
			BulbGui._activeTab = nil
			if BulbGui.Tabs[1] then
				BulbGui:_selectTab(BulbGui.Tabs[1])
			else
				BulbGui:_selectSettings()
			end
		end
		return true
	end

	local Impl = {}

	function Impl.CreateTab(self, cfg)
		if not BulbGui.Pages or not BulbGui.Tabs then
			error("call Init first")
		end
		local name = toStr(cfg.Name, "Tab")
		local icon = cfg.Icon or 4483362458

		local page = buildPage(BulbGui.Pages, name)
		local active = false

		local TabBtn = button(BulbGui.TabScroll, {
			Name = "Tab_" .. name, Size = UDim2.new(1, 0, 0, 38), Text = "", LayoutOrder = #BulbGui.Tabs + 1,
		}, function() return active and T.acc or T.panel end)
		stroke(TabBtn, "line", 2)

		local TabIcon = Instance.new("ImageLabel")
		TabIcon.Size = UDim2.new(0, 16, 0, 16)
		TabIcon.Position = UDim2.new(0, 8, 0.5, 0)
		TabIcon.AnchorPoint = Vector2.new(0, 0.5)
		TabIcon.BackgroundTransparency = 1
		TabIcon.Image = "rbxassetid://" .. tostring(icon)
		bind(TabIcon, "ImageColor3", function() return active and T.onAcc or T.text end)
		TabIcon.Parent = TabBtn

		local TabLabel = label(TabBtn, {
			Size = UDim2.new(1, -32, 1, 0), Position = UDim2.new(0, 30, 0, 0), Text = name, Font = F_BODY, TextSize = 13,
			TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, function() return active and T.onAcc or T.text end)
		trk(TabLabel, "Text", name)

		local entry = {Name = name, Page = page, Content = page.Scroll, Btn = TabBtn, Label = TabLabel, Icon = TabIcon}

		function entry.SetActive(on)
			active = on
			smoothTween(TabBtn, {BackgroundColor3 = on and T.acc or T.panel}, 0.15)
			smoothTween(TabLabel, {TextColor3 = on and T.onAcc or T.text}, 0.15)
			smoothTween(TabIcon, {ImageColor3 = on and T.onAcc or T.text}, 0.15)
		end

		TabBtn.MouseEnter:Connect(function()
			if not active then smoothTween(TabBtn, {BackgroundColor3 = T.accSoft}, 0.12) end
		end)
		TabBtn.MouseLeave:Connect(function()
			if not active then smoothTween(TabBtn, {BackgroundColor3 = T.panel}, 0.12) end
		end)

		table.insert(BulbGui.Tabs, entry)

		local held = false
		local holdTimer = nil

		TabBtn.MouseButton1Click:Connect(function()
			if held then
				held = false
				return
			end
			BulbGui:_selectTab(entry)
		end)
		TabBtn.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if not BulbGui._holdDelete then return end
			if holdTimer then task.cancel(holdTimer) end
			holdTimer = task.delay(BulbGui._holdTime or 0.8, function()
				holdTimer = nil
				if not BulbGui._holdDelete then return end
				held = true
				BulbGui:DeleteTab(entry, true)
			end)
		end)
		TabBtn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				if holdTimer then task.cancel(holdTimer); holdTimer = nil end
			end
		end)

		local isDefault = false
		local dt = BulbGui._defaultTab
		if dt ~= nil then
			if type(dt) == "number" then
				isDefault = (#BulbGui.Tabs == dt)
			else
				isDefault = string.lower(tostring(dt)) == string.lower(name)
			end
			if isDefault then BulbGui._defaultTab = nil end
		end

		if toBool(cfg.Expanded, false) or isDefault or (BulbGui._activeTab == nil and not BulbGui._settingsActive) then
			BulbGui:_selectTab(entry)
		end

		local proxy = setmetatable({
			Name = name,
			TabContent = page.Scroll,
			ContentLayout = page.Layout,
			Frame = page.Scroll,
			Body = page.Scroll,
			_entry = entry,
			Select = function() BulbGui:_selectTab(entry) end,
			Delete = function(a, b) return BulbGui:DeleteTab(entry, a == true or b == true) end,
			Destroy = function() return BulbGui:DeleteTab(entry, false) end,
			Exists = function() return not entry.Removed end,
			Expand = function() BulbGui:_selectTab(entry) end,
			Toggle = function() BulbGui:_selectTab(entry) end,
			IsCollapsed = function() return BulbGui._activeTab ~= entry end,
		}, {
			__index = BulbGui
		})
		entry.Proxy = proxy
		BulbGui._lastTab = proxy
		return proxy
	end

	function Impl.CreateSection(self, cfg)
		local text = toStr(cfg.Name, "Section")
		local description = cfg.Description and tostring(cfg.Description) or nil
		local hasDesc = description ~= nil and description ~= ""
		local _, container = getParent(self, cfg)
		if not container then return Null, Null end
		local page = pageOf[container]
		if not page then return Null, Null end
		local collapsed = false
		if cfg.Collapsed ~= nil then
			collapsed = toBool(cfg.Collapsed, false)
		elseif cfg.Expanded ~= nil then
			collapsed = not toBool(cfg.Expanded, true)
		end

		local Root = frame(container, {
			Name = "Section", Size = UDim2.new(1, -SH, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, ClipsDescendants = true,
		}, "note")
		stroke(Root, "line", 2)

		local RL = Instance.new("UIListLayout")
		RL.SortOrder = Enum.SortOrder.LayoutOrder
		RL.HorizontalAlignment = Enum.HorizontalAlignment.Center
		RL.Parent = Root

		local Head = button(Root, {
			Name = "Head", Size = UDim2.new(1, 0, 0, hasDesc and 54 or 36), Text = "", LayoutOrder = 1,
		}, "acc")

		local TitleLbl = label(Head, {
			Size = UDim2.new(1, -50, 0, 20), Position = UDim2.new(0, 14, 0, hasDesc and 8 or 8), Text = string.upper(text),
			Font = F_T, TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "onAcc")
		trk(TitleLbl, "Text", text, upper)
		if hasDesc then
			local DescLbl = label(Head, {
				Size = UDim2.new(1, -50, 0, 14), Position = UDim2.new(0, 14, 0, 30), Text = description,
				Font = F_BODY, TextSize = 11, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
			}, "onAccDim")
			trk(DescLbl, "Text", description)
		end

		local Arrow = label(Head, {
			Size = UDim2.new(0, 22, 0, 20), Position = UDim2.new(1, -30, 0, 8), Text = collapsed and "+" or "-",
			Font = F_T, TextSize = 16,
		}, "onAcc")

		local Div = frame(Root, {Size = UDim2.new(1, 0, 0, 3), LayoutOrder = 2, Visible = not collapsed}, "line")

		local Body = frame(Root, {
			Name = "Body", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 3, Visible = not collapsed,
		})
		local BL = Instance.new("UIListLayout")
		BL.Padding = UDim.new(0, 8)
		BL.SortOrder = Enum.SortOrder.LayoutOrder
		BL.Parent = Body
		local BP = Instance.new("UIPadding")
		BP.PaddingLeft = UDim.new(0, 8)
		BP.PaddingRight = UDim.new(0, 8)
		BP.PaddingTop = UDim.new(0, 10)
		BP.PaddingBottom = UDim.new(0, 8)
		BP.Parent = Body

		local function setCollapsed(state)
			collapsed = state and true or false
			Body.Visible = not collapsed
			Div.Visible = not collapsed
			Arrow.Text = collapsed and "+" or "-"
		end
		Head.MouseButton1Click:Connect(function() setCollapsed(not collapsed) end)

		local sec = {Root = Root, Body = Body, items = {}, page = page, key = string.lower(text .. " " .. (description or ""))}
		table.insert(page.Sections, sec)
		secOf[Body] = sec
		currentBody[container] = Body

		return Root, {
			Frame = Root,
			Body = Body,
			Collapse = function() setCollapsed(true) end,
			Expand = function() setCollapsed(false) end,
			Toggle = function() setCollapsed(not collapsed) end,
			IsCollapsed = function() return collapsed end,
			Destroy = function() pcall(function() Root:Destroy() end) end,
		}
	end

	function Impl.CreateButton(self, cfg)
		local text = toStr(cfg.Name, "Button")
		local callback = toFn(cfg.Callback)
		local hold = toFn(cfg.Hold)
		local onDelete = toFn(cfg.OnDelete)
		local deleteTitle = toStr(cfg.DeleteTitle, "Delete Button")
		local deleteMessage = toStr(cfg.DeleteMessage, "Are you sure you want to delete button '" .. text .. "'?")
		local deleteMode = toStr(cfg.DeleteMode, "none")
		local interactText = toStr(cfg.Interact, "Execute")
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local Outer, Face = makeCard(parent, 46)
		addStrip(Face, "acc")
		local function measureBtn(str)
			return math.clamp(measure(str, 13, F_T) + 26, 76, 200)
		end
		local adjustedWidth = measureBtn(interactText)

		local ButtonLabel = label(Face, {
			Size = UDim2.new(1, -(adjustedWidth + 30), 1, 0), Position = UDim2.new(0, 16, 0, 0), Text = text, Font = F_BODY,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		local nameEntry = trk(ButtonLabel, "Text", text)
		local bDesc = addDescription(Face, ButtonLabel, description)
		fitRow(Outer, ButtonLabel, bDesc, 0)

		local Btn = button(Face, {
			Size = UDim2.new(0, adjustedWidth, 0, 30), Position = UDim2.new(1, -adjustedWidth - 10, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5), Text = string.upper(interactText), Font = F_T, TextSize = 13,
		}, "acc", "onAcc")
		stroke(Btn, "onAcc", 2)

		local holdState = attachHold(Btn, hold, toNum(cfg.HoldDuration, 0.6))

		Btn.MouseEnter:Connect(function() smoothTween(Btn, {BackgroundColor3 = T.onAcc, TextColor3 = T.acc}, 0.12) end)
		Btn.MouseLeave:Connect(function() smoothTween(Btn, {BackgroundColor3 = T.acc, TextColor3 = T.onAcc}, 0.12) end)
		Btn.MouseButton1Down:Connect(function()
			smoothTween(Btn, {Size = UDim2.new(0, adjustedWidth - 4, 0, 26)}, 0.06)
		end)
		Btn.MouseButton1Up:Connect(function()
			smoothTween(Btn, {Size = UDim2.new(0, adjustedWidth, 0, 30)}, 0.1)
		end)
		Btn.MouseButton1Click:Connect(function()
			if holdState.fired then
				holdState.fired = false
				return
			end
			if deleteMode == "instant" then
				safe(onDelete)
				Outer:Destroy()
			elseif deleteMode == "confirm" then
				BulbGui:ConfirmationAction({
					Title = deleteTitle,
					Message = deleteMessage,
					ConfirmText = toStr(cfg.ConfirmText, "Delete"),
					CancelText = "Cancel",
					OnConfirm = function()
						safe(onDelete)
						Outer:Destroy()
					end
				})
			else
				safe(callback)
			end
		end)

		reg(parent, Outer, text)
		return finish({
			Frame = Outer,
			Button = Btn,
			Label = ButtonLabel,
			Set = function(_, property, value)
				if property == "Name" then
					nameEntry.orig = tostring(value)
					applyEntry(nameEntry)
				elseif property == "Interact" then
					value = tostring(value)
					Btn.Text = string.upper(value)
					local aw = measureBtn(value)
					adjustedWidth = aw
					ButtonLabel.Size = UDim2.new(1, -(aw + 30), ButtonLabel.Size.Y.Scale, ButtonLabel.Size.Y.Offset)
					smoothTween(Btn, {
						Size = UDim2.new(0, aw, 0, 30),
						Position = UDim2.new(1, -aw - 10, 0.5, 0)
					}, 0.25)
				elseif property == "Visible" then
					Outer.Visible = value and true or false
				elseif property == "Callback" then
					callback = toFn(value)
				elseif property == "Hold" then
					hold = toFn(value)
				end
			end
		}, Outer)
	end

	local ParaSkin = {
		F_B = F_T, F_M = F_BODY, F_R = F_BODY, F_C = F_BODY,
		K = {inset = "shade", border = "line", accBorder = "acc", soft = "accSoft", white = "text", dim2 = "dim2"},
		panelKey = function() return "note" end,
		corner = function() end,
		stroke = function(inst, src, th, tr) return stroke(inst, src, th and math.max(th, 2) or 2, tr) end,
		inset = -SH,
		titleFmt = markUpper,
		reg = function(parent, frm, name)
			reg(parent, frm, name)
			local sec = secOf[parent]
			if sec then return sec.items[#sec.items] end
			local page = pageOf[parent]
			if page then return page.Items[#page.Items] end
			return nil
		end,
	}
	Impl.CreateParagraph = makeParagraph(ParaSkin)

	function Impl.CreateInput(self, cfg)
		local text = toStr(cfg.Name, "Input")
		local placeholder = toStr(cfg.PlaceholderText, "Enter text...")
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		local removeTextAfterFocusLost = toBool(cfg.RemoveTextAfterFocusLost, false)
		local currentValue = toStr(cfg.CurrentValue, "")
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			currentValue = tostring(BulbGui._savedFlags[flag])
		end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local Outer, Face = makeCard(parent, 46)
		addStrip(Face, "hot")
		local InputLabel = label(Face, {
			Size = UDim2.new(0.35, 0, 1, 0), Position = UDim2.new(0, 16, 0, 0), Text = text, Font = F_BODY,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(InputLabel, "Text", text)
		local iDesc = addDescription(Face, InputLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(Outer, InputLabel, iDesc, 0)

		local InputBox = Instance.new("TextBox")
		InputBox.Size = UDim2.new(0.6, -16, 0, 30)
		InputBox.Position = UDim2.new(0.4, 0, 0.5, 0)
		InputBox.AnchorPoint = Vector2.new(0, 0.5)
		InputBox.Text = currentValue
		InputBox.PlaceholderText = placeholder
		InputBox.Font = F_BODY
		InputBox.TextSize = 12
		InputBox.TextXAlignment = LEFT
		InputBox.ClearTextOnFocus = false
		InputBox.BorderSizePixel = 0
		bind(InputBox, "BackgroundColor3", "bg")
		bind(InputBox, "PlaceholderColor3", "dim2")
		bind(InputBox, "TextColor3", "text")
		InputBox.Parent = Face
		local IStroke = stroke(InputBox, "line", 2)

		local InputPadding = Instance.new("UIPadding")
		InputPadding.PaddingLeft = UDim.new(0, 8)
		InputPadding.PaddingRight = UDim.new(0, 8)
		InputPadding.Parent = InputBox

		local function saveValue(value)
			currentValue = value
			if flag then
				BulbGui._savedFlags[flag] = value
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		InputBox.Focused:Connect(function()
			smoothTween(InputBox, {BackgroundColor3 = T.accSoft}, 0.12)
			IStroke.Thickness = 3
		end)
		InputBox.FocusLost:Connect(function()
			smoothTween(InputBox, {BackgroundColor3 = T.bg}, 0.12)
			IStroke.Thickness = 2
			local inputValue = InputBox.Text
			saveValue(inputValue)
			safe(callback, inputValue)
			if removeTextAfterFocusLost then
				InputBox.Text = ""
			end
		end)
		if not removeTextAfterFocusLost then
			InputBox:GetPropertyChangedSignal("Text"):Connect(function()
				local inputValue = InputBox.Text
				saveValue(inputValue)
				safe(callback, inputValue)
			end)
		end

		reg(parent, Outer, text)
		return finish({
			Frame = Outer,
			Box = InputBox,
			Label = InputLabel,
			Set = function(_, newValue)
				InputBox.Text = tostring(newValue)
				saveValue(tostring(newValue))
				safe(callback, tostring(newValue))
			end,
			Get = function()
				return currentValue
			end
		}, Outer)
	end

	function Impl.CreateToggle(self, cfg)
		local text = toStr(cfg.Name, "Toggle")
		local flag = cfg.Flag
		local callback = toFn(cfg.Callback)
		local hold = toFn(cfg.Hold)
		local current = toBool(cfg.CurrentValue, false)
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			current = toBool(BulbGui._savedFlags[flag], current)
		end
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local Outer, Face = makeCard(parent, 46)
		local Strip = addStrip(Face, function() return current and T.acc or T.track end)

		local ToggleLabel = label(Face, {
			Size = UDim2.new(1, -90, 1, 0), Position = UDim2.new(0, 16, 0, 0), Text = text, Font = F_BODY,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(ToggleLabel, "Text", text)
		local tDesc = addDescription(Face, ToggleLabel, description)
		fitRow(Outer, ToggleLabel, tDesc, 0)

		local ToggleBtn = button(Face, {
			Size = UDim2.new(0, 56, 0, 26), Position = UDim2.new(1, -66, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Text = "",
		}, function() return current and T.acc or T.track end)
		stroke(ToggleBtn, "line", 2)

		local StateText = label(ToggleBtn, {
			Size = UDim2.new(1, -10, 1, 0), Position = UDim2.new(0, 5, 0, 0), Text = current and "ON" or "OFF", Font = F_T,
			TextSize = 10, TextXAlignment = current and LEFT or Enum.TextXAlignment.Right,
		}, function() return current and T.onAcc or T.text end)

		local Knob = frame(ToggleBtn, {
			Size = UDim2.new(0, 18, 0, 18), Position = current and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 4, 0.5, 0),
			AnchorPoint = Vector2.new(0, 0.5), ZIndex = 2,
		}, function() return current and T.onAcc or T.dim end)

		local function setState(state)
			state = state and true or false
			current = state
			smoothTween(ToggleBtn, {BackgroundColor3 = state and T.acc or T.track}, 0.18)
			smoothTween(Knob, {
				Position = state and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 4, 0.5, 0),
				BackgroundColor3 = state and T.onAcc or T.dim,
			}, 0.18)
			smoothTween(Strip, {BackgroundColor3 = state and T.acc or T.track}, 0.18)
			StateText.Text = state and "ON" or "OFF"
			StateText.TextColor3 = state and T.onAcc or T.text
			StateText.TextXAlignment = state and LEFT or Enum.TextXAlignment.Right
			if flag then
				BulbGui._savedFlags[flag] = current
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
			safe(callback, current)
		end

		local holdState = attachHold(ToggleBtn, hold, toNum(cfg.HoldDuration, 0.6))
		ToggleBtn.MouseButton1Click:Connect(function()
			if holdState.fired then
				holdState.fired = false
				return
			end
			setState(not current)
		end)
		if current then
			task.defer(function() setState(true) end)
		end

		reg(parent, Outer, text)
		return finish({
			Frame = Outer,
			Button = ToggleBtn,
			Label = ToggleLabel,
			State = function() return current end,
			Set = function(_, v)
				if type(_) == "boolean" and v == nil then v = _ end
				setState(toBool(v, false))
			end,
			SetCallback = function(_, f) callback = toFn(f) end,
			SetHold = function(_, f) hold = toFn(f) end,
		}, Outer)
	end

	function Impl.CreateSlider(self, cfg)
		local text = toStr(cfg.Name, "Slider")
		local range = type(cfg.Range) == "table" and cfg.Range or {}
		local min = toNum(range[1], toNum(cfg.Min, 0))
		local max = toNum(range[2], toNum(cfg.Max, 100))
		if max <= min then max = min + 1 end
		local increment = toNum(cfg.Increment, 1)
		if increment <= 0 then increment = 1 end
		local callback = toFn(cfg.Callback)
		local suffix = toStr(cfg.Suffix, "")
		local flag = cfg.Flag
		local value = toNum(cfg.CurrentValue, min)
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			value = toNum(BulbGui._savedFlags[flag], value)
		end
		value = math.clamp(value, min, max)

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local Outer, Face = makeCard(parent, 60)
		addStrip(Face, "acc")
		local SliderLabel = label(Face, {
			Size = UDim2.new(1, -100, 0, 22), Position = UDim2.new(0, 16, 0, 6), Text = text, Font = F_BODY,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(SliderLabel, "Text", text)
		local sDesc = addDescription(Face, SliderLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(Outer, SliderLabel, sDesc, 28)

		local ValueBox = Instance.new("TextBox")
		ValueBox.Size = UDim2.new(0, 70, 0, 24)
		ValueBox.Position = UDim2.new(1, -80, 0, 6)
		ValueBox.Text = fmt(value) .. suffix
		ValueBox.Font = F_BODY
		ValueBox.TextSize = 12
		ValueBox.TextXAlignment = Enum.TextXAlignment.Center
		ValueBox.ClearTextOnFocus = false
		ValueBox.BorderSizePixel = 0
		bind(ValueBox, "BackgroundColor3", "acc")
		bind(ValueBox, "TextColor3", "onAcc")
		ValueBox.Parent = Face
		stroke(ValueBox, "onAcc", 2)

		local Hit = frame(Face, {Size = UDim2.new(1, -32, 0, 26), Position = UDim2.new(0, 16, 1, -34)})

		local SliderBg = frame(Hit, {
			Size = UDim2.new(1, 0, 0, 10), Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
		}, "bg")
		stroke(SliderBg, "line", 2)

		local SliderFill = frame(SliderBg, {Size = UDim2.new((value - min) / (max - min), 0, 1, 0)}, "acc")

		local SliderButton = frame(SliderBg, {
			Size = UDim2.new(0, 12, 0, 22), Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 5,
		}, "text")
		stroke(SliderButton, "onAcc", 2)

		local dragging = false
		local function updateValue(newValue, skipCallback)
			newValue = math.round(newValue / increment) * increment
			newValue = math.clamp(newValue, min, max)
			value = newValue
			local percent = (value - min) / (max - min)
			SliderFill.Size = UDim2.new(percent, 0, 1, 0)
			SliderButton.Position = UDim2.new(percent, 0, 0.5, 0)
			ValueBox.Text = fmt(value) .. suffix
			if flag then
				BulbGui._savedFlags[flag] = value
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
			if not skipCallback then
				safe(callback, value)
			end
		end

		local function updateFromX(x)
			local w = SliderBg.AbsoluteSize.X
			if w <= 0 then return end
			local percent = math.clamp((x - SliderBg.AbsolutePosition.X) / w, 0, 1)
			updateValue(min + (max - min) * percent)
		end

		Hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				smoothTween(SliderButton, {Size = UDim2.new(0, 16, 0, 26)}, 0.1)
				updateFromX(input.Position.X)
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						smoothTween(SliderButton, {Size = UDim2.new(0, 12, 0, 22)}, 0.15)
					end
				end)
			end
		end)
		BulbGui:_conn(UIS.InputChanged, function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromX(input.Position.X)
			end
		end)
		ValueBox.FocusLost:Connect(function()
			local cleaned = ValueBox.Text
			if suffix ~= "" then
				cleaned = cleaned:gsub(escapePattern(suffix), "")
			end
			cleaned = cleaned:gsub("%s+", "")
			local typed = tonumber(cleaned)
			if typed then
				updateValue(typed, false)
			else
				ValueBox.Text = fmt(value) .. suffix
			end
		end)
		updateValue(value, false)

		reg(parent, Outer, text)
		return finish({
			Frame = Outer,
			Get = function() return value end,
			Set = function(_, newValue)
				updateValue(toNum(newValue, value), true)
			end
		}, Outer)
	end

	function Impl.CreateDropdown(self, cfg)
		local text = toStr(cfg.Name, "Dropdown")
		local options = {}
		if type(cfg.Options) == "table" then
			for _, o in ipairs(cfg.Options) do table.insert(options, tostring(o)) end
		end
		if #options == 0 then options = {"Option 1", "Option 2"} end
		local multipleOptions = toBool(cfg.MultipleOptions, false)
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		local currentOption = cfg.CurrentOption
		if currentOption == nil then currentOption = cfg.CurrentValue end
		if type(currentOption) == "table" then currentOption = currentOption[1] end
		currentOption = currentOption ~= nil and tostring(currentOption) or options[1]
		local current = multipleOptions and {} or currentOption
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			current = BulbGui._savedFlags[flag]
		end
		if multipleOptions then
			if type(current) ~= "table" then
				current = (type(current) == "string" and current ~= "") and {[current] = true} or {}
			end
		elseif type(current) == "table" then
			current = current[1]
		end
		if not multipleOptions and type(current) ~= "string" then current = options[1] end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local Wrap = frame(parent, {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y})
		local WL = Instance.new("UIListLayout")
		WL.Padding = UDim.new(0, 4)
		WL.SortOrder = Enum.SortOrder.LayoutOrder
		WL.Parent = Wrap

		local Outer, Face = makeCard(Wrap, 46)
		Outer.LayoutOrder = 1
		addStrip(Face, "acc")
		local Label = label(Face, {
			Size = UDim2.new(0.45, -16, 1, 0), Position = UDim2.new(0, 16, 0, 0), Text = text, Font = F_BODY,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(Label, "Text", text)
		local dDesc = addDescription(Face, Label, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(Outer, Label, dDesc, 0)

		local DropBtn = button(Face, {
			Size = UDim2.new(0.52, -10, 0, 32), Position = UDim2.new(0.46, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5), Text = "",
		}, "bg")
		local DropStroke = stroke(DropBtn, "line", 2)

		local DropLabel = label(DropBtn, {
			Size = UDim2.new(1, -34, 1, 0), Position = UDim2.new(0, 8, 0, 0),
			Text = multipleOptions and "None" or (current or ""), Font = F_BODY, TextSize = 12,
			TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")

		local ArrowBox = frame(DropBtn, {Size = UDim2.new(0, 24, 1, 0), Position = UDim2.new(1, -24, 0, 0)}, "acc")
		local Arrow = label(ArrowBox, {Size = UDim2.new(1, 0, 1, 0), Text = "v", Font = F_T, TextSize = 13}, "onAcc")

		local OptionFrame = frame(Wrap, {
			Size = UDim2.new(1, -SH, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, LayoutOrder = 2,
		}, "panel")
		stroke(OptionFrame, "line", 2)

		local Layout = Instance.new("UIListLayout")
		Layout.FillDirection = Enum.FillDirection.Horizontal
		Layout.Wraps = true
		Layout.Padding = UDim.new(0, 6)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Parent = OptionFrame

		local Padding = Instance.new("UIPadding")
		Padding.PaddingTop = UDim.new(0, 8)
		Padding.PaddingBottom = UDim.new(0, 8)
		Padding.PaddingLeft = UDim.new(0, 8)
		Padding.PaddingRight = UDim.new(0, 8)
		Padding.Parent = OptionFrame

		local optionButtons = {}
		local expanded = false

		local function saveFlag()
			if flag then
				BulbGui._savedFlags[flag] = current
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		local function updateDisplay()
			if multipleOptions then
				local count = 0
				for _ in pairs(current) do count = count + 1 end
				DropLabel.Text = count > 0 and count .. " Selected" or "None"
			else
				DropLabel.Text = current or ""
			end
		end

		local function setExpanded(state)
			expanded = state
			OptionFrame.Visible = state
			smoothTween(Arrow, {Rotation = state and 180 or 0}, 0.2)
			smoothTween(DropBtn, {BackgroundColor3 = state and T.accSoft or T.bg}, 0.15)
		end

		local function selectOption(opt)
			if multipleOptions then
				if current[opt] then current[opt] = nil else current[opt] = true end
				updateDisplay()
				saveFlag()
				safe(callback, current)
			else
				current = opt
				updateDisplay()
				setExpanded(false)
				saveFlag()
				safe(callback, current)
			end
		end

		local function isSel(opt)
			if multipleOptions then return current[opt] and true or false end
			return opt == current
		end

		local function createOptionButton(opt)
			local OptBtn = button(OptionFrame, {
				Size = UDim2.new(0, measure(opt, 12, F_BODY) + 24, 0, 26), Text = opt, Font = F_BODY, TextSize = 12,
			}, function() return isSel(opt) and T.acc or T.bg end, function() return isSel(opt) and T.onAcc or T.text end)
			stroke(OptBtn, "line", 2)

			local function refreshSelected(sel)
				smoothTween(OptBtn, {BackgroundColor3 = sel and T.acc or T.bg, TextColor3 = sel and T.onAcc or T.text}, 0.15)
			end

			OptBtn.MouseEnter:Connect(function()
				if not isSel(opt) then smoothTween(OptBtn, {BackgroundColor3 = T.accSoft}, 0.1) end
			end)
			OptBtn.MouseLeave:Connect(function()
				if not isSel(opt) then smoothTween(OptBtn, {BackgroundColor3 = T.bg}, 0.1) end
			end)
			OptBtn.MouseButton1Click:Connect(function()
				selectOption(opt)
				for k, btnData in pairs(optionButtons) do
					btnData.refresh(isSel(k))
				end
			end)
			optionButtons[opt] = {button = OptBtn, refresh = refreshSelected}
			return OptBtn
		end

		for _, opt in ipairs(options) do
			createOptionButton(opt)
		end

		DropBtn.MouseButton1Click:Connect(function()
			setExpanded(not expanded)
		end)
		updateDisplay()

		reg(parent, Wrap, text)
		return finish({
			Frame = Wrap,
			Button = DropBtn,
			Label = Label,
			State = function() return current end,
			Set = function(_, value)
				if multipleOptions then
					if type(value) == "table" then
						current = value
					elseif value ~= nil then
						selectOption(tostring(value))
					end
				else
					if value ~= nil and table.find(options, tostring(value)) then
						current = tostring(value)
					end
				end
				updateDisplay()
				saveFlag()
				for k, btnData in pairs(optionButtons) do
					btnData.refresh(isSel(k))
				end
				safe(callback, current)
			end,
			Add = function(_, newOption)
				newOption = tostring(newOption)
				if table.find(options, newOption) then return end
				table.insert(options, newOption)
				createOptionButton(newOption)
			end,
			Remove = function(_, optionToRemove)
				optionToRemove = tostring(optionToRemove)
				local index = table.find(options, optionToRemove)
				if not index then return end
				table.remove(options, index)
				if optionButtons[optionToRemove] then
					optionButtons[optionToRemove].button:Destroy()
					optionButtons[optionToRemove] = nil
				end
				if multipleOptions then
					current[optionToRemove] = nil
					updateDisplay()
				else
					if current == optionToRemove and #options > 0 then
						selectOption(options[1])
					end
				end
				saveFlag()
			end,
			Clear = function(_)
				for _, btnData in pairs(optionButtons) do
					btnData.button:Destroy()
				end
				options = {}
				optionButtons = {}
				if multipleOptions then current = {} else current = nil end
				updateDisplay()
				saveFlag()
			end,
			Refresh = function(_, newOptions, keepCurrent)
				for _, btnData in pairs(optionButtons) do
					btnData.button:Destroy()
				end
				optionButtons = {}
				if type(newOptions) == "table" then
					options = {}
					for _, o in ipairs(newOptions) do table.insert(options, tostring(o)) end
				end
				if multipleOptions then
					if not keepCurrent then current = {} end
				else
					if not keepCurrent or current == nil or not table.find(options, current) then
						current = options[1] or nil
					end
				end
				for _, opt in ipairs(options) do
					createOptionButton(opt)
				end
				updateDisplay()
				saveFlag()
			end
		}, Wrap)
	end

	function Impl.CreateKeybind(self, cfg)
		local text = toStr(cfg.Name, "Keybind")
		local currentKey = Enum.KeyCode.F
		local requested = cfg.CurrentKeybind
		if typeof(requested) == "EnumItem" and requested.EnumType == Enum.KeyCode then
			currentKey = requested
		elseif type(requested) == "string" then
			local ok, k = pcall(function() return Enum.KeyCode[requested] end)
			if ok and k then currentKey = k end
		end
		local holdToInteract = toBool(cfg.HoldToInteract, false)
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		if flag and BulbGui._savedFlags and type(BulbGui._savedFlags[flag]) == "string" then
			local ok, saved = pcall(function() return Enum.KeyCode[BulbGui._savedFlags[flag]] end)
			if ok and saved then currentKey = saved end
		end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local Outer, Face = makeCard(parent, 46)
		addStrip(Face, "hot")
		local KeyLabel = label(Face, {
			Size = UDim2.new(1, -124, 1, 0), Position = UDim2.new(0, 16, 0, 0), Text = text, Font = F_BODY,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(KeyLabel, "Text", text)
		local kDesc = addDescription(Face, KeyLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(Outer, KeyLabel, kDesc, 0)

		local waitingForKey = false
		local KeyButton = button(Face, {
			Size = UDim2.new(0, 100, 0, 30), Position = UDim2.new(1, -110, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
			Text = currentKey.Name, Font = F_T, TextSize = 12,
		}, function() return waitingForKey and T.hot or T.acc end, "onAcc")
		stroke(KeyButton, "onAcc", 2)

		local function setKey(newKey)
			if typeof(newKey) ~= "EnumItem" then return end
			currentKey = newKey
			waitingForKey = false
			KeyButton.Text = newKey.Name
			smoothTween(KeyButton, {BackgroundColor3 = T.acc, TextColor3 = T.onAcc}, 0.15)
			if flag then
				BulbGui._savedFlags[flag] = newKey.Name
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		KeyButton.MouseEnter:Connect(function()
			if not waitingForKey then smoothTween(KeyButton, {BackgroundColor3 = T.onAcc, TextColor3 = T.acc}, 0.12) end
		end)
		KeyButton.MouseLeave:Connect(function()
			if not waitingForKey then smoothTween(KeyButton, {BackgroundColor3 = T.acc, TextColor3 = T.onAcc}, 0.12) end
		end)
		KeyButton.MouseButton1Click:Connect(function()
			if waitingForKey then return end
			waitingForKey = true
			KeyButton.Text = "PRESS KEY"
			smoothTween(KeyButton, {BackgroundColor3 = T.hot, TextColor3 = T.onAcc}, 0.12)
			local conn
			conn = UIS.InputBegan:Connect(function(input, gameProcessed)
				if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
					conn:Disconnect()
					setKey(input.KeyCode)
				end
			end)
		end)

		if holdToInteract then
			BulbGui:_conn(UIS.InputBegan, function(input, gpe)
				if Outer:IsDescendantOf(game) and not gpe and not waitingForKey and input.KeyCode == currentKey then
					safe(callback, true)
				end
			end)
			BulbGui:_conn(UIS.InputEnded, function(input)
				if Outer:IsDescendantOf(game) and not waitingForKey and input.KeyCode == currentKey then
					safe(callback, false)
				end
			end)
		else
			BulbGui:_conn(UIS.InputBegan, function(input, gpe)
				if Outer:IsDescendantOf(game) and not gpe and not waitingForKey and input.KeyCode == currentKey then
					safe(callback)
				end
			end)
		end

		reg(parent, Outer, text)
		return finish({
			Frame = Outer,
			Button = KeyButton,
			Label = KeyLabel,
			Key = function() return currentKey end,
			Set = function(_, k) setKey(k) end
		}, Outer)
	end

	installShared(BulbGui, {removeTab = removeTab})
	finalizeAPI(BulbGui, Impl)

	BulbGui._activate = function()
		resetT(T0)
		setPaletteHook = setPalette
	end
	return BulbGui
end

Styles.luaCxre = function()
	local STYLE_NAME = "luaCxre"
	local BulbGui = {}
	BulbGui.__bulb = true
	BulbGui.__style = STYLE_NAME

	local THEMES = {
		{Name = "Royal Violet", bg950 = "#06040E", bg900 = "#0C0918", bg850 = "#140F26", bg800 = "#1B1433", border = "#2C234A", acc = "#7C3AED", acc2 = "#C4B5FD", text = "#EDE9FE", white = "#F5F3FF", dim = "#8B80AC", dim2 = "#6B6290"},
		{Name = "Obsidian Cyber", bg950 = "#050810", bg900 = "#0A0F1C", bg850 = "#0F1629", bg800 = "#141D35", border = "#1E293B", acc = "#06B6D4", acc2 = "#6366F1"},
		{Name = "Emerald Matrix", bg950 = "#040A08", bg900 = "#08120F", bg850 = "#0D1B17", bg800 = "#12251F", border = "#1B362D", acc = "#10B981", acc2 = "#14B8A6"},
		{Name = "Midnight Crimson", bg950 = "#0B0507", bg900 = "#14090D", bg850 = "#1D0E14", bg800 = "#27131B", border = "#3B1D29", acc = "#F43F5E", acc2 = "#F59E0B"},
		{Name = "Sunset Amber", bg950 = "#0A0705", bg900 = "#130D08", bg850 = "#1C130C", bg800 = "#261A11", border = "#3A2818", acc = "#F59E0B", acc2 = "#EF4444"},
		{Name = "Ocean Deep", bg950 = "#040A12", bg900 = "#08111D", bg850 = "#0C1828", bg800 = "#112035", border = "#1B3250", acc = "#3B82F6", acc2 = "#06B6D4"},
		{Name = "Rose Quartz", bg950 = "#0C0609", bg900 = "#160B11", bg850 = "#20101A", bg800 = "#2B1523", border = "#43213A", acc = "#EC4899", acc2 = "#A855F7"},
		{Name = "Arctic Frost", bg950 = "#060B10", bg900 = "#0B131B", bg850 = "#101C27", bg800 = "#162636", border = "#223A50", acc = "#7DD3FC", acc2 = "#A5B4FC"},
		{Name = "Toxic Lime", bg950 = "#060A04", bg900 = "#0C1308", bg850 = "#131D0D", bg800 = "#1A2812", border = "#2A3F1C", acc = "#84CC16", acc2 = "#FACC15"},
		{Name = "Neon Magenta", bg950 = "#0A040C", bg900 = "#130718", bg850 = "#1C0B24", bg800 = "#260F31", border = "#3D1A4E", acc = "#D946EF", acc2 = "#22D3EE"},
		{Name = "Graphite Mono", bg950 = "#060606", bg900 = "#0E0E0F", bg850 = "#151516", bg800 = "#1D1D1F", border = "#2C2C2F", acc = "#E4E4E7", acc2 = "#A1A1AA"},
		{Name = "Golden Noir", bg950 = "#090705", bg900 = "#120E08", bg850 = "#1B150C", bg800 = "#251D11", border = "#3A2E19", acc = "#EAB308", acc2 = "#F97316"},
		{Name = "Crimson Blood", bg950 = "#0A0404", bg900 = "#140808", bg850 = "#1E0C0C", bg800 = "#281111", border = "#401B1B", acc = "#DC2626", acc2 = "#F97316"},
		{Name = "Mint Breeze", bg950 = "#050A0A", bg900 = "#0A1313", bg850 = "#0F1C1C", bg800 = "#152626", border = "#213B3B", acc = "#5EEAD4", acc2 = "#86EFAC"},
		{Name = "Indigo Night", bg950 = "#05060F", bg900 = "#0A0C1C", bg850 = "#0F1229", bg800 = "#151937", border = "#232A56", acc = "#6366F1", acc2 = "#8B5CF6"},
		{Name = "Cherry Blossom", bg950 = "#0B0709", bg900 = "#150E12", bg850 = "#1F151B", bg800 = "#291C24", border = "#40293A", acc = "#F9A8D4", acc2 = "#FDA4AF"},
		{Name = "Copper Rust", bg950 = "#0A0605", bg900 = "#140D0A", bg850 = "#1D1410", bg800 = "#281C16", border = "#3F2C22", acc = "#FB923C", acc2 = "#D97706"},
		{Name = "Cyber Yellow", bg950 = "#0A0A04", bg900 = "#131308", bg850 = "#1C1C0D", bg800 = "#262612", border = "#3D3D1B", acc = "#FDE047", acc2 = "#22D3EE"},
		{Name = "Aurora Teal", bg950 = "#040B0D", bg900 = "#08141A", bg850 = "#0D1E26", bg800 = "#122831", border = "#1D3F4D", acc = "#2DD4BF", acc2 = "#818CF8"},
		{Name = "Slate Steel", bg950 = "#070A0E", bg900 = "#0D121A", bg850 = "#131A25", bg800 = "#1A2332", border = "#2A374B", acc = "#94A3B8", acc2 = "#38BDF8"},
	}

	local T0 = {
		text = Color3.fromHex("E2E8F0"),
		white = Color3.fromHex("F8FAFC"),
		dim = Color3.fromHex("94A3B8"),
		dim2 = Color3.fromHex("64748B"),
		ok = Color3.fromHex("34D399"),
		warn = Color3.fromHex("FBBF24"),
		red = Color3.fromHex("F43F5E"),
		redDark = Color3.fromHex("BE123C"),
	}
	resetT(T0)

	local function setPalette(def)
		for _, k in ipairs({"bg950", "bg900", "bg850", "bg800", "border", "acc", "acc2"}) do
			T[k] = Color3.fromHex(def[k])
		end
		T.soft = T.bg900:Lerp(T.acc, 0.14)
		T.accBorder = T.bg900:Lerp(T.acc, 0.4)
		T.accDark = T.acc:Lerp(Color3.new(0, 0, 0), 0.25)
		T.hover = T.bg850:Lerp(T.acc, 0.08)
		T.accLight = T.acc:Lerp(Color3.new(1, 1, 1), 0.55)
		for _, k in ipairs({"text", "white", "dim", "dim2"}) do
			T[k] = def[k] and Color3.fromHex(def[k]) or T0[k]
		end
	end

	local function findTheme(name)
		for _, def in ipairs(THEMES) do
			if def.Name == name then return def end
		end
		return THEMES[1]
	end

	setPalette(THEMES[1])

	local P = 12

	local SB_W, SB_RAIL = 156, 48
	local TITLE_W = 150
	local BRAND_H = 62
	local LOGO_ID = "88095748600381"

	local TOP_H = 50

	local NAV_Y = BRAND_H + 6

	local SET_H = 58

	local F_B, F_M, F_R, F_C = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham, Enum.Font.Code

	local function makeRow(parent, height)
		local F = Instance.new("Frame")
		F.Size = UDim2.new(1, 0, 0, height)
		F.BorderSizePixel = 0
		bind(F, "BackgroundColor3", "bg850")
		F.Parent = parent
		corner(F, 10)
		stroke(F, "border", 1, 0.5)

		local Strip = Instance.new("Frame")
		Strip.Name = "Strip"
		Strip.Size = UDim2.new(0, 3, 1, -14)
		Strip.Position = UDim2.new(0, 0, 0.5, 0)
		Strip.AnchorPoint = Vector2.new(0, 0.5)
		Strip.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Strip.BackgroundTransparency = 0.3
		Strip.BorderSizePixel = 0
		Strip.Parent = F
		corner(Strip, 2)
		local SG = Instance.new("UIGradient")
		SG.Rotation = 90
		bind(SG, "Color", function() return ColorSequence.new(T.accLight, T.accDark) end)
		SG.Parent = Strip

		F.MouseEnter:Connect(function()
			smoothTween(F, {BackgroundColor3 = T.bg850:Lerp(T.acc, 0.09)}, 0.15)
			smoothTween(Strip, {BackgroundTransparency = 0}, 0.15)
		end)
		F.MouseLeave:Connect(function()
			smoothTween(F, {BackgroundColor3 = T.bg850}, 0.15)
			smoothTween(Strip, {BackgroundTransparency = 0.3}, 0.15)
		end)
		return F, Strip
	end

	local flowOf = setmetatable({}, {__mode = "k"})

	local function getFlow(parent)
		local f = flowOf[parent]
		if f and f.Frame.Parent == parent then return f end
		f = {items = {}, rows = {}, lastW = -1}
		local Frame = Instance.new("Frame")
		Frame.Name = "Flow"
		Frame.Size = UDim2.new(1, 0, 0, 0)
		Frame.AutomaticSize = Enum.AutomaticSize.Y
		Frame.BackgroundTransparency = 1
		Frame:SetAttribute("BulbCard", parent:GetAttribute("BulbCard"))
		Frame.Parent = parent
		local FL = Instance.new("UIListLayout")
		FL.Padding = UDim.new(0, 6)
		FL.SortOrder = Enum.SortOrder.LayoutOrder
		FL.Parent = Frame
		f.Frame = Frame

		function f.Relayout()
			local W = Frame.AbsoluteSize.X
			if W <= 0 then return end
			f.lastW = W
			local live = {}
			for _, it in ipairs(f.items) do
				if it.frame.Parent then table.insert(live, it) end
			end
			f.items = live
			local idx, rowIdx = 1, 0
			while idx <= #live do
				local n = 1
				for _, c in ipairs({3, 2}) do
					if idx + c - 1 <= #live then
						local cw = (W - (c - 1) * 6) / c
						local ok = true
						for k = idx, idx + c - 1 do
							if live[k].textW * 1.12 + 34 > cw then ok = false; break end
						end
						if ok then n = c; break end
					end
				end
				rowIdx += 1
				local row = f.rows[rowIdx]
				if not row then
					row = Instance.new("Frame")
					row.Size = UDim2.new(1, 0, 0, 0)
					row.AutomaticSize = Enum.AutomaticSize.Y
					row.BackgroundTransparency = 1
					local RL2 = Instance.new("UIListLayout")
					RL2.FillDirection = Enum.FillDirection.Horizontal
					RL2.Padding = UDim.new(0, 6)
					RL2.SortOrder = Enum.SortOrder.LayoutOrder
					RL2.Parent = row
					f.rows[rowIdx] = row
				end
				row.LayoutOrder = rowIdx
				row.Parent = Frame
				for k = 0, n - 1 do
					local it = live[idx + k]
					it.frame.LayoutOrder = k
					it.frame.Parent = row
					it.set(n)
				end
				idx += n
			end
			for i = #f.rows, rowIdx + 1, -1 do
				f.rows[i]:Destroy()
				table.remove(f.rows, i)
			end
		end
		function f.Add(frame, textW, set)
			table.insert(f.items, {frame = frame, textW = textW, set = set})
			f.lastW = -1
			task.defer(f.Relayout)
		end
		Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if Frame.AbsoluteSize.X ~= f.lastW then f.Relayout() end
		end)
		flowOf[parent] = f
		return f
	end

	local function addDescription(frame, lbl, description)
		if not description or description == "" then return end
		frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, frame.Size.Y.Offset + 14)
		lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, 18)
		lbl.Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset, 0, 6)
		local Desc = label(frame, {
			Name = "Description",
			Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset - 2, 0, 13),
			Position = UDim2.new(lbl.Position.X.Scale, lbl.Position.X.Offset + 2, 0, 25),
			Text = description,
			Font = F_R,
			TextSize = 10,
			TextXAlignment = LEFT,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, "dim")
		trk(Desc, "Text", description)
		return Desc
	end

	local function fitRow(frame, lbl, desc, baseH, extra)
		extra = extra or 0
		lbl.TextWrapped = true
		if desc then desc.TextWrapped = true end
		local lastW, busy = -1, false
		local function upd()
			if busy then return end
			local stacked = frame:GetAttribute("Stacked") == true
			lbl.TextWrapped = not stacked
			if stacked then return end
			local w = lbl.AbsoluteSize.X
			if w <= 0 then return end
			busy = true
			local lh = wrapH(lbl.Text, lbl.TextSize, lbl.Font, w)
			local h
			if desc then
				local dw = math.max(desc.AbsoluteSize.X, w - 2)
				local dh = wrapH(desc.Text, desc.TextSize, desc.Font, dw)
				lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, lh)
				desc.Position = UDim2.new(desc.Position.X.Scale, desc.Position.X.Offset, 0, 6 + lh + 2)
				desc.Size = UDim2.new(desc.Size.X.Scale, desc.Size.X.Offset, 0, dh)
				h = math.max(baseH, 6 + lh + 2 + dh + (extra > 0 and extra or 8))
			elseif extra > 0 then
				lbl.Size = UDim2.new(lbl.Size.X.Scale, lbl.Size.X.Offset, 0, math.max(20, lh))
				h = math.max(baseH, 6 + lh + extra)
			else
				h = math.max(baseH, lh + 16)
			end
			if frame.Size.Y.Offset ~= h then
				frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, h)
			end
			busy = false
		end
		lbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			local w = lbl.AbsoluteSize.X
			if w ~= lastW then
				lastW = w
				upd()
			end
		end)
		lbl:GetPropertyChangedSignal("Text"):Connect(upd)
		frame:GetAttributeChangedSignal("Stacked"):Connect(function() task.defer(upd) end)
		task.defer(upd)
	end

	local cardByBody = setmetatable({}, {__mode = "k"})

	local pageByLoose = setmetatable({}, {__mode = "k"})

	local function reg(parent, frame, name)
		local card = cardByBody[parent]
		if card then
			card.AddItem(tostring(name))
			return
		end
		local page = pageByLoose[parent]
		if page then page.AddLoose(frame, tostring(name)) end
	end

	local function styleScroll(sf)
		sf.BackgroundTransparency = 1
		sf.BorderSizePixel = 0
		sf.ScrollBarThickness = 4
		sf.ScrollBarImageTransparency = 0.3
		bind(sf, "ScrollBarImageColor3", "acc")
		sf.CanvasSize = UDim2.new(0, 0, 0, 0)
		sf.AutomaticCanvasSize = Enum.AutomaticSize.Y

		local layout = Instance.new("UIListLayout")
		layout.Padding = UDim.new(0, 8)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = sf

		local pad = Instance.new("UIPadding")
		pad.PaddingLeft = UDim.new(0, 6)
		pad.PaddingRight = UDim.new(0, 10)
		pad.PaddingTop = UDim.new(0, 8)
		pad.PaddingBottom = UDim.new(0, 30)
		pad.Parent = sf
		return layout
	end

	local function buildPage(parent, title, desc)
		local page = {Cards = {}, LooseEntries = {}, Compact = true}

		local Scroll = Instance.new("ScrollingFrame")
		Scroll.Name = "Page_" .. title
		Scroll.Size = UDim2.new(1, 0, 1, 0)
		Scroll.Visible = false
		Scroll.Parent = parent
		styleScroll(Scroll)

		local Head = Instance.new("Frame")
		Head.Name = "PageHead"
		Head.Size = UDim2.new(1, 0, 0, 16)
		Head.BackgroundTransparency = 1
		Head.LayoutOrder = 1
		Head.Parent = Scroll

		local PageTitleLbl = label(Head, {
			Size = UDim2.new(1, 0, 0, 20), Text = title, Font = F_B, TextSize = 17,
			TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "white")
		trk(PageTitleLbl, "Text", title)
		PageTitleLbl.Visible = false
		local Sub = label(Head, {
			Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, 0), Text = desc or "",
			Font = F_R, TextSize = 11, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "dim")
		if desc and desc ~= "" then trk(Sub, "Text", desc) end

		local Loose = Instance.new("Frame")
		Loose.Name = "Loose"
		Loose.Size = UDim2.new(1, 0, 0, 0)
		Loose.AutomaticSize = Enum.AutomaticSize.Y
		Loose.BackgroundTransparency = 1
		Loose.LayoutOrder = 2
		Loose.Parent = Scroll
		local LL = Instance.new("UIListLayout")
		LL.Padding = UDim.new(0, 6)
		LL.SortOrder = Enum.SortOrder.LayoutOrder
		LL.Parent = Loose

		local Grid = Instance.new("Frame")
		Grid.Name = "Grid"
		Grid.Size = UDim2.new(1, 0, 0, 0)
		Grid.AutomaticSize = Enum.AutomaticSize.Y
		Grid.BackgroundTransparency = 1
		Grid.LayoutOrder = 3
		Grid.Parent = Scroll
		local GL = Instance.new("UIListLayout")
		GL.FillDirection = Enum.FillDirection.Horizontal
		GL.Padding = UDim.new(0, 8)
		GL.SortOrder = Enum.SortOrder.LayoutOrder
		GL.Parent = Grid

		local function makeCol(order)
			local C = Instance.new("Frame")
			C.Size = UDim2.new(0.5, -4, 0, 0)
			C.AutomaticSize = Enum.AutomaticSize.Y
			C.BackgroundTransparency = 1
			C.LayoutOrder = order
			C.Parent = Grid
			local L = Instance.new("UIListLayout")
			L.Padding = UDim.new(0, 8)
			L.SortOrder = Enum.SortOrder.LayoutOrder
			L.Parent = C
			return C
		end
		local ColL, ColR = makeCol(1), makeCol(2)

		pageByLoose[Loose] = page
		page.Scroll, page.Loose, page.LooseLayout, page.Sub = Scroll, Loose, LL, Sub
		page.Desc = desc

		function page.GetCount()
			return #page.Cards > 0 and #page.Cards or #page.LooseEntries
		end
		function page.UpdateCount()
			if page.OnCount then page.OnCount(page.GetCount()) end
			if not page.Desc or page.Desc == "" then
				local names = {}
				for _, c in ipairs(page.Cards) do table.insert(names, c.Name) end
				Sub.Text = table.concat(names, "  •  ")
			end
		end

		function page.Relayout()
			local visibleCount = 0
			for _, card in ipairs(page.Cards) do
				if card.Frame.Parent and card.Frame.Visible then visibleCount += 1 end
			end
			local single = page.Compact or visibleCount <= 1
			local cols = {ColL, ColR}
			local weights = {0, 0}
			for i, card in ipairs(page.Cards) do
				if card.Frame.Parent then
					local idx = 1
					if not single and card.Frame.Visible and weights[1] > weights[2] then idx = 2 end
					if card.Frame.Visible then weights[idx] += card.Weight() end
					card.Frame.Parent = cols[idx]
					card.Frame.LayoutOrder = i
				end
			end
			ColR.Visible = not single
			ColL.Size = single and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -4, 0, 0)
			ColR.Size = UDim2.new(0.5, -4, 0, 0)
		end
		local pending = false
		function page.Request()
			if pending then return end
			pending = true
			task.defer(function()
				pending = false
				pcall(page.Relayout)
			end)
		end
		function page.SetCompact(state)
			if page.Compact == state then return end
			page.Compact = state
			page.Relayout()
		end

		function page.AddLoose(frame, name)
			table.insert(page.LooseEntries, {frame = frame, key = string.lower(name)})
			page.UpdateCount()
		end
		function page.AddCard(card)
			table.insert(page.Cards, card)
			card.Frame.Parent = ColL
			page.UpdateCount()
			page.Request()
		end

		function page.Filter(q)
			local n = 0
			for _, e in ipairs(page.LooseEntries) do
				if e.frame.Parent then
					local show = q == "" or string.find(e.key, q, 1, true) ~= nil
					e.frame.Visible = show
					if show then n += 1 end
				end
			end
			for _, c in ipairs(page.Cards) do
				local show = q == "" or string.find(c.Key(), q, 1, true) ~= nil
				c.Frame.Visible = show
				if show then n += 1 end
			end
			page.Request()
			return n
		end

		return page
	end

	local function buildCard(page, o)
		local collapsed = o.Collapsed == true
		local items = {}
		local card = {Name = o.Text}
		local hasDesc = o.Description ~= nil and o.Description ~= ""

		local Root = Instance.new("Frame")
		Root.Name = "Section"
		Root.Size = UDim2.new(1, 0, 0, 0)
		Root.AutomaticSize = Enum.AutomaticSize.Y
		Root.BackgroundTransparency = 1
		Root.BorderSizePixel = 0

		local RL = Instance.new("UIListLayout")
		RL.Padding = UDim.new(0, 4)
		RL.SortOrder = Enum.SortOrder.LayoutOrder
		RL.Parent = Root

		local Head = Instance.new("TextButton")
		Head.Name = "Head"
		Head.Size = UDim2.new(1, 0, 0, hasDesc and 38 or 24)
		Head.BackgroundTransparency = 1
		Head.Text = ""
		Head.AutoButtonColor = false
		Head.LayoutOrder = 1
		Head.Parent = Root

		local CardTitle = label(Head, {
			Size = UDim2.new(1, -70, 0, 18), Position = UDim2.new(0, 4, 0, hasDesc and 2 or 3), Text = string.upper(o.Text),
			Font = F_B, TextSize = 12, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "accLight")
		trk(CardTitle, "Text", o.Text, upper)
		if hasDesc then
			local Sub = label(Head, {
				Size = UDim2.new(1, -70, 0, 13), Position = UDim2.new(0, 4, 0, 21), Text = o.Description,
				Font = F_R, TextSize = 11, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
			}, "dim")
			trk(Sub, "Text", o.Description)
		end

		local Badge = label(Head, {
			Size = UDim2.new(0, 24, 0, 16), Position = UDim2.new(1, -26, 0, 4), AnchorPoint = Vector2.new(1, 0),
			Text = "0", Font = F_C, TextSize = 10, BackgroundTransparency = 0, Visible = false,
		}, "dim")
		bind(Badge, "BackgroundColor3", "bg850")
		corner(Badge, 8)

		local Arrow = label(Head, {
			Size = UDim2.new(0, 20, 0, 22), Position = UDim2.new(1, -2, 0, 1), AnchorPoint = Vector2.new(1, 0), Text = ">",
			Font = F_B, TextSize = 13, Rotation = collapsed and 0 or 90,
		}, "acc")

		local Line = Instance.new("Frame")
		Line.Size = UDim2.new(1, 0, 0, 2)
		Line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Line.BackgroundTransparency = 0.4
		Line.BorderSizePixel = 0
		Line.LayoutOrder = 2
		Line.Parent = Root
		corner(Line, 1)
		local LG = Instance.new("UIGradient")
		bind(LG, "Color", function() return ColorSequence.new(T.acc, T.bg950) end)
		LG.Parent = Line

		local Body = Instance.new("Frame")
		Body.Name = "Body"
		Body.Size = UDim2.new(1, 0, 0, 0)
		Body.AutomaticSize = Enum.AutomaticSize.Y
		Body.BackgroundTransparency = 1
		Body.LayoutOrder = 3
		Body.Visible = not collapsed
		Body:SetAttribute("BulbCard", true)
		Body.Parent = Root

		local BL = Instance.new("UIListLayout")
		BL.Padding = UDim.new(0, 8)
		BL.SortOrder = Enum.SortOrder.LayoutOrder
		BL.Parent = Body
		local BP = Instance.new("UIPadding")
		BP.PaddingTop = UDim.new(0, 6)
		BP.PaddingBottom = UDim.new(0, 6)
		BP.Parent = Body

		local function setCollapsed(state)
			collapsed = state and true or false
			Body.Visible = not collapsed
			smoothTween(Arrow, {Rotation = collapsed and 0 or 90}, 0.2)
			page.Request()
		end
		Head.MouseButton1Click:Connect(function() setCollapsed(not collapsed) end)

		function card.Weight() return collapsed and 2 or (#items + 2) end
		function card.Key()
			return string.lower(o.Text .. " " .. (o.Description or "") .. " " .. table.concat(items, " "))
		end
		function card.AddItem(n)
			table.insert(items, n)
			Badge.Text = tostring(#items)
			Badge.Visible = true
			page.Request()
		end
		function card.IsCollapsed() return collapsed end

		card.Frame = Root
		card.Body = Body
		card.SetCollapsed = setCollapsed
		cardByBody[Body] = card
		page.AddCard(card)

		return Root, card
	end

	function BulbGui:_initConfigSystem(config)
		self._savedFlags = {}
		self._configSaving = toBool(config.ConfigSaving, true)
		local folderName = tostring(config.FolderName or "LuaCxreConfigs")
		local fileName = tostring(config.FileName or "default.json")
		if self._configSaving and isfolder and makefolder then
			pcall(function()
				if not isfolder(folderName) then makefolder(folderName) end
			end)
		end
		local filePath = folderName .. "/" .. fileName

		function self:_saveConfig()
			if not BulbGui._configSaving or not writefile then return end
			local success, result = pcall(function()
				return writefile(filePath, HttpService:JSONEncode(BulbGui._savedFlags))
			end)
			if not success then
				warn("[HubGui] Failed to save config:", result)
			end
		end

		function self:_loadConfig()
			if not BulbGui._configSaving then return end
			if not (isfile and readfile) then return end
			local exists = false
			pcall(function() exists = isfile(filePath) end)
			if not exists then return end
			local success, result = pcall(function()
				return HttpService:JSONDecode(readfile(filePath))
			end)
			if success and type(result) == "table" then
				for key, value in pairs(result) do
					BulbGui._savedFlags[key] = value
				end
			else
				warn("[HubGui] Failed to load config:", result)
			end
		end

		self:_loadConfig()
	end

	function BulbGui:_calculateSize(config)
		local viewport = workspace.CurrentCamera.ViewportSize
		local desktop = viewport.Y > 1000 and viewport.X > 1000
		local winW, winH
		if typeof(config.Size) == "UDim2" then
			winW, winH = config.Size.X.Offset, config.Size.Y.Offset
		elseif desktop then
			winW, winH = 620, 420
		else
			winW, winH = math.min(viewport.X - 100, 620), math.min(viewport.Y - 60, 420)
		end
		local maxW, maxH = winW + P * 2, winH + P * 2
		local scale = toNum(config.InitialScale, 1)
		local initW, initH = math.floor(maxW * scale), math.floor(maxH * scale)
		self._maxSize = Vector2.new(math.floor(maxW * 1.4), math.floor(maxH * 1.4))
		self._initSize = Vector2.new(initW, initH)
		self._minSize = Vector2.new(math.min(380 + P * 2, initW), math.min(280 + P * 2, initH))
		return self._initSize
	end

	function BulbGui:_setBodyVisible(vis)
		local ui = self._ui
		if not ui then return end
		ui.NavList.Visible = vis
		ui.SettingsHolder.Visible = vis
		ui.SetLine.Visible = vis
		if ui.FootClose then ui.FootClose.Visible = vis and not self._rail end
		self.Pages.Visible = vis
	end

	function BulbGui:_updateLauncher()
		local ui = self._ui
		if not ui or not ui.Dot then return end
		smoothTween(ui.Dot, {BackgroundColor3 = self._open and T.ok or T.dim2}, 0.2)
		ui.Pill.Visible = (not self._open) and (self._showStats ~= false)
	end

	function BulbGui:_hideWindow()
		local S = self.Shadow
		if not S or not S.Visible or self._animating then return end
		self._animating = true
		self._open = false
		self:_saveWindowState()
		self:_updateLauncher()
		local c = self:_launcherCenter()
		TweenService:Create(S, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 0, 0, 0),
			Position = UDim2.new(0, c.X, 0, c.Y),
			ImageTransparency = 1,
		}):Play()
		task.delay(0.37, function()
			S.Visible = false
			S.ImageTransparency = 0.45
			self._animating = false
		end)
	end

	function BulbGui:_showWindow()
		local S = self.Shadow
		if not S or S.Visible or self._animating then return end
		self._animating = true
		self._open = true
		self:_updateLauncher()
		if self._minimized then
			self._minimized = false
			self.ResizeHandle.Visible = self._resizable ~= false
			self:_setBodyVisible(true)
		end
		local targetW, targetH = self:_savedSizeOrDefault()
		local viewport = workspace.CurrentCamera.ViewportSize
		local cx = math.floor((viewport.X - targetW) / 2)
		local cy = math.floor((viewport.Y - targetH) / 2)
		local c = self:_launcherCenter()
		S.Visible = true
		S.ImageTransparency = 1
		S.Size = UDim2.new(0, 0, 0, 0)
		S.Position = UDim2.new(0, c.X, 0, c.Y)
		TweenService:Create(S, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, targetW, 0, targetH),
			Position = UDim2.new(0, cx, 0, cy),
			ImageTransparency = 0.45,
		}):Play()
		task.delay(0.42, function()
			self._animating = false
			self:_applyLayout()
		end)
	end

	function BulbGui:_setMinimized(state)
		local S = self.Shadow
		if not S or self._animating or self._minimized == state then return end
		self._minimized = state
		local w = S.AbsoluteSize.X
		if state then
			self._restoreH = S.AbsoluteSize.Y
			self.ResizeHandle.Visible = false
			self:_setBodyVisible(false)
			smoothTween(S, {Size = UDim2.new(0, w, 0, TOP_H + P * 2)}, 0.3)
		else
			smoothTween(S, {Size = UDim2.new(0, w, 0, self._restoreH or self._initSize.Y)}, 0.3)
			task.delay(0.3, function()
				if self._minimized then return end
				self.ResizeHandle.Visible = self._resizable ~= false
				self:_setBodyVisible(true)
			end)
		end
	end

	function BulbGui:_applyLayout()
		if self._animating or not self.Main then return end
		local w = self.Main.AbsoluteSize.X
		if w <= 0 then return end
		local rail = w < 360
		self._rail = rail
		local sbW = rail and SB_RAIL or SB_W
		local ww = w - sbW

		self.Sidebar.Size = UDim2.new(0, sbW, 1, 0)
		self.Workspace.Position = UDim2.new(0, sbW, 0, 0)
		self.Workspace.Size = UDim2.new(1, -sbW, 1, 0)

		local u = self._ui
		u.BrandText.Visible = not rail
		u.BrandIcon.Position = rail and UDim2.new(0.5, 0, 0.5, 0) or UDim2.new(0, 10, 0.5, 0)
		u.BrandIcon.AnchorPoint = rail and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5)
		u.SettingsHolder.Size = rail and UDim2.new(1, -12, 0, 34) or UDim2.new(1, -62, 0, 34)
		u.SettingsHolder.Position = rail and UDim2.new(0, 6, 1, -(SET_H - 12)) or UDim2.new(0, 10, 1, -(SET_H - 12))
		u.FootClose.Visible = (not rail) and (not self._minimized)
		u.TopClose.Visible = rail
		self.NavList.Size = UDim2.new(1, -12, 1, -(NAV_Y + SET_H))

		for _, e in ipairs(self._entries) do e.SetRail(rail) end

		local showPill = ww >= 560
		local ctrlW = showPill and 190 or 68
		u.Perf.Visible = showPill
		u.Controls.Size = UDim2.new(0, ctrlW, 1, 0)
		u.SearchBar.Size = UDim2.new(1, -(ctrlW + TITLE_W + 18), 0, 32)
		u.SearchBar.Visible = self._searchEnabled and ww >= 400
		local hint = (ww >= 540) and not UIS.TouchEnabled
		u.Hint.Visible = hint
		u.SearchBox.Size = UDim2.new(1, hint and -84 or -38, 1, 0)

		local compact = true
		for _, e in ipairs(self._entries) do e.Page.SetCompact(compact) end
	end

	function BulbGui:_createShadow(ScreenGui, size)
		local Shadow = Instance.new("ImageLabel")
		Shadow.Name = "Shadow"
		Shadow.BackgroundTransparency = 1
		Shadow.Image = "rbxassetid://5554236805"
		Shadow.ImageColor3 = Color3.fromRGB(40, 10, 90)
		Shadow.ImageTransparency = 0.45
		Shadow.ScaleType = Enum.ScaleType.Slice
		Shadow.SliceCenter = Rect.new(23, 23, 277, 277)
		Shadow.Parent = ScreenGui
		local viewport = workspace.CurrentCamera.ViewportSize
		Shadow.Size = UDim2.new(0, size.X, 0, size.Y)
		Shadow.Position = UDim2.new(0, math.floor((viewport.X - size.X) / 2), 0, math.floor((viewport.Y - size.Y) / 2))
		return Shadow
	end

	function BulbGui:_createMainFrame(Shadow)
		local Main = Instance.new("Frame")
		Main.Name = "Main"
		Main.Size = UDim2.new(1, -P * 2, 1, -P * 2)
		Main.Position = UDim2.new(0.5, 0, 0.5, 0)
		Main.AnchorPoint = Vector2.new(0.5, 0.5)
		Main.BorderSizePixel = 0
		Main.Active = true
		Main.ClipsDescendants = true
		bind(Main, "BackgroundColor3", "bg950")
		Main.Parent = Shadow
		corner(Main, 14)
		stroke(Main, "accDark", 1, 0.2)
		return Main
	end

	function BulbGui:_createToggleButton(ScreenGui)
		local Btn = Instance.new("TextButton")
		Btn.Name = "ToggleBtn"
		Btn.Size = UDim2.new(0, 48, 0, 48)
		Btn.Position = UDim2.new(0, 16, 0, 64)
		Btn.Text = ""
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		Btn.ZIndex = 50
		bind(Btn, "BackgroundColor3", "acc")
		Btn.Parent = ScreenGui
		corner(Btn, 24)
		stroke(Btn, "accLight", 1.5, 0.35)

		local Grad = Instance.new("UIGradient")
		Grad.Rotation = 45
		bind(Grad, "Color", function() return ColorSequence.new(T.acc, T.accDark) end)
		Grad.Parent = Btn

		local Scale = Instance.new("UIScale")
		Scale.Parent = Btn

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 28, 0, 28)
		Icon.Position = UDim2.new(0.5, 0, 0.5, 0)
		Icon.AnchorPoint = Vector2.new(0.5, 0.5)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://" .. LOGO_ID
		Icon.ScaleType = Enum.ScaleType.Fit
		Icon.ZIndex = 51
		Icon.Parent = Btn

		local Dot = Instance.new("Frame")
		Dot.Size = UDim2.new(0, 11, 0, 11)
		Dot.Position = UDim2.new(1, -1, 0, 1)
		Dot.AnchorPoint = Vector2.new(1, 0)
		Dot.BorderSizePixel = 0
		Dot.BackgroundColor3 = T.ok
		Dot.ZIndex = 52
		Dot.Parent = Btn
		corner(Dot, 6)
		stroke(Dot, "bg900", 2)

		local Pill = Instance.new("Frame")
		Pill.Size = UDim2.new(0, 96, 0, 18)
		Pill.Position = UDim2.new(0.5, 0, 1, 8)
		Pill.AnchorPoint = Vector2.new(0.5, 0)
		Pill.BorderSizePixel = 0
		Pill.Visible = false
		Pill.ZIndex = 51
		bind(Pill, "BackgroundColor3", "bg900")
		Pill.Parent = Btn
		corner(Pill, 9)
		stroke(Pill, "border", 1)
		local PillText = label(Pill, {
			Size = UDim2.new(1, 0, 1, 0), Text = "", Font = F_C, TextSize = 9, RichText = true, ZIndex = 52,
		}, "text")

		local ui = self._ui
		ui.Dot, ui.Pill, ui.PillText = Dot, Pill, PillText

		local hovering = false
		Btn.MouseButton1Click:Connect(function()
			if self._toggleMoved then
				self._toggleMoved = false
				return
			end
			self:_toggleWindow()
		end)
		Btn.MouseEnter:Connect(function()
			hovering = true
			smoothTween(Scale, {Scale = 1.1}, 0.15)
			smoothTween(Icon, {Rotation = 15}, 0.2)
			smoothTween(Grad, {Rotation = 225}, 0.4)
		end)
		Btn.MouseLeave:Connect(function()
			hovering = false
			smoothTween(Scale, {Scale = 1}, 0.15)
			smoothTween(Icon, {Rotation = 0}, 0.2)
			smoothTween(Grad, {Rotation = 45}, 0.4)
		end)
		Btn.MouseButton1Down:Connect(function() smoothTween(Scale, {Scale = 0.9}, 0.08) end)
		Btn.MouseButton1Up:Connect(function() smoothTween(Scale, {Scale = hovering and 1.1 or 1}, 0.12) end)

		local dragging = false
		local dragInput, dragStart, startPos
		Btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				self._toggleMoved = false
				dragStart = input.Position
				startPos = Btn.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		Btn.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		self:_conn(UIS.InputChanged, function(input)
			if input == dragInput and dragging then
				local delta = input.Position - dragStart
				if delta.Magnitude > 6 then self._toggleMoved = true end
				if self._toggleMoved then
					local vp = workspace.CurrentCamera.ViewportSize
					local nx = math.clamp(startPos.X.Offset + delta.X, 0, math.max(0, vp.X - 48))
					local ny = math.clamp(startPos.Y.Offset + delta.Y, 0, math.max(0, vp.Y - 48))
					Btn.Position = UDim2.new(0, nx, 0, ny)
				end
			end
		end)
		return Btn
	end

	function BulbGui:_createNotifHolder(ScreenGui, position)
		local pos = string.lower(tostring(position or "topright"))
		local bottom = string.find(pos, "bottom", 1, true) ~= nil
		local left = string.find(pos, "left", 1, true) ~= nil

		local Holder = Instance.new("Frame")
		Holder.Name = "NotifHolder"
		Holder.Size = UDim2.new(0, 260, 1, -24)
		Holder.Position = UDim2.new(left and 0 or 1, left and 12 or -12, bottom and 1 or 0, bottom and -12 or 12)
		Holder.AnchorPoint = Vector2.new(left and 0 or 1, bottom and 1 or 0)
		Holder.BackgroundTransparency = 1
		Holder.BorderSizePixel = 0
		Holder.ZIndex = 200
		Holder.Parent = ScreenGui

		local Layout = Instance.new("UIListLayout")
		Layout.Padding = UDim.new(0, 8)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.HorizontalAlignment = left and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right
		Layout.VerticalAlignment = bottom and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
		Layout.Parent = Holder
		return Holder
	end

	function BulbGui:_createResizeHandle(Shadow)
		local Handle = Instance.new("TextButton")
		Handle.Name = "ResizeHandle"
		Handle.Size = UDim2.new(0, 22, 0, 22)
		Handle.Position = UDim2.new(1, -P - 4, 1, -P - 4)
		Handle.AnchorPoint = Vector2.new(1, 1)
		Handle.BackgroundTransparency = 0.3
		Handle.BorderSizePixel = 0
		Handle.Text = ""
		Handle.AutoButtonColor = false
		Handle.ZIndex = 10
		bind(Handle, "BackgroundColor3", "acc")
		Handle.Parent = Shadow
		corner(Handle, 6)

		local function bar(w, x, y)
			local B = Instance.new("Frame")
			B.Size = UDim2.new(0, w, 0, 2)
			B.Position = UDim2.new(0, x, 0, y)
			B.BorderSizePixel = 0
			B.Rotation = -45
			B.ZIndex = 11
			bind(B, "BackgroundColor3", "bg950")
			B.Parent = Handle
		end
		bar(12, 5, 10)
		bar(7, 10, 14)

		Handle.MouseEnter:Connect(function()
			smoothTween(Handle, {BackgroundTransparency = 0}, 0.15)
			UIS.MouseIcon = "rbxasset://SystemCursors/SizeNWSE"
		end)
		Handle.MouseLeave:Connect(function()
			smoothTween(Handle, {BackgroundTransparency = 0.3}, 0.15)
			UIS.MouseIcon = ""
		end)

		local resizing = false
		local startPos, startSize
		Handle.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				resizing = true
				startPos = input.Position
				startSize = Shadow.AbsoluteSize
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						resizing = false
						UIS.MouseIcon = ""
						if self._saveConfig then pcall(function() self:_saveConfig() end) end
					end
				end)
			end
		end)
		self:_conn(UIS.InputChanged, function(input)
			if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local delta = input.Position - startPos
				local minW, minH, maxW, maxH = self:_limits()
				local newWidth = math.clamp(startSize.X + delta.X, minW, maxW)
				local newHeight = math.clamp(startSize.Y + delta.Y, minH, maxH)
				Shadow.Size = UDim2.new(0, newWidth, 0, newHeight)
				if self._savedFlags then
					self._savedFlags["_WindowWidth"] = newWidth
					self._savedFlags["_WindowHeight"] = newHeight
				end
			end
		end)
		return Handle
	end

	function BulbGui:_registerNav(name, icon, page, order, holder, autoClick)
		local active = false
		local footer = holder ~= nil
		local Btn = Instance.new("TextButton")
		Btn.Name = "Nav_" .. name
		Btn.Size = UDim2.new(1, 0, 0, footer and 34 or 36)
		Btn.Text = ""
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		Btn.LayoutOrder = order
		bind(Btn, "BackgroundColor3", function()
			if active then return footer and T.acc or T.accDark:Lerp(T.acc, 0.25) end
			return footer and T.bg950 or T.bg900
		end)
		Btn.BackgroundTransparency = footer and 0 or 1
		Btn.Parent = holder or self.NavList
		corner(Btn, 8)

		local Indicator = Instance.new("Frame")
		Indicator.Size = UDim2.new(0, 3, 1, -14)
		Indicator.Position = UDim2.new(0, 0, 0.5, 0)
		Indicator.AnchorPoint = Vector2.new(0, 0.5)
		Indicator.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Indicator.BackgroundTransparency = 1
		Indicator.BorderSizePixel = 0
		Indicator.Visible = not footer
		Indicator.Parent = Btn
		corner(Indicator, 2)
		local IG = Instance.new("UIGradient")
		IG.Rotation = 90
		bind(IG, "Color", function() return ColorSequence.new(T.accLight, T.acc) end)
		IG.Parent = Indicator

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 18, 0, 18)
		Icon.Position = UDim2.new(0, 12, 0.5, 0)
		Icon.AnchorPoint = Vector2.new(0, 0.5)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://" .. tostring(icon or 4483362458)
		bind(Icon, "ImageColor3", function() return active and T.accLight or T.dim end)
		Icon.Parent = Btn

		local Label = label(Btn, {
			Size = UDim2.new(1, -62, 1, 0), Position = UDim2.new(0, 38, 0, 0), Text = name,
			Font = F_M, TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, function() return active and T.text or T.dim end)
		trk(Label, "Text", name)

		local Badge = label(Btn, {
			Size = UDim2.new(0, 20, 0, 14), Position = UDim2.new(1, -6, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
			Text = "", Font = F_C, TextSize = 9, BackgroundTransparency = 0, Visible = false,
		}, "dim")
		bind(Badge, "BackgroundColor3", "bg950")
		corner(Badge, 7)

		local entry = {Name = name, Page = page, Btn = Btn, Label = Label, Icon = Icon, Badge = Badge, Frame = page.Scroll}

		function entry.SetActive(on)
			active = on
			local bg
			if on then bg = footer and T.acc or T.accDark:Lerp(T.acc, 0.25) else bg = footer and T.bg950 or T.bg900 end
			smoothTween(Btn, {BackgroundTransparency = (on or footer) and 0 or 1, BackgroundColor3 = bg}, 0.18)
			smoothTween(Icon, {ImageColor3 = on and T.accLight or T.dim}, 0.18)
			smoothTween(Label, {TextColor3 = on and T.text or T.dim}, 0.18)
			smoothTween(Indicator, {BackgroundTransparency = on and 0 or 1}, 0.18)
		end
		function entry.SetRail(rail)
			Label.Visible = not rail
			Badge.Visible = (not rail) and page.GetCount() > 0
			Icon.Position = rail and UDim2.new(0.5, 0, 0.5, 0) or UDim2.new(0, 12, 0.5, 0)
			Icon.AnchorPoint = rail and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5)
		end

		page.OnCount = function(n)
			Badge.Text = tostring(n)
			Badge.Visible = n > 0 and not self._rail
		end
		page.UpdateCount()

		Btn.MouseEnter:Connect(function()
			if active then return end
			if footer then
				smoothTween(Btn, {BackgroundColor3 = T.accDark}, 0.12)
				smoothTween(Label, {TextColor3 = T.text}, 0.12)
			else
				smoothTween(Btn, {BackgroundTransparency = 0.6, BackgroundColor3 = T.accDark}, 0.12)
			end
		end)
		Btn.MouseLeave:Connect(function()
			if active then return end
			if footer then
				smoothTween(Btn, {BackgroundColor3 = T.bg950}, 0.12)
				smoothTween(Label, {TextColor3 = T.dim}, 0.12)
			else
				smoothTween(Btn, {BackgroundTransparency = 1, BackgroundColor3 = T.bg900}, 0.12)
			end
		end)

		if autoClick then
			Btn.MouseButton1Click:Connect(function() self:_selectTab(entry) end)
		end

		table.insert(self._entries, entry)
		return entry
	end

	function BulbGui:_selectTab(entry)
		if not entry or not self._entries then return end
		local changed = self._activeTab ~= entry
		self._activeTab = entry
		if self._ui and self._ui.PageTitle then self._ui.PageTitle.Text = entry.Label.Text end
		for _, e in ipairs(self._entries) do
			local on = e == entry
			e.SetActive(on)
			if on then
				e.Page.Scroll.Visible = true
				if changed then
					e.Page.Scroll.Position = UDim2.new(0, 0, 0, 10)
					smoothTween(e.Page.Scroll, {Position = UDim2.new(0, 0, 0, 0)}, 0.25)
				end
				e.Page.Filter(self._query or "")
			else
				e.Page.Scroll.Visible = false
			end
		end
	end

	function BulbGui:_search(q)
		q = string.lower(q or "")
		self._query = q
		local counts = {}
		for _, e in ipairs(self._entries) do
			counts[e] = e.Page.Filter(q)
		end
		if q ~= "" and self._activeTab and counts[self._activeTab] == 0 then
			for _, e in ipairs(self._entries) do
				if counts[e] > 0 then
					self:_selectTab(e)
					break
				end
			end
		end
	end

	function BulbGui:Init(config)
		if type(config) == "string" then
			config = {Name = config}
		elseif type(config) ~= "table" then
			config = {}
		end
		if CoreGui:FindFirstChild("HubGui") then
			CoreGui.HubGui:Destroy()
		end
		if self._conns then
			for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
		end
		self._conns = {}
		table.clear(bindings)
		self:_initConfigSystem(config)

		local savedLang = normalizeLang(config.Language or self._savedFlags["_Language"])
		self._savedFlags["_Language"] = savedLang
		currentLang = savedLang
		self._lang = savedLang
		translatables = {}
		table.clear(transQueue)
		transWorking = false
		transBackoff = 0
		transEmail = config.TranslateEmail and tostring(config.TranslateEmail) or nil
		transSource = "Autodetect"
		if type(config.SourceLanguage) == "string" and config.SourceLanguage ~= "" then
			local sl = normalizeLang(config.SourceLanguage)
			if LANG_CODES[sl] and LANG_CODES[sl] ~= "" then
				transSource = LANG_CODES[sl]
			elseif string.lower(config.SourceLanguage) ~= "autodetect" and #config.SourceLanguage <= 5 then
				transSource = string.lower(config.SourceLanguage)
			end
		end
		local savedCache = self._savedFlags["_TransCache"]
		transCache = type(savedCache) == "table" and savedCache or {}
		transDirty = false

		local reqVer = toNum(config.Version, nil)
		local ver = GUI_VERSION
		if reqVer ~= nil and reqVer == reqVer then
			ver = math.max(0, math.floor(reqVer))
			if ver > GUI_VERSION then
				warn("[HubGui] Version " .. ver .. " exceeds GUI version " .. GUI_VERSION .. ", using " .. GUI_VERSION .. " instead.")
				ver = GUI_VERSION
			end
		end
		self._version = ver
		self._gate = false

		local themeDef = findTheme(config.Theme or self._savedFlags["_Theme"])
		setPalette(themeDef)
		self._themeName = themeDef.Name

		self._holdDelete = toBool(config.HoldToDelete, true)
		self._holdTime = math.max(0.2, toNum(config.HoldDeleteTime, 0.8))
		self._resizable = toBool(config.Resizable, true)
		self._searchEnabled = toBool(config.Search, true)
		self._defaultTab = config.DefaultTab

		self._entries, self._activeTab, self._query = {}, nil, ""
		self._minimized, self._animating, self._rail = false, false, nil
		self._open = true
		self._lastTab = nil
		self._showStats = config.ShowStats ~= false
		self._fps, self._ping = 0, 0
		self.Tabs = {}
		self.ActiveNotifs = {}

		local name = tostring(config.Name or "LuaCxre")
		self:_showLoadNotification(config, name)
		local size = self:_calculateSize(config)
		local ScreenGui = self:_createScreenGui()
		local Shadow = self:_createShadow(ScreenGui, size)

		do
			local viewport = workspace.CurrentCamera.ViewportSize
			local w, h = self:_savedSizeOrDefault()
			Shadow.Size = UDim2.new(0, w, 0, h)
			Shadow.Position = UDim2.new(0, math.floor((viewport.X - w) / 2), 0, math.floor((viewport.Y - h) / 2))
		end

		local Main = self:_createMainFrame(Shadow)
		local ui = {}
		self._ui = ui

		local Sidebar = Instance.new("Frame")
		Sidebar.Name = "Sidebar"
		Sidebar.Size = UDim2.new(0, SB_W, 1, 0)
		Sidebar.BorderSizePixel = 0
		bind(Sidebar, "BackgroundColor3", "bg900")
		Sidebar.Parent = Main
		local SBG = Instance.new("UIGradient")
		SBG.Rotation = 90
		SBG.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 175, 235))
		SBG.Parent = Sidebar

		local SideLine = Instance.new("Frame")
		SideLine.Size = UDim2.new(0, 1, 1, 0)
		SideLine.Position = UDim2.new(1, -1, 0, 0)
		SideLine.BorderSizePixel = 0
		bind(SideLine, "BackgroundColor3", "border")
		SideLine.Parent = Sidebar

		local Brand = Instance.new("Frame")
		Brand.Name = "Brand"
		Brand.Size = UDim2.new(1, 0, 0, BRAND_H)
		Brand.BackgroundTransparency = 1
		Brand.Parent = Sidebar

		local BrandLine = Instance.new("Frame")
		BrandLine.Size = UDim2.new(1, -24, 0, 1)
		BrandLine.Position = UDim2.new(0, 12, 1, -1)
		BrandLine.BorderSizePixel = 0
		bind(BrandLine, "BackgroundColor3", "border")
		BrandLine.Parent = Brand

		local BrandIcon = Instance.new("ImageLabel")
		BrandIcon.Name = "Crown"
		BrandIcon.Size = UDim2.new(0, 34, 0, 34)
		BrandIcon.Position = UDim2.new(0, 10, 0.5, 0)
		BrandIcon.AnchorPoint = Vector2.new(0, 0.5)
		BrandIcon.BackgroundTransparency = 1
		BrandIcon.Image = "rbxassetid://" .. tostring(config.Icon or LOGO_ID)
		BrandIcon.ScaleType = Enum.ScaleType.Fit
		BrandIcon.Parent = Brand

		local BrandText = Instance.new("Frame")
		BrandText.Size = UDim2.new(1, -54, 1, 0)
		BrandText.Position = UDim2.new(0, 50, 0, 0)
		BrandText.BackgroundTransparency = 1
		BrandText.Parent = Brand
		label(BrandText, {
			Size = UDim2.new(1, -4, 0, 20), Position = UDim2.new(0, 0, 0, 13), Text = name,
			Font = F_B, TextSize = 15, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		local badgeText = tostring(config.Badge or ("v" .. TVersion))
		if config.Subtitle then badgeText = tostring(config.Subtitle) end
		label(BrandText, {
			Size = UDim2.new(1, -4, 0, 14), Position = UDim2.new(0, 0, 0, 34), Text = badgeText,
			Font = F_R, TextSize = 11, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "dim")

		local NavList = Instance.new("ScrollingFrame")
		NavList.Name = "NavList"
		NavList.Size = UDim2.new(1, -12, 1, -(NAV_Y + SET_H))
		NavList.Position = UDim2.new(0, 6, 0, NAV_Y)
		NavList.BackgroundTransparency = 1
		NavList.BorderSizePixel = 0
		NavList.ScrollBarThickness = 0
		NavList.CanvasSize = UDim2.new(0, 0, 0, 0)
		NavList.AutomaticCanvasSize = Enum.AutomaticSize.Y
		NavList.Parent = Sidebar
		local NL = Instance.new("UIListLayout")
		NL.Padding = UDim.new(0, 4)
		NL.SortOrder = Enum.SortOrder.LayoutOrder
		NL.Parent = NavList

		local toggleKey = config.ToggleKey
		if typeof(toggleKey) ~= "EnumItem" then toggleKey = Enum.KeyCode.RightShift end
		local SetLine = Instance.new("Frame")
		SetLine.Size = UDim2.new(1, -24, 0, 1)
		SetLine.Position = UDim2.new(0, 12, 1, -SET_H)
		SetLine.BorderSizePixel = 0
		bind(SetLine, "BackgroundColor3", "border")
		SetLine.Parent = Sidebar
		local SettingsHolder = Instance.new("Frame")
		SettingsHolder.Name = "SettingsHolder"
		SettingsHolder.Size = UDim2.new(1, -62, 0, 34)
		SettingsHolder.Position = UDim2.new(0, 10, 1, -(SET_H - 12))
		SettingsHolder.BackgroundTransparency = 1
		SettingsHolder.Parent = Sidebar
		local FootClose = Instance.new("TextButton")
		FootClose.Name = "FootClose"
		FootClose.Size = UDim2.new(0, 34, 0, 34)
		FootClose.Position = UDim2.new(1, -10, 1, -(SET_H - 12))
		FootClose.AnchorPoint = Vector2.new(1, 0)
		FootClose.Text = "X"
		FootClose.Font = F_B
		FootClose.TextSize = 13
		FootClose.AutoButtonColor = false
		FootClose.BorderSizePixel = 0
		bind(FootClose, "BackgroundColor3", "bg950")
		bind(FootClose, "TextColor3", "dim")
		FootClose.Parent = Sidebar
		corner(FootClose, 8)
		FootClose.MouseEnter:Connect(function() smoothTween(FootClose, {BackgroundColor3 = T.red, TextColor3 = T.white}, 0.15) end)
		FootClose.MouseLeave:Connect(function() smoothTween(FootClose, {BackgroundColor3 = T.bg950, TextColor3 = T.dim}, 0.15) end)
		FootClose.MouseButton1Click:Connect(function() self:_hideWindow() end)

		local Workspace = Instance.new("Frame")
		Workspace.Name = "Workspace"
		Workspace.Size = UDim2.new(1, -SB_W, 1, 0)
		Workspace.Position = UDim2.new(0, SB_W, 0, 0)
		Workspace.BackgroundTransparency = 1
		Workspace.Parent = Main

		local TopBar = Instance.new("Frame")
		TopBar.Name = "TopBar"
		TopBar.Size = UDim2.new(1, 0, 0, TOP_H)
		TopBar.BackgroundTransparency = 1
		TopBar.Parent = Workspace
		local TopLine = Instance.new("Frame")
		TopLine.Size = UDim2.new(1, 0, 0, 2)
		TopLine.Position = UDim2.new(0, 0, 1, -2)
		TopLine.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		TopLine.BackgroundTransparency = 0.35
		TopLine.BorderSizePixel = 0
		TopLine.Parent = TopBar
		local TLG = Instance.new("UIGradient")
		bind(TLG, "Color", function() return ColorSequence.new(T.accLight, T.accDark) end)
		TLG.Parent = TopLine
		local Crumb = label(TopBar, {
			Size = UDim2.new(0, TITLE_W - 16, 0, 14), Position = UDim2.new(0, 16, 0, 8), Text = string.upper(name),
			Font = F_B, TextSize = 10, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "acc")
		local PageTitle = label(TopBar, {
			Size = UDim2.new(0, TITLE_W - 16, 0, 22), Position = UDim2.new(0, 16, 0, 22), Text = "Home",
			Font = F_B, TextSize = 16, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		ui.PageTitle = PageTitle


		local SearchBar = Instance.new("Frame")
		SearchBar.Size = UDim2.new(1, -218, 0, 32)
		SearchBar.Position = UDim2.new(0, TITLE_W, 0.5, 0)
		SearchBar.AnchorPoint = Vector2.new(0, 0.5)
		SearchBar.BorderSizePixel = 0
		SearchBar.Visible = self._searchEnabled
		bind(SearchBar, "BackgroundColor3", "bg950")
		SearchBar.Parent = TopBar
		corner(SearchBar, 10)
		local SStroke = stroke(SearchBar, "border", 1)

		local Ring = Instance.new("Frame")
		Ring.Size = UDim2.new(0, 10, 0, 10)
		Ring.Position = UDim2.new(0, 11, 0.5, -6)
		Ring.BackgroundTransparency = 1
		Ring.Parent = SearchBar
		corner(Ring, 5)
		stroke(Ring, "acc", 1.5)
		local SHandle = Instance.new("Frame")
		SHandle.Size = UDim2.new(0, 5, 0, 2)
		SHandle.Position = UDim2.new(0, 19, 0.5, 5)
		SHandle.Rotation = 45
		SHandle.BorderSizePixel = 0
		bind(SHandle, "BackgroundColor3", "acc")
		SHandle.Parent = SearchBar

		local SearchBox = Instance.new("TextBox")
		SearchBox.Size = UDim2.new(1, -84, 1, 0)
		SearchBox.Position = UDim2.new(0, 32, 0, 0)
		SearchBox.BackgroundTransparency = 1
		SearchBox.Text = ""
		SearchBox.PlaceholderText = "Search modules, toggles..."
		SearchBox.ClearTextOnFocus = false
		SearchBox.Font = F_R
		SearchBox.TextSize = 12
		SearchBox.TextXAlignment = LEFT
		bind(SearchBox, "TextColor3", "text")
		bind(SearchBox, "PlaceholderColor3", "dim2")
		SearchBox.Parent = SearchBar
		SearchBox.Focused:Connect(function() smoothTween(SStroke, {Color = T.acc}, 0.15) end)
		SearchBox.FocusLost:Connect(function() smoothTween(SStroke, {Color = T.border}, 0.15) end)
		SearchBox:GetPropertyChangedSignal("Text"):Connect(function() self:_search(SearchBox.Text) end)

		local Hint = label(SearchBar, {
			Size = UDim2.new(0, 46, 0, 18), Position = UDim2.new(1, -8, 0.5, 0), AnchorPoint = Vector2.new(1, 0.5),
			Text = "Ctrl+K", Font = F_C, TextSize = 10, BackgroundTransparency = 0,
		}, "dim")
		bind(Hint, "BackgroundColor3", "bg850")
		corner(Hint, 5)

		local Controls = Instance.new("Frame")
		Controls.Size = UDim2.new(0, 190, 1, 0)
		Controls.Position = UDim2.new(1, -12, 0, 0)
		Controls.AnchorPoint = Vector2.new(1, 0)
		Controls.BackgroundTransparency = 1
		Controls.Parent = TopBar
		local CL = Instance.new("UIListLayout")
		CL.FillDirection = Enum.FillDirection.Horizontal
		CL.HorizontalAlignment = Enum.HorizontalAlignment.Right
		CL.VerticalAlignment = Enum.VerticalAlignment.Center
		CL.Padding = UDim.new(0, 6)
		CL.SortOrder = Enum.SortOrder.LayoutOrder
		CL.Parent = Controls

		local Perf = Instance.new("Frame")
		Perf.Size = UDim2.new(0, 118, 0, 28)
		Perf.LayoutOrder = 1
		Perf.BorderSizePixel = 0
		bind(Perf, "BackgroundColor3", "bg950")
		Perf.Parent = Controls
		corner(Perf, 10)
		stroke(Perf, "border", 1)
		local Bars = {}
		local barH = {5, 8, 11, 14}
		for i = 1, 4 do
			local b = Instance.new("Frame")
			b.Size = UDim2.new(0, 3, 0, barH[i])
			b.AnchorPoint = Vector2.new(0, 1)
			b.Position = UDim2.new(0, 9 + (i - 1) * 5, 1, -7)
			b.BorderSizePixel = 0
			bind(b, "BackgroundColor3", "border")
			b.Parent = Perf
			corner(b, 1)
			Bars[i] = b
		end
		local PerfText = label(Perf, {
			Size = UDim2.new(1, -34, 1, 0), Position = UDim2.new(0, 32, 0, 0), Text = "", Font = F_C,
			TextSize = 10, RichText = true, TextXAlignment = LEFT,
		}, "text")

		local function ctrlBtn(text, order, hoverBg, hoverText, size)
			local B = Instance.new("TextButton")
			B.Size = UDim2.new(0, 28, 0, 28)
			B.Text = text
			B.Font = F_B
			B.TextSize = size or 13
			B.AutoButtonColor = false
			B.BorderSizePixel = 0
			B.LayoutOrder = order
			bind(B, "BackgroundColor3", "bg850")
			bind(B, "TextColor3", "dim")
			B.Parent = Controls
			corner(B, 10)
			stroke(B, "border", 1)
			B.MouseEnter:Connect(function() smoothTween(B, {BackgroundColor3 = hoverBg(), TextColor3 = hoverText()}, 0.15) end)
			B.MouseLeave:Connect(function() smoothTween(B, {BackgroundColor3 = T.bg850, TextColor3 = T.dim}, 0.15) end)
			return B
		end
		local MinBtn = ctrlBtn("-", 2, function() return T.soft end, function() return T.acc end, 16)
		local CloseBtn = ctrlBtn("X", 3, function() return T.bg850:Lerp(T.red, 0.25) end, function() return T.red end, 12)
		MinBtn.MouseButton1Click:Connect(function() self:_setMinimized(not self._minimized) end)
		CloseBtn.MouseButton1Click:Connect(function() self:_hideWindow() end)
		CloseBtn.Visible = false

		local Pages = Instance.new("Frame")
		Pages.Name = "Pages"
		Pages.Size = UDim2.new(1, 0, 1, -TOP_H)
		Pages.Position = UDim2.new(0, 0, 0, TOP_H)
		Pages.BackgroundTransparency = 1
		Pages.ClipsDescendants = true
		Pages.Parent = Workspace

		ui.BrandText, ui.BrandIcon = BrandText, BrandIcon
		ui.Perf, ui.Controls, ui.SearchBar, ui.SearchBox, ui.Hint = Perf, Controls, SearchBar, SearchBox, Hint
		ui.NavList, ui.SettingsHolder, ui.SetLine = NavList, SettingsHolder, SetLine
		ui.FootClose, ui.TopClose = FootClose, CloseBtn

		local ToggleBtn = self:_createToggleButton(ScreenGui)
		ToggleBtn.Visible = toBool(config.ToggleButton, true)
		if typeof(config.ToggleButtonPosition) == "UDim2" then
			ToggleBtn.Position = config.ToggleButtonPosition
		end
		if toBool(config.Draggable, true) then
			self:_setupDraggableWindow({Brand, TopBar}, Shadow)
		end
		local ResizeHandle = self:_createResizeHandle(Shadow)
		ResizeHandle.Visible = self._resizable

		self.ScreenGui = ScreenGui
		self.Main = Main
		self.Shadow = Shadow
		self.Sidebar = Sidebar
		self.Workspace = Workspace
		self.Pages = Pages
		self.NavList = NavList
		self.Content = Pages
		self.TabScroll = NavList
		self.ToggleBtn = ToggleBtn
		self.ResizeHandle = ResizeHandle
		self.SearchBox = SearchBox
		self.NotifHolder = self:_createNotifHolder(ScreenGui, config.NotifyPosition or "bottomright")

		self:_conn(Main:GetPropertyChangedSignal("AbsoluteSize"), function() self:_applyLayout() end)

		local frames, acc = 0, 0
		self:_conn(RunService.RenderStepped, function(dt)
			frames += 1
			acc += dt
			if acc >= 0.5 then
				local fps = math.floor(frames / acc + 0.5)
				frames, acc = 0, 0
				local ping = 0
				pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5) end)
				self._fps, self._ping = fps, ping
				local fc = fps >= 50 and T.ok or (fps >= 30 and T.warn or T.red)
				local pc = ping <= 0 and T.dim2 or (ping < 100 and T.ok or (ping < 180 and T.warn or T.red))
				local n = 0
				if ping > 0 then
					n = ping < 60 and 4 or (ping < 110 and 3 or (ping < 180 and 2 or 1))
				end
				local msText = ping > 0 and (ping .. "ms") or "--"
				local rich = string.format(
					'<font color="#%s">%d fps</font>  <font color="#%s">%s</font>',
					fc:ToHex(), fps, pc:ToHex(), msText
				)
				if Shadow.Visible and Perf.Visible then
					PerfText.Text = rich
					for i, b in ipairs(Bars) do
						b.BackgroundColor3 = i <= n and pc or T.border
					end
				end
				if ui.PillText and ui.Pill.Visible then
					ui.PillText.Text = rich
				end
			end
		end)

		self:_conn(UIS.InputBegan, function(input, gpe)
			if self._searchEnabled and input.KeyCode == Enum.KeyCode.K and (UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl)) then
				if Shadow.Visible then
					task.defer(function()
						SearchBox:CaptureFocus()
						SearchBox.Text = self._query or ""
					end)
				end
			end
		end)

		local SettingsPage = buildPage(Pages, "Settings", "Manage theme, shortcuts and interface preferences.")
		self.SettingsContent = SettingsPage.Loose
		self.SettingsEntry = self:_registerNav("Settings", 10723407389, SettingsPage, 10000, SettingsHolder, true)

		local gameName = "Unknown"
		pcall(function()
			gameName = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name
		end)
		self:CreateSettingsParagraph({
			Title = "Information",
			Compact = true,
			NoTranslate = true,
			Content = {
				{Name = "HubGui Version", Value = tostring(TVersion), Type = "text"},
				{Name = "Style", Value = STYLE_NAME, Type = "text"},
				{Name = "GUI Version", Value = tostring(GUI_VERSION), Type = "text"},
				{Name = "Active Version", Value = tostring(self._version), Type = "text"},
				{Name = "Current User", Value = Players.LocalPlayer.Name, Type = "text"},
				{Name = "Game", Value = gameName, Type = "text"},
			},
		})

		self:CreateSettingsDropdown({
			Name = "Language",
			Description = "Select the interface language",
			Options = LANG_LIST,
			CurrentOption = currentLang,
			Flag = "_Language",
			Callback = function(opt)
				if type(opt) == "string" then BulbGui:SetLanguage(opt) end
			end
		})

		local themeNames = {}
		for _, def in ipairs(THEMES) do table.insert(themeNames, def.Name) end
		self:CreateSettingsDropdown({
			Name = "Theme",
			Description = "Switch the interface color skin",
			Options = themeNames,
			CurrentOption = self._themeName,
			Flag = "_Theme",
			Callback = function(opt)
				if type(opt) == "string" then BulbGui:SetTheme(opt) end
			end
		})
		self:CreateSettingsKeybind({
			Name = "UI Toggle Key",
			Description = "Show or hide the window",
			CurrentKeybind = toggleKey,
			Flag = "_ToggleKey",
			Callback = function() BulbGui:_toggleWindow() end
		})

		if toBool(config.StartHidden, false) then
			self._open = false
			Shadow.Visible = false
		end

		self:_updateLauncher()
		task.defer(function() self:_applyLayout() end)
		self._gate = true
		return self
	end

	function BulbGui:SetTheme(name)
		local def = findTheme(name)
		self._themeName = def.Name
		applyPalette(def, true)
		if self._savedFlags then
			self._savedFlags["_Theme"] = def.Name
			if self._saveConfig then pcall(function() self:_saveConfig() end) end
		end
	end

	function BulbGui:Destroy()
		if BulbGui._conns then
			for _, c in ipairs(BulbGui._conns) do pcall(function() c:Disconnect() end) end
		end
		BulbGui._conns = {}
		table.clear(bindings)
		clearQueue()
		translatables = {}
		if BulbGui.ScreenGui then pcall(function() BulbGui.ScreenGui:Destroy() end) end
		BulbGui.ScreenGui, BulbGui.Main, BulbGui.Shadow, BulbGui.NotifHolder = nil, nil, nil, nil
		BulbGui.Tabs, BulbGui._entries, BulbGui._lastTab, BulbGui.Pages = {}, {}, nil, nil
	end

	function BulbGui:Notify(config)
		config = config or {}
		if type(config) == "string" then config = {Content = config} end
		if config.Title and not config.Content then
			config.Content = config.Title
			config.Title = nil
		end
		local title = toStr(config.Title, "Notification")
		local content = toStr(config.Content, "This is a notification")
		local duration = toNum(config.Duration, 3)
		local image = toStr(config.Image, "10723434711")
		if not self.NotifHolder or not alive(self.NotifHolder) then return end

		local list = BulbGui.ActiveNotifs
		list.n = (list.n or 0) + 1
		local id = list.n
		table.insert(list, id)

		local Notif = Instance.new("Frame")
		Notif.Name = "Notif_" .. id
		Notif.Size = UDim2.new(1, 0, 0, 0)
		Notif.AutomaticSize = Enum.AutomaticSize.Y
		Notif.BorderSizePixel = 0
		Notif.LayoutOrder = id
		Notif.ZIndex = 200
		bind(Notif, "BackgroundColor3", "bg850")
		Notif.Parent = self.NotifHolder
		corner(Notif, 12)
		stroke(Notif, "accBorder", 1)

		local Scale = Instance.new("UIScale")
		Scale.Scale = 0.7
		Scale.Parent = Notif
		TweenService:Create(Scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

		local NPad = Instance.new("UIPadding")
		NPad.PaddingLeft = UDim.new(0, 12)
		NPad.PaddingRight = UDim.new(0, 12)
		NPad.PaddingTop = UDim.new(0, 10)
		NPad.PaddingBottom = UDim.new(0, 10)
		NPad.Parent = Notif

		local NLayout = Instance.new("UIListLayout")
		NLayout.Padding = UDim.new(0, 5)
		NLayout.SortOrder = Enum.SortOrder.LayoutOrder
		NLayout.Parent = Notif

		local TitleRow = Instance.new("Frame")
		TitleRow.Size = UDim2.new(1, 0, 0, 18)
		TitleRow.BackgroundTransparency = 1
		TitleRow.LayoutOrder = 1
		TitleRow.Parent = Notif

		local NIcon = Instance.new("ImageLabel")
		NIcon.Size = UDim2.new(0, 16, 0, 16)
		NIcon.Position = UDim2.new(0, 0, 0.5, 0)
		NIcon.AnchorPoint = Vector2.new(0, 0.5)
		NIcon.BackgroundTransparency = 1
		NIcon.Image = "rbxassetid://" .. image
		bind(NIcon, "ImageColor3", "acc")
		NIcon.ZIndex = 201
		NIcon.Parent = TitleRow

		local NTitleLbl = label(TitleRow, {
			Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 24, 0, 0), Text = title, Font = F_B,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 201,
		}, "white")
		trk(NTitleLbl, "Text", title)

		local NContentLbl = label(Notif, {
			Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = content, Font = F_R,
			TextSize = 12, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true,
			LayoutOrder = 2, ZIndex = 201,
		}, "dim")
		trk(NContentLbl, "Text", content)

		local ProgressBg = Instance.new("Frame")
		ProgressBg.Size = UDim2.new(1, 0, 0, 3)
		ProgressBg.BorderSizePixel = 0
		ProgressBg.LayoutOrder = 3
		ProgressBg.ZIndex = 201
		bind(ProgressBg, "BackgroundColor3", "border")
		ProgressBg.Parent = Notif
		corner(ProgressBg, 2)

		local ProgressFill = Instance.new("Frame")
		ProgressFill.Size = UDim2.new(1, 0, 1, 0)
		ProgressFill.BorderSizePixel = 0
		ProgressFill.ZIndex = 202
		bind(ProgressFill, "BackgroundColor3", "acc")
		ProgressFill.Parent = ProgressBg
		corner(ProgressFill, 2)
		TweenService:Create(ProgressFill, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Size = UDim2.new(0, 0, 1, 0)}):Play()

		task.delay(duration, function()
			pcall(function()
				TweenService:Create(Scale, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0}):Play()
			end)
			task.wait(0.22)
			pcall(function() Notif:Destroy() end)
			local idx = table.find(list, id)
			if idx then table.remove(list, idx) end
		end)
	end

	function BulbGui:ConfirmationAction(config)
		config = config or {}
		if not self.ScreenGui or not alive(self.ScreenGui) then return end
		local title = tl(toStr(config.Title, "Confirmation"))
		local message = tl(toStr(config.Message, "Are you sure?"))
		local confirmText = tl(toStr(config.ConfirmText, "Yes"))
		local cancelText = tl(toStr(config.CancelText, "No"))
		local onConfirm = toFn(config.OnConfirm)
		local onCancel = toFn(config.OnCancel)

		local Overlay = Instance.new("Frame")
		Overlay.Size = UDim2.new(1, 0, 1, 0)
		Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		Overlay.BackgroundTransparency = 1
		Overlay.BorderSizePixel = 0
		Overlay.ZIndex = 100
		Overlay.Active = true
		Overlay.Parent = self.ScreenGui
		smoothTween(Overlay, {BackgroundTransparency = 0.5}, 0.2)

		local dialogW = 300
		local okSize, msgSize = pcall(function()
			return TextService:GetTextSize(message, 13, F_R, Vector2.new(dialogW - 32, 1000))
		end)
		if not okSize then msgSize = Vector2.new(dialogW - 32, 40) end
		local dialogH = 48 + msgSize.Y + 14 + 34 + 16

		local Dialog = Instance.new("Frame")
		Dialog.Size = UDim2.new(0, dialogW, 0, dialogH)
		Dialog.Position = UDim2.new(0.5, 0, 0.5, 0)
		Dialog.AnchorPoint = Vector2.new(0.5, 0.5)
		Dialog.BorderSizePixel = 0
		Dialog.ZIndex = 101
		bind(Dialog, "BackgroundColor3", "bg850")
		Dialog.Parent = Overlay
		corner(Dialog, 14)
		stroke(Dialog, "accBorder", 1)

		local DScale = Instance.new("UIScale")
		DScale.Scale = 0.75
		DScale.Parent = Dialog
		TweenService:Create(DScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()

		local Icon = Instance.new("ImageLabel")
		Icon.Size = UDim2.new(0, 20, 0, 20)
		Icon.Position = UDim2.new(0, 16, 0, 14)
		Icon.BackgroundTransparency = 1
		Icon.Image = "rbxassetid://10723407389"
		Icon.ZIndex = 102
		bind(Icon, "ImageColor3", "acc")
		Icon.Parent = Dialog

		label(Dialog, {
			Size = UDim2.new(1, -60, 0, 20), Position = UDim2.new(0, 44, 0, 14), Text = title, Font = F_B,
			TextSize = 15, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 102,
		}, "white")

		label(Dialog, {
			Size = UDim2.new(1, -32, 0, msgSize.Y), Position = UDim2.new(0, 16, 0, 46), Text = message, Font = F_R,
			TextSize = 13, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 102,
		}, "dim")

		local ButtonContainer = Instance.new("Frame")
		ButtonContainer.Size = UDim2.new(1, -32, 0, 34)
		ButtonContainer.Position = UDim2.new(0, 16, 1, -50)
		ButtonContainer.BackgroundTransparency = 1
		ButtonContainer.ZIndex = 102
		ButtonContainer.Parent = Dialog

		local ButtonLayout = Instance.new("UIListLayout")
		ButtonLayout.FillDirection = Enum.FillDirection.Horizontal
		ButtonLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		ButtonLayout.SortOrder = Enum.SortOrder.LayoutOrder
		ButtonLayout.Padding = UDim.new(0, 8)
		ButtonLayout.Parent = ButtonContainer

		local function makeBtn(text, bg, hover, order)
			local B = Instance.new("TextButton")
			B.Size = UDim2.new(0, 84, 0, 34)
			B.BackgroundColor3 = bg
			B.Text = text
			B.TextColor3 = T.white
			B.Font = F_B
			B.TextSize = 13
			B.TextTruncate = Enum.TextTruncate.AtEnd
			B.AutoButtonColor = false
			B.LayoutOrder = order
			B.ZIndex = 102
			B.Parent = ButtonContainer
			corner(B, 10)
			B.MouseEnter:Connect(function() smoothTween(B, {BackgroundColor3 = hover}, 0.15) end)
			B.MouseLeave:Connect(function() smoothTween(B, {BackgroundColor3 = bg}, 0.15) end)
			return B
		end

		local single = config.Single == true
		local CancelBtn = (not single) and makeBtn(cancelText, T.border, T.border:Lerp(T.acc, 0.3), 0) or nil
		local ConfirmBtn = single and makeBtn(confirmText, T.acc, T.accDark, 1) or makeBtn(confirmText, T.red, T.redDark, 1)

		local closed = false
		local function closeDialog()
			if closed then return end
			closed = true
			smoothTween(Overlay, {BackgroundTransparency = 1}, 0.15)
			TweenService:Create(DScale, TweenInfo.new(0.15, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 0.8}):Play()
			task.wait(0.16)
			Overlay:Destroy()
		end

		if CancelBtn then
			CancelBtn.MouseButton1Click:Connect(function()
				safe(onCancel)
				closeDialog()
			end)
		end
		ConfirmBtn.MouseButton1Click:Connect(function()
			safe(onConfirm)
			closeDialog()
		end)
		Overlay.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				local mp = input.Position
				local dp, ds = Dialog.AbsolutePosition, Dialog.AbsoluteSize
				if mp.X < dp.X or mp.X > dp.X + ds.X or mp.Y < dp.Y or mp.Y > dp.Y + ds.Y then
					safe(onCancel)
					closeDialog()
				end
			end
		end)
	end

	local function removeTab(entry)
		if not entry or entry.Removed then return false end
		entry.Removed = true
		pcall(function() entry.Btn:Destroy() end)
		pcall(function() entry.Page.Scroll:Destroy() end)
		for i, tab in ipairs(BulbGui.Tabs or {}) do
			if tab == entry then table.remove(BulbGui.Tabs, i) break end
		end
		for i, e in ipairs(BulbGui._entries or {}) do
			if e == entry then table.remove(BulbGui._entries, i) break end
		end
		if BulbGui._lastTab and rawget(BulbGui._lastTab, "_entry") == entry then
			BulbGui._lastTab = nil
		end
		if BulbGui._activeTab == entry then
			BulbGui._activeTab = nil
			BulbGui:_selectTab(BulbGui.Tabs[1] or BulbGui.SettingsEntry)
		end
		pcall(function() BulbGui:_applyLayout() end)
		return true
	end

	local Impl = {}

	function Impl.CreateTab(self, cfg)
		if not BulbGui.Pages or not BulbGui.Tabs then
			error("call Init first")
		end
		local name = toStr(cfg.Name, "Tab")
		local icon = cfg.Icon or 4483362458

		local page = buildPage(BulbGui.Pages, name, cfg.Description and tostring(cfg.Description) or nil)
		local entry = BulbGui:_registerNav(name, icon, page, #BulbGui.Tabs + 1)
		entry.Content = page.Loose
		table.insert(BulbGui.Tabs, entry)

		local held = false
		local holdTimer = nil

		entry.Btn.MouseButton1Click:Connect(function()
			if held then
				held = false
				return
			end
			BulbGui:_selectTab(entry)
		end)
		entry.Btn.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1
				and input.UserInputType ~= Enum.UserInputType.Touch then return end
			if not BulbGui._holdDelete then return end
			if holdTimer then task.cancel(holdTimer) end
			holdTimer = task.delay(BulbGui._holdTime or 0.8, function()
				holdTimer = nil
				if not BulbGui._holdDelete then return end
				held = true
				BulbGui:DeleteTab(entry, true)
			end)
		end)
		entry.Btn.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				if holdTimer then task.cancel(holdTimer); holdTimer = nil end
			end
		end)

		local isDefault = false
		local dt = BulbGui._defaultTab
		if dt ~= nil then
			if type(dt) == "number" then
				isDefault = (#BulbGui.Tabs == dt)
			else
				isDefault = string.lower(tostring(dt)) == string.lower(name)
			end
			if isDefault then BulbGui._defaultTab = nil end
		end

		if toBool(cfg.Expanded, false) or BulbGui._activeTab == nil or isDefault then
			BulbGui:_selectTab(entry)
		end
		BulbGui._rail = nil
		BulbGui:_applyLayout()

		local proxy = setmetatable({
			Name = name,
			TabContent = page.Loose,
			ContentLayout = page.LooseLayout,
			Frame = page.Scroll,
			Body = page.Loose,
			_entry = entry,
			Select = function() BulbGui:_selectTab(entry) end,
			Delete = function(a, b) return BulbGui:DeleteTab(entry, a == true or b == true) end,
			Destroy = function() return BulbGui:DeleteTab(entry, false) end,
			Exists = function() return not entry.Removed end,
			Collapse = noop,
			Expand = function() BulbGui:_selectTab(entry) end,
			Toggle = function() BulbGui:_selectTab(entry) end,
			IsCollapsed = function() return BulbGui._activeTab ~= entry end,
		}, {
			__index = BulbGui
		})
		entry.Proxy = proxy
		BulbGui._lastTab = proxy
		return proxy
	end

	function Impl.CreateSection(self, cfg)
		local text = toStr(cfg.Name, "Section")
		local description = cfg.Description and tostring(cfg.Description) or nil
		local _, container = getParent(self, cfg)
		if not container then return Null, Null end
		local page = pageByLoose[container]
		if not page then return Null, Null end
		local collapsed = false
		if cfg.Collapsed ~= nil then
			collapsed = toBool(cfg.Collapsed, false)
		elseif cfg.Expanded ~= nil then
			collapsed = not toBool(cfg.Expanded, true)
		end

		local Root, card = buildCard(page, {
			Text = text,
			Description = description,
			Icon = cfg.Icon,
			Collapsed = collapsed,
		})
		currentBody[container] = card.Body

		return Root, {
			Frame = Root,
			Body = card.Body,
			Collapse = function() card.SetCollapsed(true) end,
			Expand = function() card.SetCollapsed(false) end,
			Toggle = function() card.SetCollapsed(not card.IsCollapsed()) end,
			IsCollapsed = function() return card.IsCollapsed() end,
			Destroy = function()
				pcall(function() Root:Destroy() end)
				page.Request()
			end,
		}
	end

	function Impl.CreateButton(self, cfg)
		local text = toStr(cfg.Name, "Button")
		local callback = toFn(cfg.Callback)
		local hold = toFn(cfg.Hold)
		local onDelete = toFn(cfg.OnDelete)
		local deleteTitle = toStr(cfg.DeleteTitle, "Delete Button")
		local deleteMessage = toStr(cfg.DeleteMessage, "Are you sure you want to delete button '" .. text .. "'?")
		local deleteMode = toStr(cfg.DeleteMode, "none")
		local interactText = toStr(cfg.Interact, "Execute")
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local compact = not (description and description ~= "")
		local holder, flow = parent, nil
		if compact then
			flow = getFlow(parent)
			holder = flow.Frame
		else
			flowOf[parent] = nil
		end
		local ButtonFrame = makeRow(holder, 40)
		local function measureBtn(str)
			return math.clamp(measure(str, 12, F_B) + 24, 70, 170)
		end
		local adjustedWidth = measureBtn(interactText)
		local stacked = false

		local ButtonLabel = label(ButtonFrame, {
			Size = UDim2.new(1, -(adjustedWidth + 28), 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text,
			Font = F_M, TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		local nameEntry = trk(ButtonLabel, "Text", text)
		local bDesc = addDescription(ButtonFrame, ButtonLabel, description)
		fitRow(ButtonFrame, ButtonLabel, bDesc, ButtonFrame.Size.Y.Offset, 0)

		local Btn = Instance.new("TextButton")
		Btn.Size = UDim2.new(0, adjustedWidth, 0, 28)
		Btn.Position = UDim2.new(1, -adjustedWidth - 8, 0.5, 0)
		Btn.AnchorPoint = Vector2.new(0, 0.5)
		Btn.Text = interactText
		Btn.Font = F_B
		Btn.TextSize = 12
		Btn.AutoButtonColor = false
		Btn.BorderSizePixel = 0
		bind(Btn, "BackgroundColor3", "acc")
		bind(Btn, "TextColor3", "white")
		Btn.Parent = ButtonFrame
		corner(Btn, 14)

		local function applyMode(n)
			if not compact then return end
			stacked = n > 1
			ButtonFrame:SetAttribute("Stacked", stacked)
			if stacked then
				ButtonFrame.Size = UDim2.new(1 / n, -(6 * (n - 1) / n), 0, 66)
				ButtonLabel.Size = UDim2.new(1, -12, 0, 18)
				ButtonLabel.Position = UDim2.new(0, 6, 0, 8)
				ButtonLabel.TextXAlignment = Enum.TextXAlignment.Center
				Btn.AnchorPoint = Vector2.new(0.5, 0)
				Btn.Position = UDim2.new(0.5, 0, 0, 32)
				Btn.Size = UDim2.new(1, -16, 0, 26)
			else
				ButtonFrame.Size = UDim2.new(1, 0, 0, 40)
				ButtonLabel.Size = UDim2.new(1, -(adjustedWidth + 28), 1, 0)
				ButtonLabel.Position = UDim2.new(0, 14, 0, 0)
				ButtonLabel.TextXAlignment = LEFT
				Btn.AnchorPoint = Vector2.new(0, 0.5)
				Btn.Position = UDim2.new(1, -adjustedWidth - 8, 0.5, 0)
				Btn.Size = UDim2.new(0, adjustedWidth, 0, 28)
			end
		end
		if flow then
			flow.Add(ButtonFrame, math.max(measure(text, 13, F_M), measure(interactText, 12, F_B) + 4), applyMode)
		end

		local holdState = attachHold(Btn, hold, toNum(cfg.HoldDuration, 0.6))

		Btn.MouseEnter:Connect(function() smoothTween(Btn, {BackgroundColor3 = T.accDark}, 0.12) end)
		Btn.MouseLeave:Connect(function() smoothTween(Btn, {BackgroundColor3 = T.acc}, 0.12) end)
		Btn.MouseButton1Down:Connect(function()
			if not stacked then smoothTween(Btn, {Size = UDim2.new(0, adjustedWidth - 4, 0, 25)}, 0.08) end
		end)
		Btn.MouseButton1Up:Connect(function()
			if not stacked then smoothTween(Btn, {Size = UDim2.new(0, adjustedWidth, 0, 28)}, 0.12) end
		end)
		Btn.MouseButton1Click:Connect(function()
			if holdState.fired then
				holdState.fired = false
				return
			end
			if deleteMode == "instant" then
				safe(onDelete)
				ButtonFrame:Destroy()
			elseif deleteMode == "confirm" then
				BulbGui:ConfirmationAction({
					Title = deleteTitle,
					Message = deleteMessage,
					ConfirmText = toStr(cfg.ConfirmText, "Delete"),
					CancelText = "Cancel",
					OnConfirm = function()
						safe(onDelete)
						ButtonFrame:Destroy()
					end
				})
			else
				safe(callback)
			end
		end)

		reg(parent, ButtonFrame, text)
		return finish({
			Frame = ButtonFrame,
			Button = Btn,
			Label = ButtonLabel,
			Set = function(_, property, value)
				if property == "Name" then
					nameEntry.orig = tostring(value)
					applyEntry(nameEntry)
				elseif property == "Interact" then
					value = tostring(value)
					Btn.Text = value
					local aw = measureBtn(value)
					adjustedWidth = aw
					if not stacked then
						ButtonLabel.Size = UDim2.new(1, -(aw + 28), 1, 0)
						smoothTween(Btn, {
							Size = UDim2.new(0, aw, 0, 28),
							Position = UDim2.new(1, -aw - 8, 0.5, 0)
						}, 0.25)
					end
				elseif property == "Visible" then
					ButtonFrame.Visible = value and true or false
				elseif property == "Callback" then
					callback = toFn(value)
				elseif property == "Hold" then
					hold = toFn(value)
				end
			end
		}, ButtonFrame)
	end

	local ParaSkin = {
		F_B = F_B, F_M = F_M, F_R = F_R, F_C = F_C,
		K = {inset = "bg950", border = "border", accBorder = "accBorder", soft = "soft", white = "white", dim2 = "dim2"},
		panelKey = function() return "bg850" end,
		corner = corner, stroke = stroke,
		beforeAdd = function(parent) flowOf[parent] = nil end,
		reg = function(parent, frame, name)
			local card = cardByBody[parent]
			if card then
				card.AddItem(tostring(name))
				return nil
			end
			local page = pageByLoose[parent]
			if page then
				page.AddLoose(frame, tostring(name))
				return page.LooseEntries[#page.LooseEntries]
			end
			return nil
		end,
		gridPage = function(container) return pageByLoose[container] end,
	}
	Impl.CreateParagraph = makeParagraph(ParaSkin)

	function Impl.CreateInput(self, cfg)
		local text = toStr(cfg.Name, "Input")
		local placeholder = toStr(cfg.PlaceholderText, "Enter text...")
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		local removeTextAfterFocusLost = toBool(cfg.RemoveTextAfterFocusLost, false)
		local currentValue = toStr(cfg.CurrentValue, "")
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			currentValue = tostring(BulbGui._savedFlags[flag])
		end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local InputFrame = makeRow(parent, 40)
		local InputLabel = label(InputFrame, {
			Size = UDim2.new(0.35, 0, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(InputLabel, "Text", text)
		local iDesc = addDescription(InputFrame, InputLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(InputFrame, InputLabel, iDesc, InputFrame.Size.Y.Offset, 0)

		local InputBox = Instance.new("TextBox")
		InputBox.Size = UDim2.new(0.6, -12, 0, 28)
		InputBox.Position = UDim2.new(0.4, 0, 0.5, 0)
		InputBox.AnchorPoint = Vector2.new(0, 0.5)
		InputBox.Text = currentValue
		InputBox.PlaceholderText = placeholder
		InputBox.Font = F_R
		InputBox.TextSize = 12
		InputBox.TextXAlignment = LEFT
		InputBox.ClearTextOnFocus = false
		InputBox.BorderSizePixel = 0
		bind(InputBox, "BackgroundColor3", "bg950")
		bind(InputBox, "PlaceholderColor3", "dim2")
		bind(InputBox, "TextColor3", "text")
		InputBox.Parent = InputFrame
		corner(InputBox, 8)
		local IStroke = stroke(InputBox, "border", 1)

		local InputPadding = Instance.new("UIPadding")
		InputPadding.PaddingLeft = UDim.new(0, 9)
		InputPadding.PaddingRight = UDim.new(0, 9)
		InputPadding.Parent = InputBox

		local function saveValue(value)
			currentValue = value
			if flag then
				BulbGui._savedFlags[flag] = value
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		InputBox.Focused:Connect(function()
			smoothTween(IStroke, {Color = T.acc})
		end)
		InputBox.FocusLost:Connect(function()
			smoothTween(IStroke, {Color = T.border})
			local inputValue = InputBox.Text
			saveValue(inputValue)
			safe(callback, inputValue)
			if removeTextAfterFocusLost then
				InputBox.Text = ""
			end
		end)
		if not removeTextAfterFocusLost then
			InputBox:GetPropertyChangedSignal("Text"):Connect(function()
				local inputValue = InputBox.Text
				saveValue(inputValue)
				safe(callback, inputValue)
			end)
		end

		reg(parent, InputFrame, text)
		return finish({
			Frame = InputFrame,
			Box = InputBox,
			Label = InputLabel,
			Set = function(_, newValue)
				InputBox.Text = tostring(newValue)
				saveValue(tostring(newValue))
				safe(callback, tostring(newValue))
			end,
			Get = function()
				return currentValue
			end
		}, InputFrame)
	end

	function Impl.CreateToggle(self, cfg)
		local text = toStr(cfg.Name, "Toggle")
		local flag = cfg.Flag
		local callback = toFn(cfg.Callback)
		local hold = toFn(cfg.Hold)
		local current = toBool(cfg.CurrentValue, false)
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			current = toBool(BulbGui._savedFlags[flag], current)
		end
		local description = cfg.Description and tostring(cfg.Description) or nil

		local parent = getParent(self, cfg)
		if not parent then return Null end
		local compact = not (description and description ~= "")
		local holder, flow = parent, nil
		if compact then
			flow = getFlow(parent)
			holder = flow.Frame
		else
			flowOf[parent] = nil
		end
		local ToggleFrame, ToggleStrip = makeRow(holder, 40)
		ToggleStrip.BackgroundTransparency = current and 0.1 or 0.7

		local ToggleLabel = label(ToggleFrame, {
			Size = UDim2.new(1, -72, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, function() return current and T.text or T.dim end)
		trk(ToggleLabel, "Text", text)
		local tDesc = addDescription(ToggleFrame, ToggleLabel, description)
		fitRow(ToggleFrame, ToggleLabel, tDesc, ToggleFrame.Size.Y.Offset, 0)

		local ToggleBtn = Instance.new("TextButton")
		ToggleBtn.Size = UDim2.new(0, 38, 0, 20)
		ToggleBtn.Position = UDim2.new(1, -50, 0.5, 0)
		ToggleBtn.AnchorPoint = Vector2.new(0, 0.5)
		ToggleBtn.Text = ""
		ToggleBtn.AutoButtonColor = false
		ToggleBtn.BorderSizePixel = 0
		bind(ToggleBtn, "BackgroundColor3", function() return current and T.acc or T.border end)
		ToggleBtn.Parent = ToggleFrame
		corner(ToggleBtn, 10)

		local Circle = Instance.new("Frame")
		Circle.Size = UDim2.new(0, 14, 0, 14)
		Circle.Position = current and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		Circle.AnchorPoint = Vector2.new(0, 0.5)
		Circle.BorderSizePixel = 0
		bind(Circle, "BackgroundColor3", function() return current and T.white or T.dim end)
		Circle.Parent = ToggleBtn
		corner(Circle, 7)

		local function applyMode(n)
			if not compact then return end
			ToggleFrame:SetAttribute("Stacked", n > 1)
			if n > 1 then
				ToggleFrame.Size = UDim2.new(1 / n, -(6 * (n - 1) / n), 0, 58)
				ToggleLabel.Size = UDim2.new(1, -12, 0, 18)
				ToggleLabel.Position = UDim2.new(0, 6, 0, 8)
				ToggleLabel.TextXAlignment = Enum.TextXAlignment.Center
				ToggleBtn.AnchorPoint = Vector2.new(0.5, 0)
				ToggleBtn.Position = UDim2.new(0.5, 0, 0, 32)
			else
				ToggleFrame.Size = UDim2.new(1, 0, 0, 40)
				ToggleLabel.Size = UDim2.new(1, -72, 1, 0)
				ToggleLabel.Position = UDim2.new(0, 14, 0, 0)
				ToggleLabel.TextXAlignment = LEFT
				ToggleBtn.AnchorPoint = Vector2.new(0, 0.5)
				ToggleBtn.Position = UDim2.new(1, -50, 0.5, 0)
			end
		end
		if flow then flow.Add(ToggleFrame, measure(text, 13, F_M), applyMode) end

		local function setState(state)
			state = state and true or false
			current = state
			smoothTween(ToggleBtn, {BackgroundColor3 = state and T.acc or T.border}, 0.2)
			smoothTween(Circle, {
				Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
				BackgroundColor3 = state and T.white or T.dim,
			}, 0.2)
			smoothTween(ToggleLabel, {TextColor3 = state and T.text or T.dim}, 0.2)
			smoothTween(ToggleStrip, {BackgroundTransparency = state and 0.1 or 0.7}, 0.2)
			if flag then
				BulbGui._savedFlags[flag] = current
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
			safe(callback, current)
		end

		local holdState = attachHold(ToggleBtn, hold, toNum(cfg.HoldDuration, 0.6))
		ToggleBtn.MouseButton1Click:Connect(function()
			if holdState.fired then
				holdState.fired = false
				return
			end
			setState(not current)
		end)
		if current then
			task.defer(function() setState(true) end)
		end

		reg(parent, ToggleFrame, text)
		return finish({
			Frame = ToggleFrame,
			Button = ToggleBtn,
			Label = ToggleLabel,
			State = function() return current end,
			Set = function(_, v)
				if type(_) == "boolean" and v == nil then v = _ end
				setState(toBool(v, false))
			end,
			SetCallback = function(_, f) callback = toFn(f) end,
			SetHold = function(_, f) hold = toFn(f) end,
		}, ToggleFrame)
	end

	function Impl.CreateSlider(self, cfg)
		local text = toStr(cfg.Name, "Slider")
		local range = type(cfg.Range) == "table" and cfg.Range or {}
		local min = toNum(range[1], toNum(cfg.Min, 0))
		local max = toNum(range[2], toNum(cfg.Max, 100))
		if max <= min then max = min + 1 end
		local increment = toNum(cfg.Increment, 1)
		if increment <= 0 then increment = 1 end
		local callback = toFn(cfg.Callback)
		local suffix = toStr(cfg.Suffix, "")
		local flag = cfg.Flag
		local value = toNum(cfg.CurrentValue, min)
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			value = toNum(BulbGui._savedFlags[flag], value)
		end
		value = math.clamp(value, min, max)

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local SliderFrame = makeRow(parent, 54)
		local SliderLabel = label(SliderFrame, {
			Size = UDim2.new(1, -92, 0, 20), Position = UDim2.new(0, 14, 0, 6), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(SliderLabel, "Text", text)
		local sDesc = addDescription(SliderFrame, SliderLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(SliderFrame, SliderLabel, sDesc, SliderFrame.Size.Y.Offset, 28)

		local ValueBox = Instance.new("TextBox")
		ValueBox.Size = UDim2.new(0, 66, 0, 22)
		ValueBox.Position = UDim2.new(1, -76, 0, 6)
		ValueBox.Text = fmt(value) .. suffix
		ValueBox.Font = F_C
		ValueBox.TextSize = 12
		ValueBox.TextXAlignment = Enum.TextXAlignment.Center
		ValueBox.ClearTextOnFocus = false
		ValueBox.BorderSizePixel = 0
		bind(ValueBox, "BackgroundColor3", "bg950")
		bind(ValueBox, "TextColor3", "accLight")
		ValueBox.Parent = SliderFrame
		corner(ValueBox, 7)

		local Hit = Instance.new("Frame")
		Hit.Size = UDim2.new(1, -28, 0, 24)
		Hit.Position = UDim2.new(0, 14, 1, -28)
		Hit.BackgroundTransparency = 1
		Hit.Parent = SliderFrame

		local SliderBg = Instance.new("Frame")
		SliderBg.Size = UDim2.new(1, 0, 0, 5)
		SliderBg.Position = UDim2.new(0, 0, 0.5, 0)
		SliderBg.AnchorPoint = Vector2.new(0, 0.5)
		SliderBg.BorderSizePixel = 0
		bind(SliderBg, "BackgroundColor3", "border")
		SliderBg.Parent = Hit
		corner(SliderBg, 3)

		local SliderFill = Instance.new("Frame")
		SliderFill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
		SliderFill.BorderSizePixel = 0
		SliderFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		SliderFill.Parent = SliderBg
		corner(SliderFill, 3)
		local FillG = Instance.new("UIGradient")
		bind(FillG, "Color", function() return ColorSequence.new(T.accDark, T.accLight) end)
		FillG.Parent = SliderFill

		local SliderButton = Instance.new("Frame")
		SliderButton.Size = UDim2.new(0, 15, 0, 15)
		SliderButton.Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0)
		SliderButton.AnchorPoint = Vector2.new(0.5, 0.5)
		SliderButton.BorderSizePixel = 0
		SliderButton.ZIndex = 5
		SliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		SliderButton.Parent = SliderBg
		corner(SliderButton, 8)
		stroke(SliderButton, "acc", 2)

		local dragging = false
		local function updateValue(newValue, skipCallback)
			newValue = math.round(newValue / increment) * increment
			newValue = math.clamp(newValue, min, max)
			value = newValue
			local percent = (value - min) / (max - min)
			SliderFill.Size = UDim2.new(percent, 0, 1, 0)
			SliderButton.Position = UDim2.new(percent, 0, 0.5, 0)
			ValueBox.Text = fmt(value) .. suffix
			if flag then
				BulbGui._savedFlags[flag] = value
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
			if not skipCallback then
				safe(callback, value)
			end
		end

		local function updateFromX(x)
			local w = SliderBg.AbsoluteSize.X
			if w <= 0 then return end
			local percent = math.clamp((x - SliderBg.AbsolutePosition.X) / w, 0, 1)
			updateValue(min + (max - min) * percent)
		end

		Hit.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				smoothTween(SliderButton, {Size = UDim2.new(0, 20, 0, 20)}, 0.1)
				updateFromX(input.Position.X)
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
						smoothTween(SliderButton, {Size = UDim2.new(0, 15, 0, 15)}, 0.15)
					end
				end)
			end
		end)
		BulbGui:_conn(UIS.InputChanged, function(input)
			if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromX(input.Position.X)
			end
		end)
		ValueBox.FocusLost:Connect(function()
			local cleaned = ValueBox.Text
			if suffix ~= "" then
				cleaned = cleaned:gsub(escapePattern(suffix), "")
			end
			cleaned = cleaned:gsub("%s+", "")
			local typed = tonumber(cleaned)
			if typed then
				updateValue(typed, false)
			else
				ValueBox.Text = fmt(value) .. suffix
			end
		end)
		updateValue(value, false)

		reg(parent, SliderFrame, text)
		return finish({
			Frame = SliderFrame,
			Get = function() return value end,
			Set = function(_, newValue)
				updateValue(toNum(newValue, value), true)
			end
		}, SliderFrame)
	end

	function Impl.CreateDropdown(self, cfg)
		local text = toStr(cfg.Name, "Dropdown")
		local options = {}
		if type(cfg.Options) == "table" then
			for _, o in ipairs(cfg.Options) do table.insert(options, tostring(o)) end
		end
		if #options == 0 then options = {"Option 1", "Option 2"} end
		local multipleOptions = toBool(cfg.MultipleOptions, false)
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		local currentOption = cfg.CurrentOption
		if currentOption == nil then currentOption = cfg.CurrentValue end
		if type(currentOption) == "table" then currentOption = currentOption[1] end
		currentOption = currentOption ~= nil and tostring(currentOption) or options[1]
		local current = multipleOptions and {} or currentOption
		if flag and BulbGui._savedFlags and BulbGui._savedFlags[flag] ~= nil then
			current = BulbGui._savedFlags[flag]
		end
		if multipleOptions then
			if type(current) ~= "table" then
				current = (type(current) == "string" and current ~= "") and {[current] = true} or {}
			end
		elseif type(current) == "table" then
			current = current[1]
		end
		if not multipleOptions and type(current) ~= "string" then current = options[1] end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local Wrap = Instance.new("Frame")
		Wrap.Size = UDim2.new(1, 0, 0, 0)
		Wrap.AutomaticSize = Enum.AutomaticSize.Y
		Wrap.BackgroundTransparency = 1
		Wrap:SetAttribute("BulbCard", parent:GetAttribute("BulbCard"))
		Wrap.Parent = parent
		local WL = Instance.new("UIListLayout")
		WL.Padding = UDim.new(0, 4)
		WL.SortOrder = Enum.SortOrder.LayoutOrder
		WL.Parent = Wrap

		local DropdownFrame = makeRow(Wrap, 40)
		DropdownFrame.LayoutOrder = 1
		local Label = label(DropdownFrame, {
			Size = UDim2.new(0.42, -14, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(Label, "Text", text)
		local dDesc = addDescription(DropdownFrame, Label, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(DropdownFrame, Label, dDesc, DropdownFrame.Size.Y.Offset, 0)

		local DropBtn = Instance.new("TextButton")
		DropBtn.Size = UDim2.new(0.55, -10, 0, 28)
		DropBtn.Position = UDim2.new(0.45, 0, 0.5, 0)
		DropBtn.AnchorPoint = Vector2.new(0, 0.5)
		DropBtn.Text = ""
		DropBtn.AutoButtonColor = false
		DropBtn.BorderSizePixel = 0
		bind(DropBtn, "BackgroundColor3", "bg950")
		DropBtn.Parent = DropdownFrame
		corner(DropBtn, 8)
		local DropStroke = stroke(DropBtn, "border", 1)

		local DropLabel = label(DropBtn, {
			Size = UDim2.new(1, -30, 1, 0), Position = UDim2.new(0, 10, 0, 0),
			Text = multipleOptions and "None" or (current or ""), Font = F_R, TextSize = 12,
			TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")

		local Arrow = label(DropBtn, {
			Size = UDim2.new(0, 18, 1, 0), Position = UDim2.new(1, -22, 0, 0), Text = "v", Font = F_B, TextSize = 12,
		}, "dim")

		local OptionFrame = Instance.new("ScrollingFrame")
		OptionFrame.Size = UDim2.new(1, 0, 0, 0)
		OptionFrame.BorderSizePixel = 0
		OptionFrame.Visible = false
		OptionFrame.LayoutOrder = 2
		OptionFrame.ScrollBarThickness = 3
		OptionFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
		OptionFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		bind(OptionFrame, "BackgroundColor3", "bg950")
		bind(OptionFrame, "ScrollBarImageColor3", "acc")
		OptionFrame.Parent = Wrap
		corner(OptionFrame, 8)
		stroke(OptionFrame, "border", 1)

		local Layout = Instance.new("UIListLayout")
		Layout.Padding = UDim.new(0, 3)
		Layout.SortOrder = Enum.SortOrder.LayoutOrder
		Layout.Parent = OptionFrame

		local Padding = Instance.new("UIPadding")
		Padding.PaddingTop = UDim.new(0, 5)
		Padding.PaddingBottom = UDim.new(0, 5)
		Padding.PaddingLeft = UDim.new(0, 5)
		Padding.PaddingRight = UDim.new(0, 8)
		Padding.Parent = OptionFrame

		local optionButtons = {}
		local expanded = false
		local function fitList()
			OptionFrame.Size = UDim2.new(1, 0, 0, math.min(#options * 31 + 10, 160))
		end

		local function saveFlag()
			if flag then
				BulbGui._savedFlags[flag] = current
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		local function updateDisplay()
			if multipleOptions then
				local count = 0
				for _ in pairs(current) do count = count + 1 end
				DropLabel.Text = count > 0 and count .. " Selected" or "None"
			else
				DropLabel.Text = current or ""
			end
		end

		local function setExpanded(state)
			expanded = state
			if state then
				OptionFrame.Visible = true
				for _, d in pairs(optionButtons) do
					d.button.BackgroundTransparency = 1
					d.button.TextTransparency = 1
					smoothTween(d.button, {BackgroundTransparency = 0, TextTransparency = 0}, 0.25)
				end
			else
				OptionFrame.Visible = false
			end
			smoothTween(Arrow, {Rotation = state and 180 or 0}, 0.2)
			smoothTween(DropStroke, {Color = state and T.acc or T.border}, 0.15)
		end

		local function selectOption(opt)
			if multipleOptions then
				if current[opt] then current[opt] = nil else current[opt] = true end
				updateDisplay()
				saveFlag()
				safe(callback, current)
			else
				current = opt
				updateDisplay()
				setExpanded(false)
				saveFlag()
				safe(callback, current)
			end
		end

		local function isSel(opt)
			if multipleOptions then return current[opt] and true or false end
			return opt == current
		end

		local function createOptionButton(opt)
			local OptBtn = Instance.new("TextButton")
			OptBtn.Size = UDim2.new(1, 0, 0, 28)
			OptBtn.TextXAlignment = Enum.TextXAlignment.Left
			OptBtn.Text = opt
			OptBtn.Font = F_R
			OptBtn.TextSize = 12
			OptBtn.AutoButtonColor = false
			OptBtn.BorderSizePixel = 0
			bind(OptBtn, "BackgroundColor3", function() return isSel(opt) and T.acc or T.border end)
			bind(OptBtn, "TextColor3", function() return isSel(opt) and T.white or T.text end)
			OptBtn.Parent = OptionFrame
			corner(OptBtn, 6)
			local OPad = Instance.new("UIPadding")
			OPad.PaddingLeft = UDim.new(0, 10)
			OPad.PaddingRight = UDim.new(0, 24)
			OPad.Parent = OptBtn
			local Check = Instance.new("TextLabel")
			Check.Size = UDim2.new(0, 16, 1, 0)
			Check.Position = UDim2.new(1, 18, 0, 0)
			Check.BackgroundTransparency = 1
			Check.Text = isSel(opt) and "✓" or ""
			Check.Font = F_B
			Check.TextSize = 12
			bind(Check, "TextColor3", "white")
			Check.Parent = OptBtn

			local function refreshSelected(sel)
				smoothTween(OptBtn, {BackgroundColor3 = sel and T.acc or T.border, TextColor3 = sel and T.white or T.text}, 0.15)
				Check.Text = sel and "✓" or ""
			end

			OptBtn.MouseEnter:Connect(function()
				if not isSel(opt) then smoothTween(OptBtn, {BackgroundColor3 = T.border:Lerp(T.acc, 0.25)}, 0.12) end
			end)
			OptBtn.MouseLeave:Connect(function()
				if not isSel(opt) then smoothTween(OptBtn, {BackgroundColor3 = T.border}, 0.12) end
			end)
			OptBtn.MouseButton1Click:Connect(function()
				selectOption(opt)
				for k, btnData in pairs(optionButtons) do
					btnData.refresh(isSel(k))
				end
			end)
			optionButtons[opt] = {button = OptBtn, refresh = refreshSelected}
			return OptBtn
		end

		for _, opt in ipairs(options) do
			createOptionButton(opt)
		end
		fitList()

		DropBtn.MouseButton1Click:Connect(function()
			setExpanded(not expanded)
		end)
		updateDisplay()

		reg(parent, Wrap, text)
		return finish({
			Frame = Wrap,
			Button = DropBtn,
			Label = Label,
			State = function() return current end,
			Set = function(_, value)
				if multipleOptions then
					if type(value) == "table" then
						current = value
					elseif value ~= nil then
						selectOption(tostring(value))
					end
				else
					if value ~= nil and table.find(options, tostring(value)) then
						current = tostring(value)
					end
				end
				updateDisplay()
				saveFlag()
				for k, btnData in pairs(optionButtons) do
					btnData.refresh(isSel(k))
				end
				safe(callback, current)
			end,
			Add = function(_, newOption)
				newOption = tostring(newOption)
				if table.find(options, newOption) then return end
				table.insert(options, newOption)
				createOptionButton(newOption)
				fitList()
			end,
			Remove = function(_, optionToRemove)
				optionToRemove = tostring(optionToRemove)
				local index = table.find(options, optionToRemove)
				if not index then return end
				table.remove(options, index)
				fitList()
				if optionButtons[optionToRemove] then
					optionButtons[optionToRemove].button:Destroy()
					optionButtons[optionToRemove] = nil
				end
				if multipleOptions then
					current[optionToRemove] = nil
					updateDisplay()
				else
					if current == optionToRemove and #options > 0 then
						selectOption(options[1])
					end
				end
				saveFlag()
			end,
			Clear = function(_)
				for _, btnData in pairs(optionButtons) do
					btnData.button:Destroy()
				end
				options = {}
				optionButtons = {}
				fitList()
				if multipleOptions then current = {} else current = nil end
				updateDisplay()
				saveFlag()
			end,
			Refresh = function(_, newOptions, keepCurrent)
				for _, btnData in pairs(optionButtons) do
					btnData.button:Destroy()
				end
				optionButtons = {}
				if type(newOptions) == "table" then
					options = {}
					for _, o in ipairs(newOptions) do table.insert(options, tostring(o)) end
				end
				if multipleOptions then
					if not keepCurrent then current = {} end
				else
					if not keepCurrent or current == nil or not table.find(options, current) then
						current = options[1] or nil
					end
				end
				for _, opt in ipairs(options) do
					createOptionButton(opt)
				end
				fitList()
				updateDisplay()
				saveFlag()
			end
		}, Wrap)
	end

	function Impl.CreateKeybind(self, cfg)
		local text = toStr(cfg.Name, "Keybind")
		local currentKey = Enum.KeyCode.F
		local requested = cfg.CurrentKeybind
		if typeof(requested) == "EnumItem" and requested.EnumType == Enum.KeyCode then
			currentKey = requested
		elseif type(requested) == "string" then
			local ok, k = pcall(function() return Enum.KeyCode[requested] end)
			if ok and k then currentKey = k end
		end
		local holdToInteract = toBool(cfg.HoldToInteract, false)
		local callback = toFn(cfg.Callback)
		local flag = cfg.Flag
		if flag and BulbGui._savedFlags and type(BulbGui._savedFlags[flag]) == "string" then
			local ok, saved = pcall(function() return Enum.KeyCode[BulbGui._savedFlags[flag]] end)
			if ok and saved then currentKey = saved end
		end

		local parent = getParent(self, cfg)
		if not parent then return Null end
		flowOf[parent] = nil
		local KeyFrame = makeRow(parent, 40)
		local KeyLabel = label(KeyFrame, {
			Size = UDim2.new(1, -118, 1, 0), Position = UDim2.new(0, 14, 0, 0), Text = text, Font = F_M,
			TextSize = 13, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd,
		}, "text")
		trk(KeyLabel, "Text", text)
		local kDesc = addDescription(KeyFrame, KeyLabel, cfg.Description and tostring(cfg.Description) or nil)
		fitRow(KeyFrame, KeyLabel, kDesc, KeyFrame.Size.Y.Offset, 0)

		local waitingForKey = false
		local KeyButton = Instance.new("TextButton")
		KeyButton.Size = UDim2.new(0, 96, 0, 26)
		KeyButton.Position = UDim2.new(1, -104, 0.5, 0)
		KeyButton.AnchorPoint = Vector2.new(0, 0.5)
		KeyButton.Text = "[" .. currentKey.Name .. "]"
		KeyButton.Font = F_C
		KeyButton.TextSize = 12
		KeyButton.AutoButtonColor = false
		KeyButton.BorderSizePixel = 0
		bind(KeyButton, "BackgroundColor3", function() return waitingForKey and T.border or T.acc end)
		bind(KeyButton, "TextColor3", function() return waitingForKey and T.text or T.white end)
		KeyButton.Parent = KeyFrame
		corner(KeyButton, 8)
		stroke(KeyButton, "accBorder", 1)

		local function setKey(newKey)
			if typeof(newKey) ~= "EnumItem" then return end
			currentKey = newKey
			waitingForKey = false
			KeyButton.Text = "[" .. newKey.Name .. "]"
			smoothTween(KeyButton, {BackgroundColor3 = T.acc, TextColor3 = T.white}, 0.15)
			if flag then
				BulbGui._savedFlags[flag] = newKey.Name
				if BulbGui._saveConfig then pcall(function() BulbGui:_saveConfig() end) end
			end
		end

		KeyButton.MouseEnter:Connect(function()
			if not waitingForKey then smoothTween(KeyButton, {BackgroundColor3 = T.accDark}, 0.15) end
		end)
		KeyButton.MouseLeave:Connect(function()
			if not waitingForKey then smoothTween(KeyButton, {BackgroundColor3 = T.acc}, 0.15) end
		end)
		KeyButton.MouseButton1Click:Connect(function()
			if waitingForKey then return end
			waitingForKey = true
			KeyButton.Text = "Press Key..."
			smoothTween(KeyButton, {BackgroundColor3 = T.border, TextColor3 = T.text}, 0.15)
			local conn
			conn = UIS.InputBegan:Connect(function(input, gameProcessed)
				if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
					conn:Disconnect()
					setKey(input.KeyCode)
				end
			end)
		end)

		if holdToInteract then
			BulbGui:_conn(UIS.InputBegan, function(input, gpe)
				if KeyFrame:IsDescendantOf(game) and not gpe and not waitingForKey and input.KeyCode == currentKey then
					safe(callback, true)
				end
			end)
			BulbGui:_conn(UIS.InputEnded, function(input)
				if KeyFrame:IsDescendantOf(game) and not waitingForKey and input.KeyCode == currentKey then
					safe(callback, false)
				end
			end)
		else
			BulbGui:_conn(UIS.InputBegan, function(input, gpe)
				if KeyFrame:IsDescendantOf(game) and not gpe and not waitingForKey and input.KeyCode == currentKey then
					safe(callback)
				end
			end)
		end

		reg(parent, KeyFrame, text)
		return finish({
			Frame = KeyFrame,
			Button = KeyButton,
			Label = KeyLabel,
			Key = function() return currentKey end,
			Set = function(_, k) setKey(k) end
		}, KeyFrame)
	end

	installShared(BulbGui, {removeTab = removeTab})
	finalizeAPI(BulbGui, Impl)

	BulbGui._activate = function()
		resetT(T0)
		setPaletteHook = setPalette
	end
	return BulbGui
end

-- ============================================================================
-- Startup helpers: option parsing, key system, splash screen, window tools
-- ============================================================================

local function trimStr(s)
	return (tostring(s):match("^%s*(.-)%s*$"))
end

local function lowerMap(t)
	local m = {}
	if type(t) == "table" then
		for k, v in pairs(t) do
			if type(k) == "string" then
				m[string.lower((k:gsub("[%s_]", "")))] = v
			end
		end
	end
	return m
end

local STYLE_DEFAULT_NAME = {
	bulb = "BulbGui", luaCxre = "LuaCxre", luzara = "LuzaraGui", nova = "NovaGui", jh = "JHGui",
}

local function gatePalette()
	local function c(k, d)
		local v = T[k]
		if typeof(v) == "Color3" then return v end
		return d
	end
	local bg = c("bg950", c("bg", Color3.fromRGB(10, 10, 14)))
	return {
		bg = bg,
		panel = c("bg850", c("surface", Color3.fromRGB(22, 22, 30))),
		line = c("border", c("line", Color3.fromRGB(50, 50, 64))),
		acc = c("acc", Color3.fromRGB(80, 160, 255)),
		acc2 = c("acc2", c("acc", Color3.fromRGB(120, 120, 255))),
		text = c("text", Color3.fromRGB(235, 235, 240)),
		dim = c("dim", Color3.fromRGB(150, 150, 165)),
		ok = c("ok", Color3.fromRGB(52, 211, 153)),
		red = c("red", Color3.fromRGB(244, 63, 94)),
		onAcc = c("onAcc", bg),
	}
end

local function plainStroke(inst, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function plainLabel(parent, props, color)
	local L = Instance.new("TextLabel")
	L.BackgroundTransparency = 1
	L.BorderSizePixel = 0
	L.TextColor3 = color
	for k, v in pairs(props) do L[k] = v end
	L.Parent = parent
	return L
end

-- ---------------------------------------------------------------- key system
local function normalizeKeySystem(v)
	if v == nil or v == false then return nil end
	local ks = {keys = {}, saveKey = true, maxAttempts = 0, caseSensitive = true}
	local t = type(v)
	if t == "string" then
		if trimStr(v) == "" then return nil end
		ks.keys[1] = v
	elseif t == "function" then
		ks.validate = v
	elseif t == "table" then
		local m = lowerMap(v)
		for _, k in ipairs(v) do ks.keys[#ks.keys + 1] = tostring(k) end
		local keys = m.keys
		if keys == nil then keys = m.key end
		if type(keys) == "string" then
			ks.keys[#ks.keys + 1] = keys
		elseif type(keys) == "table" then
			for _, k in ipairs(keys) do ks.keys[#ks.keys + 1] = tostring(k) end
		end
		local fn = m.validate or m.check or m.callback or m.validator
		if type(fn) == "function" then ks.validate = fn end
		if m.title ~= nil then ks.title = tostring(m.title) end
		if m.subtitle ~= nil then ks.subtitle = tostring(m.subtitle) end
		local note = m.note or m.description
		if note ~= nil then ks.note = tostring(note) end
		local link = m.link or m.getkeylink or m.url or m.keylink
		if link ~= nil then ks.link = tostring(link) end
		if m.savekey ~= nil then ks.saveKey = toBool(m.savekey, true) end
		ks.maxAttempts = math.max(0, math.floor(toNum(m.maxattempts, 0)))
		if m.casesensitive ~= nil then ks.caseSensitive = toBool(m.casesensitive, true) end
	else
		return nil
	end
	if #ks.keys == 0 and not ks.validate then return nil end
	return ks
end

-- returns ok(boolean), message(string|nil)
local function checkKey(ks, input)
	input = trimStr(input or "")
	if input == "" then return false end
	if ks.validate then
		local ok, r, msg = pcall(ks.validate, input)
		if ok and r then return true end
		if ok and type(msg) == "string" then return false, msg end
	end
	for _, k in ipairs(ks.keys) do
		local want = trimStr(k)
		if ks.caseSensitive then
			if input == want then return true end
		elseif string.lower(input) == string.lower(want) then
			return true
		end
	end
	return false
end

-- Blocks until the user finishes. returns passed(boolean), keyText(string|nil)
local function runKeyGate(ks, name, iconId)
	local pal = gatePalette()
	local mobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
	local done, result, keyText, busy, attempts = false, false, nil, false, 0

	local gui = Instance.new("ScreenGui")
	gui.Name = "HubGuiKey"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 1000
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = CoreGui

	local overlay = Instance.new("Frame")
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 1
	overlay.BorderSizePixel = 0
	overlay.Active = true
	overlay.Parent = gui
	smoothTween(overlay, {BackgroundTransparency = 0.4}, 0.25)

	local cardW = 340
	local noteH = 0
	if ks.note and ks.note ~= "" then
		local ok, sz = pcall(function()
			return TextService:GetTextSize(ks.note, 12, Enum.Font.Gotham, Vector2.new(cardW - 40, 1000))
		end)
		noteH = (ok and sz.Y or 28) + 8
	end
	local boxY = 76 + noteH
	local statusY = boxY + 44
	local btnY = statusY + 24
	local cardH = btnY + 38 + 20

	local card = Instance.new("CanvasGroup")
	card.Size = UDim2.new(0, cardW, 0, cardH)
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, 0, mobile and 0.4 or 0.5, 0)
	card.BackgroundColor3 = pal.panel
	card.BorderSizePixel = 0
	card.GroupTransparency = 1
	card.Parent = overlay
	corner(card, 16)
	plainStroke(card, pal.line, 1)
	local cardScale = Instance.new("UIScale")
	cardScale.Scale = 0.9
	cardScale.Parent = card
	TweenService:Create(cardScale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
	smoothTween(card, {GroupTransparency = 0}, 0.25)

	local topLine = Instance.new("Frame")
	topLine.Size = UDim2.new(1, 0, 0, 3)
	topLine.BackgroundColor3 = Color3.new(1, 1, 1)
	topLine.BorderSizePixel = 0
	topLine.Parent = card
	local tg = Instance.new("UIGradient")
	tg.Color = ColorSequence.new(pal.acc, pal.acc2)
	tg.Parent = topLine

	local icon = Instance.new("ImageLabel")
	icon.Size = UDim2.new(0, 36, 0, 36)
	icon.Position = UDim2.new(0, 20, 0, 22)
	icon.BackgroundTransparency = 1
	icon.Image = "rbxassetid://" .. tostring(iconId or "10723434711")
	if not iconId then icon.ImageColor3 = pal.acc end
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = card

	plainLabel(card, {
		Size = UDim2.new(1, -86, 0, 20), Position = UDim2.new(0, 66, 0, 22), Text = ks.title or name,
		Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, pal.text)
	plainLabel(card, {
		Size = UDim2.new(1, -86, 0, 14), Position = UDim2.new(0, 66, 0, 44), Text = ks.subtitle or "Key System",
		Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, pal.dim)
	if noteH > 0 then
		plainLabel(card, {
			Size = UDim2.new(1, -40, 0, noteH - 8), Position = UDim2.new(0, 20, 0, 70), Text = ks.note,
			Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
		}, pal.dim)
	end

	local boxFrame = Instance.new("Frame")
	boxFrame.Size = UDim2.new(1, -40, 0, 36)
	boxFrame.Position = UDim2.new(0, 20, 0, boxY)
	boxFrame.BackgroundColor3 = pal.bg
	boxFrame.BorderSizePixel = 0
	boxFrame.Parent = card
	corner(boxFrame, 8)
	local boxStroke = plainStroke(boxFrame, pal.line, 1)

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -20, 1, 0)
	box.Position = UDim2.new(0, 10, 0, 0)
	box.BackgroundTransparency = 1
	box.Text = ""
	box.PlaceholderText = "Enter your key..."
	box.PlaceholderColor3 = pal.dim
	box.TextColor3 = pal.text
	box.Font = Enum.Font.Code
	box.TextSize = 13
	box.TextXAlignment = Enum.TextXAlignment.Left
	box.ClearTextOnFocus = false
	box.Parent = boxFrame
	box.Focused:Connect(function() smoothTween(boxStroke, {Color = pal.acc}, 0.15) end)
	box.FocusLost:Connect(function() smoothTween(boxStroke, {Color = pal.line}, 0.15) end)

	local status = plainLabel(card, {
		Size = UDim2.new(1, -40, 0, 16), Position = UDim2.new(0, 20, 0, statusY), Text = "",
		Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, pal.dim)
	local function setStatus(text, color)
		status.Text = text
		status.TextColor3 = color or pal.dim
	end
	if ks.link then setStatus("Need a key? Press \"Get Key\".", pal.dim) end

	local btnRow = Instance.new("Frame")
	btnRow.Size = UDim2.new(1, -40, 0, 38)
	btnRow.Position = UDim2.new(0, 20, 0, btnY)
	btnRow.BackgroundTransparency = 1
	btnRow.Parent = card
	local rowLayout = Instance.new("UIListLayout")
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rowLayout.Padding = UDim.new(0, 8)
	rowLayout.Parent = btnRow
	local count = ks.link and 3 or 2

	local function makeBtn(text, order, primary)
		local B = Instance.new("TextButton")
		B.Size = UDim2.new(1 / count, -(8 * (count - 1)) / count, 1, 0)
		B.LayoutOrder = order
		B.Text = text
		B.Font = Enum.Font.GothamBold
		B.TextSize = 13
		B.AutoButtonColor = false
		B.BorderSizePixel = 0
		B.BackgroundColor3 = primary and pal.acc or pal.bg
		B.TextColor3 = primary and pal.onAcc or pal.text
		B.Parent = btnRow
		corner(B, 9)
		if not primary then plainStroke(B, pal.line, 1) end
		local base = B.BackgroundColor3
		B.MouseEnter:Connect(function()
			smoothTween(B, {BackgroundColor3 = primary and base:Lerp(Color3.new(1, 1, 1), 0.15) or base:Lerp(pal.acc, 0.2)}, 0.12)
		end)
		B.MouseLeave:Connect(function() smoothTween(B, {BackgroundColor3 = base}, 0.12) end)
		return B
	end

	local cancelBtn = makeBtn("Cancel", 1, false)
	local linkBtn = ks.link and makeBtn("Get Key", 2, false) or nil
	local verifyBtn = makeBtn("Verify", 3, true)

	local function finish(res)
		if done then return end
		result = res
		done = true
		smoothTween(overlay, {BackgroundTransparency = 1}, 0.2)
		smoothTween(card, {GroupTransparency = 1}, 0.2)
		task.delay(0.3, function() pcall(function() gui:Destroy() end) end)
	end

	local function shake()
		task.spawn(function()
			for i = 1, 6 do
				if not card.Parent then return end
				card.Position = UDim2.new(0.5, (i % 2 == 0 and 7 or -7), mobile and 0.4 or 0.5, 0)
				task.wait(0.04)
			end
			if card.Parent then card.Position = UDim2.new(0.5, 0, mobile and 0.4 or 0.5, 0) end
		end)
	end

	local function submit()
		if busy or done then return end
		if trimStr(box.Text) == "" then
			setStatus("Please enter your key.", pal.red)
			return
		end
		busy = true
		verifyBtn.Text = "Checking..."
		local ok, msg = checkKey(ks, box.Text)
		busy = false
		verifyBtn.Text = "Verify"
		if done then return end
		if ok then
			keyText = trimStr(box.Text)
			setStatus("Key accepted!", pal.ok)
			task.delay(0.45, function() finish(true) end)
		else
			attempts += 1
			if ks.maxAttempts > 0 and attempts >= ks.maxAttempts then
				setStatus("Too many attempts.", pal.red)
				task.delay(0.8, function() finish(false) end)
			else
				setStatus(msg or ("Invalid key. (attempt " .. attempts .. ")"), pal.red)
				shake()
			end
		end
	end

	verifyBtn.MouseButton1Click:Connect(submit)
	box.FocusLost:Connect(function(enter) if enter then submit() end end)
	cancelBtn.MouseButton1Click:Connect(function() finish(false) end)
	if linkBtn then
		linkBtn.MouseButton1Click:Connect(function()
			local copied = false
			if type(setclipboard) == "function" then
				copied = pcall(setclipboard, ks.link)
			end
			setStatus(copied and "Link copied to clipboard." or ks.link, pal.ok)
		end)
	end

	repeat task.wait(0.1) until done or not gui.Parent
	return result, keyText
end

-- ------------------------------------------------------------- splash screen
local function createSplash(title, subtitle, iconId)
	local pal = gatePalette()
	local gui = Instance.new("ScreenGui")
	gui.Name = "HubGuiSplash"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 999
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = CoreGui

	local overlay = Instance.new("Frame")
	overlay.Size = UDim2.new(1, 0, 1, 0)
	overlay.BackgroundColor3 = Color3.new(0, 0, 0)
	overlay.BackgroundTransparency = 1
	overlay.BorderSizePixel = 0
	overlay.Active = true
	overlay.Parent = gui
	smoothTween(overlay, {BackgroundTransparency = 0.45}, 0.3)

	local card = Instance.new("CanvasGroup")
	card.Size = UDim2.new(0, 320, 0, 176)
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.new(0.5, 0, 0.5, 0)
	card.BackgroundColor3 = pal.panel
	card.BorderSizePixel = 0
	card.GroupTransparency = 1
	card.Parent = overlay
	corner(card, 16)
	plainStroke(card, pal.line, 1)
	local scale = Instance.new("UIScale")
	scale.Scale = 0.9
	scale.Parent = card
	TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
	smoothTween(card, {GroupTransparency = 0}, 0.3)

	local topLine = Instance.new("Frame")
	topLine.Size = UDim2.new(1, 0, 0, 3)
	topLine.BackgroundColor3 = Color3.new(1, 1, 1)
	topLine.BorderSizePixel = 0
	topLine.Parent = card
	local tg = Instance.new("UIGradient")
	tg.Color = ColorSequence.new(pal.acc, pal.acc2)
	tg.Parent = topLine

	local icon = Instance.new("ImageLabel")
	icon.Size = UDim2.new(0, 44, 0, 44)
	icon.Position = UDim2.new(0.5, 0, 0, 22)
	icon.AnchorPoint = Vector2.new(0.5, 0)
	icon.BackgroundTransparency = 1
	icon.Image = "rbxassetid://" .. tostring(iconId or "10723434711")
	if not iconId then icon.ImageColor3 = pal.acc end
	icon.ScaleType = Enum.ScaleType.Fit
	icon.Parent = card
	TweenService:Create(icon, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{Size = UDim2.new(0, 50, 0, 50)}):Play()

	plainLabel(card, {
		Size = UDim2.new(1, -32, 0, 26), Position = UDim2.new(0, 16, 0, 78), Text = title,
		Font = Enum.Font.GothamBold, TextSize = 20, TextTruncate = Enum.TextTruncate.AtEnd,
	}, pal.text)
	plainLabel(card, {
		Size = UDim2.new(1, -32, 0, 16), Position = UDim2.new(0, 16, 0, 106), Text = subtitle,
		Font = Enum.Font.Gotham, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd,
	}, pal.dim)

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -48, 0, 6)
	track.Position = UDim2.new(0, 24, 0, 134)
	track.BackgroundColor3 = pal.line
	track.BorderSizePixel = 0
	track.Parent = card
	corner(track, 3)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.new(1, 1, 1)
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, 3)
	local fg = Instance.new("UIGradient")
	fg.Color = ColorSequence.new(pal.acc, pal.acc2)
	fg.Parent = fill

	local statusLbl = plainLabel(card, {
		Size = UDim2.new(1, -32, 0, 14), Position = UDim2.new(0, 16, 0, 148), Text = "Initializing...",
		Font = Enum.Font.Code, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd,
	}, pal.dim)

	local sp = {gui = gui, custom = false}
	function sp.SetStatus(text) statusLbl.Text = tostring(text) end
	function sp.SetProgress(p, dur)
		TweenService:Create(fill, TweenInfo.new(dur or 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{Size = UDim2.new(math.clamp(p, 0, 1), 0, 1, 0)}):Play()
	end
	function sp.Close()
		smoothTween(card, {GroupTransparency = 1}, 0.3)
		smoothTween(overlay, {BackgroundTransparency = 1}, 0.3)
		TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Scale = 1.05}):Play()
		task.delay(0.35, function() pcall(function() gui:Destroy() end) end)
	end
	function sp.Destroy() pcall(function() gui:Destroy() end) end
	return sp
end

-- ------------------------------------------------------- window tools install
local function installTools(obj)
	if not obj._toolsWrapped then
		obj._toolsWrapped = true
		local origLauncher, origShow = obj._updateLauncher, obj._showWindow
		obj._updateLauncher = function(self, ...)
			origLauncher(self, ...)
			self:_syncToggleVis()
		end
		obj._showWindow = function(self, ...)
			origShow(self, ...)
			task.delay(0.5, function()
				if self.Shadow and self.Shadow.Parent and self.Shadow.Visible and (self._wopts or {}).clamp ~= false then
					self:_applyClamp(true)
					self:_fitNotifHolder()
				end
			end)
		end
	end
	obj:_initWindowTools()
end

-- Settings tab entries for the window tools (placed in the Settings tab).
local function buildToolSettings(obj, wopts, ks)
	obj:CreateSettingsToggle({
		Name = "Snap to Edges",
		Description = "Window sticks to screen edges and center while dragging",
		CurrentValue = wopts.snap,
		Flag = "_SnapEdges",
		Callback = function(v) wopts.snap = v and true or false end,
	})
	obj:CreateSettingsSlider({
		Name = "Snap Distance",
		Description = "How close to an edge before snapping",
		Range = {4, 40},
		Increment = 1,
		CurrentValue = wopts.snapDist,
		Suffix = " px",
		Flag = "_SnapDistance",
		Callback = function(v) wopts.snapDist = v end,
	})
	obj:CreateSettingsToggle({
		Name = "Keep Window On Screen",
		Description = "Prevent the window from leaving the visible screen",
		CurrentValue = wopts.clamp,
		Flag = "_ClampWindow",
		Callback = function(v)
			wopts.clamp = v and true or false
			if wopts.clamp then obj:_refit() end
		end,
	})
	obj:CreateSettingsToggle({
		Name = "Mobile Anti-Overlap",
		Description = "Touch devices: fit screen, lift above keyboard, hide launcher while open",
		CurrentValue = wopts.mobileFit,
		Flag = "_MobileFit",
		Callback = function(v)
			wopts.mobileFit = v and true or false
			obj:_syncToggleVis()
			obj:_refit()
		end,
	})
	obj:CreateSettingsToggle({
		Name = "Show Splash Screen",
		Description = "Loading screen on startup (applies next launch)",
		CurrentValue = toBool(obj._savedFlags and obj._savedFlags["_Splash"], true),
		Flag = "_Splash",
		Callback = function() end,
	})
	obj:CreateSettingsButton({
		Name = "Reset Window",
		Description = "Center the window and restore the default size",
		Interact = "Reset",
		Callback = function() obj:ResetWindow() end,
	})
	if ks and ks.saveKey then
		obj:CreateSettingsButton({
			Name = "Forget Saved Key",
			Description = "Ask for the key again on the next launch",
			Interact = "Forget",
			Callback = function()
				if obj._savedFlags then
					obj._savedFlags["_SavedKey"] = nil
					if obj._saveConfig then pcall(function() obj:_saveConfig() end) end
				end
				obj:Notify({Title = "Key", Content = "Saved key removed.", Duration = 2})
			end,
		})
	end
end

local Hub = {}
Hub.__hub = true
Hub.Version = TVersion
Hub.StyleList = {"bulb", "luaCxre", "luzara", "nova", "jh"}

local STYLE_ALIAS = {
	bulb = "bulb", bulbgui = "bulb", default = "bulb",
	luacxre = "luaCxre", luacxregui = "luaCxre", lua = "luaCxre", cxre = "luaCxre",
	luzara = "luzara", luzaragui = "luzara",
	nova = "nova", novagui = "nova",
	jh = "jh", jhgui = "jh",
}

local function resolveStyle(v)
	if type(v) ~= "string" then return "bulb", false end
	local key = string.lower((v:gsub("[^%w]", "")))
	local name = STYLE_ALIAS[key]
	if name then return name, true end
	return "bulb", false
end

local builtStyles = {}
local function getStyle(name)
	local obj = builtStyles[name]
	if not obj then
		obj = Styles[name]()
		builtStyles[name] = obj
	end
	return obj
end

function Hub:Init(config)
	if type(config) == "string" then
		config = {Name = config}
	elseif type(config) ~= "table" then
		config = {}
	end
	local cm = lowerMap(config)
	local requested = cm.style
	if requested == nil then requested = cm.skin end
	if requested == nil then requested = cm.uistyle end
	local name, known = resolveStyle(requested)
	if requested ~= nil and not known then
		warn("[HubGui] Unknown style '" .. tostring(requested) .. "', using 'bulb'. Options: bulb, luaCxre, luzara, nova, jh")
	end
	local prev = rawget(Hub, "_active")
	if prev then
		BulbGui = prev
		pcall(function() prev:Destroy() end)
	end
	pcall(function()
		for _, n in ipairs({"HubGui", "HubGuiSplash", "HubGuiKey"}) do
			local old = CoreGui:FindFirstChild(n)
			if old then old:Destroy() end
		end
	end)

	local token = {}
	Hub._token = token
	Hub._splash = nil

	local obj = getStyle(name)
	BulbGui = obj
	obj._activate()
	Hub._active = obj
	Hub._style = name

	local displayName = tostring(config.Name or cm.name or STYLE_DEFAULT_NAME[name] or "HubGui")
	local ks = normalizeKeySystem(cm.keysystem)

	local wopts = {
		snap = toBool(cm.snaptoedges, true),
		snapDist = math.clamp(toNum(cm.snapdistance, 12), 2, 60),
		clamp = toBool(cm.clampwindow, true),
		mobileFit = toBool(cm.mobileantioverlap, true),
	}
	obj._wopts = wopts
	obj._edgePad = (name == "luzara") and {l = 0, t = 0, r = 8, b = 8} or {l = 12, t = 12, r = 12, b = 12}

	-- The skin builds the window; the "loaded" toast is shown later, after key + splash.
	local cfg = table.clone(config)
	cfg.LoadedNotification = false
	obj._gating = true
	obj:Init(cfg)
	if not obj.Shadow then return Hub end

	local flags = obj._savedFlags or {}
	if flags._SnapEdges ~= nil then wopts.snap = toBool(flags._SnapEdges, wopts.snap) end
	if flags._SnapDistance ~= nil then wopts.snapDist = math.clamp(toNum(flags._SnapDistance, wopts.snapDist), 2, 60) end
	if flags._ClampWindow ~= nil then wopts.clamp = toBool(flags._ClampWindow, wopts.clamp) end
	if flags._MobileFit ~= nil then wopts.mobileFit = toBool(flags._MobileFit, wopts.mobileFit) end

	local startHidden = toBool(cm.starthidden, false)
	obj._toggleWanted = toBool(cm.togglebutton, true)
	if obj.ToggleBtn then obj.ToggleBtn.Visible = false end
	obj.Shadow.Visible = false
	obj._open = false

	installTools(obj)
	buildToolSettings(obj, wopts, ks)

	-- ---------------------------------------------------------------- key gate
	if ks then
		local passed = false
		if ks.saveKey and type(flags._SavedKey) == "string" and flags._SavedKey ~= "" then
			passed = checkKey(ks, flags._SavedKey) == true
		end
		if not passed then
			local ok, keyText = runKeyGate(ks, displayName, config.Icon)
			passed = ok == true
			if Hub._token ~= token then return Hub end
			if passed and ks.saveKey and keyText then
				flags._SavedKey = keyText
				if obj._saveConfig then pcall(function() obj:_saveConfig() end) end
			end
		end
		if not passed then
			pcall(function() obj:Destroy() end)
			Hub._active = nil
			Hub._style = nil
			error("[HubGui] Key verification failed or was cancelled. Script stopped.", 0)
		end
	end
	if Hub._token ~= token then return Hub end

	-- ------------------------------------------------------------ reveal window
	local function reveal()
		if Hub._token ~= token or not obj.Shadow or not obj.Shadow.Parent then return end
		obj._gating = false
		obj:_syncToggleVis()
		if startHidden then
			obj._open = false
			obj:_updateLauncher()
		else
			obj:_showWindow()
		end
		if config.LoadedNotification ~= false then
			obj:_showLoadNotification(config, displayName)
		end
	end

	-- ------------------------------------------------------------------ splash
	local spOpt = cm.splash
	local spMap = type(spOpt) == "table" and lowerMap(spOpt) or {}
	local splashOn = spOpt ~= false and toBool(flags._Splash, true)
	if splashOn then
		local title = tostring(spMap.title or cm.splashtitle or displayName)
		local subtitle = tostring(spMap.subtitle or cm.splashsubtitle or config.Subtitle or "Loading script...")
		local duration = math.clamp(toNum(spMap.duration or cm.splashduration, 2.2), 0.5, 15)
		local icon = spMap.icon or cm.splashicon or config.Icon
		local sp = createSplash(title, subtitle, icon)
		Hub._splash = sp
		task.spawn(function()
			local steps = {"Initializing...", "Loading modules...", "Building interface...", "Almost ready..."}
			sp.SetProgress(0.92, duration * 0.95)
			for _, text in ipairs(steps) do
				if Hub._token ~= token then sp.Destroy() return end
				if not sp.custom then sp.SetStatus(text) end
				task.wait(duration / #steps)
			end
			if Hub._token ~= token then sp.Destroy() return end
			sp.SetProgress(1, 0.2)
			task.wait(0.25)
			sp.Close()
			task.wait(0.2)
			if Hub._splash == sp then Hub._splash = nil end
			reveal()
		end)
	else
		reveal()
	end
	return Hub
end

function Hub:SetSplashStatus(text)
	local sp = rawget(Hub, "_splash")
	if sp and sp.gui and sp.gui.Parent then
		sp.custom = true
		sp.SetStatus(text)
		return true
	end
	return false
end

function Hub:GetStyle() return rawget(Hub, "_style") end
function Hub:GetStyles() return table.clone(Hub.StyleList) end

setmetatable(Hub, {
	__index = function(_, k)
		if type(k) == "string" and string.lower(k) == "init" then return Hub.Init end
		local a = rawget(Hub, "_active")
		if not a then
			if type(k) == "string" then
				local l = string.lower(k)
				if string.sub(l, 1, 6) == "create" or string.sub(l, 1, 3) == "add" or l == "notify" then
					return function()
						warn("[HubGui] Call Hub:Init({...}) first")
						return Null, Null, Null, Null
					end
				end
			end
			return nil
		end
		local v = a[k]
		if type(v) == "function" then
			return function(self, ...)
				if self == Hub then return v(a, ...) end
				return v(self, ...)
			end
		end
		return v
	end,
})

return Hub