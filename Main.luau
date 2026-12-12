local errorcount = 0
local function serv(servName:string)
    return game:GetService(servName)
end
local connections = {}
local Players = serv("Players")
local LocalPlayer = Players.LocalPlayer
local GuiService = serv("GuiService")
local LogService = serv("LogService")

local function nofunc()end
local wait = task.wait
local rand = math.random

if not isfolder("materialicons") then makefolder("materialicons") end
local function getmaterialicon(iconName:string)
    local succeed, result = pcall(function()
        if isfile(`materialicons/{iconName}.png`) then return getcustomasset(`materialicons/{iconName}.png`) end
         local iconContent = game:HttpGet(`https://wsrv.nl/?url=api.iconify.design%2Fmaterial-symbols%2F{iconName}.svg%3Fcolor%3D%2523ffffff%26width%3D48%26height%3D48&output=png&w=48&h=48&fit=contain`)
        writefile(`materialicons/{iconName}.png`, iconContent)
        return getcustomasset(`materialicons/{iconName}.png`)
    end)
    if not succeed then
        warn(`Failed to load Material Symbol {iconName}: Error {result}`)
        errorcount += 1
        return getmaterialicon("broken-image")
    end
    return result
end

--local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
local WindUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"
))() --dev build apparently

local Window = WindUI:CreateWindow({
    Title = "KorUtils", -- window title
    Author = "Build in the middle of development - not meant for public use",
    Icon = getmaterialicon("handyman"), -- lucide icon or "rbxassetid://" or URL. optional
    Folder = "korutils", -- folder to save keys and images
    
    Size = UDim2.fromOffset(580, 460), -- window size
    MinSize = Vector2.new(560, 350), -- minimal window size
    MaxSize = Vector2.new(850, 560), -- maximum window size
    Transparent = true, -- window transparency
    Theme = "Amber", -- library theme
    Resizable = true, -- the ability to rezize window
    SideBarWidth = 200, -- sidebar (tabs) width
    HideSearchBar = true, -- hide search bar
    ScrollBarEnabled = false, -- scrollbars that are located to the right of the scroll frame
    Acrylic = true,
    
    User = { -- user information located at the bottom left
        Enabled = true, -- can be toggled with Window.User:Enable() or Window.User:Disable()
        Anonymous = false, -- can be toggled with Window.User:SetAnonymous(true) --(true or false)
    },
    
})

Window:CreateTopbarButton(
    "customminimize",
    getmaterialicon("minimize"),
    function()
        Window:Toggle()
    end,
    98
)
Window:CreateTopbarButton(
    "customfullscreen",
    getmaterialicon("fullscreen"),
    function()
        Window:ToggleFullscreen()
    end,
    99
)
Window:CreateTopbarButton(
    "customclose",
    getmaterialicon("power-off"),
    function()
        Window:Destroy()
    end,
    100
)
Window:DisableTopbarButtons({
    "Close",
    "Minimize",
    "Fullscreen"
})

WindUI:SetFont("rbxassetid://12187368625")

local function updateWindowTransparency()
    Window:SetBackgroundTransparency(0.15*GuiService.PreferredTransparency)
end
updateWindowTransparency()
table.insert(connections, GuiService:GetPropertyChangedSignal("PreferredTransparency"):Connect(updateWindowTransparency))

local ErrorTag = Window:Tag({
    Title = "Init",
    Icon = getmaterialicon("running-with-errors")
})
local function updateErrorTag()
    ErrorTag:SetTitle("Checking error count...")
    ErrorTag:SetColor(Color3.fromHex("#ff8000"))
    wait(0.2)
    ErrorTag:SetTitle(`{if errorcount == 0 then "No" else errorcount} error{if errorcount == 1 then "" else "s"} found at runtime`)
    ErrorTag:SetColor(Color3.fromHex(if errorcount == 0 then "#125200" else "#ff3e3e"))
end
updateErrorTag()

local ConfigSection  = Window:Section({
    Title = "Configuration", -- title. required
    Icon = getmaterialicon("tune"), -- icon. optional
    Opened = true, -- whether the section is opened. optional
})
local InfoTab = ConfigSection:Tab({
    Title = "General",
    Desc = "Configuration and info", -- optional
    Icon = getmaterialicon("settings"),
    IconThemed = true, -- use theme colors. optional
    ShowTabTitle = true, -- show title inside tab. optional
    Border = false, -- add border around tab. optional
})
InfoTab:Paragraph({
    Title = "KorUtil",
    Desc = `A QOL script aiming to provide helpful utilities in game without providing overkill unfair advantages.\nWindUI Version: {WindUI.Version}\nVersion: ???`,
    Image = getmaterialicon("info"),
    IconThemed = true,
    ImageSize = 24,
})
InfoTab:Paragraph({
    Title = "Our Policy",
    Image = getmaterialicon("policy"),
    ImageSize = 24,
    Color = Color3.fromHex("#0000FF"),
    Desc = "If something not marked as bannable gets you banned, we'll add a warning. If it's something to do with your executor that causes the ban, we'll add a warning for that executor."
})
InfoTab:Button({
    Title = "Center Window",
    Icon = getmaterialicon("picture-in-picture-center"),
    Callback = function()
        Window:SetToTheCenter()
    end
})
local ToggleKeybind = InfoTab:Keybind({
    Title = "UI Toggle",
    Desc = "Hides/shows the UI on this key press", 
    Value = Enum.KeyCode.F3,
    Callback = function(key)
        local keybind = Enum.KeyCode[key]
        if keybind ~= nil then
            Window:SetToggleKey(keybind)
        else
                ToggleKeybind:Set(Enum.KeyCode.F3)
                Window:SetToggleKey(Enum.KeyCode.F3)
                WindUI:Notify({
                Title = "Invalid Toggle Key",
                Content = `Please enter a valid Enum.KeyCode.`,
                Icon = getmaterialicon("keyboard-off"),
                Duration = 3,
            })
        end
    end
})
local ThemeTab = ConfigSection:Tab({
    Title = "Personalization",
    Desc = "Customization", -- optional
    Icon = getmaterialicon("palette"),
    IconThemed = true, -- use theme colors. optional
    ShowTabTitle = true, -- show title inside tab. optional
    Border = false, -- add border around tab. optional
})
ThemeTab:Dropdown({
    Title = "Theme",
    Icon = getmaterialicon("colors"),
    IconThemed = true,
    Value = "Amber",
    Values = {
        "Dark",
        "Light",
        "Rose",
        "Plant",
        "Red",
        "Indigo",
        "Sky",
        "Violet",
        "Amber",
        "Emerald",
        "Midnight",
        "Crimson",
        "Monokai Pro",
        "Cotton Candy",
        "Mellowsi",
        "Rainbow",
    },
    Callback = function(selected)
        WindUI:SetTheme(selected:gsub(" ", ""))
        WindUI:Notify({
            Title = "Applied Theme",
            Content = `Applied theme {selected}.`,
            Icon = if selected == "Light" then getmaterialicon("light-mode")
                elseif selected == "Dark" then getmaterialicon("dark-mode")
                else getmaterialicon("palette"),
            Duration = 3
        })
    end
})
local FontDropdown = nil
FontDropdown = ThemeTab:Dropdown({
    Title = "Font",
    LockedTitle = "Cooldown to prevent bugs",
    Values = {
        {
            Title = '<font family="rbxassetid://12187368625">Roboto Slab</font>',
            Desc = "Script default",
            AssetId = "rbxassetid://12187368625"
        },
        {
            Title = '<font family="rbxassetid://16658221428">Builder Sans</font>',
            Desc = "Roblox brand font",
            AssetId = "rbxassetid://16658221428"
        },
        {
            Title = '<font family="rbxassetid://12187365364">Inter</font>',
            Desc = "WindUI default",
            AssetId = "rbxassetid://12187365364"
        },
        {
            Title = '<font family="SourceSansPro">Source Sans Pro</font>',
            Desc = "Roblox default",
            AssetId = "SourceSansPro"
        },
    },
    Value = {
            Title = '<font family="rbxassetid://12187368625">Roboto Slab</font>',
            Desc = "Script default",
            AssetId = "rbxassetid://12187368625"
        },
    Callback = function(value)
        WindUI:SetFont(value.AssetId)
        FontDropdown:Lock()
        wait(5)
        FontDropdown:Unlock()
    end
})
local ThemeTab = ConfigSection:Tab({
    Title = "Script Search",
    Desc = "Search for scripts from a selected provider", -- optional
    Icon = getmaterialicon("search"),
    IconThemed = true, -- use theme colors. optional
    ShowTabTitle = true, -- show title inside tab. optional
    Border = false, -- add border around tab. optional
})
local InfYieldButton = nil
InfYieldButton = SearchTab:Button({
    Title = "Infinite Yield",
    LockedTitle = "Loading",
    Icon = if (isfolder("infiniteyield") and isfolder("infiniteyield/assets") and isfile("infiniteyield/assets/logo.png")) then getcustomasset("infiniteyield/assets/logo.png") else getmaterialicon("code"), --get icon from inf yield's own asset folder but fallback if asset doesnt exist (most likely cause infinite yield hasnt been ran before)
    Callback = function()
        InfYieldButton:Lock()
        wait(); wait()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
        InfYieldButton:Unlock()
    end
})
SearchTab:Divider()
SearchTab:Button({
    Title = "Add Favorite",
    Icon = getmaterialicon("bookmark-add"),
    Callback = nofunc,
    Locked = true,
    LockedTitle = "Quick access scripts are planned to be added"
})
SearchTab:Button({
    Title = "View Favorites",
    Icon = getmaterialicon("bookmark"),
    Callback = nofunc,
    Locked = true,
    LockedTitle = ""
})
SearchTab:Divider()
local ScriptProviderDropdown = SearchTab:Dropdown({
    Title = "Provider",
    Values = {
        {
            Title = "Scriptblox",
            Desc = "Default and usually the best",
        },
        {
            Title = "Copy link",
            Desc = "Copy the file link",
            Icon = "copy",
            Callback = function()
                print("Clicked 'Copy link'")
            end
        },
        {
            Title = "Edit file",
            Desc = "Allows you to edit the file",
            Icon = "file-pen",
            Callback = function()
                print("Clicked 'Edit file'")
            end
        },
        {
            Type = "Divider",
        },
        {
            Title = "Delete file",
            Desc = "Permanently delete the file",
            Icon = "trash",
            Callback = function()
                print("Clicked 'Delete file'")
            end
        },
    }
})
local searchquery = ""
SearchTab:Input({
    Title = "Query",
    Icon = getmaterialicon("search"),
    Callback = function(text)
        searchquery = text
    end
})
SearchTab:Button({
    Title = "Search",
    Icon = getmaterialicon("search-insights"),
    Callback = function()
        print("search clicked")
    end
})
local LogsTab = ConfigSection:Tab({
    Title = "Console",
    Desc = "Console logs", -- optional
    Icon = getmaterialicon("terminal"),
    IconThemed = true, -- use theme colors. optional
    ShowTabTitle = true, -- show title inside tab. optional
    Border = false, -- add border around tab. optional
})
local Logs = {}
local EmptyLogsMessage = "Nothing here but a completely clean log. If you're expecting something, check if your freezing is on."
local RobloxLogsSection = LogsTab:Section({
    Title = "Roblox Logs",
    Icon = "rbxassetid://10086464520",
    IconThemed = true
})
local FreezeRobloxLogs = LogsTab:Toggle({
    Title = "Freeze Logging"
})
local RobloxConsoleLogs = nil
RobloxLogsSection:Button({
    Title = "Clear Log",
    Icon = getmaterialicon("clear-all"),
    Callback = function()
        RobloxConsoleLogs:SetCode(EmptyLogsMessage)
    end
})
RobloxLogsSection:Button({
    Title = "Save Log",
    Icon = getmaterialicon("file-save"),
    Callback = function()
        
    end
})
RobloxConsoleLogs = LogsTab:Code({
    Title = "Roblox Console Output",
    Code = EmptyLogsMessage,
    CodeSize = 18, 
    CanCopied = true,
    CodeTheme = { -- this is catpuccini mocha theme
        numbers = Color3.fromHex("#FAB387"),
        boolean = Color3.fromHex("#FAB387"),
        operator = Color3.fromHex("#94E2D5"),
        lua = Color3.fromHex("#CBA6F7"),
        rbx = Color3.fromHex("#F38BA8"), -- def
        str = Color3.fromHex("#A6E3A1"),
        comment = Color3.fromHex("#9399B2"),
        null = Color3.fromHex("#F38BA8"), -- nil
        call = Color3.fromHex("#89B4FA"),
        self_call = Color3.fromHex("#89B4FA"),
        local_property = Color3.fromHex("#CBA6F7"),
    },
})
local function InterperetLog(message, messageType, timestamp)
    local InterperetedText = `[{os.date("%H:%M:%S", timestamp)} - {messageType.Name}] {message}` --timestamp is nil if through messageout so its safe either way
    return InterperetedText
end

Window:Divider()

