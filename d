--[[
    AuraUI - A clean, simple Roblox UI Library
    Version: 1.0.0
    
    Usage:
        local AuraUI = loadstring(game:HttpGet("..."))() -- or require if in Studio
        local Window = AuraUI:CreateWindow({ Title = "My GUI", Subtitle = "v1.0" })
        local Tab = Window:AddTab("Main")
        Tab:AddButton({ Text = "Click Me", Callback = function() print("clicked!") end })
]]

local AuraUI = {}
AuraUI.__index = AuraUI

-- ─────────────────────────────────────────────────────────────
-- THEME
-- ─────────────────────────────────────────────────────────────
local Theme = {
    Background    = Color3.fromRGB(15, 15, 20),
    Surface       = Color3.fromRGB(22, 22, 30),
    SurfaceAlt    = Color3.fromRGB(28, 28, 38),
    Border        = Color3.fromRGB(40, 40, 55),
    Accent        = Color3.fromRGB(100, 140, 255),
    AccentDark    = Color3.fromRGB(65, 100, 210),
    TextPrimary   = Color3.fromRGB(230, 230, 240),
    TextSecondary = Color3.fromRGB(140, 140, 160),
    TextMuted     = Color3.fromRGB(80, 80, 100),
    Success       = Color3.fromRGB(80, 200, 130),
    Warning       = Color3.fromRGB(255, 180, 60),
    Danger        = Color3.fromRGB(255, 80, 80),
    ToggleOff     = Color3.fromRGB(50, 50, 65),
    ToggleOn      = Color3.fromRGB(100, 140, 255),
    SliderFill    = Color3.fromRGB(100, 140, 255),
    SliderTrack   = Color3.fromRGB(35, 35, 50),
    Notification  = Color3.fromRGB(25, 25, 35),
}

-- ─────────────────────────────────────────────────────────────
-- SERVICES
-- ─────────────────────────────────────────────────────────────
local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")

local LocalPlayer      = Players.LocalPlayer
local PlayerGui        = LocalPlayer:WaitForChild("PlayerGui")

-- ─────────────────────────────────────────────────────────────
-- UTILITY
-- ─────────────────────────────────────────────────────────────
local function Tween(obj, props, duration, style, dir)
    style    = style or Enum.EasingStyle.Quart
    dir      = dir or Enum.EasingDirection.Out
    duration = duration or 0.2
    local info = TweenInfo.new(duration, style, dir)
    TweenService:Create(obj, info, props):Play()
end

local function Make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    if parent then obj.Parent = parent end
    return obj
end

local function MakePadding(parent, top, right, bottom, left)
    local p = Instance.new("UIPadding")
    p.PaddingTop    = UDim.new(0, top    or 0)
    p.PaddingRight  = UDim.new(0, right  or 0)
    p.PaddingBottom = UDim.new(0, bottom or 0)
    p.PaddingLeft   = UDim.new(0, left   or 0)
    p.Parent = parent
    return p
end

local function MakeCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = parent
    return c
end

local function MakeStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color     = color or Theme.Border
    s.Thickness = thickness or 1
    s.Parent    = parent
    return s
end

-- ─────────────────────────────────────────────────────────────
-- DRAG LOGIC
-- ─────────────────────────────────────────────────────────────
local function MakeDraggable(frame, handle)
    handle = handle or frame
    local dragging, dragInput, dragStart, startPos

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            dragStart = input.Position
            startPos  = frame.Position
        end
    end)

    handle.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- ─────────────────────────────────────────────────────────────
-- NOTIFICATION SYSTEM
-- ─────────────────────────────────────────────────────────────
local NotifHolder

local function EnsureNotifHolder()
    if NotifHolder and NotifHolder.Parent then return end
    local sg = Make("ScreenGui", {
        Name           = "AuraUI_Notifications",
        ResetOnSpawn   = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, PlayerGui)

    NotifHolder = Make("Frame", {
        Name            = "Holder",
        Size            = UDim2.new(0, 280, 1, 0),
        Position        = UDim2.new(1, -296, 0, 0),
        BackgroundTransparency = 1,
        AnchorPoint     = Vector2.new(0, 0),
    }, sg)

    Make("UIListLayout", {
        SortOrder       = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        Padding         = UDim.new(0, 8),
    }, NotifHolder)

    MakePadding(NotifHolder, 12, 0, 12, 0)
end

function AuraUI:Notify(options)
    options = options or {}
    local title    = options.Title    or "Notification"
    local desc     = options.Desc     or ""
    local duration = options.Duration or 3
    local ntype    = options.Type     or "info" -- info, success, warning, error

    EnsureNotifHolder()

    local accentColor = Theme.Accent
    if ntype == "success" then accentColor = Theme.Success
    elseif ntype == "warning" then accentColor = Theme.Warning
    elseif ntype == "error"   then accentColor = Theme.Danger end

    local card = Make("Frame", {
        Name            = "Notification",
        Size            = UDim2.new(1, 0, 0, 70),
        BackgroundColor3 = Theme.Notification,
        ClipsDescendants = true,
    }, NotifHolder)
    MakeCorner(card, 8)
    MakeStroke(card, Theme.Border)

    -- left accent bar
    Make("Frame", {
        Size             = UDim2.new(0, 3, 1, 0),
        BackgroundColor3 = accentColor,
        BorderSizePixel  = 0,
    }, card)
    MakeCorner(card, 0) -- reset for bar

    local content = Make("Frame", {
        Size            = UDim2.new(1, -12, 1, 0),
        Position        = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
    }, card)

    Make("TextLabel", {
        Text      = title,
        Font      = Enum.Font.GothamBold,
        TextSize  = 13,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size      = UDim2.new(1, 0, 0, 20),
        Position  = UDim2.new(0, 0, 0, 10),
        BackgroundTransparency = 1,
    }, content)

    Make("TextLabel", {
        Text      = desc,
        Font      = Enum.Font.Gotham,
        TextSize  = 11,
        TextColor3 = Theme.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Size      = UDim2.new(1, -8, 0, 28),
        Position  = UDim2.new(0, 0, 0, 32),
        BackgroundTransparency = 1,
    }, content)

    -- progress bar
    local progBg = Make("Frame", {
        Size            = UDim2.new(1, 0, 0, 2),
        Position        = UDim2.new(0, 0, 1, -2),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
    }, card)

    local prog = Make("Frame", {
        Size            = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = accentColor,
        BorderSizePixel = 0,
    }, progBg)

    -- animate in
    card.Position = UDim2.new(1, 10, 0, 0)
    Tween(card, { Position = UDim2.new(0, 0, 0, 0) }, 0.3)

    -- progress drain
    Tween(prog, { Size = UDim2.new(0, 0, 1, 0) }, duration, Enum.EasingStyle.Linear)

    task.delay(duration, function()
        Tween(card, { Position = UDim2.new(1, 10, 0, 0) }, 0.3)
        task.delay(0.35, function()
            card:Destroy()
        end)
    end)
end

-- ─────────────────────────────────────────────────────────────
-- WINDOW
-- ─────────────────────────────────────────────────────────────
function AuraUI:CreateWindow(options)
    options = options or {}
    local title    = options.Title    or "AuraUI"
    local subtitle = options.Subtitle or ""
    local size     = options.Size     or UDim2.new(0, 520, 0, 380)

    local ScreenGui = Make("ScreenGui", {
        Name           = "AuraUI_" .. title,
        ResetOnSpawn   = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, PlayerGui)

    -- main window frame
    local Window = Make("Frame", {
        Name            = "Window",
        Size            = size,
        Position        = UDim2.new(0.5, -260, 0.5, -190),
        BackgroundColor3 = Theme.Background,
        ClipsDescendants = false,
    }, ScreenGui)
    MakeCorner(Window, 10)
    MakeStroke(Window, Theme.Border, 1)

    -- drop shadow (layered frames)
    for i = 1, 3 do
        Make("Frame", {
            Size            = UDim2.new(1, i*4, 1, i*4),
            Position        = UDim2.new(0, -i*2, 0, i*2),
            BackgroundColor3 = Color3.fromRGB(0,0,0),
            BackgroundTransparency = 0.85 + (i * 0.04),
            ZIndex          = 0,
            BorderSizePixel = 0,
        }, Window)
        MakeCorner(Window, 12)
    end

    -- titlebar
    local TitleBar = Make("Frame", {
        Name            = "TitleBar",
        Size            = UDim2.new(1, 0, 0, 48),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
    }, Window)
    MakeCorner(TitleBar, 10)

    -- bottom fill so corners only show on top
    Make("Frame", {
        Size            = UDim2.new(1, 0, 0, 10),
        Position        = UDim2.new(0, 0, 1, -10),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
    }, TitleBar)

    MakePadding(TitleBar, 0, 12, 0, 14)

    Make("TextLabel", {
        Text      = title,
        Font      = Enum.Font.GothamBold,
        TextSize  = 15,
        TextColor3 = Theme.TextPrimary,
        TextXAlignment = Enum.TextXAlignment.Left,
        Size      = UDim2.new(0.5, 0, 0, 20),
        Position  = UDim2.new(0, 0, 0, 8),
        BackgroundTransparency = 1,
    }, TitleBar)

    if subtitle ~= "" then
        Make("TextLabel", {
            Text      = subtitle,
            Font      = Enum.Font.Gotham,
            TextSize  = 11,
            TextColor3 = Theme.TextMuted,
            TextXAlignment = Enum.TextXAlignment.Left,
            Size      = UDim2.new(0.5, 0, 0, 14),
            Position  = UDim2.new(0, 0, 0, 28),
            BackgroundTransparency = 1,
        }, TitleBar)
    end

    -- close button
    local CloseBtn = Make("TextButton", {
        Text      = "✕",
        Font      = Enum.Font.GothamBold,
        TextSize  = 12,
        TextColor3 = Theme.TextSecondary,
        Size      = UDim2.new(0, 26, 0, 26),
        Position  = UDim2.new(1, -26, 0.5, -13),
        BackgroundColor3 = Theme.SurfaceAlt,
        AnchorPoint = Vector2.new(0, 0),
    }, TitleBar)
    MakeCorner(CloseBtn, 6)

    CloseBtn.MouseEnter:Connect(function()
        Tween(CloseBtn, { BackgroundColor3 = Theme.Danger, TextColor3 = Color3.fromRGB(255,255,255) }, 0.15)
    end)
    CloseBtn.MouseLeave:Connect(function()
        Tween(CloseBtn, { BackgroundColor3 = Theme.SurfaceAlt, TextColor3 = Theme.TextSecondary }, 0.15)
    end)
    CloseBtn.MouseButton1Click:Connect(function()
        Tween(Window, { Size = UDim2.new(0, size.X.Offset, 0, 0), Position = UDim2.new(
            Window.Position.X.Scale, Window.Position.X.Offset,
            Window.Position.Y.Scale, Window.Position.Y.Offset + size.Y.Offset / 2
        ) }, 0.25)
        task.delay(0.28, function() ScreenGui:Destroy() end)
    end)

    -- minimize button
    local MinBtn = Make("TextButton", {
        Text      = "─",
        Font      = Enum.Font.GothamBold,
        TextSize  = 12,
        TextColor3 = Theme.TextSecondary,
        Size      = UDim2.new(0, 26, 0, 26),
        Position  = UDim2.new(1, -58, 0.5, -13),
        BackgroundColor3 = Theme.SurfaceAlt,
    }, TitleBar)
    MakeCorner(MinBtn, 6)

    local minimized = false
    local contentFrame -- defined below

    MinBtn.MouseEnter:Connect(function()
        Tween(MinBtn, { BackgroundColor3 = Theme.AccentDark, TextColor3 = Theme.TextPrimary }, 0.15)
    end)
    MinBtn.MouseLeave:Connect(function()
        Tween(MinBtn, { BackgroundColor3 = Theme.SurfaceAlt, TextColor3 = Theme.TextSecondary }, 0.15)
    end)
    MinBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        if minimized then
            Tween(Window, { Size = UDim2.new(0, size.X.Offset, 0, 48) }, 0.25)
        else
            Tween(Window, { Size = size }, 0.25)
        end
    end)

    MakeDraggable(Window, TitleBar)

    -- tab bar
    local TabBar = Make("Frame", {
        Name            = "TabBar",
        Size            = UDim2.new(0, 120, 1, -48),
        Position        = UDim2.new(0, 0, 0, 48),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, Window)

    -- divider line
    Make("Frame", {
        Size            = UDim2.new(0, 1, 1, 0),
        Position        = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
    }, TabBar)

    local TabList = Make("Frame", {
        Size            = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
    }, TabBar)
    Make("UIListLayout", {
        SortOrder  = Enum.SortOrder.LayoutOrder,
        Padding    = UDim.new(0, 4),
    }, TabList)
    MakePadding(TabList, 8, 8, 8, 8)

    -- content area
    contentFrame = Make("Frame", {
        Name            = "Content",
        Size            = UDim2.new(1, -120, 1, -48),
        Position        = UDim2.new(0, 120, 0, 48),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, Window)

    -- Window object
    local WindowObj = {}
    local tabs = {}
    local activeTab = nil

    function WindowObj:AddTab(name)
        local tabPage = Make("ScrollingFrame", {
            Name            = name,
            Size            = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.Border,
            CanvasSize      = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible         = false,
            BorderSizePixel = 0,
        }, contentFrame)

        local itemList = Make("Frame", {
            Size            = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            AutomaticSize   = Enum.AutomaticSize.Y,
        }, tabPage)
        Make("UIListLayout", {
            SortOrder  = Enum.SortOrder.LayoutOrder,
            Padding    = UDim.new(0, 6),
        }, itemList)
        MakePadding(itemList, 10, 12, 10, 12)

        -- tab button
        local tabBtn = Make("TextButton", {
            Text      = name,
            Font      = Enum.Font.GothamSemibold,
            TextSize  = 12,
            TextColor3 = Theme.TextMuted,
            Size      = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = Color3.fromRGB(0,0,0),
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, TabList)
        MakeCorner(tabBtn, 6)
        MakePadding(tabBtn, 0, 0, 0, 10)

        local indicator = Make("Frame", {
            Size            = UDim2.new(0, 2, 0.6, 0),
            Position        = UDim2.new(0, 0, 0.2, 0),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, tabBtn)
        MakeCorner(indicator, 2)

        local function Activate()
            if activeTab then
                activeTab.page.Visible = false
                Tween(activeTab.btn, { TextColor3 = Theme.TextMuted, BackgroundTransparency = 1 }, 0.15)
                Tween(activeTab.ind, { BackgroundTransparency = 1 }, 0.15)
            end
            tabPage.Visible = true
            Tween(tabBtn, { TextColor3 = Theme.TextPrimary, BackgroundTransparency = 0.85 }, 0.15)
            Tween(indicator, { BackgroundTransparency = 0 }, 0.15)
            activeTab = { page = tabPage, btn = tabBtn, ind = indicator }
        end

        tabBtn.MouseButton1Click:Connect(Activate)

        if #tabs == 0 then
            task.defer(Activate)
        end

        table.insert(tabs, { page = tabPage, btn = tabBtn, ind = indicator })

        -- ── Tab API ──────────────────────────────────────────────────
        local Tab = {}

        -- helper: base item container
        local function MakeItem(height)
            local f = Make("Frame", {
                Size            = UDim2.new(1, 0, 0, height),
                BackgroundColor3 = Theme.SurfaceAlt,
                BorderSizePixel = 0,
            }, itemList)
            MakeCorner(f, 6)
            MakeStroke(f, Theme.Border)
            return f
        end

        -- ── LABEL / SECTION ──────────────────────────────────────────
        function Tab:AddSection(text)
            local f = Make("Frame", {
                Size            = UDim2.new(1, 0, 0, 24),
                BackgroundTransparency = 1,
            }, itemList)

            Make("TextLabel", {
                Text      = string.upper(text),
                Font      = Enum.Font.GothamBold,
                TextSize  = 10,
                TextColor3 = Theme.TextMuted,
                TextXAlignment = Enum.TextXAlignment.Left,
                Size      = UDim2.new(1, -4, 1, 0),
                Position  = UDim2.new(0, 4, 0, 0),
                BackgroundTransparency = 1,
            }, f)

            Make("Frame", {
                Size            = UDim2.new(1, -4, 0, 1),
                Position        = UDim2.new(0, 4, 1, -1),
                BackgroundColor3 = Theme.Border,
                BorderSizePixel = 0,
            }, f)
        end

        function Tab:AddLabel(text)
            local f = MakeItem(34)
            MakePadding(f, 0, 12, 0, 12)
            Make("TextLabel", {
                Text      = text,
                Font      = Enum.Font.Gotham,
                TextSize  = 12,
                TextColor3 = Theme.TextSecondary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Size      = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                TextWrapped = true,
            }, f)
        end

        -- ── BUTTON ───────────────────────────────────────────────────
        function Tab:AddButton(options)
            options = options or {}
            local text     = options.Text     or "Button"
            local callback = options.Callback or function() end

            local f = MakeItem(38)
            MakePadding(f, 0, 12, 0, 12)

            local btn = Make("TextButton", {
                Text      = text,
                Font      = Enum.Font.GothamSemibold,
                TextSize  = 13,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Size      = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
            }, f)

            -- arrow indicator
            Make("TextLabel", {
                Text      = "›",
                Font      = Enum.Font.GothamBold,
                TextSize  = 16,
                TextColor3 = Theme.TextMuted,
                Size      = UDim2.new(0, 20, 1, 0),
                Position  = UDim2.new(1, -20, 0, 0),
                BackgroundTransparency = 1,
            }, f)

            btn.MouseEnter:Connect(function()
                Tween(f, { BackgroundColor3 = Theme.Border }, 0.1)
            end)
            btn.MouseLeave:Connect(function()
                Tween(f, { BackgroundColor3 = Theme.SurfaceAlt }, 0.1)
            end)
            btn.MouseButton1Down:Connect(function()
                Tween(f, { BackgroundColor3 = Theme.AccentDark }, 0.08)
            end)
            btn.MouseButton1Up:Connect(function()
                Tween(f, { BackgroundColor3 = Theme.Border }, 0.1)
                callback()
            end)
        end

        -- ── TOGGLE ───────────────────────────────────────────────────
        function Tab:AddToggle(options)
            options = options or {}
            local text     = options.Text     or "Toggle"
            local default  = options.Default  or false
            local callback = options.Callback or function() end

            local enabled = default
            local f = MakeItem(38)
            MakePadding(f, 0, 12, 0, 12)

            Make("TextLabel", {
                Text      = text,
                Font      = Enum.Font.GothamSemibold,
                TextSize  = 13,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Size      = UDim2.new(1, -54, 1, 0),
                BackgroundTransparency = 1,
            }, f)

            -- track
            local track = Make("Frame", {
                Size            = UDim2.new(0, 36, 0, 20),
                Position        = UDim2.new(1, -36, 0.5, -10),
                BackgroundColor3 = enabled and Theme.ToggleOn or Theme.ToggleOff,
                BorderSizePixel = 0,
            }, f)
            MakeCorner(track, 10)

            -- knob
            local knob = Make("Frame", {
                Size            = UDim2.new(0, 14, 0, 14),
                Position        = enabled and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
            }, track)
            MakeCorner(knob, 7)

            local function SetToggle(val)
                enabled = val
                Tween(track, { BackgroundColor3 = enabled and Theme.ToggleOn or Theme.ToggleOff }, 0.2)
                Tween(knob,  { Position = enabled and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7) }, 0.2)
                callback(enabled)
            end

            local clickArea = Make("TextButton", {
                Text = "", Size = UDim2.new(1,0,1,0),
                BackgroundTransparency = 1,
            }, f)
            clickArea.MouseButton1Click:Connect(function()
                SetToggle(not enabled)
            end)

            return { Set = SetToggle, Get = function() return enabled end }
        end

        -- ── SLIDER ───────────────────────────────────────────────────
        function Tab:AddSlider(options)
            options = options or {}
            local text     = options.Text     or "Slider"
            local min      = options.Min      or 0
            local max      = options.Max      or 100
            local default  = options.Default  or min
            local suffix   = options.Suffix   or ""
            local callback = options.Callback or function() end

            local value = math.clamp(default, min, max)

            local f = Make("Frame", {
                Size            = UDim2.new(1, 0, 0, 50),
                BackgroundColor3 = Theme.SurfaceAlt,
                BorderSizePixel = 0,
            }, itemList)
            MakeCorner(f, 6)
            MakeStroke(f, Theme.Border)
            MakePadding(f, 8, 12, 8, 12)

            local topRow = Make("Frame", {
                Size = UDim2.new(1, 0, 0, 18),
                BackgroundTransparency = 1,
            }, f)

            Make("TextLabel", {
                Text      = text,
                Font      = Enum.Font.GothamSemibold,
                TextSize  = 13,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Size      = UDim2.new(1, -50, 1, 0),
                BackgroundTransparency = 1,
            }, topRow)

            local valLabel = Make("TextLabel", {
                Text      = tostring(value) .. suffix,
                Font      = Enum.Font.GothamBold,
                TextSize  = 12,
                TextColor3 = Theme.Accent,
                TextXAlignment = Enum.TextXAlignment.Right,
                Size      = UDim2.new(0, 50, 1, 0),
                Position  = UDim2.new(1, -50, 0, 0),
                BackgroundTransparency = 1,
            }, topRow)

            local track = Make("Frame", {
                Size            = UDim2.new(1, 0, 0, 6),
                Position        = UDim2.new(0, 0, 1, -6),
                BackgroundColor3 = Theme.SliderTrack,
                BorderSizePixel = 0,
            }, f)
            MakeCorner(track, 3)

            local fill = Make("Frame", {
                Size            = UDim2.new((value - min) / (max - min), 0, 1, 0),
                BackgroundColor3 = Theme.SliderFill,
                BorderSizePixel = 0,
            }, track)
            MakeCorner(fill, 3)

            local knob = Make("Frame", {
                Size            = UDim2.new(0, 12, 0, 12),
                AnchorPoint     = Vector2.new(0.5, 0.5),
                Position        = UDim2.new((value - min) / (max - min), 0, 0.5, 0),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                ZIndex          = 2,
            }, track)
            MakeCorner(knob, 6)

            local sliding = false
            track.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    sliding = true
                end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    sliding = false
                end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then
                    local absPos  = track.AbsolutePosition.X
                    local absSize = track.AbsoluteSize.X
                    local rel = math.clamp((input.Position.X - absPos) / absSize, 0, 1)
                    value = math.round(min + rel * (max - min))
                    fill.Size = UDim2.new(rel, 0, 1, 0)
                    knob.Position = UDim2.new(rel, 0, 0.5, 0)
                    valLabel.Text = tostring(value) .. suffix
                    callback(value)
                end
            end)

            return {
                Set = function(v)
                    value = math.clamp(v, min, max)
                    local rel = (value - min) / (max - min)
                    fill.Size = UDim2.new(rel, 0, 1, 0)
                    knob.Position = UDim2.new(rel, 0, 0.5, 0)
                    valLabel.Text = tostring(value) .. suffix
                    callback(value)
                end,
                Get = function() return value end,
            }
        end

        -- ── TEXT INPUT ───────────────────────────────────────────────
        function Tab:AddInput(options)
            options = options or {}
            local text       = options.Text        or "Input"
            local placeholder = options.Placeholder or "Type here..."
            local callback   = options.Callback    or function() end
            local default    = options.Default     or ""

            local f = Make("Frame", {
                Size            = UDim2.new(1, 0, 0, 50),
                BackgroundColor3 = Theme.SurfaceAlt,
                BorderSizePixel = 0,
            }, itemList)
            MakeCorner(f, 6)
            MakeStroke(f, Theme.Border)
            MakePadding(f, 8, 12, 8, 12)

            Make("TextLabel", {
                Text      = text,
                Font      = Enum.Font.GothamSemibold,
                TextSize  = 12,
                TextColor3 = Theme.TextSecondary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Size      = UDim2.new(1, 0, 0, 16),
                BackgroundTransparency = 1,
            }, f)

            local inputBg = Make("Frame", {
                Size            = UDim2.new(1, 0, 0, 22),
                Position        = UDim2.new(0, 0, 1, -22),
                BackgroundColor3 = Theme.Background,
                BorderSizePixel = 0,
            }, f)
            MakeCorner(inputBg, 4)
            MakeStroke(inputBg, Theme.Border)

            local box = Make("TextBox", {
                Text             = default,
                PlaceholderText  = placeholder,
                PlaceholderColor3 = Theme.TextMuted,
                Font             = Enum.Font.Gotham,
                TextSize         = 12,
                TextColor3       = Theme.TextPrimary,
                TextXAlignment   = Enum.TextXAlignment.Left,
                Size             = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                ClearTextOnFocus = false,
            }, inputBg)
            MakePadding(box, 0, 6, 0, 6)

            box.Focused:Connect(function()
                Tween(inputBg, { BackgroundColor3 = Theme.SurfaceAlt }, 0.15)
                Tween(MakeStroke(inputBg, Theme.Accent), {}, 0)
            end)
            box.FocusLost:Connect(function(enter)
                Tween(inputBg, { BackgroundColor3 = Theme.Background }, 0.15)
                if enter then callback(box.Text) end
            end)

            return {
                Get = function() return box.Text end,
                Set = function(v) box.Text = v end,
            }
        end

        -- ── DROPDOWN ─────────────────────────────────────────────────
        function Tab:AddDropdown(options)
            options = options or {}
            local text     = options.Text     or "Dropdown"
            local items    = options.Items    or {}
            local default  = options.Default  or (items[1] or "Select...")
            local callback = options.Callback or function() end

            local selected = default
            local open     = false

            local f = Make("Frame", {
                Size            = UDim2.new(1, 0, 0, 38),
                BackgroundColor3 = Theme.SurfaceAlt,
                BorderSizePixel = 0,
                ClipsDescendants = false,
                ZIndex          = 5,
            }, itemList)
            MakeCorner(f, 6)
            MakeStroke(f, Theme.Border)
            MakePadding(f, 0, 12, 0, 12)

            Make("TextLabel", {
                Text      = text,
                Font      = Enum.Font.GothamSemibold,
                TextSize  = 13,
                TextColor3 = Theme.TextPrimary,
                TextXAlignment = Enum.TextXAlignment.Left,
                Size      = UDim2.new(0.5, 0, 1, 0),
                BackgroundTransparency = 1,
                ZIndex    = 5,
            }, f)

            local selectedLabel = Make("TextLabel", {
                Text      = selected,
                Font      = Enum.Font.Gotham,
                TextSize  = 12,
                TextColor3 = Theme.TextSecondary,
                TextXAlignment = Enum.TextXAlignment.Right,
                Size      = UDim2.new(0.5, -20, 1, 0),
                Position  = UDim2.new(0.5, 0, 0, 0),
                BackgroundTransparency = 1,
                ZIndex    = 5,
            }, f)

            local arrow = Make("TextLabel", {
                Text      = "▾",
                Font      = Enum.Font.GothamBold,
                TextSize  = 12,
                TextColor3 = Theme.TextMuted,
                Size      = UDim2.new(0, 16, 1, 0),
                Position  = UDim2.new(1, -16, 0, 0),
                BackgroundTransparency = 1,
                ZIndex    = 5,
            }, f)

            -- dropdown list
            local list = Make("Frame", {
                Size            = UDim2.new(1, 0, 0, 0),
                Position        = UDim2.new(0, 0, 1, 4),
                BackgroundColor3 = Theme.Surface,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                ZIndex          = 10,
                Visible         = false,
            }, f)
            MakeCorner(list, 6)
            MakeStroke(list, Theme.Border)

            local listLayout = Make("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding   = UDim.new(0, 2),
            }, list)
            MakePadding(list, 4, 6, 4, 6)

            for _, item in ipairs(items) do
                local itemBtn = Make("TextButton", {
                    Text      = item,
                    Font      = Enum.Font.Gotham,
                    TextSize  = 12,
                    TextColor3 = (item == selected) and Theme.Accent or Theme.TextPrimary,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size      = UDim2.new(1, 0, 0, 28),
                    BackgroundColor3 = Theme.Surface,
                    BackgroundTransparency = 1,
                    ZIndex    = 10,
                }, list)
                MakePadding(itemBtn, 0, 0, 0, 6)
                MakeCorner(itemBtn, 4)

                itemBtn.MouseEnter:Connect(function()
                    Tween(itemBtn, { BackgroundTransparency = 0.8 }, 0.1)
                    itemBtn.BackgroundColor3 = Theme.Accent
                end)
                itemBtn.MouseLeave:Connect(function()
                    Tween(itemBtn, { BackgroundTransparency = 1 }, 0.1)
                end)
                itemBtn.MouseButton1Click:Connect(function()
                    selected = item
                    selectedLabel.Text = item
                    for _, c in ipairs(list:GetChildren()) do
                        if c:IsA("TextButton") then
                            c.TextColor3 = (c.Text == selected) and Theme.Accent or Theme.TextPrimary
                        end
                    end
                    callback(selected)
                    -- close
                    open = false
                    Tween(arrow, { Rotation = 0 }, 0.2)
                    Tween(list, { Size = UDim2.new(1, 0, 0, 0) }, 0.2)
                    task.delay(0.22, function() list.Visible = false end)
                end)
            end

            local totalH = listLayout.AbsoluteContentSize.Y + 8

            local clickArea = Make("TextButton", {
                Text = "", Size = UDim2.new(1,0,1,0),
                BackgroundTransparency = 1,
                ZIndex = 6,
            }, f)
            clickArea.MouseButton1Click:Connect(function()
                open = not open
                if open then
                    list.Visible = true
                    Tween(arrow, { Rotation = 180 }, 0.2)
                    Tween(list, { Size = UDim2.new(1, 0, 0, totalH) }, 0.2)
                else
                    Tween(arrow, { Rotation = 0 }, 0.2)
                    Tween(list, { Size = UDim2.new(1, 0, 0, 0) }, 0.2)
                    task.delay(0.22, function() list.Visible = false end)
                end
            end)

            return {
                Get = function() return selected end,
                Set = function(v)
                    selected = v
                    selectedLabel.Text = v
                    callback(v)
                end,
                Refresh = function(newItems)
                    for _, c in ipairs(list:GetChildren()) do
                        if c:IsA("TextButton") then c:Destroy() end
                    end
                    items = newItems
                end,
            }
        end

        return Tab
    end -- AddTab

    -- expose Notify on window too
    function WindowObj:Notify(options) AuraUI:Notify(options) end

    return WindowObj
end

return AuraUI
