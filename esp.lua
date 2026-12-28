-- ui library

if getgenv().Library and getgenv().Library.Exit then
    getgenv().Library:Exit()
end

local cloneref = cloneref or function(Object) return Object end

--#region Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local ContextActionService = game:GetService("ContextActionService")
local CoreGui = cloneref(game:GetService("CoreGui"))
local GuiService = game:GetService("GuiService")
--#endregion

local gethui = gethui or function() return CoreGui end

--#region Variables
local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end
local Camera = Workspace.CurrentCamera
local Mouse = LocalPlayer and cloneref(LocalPlayer:GetMouse()) or nil
local GuiInset = GuiService:GetGuiInset().Y
local BlockedWindowInputs = {
    Enum.KeyCode.W,
    Enum.KeyCode.A,
    Enum.KeyCode.S,
    Enum.KeyCode.D,
    Enum.KeyCode.Space,
    Enum.KeyCode.LeftShift,
    Enum.KeyCode.RightShift,
    Enum.KeyCode.LeftControl,
    Enum.KeyCode.RightControl,
    Enum.KeyCode.LeftAlt,
    Enum.KeyCode.RightAlt,
    Enum.KeyCode.Up,
    Enum.KeyCode.Down,
    Enum.KeyCode.Left,
    Enum.KeyCode.Right,
    Enum.KeyCode.Return,
    Enum.KeyCode.KeypadEnter,
    Enum.KeyCode.Slash,
    Enum.KeyCode.Backquote,
    Enum.KeyCode.Tab,
    Enum.KeyCode.E,
    Enum.KeyCode.Q,
    Enum.KeyCode.R,
    Enum.KeyCode.F,
    Enum.KeyCode.C,
    Enum.KeyCode.Z,
    Enum.KeyCode.X,
    Enum.KeyCode.One,
    Enum.KeyCode.Two,
    Enum.KeyCode.Three,
    Enum.KeyCode.Four,
    Enum.KeyCode.Five,
    Enum.KeyCode.Six,
    Enum.KeyCode.Seven,
    Enum.KeyCode.Eight,
    Enum.KeyCode.Nine,
    Enum.KeyCode.Zero
}
--#endregion

local Library: { [string]: any } = {
    Flags = {},
    MenuKeybind = tostring(Enum.KeyCode.RightShift),

    Directory = "veil",
    Folders = {
        Assets = "/Assets",
        Configs = "/Configs"
    },

    FontSize = 9,

    Animation = {
        Time = 0.16,
        Style = "Quint",
        Direction = "Out"
    },

    Theme = nil,

    Threads = {},
    Connections = {},
    ExitCallbacks = {},
    Notifications = {},
    SetFlags = {},
    LoadingConfig = false,
    ActiveTooltipDestroy = nil,

    ThemingStuff = {},
    ThemeMap = {},

    OpenFrames = {},
    WindowVisibilityBindings = {},
    WindowOpenState = true,
    IsSliding = false,
    IsPickingKeybind = false,
    InputBlockAction = "UI_INPUT_BLOCK",
    BackgroundEffects = nil,
    BackgroundBlurEnabled = false,
    BackgroundSnowEnabled = false,
    CopiedColor = nil,
    LayoutRegistry = {},
    SettingsWidgets = {},
    ActiveConfirmDialog = nil,
    MouseCursor = nil,
    MouseStateBeforeOpen = nil,

    Holder = nil,
    UnusedHolder = nil,

    Font = nil
}
do
    Library.__index = Library

    local Flags = Library.Flags
    local SetFlags = Library.SetFlags

    local Keys = {
        ["Unknown"]          = "Unknown",
        ["Backspace"]        = "Back",
        ["Tab"]              = "Tab",
        ["Clear"]            = "Clear",
        ["Return"]           = "Return",
        ["Pause"]            = "Pause",
        ["Escape"]           = "Escape",
        ["Space"]            = "Space",
        ["QuotedDouble"]     = '"',
        ["Hash"]             = "#",
        ["Dollar"]           = "$",
        ["Percent"]          = "%",
        ["Ampersand"]        = "&",
        ["Quote"]            = "'",
        ["LeftParenthesis"]  = "(",
        ["RightParenthesis"] = ")",
        ["Asterisk"]         = "*",
        ["Plus"]             = "+",
        ["Comma"]            = ",",
        ["Minus"]            = "-",
        ["Period"]           = ".",
        ["Slash"]            = "/",
        ["Three"]            = "3",
        ["Seven"]            = "7",
        ["Eight"]            = "8",
        ["Colon"]            = ":",
        ["Semicolon"]        = ";",
        ["LessThan"]         = "<",
        ["GreaterThan"]      = ">",
        ["Question"]         = "?",
        ["Equals"]           = "=",
        ["At"]               = "@",
        ["LeftBracket"]      = "[",
        ["RightBracket"]     = "]",
        ["BackSlash"]        = "\\",
        ["Caret"]            = "^",
        ["Underscore"]       = "_",
        ["Backquote"]        = "`",
        ["LeftCurly"]        = "{",
        ["Pipe"]             = "|",
        ["RightCurly"]       = "}",
        ["Tilde"]            = "~",
        ["Delete"]           = "Del",
        ["End"]              = "End",
        ["KeypadZero"]       = "Num0",
        ["KeypadOne"]        = "Num1",
        ["KeypadTwo"]        = "Num2",
        ["KeypadThree"]      = "Num3",
        ["KeypadFour"]       = "Num4",
        ["KeypadFive"]       = "Num5",
        ["KeypadSix"]        = "Num6",
        ["KeypadSeven"]      = "Num7",
        ["KeypadEight"]      = "Num8",
        ["KeypadNine"]       = "Num9",
        ["KeypadPeriod"]     = "Num.",
        ["KeypadDivide"]     = "Num/",
        ["KeypadMultiply"]   = "Num*",
        ["KeypadMinus"]      = "Num-",
        ["KeypadPlus"]       = "Num+",
        ["KeypadEnter"]      = "NumEnt",
        ["KeypadEquals"]     = "Num=",
        ["Insert"]           = "Ins",
        ["Home"]             = "Home",
        ["PageUp"]           = "PgUp",
        ["PageDown"]         = "PgDn",
        ["RightShift"]       = "RShift",
        ["LeftShift"]        = "LShift",
        ["RightControl"]     = "RCtrl",
        ["LeftControl"]      = "LCtrl",
        ["LeftAlt"]          = "LAlt",
        ["RightAlt"]         = "RAlt",
        ["MouseButton1"]     = "LMB",
        ["MouseButton2"]     = "RMB",
        ["MouseButton3"]     = "MMB"
    }

    -- Folders
    if type(isfolder) == "function" and type(makefolder) == "function" then
        pcall(function()
            if not isfolder(Library.Directory) then
                makefolder(Library.Directory)
            end

            for _, Folder in Library.Folders do
                if not isfolder(Library.Directory .. Folder) then
                    makefolder(Library.Directory .. Folder)
                end
            end
        end)
    end

    local Themes = {
        ["Preset"] = {
            ["Background"] = Color3.fromRGB(14, 14, 16),
            ["Outline"] = Color3.fromRGB(38, 38, 44),
            ["Border"] = Color3.fromRGB(8, 8, 10),
            ["Accent"] = Color3.fromRGB(130, 160, 225),
            ["Risky"] = Color3.fromRGB(215, 75, 75),
            ["Light Border"] = Color3.fromRGB(11, 11, 13),
            ["Border 2"] = Color3.fromRGB(10, 10, 12),
            ["Text"] = Color3.fromRGB(205, 205, 210),
            ["Section"] = Color3.fromRGB(18, 18, 21),
            ["Element"] = Color3.fromRGB(25, 25, 29),
            ["Hovered Element"] = Color3.fromRGB(34, 34, 40),
            ["Inactive Text"] = Color3.fromRGB(112, 112, 118)
        }
    }

    Library.Theme = Themes.Preset

    -- Custom Font
    local CustomFont = {}
    do
        local function IsValidFontBytes(Bytes)
            if type(Bytes) ~= "string" or #Bytes < 128 then
                return false
            end
            local b1, b2, b3, b4 = string.byte(Bytes, 1, 4)
            if b1 == 0 and b2 == 1 and b3 == 0 and b4 == 0 then
                return true
            end
            local tag = string.sub(Bytes, 1, 4)
            return tag == "OTTO" or tag == "true" or tag == "ttcf"
        end

        function CustomFont:New(Name, Weight, Style, Data)
            local Ok, LoadedFont = pcall(function()
                if type(isfile) ~= "function" or type(writefile) ~= "function" or type(getcustomasset) ~= "function" then
                    error("filesystem/getcustomasset unavailable")
                end

                local AssetFolder = Library.Directory .. Library.Folders.Assets
                local FontFilePath = `{AssetFolder}/{Data.Id}.ttf`
                local HasValidFile = false
                if isfile(FontFilePath) then
                    if type(readfile) == "function" then
                        local ReadOk, Existing = pcall(readfile, FontFilePath)
                        HasValidFile = ReadOk and IsValidFontBytes(Existing)
                    else
                        HasValidFile = true
                    end
                end

                if not HasValidFile then
                    local FontBytes = nil
                    if isfile(Data.Id) and type(readfile) == "function" then
                        local ReadOk, LocalBytes = pcall(readfile, Data.Id)
                        if ReadOk and IsValidFontBytes(LocalBytes) then
                            FontBytes = LocalBytes
                        end
                    end

                    if not FontBytes then
                        local Urls = {}
                        if type(Data.Url) == "string" and Data.Url ~= "" then
                            table.insert(Urls, Data.Url)
                        end
                        if type(Data.FallbackUrls) == "table" then
                            for _, FallbackUrl in ipairs(Data.FallbackUrls) do
                                if type(FallbackUrl) == "string" and FallbackUrl ~= "" then
                                    table.insert(Urls, FallbackUrl)
                                end
                            end
                        end

                        for _, Url in ipairs(Urls) do
                            local GetOk, Resp = pcall(function()
                                return game:HttpGet(Url)
                            end)
                            if GetOk and IsValidFontBytes(Resp) then
                                FontBytes = Resp
                                break
                            end
                        end
                    end

                    if not FontBytes then
                        error("failed to fetch valid font bytes for " .. tostring(Name))
                    end
                    writefile(FontFilePath, FontBytes)
                end

                local FontData = {
                    name = Name,
                    faces = {
                        {
                            name = Name,
                            weight = Weight,
                            style = Style,
                            assetId = getcustomasset(FontFilePath)
                        }
                    }
                }

                local ConfigFilePath = `{AssetFolder}/{Name}.font`
                writefile(ConfigFilePath, HttpService:JSONEncode(FontData))
                return Font.new(getcustomasset(ConfigFilePath))
            end)

            if Ok and LoadedFont then
                return LoadedFont
            end

            warn("[@m6rko1] CustomFont fallback (" .. tostring(Name) .. "): " .. tostring(LoadedFont))
            local FallbackEnum = (type(Data) == "table" and Data.FallbackEnum) or Enum.Font.Code
            local EnumOk, EnumFont = pcall(function()
                return Font.fromEnum(FallbackEnum)
            end)
            if EnumOk and EnumFont then
                return EnumFont
            end
            return Font.fromEnum(Enum.Font.SourceSans)
        end

        Library.CustomFont = CustomFont
        Library.Font = CustomFont:New("SmallestPixel7", 400, "Regular", {
            Id = "SmallestPixel7",
            Url = "https://github.com/sametexe001/luas/raw/refs/heads/main/smallest_pixel-7.ttf",
            FallbackEnum = Enum.Font.Code
        })
        Library.TahomaFont = CustomFont:New("Tahoma", 400, "Regular", {
            Id = "Tahoma",
            Url = "https://github.com/i77lhm/storage/raw/refs/heads/main/fonts/fs-tahoma-8px.ttf",
            FallbackUrls = {
                "https://github.com/KingVonOBlockJoyce/OctoHook-UI/raw/refs/heads/main/fs-tahoma-8px%20(3).ttf",
                "https://github.com/sametexe001/luas/raw/refs/heads/main/fonts/TAHOMA-8PT-BOLD-WINDOWS-XP.TTF"
            },
            FallbackEnum = Enum.Font.SourceSans
        })
    end

    Library.OnExit = function(Self, Callback)
        if type(Callback) == "function" then
            table.insert(Self.ExitCallbacks, Callback)
        end
    end

    Library.Exit = function(Self)
        Self.WindowOpenState = false
        Self:ApplyWindowInputState(false)

        local Focused = UserInputService:GetFocusedTextBox()
        if Focused then
            pcall(function()
                Focused:ReleaseFocus()
            end)
        end

        local Cam = Workspace.CurrentCamera
        local IsFirstPerson = Cam ~= nil and (Cam.CFrame.Position - Cam.Focus.Position).Magnitude < 1.0
        local Saved = Self.MouseStateBeforeOpen
        Self.MouseStateBeforeOpen = nil
        pcall(function()
            if Saved and Saved.MouseBehavior == Enum.MouseBehavior.LockCenter and IsFirstPerson then
                UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
                UserInputService.MouseIconEnabled = Saved.MouseIconEnabled ~= false
            else
                UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                UserInputService.MouseIconEnabled = true
            end
        end)
        Self.IsSliding = false
        Self.IsPickingKeybind = false

        for Index = #Self.ExitCallbacks, 1, -1 do
            local Fn = Self.ExitCallbacks[Index]
            Self.ExitCallbacks[Index] = nil
            if type(Fn) == "function" then
                pcall(Fn)
            end
        end

        if Self.ActiveConfirmDialog and Self.ActiveConfirmDialog.Close then
            pcall(function()
                Self.ActiveConfirmDialog:Close(false, true)
            end)
            Self.ActiveConfirmDialog = nil
        end

        if Self.ActiveTooltipDestroy then
            pcall(Self.ActiveTooltipDestroy)
            Self.ActiveTooltipDestroy = nil
        end

        if Self.BackgroundEffects then
            Self.BackgroundEffects.IsSnowing = false

            if Self.BackgroundEffects.BlurEffect and Self.BackgroundEffects.BlurEffect.Parent then
                pcall(function()
                    Self.BackgroundEffects.BlurEffect:Destroy()
                end)
            end

            if Self.BackgroundEffects.Background and Self.BackgroundEffects.Background.Parent then
                pcall(function()
                    Self.BackgroundEffects.Background:Destroy()
                end)
            end

            Self.BackgroundEffects = nil
        end

        if Self.Holder and Self.Holder.Instance then
            pcall(function()
                Self.Holder.Instance:Destroy()
            end)
            Self.Holder = nil
        end

        if Self.UnusedHolder and Self.UnusedHolder.Instance then
            pcall(function()
                Self.UnusedHolder.Instance:Destroy()
            end)
            Self.UnusedHolder = nil
        end

        for Index = #Library.Connections, 1, -1 do
            local Connection = Library.Connections[Index]
            Library.Connections[Index] = nil
            if Connection then
                pcall(function()
                    if Connection.Connected then
                        Connection:Disconnect()
                    end
                end)
            end
        end

        for Index = #Library.Threads, 1, -1 do
            local Thread = Library.Threads[Index]
            Library.Threads[Index] = nil
            if Thread and coroutine.status(Thread) == "suspended" then
                if type(task) == "table" and type(task.cancel) == "function" then
                    pcall(task.cancel, Thread)
                else
                    pcall(coroutine.close, Thread)
                end
            end
        end

        table.clear(Library.OpenFrames)
        table.clear(Library.WindowVisibilityBindings)
        table.clear(Library.ThemingStuff)
        table.clear(Library.ThemeMap)

        _G.Library = nil
        getgenv().Library = nil
    end

    Library.Create = function(Self, Class, Properties)
        local Data = {
            Class = Class,
            Properties = Properties,
            Instance = Instance.new(Class)
        }

        for Index, Property in Properties do
            if Index == "Name" then
                Data.Instance.Name = "\0"
                continue
            end

            Data.Instance[Index] = Property
        end

        return setmetatable(Data, Library)
    end

    Library.Thread = function(Self, Function)
        local NewThread = coroutine.create(Function)

        coroutine.wrap(function()
            coroutine.resume(NewThread)
        end)()

        table.insert(Library.Threads, NewThread)
        return NewThread
    end

    Library.Connect = function(Self, Signal, Callback)
        local Connection

        if Self.Instance and type(Signal) == "string" then
            Connection = Self.Instance[Signal]:Connect(Callback)
        else
            Connection = Signal:Connect(Callback)
        end

        table.insert(Library.Connections, Connection)
        return Connection
    end

    Library.Tween = function(Self, Properties, Info, IsRawItem)
        local Object = Self.Instance or IsRawItem
        Info = Info or
            TweenInfo.new(
                Library.Animation.Time,
                (Enum.EasingStyle :: any)[Library.Animation.Style] or Enum.EasingStyle.Quint,
                (Enum.EasingDirection :: any)[Library.Animation.Direction] or Enum.EasingDirection.Out
            )

        if not Object then
            return
        end

        local NewTween = TweenService:Create(Object, Info, Properties)
        NewTween:Play()

        return NewTween
    end

    Library.GetTweenProperty = function(Self, IsRawItem)
        local Object = Self.Instance or IsRawItem

        if not Object then
            return {}
        end

        if Object:IsA("Frame") then
            return { "BackgroundTransparency" }
        elseif Object:IsA("TextLabel") or Object:IsA("TextButton") then
            return { "TextTransparency", "BackgroundTransparency" }
        elseif Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
            return { "BackgroundTransparency", "ImageTransparency" }
        elseif Object:IsA("ScrollingFrame") then
            return { "BackgroundTransparency", "ScrollBarImageTransparency" }
        elseif Object:IsA("TextBox") then
            return { "TextTransparency", "BackgroundTransparency" }
        elseif Object:IsA("UIStroke") then
            return { "Transparency" }
        end

        return nil
    end

    Library.Fade = function(Self, Property, Visibility, IsRawItem)
        local Object = Self.Instance or IsRawItem

        if not Object then
            return
        end

        local RestAttr = "_UIRest_" .. Property
        local OldTransparency = Object:GetAttribute(RestAttr)
        if type(OldTransparency) ~= "number" then
            OldTransparency = Object[Property]
            Object:SetAttribute(RestAttr, OldTransparency)
        end

        Object[Property] = Visibility and 1 or Object[Property]

        local NewTween = Library:Tween({
            [Property] = Visibility and OldTransparency or 1
        }, nil, Object)

        if not NewTween then
            if Object.Parent and Object:GetAttribute(RestAttr) == OldTransparency then
                Object[Property] = OldTransparency
                Object:SetAttribute(RestAttr, nil)
            end
            return
        end

        local function OnFadeCompleted(PlaybackState)
            if PlaybackState ~= Enum.PlaybackState.Completed then
                return
            end
            if not Visibility and Object.Parent then
                task.wait()
                if Object.Parent and Object:GetAttribute(RestAttr) == OldTransparency then
                    Object[Property] = OldTransparency
                    Object:SetAttribute(RestAttr, nil)
                end
            elseif Object.Parent then
                Object:SetAttribute(RestAttr, nil)
            end
        end

        if NewTween.PlaybackState == Enum.PlaybackState.Completed then
            task.spawn(OnFadeCompleted, NewTween.PlaybackState)
        elseif NewTween.PlaybackState == Enum.PlaybackState.Cancelled then
            if Object.Parent and Object:GetAttribute(RestAttr) == OldTransparency then
                Object[Property] = OldTransparency
                Object:SetAttribute(RestAttr, nil)
            end
        else
            NewTween.Completed:Once(OnFadeCompleted)
        end

        return NewTween
    end

    Library.FadeDescendants = function(Self, Visibility, Callback)
        if Visibility then
            Self.Instance.Visible = true
        end

        local NewTween

        local Children = Self.Instance:GetDescendants()
        table.insert(Children, Self.Instance)

        for _, Child in Children do
            local TransparencyProperty = Library:GetTweenProperty(Child)

            if not TransparencyProperty then
                continue
            end

            if type(TransparencyProperty) == "table" then
                for _, Property in TransparencyProperty do
                    NewTween = Library:Fade(Property, Visibility, Child)
                end
            else
                NewTween = Library:Fade(TransparencyProperty, Visibility, Child)
            end
        end

        local function Finish()
            if Callback and type(Callback) == "function" then
                Callback()
            end

            if Self.Instance then
                if Self.Instance == Library.MainWindowFrame and Visibility and not Library.WindowOpenState then
                    Self.Instance.Visible = false
                    return
                end
                Self.Instance.Visible = Visibility
            end
        end

        if NewTween then
            if NewTween.PlaybackState == Enum.PlaybackState.Completed or NewTween.PlaybackState == Enum.PlaybackState.Cancelled then
                Finish()
            else
                NewTween.Completed:Once(Finish)
            end
        else
            Finish()
        end
    end

    Library.MakeDraggable = function(Self)
        if not Self.Instance then
            return
        end

        local Gui = Self.Instance
        local Dragging = false
        local DragStart
        local StartPosition

        local Set = function(Input)
            local DragDelta = Input.Position - DragStart
            local NewX = StartPosition.X.Offset + DragDelta.X
            local NewY = StartPosition.Y.Offset + DragDelta.Y

            local ScreenSize = Gui.Parent.AbsoluteSize
            local GuiSize = Gui.AbsoluteSize

            NewX = math.clamp(NewX, 0, ScreenSize.X - GuiSize.X)
            NewY = math.clamp(NewY, 0, ScreenSize.Y - GuiSize.Y)

            local MainWindow = Library.MainWindowFrame
            if Gui ~= MainWindow
                and Library.WindowOpenState
                and MainWindow
                and MainWindow.Parent == Gui.Parent
                and MainWindow.Visible
            then
                local PanelPosition = MainWindow.AbsolutePosition
                local PanelSize = MainWindow.AbsoluteSize
                local PanelLeft = PanelPosition.X
                local PanelTop = PanelPosition.Y
                local PanelRight = PanelLeft + PanelSize.X
                local PanelBottom = PanelTop + PanelSize.Y

                local OverlapsX = (NewX < PanelRight) and ((NewX + GuiSize.X) > PanelLeft)
                local OverlapsY = (NewY < PanelBottom) and ((NewY + GuiSize.Y) > PanelTop)

                if OverlapsX and OverlapsY then
                    local LeftGap = math.abs((NewX + GuiSize.X) - PanelLeft)
                    local RightGap = math.abs(NewX - PanelRight)
                    local TopGap = math.abs((NewY + GuiSize.Y) - PanelTop)
                    local BottomGap = math.abs(NewY - PanelBottom)
                    local MinGap = math.min(LeftGap, RightGap, TopGap, BottomGap)

                    if MinGap == LeftGap then
                        NewX = PanelLeft - GuiSize.X
                    elseif MinGap == RightGap then
                        NewX = PanelRight
                    elseif MinGap == TopGap then
                        NewY = PanelTop - GuiSize.Y
                    else
                        NewY = PanelBottom
                    end
                end
            end

            Gui.Position = UDim2.new(0, math.floor(NewX + 0.5), 0, math.floor(NewY + 0.5))
        end

        local InputChanged

        Self:Connect("InputBegan", function(Input)
            if not Library.WindowOpenState or Library.IsSliding then
                return
            end

            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                Dragging = true
                DragStart = Input.Position
                StartPosition = Gui.Position

                if InputChanged then
                    return
                end

                InputChanged = Library:Connect(Input.Changed, function()
                    if Input.UserInputState == Enum.UserInputState.End then
                        Dragging = false
                        if InputChanged then
                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end
                end)
            end
        end)

        Library:Connect(UserInputService.InputChanged, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                if Dragging and (not Library.WindowOpenState or Library.IsSliding) then
                    Dragging = false
                    return
                end

                if Dragging then
                    Set(Input)
                end
            end
        end)

        return Dragging
    end

    Library.MakeResizeable = function(Self, Minimum)
        if not Self.Instance then
            return
        end

        local Gui = Self.Instance

        local Resizing = false
        local CurrentSide = nil

        local StartMouse = nil
        local StartPosition = nil
        local StartSize = nil

        local EdgeThickness = 2

        local MakeEdge = function(Name, Position, Size)
            local Button = Library:Create("TextButton", {
                Name = "\0",
                Size = Size,
                Position = Position,
                BackgroundColor3 = Library.Theme["Accent"],
                BackgroundTransparency = 1,
                Text = "",
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Parent = Gui,
                ZIndex = 99999,
            })
            Button:AddToTheme({ BackgroundColor3 = "Accent" })

            return Button
        end

        local Edges = {
            {
                Button = MakeEdge(
                    "Left",
                    UDim2.new(0, 0, 0, 0),
                    UDim2.new(0, EdgeThickness, 1, 0)),
                Side = "L"
            },

            {
                Button = MakeEdge(
                    "Right",
                    UDim2.new(1, -EdgeThickness, 0, 0),
                    UDim2.new(0, EdgeThickness, 1, 0)),
                Side = "R"
            },

            {
                Button = MakeEdge(
                    "Top", UDim2.new(0, 0, 0, 0),
                    UDim2.new(1, 0, 0, EdgeThickness)),
                Side = "T"
            },

            {
                Button = MakeEdge(
                    "Bottom",
                    UDim2.new(0, 0, 1, -EdgeThickness),
                    UDim2.new(1, 0, 0, EdgeThickness)),
                Side = "B"
            },
        }

        local BeginResizing = function(Side)
            Resizing = true
            CurrentSide = Side

            StartMouse = UserInputService:GetMouseLocation()

            StartPosition = Vector2.new(Gui.Position.X.Offset, Gui.Position.Y.Offset)
            StartSize = Vector2.new(Gui.Size.X.Offset, Gui.Size.Y.Offset)

            for Index, Value in Edges do
                Value.Button.Instance.BackgroundTransparency = (Value.Side == Side) and 0 or 1
            end
        end

        local EndResizing = function()
            Resizing = false
            CurrentSide = nil

            for Index, Value in Edges do
                Value.Button.Instance.BackgroundTransparency = 1
            end
        end

        for Index, Value in Edges do
            Value.Button:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    BeginResizing(Value.Side)
                end
            end)
        end

        Library:Connect(UserInputService.InputEnded, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Resizing then
                    EndResizing()
                end
            end
        end)

        Library:Connect(RunService.RenderStepped, function()
            if not Resizing or not CurrentSide then
                return
            end

            local MouseLocation = UserInputService:GetMouseLocation()
            local dx = MouseLocation.X - StartMouse.X
            local dy = MouseLocation.Y - StartMouse.Y

            local x, y = StartPosition.X, StartPosition.Y
            local w, h = StartSize.X, StartSize.Y

            if CurrentSide == "L" then
                x = StartPosition.X + dx
                w = StartSize.X - dx
            elseif CurrentSide == "R" then
                w = StartSize.X + dx
            elseif CurrentSide == "T" then
                y = StartPosition.Y + dy
                h = StartSize.Y - dy
            elseif CurrentSide == "B" then
                h = StartSize.Y + dy
            end

            if w < Minimum.X then
                if CurrentSide == "L" then
                    x = x - (Minimum.X - w)
                end
                w = Minimum.X
            end
            if h < Minimum.Y then
                if CurrentSide == "T" then
                    y = y - (Minimum.Y - h)
                end
                h = Minimum.Y
            end

            Self:Tween({ Position = UDim2.fromOffset(x, y) },
                TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
            Self:Tween({ Size = UDim2.fromOffset(w, h) },
                TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
        end)
    end

    Library.IsMouseOverFrame = function(Self)
        if not Self.Instance then
            return
        end

        local Object = Self.Instance
        local MousePosition = Mouse and Vector2.new(Mouse.X, Mouse.Y) or (UserInputService:GetMouseLocation() - GuiService:GetGuiInset())

        return MousePosition.X >= Object.AbsolutePosition.X and
            MousePosition.X <= Object.AbsolutePosition.X + Object.AbsoluteSize.X
            and MousePosition.Y >= Object.AbsolutePosition.Y and
            MousePosition.Y <= Object.AbsolutePosition.Y + Object.AbsoluteSize.Y
    end

    Library.CompareVectors = function(Self, PointA, PointB)
        return (PointA.X < PointB.X) or (PointA.Y < PointB.Y)
    end

    Library.IsClipped = function(Self, Column)
        if not Self.Instance then
            return
        end

        local Parent = Column
        local Object = Self.Instance

        local BoundryTop = Parent.AbsolutePosition
        local BoundryBottom = BoundryTop + Parent.AbsoluteSize

        local Top = Object.AbsolutePosition
        local Bottom = Top + Object.AbsoluteSize

        return Library:CompareVectors(Top, BoundryTop) or Library:CompareVectors(BoundryBottom, Bottom)
    end

    Library.SafeCall = function(Self, Function, ...)
        local Arguements = { ... }
        local Success, Result = pcall(Function, table.unpack(Arguements))

        if not Success then
            warn(Result)
            return false
        end

        return Success, Result
    end

    Library.BindToWindowVisibility = function(Self, Callback)
        if type(Callback) ~= "function" then
            return
        end

        table.insert(Library.WindowVisibilityBindings, Callback)
        Library:SafeCall(Callback, Library.WindowOpenState)
    end

    Library.ApplyWindowInputState = function(Self, Bool)
        local IsOpen = Bool and true or false
        if Self.InputBlocker and Self.InputBlocker.Instance then
            local Blocker = Self.InputBlocker.Instance
            if IsOpen then
                if Self.Holder and Self.Holder.Instance then
                    Blocker.Parent = Self.Holder.Instance
                end
                Blocker.Active = true
                Blocker.Modal = true
                Blocker.Visible = true
            else
                Blocker.Modal = false
                Blocker.Active = false
                Blocker.Visible = false
                if Self.UnusedHolder and Self.UnusedHolder.Instance then
                    Blocker.Parent = Self.UnusedHolder.Instance
                end
            end
        end

        if IsOpen then
            local function BlockCallback(_, State, Input)
                if State ~= Enum.UserInputState.Begin and State ~= Enum.UserInputState.Change then
                    return Enum.ContextActionResult.Pass
                end

                if not Self.WindowOpenState or Self.IsPickingKeybind or UserInputService:GetFocusedTextBox() then
                    return Enum.ContextActionResult.Pass
                end

                if Input and (tostring(Input.KeyCode) == Self.MenuKeybind or tostring(Input.UserInputType) == Self.MenuKeybind) then
                    return Enum.ContextActionResult.Pass
                end

                return Enum.ContextActionResult.Sink
            end

            pcall(function()
                ContextActionService:BindActionAtPriority(Self.InputBlockAction, BlockCallback, false, 5000,
                    Enum.UserInputType.Gamepad1,
                    Enum.UserInputType.Gamepad2,
                    Enum.UserInputType.Gamepad3,
                    Enum.UserInputType.Gamepad4,
                    Enum.UserInputType.Gamepad5,
                    Enum.UserInputType.Gamepad6,
                    Enum.UserInputType.Gamepad7,
                    Enum.UserInputType.Gamepad8,
                    Enum.UserInputType.MouseWheel,
                    Enum.UserInputType.MouseButton2,
                    Enum.UserInputType.MouseButton3
                )

                ContextActionService:BindActionAtPriority(Self.InputBlockAction .. "_KEYS", BlockCallback, false, 5000, table.unpack(BlockedWindowInputs))
            end)
            return
        end

        pcall(function()
            ContextActionService:UnbindAction(Self.InputBlockAction)
            ContextActionService:UnbindAction(Self.InputBlockAction .. "_KEYS")
        end)
    end

    Library.SetWindowVisibilityState = function(Self, Bool)
        Library.WindowOpenState = Bool and true or false
        Library:ApplyWindowInputState(Library.WindowOpenState)

        if Library.WindowOpenState then
            if not Library.MouseStateBeforeOpen then
                local CurBehavior = UserInputService.MouseBehavior
                if CurBehavior == Enum.MouseBehavior.LockCurrentPosition then
                    CurBehavior = Enum.MouseBehavior.Default
                end
                Library.MouseStateBeforeOpen = {
                    MouseBehavior = CurBehavior,
                    MouseIconEnabled = UserInputService.MouseIconEnabled,
                }
            end
            pcall(function()
                UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                UserInputService.MouseIconEnabled = false
            end)
        else
            Library.IsSliding = false
            Library.IsPickingKeybind = false

            local Focused = UserInputService:GetFocusedTextBox()
            if Focused then
                pcall(function()
                    Focused:ReleaseFocus()
                end)
            end

            if Library.ActiveConfirmDialog and Library.ActiveConfirmDialog.Close then
                pcall(function()
                    Library.ActiveConfirmDialog:Close(false, true)
                end)
                Library.ActiveConfirmDialog = nil
            end

            local Cam = Workspace.CurrentCamera
            local IsFirstPerson = Cam ~= nil and (Cam.CFrame.Position - Cam.Focus.Position).Magnitude < 1.0
            local Saved = Library.MouseStateBeforeOpen
            Library.MouseStateBeforeOpen = nil

            pcall(function()
                if Saved and Saved.MouseBehavior == Enum.MouseBehavior.LockCenter and IsFirstPerson then
                    UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
                    UserInputService.MouseIconEnabled = Saved.MouseIconEnabled ~= false
                else
                    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                    UserInputService.MouseIconEnabled = true
                end
            end)
        end

        if Library.MouseCursor and Library.MouseCursor.Instance then
            Library.MouseCursor.Instance.Visible = Library.WindowOpenState
        end

        if not Library.WindowOpenState then
            for _, OpenFrame in Library.OpenFrames do
                if OpenFrame and OpenFrame.IsOpen and OpenFrame.SetOpen then
                    OpenFrame:SetOpen(false)
                end
            end
        end

        for _, Callback in Library.WindowVisibilityBindings do
            Library:SafeCall(Callback, Library.WindowOpenState)
        end
    end

    Library.IsMenuGuiVisible = function()
        return (Library.WindowOpenState == true) or (Library.MainWindowFrame ~= nil and Library.MainWindowFrame.Visible == true)
    end

    Library.RegisterSettingsWidget = function(Self, Data)
        if type(Data) ~= "table" then
            return
        end

        local Name = Data.Name or Data.name
        local Callback = Data.Callback or Data.callback
        if type(Name) ~= "string" or type(Callback) ~= "function" then
            return
        end

        table.insert(Library.SettingsWidgets, {
            Name = Name,
            Flag = Data.Flag or Data.flag or ("UIWidget" .. Name:gsub("%s+", "")),
            Default = Data.Default ~= false,
            Callback = Callback,
            Settings = Data.Settings or Data.settings
        })
    end

    Library.SetupBackgroundEffects = function(Self)
        if Library.BackgroundEffects then
            return
        end

        local Background = Library:Create("Frame", {
            Name = "\0",
            Parent = Library.Holder.Instance,
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            Visible = false,
            ZIndex = 0
        })

        local SnowHolder = Library:Create("Frame", {
            Name = "\0",
            Parent = Background.Instance,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Position = UDim2.new(0, 0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            ZIndex = 0
        })

        local BlurEffect = Instance.new("BlurEffect")
        BlurEffect.Name = "\0"
        BlurEffect.Size = 0
        BlurEffect.Parent = Lighting

        Library.BackgroundEffects = {
            Background = Background.Instance,
            SnowHolder = SnowHolder.Instance,
            BlurEffect = BlurEffect,
            SnowAsset = "http://www.roblox.com/asset/?id=6871196088",
            IsSnowing = false
        }

        Library:Thread(function()
            while Library and Library.BackgroundEffects do
                local Effects = Library.BackgroundEffects

                if not Effects.IsSnowing then
                    task.wait(0.1)
                    continue
                end

                local Holder = Effects.SnowHolder
                if not Holder or not Holder.Parent then
                    task.wait(0.1)
                    continue
                end

                local Width = Holder.AbsoluteSize.X
                local Height = Holder.AbsoluteSize.Y
                if Width <= 0 or Height <= 0 then
                    task.wait(0.1)
                    continue
                end

                local Image = Instance.new("ImageLabel")
                Image.Name = "\0"
                Image.Parent = Holder
                Image.BackgroundTransparency = 1
                Image.Image = Effects.SnowAsset
                Image.ZIndex = 0

                local RandomSize = math.random(5, 8)
                local SpawnX = math.random(0, math.max(0, Width - RandomSize))

                Image.Size = UDim2.new(0, RandomSize, 0, RandomSize)
                Image.Position = UDim2.new(0, SpawnX, 0, -10)

                local FallDuration = math.random(20, 40) / 10
                local SwayX = math.random(-18, 18)
                local GoalPosition = UDim2.new(0, SpawnX + SwayX, 0, Height + 10)

                local FallTween = TweenService:Create(Image,
                    TweenInfo.new(FallDuration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
                        Position = GoalPosition,
                        ImageTransparency = 1
                    })

                FallTween:Play()
                FallTween.Completed:Once(function()
                    if Image and Image.Parent then
                        Image:Destroy()
                    end
                end)

                task.wait(0.1)
            end
        end)
    end

    Library.SetBackgroundEffectsVisible = function(Self, Bool, Instant)
        local Effects = Library.BackgroundEffects
        if not Effects then
            return
        end

        local HasAnyEffect = Library.BackgroundBlurEnabled or Library.BackgroundSnowEnabled
        local IsVisible = Bool and true or false
        Effects.IsSnowing = IsVisible and Library.BackgroundSnowEnabled

        local TargetTransparency = (IsVisible and HasAnyEffect) and 0.65 or 1
        local TargetBlur = (IsVisible and Library.BackgroundBlurEnabled) and 10 or 0

        if IsVisible and HasAnyEffect then
            Effects.Background.Visible = true
        end

        if Instant then
            Effects.Background.BackgroundTransparency = TargetTransparency
            Effects.BlurEffect.Size = TargetBlur
        else
            local FadeTween = TweenService:Create(Effects.Background,
                TweenInfo.new(0.33, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                    BackgroundTransparency = TargetTransparency
                })

            local BlurTween = TweenService:Create(Effects.BlurEffect,
                TweenInfo.new(0.33, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
                    Size = TargetBlur
                })

            FadeTween:Play()
            BlurTween:Play()
        end

        if (not IsVisible) or (not HasAnyEffect) then
            Effects.Background.BackgroundTransparency = 1
            Effects.Background.Visible = false
            Effects.BlurEffect.Size = 0
            for _, Child in Effects.SnowHolder:GetChildren() do
                if Child:IsA("ImageLabel") then
                    Child:Destroy()
                end
            end
        end
    end

    Library.SetBackgroundBlurEnabled = function(Self, Bool)
        Library.BackgroundBlurEnabled = Bool and true or false
        Library:SetBackgroundEffectsVisible(Library.WindowOpenState, true)
    end

    Library.SetBackgroundSnowEnabled = function(Self, Bool)
        Library.BackgroundSnowEnabled = Bool and true or false
        Library:SetBackgroundEffectsVisible(Library.WindowOpenState, true)
    end

    Library.Round = function(Self, Number, Float)
        if Number ~= Number then
            return 0
        end
        local Step = (type(Float) == "number" and Float > 0) and Float or 1
        local Multiplier = 1 / Step
        local Rounded = math.floor(Number * Multiplier + 0.5) / Multiplier
        Rounded = tonumber(string.format("%.4f", Rounded)) or Rounded
        return Rounded == 0 and 0 or Rounded
    end

    Library.RegisterLayout = function(Self, Id, Data)
        if type(Id) ~= "string" or Id == "" or type(Data) ~= "table" or not Data.Instance then
            return
        end

        Library.LayoutRegistry[Id] = Data
        return Data
    end

    Library.GetLayoutConfig = function(Self)
        local Layout = {}

        for Id, Data in Library.LayoutRegistry do
            local TargetInst = Data and Data.Instance
            if not TargetInst or not TargetInst.Parent then
                continue
            end

            local Entry = {}
            local Position = TargetInst.Position

            if Data.SavePosition ~= false then
                Entry.Position = {
                    X = math.floor((tonumber(Position.X.Offset) or 0) + 0.5),
                    Y = math.floor((tonumber(Position.Y.Offset) or 0) + 0.5)
                }
            end

            if Data.SaveSize == true then
                local Size = TargetInst.Size
                Entry.Size = {
                    X = math.floor((tonumber(Size.X.Offset) or 0) + 0.5),
                    Y = math.floor((tonumber(Size.Y.Offset) or 0) + 0.5)
                }
            end

            if next(Entry) ~= nil then
                Layout[Id] = Entry
            end
        end

        return Layout
    end

    Library.ApplyLayoutConfig = function(Self, Layout)
        if type(Layout) ~= "table" then
            return
        end

        for Id, State in Layout do
            local Data = Library.LayoutRegistry[Id]
            local TargetInst = Data and Data.Instance
            if not TargetInst or not TargetInst.Parent or type(State) ~= "table" then
                continue
            end

            local ParentSize = TargetInst.Parent.AbsoluteSize
            local MinimumSize = Data.MinimumSize or Vector2.new(0, 0)
            local MaximumSize = Data.MaximumSize

            if Data.SaveSize == true and type(State.Size) == "table" then
                local MaxWidth = math.max(ParentSize.X, MinimumSize.X)
                local MaxHeight = math.max(ParentSize.Y, MinimumSize.Y)

                if typeof(MaximumSize) == "Vector2" then
                    MaxWidth = math.min(MaxWidth, MaximumSize.X)
                    MaxHeight = math.min(MaxHeight, MaximumSize.Y)
                end

                local Width = math.clamp(
                    tonumber(State.Size.X) or TargetInst.AbsoluteSize.X,
                    math.min(MinimumSize.X, MaxWidth),
                    MaxWidth
                )
                local Height = math.clamp(
                    tonumber(State.Size.Y) or TargetInst.AbsoluteSize.Y,
                    math.min(MinimumSize.Y, MaxHeight),
                    MaxHeight
                )

                TargetInst.Size = UDim2.fromOffset(
                    math.floor(Width + 0.5),
                    math.floor(Height + 0.5)
                )
            end

            if Data.SavePosition ~= false and type(State.Position) == "table" then
                local CurrentSize = TargetInst.AbsoluteSize
                local Width = CurrentSize.X > 0 and CurrentSize.X or (tonumber(TargetInst.Size.X.Offset) or 0)
                local Height = CurrentSize.Y > 0 and CurrentSize.Y or (tonumber(TargetInst.Size.Y.Offset) or 0)
                local X = tonumber(State.Position.X) or TargetInst.Position.X.Offset
                local Y = tonumber(State.Position.Y) or TargetInst.Position.Y.Offset

                TargetInst.AnchorPoint = Vector2.new(0, 0)
                TargetInst.Position = UDim2.fromOffset(
                    math.clamp(math.floor(X + 0.5), 0, math.max(ParentSize.X - Width, 0)),
                    math.clamp(math.floor(Y + 0.5), 0, math.max(ParentSize.Y - Height, 0))
                )
            end
        end
    end

    Library.GetConfig = function(Self)
        local Config = {}

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Library.Flags do
                if type(Value) == "table" and Value.Key then
                    Config[Index] = { Key = tostring(Value.Key), Mode = Value.Mode, Toggled = Value.Toggled }
                elseif type(Value) == "table" and Value.Color then
                    Config[Index] = { Color = "#" .. Value.HexValue, Alpha = Value.Alpha }
                else
                    Config[Index] = Value
                end
            end
        end)

        if not Success then
            warn("Failed to get config:\n" .. Result)
            return
        end

        return HttpService:JSONEncode({
            Flags = Config,
            Layout = Library:GetLayoutConfig()
        })
    end

    Library.LoadConfig = function(Self, Config)
        local DecodeOk, Decoded = pcall(HttpService.JSONDecode, HttpService, Config)
        if not DecodeOk or type(Decoded) ~= "table" then
            return false, tostring(Decoded or "Invalid config JSON")
        end

        local FlagData = Decoded.Flags or Decoded
        if type(FlagData) ~= "table" then
            return false, "Invalid config Flags table"
        end
        local LayoutData = Decoded.Layout

        local PresetOrder = { "ShaderPreset", "WorldTheme", "ESPFont", "ESPTextSize" }
        local PresetSet = {
            ShaderPreset = true,
            WorldTheme = true,
            ESPFont = true,
            ESPTextSize = true,
        }

        Library.LoadingConfig = true
        local Success, Result = Library:SafeCall(function()
            for _, FlagName in ipairs(PresetOrder) do
                local Value = FlagData[FlagName]
                local SetFunction = Value ~= nil and Library.SetFlags[FlagName]
                if SetFunction then
                    SetFunction(Value)
                end
            end

            for Index, Value in FlagData do
                if PresetSet[Index] or (type(Value) == "table" and Value.Key) then
                    continue
                end

                local SetFunction = Library.SetFlags[Index]
                if not SetFunction then
                    continue
                end

                if type(Value) == "table" and Value.Color then
                    SetFunction(Value.Color, Value.Alpha)
                else
                    SetFunction(Value)
                end
            end

            for Index, Value in FlagData do
                if type(Value) ~= "table" or not Value.Key then
                    continue
                end

                local SetFunction = Library.SetFlags[Index]
                if not SetFunction then
                    continue
                end

                SetFunction(Value)
            end
        end)
        Library.LoadingConfig = false

        if Success and type(LayoutData) == "table" then
            task.defer(function()
                task.wait()
                Library:ApplyLayoutConfig(LayoutData)
            end)
        end

        return Success, Result
    end

    Library.GetConfigsList = function(Self, Element)
        local ReturnList = {}
        if type(listfiles) ~= "function" then
            Element:Refresh(ReturnList)
            return
        end

        local Ok, List = pcall(listfiles, Library.Directory .. Library.Folders.Configs)
        if not Ok or type(List) ~= "table" then
            Element:Refresh(ReturnList)
            return
        end

        for Index = 1, #List do
            local File = List[Index]
            if type(File) == "string" and File:sub(-5) == ".json" then
                local Name = File:match("([^/\\]+)%.json$")
                if Name and Name ~= "" then
                    table.insert(ReturnList, Name)
                end
            end
        end

        Element:Refresh(ReturnList)
    end

    Library.AddToTheme = function(Self, Properties)
        local Object = Self.Instance

        local ThemeData = {
            Item = Object,
            Properties = Properties,
        }

        for Property, Value in ThemeData.Properties do
            if type(Value) == "string" then
                if Library.Theme[Value] ~= nil then
                    Object[Property] = Library.Theme[Value]
                else
                    Object[Property] = Value
                end
            else
                Object[Property] = Value()
            end
        end

        table.insert(Library.ThemingStuff, ThemeData)
        Library.ThemeMap[Object] = ThemeData
        return Self
    end

    Library.ChangeItemTheme = function(Self, Properties)
        local Object = Self.Instance
        local ThemeData = Library.ThemeMap[Object]

        if not ThemeData then
            return
        end

        ThemeData.Properties = Properties
    end

    Library.ChangeTheme = function(Self, Theme, Color)
        Library.Theme[Theme] = Color

        for Index = #Library.ThemingStuff, 1, -1 do
            local Item = Library.ThemingStuff[Index]
            if not Item or not Item.Item or not Item.Item.Parent then
                if Item and Item.Item then
                    Library.ThemeMap[Item.Item] = nil
                end
                table.remove(Library.ThemingStuff, Index)
                continue
            end

            for Property, Value in Item.Properties do
                if type(Value) == "string" and Value == Theme then
                    Item.Item[Property] = Color
                elseif type(Value) == "function" then
                    Item.Item[Property] = Value()
                end
            end
        end
    end

    Library.OnHover = function(Self, OnHoverEnter, OnHoverLeave)
        local Object = Self.Instance

        if not Object then
            return
        end

        Library:Connect(Object.MouseEnter, OnHoverEnter)
        Library:Connect(Object.MouseLeave, OnHoverLeave)
    end

    Library.GlobalUpdateOpenFrames = function(Self)
        local StaleEntries = {}

        for Key, Item in Library.OpenFrames do
            if not Item then
                table.insert(StaleEntries, Key)
                continue
            end

            local IsOpen = Item.IsOpen
            local AttachedButton = Item.AttachedButton
            local Frame = Item.Frame

            local CanUpdateNow = Item.CanUpdateNow

            if not IsOpen then
                table.insert(StaleEntries, Key)
                continue
            end

            if not CanUpdateNow then
                continue
            end

            if not AttachedButton or not AttachedButton.Parent or not Frame or not Frame.Parent then
                table.insert(StaleEntries, Key)
                continue
            end

            if CanUpdateNow and IsOpen then
                local ParentSize = Frame.Parent.AbsoluteSize
                local FrameSize = Frame.AbsoluteSize
                local X = AttachedButton.AbsolutePosition.X
                local Y = AttachedButton.AbsolutePosition.Y + AttachedButton.AbsoluteSize.Y + 10 + GuiInset

                if ParentSize.X > 0 and FrameSize.X > 0 then
                    X = math.clamp(X, 0, math.max(ParentSize.X - FrameSize.X, 0))
                end

                if ParentSize.Y > 0 and FrameSize.Y > 0 then
                    Y = math.clamp(Y, 0, math.max(ParentSize.Y - FrameSize.Y, 0))
                end

                Frame.Position = UDim2.fromOffset(X, Y)
            end
        end

        for _, Key in StaleEntries do
            Library.OpenFrames[Key] = nil
        end
    end

    Library.Holder = Library:Create("ScreenGui", {
        Parent = gethui(),
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        DisplayOrder = 100
    })

    Library.UnusedHolder = Library:Create("ScreenGui", {
        Parent = gethui(),
        Name = "\0",
        Enabled = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        ResetOnSpawn = false
    })

    Library.InputBlocker = Library:Create("TextButton", {
        Parent = Library.UnusedHolder.Instance,
        Name = "\0",
        Visible = false,
        Modal = false,
        AutoButtonColor = false,
        Active = false,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 0
    })

    Library.MouseCursor = Library:Create("ImageLabel", {
        Parent = Library.Holder.Instance,
        Name = "\0",
        Visible = false,
        BackgroundTransparency = 1,
        Image = "http://www.roblox.com/asset/?id=5545698398",
        Size = UDim2.new(0, 36, 0, 36),
        ZIndex = 10000
    })

    Library:SetupBackgroundEffects()
    Library:SetBackgroundEffectsVisible(false, true)

    Library.NotifHolder = Library:Create("Frame", {
        Name = "\0",
        Parent = Library.Holder.Instance,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 0, 0, 10 + GuiInset),
        Size = UDim2.new(0, 0, 1, 0),
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.X
    })

    Library:Create("UIListLayout", {
        Name = "\0",
        Parent = Library.NotifHolder.Instance,
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        Padding = UDim.new(0, 6)
    })

    Library:Create("UIPadding", {
        Name = "\0",
        Parent = Library.NotifHolder.Instance,
        PaddingTop = UDim.new(0, 10),
        PaddingBottom = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8)
    })

    Library:Connect(RunService.RenderStepped, function()
        local MouseCursor = Library.MouseCursor
        if not (MouseCursor and MouseCursor.Instance and Library.WindowOpenState) then
            return
        end

        local MouseLocation = UserInputService:GetMouseLocation()
        MouseCursor.Instance.Position = UDim2.new(0, MouseLocation.X - 18, 0, MouseLocation.Y - 18)
    end)

    do
        Library.CreateColorpicker = function(Self, Data)
            local Colorpicker = {
                Hue = 0,
                Saturation = 0,
                Value = 0,

                Alpha = 0,

                Color = Color3.fromRGB(255, 255, 255),
                HexValue = "#FFFFFF",

                Flag = Data.Flag,
                IsOpen = false,

                Items = {}
            }

            local Items = {}
            do
                Items["ColorpickerButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Data.Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 22, 0, 12),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ColorpickerButton"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["ColorpickerButton"].Instance,
                    Rotation = -90,
                    Color = ColorSequence.new {
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(172, 172, 172))
                    }
                })

                Items["ColorpickerWindow"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.UnusedHolder.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1056, 0, 203),
                    Size = UDim2.new(0, 230, 0, 205),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = 'Accent' })

                Items["Shadow"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance,
                    ImageColor3 = Color3.fromRGB(0, 0, 0),
                    ScaleType = Enum.ScaleType.Slice,
                    ImageTransparency = 0.55,
                    Size = UDim2.new(1, 25, 1, 25),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = "http://www.roblox.com/asset/?id=18245826428",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    ZIndex = -1,
                    BorderSizePixel = 0,
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
                })

                Items["Palette"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 10, 0, 12),
                    Size = UDim2.new(1, -46, 1, -48),
                    BorderSizePixel = 0,
                })

                Items["Saturation"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Saturation"].Instance,
                    Transparency = NumberSequence.new {
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(1, 0)
                    }
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({ Color = 'Border' })

                Items["Value"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Value"].Instance,
                    Rotation = 90,
                    Transparency = NumberSequence.new {
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(1, 0)
                    }
                })

                Items["PaletteDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(0, 1, 0, 1),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["PaletteDragger"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["Hue"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Position = UDim2.new(1, -10, 0, 12),
                    Size = UDim2.new(0, 15, 1, -20),
                    BorderSizePixel = 0
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new {
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
                        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
                    }
                })

                Items["HueDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["HueDragger"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({ Color = 'Border' })

                Items["Alpha"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 10, 1, -10),
                    Size = UDim2.new(1, -46, 0, 15),
                    BorderSizePixel = 0
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({ Color = 'Border' })

                Items["AlphaColor"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["AlphaColor"].Instance,
                    Transparency = NumberSequence.new {
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(1, 0)
                    }
                })

                Items["AlphaDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Size = UDim2.new(0, 1, 1, 0),
                    BorderSizePixel = 0
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["AlphaDragger"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({ Color = 'Border' })

                Items["CopyPasteWindow"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.UnusedHolder.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1056, 0, 203),
                    Size = UDim2.new(0, 96, 0, 44),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"],
                    Visible = false
                }):AddToTheme({ BackgroundColor3 = "Background" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CopyPasteWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CopyPasteWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Items["CopyButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["CopyPasteWindow"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "Copy",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 4, 0, 4),
                    Size = UDim2.new(1, -8, 0, 16),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({
                    BackgroundColor3 = "Element",
                    TextColor3 = "Text"
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CopyButton"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CopyButton"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["CopyButton"].Instance,
                    Rotation = -90,
                    Color = ColorSequence.new {
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(172, 172, 172))
                    }
                })

                Items["PasteButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["CopyPasteWindow"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "Paste",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 4, 0, 24),
                    Size = UDim2.new(1, -8, 0, 16),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({
                    BackgroundColor3 = "Element",
                    TextColor3 = "Text"
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["PasteButton"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["PasteButton"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["PasteButton"].Instance,
                    Rotation = -90,
                    Color = ColorSequence.new {
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(172, 172, 172))
                    }
                })

                Colorpicker.Items = Items
            end

            function Colorpicker:SetVisibility(Bool)
                Items["ColorpickerButton"].Instance.Visible = Bool
            end

            function Colorpicker:Update(IsFromAlpha)
                local Hue, Saturation, Value = Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value
                Colorpicker.Color = Color3.fromHSV(Hue, Saturation, Value)
                Colorpicker.HexValue = Colorpicker.Color:ToHex()

                Items["ColorpickerButton"]:Tween({ BackgroundColor3 = Colorpicker.Color })
                Items["Palette"]:Tween({ BackgroundColor3 = Color3.fromHSV(Hue, 1, 1) })

                Flags[Colorpicker.Flag] = {
                    Alpha = Colorpicker.Alpha,
                    Color = Colorpicker.Color,
                    HexValue = Colorpicker.HexValue,
                    Transparency = 1 - Colorpicker.Alpha
                }

                if not IsFromAlpha then
                    Items["AlphaColor"]:Tween({ BackgroundColor3 = Colorpicker.Color })
                end

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Colorpicker.Color, Colorpicker.Alpha)
                end
            end

            local Debounce = false
            local RenderStepped
            local ColorpickerWindow = Items["ColorpickerWindow"].Instance
            local ColorpickerButton = Items["ColorpickerButton"].Instance
            local CopyPasteDebounce = false
            local CopyPasteWindow = Items["CopyPasteWindow"].Instance
            local CopyToClipboard = setclipboard or toclipboard

            Colorpicker.AttachedButton = ColorpickerButton
            Colorpicker.CanUpdateNow = false
            Colorpicker.Frame = ColorpickerWindow

            local function ResolveAttachedFramePosition(Frame)
                local Parent = Frame and Frame.Parent
                local ParentSize = Parent and Parent.AbsoluteSize or Vector2.new(0, 0)
                local FrameSize = Frame and Frame.AbsoluteSize or Vector2.new(0, 0)
                local X = ColorpickerButton.AbsolutePosition.X
                local Y = ColorpickerButton.AbsolutePosition.Y + ColorpickerButton.AbsoluteSize.Y + 10 + GuiInset

                if ParentSize.X > 0 and FrameSize.X > 0 then
                    X = math.clamp(X, 0, math.max(ParentSize.X - FrameSize.X, 0))
                end

                if ParentSize.Y > 0 and FrameSize.Y > 0 then
                    Y = math.clamp(Y, 0, math.max(ParentSize.Y - FrameSize.Y, 0))
                end

                return UDim2.fromOffset(X, Y)
            end

            local CopyPasteMenu = {
                IsOpen = false,
                AttachedButton = ColorpickerButton,
                CanUpdateNow = false,
                Frame = CopyPasteWindow
            }

            function CopyPasteMenu:SetOpen(Bool)
                if CopyPasteDebounce then
                    return
                end

                CopyPasteMenu.IsOpen = Bool and true or false
                CopyPasteDebounce = true

                if CopyPasteMenu.IsOpen then
                    if Colorpicker.IsOpen then
                        Colorpicker:SetOpen(false)
                    end

                    CopyPasteWindow.Parent = Library.Holder.Instance
                    CopyPasteWindow.Position = ResolveAttachedFramePosition(CopyPasteWindow)
                    CopyPasteWindow.Visible = true

                    Items["CopyPasteWindow"]:Tween({
                        Position = ResolveAttachedFramePosition(CopyPasteWindow)
                    })

                    Items["CopyPasteWindow"]:FadeDescendants(true, function()
                        CopyPasteMenu.CanUpdateNow = true
                        CopyPasteDebounce = false
                    end)

                    for _, Value in Library.OpenFrames do
                        if not Data.Section.IsSettings and Value ~= CopyPasteMenu then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[CopyPasteMenu] = CopyPasteMenu
                else
                    Items["CopyPasteWindow"]:Tween({
                        Position = ResolveAttachedFramePosition(CopyPasteWindow)
                    })

                    Items["CopyPasteWindow"]:FadeDescendants(false, function()
                        CopyPasteWindow.Parent = Library.UnusedHolder.Instance
                        CopyPasteMenu.CanUpdateNow = false
                        CopyPasteDebounce = false
                    end)

                    if Library.OpenFrames[CopyPasteMenu] then
                        Library.OpenFrames[CopyPasteMenu] = nil
                    end
                end

                local Descendants = CopyPasteWindow:GetDescendants()
                table.insert(Descendants, CopyPasteWindow)

                for _, Value in Descendants do
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    Value.ZIndex = CopyPasteMenu.IsOpen and 4 or 1
                end
            end

            function Colorpicker:SetOpen(Bool)
                if Debounce then
                    return
                end

                Colorpicker.IsOpen = Bool

                Debounce = true

                if Colorpicker.IsOpen then
                    ColorpickerWindow.Parent = Library.Holder.Instance
                    ColorpickerWindow.Position = ResolveAttachedFramePosition(ColorpickerWindow)
                    ColorpickerWindow.Visible = true
                    Items["ColorpickerWindow"]:Tween({
                        Position = ResolveAttachedFramePosition(ColorpickerWindow)
                    })

                    Items["ColorpickerWindow"]:FadeDescendants(true, function()
                        Colorpicker.CanUpdateNow = true
                        Debounce = false
                    end)

                    for Index, Value in Library.OpenFrames do
                        if not Data.Section.IsSettings then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Colorpicker] = Colorpicker
                else
                    Items["ColorpickerWindow"]:Tween({
                        Position = ResolveAttachedFramePosition(ColorpickerWindow)
                    })
                    Items["ColorpickerWindow"]:FadeDescendants(false, function()
                        ColorpickerWindow.Parent = Library.UnusedHolder.Instance
                        Colorpicker.CanUpdateNow = false
                        Debounce = false
                    end)

                    if Library.OpenFrames[Colorpicker] then
                        Library.OpenFrames[Colorpicker] = nil
                    end

                    if RenderStepped then
                        RenderStepped:Disconnect()
                        RenderStepped = nil
                    end
                end

                local Descendants = ColorpickerWindow:GetDescendants()
                table.insert(Descendants, ColorpickerWindow)

                for Index, Value in Descendants do
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    Value.ZIndex = Colorpicker.IsOpen and 4 or 1
                end

                Items["PaletteDragger"].Instance.ZIndex = 5
                Items["HueDragger"].Instance.ZIndex = 5
                Items["AlphaDragger"].Instance.ZIndex = 5
                Items["Shadow"].Instance.ZIndex = 3
            end

            local SlidingPalette = false
            local PaletteChanged

            function Colorpicker:SlidePalette(Input)
                if not Input or not SlidingPalette then
                    return
                end

                local ValueX = math.clamp(
                    1 -
                    (Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) /
                    Items["Palette"].Instance.AbsoluteSize.X, 0, 1)
                local ValueY = math.clamp(
                    1 -
                    (Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) /
                    Items["Palette"].Instance.AbsoluteSize.Y, 0, 1)

                Colorpicker.Saturation = ValueX
                Colorpicker.Value = ValueY

                local SlideX = math.clamp(
                    (Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) /
                    Items["Palette"].Instance.AbsoluteSize.X, 0, 1)
                local SlideY = math.clamp(
                    (Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) /
                    Items["Palette"].Instance.AbsoluteSize.Y, 0, 1)

                Items["PaletteDragger"]:Tween({ Position = UDim2.new(SlideX, 0, SlideY, 0) },
                    TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Colorpicker:Update()
            end

            local SlidingHue = false
            local HueChanged

            function Colorpicker:SlideHue(Input)
                if not Input or not SlidingHue then
                    return
                end

                local ValueY = math.clamp(
                    (Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y,
                    0,
                    1)

                Colorpicker.Hue = ValueY

                local SlideY = math.clamp(
                    (Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y,
                    0,
                    1)

                Items["HueDragger"]:Tween({ Position = UDim2.new(0, 0, SlideY, 0) },
                    TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Colorpicker:Update()
            end

            local SlidingAlpha = false
            local AlphaChanged

            function Colorpicker:SlideAlpha(Input)
                if not Input or not SlidingAlpha then
                    return
                end

                local ValueX = math.clamp(
                    (Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) /
                    Items["Alpha"].Instance.AbsoluteSize.X,
                    0, 1)

                Colorpicker.Alpha = ValueX

                local SlideX = math.clamp(
                    (Input.Position.X - Items["Alpha"].Instance.AbsolutePosition.X) /
                    Items["Alpha"].Instance.AbsoluteSize.X,
                    0, 1)

                Items["AlphaDragger"]:Tween({ Position = UDim2.new(SlideX, 0, 0, 0) },
                    TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Colorpicker:Update(true)
            end

            function Colorpicker:Set(Color, Alpha)
                if type(Color) == "table" then
                    Color = Color3.fromRGB(Color[1] or 255, Color[2] or 255, Color[3] or 255)
                elseif type(Color) == "string" then
                    local Ok, Parsed = pcall(Color3.fromHex, Color)
                    if not Ok or not Parsed then
                        return
                    end
                    Color = Parsed
                elseif typeof(Color) ~= "Color3" then
                    return
                end

                Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value = Color:ToHSV()
                Colorpicker.Alpha = Alpha or 0

                local PaletteValueX = math.clamp(1 - Colorpicker.Saturation, 0, 1)
                local PaletteValueY = math.clamp(1 - Colorpicker.Value, 0, 1)

                local AlphaPositionX = math.clamp(Colorpicker.Alpha, 0, 1)

                local HuePositionY = math.clamp(Colorpicker.Hue, 0, 1)

                Items["PaletteDragger"]:Tween({ Position = UDim2.new(PaletteValueX, 0, PaletteValueY, 0) },
                    TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Items["HueDragger"]:Tween({ Position = UDim2.new(0, 0, HuePositionY, 0) },
                    TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Items["AlphaDragger"]:Tween({ Position = UDim2.new(AlphaPositionX, 0, 0, 0) },
                    TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Colorpicker:Update()
            end

            Items["ColorpickerButton"]:Connect("MouseButton1Down", function()
                if CopyPasteMenu.IsOpen then
                    CopyPasteMenu:SetOpen(false)
                end

                Colorpicker:SetOpen(not Colorpicker.IsOpen)
            end)

            Items["ColorpickerButton"]:Connect("MouseButton2Down", function()
                CopyPasteMenu:SetOpen(not CopyPasteMenu.IsOpen)
            end)

            Items["CopyButton"]:Connect("MouseButton1Down", function()
                Library.CopiedColor = Colorpicker.Color

                if CopyToClipboard then
                    pcall(CopyToClipboard, "#" .. Colorpicker.HexValue)
                end

                CopyPasteMenu:SetOpen(false)
            end)

            Items["PasteButton"]:Connect("MouseButton1Down", function()
                if Library.CopiedColor then
                    Colorpicker:Set(Library.CopiedColor, Colorpicker.Alpha)
                end

                CopyPasteMenu:SetOpen(false)
            end)

            Items["Palette"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingPalette = true

                    Colorpicker:SlidePalette(Input)

                    if PaletteChanged then
                        return
                    end

                    PaletteChanged = Library:Connect(Input.Changed, function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingPalette = false

                            if PaletteChanged then
                                PaletteChanged:Disconnect()
                                PaletteChanged = nil
                            end
                        end
                    end)
                end
            end)

            Items["Hue"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingHue = true

                    Colorpicker:SlideHue(Input)

                    if HueChanged then
                        return
                    end

                    HueChanged = Library:Connect(Input.Changed, function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingHue = false

                            if HueChanged then
                                HueChanged:Disconnect()
                                HueChanged = nil
                            end
                        end
                    end)
                end
            end)

            Items["Alpha"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingAlpha = true

                    Colorpicker:SlideAlpha(Input)

                    if AlphaChanged then
                        return
                    end

                    AlphaChanged = Library:Connect(Input.Changed, function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingAlpha = false

                            if AlphaChanged then
                                AlphaChanged:Disconnect()
                                AlphaChanged = nil
                            end
                        end
                    end)
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if SlidingPalette then
                        Colorpicker:SlidePalette(Input)
                    end

                    if SlidingHue then
                        Colorpicker:SlideHue(Input)
                    end

                    if SlidingAlpha then
                        Colorpicker:SlideAlpha(Input)
                    end
                end
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if not Colorpicker.IsOpen then
                        if CopyPasteMenu.IsOpen and not Items["CopyPasteWindow"]:IsMouseOverFrame() then
                            CopyPasteMenu:SetOpen(false)
                        end

                        return
                    end

                    if Items["ColorpickerWindow"]:IsMouseOverFrame() then
                        return
                    end

                    Colorpicker:SetOpen(false)
                end
            end)

            if Data.Default then
                Colorpicker:Set(Data.Default, Data.Alpha)
            end

            SetFlags[Colorpicker.Flag] = function(Value, Alpha)
                Colorpicker:Set(Value, Alpha)
            end

            return Colorpicker, Items
        end

        Library.CreateKeybind = function(Self, Data)
            local Keybind = {
                Flag = Data.Flag,
                IsOpen = false,

                Key = "",
                Mode = "",
                Value = "",

                Toggled = Data.DefaultToggled == true,
                Picking = false,
                Disabled = Data.Disabled or false,

                Items = {}
            }

            local Items = {}
            do
                Items["KeyButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Data.Parent.Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "[...]",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                Items["KeybindWindow"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.UnusedHolder.Instance,
                    Visible = false,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0.7021276354789734, 0, 0.4859813153743744, 0),
                    Size = UDim2.new(0, 200, 0, 82),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = 'Accent' })

                Keybind.Items = Items
            end

            local KeybindObject

            if Library.KeyList then
                KeybindObject = Library.KeyList:Add("", "", "")
            end

            local Update = function()
                if KeybindObject then
                    KeybindObject:SetStatus(Keybind.Toggled)
                    KeybindObject:Set(Keybind.Value, Data.Name, Keybind.Mode)
                end
            end

            local Debounce = false
            local RenderStepped
            local IsReady = false
            local SuppressCallback = false
            local KeybindWindow = Items["KeybindWindow"].Instance
            local KeyButton = Items["KeyButton"].Instance

            Keybind.AttachedButton = KeyButton
            Keybind.CanUpdateNow = false
            Keybind.Frame = KeybindWindow

            local ModeDropdown = Library:Dropdown({
                Name = "Mode",
                Flag = Data.Flag .. "Mode",
                Parent = Items["KeybindWindow"],
                Items = { "Toggle", "Hold", "Always" },
                Default = "Toggle",
                Callback = function(Value)
                    local PrevMode = Keybind.Mode
                    Keybind.Mode = Value
                    if Value == "Always" then
                        Keybind.Toggled = true
                    elseif Value == "Hold" or PrevMode == "Always" then
                        Keybind.Toggled = false
                    end

                    Flags[Keybind.Flag] = {
                        Mode = Keybind.Mode,
                        Key = Keybind.Key,
                        Toggled = Keybind.Toggled
                    }

                    if IsReady and not SuppressCallback and Data.Callback then
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                end
            })
            IsReady = true

            local ShowInKeybindsList = Library:Toggle({
                Name = "Show in list",
                Flag = Data.Flag .. "ShowInKeybindsList",
                Parent = Items["KeybindWindow"],
                Default = true,
                Callback = function(Value)
                    if KeybindObject then
                        KeybindObject:SetVis(Value)
                        Update()
                    end
                end
            })

            ShowInKeybindsList.Items.Toggle.Instance.Position = UDim2.new(0, 8, 1, -8)
            ShowInKeybindsList.Items.Toggle.Instance.Size = UDim2.new(1, -16, 0, 12)
            ShowInKeybindsList.Items.Toggle.Instance.AnchorPoint = Vector2.new(0, 1)
            ShowInKeybindsList.Items.Indicator.Instance.Position = UDim2.new(0, 0, 0.5, 0)
            ShowInKeybindsList.Items.Text.Instance.Position = UDim2.new(0, 15, 0.5, -1)

            ModeDropdown.Items.Dropdown.Instance.Position = UDim2.new(0, 8, 0, 8)
            ModeDropdown.Items.Dropdown.Instance.Size = UDim2.new(1, -16, 0, 40)

            function Keybind:SetOpen(Bool)
                if Debounce then
                    return
                end

                Keybind.IsOpen = Bool

                Debounce = true

                if Keybind.IsOpen then
                    KeybindWindow.Position = UDim2.new(0, KeyButton.AbsolutePosition.X, 0,
                        KeyButton.AbsolutePosition.Y + KeyButton.AbsoluteSize.Y + GuiInset)

                    KeybindWindow.Parent = Library.Holder.Instance
                    KeybindWindow.Visible = true
                    Items["KeybindWindow"]:Tween({
                        Position = UDim2.new(0, KeyButton.AbsolutePosition.X, 0,
                            KeyButton.AbsolutePosition.Y + KeyButton.AbsoluteSize.Y + 10 + GuiInset)
                    })

                    Items["KeybindWindow"]:FadeDescendants(true, function()
                        Debounce = false
                        Keybind.CanUpdateNow = true
                    end)

                    for Index, Value in Library.OpenFrames do
                        if not Data.Section.IsSettings then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Keybind] = Keybind
                else
                    Items["KeybindWindow"]:Tween({
                        Position = UDim2.new(0, KeyButton.AbsolutePosition.X, 0,
                            KeyButton.AbsolutePosition.Y + KeyButton.AbsoluteSize.Y - 10 + GuiInset)
                    })
                    Items["KeybindWindow"]:FadeDescendants(false, function()
                        Items["KeybindWindow"].Instance.Parent = Library.UnusedHolder.Instance
                        Debounce = false
                        Keybind.CanUpdateNow = false
                    end)

                    if Library.OpenFrames[Keybind] then
                        Library.OpenFrames[Keybind] = nil
                    end

                    if RenderStepped then
                        RenderStepped:Disconnect()
                        RenderStepped = nil
                    end
                end

                local Descendants = KeybindWindow:GetDescendants()
                table.insert(Descendants, KeybindWindow)

                for Index, Value in Descendants do
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    Value.ZIndex = Keybind.IsOpen and 4 or 1
                end
            end

            function Keybind:SyncToggled(Bool)
                if Keybind.Mode ~= "Toggle" then
                    return
                end
                Keybind.Toggled = Bool and true or false
                Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }
                Update()
            end

            function Keybind:SetMode(Mode, Silent)
                local PrevSuppress = SuppressCallback
                SuppressCallback = true
                ModeDropdown:Set(Mode)
                SuppressCallback = PrevSuppress

                local PrevMode = Keybind.Mode
                Keybind.Mode = Mode
                if Mode == "Always" then
                    Keybind.Toggled = true
                elseif Mode == "Hold" or PrevMode == "Always" then
                    Keybind.Toggled = false
                end

                Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }

                if not Silent and Data.Callback then
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end

                Update()
            end

            function Keybind:Press(Bool)
                if Keybind.Mode == "Toggle" then
                    Keybind.Toggled = not Keybind.Toggled
                elseif Keybind.Mode == "Hold" then
                    Keybind.Toggled = Bool
                elseif Keybind.Mode == "Always" then
                    Keybind.Toggled = true
                end

                Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }

                if Data.Callback then
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end

                Update()
            end

            function Keybind:Set(Key)
                if string.find(tostring(Key), "Enum") then
                    Keybind.Key = tostring(Key)

                    Key = Key.Name == "Backspace" and "None" or Key.Name

                    local RawKey = string.gsub(string.gsub(string.gsub(tostring(Key), "Enum.", ""), "KeyCode.", ""),
                        "UserInputType.", "")
                    local TextToDisplay = Keys[RawKey] or (RawKey ~= "" and RawKey or "None")

                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = "[" .. TextToDisplay .. "]"

                    Flags[Keybind.Flag] = {
                        Mode = Keybind.Mode,
                        Key = Keybind.Key,
                        Toggled = Keybind.Toggled
                    }

                    if Data.Callback and (Keybind.Flag == "UIBind" or Keybind.Mode == "Always") then
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                elseif type(Key) == "table" then
                    local RealKey = (Key.Key == "Backspace" or Key.Key == "Enum.KeyCode.Backspace") and "None" or Key.Key
                    Keybind.Key = tostring(Key.Key)

                    if Key.Mode then
                        Keybind:SetMode(Key.Mode, true)
                    else
                        Keybind:SetMode("Toggle", true)
                    end

                    local RawKey = string.gsub(string.gsub(string.gsub(tostring(RealKey), "Enum.", ""), "KeyCode.", ""),
                        "UserInputType.", "")
                    local TextToDisplay = Keys[RawKey] or (RawKey ~= "" and RawKey or "None")

                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = "[" .. TextToDisplay .. "]"
                    if Keybind.Mode == "Always" then
                        Keybind.Toggled = true
                    elseif type(Key.Toggled) == "boolean" then
                        Keybind.Toggled = Key.Toggled
                    end

                    Flags[Keybind.Flag] = {
                        Mode = Keybind.Mode,
                        Key = Keybind.Key,
                        Toggled = Keybind.Toggled
                    }

                    local ShouldFire = false
                    if Data.Callback then
                        if Library.LoadingConfig then
                            if Data.ParentToggle and Keybind.Mode == "Toggle" and Keybind.Toggled == false and Data.ParentToggle.Value == true then
                                Keybind.Toggled = true
                                Flags[Keybind.Flag].Toggled = true
                            end
                            ShouldFire = (Keybind.Flag == "UIBind") or (Keybind.Mode == "Always") or (Keybind.Toggled == true)
                        elseif Key.InitDefault then
                            ShouldFire = (Keybind.Flag == "UIBind") or (Keybind.Mode == "Always") or (Data.DefaultToggled ~= nil)
                        else
                            ShouldFire = true
                        end
                    end

                    if ShouldFire then
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                elseif table.find({ "Toggle", "Hold", "Always" }, Key) then
                    Keybind:SetMode(Key)
                end

                Keybind.Picking = false
            end

            Items["KeyButton"]:Connect("MouseButton1Click", function()
                if Keybind.Disabled or Keybind.Picking then
                    return
                end

                Keybind.Picking = true
                Library.IsPickingKeybind = true

                Items["KeyButton"].Instance.Text = "press a key"

                local InputBegan
                InputBegan = Library:Connect(UserInputService.InputBegan, function(Input)
                    if Input.UserInputType == Enum.UserInputType.Keyboard then
                        Keybind:Set(Input.KeyCode)
                    else
                        Keybind:Set(Input.UserInputType)
                    end

                    task.defer(function()
                        Library.IsPickingKeybind = false
                    end)

                    if InputBegan then
                        InputBegan:Disconnect()
                        InputBegan = nil
                    end
                end)
            end)

            Library:Connect(UserInputService.InputBegan, function(Input, GPE)
                if Keybind.Value == "None" then
                    return
                end

                if not GPE then
                    if tostring(Input.KeyCode) == Keybind.Key then
                        if Keybind.Mode == "Toggle" then
                            Keybind:Press()
                        elseif Keybind.Mode == "Hold" then
                            Keybind:Press(true)
                        elseif Keybind.Mode == "Always" then
                            Keybind:Press(true)
                        end
                    elseif tostring(Input.UserInputType) == Keybind.Key then
                        if Keybind.Mode == "Toggle" then
                            Keybind:Press()
                        elseif Keybind.Mode == "Hold" then
                            Keybind:Press(true)
                        elseif Keybind.Mode == "Always" then
                            Keybind:Press(true)
                        end
                    end
                end

                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if not Keybind.IsOpen then
                        return
                    end

                    if Items["KeybindWindow"]:IsMouseOverFrame() or ModeDropdown.Items.OptionHolder:IsMouseOverFrame() then
                        return
                    end

                    Keybind:SetOpen(false)
                end
            end)

            Library:Connect(UserInputService.InputEnded, function(Input, GPE)
                if Keybind.Value == "None" then
                    return
                end

                local Matched = (tostring(Input.KeyCode) == Keybind.Key) or (tostring(Input.UserInputType) == Keybind.Key)
                if not Matched then
                    return
                end

                if Keybind.Mode == "Hold" then
                    if Keybind.Toggled then
                        Keybind:Press(false)
                    end
                elseif not GPE and Keybind.Mode == "Always" then
                    Keybind:Press(true)
                end
            end)

            Items["KeyButton"]:Connect("MouseButton2Down", function()
                Keybind:SetOpen(not Keybind.IsOpen)
            end)

            if Data.Default then
                Keybind:Set({
                    Mode = Data.Mode or "Toggle",
                    Key = Data.Default,
                    Toggled = Data.DefaultToggled,
                    InitDefault = true,
                })
            end

            SetFlags[Keybind.Flag] = function(Value)
                Keybind:Set(Value)
            end

            return Keybind, Items
        end

        Library.Watermark = function(Self, Params)
            local Watermark = {}
            local PrefixText = tostring((Params and Params.Name) or "@m6rko1")
            local WatermarkTick = tick()
            local WatermarkFps = 0
            local WatermarkDisplayedFps = 0
            local WatermarkStatsText = ""
            local DynamicTextProvider = nil
            local DynamicText = PrefixText
            local DynamicTextTick = 0
            local LastRenderedText = nil

            local Items = {}
            do
                Items["Watermark"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    AnchorPoint = Vector2.new(0.5, 0),
                    Position = UDim2.new(0.5, 0, 0, 42),
                    Size = UDim2.new(0, 0, 0, 25),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Items["Watermark"]:MakeDraggable()

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["DarkLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    Position = UDim2.new(0, -8, 0, 1),
                    Size = UDim2.new(1, 16, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Light Border"]
                }):AddToTheme({ BackgroundColor3 = 'Light Border' })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    Position = UDim2.new(0, -8, 0, 0),
                    Size = UDim2.new(1, 16, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = 'Accent' })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Watermark"].Instance,
                    RichText = false,
                    TextColor3 = Library.Theme["Text"],
                    Text = PrefixText,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.new(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })
            end

            function Watermark:SetVisibility(Bool)
                Items["Watermark"].Instance.Visible = Bool
            end

            function Watermark:Center()
                local AbsPos = Items["Watermark"].Instance.AbsolutePosition
                Items["Watermark"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["Watermark"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + GuiInset)
            end

            function Watermark:SetText(Text)
                DynamicTextProvider = nil
                PrefixText = tostring(Text or "")
                DynamicText = PrefixText
                LastRenderedText = PrefixText
                Items["Text"].Instance.Text = PrefixText
            end

            function Watermark:SetDynamicTextProvider(Callback)
                DynamicTextProvider = type(Callback) == "function" and Callback or nil
                DynamicTextTick = 0
                DynamicText = PrefixText
                LastRenderedText = nil
            end

            function Watermark:SetName(Text)
                self:SetText(Text)
            end

            function Watermark:GetBounds()
                local TargetInst = Items["Watermark"].Instance
                return TargetInst.AbsolutePosition, TargetInst.AbsoluteSize
            end

            Library:RegisterLayout("Watermark", {
                Instance = Items["Watermark"].Instance
            })

            Library:Connect(RunService.RenderStepped, function()
                if not Items["Watermark"].Instance.Visible then
                    return
                end

                local CurrentTick = tick()
                WatermarkFps += 1

                if CurrentTick - WatermarkTick >= 1 then
                    WatermarkTick = CurrentTick
                    WatermarkDisplayedFps = WatermarkFps
                    if not DynamicTextProvider then
                        WatermarkStatsText = string.format(
                            " | %d fps | %s",
                            WatermarkDisplayedFps,
                            os.date("%H:%M:%S")
                        )
                    else
                        WatermarkStatsText = ""
                    end
                    WatermarkFps = 0
                end

                if (CurrentTick - DynamicTextTick) >= 0.25 then
                    DynamicTextTick = CurrentTick
                    if DynamicTextProvider then
                        DynamicText = tostring(DynamicTextProvider(WatermarkDisplayedFps) or "")
                    end
                    local PlainText = DynamicTextProvider and DynamicText or (PrefixText .. WatermarkStatsText)
                    if PlainText ~= LastRenderedText then
                        LastRenderedText = PlainText
                        Items["Text"].Instance.Text = PlainText
                    end
                end
            end)

            Watermark:Center()

            return Watermark
        end

        Library.KeybindList = function(Self, Params)
            local KeybindList = {}
            Library.KeyList = KeybindList

            local Items = {}
            do
                Items["KeybindList"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 10, 0.5, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Items["KeybindList"]:MakeDraggable()

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["KeybindList"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["KeybindList"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["KeybindList"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Params.Name,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 0, 15),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["KeybindList"].Instance,
                    PaddingTop = UDim.new(0, 4),
                    PaddingBottom = UDim.new(0, 4),
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["KeybindList"].Instance,
                    Position = UDim2.new(0, -2, 0, 20),
                    Size = UDim2.new(1, 4, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = 'Accent' })

                Items["Content"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["KeybindList"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0, 25),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    Padding = UDim.new(0, 2),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            function KeybindList:SetVisibility(Bool)
                Items["KeybindList"].Instance.Visible = Bool
            end

            function KeybindList:Center()
                local AbsPos = Items["KeybindList"].Instance.AbsolutePosition
                Items["KeybindList"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["KeybindList"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + GuiInset)
            end

            function KeybindList:SetText(Text)
                Items["Text"].Instance.Text = Text
            end

            function KeybindList:Add(Key, Name, Mode)
                local CanShowInKeybindsList = true

                local NewKey = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Content"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = string.format("[%s] %s (%s)", Key, Name, Mode),
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 0, 15),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                function NewKey:Set(Key, Name, Mode)
                    NewKey.Instance.Text = string.format("[%s] %s (%s)", Key, Name, Mode)
                end

                function NewKey:SetStatus(Bool)
                    if not CanShowInKeybindsList then
                        Bool = false
                    end

                    NewKey.Instance.Visible = Bool
                end

                function NewKey:SetVis(Bool)
                    CanShowInKeybindsList = Bool
                end

                return NewKey
            end

            KeybindList.Items = Items

            Library:RegisterLayout("KeybindList", {
                Instance = Items["KeybindList"].Instance
            })

            return KeybindList
        end

        Library.Notification = function(Self, Name, Duration, Color)
            local Items = {}
            do
                Items["Notification"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.NotifHolder.Instance,
                    Size = UDim2.new(0, 0, 0, 20),
                    Position = UDim2.new(0, 471, 0, 678),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = 'Section' })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Notification"].Instance,
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })

                Items["Stroke"] = Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Notification"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["Stroke1"] = Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Notification"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Notification"].Instance,
                    Position = UDim2.new(0, -8, 0, 0),
                    Size = UDim2.new(0, 1, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Notification"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Name,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.new(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 2, 0.5, -1),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })
            end

            for Index, Value in Items do
                if Value.Instance:IsA("Frame") then
                    Value.Instance.BackgroundTransparency = 1
                elseif Value.Instance:IsA("TextLabel") then
                    Value.Instance.TextTransparency = 1
                elseif Value.Instance:IsA("UIStroke") then
                    Value.Instance.Transparency = 1
                end
            end

            local Info = TweenInfo.new(0.35, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out, 0, false, 0)

            Library:Thread(function()
                if not Items["Notification"].Instance.Parent then
                    return
                end

                local AbsSize = Items["Notification"].Instance.AbsoluteSize
                Items["Notification"].Instance.AutomaticSize = Enum.AutomaticSize.None
                task.wait()
                if not Items["Notification"].Instance.Parent then
                    return
                end
                Items["Notification"].Instance.Size = UDim2.new(0, AbsSize.X, 0, AbsSize.Y)
                task.wait()
                if not Items["Notification"].Instance.Parent then
                    return
                end
                Items["Notification"].Instance.Size = UDim2.new(0, 0, 0, AbsSize.Y)

                for Index, Value in Items do
                    if Value.Instance:IsA("Frame") then
                        Value:Tween({ BackgroundTransparency = 0 }, Info)
                    elseif Value.Instance:IsA("TextLabel") then
                        Value:Tween({ TextTransparency = 0 }, Info)
                    elseif Value.Instance:IsA("UIStroke") then
                        Value:Tween({ Transparency = 0 }, Info)
                    end
                end

                Items["Notification"]:Tween({ Size = UDim2.new(0, AbsSize.X, 0, AbsSize.Y) }, Info)

                task.delay(Duration + 0.1, function()
                    if not Items["Notification"] or not Items["Notification"].Instance or not Items["Notification"].Instance.Parent then
                        return
                    end

                    for Index, Value in Items do
                        if Value.Instance:IsA("Frame") then
                            Value:Tween({ BackgroundTransparency = 1 })
                        elseif Value.Instance:IsA("TextLabel") then
                            Value:Tween({ TextTransparency = 1 })
                        elseif Value.Instance:IsA("UIStroke") then
                            Value:Tween({ Transparency = 1 })
                        end
                    end

                    Items["Notification"]:Tween({ Size = UDim2.new(0, 0, 0, AbsSize.Y) }, Info)
                    task.wait(0.5)
                    if Items["Notification"] and Items["Notification"].Instance and Items["Notification"].Instance.Parent then
                        Items["Notification"].Instance:Destroy()
                    end
                end)
            end)
        end

        Library.ESPPreview = function(Self, Params)
            local Preview = {
                Player = nil
            }

            local AlignPreviewToWindow = function(Frame)
                local MainWindow = Library.MainWindowFrame

                if not MainWindow then
                    return
                end

                local MainPos = MainWindow.Position
                local MainSize = MainWindow.AbsoluteSize

                Frame.Position = UDim2.new(0, MainPos.X.Offset + MainSize.X + 10, 0, MainPos.Y.Offset)
            end

            local Items = {}
            do
                Items["ESPPreview"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    Position = UDim2.new(0, 860, 0, 430),
                    Size = UDim2.new(0, 258, 0, 334),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Items["ESPPreview"]:MakeDraggable()

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ESPPreview"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ESPPreview"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ESPPreview"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = 'Accent' })

                Items["DarkLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ESPPreview"].Instance,
                    Position = UDim2.new(0, 0, 0, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Light Border"]
                }):AddToTheme({ BackgroundColor3 = 'Light Border' })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ESPPreview"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Params.Name,
                    Size = UDim2.new(0, 0, 0, 15),
                    Position = UDim2.new(0, 10, 0, 6),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Accent' })

                Items["Background"] = Library:Create("TextButton", {
                    Name = "\0",
                    Parent = Items["ESPPreview"].Instance,
                    Active = false,
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 10, 0, 30),
                    Size = UDim2.new(1, -20, 1, -40),
                    Selectable = false,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = 'Section' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["Viewport"] = Library:Create("ViewportFrame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0
                })
            end

            AlignPreviewToWindow(Items["ESPPreview"].Instance)

            local IsVisible = true
            local ApplyVisibility = function(IsWindowOpen)
                Items["ESPPreview"].Instance.Visible = IsVisible and IsWindowOpen
            end

            Library:BindToWindowVisibility(ApplyVisibility)

            function Preview:SetVisibility(Bool)
                IsVisible = Bool
                ApplyVisibility(Library.WindowOpenState)
            end

            function Preview:SetText(Text)
                Items["Text"].Instance.Text = Text
            end

            local ViewportCamera = Instance.new("Camera")

            Items["Viewport"].Instance.CurrentCamera = ViewportCamera
            ViewportCamera.CameraType = Enum.CameraType.Track
            ViewportCamera.Focus = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)
            ViewportCamera.CFrame = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1)

            local PreviewModel = nil
            local RenderObjects = table.create(25)
            local ClonedChildren = {}
            local Connections = {}

            local OFFSET = CFrame.new(0, 2.5, -8.5)

            local BuildToken = 0

            local function IsPreviewChild(Object)
                if not Object then
                    return false
                end
                return Object:IsA("BasePart")
                    or Object:IsA("Accoutrement")
                    or Object:IsA("Shirt")
                    or Object:IsA("Pants")
                    or Object:IsA("ShirtGraphic")
                    or Object:IsA("BodyColors")
                    or Object:IsA("CharacterMesh")
                    or Object:IsA("Humanoid")
            end

            local function SafeClone(Object)
                local Saved = {}
                local function ForceArchivable(Inst)
                    if Inst.Archivable == false then
                        Saved[Inst] = false
                        Inst.Archivable = true
                    end
                    for _, Child in ipairs(Inst:GetChildren()) do
                        ForceArchivable(Child)
                    end
                end

                pcall(ForceArchivable, Object)
                local Ok, Clone = pcall(function()
                    return Object:Clone()
                end)

                for Inst, OrigVal in pairs(Saved) do
                    pcall(function()
                        Inst.Archivable = OrigVal
                    end)
                end

                if Ok and Clone then
                    return Clone
                end
                return nil
            end

            local function MapBaseParts(Orig, Clone, OutParts)
                if Orig:IsA("BasePart") and Clone:IsA("BasePart") then
                    RenderObjects[Orig] = Clone
                    table.insert(OutParts, Orig)
                end
                local OrigChildren = Orig:GetChildren()
                local CloneChildren = Clone:GetChildren()
                local Used = {}
                for _, oc in ipairs(OrigChildren) do
                    for j, cc in ipairs(CloneChildren) do
                        if not Used[j] and oc.ClassName == cc.ClassName and oc.Name == cc.Name then
                            Used[j] = true
                            MapBaseParts(oc, cc, OutParts)
                            break
                        end
                    end
                end
            end

            local function SanitizeClone(Clone, StripAttachments)
                local Descendants = Clone:GetDescendants()
                for i = #Descendants, 1, -1 do
                    local Desc = Descendants[i]
                    if Desc:IsA("LuaSourceContainer")
                        or Desc:IsA("JointInstance")
                        or Desc:IsA("WeldConstraint")
                        or Desc:IsA("RigidConstraint")
                        or Desc:IsA("Constraint")
                        or Desc:IsA("Sound")
                        or Desc:IsA("Animator")
                        or Desc:IsA("ForceField")
                        or Desc:IsA("BodyMover")
                        or (StripAttachments and Desc:IsA("Attachment"))
                    then
                        Desc:Destroy()
                    elseif Desc:IsA("BasePart") then
                        Desc.Anchored = true
                        Desc.CanCollide = false
                        Desc.CanTouch = false
                        Desc.CanQuery = false
                        Desc.Massless = true
                        Desc.LocalTransparencyModifier = 0
                    end
                end

                if Clone:IsA("BasePart") then
                    Clone.Anchored = true
                    Clone.CanCollide = false
                    Clone.CanTouch = false
                    Clone.CanQuery = false
                    Clone.Massless = true
                    Clone.LocalTransparencyModifier = 0
                end
            end

            local function DisconnectAll()
                for _, Connection in ipairs(Connections) do
                    if Connection and Connection.Connected then
                        Connection:Disconnect()
                    end
                end
                table.clear(Connections)
            end

            local function ClearViewport()
                table.clear(RenderObjects)
                table.clear(ClonedChildren)
                for _, Obj in ipairs(Items["Viewport"].Instance:GetChildren()) do
                    if not Obj:IsA("Camera") then
                        Obj:Destroy()
                    end
                end
            end

            function Preview:RemoveObject(Object)
                local Entry = ClonedChildren[Object]
                if Entry then
                    ClonedChildren[Object] = nil
                    for _, OrigPart in ipairs(Entry.Parts) do
                        RenderObjects[OrigPart] = nil
                    end
                    local Clone = Entry.Clone
                    if Clone and Clone:IsDescendantOf(Items["Viewport"].Instance) then
                        pcall(function()
                            Clone:Destroy()
                        end)
                    end
                    return
                end

                local Clone = RenderObjects[Object]
                if not Clone then
                    return
                end

                RenderObjects[Object] = nil
                if Clone:IsDescendantOf(Items["Viewport"].Instance) then
                    pcall(function()
                        Clone:Destroy()
                    end)
                end
            end

            function Preview:AddObject(Object)
                if not IsPreviewChild(Object) or ClonedChildren[Object] then
                    return
                end

                local Clone = SafeClone(Object)
                if not Clone then
                    return
                end

                local TrackedParts = {}
                if Object:IsA("BasePart") or Object:IsA("Accoutrement") then
                    MapBaseParts(Object, Clone, TrackedParts)
                end

                local StripAttachments = Object:IsA("Accoutrement") and Clone:FindFirstChildWhichIsA("WrapLayer", true) == nil
                SanitizeClone(Clone, StripAttachments)

                for _, OrigPart in ipairs(TrackedParts) do
                    local ClonedPart = RenderObjects[OrigPart]
                    if OrigPart and OrigPart.Parent and ClonedPart then
                        ClonedPart.CFrame = OrigPart.CFrame
                    end
                end

                if Clone:IsA("Humanoid") then
                    pcall(function()
                        Clone.EvaluateStateMachine = false
                    end)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.Running, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.RunningNoPhysics, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.StrafingNoPhysics, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.Landed, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.Flying, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.Freefall, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.PlatformStanding, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
                    Clone:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
                    Clone.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                    Clone.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
                end

                ClonedChildren[Object] = {
                    Clone = Clone,
                    Parts = TrackedParts
                }

                return Clone
            end

            function Preview:BuildFromModel(Model)
                BuildToken = BuildToken + 1
                ClearViewport()
                DisconnectAll()

                PreviewModel = Model
                Preview.Player = Model

                if not Model or not Library or not Library.Holder then
                    return
                end

                local Viewmodel = Instance.new("Model")
                Viewmodel.Name = "Viewmodel"
                Viewmodel.Parent = Items["Viewport"].Instance

                local function AddCharacterChild(Object)
                    if not Viewmodel.Parent or not Object or Object.Parent ~= Model or ClonedChildren[Object] then
                        return
                    end
                    if not IsPreviewChild(Object) then
                        return
                    end
                    if Object:IsA("Accoutrement") and not Object:FindFirstChildWhichIsA("BasePart", true) then
                        local PendingConn
                        PendingConn = Library:Connect(Object.ChildAdded, function(Sub)
                            if Sub:IsA("BasePart") then
                                if PendingConn then
                                    PendingConn:Disconnect()
                                    PendingConn = nil
                                end
                                if Viewmodel.Parent and Object.Parent == Model and not ClonedChildren[Object] then
                                    AddCharacterChild(Object)
                                end
                            end
                        end)
                        table.insert(Connections, PendingConn)
                        return
                    end
                    local Clone = self:AddObject(Object)
                    if Clone then
                        Clone.Parent = Viewmodel
                        if Object.Name == "HumanoidRootPart" and Clone:IsA("BasePart") then
                            Viewmodel.PrimaryPart = Clone
                        end
                    end
                end

                for _, Object in ipairs(Model:GetChildren()) do
                    AddCharacterChild(Object)
                end

                local Root = Model:FindFirstChild("HumanoidRootPart") or Model.PrimaryPart
                if Root and ViewportCamera then
                    ViewportCamera.CFrame = CFrame.new(Root.CFrame:ToWorldSpace(OFFSET).Position, Root.Position)
                end

                table.insert(Connections, Library:Connect(Model.ChildAdded, AddCharacterChild))

                table.insert(Connections, Library:Connect(Model.ChildRemoved, function(Object)
                    self:RemoveObject(Object)
                end))
            end

            Library:Connect(RunService.Heartbeat, function()
                if not PreviewModel or not ViewportCamera or not Items["ESPPreview"].Instance.Visible then
                    return
                end

                local Root = PreviewModel:FindFirstChild("HumanoidRootPart") or PreviewModel.PrimaryPart
                if not Root then
                    return
                end

                ViewportCamera.CFrame = CFrame.new(Root.CFrame:ToWorldSpace(OFFSET).Position, Root.Position)

                for Original, Clone in pairs(RenderObjects) do
                    if Original and Original.Parent and Clone and Clone.Parent then
                        Clone.CFrame = Original.CFrame
                    elseif not Original or not Original.Parent then
                        RenderObjects[Original] = nil
                        if Clone and Clone:IsDescendantOf(Items["Viewport"].Instance) then
                            pcall(function()
                                Clone:Destroy()
                            end)
                        end
                    else
                        RenderObjects[Original] = nil
                    end
                end
            end)

            task.spawn(function()
                if not LocalPlayer or not Library or not Library.Holder then
                    return
                end
                local Token = BuildToken
                local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
                if Character then
                    Character:WaitForChild("HumanoidRootPart", 5)
                end
                if Token == BuildToken and Library and Library.Holder and Items["Viewport"] and Items["Viewport"].Instance.Parent and Character and Character.Parent then
                    Preview:BuildFromModel(Character)
                end
            end)

            if LocalPlayer then
                Library:Connect(LocalPlayer.CharacterAdded, function(NewCharacter)
                    BuildToken = BuildToken + 1
                    local Token = BuildToken
                    NewCharacter:WaitForChild("HumanoidRootPart", 5)
                    if Token == BuildToken and Library and Library.Holder and Items["Viewport"] and Items["Viewport"].Instance.Parent and NewCharacter and NewCharacter.Parent and LocalPlayer.Character == NewCharacter then
                        Preview:BuildFromModel(NewCharacter)
                    end
                end)
            end

            Library:OnExit(function()
                BuildToken = BuildToken + 1
                DisconnectAll()
                ClearViewport()
                PreviewModel = nil
                Preview.Player = nil
                Preview.Camera = nil
                if ViewportCamera then
                    pcall(function() ViewportCamera:Destroy() end)
                    ViewportCamera = nil
                end
            end)

            Preview.WindowFrame = Items["ESPPreview"].Instance
            Preview.Background = Items["Background"].Instance
            Preview.Viewport = Items["Viewport"].Instance
            Preview.Camera = ViewportCamera
            Preview.GetViewmodel = function()
                return Items["Viewport"].Instance:FindFirstChild("Viewmodel")
            end

            Library:RegisterLayout("ESPPreview", {
                Instance = Items["ESPPreview"].Instance
            })

            return Preview
        end

        Library.ModeratorList = function(Self, Params)
            local ModeratorList = {
                Entries = {}
            }

            local AlignModeratorListToWindow = function(Frame)
                local MainWindow = Library.MainWindowFrame

                if not MainWindow then
                    return
                end

                local MainPos = MainWindow.Position
                local MainSize = MainWindow.AbsoluteSize

                Frame.Position = UDim2.new(0, MainPos.X.Offset + MainSize.X + 10, 0, MainPos.Y.Offset + 96)
            end

            local Items = {}
            do
                Items["ModeratorList"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    Position = UDim2.new(0, 860, 0, 410),
                    Size = UDim2.new(0, 228, 0, 170),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Items["ModeratorList"]:MakeDraggable()

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ModeratorList"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ModeratorList"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ModeratorList"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = 'Accent' })

                Items["DarkLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ModeratorList"].Instance,
                    Position = UDim2.new(0, 0, 0, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Light Border"]
                }):AddToTheme({ BackgroundColor3 = 'Light Border' })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ModeratorList"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Params.Name,
                    Size = UDim2.new(0, 0, 0, 15),
                    Position = UDim2.new(0, 10, 0, 6),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Accent' })

                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ModeratorList"].Instance,
                    Position = UDim2.new(0, 10, 0, 30),
                    Size = UDim2.new(1, -20, 1, -40),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = 'Section' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["Holder"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Active = true,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 6, 0, 6),
                    Size = UDim2.new(1, -12, 1, -12),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0),
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    ScrollBarThickness = 1,
                    ScrollingDirection = Enum.ScrollingDirection.Y
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    Padding = UDim.new(0, 4),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["Empty"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "No moderators detected",
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, -2, 0, 15),
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = 'Text' })
            end

            AlignModeratorListToWindow(Items["ModeratorList"].Instance)

            local IsVisible = true
            local ApplyVisibility = function()
                Items["ModeratorList"].Instance.Visible = IsVisible
            end

            local UpdateCanvas = function()
                local Layout = Items["Holder"].Instance:FindFirstChildOfClass("UIListLayout")
                if Layout then
                    Items["Holder"].Instance.CanvasSize = UDim2.new(0, 0, 0, Layout.AbsoluteContentSize.Y)
                end
            end

            local UpdateEmptyState = function()
                Items["Empty"].Instance.Visible = next(ModeratorList.Entries) == nil
                UpdateCanvas()
            end

            local Layout = Items["Holder"].Instance:FindFirstChildOfClass("UIListLayout")
            if Layout then
                Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateCanvas)
            end

            function ModeratorList:SetVisibility(Bool)
                IsVisible = Bool
                ApplyVisibility()
            end

            function ModeratorList:Center()
                local AbsPos = Items["ModeratorList"].Instance.AbsolutePosition
                Items["ModeratorList"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["ModeratorList"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + GuiInset)
            end

            function ModeratorList:SetText(Text)
                Items["Text"].Instance.Text = Text
            end

            function ModeratorList:Add(PlayerName, Reason)
                local Entry = ModeratorList.Entries[PlayerName]
                if Entry then
                    Entry:Set(Reason)
                    return Entry
                end

                local EntryItems = {}
                do
                    EntryItems["Row"] = Library:Create("Frame", {
                        Name = "\0",
                        Parent = Items["Holder"].Instance,
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, -2, 0, 28),
                        BorderSizePixel = 0
                    })

                    EntryItems["Name"] = Library:Create("TextLabel", {
                        Name = "\0",
                        FontFace = Library.Font,
                        TextSize = Library.FontSize,
                        Parent = EntryItems["Row"].Instance,
                        TextColor3 = Library.Theme["Accent"],
                        Text = PlayerName,
                        BackgroundTransparency = 1,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Size = UDim2.new(1, 0, 0, 13),
                        BorderSizePixel = 0
                    }):AddToTheme({ TextColor3 = 'Accent' })

                    EntryItems["Reason"] = Library:Create("TextLabel", {
                        Name = "\0",
                        FontFace = Library.Font,
                        TextSize = Library.FontSize,
                        Parent = EntryItems["Row"].Instance,
                        TextColor3 = Library.Theme["Text"],
                        Text = Reason,
                        BackgroundTransparency = 1,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Size = UDim2.new(1, 0, 0, 13),
                        Position = UDim2.new(0, 0, 0, 15),
                        BorderSizePixel = 0
                    }):AddToTheme({ TextColor3 = 'Text' })
                end

                Entry = EntryItems

                function Entry:Set(NewReason)
                    EntryItems["Reason"].Instance.Text = NewReason
                end

                function Entry:Remove()
                    ModeratorList.Entries[PlayerName] = nil
                    EntryItems["Row"].Instance:Destroy()
                    UpdateEmptyState()
                end

                ModeratorList.Entries[PlayerName] = Entry
                UpdateEmptyState()

                return Entry
            end

            function ModeratorList:Remove(PlayerName)
                local Entry = ModeratorList.Entries[PlayerName]
                if not Entry then
                    return
                end

                ModeratorList.Entries[PlayerName] = nil
                Entry["Row"].Instance:Destroy()
                UpdateEmptyState()
            end

            function ModeratorList:Clear()
                for PlayerName, Entry in next, ModeratorList.Entries do
                    ModeratorList.Entries[PlayerName] = nil
                    Entry["Row"].Instance:Destroy()
                end

                UpdateEmptyState()
            end

            ApplyVisibility()
            UpdateEmptyState()

            Library:RegisterLayout("ModeratorList", {
                Instance = Items["ModeratorList"].Instance
            })

            return ModeratorList
        end

        Library.ConsoleLogger = function(Self, Params)
            local Logger = {}
            local CommandCallback = Params.Callback or Params.callback or function() end

            local AlignLoggerToWindow = function(Frame)
                local MainWindow = Library.MainWindowFrame

                if not MainWindow then
                    return
                end

                local MainPos = MainWindow.Position
                local MainSize = MainWindow.AbsoluteSize

                -- Match main window width, keep logger shorter, and place it clearly below the main window.
                Frame.Size = UDim2.new(0, MainSize.X, 0, 220)
                Frame.Position = UDim2.new(0, MainPos.X.Offset, 0, MainPos.Y.Offset + MainSize.Y + 10)
            end

            local Items = {}
            do
                Items["CallLogger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    Visible = true,
                    Position = UDim2.new(0, 860, 0, 132),
                    Size = UDim2.new(0, 474, 0, 262),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Items["CallLogger"]:MakeDraggable()

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CallLogger"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CallLogger"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["CallLogger"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = 'Accent' })

                Items["DarkLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["CallLogger"].Instance,
                    Position = UDim2.new(0, 0, 0, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Light Border"]
                }):AddToTheme({ BackgroundColor3 = 'Light Border' })

                Items["Title"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["CallLogger"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Params.Name,
                    Size = UDim2.new(0, 0, 0, 15),
                    Position = UDim2.new(0, 10, 0, 6),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Accent' })

                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["CallLogger"].Instance,
                    Position = UDim2.new(0, 10, 0, 30),
                    Size = UDim2.new(1, -20, 1, -82),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = 'Section' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["Holder"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0),
                    ScrollBarImageColor3 = Library.Theme["Accent"],
                    MidImage = "rbxassetid://129030709932941",
                    ScrollBarThickness = 1,
                    Size = UDim2.new(1, -16, 1, -8),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 8, 0, 4),
                    BottomImage = "rbxassetid://129030709932941",
                    TopImage = "rbxassetid://129030709932941"
                }):AddToTheme({ ScrollBarImageColor3 = 'Accent' })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    PaddingRight = UDim.new(0, 8)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    Padding = UDim.new(0, 0),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["InputBackground"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["CallLogger"].Instance,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 10, 1, -10),
                    Size = UDim2.new(1, -20, 0, 18),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = 'Element' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["InputBackground"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["InputBackground"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["InputBackground"].Instance,
                    Rotation = -90,
                    Color = ColorSequence.new {
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(172, 172, 172))
                    }
                })

                Items["Input"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["InputBackground"].Instance,
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    PlaceholderText = "type command and press enter",
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    Size = UDim2.new(1, -12, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 6, 0.5, -7),
                    ClearTextOnFocus = false,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    CursorPosition = -1
                }):AddToTheme({ TextColor3 = 'Text' })
            end

            AlignLoggerToWindow(Items["CallLogger"].Instance)

            local IsVisible = true
            local ApplyVisibility = function(IsWindowOpen)
                Items["CallLogger"].Instance.Visible = IsVisible and IsWindowOpen
            end

            Library:BindToWindowVisibility(ApplyVisibility)

            function Logger:SetVisibility(Bool)
                IsVisible = Bool
                ApplyVisibility(Library.WindowOpenState)
            end

            function Logger:Center()
                local AbsPos = Items["CallLogger"].Instance.AbsolutePosition
                Items["CallLogger"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["CallLogger"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + GuiInset)
            end

            function Logger:SetText(Text)
                Items["Title"].Instance.Text = Text
            end

            function Logger:SetCommandCallback(Callback)
                CommandCallback = Callback or function() end
            end

            function Logger:AddError(Text)
                return Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Color3.fromRGB(255, 41, 45),
                    Text = Text,
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, 0, 0, 15),
                    BorderSizePixel = 0
                })
            end

            function Logger:AddWarning(Text)
                return Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Color3.fromRGB(255, 222, 32),
                    Text = Text,
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, 0, 0, 15),
                    BorderSizePixel = 0
                })
            end

            function Logger:AddOutput(Text)
                return Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Color3.fromRGB(255, 222, 32),
                    Text = Text,
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, 0, 0, 15),
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = 'Text' })
            end

            function Logger:Clear()
                Items["InputBackground"]:ChangeItemTheme({ BackgroundColor3 = "Accent" })
                Items["InputBackground"]:Tween({ BackgroundColor3 = Library.Theme.Accent })
                task.wait(0.1)
                Items["InputBackground"]:ChangeItemTheme({ BackgroundColor3 = "Element" })
                Items["InputBackground"]:Tween({ BackgroundColor3 = Library.Theme.Element })

                for Index, Value in Items["Holder"].Instance:GetChildren() do
                    if Value:IsA("TextLabel") then
                        Value:Destroy()
                    end
                end
            end

            Items["Input"]:Connect("FocusLost", function(PressedEnter)
                if not PressedEnter then
                    return
                end

                local Text = Items["Input"].Instance.Text
                Items["Input"].Instance.Text = ""

                if Text == "" then
                    return
                end

                Library:SafeCall(CommandCallback, Text, Logger)
            end)

            Library:RegisterLayout("CallLogger", {
                Instance = Items["CallLogger"].Instance
            })

            return Logger
        end

        Library.RadarWidget = function(Self, Params)
            local Radar = {
                Entries = {},
                Range = 250,
                Visible = true
            }

            local Items = {}
            do
                Items["RadarWidget"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    Visible = true,
                    Position = UDim2.new(0, 860, 0, 132),
                    Size = UDim2.new(0, 220, 0, 262),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = "Background" })

                Items["RadarWidget"]:MakeDraggable()

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RadarWidget"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RadarWidget"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["RadarWidget"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = "Accent" })

                Items["DarkLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["RadarWidget"].Instance,
                    Position = UDim2.new(0, 0, 0, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Light Border"]
                }):AddToTheme({ BackgroundColor3 = "Light Border" })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["RadarWidget"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Params.Name or "Radar",
                    Size = UDim2.new(0, 0, 0, 15),
                    Position = UDim2.new(0, 10, 0, 6),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = "Accent" })

                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["RadarWidget"].Instance,
                    Position = UDim2.new(0, 10, 0, 30),
                    Size = UDim2.new(1, -20, 1, -64),
                    ZIndex = 1,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = "Section" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Items["RadarBounds"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, -6),
                    Size = UDim2.new(1, -20, 1, -20),
                    ZIndex = 1,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = "Element" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RadarBounds"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RadarBounds"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Items["CenterDot"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["RadarBounds"].Instance,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    Size = UDim2.new(0, 6, 0, 6),
                    ZIndex = 3,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = "Accent" })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["CenterDot"].Instance,
                    CornerRadius = UDim.new(1, 0)
                })

                for _, LineData in next, {
                    { Name = "CrossX",     Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.5, 0) },
                    { Name = "CrossY",     Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(0.5, 0, 0, 0) },
                    { Name = "GridTop",    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.25, 0) },
                    { Name = "GridBottom", Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.75, 0) },
                    { Name = "GridLeft",   Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(0.25, 0, 0, 0) },
                    { Name = "GridRight",  Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(0.75, 0, 0, 0) }
                } do
                    Items[LineData.Name] = Library:Create("Frame", {
                        Name = "\0",
                        Parent = Items["RadarBounds"].Instance,
                        Size = LineData.Size,
                        Position = LineData.Position,
                        ZIndex = 2,
                        BorderSizePixel = 0,
                        BackgroundColor3 = Library.Theme["Outline"],
                        BackgroundTransparency = LineData.Name:find("Cross") and 0.3 or 0.55
                    }):AddToTheme({ BackgroundColor3 = "Outline" })
                end

                Items["Footer"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["RadarWidget"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "0 contacts | 250 studs",
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 10, 1, -8),
                    Size = UDim2.new(1, -20, 0, 15),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Text" })
            end

            local function ApplyVisibility()
                Items["RadarWidget"].Instance.Visible = Radar.Visible
            end

            local function CreateEntry(Key)
                local Entry = {}

                Entry.Dot = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["RadarBounds"].Instance,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    Size = UDim2.new(0, 4, 0, 4),
                    ZIndex = 4,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = "Accent" })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Entry.Dot.Instance,
                    CornerRadius = UDim.new(0, 1)
                })

                Radar.Entries[Key] = Entry
                return Entry
            end

            Library:BindToWindowVisibility(ApplyVisibility)

            function Radar:SetVisibility(Bool)
                Radar.Visible = Bool
                ApplyVisibility()
            end

            function Radar:Center()
                local AbsPos = Items["RadarWidget"].Instance.AbsolutePosition
                Items["RadarWidget"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["RadarWidget"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + GuiInset)
            end

            function Radar:SetText(Text)
                Items["Text"].Instance.Text = Text
            end

            function Radar:SetFooter(Text)
                Items["Footer"].Instance.Text = Text
            end

            function Radar:SetRange(Value)
                Radar.Range = Value
                Radar:SetFooter(("%d contacts | %d studs"):format(0, math.floor(Value or 0)))
            end

            function Radar:SetSweep(Angle)
                return Angle
            end

            function Radar:SetHeading(Angle)
                return Angle
            end

            function Radar:Upsert(Key, Data)
                local Entry = Radar.Entries[Key] or CreateEntry(Key)
                local Dot = Entry.Dot.Instance
                local Position = Data and Data.Position
                local Size = Data and Data.Size
                local Visible = Data and Data.Visible
                local Transparency = Data and Data.Transparency

                if typeof(Position) == "Vector2" then
                    Dot.Position = UDim2.new(0, Position.X, 0, Position.Y)
                end

                if typeof(Size) == "number" then
                    Dot.Size = UDim2.new(0, Size, 0, Size)
                end

                if typeof(Transparency) == "number" then
                    Dot.BackgroundTransparency = Transparency
                else
                    Dot.BackgroundTransparency = 0
                end

                Dot.Visible = Visible ~= false
                return Entry
            end

            function Radar:Remove(Key)
                local Entry = Radar.Entries[Key]
                if not Entry then
                    return
                end

                Radar.Entries[Key] = nil
                Entry.Dot.Instance:Destroy()
            end

            function Radar:Clear()
                for Key, Entry in next, Radar.Entries do
                    Radar.Entries[Key] = nil
                    Entry.Dot.Instance:Destroy()
                end
            end

            function Radar:GetBounds()
                return Items["RadarBounds"].Instance.AbsoluteSize
            end

            Radar.Items = Items

            Library:RegisterLayout("RadarWidget", {
                Instance = Items["RadarWidget"].Instance
            })

            Radar:Center()

            return Radar
        end

        Library.TargetIndicator = function(Self)
            local Indicator = {}

            local Items = {}
            do
                Items["TargetIndicator"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    Position = UDim2.new(0.4242021143436432, 0, 0.7932242751121521, 0),
                    Size = UDim2.new(0, 256, 0, 80),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Items["TargetIndicator"]:MakeDraggable()

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["TargetIndicator"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["TargetIndicator"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["Avatar"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["TargetIndicator"].Instance,
                    Image = "rbxasset://textures/ui/GuiImagePlaceholder.png",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 10, 0, 10),
                    Size = UDim2.new(0, 60, 0, 60),
                    BorderSizePixel = 0
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Avatar"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Avatar"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["Healthbar"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["TargetIndicator"].Instance,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 80, 1, -10),
                    Size = UDim2.new(1, -90, 0, 10),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = 'Section' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Healthbar"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["HealthbarFill"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Healthbar"].Instance,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(70, 255, 144)
                })

                Items["Value"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["HealthbarFill"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "100/100",
                    Size = UDim2.new(0, 0, 0, 15),
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -4, 0.5, -1),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Value"].Instance,
                    LineJoinMode = Enum.LineJoinMode.Miter
                })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["HealthbarFill"].Instance,
                    Rotation = -90,
                    Color = ColorSequence.new {
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(172, 172, 172))
                    }
                })

                Items["Stuff"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["TargetIndicator"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 80, 0, 10),
                    Size = UDim2.new(1, -90, 0, 15),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y
                })

                Items["Name"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Stuff"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "sametexe009",
                    Size = UDim2.new(1, -90, 0, 15),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 80, 0, 10),
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = 'Text' })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Stuff"].Instance,
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            local HealthConnection = nil
            local BoundTarget = nil
            local BoundHumanoid = nil

            function Indicator:SetVisibility(Bool)
                Items["TargetIndicator"].Instance.Visible = Bool
            end

            function Indicator:Center()
                local AbsPos = Items["TargetIndicator"].Instance.AbsolutePosition
                Items["TargetIndicator"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["TargetIndicator"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + GuiInset)
            end

            function Indicator:SetPosition(Position)
                Items["TargetIndicator"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["TargetIndicator"].Instance.Position = Position
            end

            function Indicator:GetBounds()
                local TargetInst = Items["TargetIndicator"].Instance
                return TargetInst.AbsolutePosition, TargetInst.AbsoluteSize
            end

            function Indicator:ResetConnection()
                if HealthConnection then
                    HealthConnection:Disconnect()
                    HealthConnection = nil
                end
                BoundTarget = nil
                BoundHumanoid = nil
            end

            Library:OnExit(function()
                Indicator:ResetConnection()
            end)

            function Indicator:SetTarget(Target)
                Indicator:ResetConnection()

                if not Target then
                    Items["Name"].Instance.Text = "No target selected"
                    Items["Avatar"].Instance.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
                    Items["Value"].Instance.Text = "0/0"
                    Items["HealthbarFill"]:Tween({ Size = UDim2.new(0, 0, 1, 0) })
                    return false
                end

                local Name = Target.Name

                Items["Name"].Instance.Text = Name
                local ThumbOk, ThumbUrl = pcall(Players.GetUserThumbnailAsync, Players, Target.UserId,
                    Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
                Items["Avatar"].Instance.Image = (ThumbOk and ThumbUrl) or "rbxasset://textures/ui/GuiImagePlaceholder.png"

                local Character = Target.Character
                local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
                if not Humanoid then
                    Items["Value"].Instance.Text = "0/0"
                    Items["HealthbarFill"]:Tween({ Size = UDim2.new(0, 0, 1, 0) })
                    return false
                end

                BoundTarget = Target
                BoundHumanoid = Humanoid

                local function UpdateHealth(Health)
                    if BoundTarget ~= Target or BoundHumanoid ~= Humanoid then
                        return
                    end
                    local MaxHealth = Humanoid.MaxHealth
                    local SafeMaxHealth = math.max(MaxHealth, 1)
                    local SafeHealth = math.max(Health, 0)
                    local DisplayHealth = math.floor(SafeHealth + 0.5)
                    local DisplayMaxHealth = math.floor(math.max(MaxHealth, 0) + 0.5)

                    Items["Value"].Instance.Text = DisplayHealth .. "/" .. DisplayMaxHealth

                    local HealthPercent = math.clamp(SafeHealth / SafeMaxHealth, 0, 1)
                    Items["HealthbarFill"]:Tween({ Size = UDim2.new(HealthPercent, 0, 1, 0) })
                end

                UpdateHealth(Humanoid.Health)
                HealthConnection = Library:Connect(Humanoid.HealthChanged, UpdateHealth)
                return true
            end

            function Indicator:AddItem(Text)
                return Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Stuff"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Text,
                    Size = UDim2.new(1, -90, 0, 15),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 80, 0, 24),
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = 'Text' })
            end

            Library:RegisterLayout("TargetIndicator", {
                Instance = Items["TargetIndicator"].Instance
            })

            Indicator:Center()

            return Indicator
        end

        Library.ChargeShotWidget = function(Self, Params)
            local Widget = {
                Visible = false,
                Minimum = 1,
                Maximum = 30,
            }

            local Items = {}
            do
                Items["ChargeShotWidget"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    Visible = false,
                    Position = UDim2.new(0.4242021143436432, 40, 0.7932242751121521, 82),
                    Size = UDim2.new(0, 176, 0, 44),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = "Background" })

                Items["ChargeShotWidget"]:MakeDraggable()

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ChargeShotWidget"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ChargeShotWidget"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ChargeShotWidget"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = "Accent" })

                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ChargeShotWidget"].Instance,
                    Position = UDim2.new(0, 0, 0, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Light Border"]
                }):AddToTheme({ BackgroundColor3 = "Light Border" })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ChargeShotWidget"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Params and Params.Name or "Charge Shot",
                    Size = UDim2.new(0, 0, 0, 15),
                    Position = UDim2.new(0, 9, 0, 6),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = "Accent" })

                Items["Value"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ChargeShotWidget"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "x1",
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -9, 0, 6),
                    Size = UDim2.new(0, 32, 0, 15),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Text" })

                Items["Bar"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ChargeShotWidget"].Instance,
                    Position = UDim2.new(0, 10, 0, 26),
                    Size = UDim2.new(0, 154, 0, 8),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = "Section" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Bar"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Bar"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Items["Fill"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Bar"].Instance,
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 45, 45)
                })
            end

            local function UpdateValueText(Value)
                Items["Value"].Instance.Text = ("x%d"):format(math.floor(Value + 0.5))
            end

            function Widget:SetVisibility(Bool)
                Widget.Visible = Bool and true or false
                Items["ChargeShotWidget"].Instance.Visible = Widget.Visible
            end

            function Widget:Center()
                local AbsPos = Items["ChargeShotWidget"].Instance.AbsolutePosition
                Items["ChargeShotWidget"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["ChargeShotWidget"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + GuiInset)
            end

            function Widget:SetText(Text)
                Items["Text"].Instance.Text = Text
            end

            function Widget:SetPosition(Position)
                Items["ChargeShotWidget"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["ChargeShotWidget"].Instance.Position = Position
            end

            function Widget:SetRange(Minimum, Maximum)
                Widget.Minimum = tonumber(Minimum) or 1
                Widget.Maximum = math.max(tonumber(Maximum) or 30, Widget.Minimum)
                return Widget
            end

            function Widget:SetValue(Value)
                local Min = Widget.Minimum
                local Max = Widget.Maximum
                local SafeValue = math.clamp(tonumber(Value) or Min, Min, Max)
                local Alpha = Max > Min and ((SafeValue - Min) / (Max - Min)) or 1

                Items["Fill"].Instance.Size = UDim2.new(Alpha, 0, 1, 0)
                UpdateValueText(SafeValue)
            end

            function Widget:SetAlpha(Alpha)
                local SafeAlpha = math.clamp(tonumber(Alpha) or 0, 0, 1)
                local Min = Widget.Minimum
                local Max = Widget.Maximum
                local Value = Min + ((Max - Min) * SafeAlpha)

                Items["Fill"].Instance.Size = UDim2.new(SafeAlpha, 0, 1, 0)
                UpdateValueText(Value)
            end

            function Widget:SetFillColor(Color)
                if typeof(Color) == "Color3" then
                    Items["Fill"].Instance.BackgroundColor3 = Color
                end
            end

            Widget.Items = Items

            Library:RegisterLayout("ChargeShotWidget", {
                Instance = Items["ChargeShotWidget"].Instance
            })

            Widget:Center()
            Widget:SetValue(Widget.Minimum)

            return Widget
        end

        Library.StatListWidget = function(Self, Params)
            local Widget = {
                Visible = true,
                MinimumSize = Vector2.new(208, 102),
            }

            local Items = {}
            do
                Items["StatListWidget"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    Visible = true,
                    Position = UDim2.new(0, 860, 0, 916),
                    Size = UDim2.fromOffset(Widget.MinimumSize.X, Widget.MinimumSize.Y),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = "Background" })

                Items["StatListWidget"]:MakeDraggable()

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["StatListWidget"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["StatListWidget"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["StatListWidget"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = "Accent" })

                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["StatListWidget"].Instance,
                    Position = UDim2.new(0, 0, 0, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Light Border"]
                }):AddToTheme({ BackgroundColor3 = "Light Border" })

                Items["Title"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["StatListWidget"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Params and Params.Name or "Stats",
                    Position = UDim2.new(0, 9, 0, 6),
                    Size = UDim2.new(1, -18, 0, 15),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Accent" })

                Items["Content"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["StatListWidget"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    Position = UDim2.new(0, 9, 0, 24),
                    Size = UDim2.new(1, -18, 1, -30),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    TextWrapped = false,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Text" })
            end

            local function ApplyVisibility()
                Items["StatListWidget"].Instance.Visible = Widget.Visible
            end

            Library:BindToWindowVisibility(ApplyVisibility)

            function Widget:SetVisibility(Bool)
                Widget.Visible = Bool and true or false
                ApplyVisibility()
            end

            function Widget:Center()
                local AbsPos = Items["StatListWidget"].Instance.AbsolutePosition
                Items["StatListWidget"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["StatListWidget"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + GuiInset)
            end

            function Widget:SetText(Text)
                Items["Title"].Instance.Text = tostring(Text or "")
            end

            function Widget:SetPosition(Position)
                Items["StatListWidget"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["StatListWidget"].Instance.Position = Position
            end

            function Widget:SetLines(Lines)
                if type(Lines) == "table" then
                    Items["Content"].Instance.Text = table.concat(Lines, "\n")
                else
                    Items["Content"].Instance.Text = tostring(Lines or "")
                end
            end

            function Widget:GetBounds()
                local TargetInst = Items["StatListWidget"].Instance
                return TargetInst.AbsolutePosition, TargetInst.AbsoluteSize
            end

            Widget.Items = Items

            Library:RegisterLayout("StatListWidget", {
                Instance = Items["StatListWidget"].Instance
            })

            Widget:Center()
            Widget:SetLines({})

            return Widget
        end

        Library.InventoryViewer = function(Self, Params)
            local Viewer = {
                Visible = true,
                Entries = {},
                Sections = {},
                Columns = 4,
                MinimumSize = Vector2.new(336, 140),
                MaximumWidth = 420,
                MaximumHeight = 460,
                CellSize = Vector2.new(62, 70),
                CellPadding = 4,
                HeaderHeight = 48,
                ScrollBarThickness = 2,
                MinimumVisibleRows = 1,
                SectionSpacing = 4,
                SectionHeaderHeight = 14,
            }

            local Items = {}
            do
                Items["InventoryViewer"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    Visible = true,
                    Position = UDim2.new(0, 860, 0, 776),
                    Size = UDim2.new(0, Viewer.MinimumSize.X, 0, Viewer.MinimumSize.Y),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = "Background" })

                Items["InventoryViewer"]:MakeDraggable()
                Items["InventoryViewer"]:MakeResizeable(Viewer.MinimumSize)

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["InventoryViewer"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["InventoryViewer"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["InventoryViewer"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = "Accent" })

                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["InventoryViewer"].Instance,
                    Position = UDim2.new(0, 0, 0, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Light Border"]
                }):AddToTheme({ BackgroundColor3 = "Light Border" })

                Items["Title"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["InventoryViewer"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Params and Params.Name or "Inventory Viewer",
                    Position = UDim2.new(0, 9, 0, 6),
                    Size = UDim2.new(1, -18, 0, 15),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Accent" })

                Items["Summary"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["InventoryViewer"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "0 items, $0",
                    Position = UDim2.new(0, 9, 0, 20),
                    Size = UDim2.new(1, -18, 0, 14),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Text" })

                Items["Target"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["InventoryViewer"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "No target selected",
                    Position = UDim2.new(0, 9, 0, 22),
                    Size = UDim2.new(1, -18, 0, 14),
                    BackgroundTransparency = 1,
                    TextTransparency = 0.35,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Text" })

                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["InventoryViewer"].Instance,
                    Position = UDim2.new(0, 9, 0, Viewer.HeaderHeight),
                    Size = UDim2.new(1, -18, 1, -(Viewer.HeaderHeight + 9)),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = "Section" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Items["Holder"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0),
                    ScrollBarImageColor3 = Library.Theme["Accent"],
                    ScrollBarThickness = Viewer.ScrollBarThickness,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 8, 0, 6),
                    Size = UDim2.new(1, -18, 1, -12),
                    ScrollingDirection = Enum.ScrollingDirection.Y
                }):AddToTheme({ ScrollBarImageColor3 = "Accent" })

                Items["Content"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    AnchorPoint = Vector2.new(0.5, 0),
                    Position = UDim2.new(0.5, 0, 0, 0),
                    Size = UDim2.fromOffset(0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0
                })

                Items["ContentList"] = Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    Padding = UDim.new(0, Viewer.SectionSpacing),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
            end

            local function ApplyVisibility()
                Items["InventoryViewer"].Instance.Visible = Viewer.Visible
            end

            local function RecalculateLayout()
                local Holder = Items["Holder"].Instance
                local Columns = math.max(math.floor(Viewer.Columns or 4), 1)
                local CellWidth = Viewer.CellSize.X
                local CellHeight = Viewer.CellSize.Y
                local Padding = Viewer.CellPadding
                local Frame = Items["InventoryViewer"].Instance
                local UsedWidth = (Columns * CellWidth) + (math.max(Columns - 1, 0) * Padding)
                local SectionWidth = UsedWidth + 12
                local ContentHeight = 0
                local VisibleSectionCount = 0

                for _, Section in ipairs(Viewer.Sections) do
                    local EntryCount = #(Section.Entries or {})
                    local Rows = EntryCount > 0 and math.max(math.ceil(EntryCount / Columns), 1) or 0
                    local GridHeight = Rows > 0 and ((Rows * CellHeight) + (math.max(Rows - 1, 0) * Padding)) or 0
                    local SectionHeight = Viewer.SectionHeaderHeight + 4

                    if Section.EmptyLabel and Section.EmptyLabel.Instance then
                        Section.EmptyLabel.Instance.Visible = EntryCount == 0
                    end
                    if Section.Content and Section.Content.Instance then
                        Section.Content.Instance.Visible = EntryCount > 0
                        Section.Content.Instance.Size = UDim2.fromOffset(UsedWidth, GridHeight)
                    end
                    if Section.Grid and Section.Grid.Instance then
                        Section.Grid.Instance.FillDirectionMaxCells = Columns
                    end
                    if Section.Title and Section.Title.Instance then
                        if EntryCount > 0 then
                            Section.Title.Instance.Text = ("%s (%d)"):format(Section.Name or "Section", EntryCount)
                        else
                            Section.Title.Instance.Text = tostring(Section.Name or "Section")
                        end
                    end

                    if EntryCount > 0 then
                        SectionHeight = SectionHeight + GridHeight + 2
                    elseif Section.EmptyLabel and Section.EmptyLabel.Instance then
                        SectionHeight = SectionHeight + 14
                    end

                    if Section.Frame and Section.Frame.Instance then
                        Section.Frame.Instance.Size = UDim2.fromOffset(SectionWidth, SectionHeight)
                    end

                    ContentHeight = ContentHeight + SectionHeight
                    VisibleSectionCount = VisibleSectionCount + 1
                end

                if VisibleSectionCount > 1 then
                    ContentHeight = ContentHeight + ((VisibleSectionCount - 1) * Viewer.SectionSpacing)
                end

                local FramePaddingX = 36
                local FramePaddingY = 21
                local AvailableHeight = math.max(Frame.AbsoluteSize.Y - Viewer.HeaderHeight - FramePaddingY, 0)
                local NeedsScrollbar = ContentHeight > (AvailableHeight + 1)
                local DesiredWidth = math.clamp(
                    SectionWidth + FramePaddingX + (NeedsScrollbar and Viewer.ScrollBarThickness or 0),
                    Viewer.MinimumSize.X,
                    Viewer.MaximumWidth
                )
                local DesiredHeight = math.clamp(ContentHeight + Viewer.HeaderHeight + FramePaddingY,
                    Viewer.MinimumSize.Y,
                    Viewer.MaximumHeight)

                Items["Content"].Instance.Size = UDim2.fromOffset(SectionWidth, ContentHeight)
                Items["Content"].Instance.Position = UDim2.new(0.5, 0, 0, 0)
                Holder.CanvasSize = UDim2.new(0, 0, 0, ContentHeight)
                Holder.ScrollBarThickness = NeedsScrollbar and Viewer.ScrollBarThickness or 0

                if math.abs(Frame.AbsoluteSize.X - DesiredWidth) > 1
                    or math.abs(Frame.AbsoluteSize.Y - DesiredHeight) > 1
                then
                    Items["InventoryViewer"]:Tween(
                        { Size = UDim2.fromOffset(DesiredWidth, DesiredHeight) },
                        TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                    )
                end
            end

            local function ClearEntries()
                for _, Section in ipairs(Viewer.Sections) do
                    if Section and Section.Frame and Section.Frame.Instance then
                        Section.Frame.Instance:Destroy()
                    end
                end
                table.clear(Viewer.Entries)
                table.clear(Viewer.Sections)
            end

            local function CreateEntry(Section, Data)
                local Entry = {}
                local Amount = tonumber(Data.Amount) or 1
                local AmountText = Amount > 1 and ("x" .. tostring(math.floor(Amount + 0.5))) or ""

                Entry.Frame = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Section.Content.Instance,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = "Element" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Entry.Frame.Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Entry.Frame.Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Entry.Image = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Entry.Frame.Instance,
                    Image = Data.Image or "rbxasset://textures/ui/GuiImagePlaceholder.png",
                    AnchorPoint = Vector2.new(0.5, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0, 6),
                    Size = UDim2.new(1, -14, 1, -30),
                    BorderSizePixel = 0
                })

                Entry.Image.Instance.ScaleType = Enum.ScaleType.Fit

                Entry.Name = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = math.max(Library.FontSize - 2, 9),
                    Parent = Entry.Frame.Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = tostring(Data.DisplayName or Data.Name or ""),
                    Position = UDim2.new(0, 4, 1, -22),
                    Size = UDim2.new(1, -8, 0, 12),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    TextTruncate = Enum.TextTruncate.AtEnd
                }):AddToTheme({ TextColor3 = "Text" })

                Entry.Amount = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = math.max(Library.FontSize - 2, 9),
                    Parent = Entry.Frame.Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = AmountText,
                    AnchorPoint = Vector2.new(1, 1),
                    Position = UDim2.new(1, -4, 1, -4),
                    Size = UDim2.new(1, -8, 0, 12),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Accent" })

                Viewer.Entries[#Viewer.Entries + 1] = Entry
                Section.Entries[#Section.Entries + 1] = Entry
                return Entry
            end

            local function CreateSection(Data)
                local Section = {
                    Name = tostring(Data.Name or "Section"),
                    Entries = {},
                }

                Section.Frame = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromOffset(0, 0),
                    BorderSizePixel = 0
                })

                Section.Title = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = 9,
                    Parent = Section.Frame.Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Section.Name,
                    Position = UDim2.new(0, 2, 0, 0),
                    Size = UDim2.new(1, -4, 0, Viewer.SectionHeaderHeight),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Accent" })

                Section.Divider = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Section.Frame.Instance,
                    Position = UDim2.new(0, 0, 0, Viewer.SectionHeaderHeight),
                    Size = UDim2.new(1, 0, 0, 1),
                    BackgroundColor3 = Library.Theme["Light Border"],
                    BorderSizePixel = 0
                }):AddToTheme({ BackgroundColor3 = "Light Border" })

                Section.Content = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Section.Frame.Instance,
                    Position = UDim2.new(0.5, 0, 0, Viewer.SectionHeaderHeight + 4),
                    AnchorPoint = Vector2.new(0.5, 0),
                    Size = UDim2.fromOffset(0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0
                })

                Section.Grid = Library:Create("UIGridLayout", {
                    Name = "\0",
                    Parent = Section.Content.Instance,
                    CellSize = UDim2.fromOffset(Viewer.CellSize.X, Viewer.CellSize.Y),
                    CellPadding = UDim2.fromOffset(Viewer.CellPadding, Viewer.CellPadding),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Section.EmptyLabel = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = math.max(Library.FontSize - 1, 10),
                    Parent = Section.Frame.Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = "None",
                    Position = UDim2.new(0, 2, 0, Viewer.SectionHeaderHeight + 5),
                    Size = UDim2.new(1, -4, 0, 12),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    Visible = false
                }):AddToTheme({ TextColor3 = "Inactive Text" })

                Viewer.Sections[#Viewer.Sections + 1] = Section
                return Section
            end

            Library:BindToWindowVisibility(ApplyVisibility)

            Items["InventoryViewer"].Instance:GetPropertyChangedSignal("AbsoluteSize"):Connect(RecalculateLayout)
            Items["ContentList"].Instance:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(RecalculateLayout)
            Library:Connect(UserInputService.InputBegan, function(Input, Processed)
                if Processed or not Viewer.Visible then
                    return
                end

                if UserInputService:GetFocusedTextBox() then
                    return
                end

                local Holder = Items["Holder"].Instance
                local MaxScroll = math.max(Holder.CanvasSize.Y.Offset - Holder.AbsoluteWindowSize.Y, 0)
                if MaxScroll <= 0 then
                    return
                end

                local Step = Viewer.CellSize.Y + Viewer.CellPadding
                if Input.KeyCode == Enum.KeyCode.Up then
                    Holder.CanvasPosition = Vector2.new(0, math.max(Holder.CanvasPosition.Y - Step, 0))
                elseif Input.KeyCode == Enum.KeyCode.Down then
                    Holder.CanvasPosition = Vector2.new(0, math.min(Holder.CanvasPosition.Y + Step, MaxScroll))
                end
            end)

            function Viewer:SetVisibility(Bool)
                Viewer.Visible = Bool and true or false
                ApplyVisibility()
            end

            function Viewer:Center()
                local AbsPos = Items["InventoryViewer"].Instance.AbsolutePosition
                Items["InventoryViewer"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["InventoryViewer"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + GuiInset)
            end

            function Viewer:SetPosition(Position)
                Items["InventoryViewer"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["InventoryViewer"].Instance.Position = Position
            end

            function Viewer:GetBounds()
                local TargetInst = Items["InventoryViewer"].Instance
                return TargetInst.AbsolutePosition, TargetInst.AbsoluteSize
            end

            function Viewer:SetText(Text)
                Items["Title"].Instance.Text = tostring(Text or "")
            end

            function Viewer:SetSummary(Text)
                local SummaryText = tostring(Text or "")
                local ShowSummary = SummaryText ~= ""

                Items["Summary"].Instance.Visible = ShowSummary
                Items["Summary"].Instance.Text = SummaryText
                Items["Target"].Instance.Position = ShowSummary and UDim2.new(0, 9, 0, 34) or UDim2.new(0, 9, 0, 22)
                Viewer.HeaderHeight = ShowSummary and 60 or 48
                Items["Background"].Instance.Position = UDim2.new(0, 9, 0, Viewer.HeaderHeight)
                Items["Background"].Instance.Size = UDim2.new(1, -18, 1, -(Viewer.HeaderHeight + 9))
                RecalculateLayout()
            end

            function Viewer:SetTarget(Text)
                Items["Target"].Instance.Text = tostring(Text or "")
            end

            function Viewer:Clear()
                ClearEntries()
                RecalculateLayout()
            end

            function Viewer:SetSections(List)
                ClearEntries()

                for _, SectionData in ipairs(List or {}) do
                    local Section = CreateSection(SectionData)
                    for _, Data in ipairs(SectionData.Entries or {}) do
                        CreateEntry(Section, Data)
                    end
                end

                RecalculateLayout()
            end

            function Viewer:SetItems(List)
                Viewer:SetSections({
                    {
                        Name = "Items",
                        Entries = List or {},
                    }
                })
            end

            Viewer.Items = Items

            Library:RegisterLayout("InventoryViewer", {
                Instance = Items["InventoryViewer"].Instance
            })

            Viewer:Center()
            RecalculateLayout()

            return Viewer
        end

        Library.SpotifyPlayer = function(Self)
            local Spotify = {}

            local Request = request
                or http_request
                or (syn and syn.request)
                or (getgenv and getgenv().http and getgenv().http.request)
            local GetCustomAsset = getcustomasset or getsynasset

            local SpotifyFolder = Library.Directory .. "/Spotify"
            local CacheFolder = SpotifyFolder .. "/Cache"
            local TokenPath = Library.Directory .. "/token.txt"
            local PlaceholderImage = "rbxasset://textures/ui/GuiImagePlaceholder.png"
            local PollInterval = 1

            if not isfolder(SpotifyFolder) then
                makefolder(SpotifyFolder)
            end

            if not isfolder(CacheFolder) then
                makefolder(CacheFolder)
            end

            local function ReadToken()
                if not isfile(TokenPath) then
                    writefile(TokenPath, "")
                    return ""
                end

                return (readfile(TokenPath):gsub("^%s*(.-)%s*$", "%1"))
            end

            local function DecodeTokenConfig(RawToken)
                local CleanToken = (RawToken or ""):gsub("^%s*(.-)%s*$", "%1")
                if CleanToken == "" then
                    return {
                        Raw = "",
                        AccessToken = "",
                        RefreshToken = "",
                        ClientId = "",
                        ClientSecret = "",
                        ExpiresAt = 0,
                        LyricsApi = "",
                        LyricsFormat = "raw"
                    }
                end

                if CleanToken:sub(1, 1) ~= "{" then
                    return {
                        Raw = CleanToken,
                        AccessToken = CleanToken,
                        RefreshToken = "",
                        ClientId = "",
                        ClientSecret = "",
                        ExpiresAt = math.huge,
                        LyricsApi = "",
                        LyricsFormat = "raw"
                    }
                end

                local DecodeSuccess, Parsed = pcall(HttpService.JSONDecode, HttpService, CleanToken)
                if not DecodeSuccess or type(Parsed) ~= "table" then
                    return {
                        Raw = CleanToken,
                        AccessToken = "",
                        RefreshToken = "",
                        ClientId = "",
                        ClientSecret = "",
                        ExpiresAt = 0,
                        LyricsApi = "",
                        LyricsFormat = "raw",
                        ParseFailed = true
                    }
                end

                return {
                    Raw = CleanToken,
                    AccessToken = tostring(Parsed.access_token or Parsed.token or ""):gsub("^%s*(.-)%s*$", "%1"),
                    RefreshToken = tostring(Parsed.refresh_token or ""):gsub("^%s*(.-)%s*$", "%1"),
                    ClientId = tostring(Parsed.client_id or ""):gsub("^%s*(.-)%s*$", "%1"),
                    ClientSecret = tostring(Parsed.client_secret or ""):gsub("^%s*(.-)%s*$", "%1"),
                    ExpiresAt = tonumber(Parsed.expires_at) or 0,
                    LyricsApi = tostring(Parsed.lyrics_api or ""):gsub("^%s*(.-)%s*$", "%1"),
                    LyricsFormat = tostring(Parsed.lyrics_format or "raw"):gsub("^%s*(.-)%s*$", "%1")
                }
            end

            local function EncodeTokenConfig(Config)
                if not Config then
                    return ""
                end

                if (Config.RefreshToken or "") == "" then
                    return Config.AccessToken or ""
                end

                local EncodeSuccess, Encoded = pcall(HttpService.JSONEncode, HttpService, {
                    access_token = Config.AccessToken or "",
                    refresh_token = Config.RefreshToken or "",
                    client_id = Config.ClientId or "",
                    client_secret = Config.ClientSecret or "",
                    expires_at = math.floor(tonumber(Config.ExpiresAt) or 0),
                    lyrics_api = Config.LyricsApi or "",
                    lyrics_format = Config.LyricsFormat or "raw"
                })

                return EncodeSuccess and Encoded or ""
            end

            local function WriteToken(ConfigOrToken)
                if type(ConfigOrToken) == "table" then
                    writefile(TokenPath, EncodeTokenConfig(ConfigOrToken))
                    return
                end

                writefile(TokenPath, ConfigOrToken or "")
            end

            local TokenConfig = DecodeTokenConfig(ReadToken())
            local Token = TokenConfig.AccessToken

            local CollapsedSize = UDim2.new(0, 248, 0, 88)
            local ExpandedSize = UDim2.new(0, 540, 0, 250)
            local ResultButtons = {}
            local SearchResults = {}
            local SearchTrackResults = {}
            local CurrentTrack
            local IsExpanded = false
            local Seeking = false
            local SearchRequestId = 0
            local SearchDelay = 0.25
            local UpdateQueueCanvas

            local Items = {}
            do
                local function CreateControlButton(Key, Parent, Image, FrameSize, IconSize, IconOffsetY)
                    Items[Key] = Library:Create("TextButton", {
                        Name = "\0",
                        Parent = Parent,
                        Size = UDim2.new(0, FrameSize, 0, 20),
                        BorderSizePixel = 0,
                        AutoButtonColor = false,
                        BackgroundTransparency = 1,
                        Text = ""
                    })

                    Items[Key].Icon = Library:Create("ImageLabel", {
                        Name = "\0",
                        Parent = Items[Key].Instance,
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, IconOffsetY or 0),
                        Size = UDim2.new(0, IconSize, 0, IconSize),
                        BorderSizePixel = 0,
                        BackgroundTransparency = 1,
                        Image = Image,
                        ImageColor3 = Library.Theme["Text"]
                    }):AddToTheme({ ImageColor3 = "Text" })
                end

                Items["SpotifyPlayer"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    Position = UDim2.new(0, 30, 0, 240),
                    Size = CollapsedSize,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"],
                    ClipsDescendants = true
                }):AddToTheme({ BackgroundColor3 = "Background" })

                Items["SpotifyPlayer"]:MakeDraggable()

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["SpotifyPlayer"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["SpotifyPlayer"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["SpotifyPlayer"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = "Accent" })

                Items["SearchBackground"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["SpotifyPlayer"].Instance,
                    Position = UDim2.new(0, 10, 0, -40),
                    Size = UDim2.new(0, 250, 0, 24),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = "Element" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["SearchBackground"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["SearchBackground"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Items["SearchInput"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["SearchBackground"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    PlaceholderText = "Search songs, artists, albums",
                    Size = UDim2.new(1, -12, 0, 15),
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 6, 0.5, -1),
                    ClearTextOnFocus = false,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Text" })

                Items["SearchResults"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["SpotifyPlayer"].Instance,
                    Position = UDim2.new(0, 10, 0, -170),
                    Size = UDim2.new(0, 250, 0, 114),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(),
                    ScrollBarThickness = 0,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = "Section" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["SearchResults"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["SearchResults"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["SearchResults"].Instance,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 4)
                })

                for Index = 1, 8 do
                    local Row = {}

                    Row.Frame = Library:Create("Frame", {
                        Name = "\0",
                        Parent = Items["SearchResults"].Instance,
                        Size = UDim2.new(1, -8, 0, 36),
                        BorderSizePixel = 0,
                        BackgroundTransparency = 1,
                        BackgroundColor3 = Library.Theme["Element"],
                        Visible = false
                    })

                    Row.Divider = Library:Create("Frame", {
                        Name = "\0",
                        Parent = Row.Frame.Instance,
                        AnchorPoint = Vector2.new(0.5, 1),
                        Position = UDim2.new(0.5, 0, 1, -1),
                        Size = UDim2.new(1, -22, 0, 1),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Library.Theme["Outline"]
                    }):AddToTheme({ BackgroundColor3 = "Outline" })

                    Row.Cover = Library:Create("ImageLabel", {
                        Name = "\0",
                        Parent = Row.Frame.Instance,
                        Image = PlaceholderImage,
                        BackgroundTransparency = 1,
                        Size = UDim2.new(0, 30, 0, 30),
                        Position = UDim2.new(0, 3, 0, 3),
                        BorderSizePixel = 0
                    })

                    Row.Title = Library:Create("TextLabel", {
                        Name = "\0",
                        FontFace = Library.Font,
                        TextSize = Library.FontSize,
                        Parent = Row.Frame.Instance,
                        TextColor3 = Library.Theme["Text"],
                        Text = "",
                        BackgroundTransparency = 1,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Position = UDim2.new(0, 40, 0, 2),
                        Size = UDim2.new(1, -44, 0, 15),
                        BorderSizePixel = 0,
                        TextTruncate = Enum.TextTruncate.AtEnd
                    }):AddToTheme({ TextColor3 = "Text" })

                    Row.Album = Library:Create("TextLabel", {
                        Name = "\0",
                        FontFace = Library.Font,
                        TextSize = Library.FontSize,
                        Parent = Row.Frame.Instance,
                        TextColor3 = Library.Theme["Inactive Text"],
                        Text = "",
                        BackgroundTransparency = 1,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Position = UDim2.new(0, 40, 0, 17),
                        Size = UDim2.new(1, -44, 0, 14),
                        BorderSizePixel = 0,
                        TextTruncate = Enum.TextTruncate.AtEnd
                    }):AddToTheme({ TextColor3 = "Inactive Text" })

                    Row.Button = Library:Create("TextButton", {
                        Name = "\0",
                        Parent = Row.Frame.Instance,
                        Size = UDim2.new(1, 0, 1, 0),
                        BorderSizePixel = 0,
                        BackgroundTransparency = 1,
                        Text = ""
                    })

                    ResultButtons[Index] = Row
                end

                Items["LyricsFrame"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["SpotifyPlayer"].Instance,
                    Position = UDim2.new(1, 10, 0, 10),
                    Size = UDim2.new(0, 260, 0, 146),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = "Section" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["LyricsFrame"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["LyricsFrame"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Items["QueueLabel"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["LyricsFrame"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = "Queue",
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 8, 0, 6),
                    Size = UDim2.new(1, -16, 0, 14),
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Accent" })

                Items["QueueScroll"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["LyricsFrame"].Instance,
                    Position = UDim2.new(0, 8, 0, 24),
                    Size = UDim2.new(1, -16, 1, -32),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    CanvasSize = UDim2.new(),
                    AutomaticCanvasSize = Enum.AutomaticSize.None,
                    ScrollBarThickness = 1,
                    ScrollBarImageColor3 = Library.Theme["Border"],
                    MidImage = "rbxassetid://129030709932941",
                    BottomImage = "rbxassetid://129030709932941",
                    TopImage = "rbxassetid://129030709932941"
                }):AddToTheme({ ScrollBarImageColor3 = "Border" })

                Items["QueueText"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["QueueScroll"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = "Nothing is currently playing.",
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    Size = UDim2.new(1, -8, 0, 0),
                    BorderSizePixel = 0,
                    TextWrapped = true,
                    RichText = true
                }):AddToTheme({ TextColor3 = "Inactive Text" })

                Library:Connect(Items["QueueScroll"].Instance:GetPropertyChangedSignal("AbsoluteSize"), function()
                    UpdateQueueCanvas()
                end)

                Items["PlayerArea"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["SpotifyPlayer"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 10, 0, 10),
                    Size = UDim2.new(1, -20, 0, 68),
                    BorderSizePixel = 0
                })

                Items["CoverFrame"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["PlayerArea"].Instance,
                    Position = UDim2.new(0, 0, 0, 2),
                    Size = UDim2.new(0, 50, 0, 50),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = "Section" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CoverFrame"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CoverFrame"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Items["Cover"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["CoverFrame"].Instance,
                    Image = PlaceholderImage,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0
                })

                Items["Info"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["PlayerArea"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 60, 0, 2),
                    Size = UDim2.new(1, -176, 0, 38),
                    BorderSizePixel = 0
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Info"].Instance,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 1)
                })

                Items["Title"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Info"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "Spotify",
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, 0, 0, 14),
                    BorderSizePixel = 0,
                    TextTruncate = Enum.TextTruncate.AtEnd
                }):AddToTheme({ TextColor3 = "Text" })

                Items["Artist"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Info"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = "No track detected",
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, 0, 0, 13),
                    BorderSizePixel = 0,
                    TextTruncate = Enum.TextTruncate.AtEnd
                }):AddToTheme({ TextColor3 = "Inactive Text" })

                Items["Album"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Info"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = "Waiting for Spotify",
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Size = UDim2.new(1, 0, 0, 13),
                    BorderSizePixel = 0,
                    TextTruncate = Enum.TextTruncate.AtEnd
                }):AddToTheme({ TextColor3 = "Inactive Text" })

                Items["ProgressFrame"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["SpotifyPlayer"].Instance,
                    Position = UDim2.new(0, 0, 1, -3),
                    Size = UDim2.new(1, 0, 0, 3),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = "Section" })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["ProgressFrame"].Instance,
                    CornerRadius = UDim.new(1, 0)
                })

                Items["ProgressFill"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ProgressFrame"].Instance,
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = "Accent" })

                Library:Create("UICorner", {
                    Name = "\0",
                    Parent = Items["ProgressFill"].Instance,
                    CornerRadius = UDim.new(1, 0)
                })

                Items["ProgressHitbox"] = Library:Create("TextButton", {
                    Name = "\0",
                    Parent = Items["SpotifyPlayer"].Instance,
                    Position = UDim2.new(0, 0, 1, -14),
                    Size = UDim2.new(1, 0, 0, 14),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Text = ""
                })

                Items["Time"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["PlayerArea"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = "0:00 / 0:00",
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 60, 0, 40),
                    Size = UDim2.new(0, 90, 0, 15),
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = "Inactive Text" })

                Items["Controls"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["PlayerArea"].Instance,
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -18, 0.5, 12),
                    Size = UDim2.new(0, 96, 0, 24),
                    BorderSizePixel = 0
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Controls"].Instance,
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 4)
                })

                CreateControlButton("Shuffle", Items["Controls"].Instance, "rbxassetid://9607545176", 12, 12, 0)
                CreateControlButton("PlayPause", Items["Controls"].Instance, "rbxassetid://9622475855", 20, 20, 0)
                CreateControlButton("Repeat", Items["Controls"].Instance, "rbxassetid://9607545605", 12, 12, 0)

                Items["ExpandButton"] = Library:Create("ImageButton", {
                    Name = "\0",
                    Parent = Items["SpotifyPlayer"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -8, 0, 8),
                    Size = UDim2.new(0, 14, 0, 14),
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Image = "rbxassetid://9607545497",
                    Rotation = 0,
                    ImageColor3 = Library.Theme["Text"],
                    BackgroundTransparency = 1
                }):AddToTheme({ ImageColor3 = "Text" })
            end

            local function FormatTime(Milliseconds)
                local TotalSeconds = math.max(math.floor((Milliseconds or 0) / 1000), 0)
                local Minutes = math.floor(TotalSeconds / 60)
                local Seconds = TotalSeconds % 60

                return string.format("%d:%02d", Minutes, Seconds)
            end

            local function SetProgress(Current, Total, Instant)
                local SafeTotal = math.max(Total or 0, 1)
                local Alpha = math.clamp((Current or 0) / SafeTotal, 0, 1)
                if Instant then
                    Items["ProgressFill"].Instance.Size = UDim2.new(Alpha, 0, 1, 0)
                else
                    Items["ProgressFill"]:Tween({ Size = UDim2.new(Alpha, 0, 1, 0) })
                end

                Items["Time"].Instance.Text = FormatTime(Current) .. " / " .. FormatTime(Total)
            end

            local function SetControlState(Data)
                local ShuffleEnabled = Data and Data.Shuffle
                local RepeatEnabled = Data and Data.RepeatState and Data.RepeatState ~= "off"

                Items["Shuffle"].Icon.Instance.ImageColor3 = ShuffleEnabled and Library.Theme["Accent"] or
                    Library.Theme["Text"]
                Items["Repeat"].Icon.Instance.ImageColor3 = RepeatEnabled and Library.Theme["Accent"] or
                    Library.Theme["Text"]
                Items["PlayPause"].Icon.Instance.Image = Data and Data.IsPlaying and "rbxassetid://9607545382" or
                    "rbxassetid://9622475855"
            end

            UpdateQueueCanvas = function()
                local QueueLabel = Items["QueueText"].Instance
                local QueueScroll = Items["QueueScroll"].Instance
                local Width = math.max(QueueScroll.AbsoluteSize.X - 8, 1)
                local Height = math.max(QueueLabel.TextBounds.Y + 4, QueueScroll.AbsoluteSize.Y)

                QueueLabel.Size = UDim2.new(0, Width, 0, Height)
                QueueScroll.CanvasSize = UDim2.new(0, 0, 0, Height)
            end

            local function SetQueueDisplay(Current, Tracks, EmptyText)
                if not Current and (type(Tracks) ~= "table" or #Tracks == 0) then
                    Items["QueueText"].Instance.Text = EmptyText or "No upcoming tracks."
                    UpdateQueueCanvas()
                    Items["QueueScroll"].Instance.CanvasPosition = Vector2.new()
                    return
                end

                local Buffer = {}
                if Current then
                    Buffer[#Buffer + 1] = string.format("<font color=\"#%02X%02X%02X\">Now playing</font>\n%s\n%s",
                        math.floor(Library.Theme["Accent"].R * 255),
                        math.floor(Library.Theme["Accent"].G * 255),
                        math.floor(Library.Theme["Accent"].B * 255),
                        Current.Title or "Unknown track",
                        Current.Artist or "Unknown artist")
                end

                if type(Tracks) == "table" and #Tracks > 0 then
                    if #Buffer > 0 then
                        Buffer[#Buffer + 1] = ""
                    end

                    Buffer[#Buffer + 1] = "Next up"
                end

                for Index, Track in Tracks do
                    if Index > 6 then
                        break
                    end

                    Buffer[#Buffer + 1] = string.format("%d. %s\n%s", Index, Track.Title or "Unknown track",
                        Track.Artist or "Unknown artist")
                end

                Items["QueueText"].Instance.Text = table.concat(Buffer, "\n\n")
                UpdateQueueCanvas()
                Items["QueueScroll"].Instance.CanvasPosition = Vector2.new()
            end

            local function SetDisplay(Data, EmptyText)
                if not Data then
                    CurrentTrack = nil
                    Items["Title"].Instance.Text = "Spotify"
                    Items["Artist"].Instance.Text = "No track detected"
                    Items["Album"].Instance.Text = EmptyText or "Nothing is currently playing"
                    Items["Cover"].Instance.Image = PlaceholderImage
                    SetControlState(nil)
                    SetQueueDisplay(nil, nil, "Nothing is currently playing.")
                    SetProgress(0, 0, true)
                    return
                end

                CurrentTrack = Data
                Items["Title"].Instance.Text = Data.Title
                Items["Artist"].Instance.Text = Data.Artist
                Items["Album"].Instance.Text = Data.Album
                Items["Cover"].Instance.Image = Data.Cover or PlaceholderImage
                SetControlState(Data)

                if not Seeking then
                    SetProgress(Data.Progress, Data.Duration, true)
                end
            end

            local function RefreshAccessToken()
                if not Request or TokenConfig.RefreshToken == "" then
                    return false
                end

                if TokenConfig.ClientId == "" or TokenConfig.ClientSecret == "" then
                    return false
                end

                local Body = table.concat({
                    "grant_type=refresh_token",
                    "refresh_token=" .. HttpService:UrlEncode(TokenConfig.RefreshToken),
                    "client_id=" .. HttpService:UrlEncode(TokenConfig.ClientId),
                    "client_secret=" .. HttpService:UrlEncode(TokenConfig.ClientSecret)
                }, "&")

                local Success, Response = pcall(Request, {
                    Url = "https://accounts.spotify.com/api/token",
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "application/x-www-form-urlencoded"
                    },
                    Body = Body
                })

                if not Success or not Response or Response.StatusCode ~= 200 or not Response.Body or Response.Body == "" then
                    return false
                end

                local DecodeSuccess, Payload = pcall(HttpService.JSONDecode, HttpService, Response.Body)
                if not DecodeSuccess or type(Payload) ~= "table" or not Payload.access_token then
                    return false
                end

                TokenConfig.AccessToken = tostring(Payload.access_token)
                TokenConfig.ExpiresAt = tick() + math.max((tonumber(Payload.expires_in) or 3600) - 30, 0)

                if Payload.refresh_token and Payload.refresh_token ~= "" then
                    TokenConfig.RefreshToken = tostring(Payload.refresh_token)
                end

                Token = TokenConfig.AccessToken
                WriteToken(TokenConfig)
                return true
            end

            local function EnsureAccessToken()
                if TokenConfig.RefreshToken == "" then
                    Token = TokenConfig.AccessToken
                    return Token ~= ""
                end

                if TokenConfig.AccessToken ~= "" and tick() < (TokenConfig.ExpiresAt or 0) then
                    Token = TokenConfig.AccessToken
                    return true
                end

                return RefreshAccessToken()
            end

            local function MakeRequest(Url, Method, RetryOnAuthFailure, Body)
                if not Request or not EnsureAccessToken() or Token == "" then
                    return nil
                end

                local RequestBody = Body
                if type(Body) == "table" then
                    local EncodeSuccess, EncodedBody = pcall(HttpService.JSONEncode, HttpService, Body)
                    if not EncodeSuccess then
                        return nil
                    end

                    RequestBody = EncodedBody
                end

                local Success, Response = pcall(Request, {
                    Url = "https://api.spotify.com/v1/" .. Url,
                    Method = Method or "GET",
                    Headers = {
                        ["Authorization"] = "Bearer " .. Token,
                        ["Content-Type"] = "application/json"
                    },
                    Body = RequestBody
                })

                if not Success or not Response then
                    return nil
                end

                if Response.StatusCode == 401 and RetryOnAuthFailure ~= false and TokenConfig.RefreshToken ~= "" and RefreshAccessToken() then
                    return MakeRequest(Url, Method, false, Body)
                end

                if Response.StatusCode < 200 or Response.StatusCode >= 300 then
                    return nil
                end

                if not Response.Body or Response.Body == "" then
                    return true
                end

                local DecodedSuccess, DecodedBody = pcall(HttpService.JSONDecode, HttpService, Response.Body)
                return DecodedSuccess and DecodedBody or nil
            end

            local function CacheImage(Id, Url)
                if not GetCustomAsset or not Id or not Url or Url == "" then
                    return PlaceholderImage
                end

                local SafeId = tostring(Id):gsub("[^%w_%-]", "_")
                local Path = CacheFolder .. "/" .. SafeId .. ".png"

                if not isfile(Path) then
                    pcall(function()
                        writefile(Path, game:HttpGet(Url))
                    end)
                end

                if isfile(Path) then
                    local AssetSuccess, Asset = pcall(GetCustomAsset, Path)
                    if AssetSuccess then
                        return Asset
                    end
                end

                return PlaceholderImage
            end

            local function ValidateToken()
                local Data = MakeRequest("me")
                return Data and Data.display_name
            end

            local function GetCurrentTrack()
                local Data = MakeRequest("me/player")
                if not Data or not Data.item then
                    return nil
                end

                local Artists = {}
                local ArtistList = Data.item.artists or {}
                for _, Artist in ArtistList do
                    table.insert(Artists, Artist.name)
                end

                local CoverUrl = Data.item.album and Data.item.album.images and Data.item.album.images[2] and
                    Data.item.album.images[2].url

                return {
                    Title = Data.item.name or "Unknown track",
                    Artist = #Artists > 0 and table.concat(Artists, ", ") or "Unknown artist",
                    Album = Data.item.album and Data.item.album.name or "Unknown album",
                    TrackId = Data.item.id or "",
                    Progress = Data.progress_ms or 0,
                    Duration = Data.item.duration_ms or 0,
                    Cover = CacheImage(Data.item.album and Data.item.album.id or Data.item.id, CoverUrl),
                    Device = Data.device and Data.device.name or "none",
                    IsPlaying = Data.is_playing == true,
                    Shuffle = Data.shuffle_state == true,
                    RepeatState = tostring(Data.repeat_state or "off"),
                    Uri = Data.item.uri or "",
                    UpdatedAt = tick()
                }
            end

            local function GetQueue()
                local Data = MakeRequest("me/player/queue")
                local Results = {}

                if not Data or type(Data.queue) ~= "table" then
                    return Results
                end

                for _, Track in Data.queue do
                    local Artists = {}

                    for _, Artist in Track.artists or {} do
                        table.insert(Artists, Artist.name)
                    end

                    table.insert(Results, {
                        Title = Track.name or "Unknown track",
                        Artist = #Artists > 0 and table.concat(Artists, ", ") or "Unknown artist"
                    })
                end

                return Results
            end

            local function SearchTracks(Query)
                local Data = MakeRequest("search?type=track&limit=8&q=" .. HttpService:UrlEncode(Query))
                local Results = {}

                if not Data or not Data.tracks or not Data.tracks.items then
                    return Results
                end

                for _, Track in Data.tracks.items do
                    local Artists = {}
                    local CoverUrl = Track.album and Track.album.images and Track.album.images[3] and
                        Track.album.images[3].url or
                        Track.album and Track.album.images and Track.album.images[2] and Track.album.images[2].url

                    for _, Artist in Track.artists or {} do
                        table.insert(Artists, Artist.name)
                    end

                    table.insert(Results, {
                        Title = Track.name or "Unknown track",
                        Artist = #Artists > 0 and table.concat(Artists, ", ") or "Unknown artist",
                        Album = Track.album and Track.album.name or "Unknown album",
                        AlbumId = Track.album and Track.album.id or "",
                        Uri = Track.uri or "",
                        Cover = CacheImage(Track.album and Track.album.id or Track.id, CoverUrl)
                    })
                end

                return Results
            end

            local function GetAlbumTracks(AlbumId)
                local Results = {}
                if not AlbumId or AlbumId == "" then
                    return Results
                end

                local Data = MakeRequest("albums/" .. AlbumId)
                if not Data or type(Data) ~= "table" or type(Data.tracks) ~= "table" or type(Data.tracks.items) ~= "table" then
                    return Results
                end

                local CoverUrl = Data.images and Data.images[3] and Data.images[3].url or
                    Data.images and Data.images[2] and Data.images[2].url or
                    Data.images and Data.images[1] and Data.images[1].url

                for _, Track in Data.tracks.items do
                    local Artists = {}

                    for _, Artist in Track.artists or {} do
                        table.insert(Artists, Artist.name)
                    end

                    table.insert(Results, {
                        Title = Track.name or "Unknown track",
                        Artist = #Artists > 0 and table.concat(Artists, ", ") or "Unknown artist",
                        Album = Data.name or "Unknown album",
                        AlbumId = AlbumId,
                        Uri = Track.uri or "",
                        Cover = CacheImage(AlbumId, CoverUrl),
                        IsAlbumTrack = true
                    })
                end

                return Results
            end

            local function Resume()
                return MakeRequest("me/player/play", "PUT")
            end

            local function Pause()
                return MakeRequest("me/player/pause", "PUT")
            end

            local function Shuffle(Enabled)
                return MakeRequest("me/player/shuffle?state=" .. tostring(Enabled), "PUT")
            end

            local function Repeat(Enabled)
                return MakeRequest("me/player/repeat?state=" .. (Enabled and "context" or "off"), "PUT")
            end

            local function Seek(Milliseconds)
                return MakeRequest("me/player/seek?position_ms=" .. math.max(math.floor(Milliseconds or 0), 0), "PUT")
            end

            local function PlayUri(Uri)
                if not Uri or Uri == "" then
                    return nil
                end

                return MakeRequest("me/player/play", "PUT", true, {
                    uris = { Uri }
                })
            end

            local function UpdateResults()
                for Index, Button in ResultButtons do
                    local Result = SearchResults[Index]

                    if Result then
                        Button.Frame.Instance.Visible = true
                        Button.Cover.Instance.Image = Result.Cover or PlaceholderImage
                        Button.Title.Instance.Text = Result.Title
                        if Result.IsBack then
                            Button.Album.Instance.Text = Result.Album or "Return to search results"
                        elseif Result.IsAlbumTrack then
                            Button.Album.Instance.Text = Result.Artist
                        else
                            Button.Album.Instance.Text = Result.Album
                        end
                    else
                        Button.Frame.Instance.Visible = false
                        Button.Cover.Instance.Image = PlaceholderImage
                        Button.Title.Instance.Text = ""
                        Button.Album.Instance.Text = ""
                    end
                end
            end

            local IsVisible = true
            local LastEmptyTokenNotification = 0
            local CustomPosition = nil

            local function NotifyEmptyToken()
                if Token ~= "" or TokenConfig.RefreshToken ~= "" then
                    return
                end

                local Now = tick()
                if Now - LastEmptyTokenNotification < 1 then
                    return
                end

                LastEmptyTokenNotification = Now
                Library:Notification("Empty Spotify Token", 3, Library.Theme["Risky"])
            end

            local function ApplyVisibility()
                Items["SpotifyPlayer"].Instance.Visible = IsVisible
                if Items["SpotifyPlayer"].Instance.Visible then
                    NotifyEmptyToken()
                end
            end

            local function AlignAboveKeybindList()
                local KeyList = Library.KeyList
                local KeyListFrame = KeyList and KeyList.Items and KeyList.Items["KeybindList"] and
                    KeyList.Items["KeybindList"].Instance
                if not KeyListFrame then
                    return
                end

                local KeybindPosition = KeyListFrame.AbsolutePosition
                local SpotifyHeight = Items["SpotifyPlayer"].Instance.AbsoluteSize.Y
                Items["SpotifyPlayer"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["SpotifyPlayer"].Instance.Position = UDim2.new(0, KeybindPosition.X, 0,
                    KeybindPosition.Y - SpotifyHeight - 5)
            end

            local function SetExpanded(Bool, Instant)
                IsExpanded = Bool

                local Player = Items["SpotifyPlayer"]
                local TweenInfoValue = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                local PlayerAreaPosition = Bool and UDim2.new(0, 10, 1, -78) or UDim2.new(0, 10, 0, 10)
                local PlayerAreaSize = Bool and UDim2.new(1, -20, 0, 68) or UDim2.new(1, -20, 0, 68)
                local SearchPosition = Bool and UDim2.new(0, 10, 0, 10) or UDim2.new(0, 10, 0, -40)
                local ResultsPosition = Bool and UDim2.new(0, 10, 0, 42) or UDim2.new(0, 10, 0, -170)
                local LyricsPosition = Bool and UDim2.new(0, 270, 0, 10) or UDim2.new(1, 10, 0, 10)
                local ExpandRotation = Bool and 90 or 0

                if Instant then
                    Player.Instance.Size = Bool and ExpandedSize or CollapsedSize
                    Items["PlayerArea"].Instance.Position = PlayerAreaPosition
                    Items["PlayerArea"].Instance.Size = PlayerAreaSize
                    Items["SearchBackground"].Instance.Position = SearchPosition
                    Items["SearchResults"].Instance.Position = ResultsPosition
                    Items["LyricsFrame"].Instance.Position = LyricsPosition
                    Items["ExpandButton"].Instance.Rotation = ExpandRotation
                else
                    Player:Tween({
                        Size = Bool and ExpandedSize or CollapsedSize
                    }, TweenInfoValue)

                    Items["PlayerArea"]:Tween({ Position = PlayerAreaPosition }, TweenInfoValue)
                    Items["PlayerArea"]:Tween({ Size = PlayerAreaSize }, TweenInfoValue)
                    Items["SearchBackground"]:Tween({ Position = SearchPosition }, TweenInfoValue)
                    Items["SearchResults"]:Tween({ Position = ResultsPosition }, TweenInfoValue)
                    Items["LyricsFrame"]:Tween({ Position = LyricsPosition }, TweenInfoValue)
                    Items["ExpandButton"]:Tween({ Rotation = ExpandRotation }, TweenInfoValue)
                end

                Spotify:Center()
            end

            local function RunSearch(Query)
                local Trimmed = (Query or ""):gsub("^%s*(.-)%s*$", "%1")

                if Trimmed == "" then
                    SearchTrackResults = {}
                    SearchResults = {}
                    UpdateResults()
                    return
                end

                SearchTrackResults = SearchTracks(Trimmed)
                SearchResults = SearchTrackResults
                UpdateResults()
            end

            local function QueueSearch(Query)
                SearchRequestId += 1
                local RequestId = SearchRequestId

                task.delay(SearchDelay, function()
                    if RequestId ~= SearchRequestId then
                        return
                    end

                    RunSearch(Query)
                end)
            end

            local function RefreshSoon()
                task.delay(0.2, function()
                    if Library and Items["SpotifyPlayer"] and Items["SpotifyPlayer"].Instance.Parent then
                        Spotify:Refresh()
                    end
                end)
            end

            local function SetSeekingFromInput(Input)
                if not CurrentTrack or not CurrentTrack.Duration or CurrentTrack.Duration <= 0 then
                    return
                end

                local Bar = Items["ProgressFrame"].Instance
                local PositionX = Input.Position and Input.Position.X or UserInputService:GetMouseLocation().X
                local Alpha = math.clamp((PositionX - Bar.AbsolutePosition.X) / math.max(Bar.AbsoluteSize.X, 1), 0,
                    1)
                local Position = math.floor(CurrentTrack.Duration * Alpha)

                CurrentTrack.Progress = Position
                CurrentTrack.UpdatedAt = tick()
                SetProgress(Position, CurrentTrack.Duration, true)
            end

            Library:BindToWindowVisibility(ApplyVisibility)

            Items["SpotifyPlayer"]:Connect("InputEnded", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    CustomPosition = Items["SpotifyPlayer"].Instance.Position
                end
            end)

            function Spotify:SetVisibility(Bool)
                IsVisible = Bool
                ApplyVisibility()
            end

            function Spotify:Center()
                task.wait()
                if CustomPosition then
                    Items["SpotifyPlayer"].Instance.AnchorPoint = Vector2.new(0, 0)
                    Items["SpotifyPlayer"].Instance.Position = CustomPosition
                    return
                end
                AlignAboveKeybindList()
            end

            function Spotify:SetPosition(Position)
                CustomPosition = Position
                Items["SpotifyPlayer"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["SpotifyPlayer"].Instance.Position = Position
            end

            function Spotify:GetBounds()
                local TargetInst = Items["SpotifyPlayer"].Instance
                return TargetInst.AbsolutePosition, TargetInst.AbsoluteSize
            end

            function Spotify:SetToken(NewToken)
                TokenConfig = DecodeTokenConfig(NewToken)
                Token = TokenConfig.AccessToken
                WriteToken(TokenConfig)
                Spotify:Refresh()
            end

            function Spotify:Refresh()
                if not Request then
                    SetDisplay(nil, "Executor request API unavailable")
                    return false
                end

                if Token == "" and TokenConfig.RefreshToken == "" then
                    SetDisplay(nil, "Add a token or refresh config to " .. Library.Directory .. "/token.txt")
                    return false
                end

                if TokenConfig.RefreshToken ~= "" and (TokenConfig.ClientId == "" or TokenConfig.ClientSecret == "") then
                    SetDisplay(nil, "token.txt needs client_id and client_secret")
                    return false
                end

                if not EnsureAccessToken() then
                    SetDisplay(nil, "Could not refresh Spotify token")
                    return false
                end

                if not ValidateToken() then
                    SetDisplay(nil, "Invalid token in " .. Library.Directory .. "/token.txt")
                    return false
                end

                local Track = GetCurrentTrack()
                SetDisplay(Track, "Nothing is currently playing")
                SetQueueDisplay(Track, GetQueue(), "No upcoming tracks.")
                return Track ~= nil
            end

            for Index, Button in ResultButtons do
                Button.Button:Connect("MouseButton1Click", function()
                    local Result = SearchResults[Index]
                    if not Result then
                        return
                    end

                    if Result.IsBack then
                        SearchResults = SearchTrackResults
                        UpdateResults()
                        return
                    end

                    if Result.IsAlbumTrack then
                        PlayUri(Result.Uri)
                        RefreshSoon()
                        return
                    end

                    SearchResults = GetAlbumTracks(Result.AlbumId)

                    if #SearchResults > 0 then
                        table.insert(SearchResults, 1, {
                            Title = "< Back",
                            Album = Result.Album or "Back to results",
                            Cover = Result.Cover,
                            IsBack = true
                        })
                    end

                    UpdateResults()
                end)
            end

            Items["SearchInput"]:Connect("FocusLost", function(PressedEnter)
                if PressedEnter then
                    SearchRequestId += 1
                    RunSearch(Items["SearchInput"].Instance.Text)
                end
            end)

            Library:Connect(Items["SearchInput"].Instance:GetPropertyChangedSignal("Text"), function()
                QueueSearch(Items["SearchInput"].Instance.Text)
            end)

            Items["ExpandButton"]:Connect("MouseButton1Click", function()
                SetExpanded(not IsExpanded)
            end)

            Items["PlayPause"]:Connect("MouseButton1Click", function()
                if CurrentTrack and CurrentTrack.IsPlaying then
                    Pause()
                else
                    Resume()
                end

                RefreshSoon()
            end)

            Items["Shuffle"]:Connect("MouseButton1Click", function()
                Shuffle(not (CurrentTrack and CurrentTrack.Shuffle))
                RefreshSoon()
            end)

            Items["Repeat"]:Connect("MouseButton1Click", function()
                local RepeatEnabled = CurrentTrack and CurrentTrack.RepeatState and CurrentTrack.RepeatState ~= "off"
                Repeat(not RepeatEnabled)
                RefreshSoon()
            end)

            Items["ProgressHitbox"]:Connect("InputBegan", function(Input)
                if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end

                Seeking = true
                SetSeekingFromInput(Input)
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if not Seeking then
                    return
                end

                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    SetSeekingFromInput(Input)
                end
            end)

            Library:Connect(UserInputService.InputEnded, function(Input)
                if not Seeking then
                    return
                end

                if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                    return
                end

                Seeking = false

                if CurrentTrack then
                    Seek(CurrentTrack.Progress)
                    RefreshSoon()
                end
            end)

            Library:Thread(function()
                while Library and Items["SpotifyPlayer"] and Items["SpotifyPlayer"].Instance.Parent do
                    Spotify:Refresh()
                    task.wait(PollInterval)
                end
            end)

            Library:Thread(function()
                while Library and Items["SpotifyPlayer"] and Items["SpotifyPlayer"].Instance.Parent do
                    if Seeking and CurrentTrack then
                        SetSeekingFromInput({
                            Position = UserInputService:GetMouseLocation()
                        })
                    end

                    if CurrentTrack and CurrentTrack.IsPlaying and not Seeking then
                        local Progress = math.min(CurrentTrack.Progress + ((tick() - CurrentTrack.UpdatedAt) * 1000),
                            CurrentTrack.Duration)
                        SetProgress(Progress, CurrentTrack.Duration, true)
                    end

                    task.wait(0.1)
                end
            end)

            Library:RegisterLayout("SpotifyPlayer", {
                Instance = Items["SpotifyPlayer"].Instance
            })

            UpdateResults()
            SetExpanded(false, true)
            Spotify:Center()
            return Spotify
        end

        Library.Playerlist = function(Self, Params)
            local Playerlist = {
                Items = {},
                IsSettings = true,
                Players = {},
                Selected = nil,
                Callback = Params and (Params.Callback or Params.callback) or function() end,
            }

            local Items = {}
            do
                Items["Playerlist"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    Size = UDim2.new(0, 461, 0, 403),
                    Position = UDim2.new(0, 828, 0, 99),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Items["Playerlist"]:MakeDraggable()

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Playerlist"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Playerlist"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Playerlist"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = 'Accent' })

                Items["DarkLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Playerlist"].Instance,
                    Position = UDim2.new(0, 0, 0, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Light Border"]
                }):AddToTheme({ BackgroundColor3 = 'Light Border' })

                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Playerlist"].Instance,
                    Position = UDim2.new(0, 10, 0, 30),
                    Size = UDim2.new(1, -20, 1, -90),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = 'Section' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["Holder"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0),
                    ScrollBarImageColor3 = Library.Theme["Accent"],
                    MidImage = "rbxassetid://129030709932941",
                    ScrollBarThickness = 1,
                    Size = UDim2.new(1, -16, 1, -16),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 8, 0, 8),
                    BottomImage = "rbxassetid://129030709932941",
                    TopImage = "rbxassetid://129030709932941"
                }):AddToTheme({ ScrollBarImageColor3 = 'Accent' })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    PaddingTop = UDim.new(0, -4),
                    PaddingRight = UDim.new(0, 8)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["Content"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Playerlist"].Instance,
                    AnchorPoint = Vector2.new(0, 1),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 10, 1, 0),
                    Size = UDim2.new(1, -20, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    PaddingBottom = UDim.new(0, 10)
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Playerlist"].Instance
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Playerlist"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Params.Name,
                    Size = UDim2.new(0, 0, 0, 15),
                    Position = UDim2.new(0, 10, 0, 6),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Accent' })

                Playerlist.Items = Items
            end

            function Playerlist:Add(Player)
                local PlayerName = Player.Name
                local PlayerDisplay = Player.DisplayName or PlayerName
                local PlayerUserID = Player.UserId

                local PlayerItems = {}
                do
                    PlayerItems["NewPlayer"] = Library:Create("TextButton", {
                        Name = "\0",
                        FontFace = Library.Font,
                        TextSize = Library.FontSize,
                        Parent = Items["Holder"].Instance,
                        TextColor3 = Color3.fromRGB(0, 0, 0),
                        Text = "",
                        AutoButtonColor = false,
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 0, 20),
                        BorderSizePixel = 0
                    })

                    PlayerItems["Username"] = Library:Create("TextLabel", {
                        Name = "\0",
                        FontFace = Library.Font,
                        TextSize = Library.FontSize,
                        Parent = PlayerItems["NewPlayer"].Instance,
                        TextWrapped = true,
                        TextColor3 = Library.Theme["Text"],
                        Text = PlayerDisplay .. " (" .. PlayerName .. ")",
                        Size = UDim2.new(0, 0, 0, 15),
                        AnchorPoint = Vector2.new(0, 0.5),
                        BorderSizePixel = 0,
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 0, 0.5, 0),
                        AutomaticSize = Enum.AutomaticSize.X
                    }):AddToTheme({ TextColor3 = 'Text' })

                    PlayerItems["UserID"] = Library:Create("TextLabel", {
                        Name = "\0",
                        FontFace = Library.Font,
                        TextSize = Library.FontSize,
                        Parent = PlayerItems["NewPlayer"].Instance,
                        TextWrapped = true,
                        TextColor3 = Library.Theme["Text"],
                        Text = tostring(PlayerUserID),
                        Size = UDim2.new(0, 0, 0, 15),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        BorderSizePixel = 0,
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AutomaticSize = Enum.AutomaticSize.X
                    }):AddToTheme({ TextColor3 = 'Text' })

                    PlayerItems["Status"] = Library:Create("TextLabel", {
                        Name = "\0",
                        FontFace = Library.Font,
                        TextSize = Library.FontSize,
                        Parent = PlayerItems["NewPlayer"].Instance,
                        TextWrapped = true,
                        TextColor3 = Library.Theme["Text"],
                        Text = "Neutral",
                        Size = UDim2.new(0, 0, 0, 15),
                        AnchorPoint = Vector2.new(1, 0.5),
                        BorderSizePixel = 0,
                        BackgroundTransparency = 1,
                        Position = UDim2.new(1, 0, 0.5, 0),
                        AutomaticSize = Enum.AutomaticSize.X
                    }):AddToTheme({ TextColor3 = 'Text' })
                end


                local PlayerData = {
                    Name = PlayerName,
                    Display = PlayerDisplay,
                    Player = Player,
                    Items = PlayerItems,
                    Status = "Neutral",
                    IsSelected = false,
                }

                function PlayerData:ToggleState(Status)
                    if Status == "Active" then
                        PlayerItems["Username"]:ChangeItemTheme({ TextColor3 = "Accent" })
                        PlayerItems["Username"]:Tween({ TextColor3 = Library.Theme.Accent })
                    else
                        PlayerItems["Username"]:ChangeItemTheme({ TextColor3 = "Text" })
                        PlayerItems["Username"]:Tween({ TextColor3 = Library.Theme.Text })
                    end
                end

                function PlayerData:Set()
                    PlayerData.IsSelected = not PlayerData.IsSelected

                    if PlayerData.IsSelected then
                        Playerlist.Selected = PlayerData

                        PlayerData.IsSelected = true
                        PlayerData:ToggleState("Active")

                        for Index, Value in Playerlist.Players do
                            if Value ~= PlayerData then
                                Value.IsSelected = false
                                Value:ToggleState("Inactive")
                            end
                        end
                    else
                        Playerlist.Selected = nil

                        PlayerData.IsSelected = false
                        PlayerData:ToggleState("Inactive")
                    end

                    Library:SafeCall(Playerlist.Callback, Playerlist.Selected)
                end

                PlayerData.Items.NewPlayer:Connect("MouseButton1Down", function()
                    PlayerData:Set()
                end)

                Playerlist.Players[PlayerData.Name] = PlayerData
                return PlayerData
            end

            function Playerlist:Remove(Player)
                local Entry = Playerlist.Players[Player.Name]
                if Entry then
                    if Playerlist.Selected == Entry then
                        Playerlist.Selected = nil
                    end
                    Playerlist.Players[Player.Name] = nil
                    if Entry.Items and Entry.Items.NewPlayer and Entry.Items.NewPlayer.Instance then
                        Entry.Items.NewPlayer.Instance:Destroy()
                    end
                end
            end

            function Playerlist:SetVisibility(Bool)
                Playerlist.Visible = Bool
                Items["Playerlist"].Instance.Visible = Bool and Library.WindowOpenState
            end

            function Playerlist:Center()
                local AbsPos = Items["Playerlist"].Instance.AbsolutePosition
                Items["Playerlist"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["Playerlist"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + GuiInset)
            end

            function Playerlist:SetText(Text)
                Items["Text"].Instance.Text = Text
            end

            local StatusDropdown = Library:Dropdown({
                Name = "Status",
                Flag = "PlayerlistStatus",
                Items = { "Neutral", "Enemy", "Friendly" },
                Parent = Items["Playerlist"],
                Callback = function(Value)
                    if Playerlist.Selected then
                        local PlayerItems = Playerlist.Selected.Items

                        if PlayerItems then
                            local NeutralColor = Library.Theme.Text
                            local EnemyColor = Color3.fromRGB(215, 75, 75)
                            local FriendlyColor = Color3.fromRGB(95, 195, 120)

                            PlayerItems["Status"]:Tween({
                                TextColor3 = Value == "Enemy" and EnemyColor or Value == "Friendly" and FriendlyColor or
                                    NeutralColor
                            })

                            PlayerItems["Status"].Instance.Text = Value
                            Playerlist.Selected.Status = Value
                        end
                    end
                end
            })

            StatusDropdown.Items.Dropdown.Instance.Position = UDim2.new(0, 10, 1, -10)
            StatusDropdown.Items.Dropdown.Instance.AnchorPoint = Vector2.new(0, 1)
            StatusDropdown.Items.Dropdown.Instance.Size = UDim2.new(1, -20, 0, 40)

            for Index, Value in Players:GetPlayers() do
                Playerlist:Add(Value)
            end

            Playerlist.Visible = true
            Library:BindToWindowVisibility(function(IsWindowOpen)
                Items["Playerlist"].Instance.Visible = Playerlist.Visible and IsWindowOpen
            end)

            Library:Connect(Items["Content"].Instance.ChildAdded, function()
                task.wait()
                Items["Content"].Instance.Position = UDim2.new(0, 10, 1, Items["Content"].Instance.AbsoluteSize.Y)
            end)

            Library:Connect(Players.PlayerAdded, function(Player)
                Playerlist:Add(Player)
            end)

            Library:Connect(Players.PlayerRemoving, function(Player)
                Playerlist:Remove(Player)
            end)

            Library:RegisterLayout("Playerlist", {
                Instance = Items["Playerlist"].Instance
            })

            Playerlist:Center()

            return setmetatable(Playerlist, Library)
        end

        Library.Tooltip = function(Self, Text)
            local Object = Self.Instance

            if not Object or Text == nil then
                return
            end

            if type(Text) == "string" then
                Text = {
                    Title = "",
                    Description = Text
                }
            end

            local TitleThemeKey = Text.ColorThemeKey or Text.colorThemeKey or (Text.Risky and "Risky") or "Accent"
            local TitleText = tostring(Text.Title or "")
            local DescriptionText = tostring(Text.Description or "")
            local ShowTitle = TitleText ~= ""
            local TooltipFrame = nil
            local RenderStepped = nil

            local function DestroyTooltip()
                if Library.ActiveTooltipDestroy == DestroyTooltip then
                    Library.ActiveTooltipDestroy = nil
                end

                if RenderStepped then
                    RenderStepped:Disconnect()
                    RenderStepped = nil
                end

                if TooltipFrame then
                    TooltipFrame:Destroy()
                    TooltipFrame = nil
                end
            end

            local function CreateTooltip()
                DestroyTooltip()

                local Items = {}
                Items["Tooltip"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    Position = UDim2.new(0, 873, 0, 10),
                    BorderSizePixel = 0,
                    ZIndex = 50,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = "Element" })
                TooltipFrame = Items["Tooltip"].Instance

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = TooltipFrame,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = TooltipFrame,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                local TitleLabel = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = TooltipFrame,
                    ZIndex = 51,
                    TextColor3 = Library.Theme[TitleThemeKey] or Library.Theme["Accent"],
                    Text = TitleText,
                    Size = UDim2.new(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    Visible = ShowTitle
                }):AddToTheme({ TextColor3 = TitleThemeKey })
                TitleLabel.Instance.Text = TitleText
                TitleLabel.Instance.Visible = ShowTitle

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = TooltipFrame,
                    PaddingTop = UDim.new(0, 4),
                    PaddingBottom = UDim.new(0, 4),
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })

                local DescriptionLabel = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = TooltipFrame,
                    ZIndex = 51,
                    TextColor3 = Library.Theme["Text"],
                    Text = DescriptionText,
                    Size = UDim2.new(0, 0, 0, 15),
                    Position = ShowTitle and UDim2.new(0, 0, 0, 18) or UDim2.new(0, 0, 0, 0),
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = "Text" })
                DescriptionLabel.Instance.Text = DescriptionText

                local MouseLocation = UserInputService:GetMouseLocation()
                TooltipFrame.Position = UDim2.new(0, MouseLocation.X + 20, 0, MouseLocation.Y + 20)

                Library.ActiveTooltipDestroy = DestroyTooltip
                RenderStepped = Library:Connect(RunService.RenderStepped, function()
                    if not TooltipFrame or not TooltipFrame.Parent then
                        DestroyTooltip()
                        return
                    end

                    local UpdatedLocation = UserInputService:GetMouseLocation()
                    TooltipFrame.Position = UDim2.new(0, UpdatedLocation.X + 20, 0, UpdatedLocation.Y + 20)
                end)
            end

            Self:OnHover(CreateTooltip, DestroyTooltip)
            Library:Connect(Object.AncestryChanged, function(_, Parent)
                if Parent == nil then
                    DestroyTooltip()
                end
            end)
        end

        Library.Window = function(Self, Params)
            Params = Params or {}

            local Window = {
                IsOpen = true,
                Title = tostring(Params.Title or Params.title or Params.Name or Params.name or "@m6rko1"),
                DockButtonText = tostring(Params.ButtonName or Params.buttonName or "Main UI"),
                Pages = {},
                Items = {}
            }

            local Items = {}
            do
                Items["MainFrame"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    Size = UDim2.new(0, 552, 0, 451),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Items["MainFrame"]:MakeDraggable()
                Items["MainFrame"]:MakeResizeable(Vector2.new(Items["MainFrame"].Instance.AbsoluteSize.X,
                    Items["MainFrame"].Instance.AbsoluteSize.Y))

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Items["AccentLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = 'Accent' })

                Items["DarkLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    Position = UDim2.new(0, 0, 0, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Light Border"]
                }):AddToTheme({ BackgroundColor3 = 'Light Border' })


                Items["Shadow"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    ImageColor3 = Color3.fromRGB(0, 0, 0),
                    ScaleType = Enum.ScaleType.Slice,
                    ImageTransparency = 0.55,
                    Size = UDim2.new(1, 25, 1, 25),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = "http://www.roblox.com/asset/?id=18245826428",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    ZIndex = -1,
                    BorderSizePixel = 0,
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
                })

                Items["Header"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Visible = true,
                    Position = UDim2.new(0, 0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                })

                Items["HeaderFirstInline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Header"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 6, 0, 26),
                    Size = UDim2.new(1, -12, 1, -36),
                    BorderSizePixel = 0,
                    ZIndex = 2,
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["HeaderFirstInline"].Instance,
                    Color = Library.Theme["Border"],
                    LineJoinMode = Enum.LineJoinMode.Miter
                }):AddToTheme({ Color = function() return Library.Theme["Border"] end })

                Items["HeaderSecondInline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["HeaderFirstInline"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    ZIndex = 2,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["HeaderSecondInline"].Instance,
                    Color = Library.Theme["Outline"],
                    LineJoinMode = Enum.LineJoinMode.Miter
                }):AddToTheme({ Color = function() return Library.Theme["Outline"] end })

                Items["HeaderAccent"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["HeaderSecondInline"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = "Accent" })

                Items["HeaderThirdInline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["HeaderSecondInline"].Instance,
                    Position = UDim2.new(0, 0, 0, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({ BackgroundColor3 = function() return Library.Theme["Outline"] end })

                Items["HeaderOutline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["HeaderSecondInline"].Instance,
                    Position = UDim2.new(0, 0, 0, 2),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({ BackgroundColor3 = function() return Library.Theme["Border"] end })

                Items["HeaderInnerOutline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Header"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 6, 0, 26),
                    Size = UDim2.new(1, -12, 1, -36),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["HeaderInnerOutline"].Instance,
                    Color = Library.Theme["Background"],
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Thickness = 10000
                }):AddToTheme({ Color = function() return Library.Theme["Background"] end })

                Items["HeaderTitle"] = Library:Create("TextLabel", {
                    Name = "\0",
                    Parent = Items["HeaderInnerOutline"].Instance,
                    FontFace = Library.Font,
                    TextColor3 = Library.Theme["Text"],
                    TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
                    Text = Window.Title,
                    AnchorPoint = Vector2.new(0, 1),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -1, 0, -8),
                    AutomaticSize = Enum.AutomaticSize.XY,
                    TextSize = 9,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                }):AddToTheme({ TextColor3 = "Text" })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["HeaderTitle"].Instance,
                    LineJoinMode = Enum.LineJoinMode.Miter
                })

                Items["HeaderButtonHolder"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["HeaderInnerOutline"].Instance,
                    AnchorPoint = Vector2.new(1, 1),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 1, 0, -6),
                    Size = UDim2.new(0, 0, 0, 16),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["HeaderButtonHolder"].Instance,
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    Padding = UDim.new(0, 7),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["DockOutline"] = Library:Create("TextButton", {
                    Name = "\0",
                    Parent = Items["HeaderButtonHolder"].Instance,
                    AutoButtonColor = false,
                    Active = false,
                    Selectable = false,
                    Text = "",
                    Size = UDim2.new(0, 0, 0, 16),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({ BackgroundColor3 = function() return Library.Theme["Outline"] end })

                Items["DockInline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["DockOutline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({ BackgroundColor3 = function() return Library.Theme["Border"] end })

                Items["Dock"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["DockInline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = function() return Library.Theme["Section"] end })

                Items["DockText"] = Library:Create("TextLabel", {
                    Name = "\0",
                    Parent = Items["DockOutline"].Instance,
                    FontFace = Library.Font,
                    TextSize = 9,
                    Text = Window.DockButtonText,
                    TextColor3 = Window.IsOpen and Library.Theme["Text"] or Library.Theme["Inactive Text"],
                    TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    ZIndex = 2,
                    Size = UDim2.new(0, 0, 0, 15),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                }):AddToTheme({
                    TextColor3 = function()
                        return Window.IsOpen and Library.Theme["Text"] or Library.Theme["Inactive Text"]
                    end
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["DockText"].Instance,
                    LineJoinMode = Enum.LineJoinMode.Miter
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["DockText"].Instance,
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 5)
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["DockInline"].Instance,
                    PaddingRight = UDim.new(0, 2)
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["DockOutline"].Instance,
                    PaddingRight = UDim.new(0, 2)
                })

                Items["Header"].Instance.Visible = Window.IsOpen

                Items["PagesOutline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    Position = UDim2.new(0, 10, 0, 11),
                    Size = UDim2.new(1, -20, 0, 30),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border 2"]
                }):AddToTheme({ BackgroundColor3 = 'Border 2' })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["PagesOutline"].Instance,
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Padding = UDim.new(0, 1),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["PagesOutline"].Instance,
                    PaddingTop = UDim.new(0, 1),
                    PaddingBottom = UDim.new(0, 1),
                    PaddingRight = UDim.new(0, 1),
                    PaddingLeft = UDim.new(0, 1)
                })

                Items["ContentOutline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["MainFrame"].Instance,
                    Position = UDim2.new(0, 10, 0, 42),
                    Size = UDim2.new(1, -20, 1, -52),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border 2"]
                }):AddToTheme({ BackgroundColor3 = 'Border 2' })

                Items["Content"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ContentOutline"].Instance,
                    Position = UDim2.new(0, 2, 0, 2),
                    Size = UDim2.new(1, -4, 1, -4),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Window.Items = Items
                Library.MainWindowFrame = Items["MainFrame"].Instance
            end

            local Debounce = false

            local function CreateHeaderButton(Text, DefaultActive)
                local ButtonData = {
                    Active = DefaultActive == true
                }

                local ButtonItems = {}

                ButtonItems["Outline"] = Library:Create("TextButton", {
                    Name = "\0",
                    Parent = Items["HeaderButtonHolder"].Instance,
                    AutoButtonColor = false,
                    Active = false,
                    Selectable = false,
                    Text = "",
                    Size = UDim2.new(0, 0, 0, 16),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({ BackgroundColor3 = function() return Library.Theme["Outline"] end })

                ButtonItems["Inline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = ButtonItems["Outline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({ BackgroundColor3 = function() return Library.Theme["Border"] end })

                ButtonItems["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = ButtonItems["Inline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = function() return Library.Theme["Section"] end })

                ButtonItems["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    Parent = ButtonItems["Outline"].Instance,
                    FontFace = Library.Font,
                    TextSize = 9,
                    Text = tostring(Text or ""),
                    TextColor3 = ButtonData.Active and Library.Theme["Text"] or Library.Theme["Inactive Text"],
                    TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    ZIndex = 2,
                    Size = UDim2.new(0, 0, 0, 15),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                }):AddToTheme({
                    TextColor3 = function()
                        return ButtonData.Active and Library.Theme["Text"] or Library.Theme["Inactive Text"]
                    end
                })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = ButtonItems["Text"].Instance,
                    LineJoinMode = Enum.LineJoinMode.Miter
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = ButtonItems["Text"].Instance,
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 5)
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = ButtonItems["Inline"].Instance,
                    PaddingRight = UDim.new(0, 2)
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = ButtonItems["Outline"].Instance,
                    PaddingRight = UDim.new(0, 2)
                })

                function ButtonData:SetText(Value)
                    ButtonItems["Text"].Instance.Text = tostring(Value or "")
                end

                function ButtonData:SetActive(Value)
                    ButtonData.Active = Value == true
                    ButtonItems["Text"]:Tween({
                        TextColor3 = ButtonData.Active and Library.Theme["Text"] or Library.Theme["Inactive Text"]
                    })
                end

                function ButtonData:SetVisible(Value)
                    ButtonItems["Outline"].Instance.Visible = Value == true
                end

                function ButtonData:SetCallback(Callback)
                    ButtonData.Callback = Callback
                end

                ButtonItems["Outline"]:Connect("MouseButton1Down", function()
                    if type(ButtonData.Callback) == "function" then
                        ButtonData.Callback(ButtonData)
                    end
                end)

                ButtonData.Items = ButtonItems
                return ButtonData
            end

            local function UpdateDockState()
                Items["DockText"]:Tween({
                    TextColor3 = Window.IsOpen and Library.Theme["Text"] or Library.Theme["Inactive Text"]
                })
            end

            function Window:SetOpen(Bool)
                local Target = Bool and true or false
                if Window.IsOpen == Target then
                    return
                end

                Window.IsOpen = Target
                Items["Header"].Instance.Visible = Target
                Library:SetWindowVisibilityState(Target)
                Library:SetBackgroundEffectsVisible(Target, not Target)
                UpdateDockState()

                if Target then
                    Items["MainFrame"]:FadeDescendants(true)
                else
                    Items["MainFrame"].Instance.Visible = false
                end
            end

            function Window:Center()
                local AbsPos = Items["MainFrame"].Instance.AbsolutePosition
                Items["MainFrame"].Instance.AnchorPoint = Vector2.new(0, 0)
                Items["MainFrame"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y)
            end

            function Window:SetTitle(Text)
                Window.Title = tostring(Text or "@m6rko1")
                Items["HeaderTitle"].Instance.Text = Window.Title
            end

            function Window:SetDockText(Text)
                Window.DockButtonText = tostring(Text or "Main UI")
                Items["DockText"].Instance.Text = Window.DockButtonText
            end

            function Window:AddHeaderButton(Params)
                Params = Params or {}

                local Button = CreateHeaderButton(Params.Text or Params.Name or "Button", Params.Active)
                if type(Params.Callback) == "function" then
                    Button:SetCallback(Params.Callback)
                end

                return Button
            end

            Items["DockOutline"]:Connect("MouseButton1Down", function()
                Window:SetOpen(not Window.IsOpen)
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if UserInputService:GetFocusedTextBox() or Library.IsPickingKeybind then
                    return
                end

                if tostring(Input.KeyCode) == Library.MenuKeybind or tostring(Input.UserInputType) == Library.MenuKeybind then
                    Window:SetOpen(not Window.IsOpen)
                end
            end)

            Library:Connect(RunService.RenderStepped, function()
                if Window.IsOpen then
                    Library:GlobalUpdateOpenFrames()
                end
            end)

            Library:RegisterLayout("MainWindow", {
                Instance = Items["MainFrame"].Instance,
                SaveSize = true,
                MinimumSize = Vector2.new(552, 451)
            })

            Library:RegisterLayout("MainWindowDock", {
                Instance = Items["DockOutline"].Instance
            })

            UpdateDockState()
            Window:Center()
            Library:SetWindowVisibilityState(Window.IsOpen)
            Library:SetBackgroundEffectsVisible(Window.IsOpen, true)
            return setmetatable(Window, Library)
        end

        Library.Page = function(Self, Params)
            Params = Params or {}

            local Page = {
                Name = Params.Name or Params.name or "Page",

                Window = Self,
                Items = {},
                Pages = {},
                Active = false
            }

            local Items = {}
            do
                Items["Inactive"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Page.Window.Items["PagesOutline"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({ BackgroundColor3 = 'Outline' })

                Items["InactiveInline"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Inactive"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({ BackgroundColor3 = 'Outline' })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["InactiveInline"].Instance,
                    Rotation = -90,
                    Color = ColorSequence.new {
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(172, 172, 172))
                    }
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["InactiveInline"].Instance,
                    TextWrapped = true,
                    TextColor3 = Library.Theme["Text"],
                    Text = Page.Name,
                    Size = UDim2.new(0, 0, 0, 15),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Inactive"].Instance,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border 2"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border 2' })

                Items["Page"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.UnusedHolder.Instance,
                    BackgroundTransparency = 1,
                    Visible = false,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0
                })

                Items["Columns"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0, 10),
                    Size = UDim2.new(1, 0, 1, -10),
                    BorderSizePixel = 0
                })

                Items["SubPages"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 14, 0, 0),
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["SubPages"].Instance,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 15),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["SubPages"].Instance,
                    PaddingTop = UDim.new(0, 3)
                })

                Page.Items = Items
            end

            local Debounce = false

            function Page:Turn(Bool)
                if Debounce then
                    return
                end

                Debounce = true

                Page.Active = Bool

                if Bool then
                    Items["Text"]:ChangeItemTheme({ TextColor3 = "Accent" })
                    Items["Text"]:Tween({ TextColor3 = Library.Theme.Accent })
                else
                    Items["Text"]:ChangeItemTheme({ TextColor3 = "Text" })
                    Items["Text"]:Tween({ TextColor3 = Library.Theme.Text })
                end

                Items["Page"]:FadeDescendants(Bool, function()
                    Debounce = false

                    if Items["Page"].Instance.Visible then
                        Items["Page"].Instance.Parent = Page.Window.Items["Content"].Instance
                    else
                        Items["Page"].Instance.Parent = Library.UnusedHolder.Instance
                    end
                end)
            end

            Items["InactiveInline"]:Connect("MouseButton1Down", function()
                for Index, Value in Page.Window.Pages do
                    Value:Turn(Value == Page)
                end
            end)

            if #Page.Window.Pages == 0 then
                Page:Turn(true)
            end

            table.insert(Page.Window.Pages, Page)
            return setmetatable(Page, Library)
        end

        Library.SubPage = function(Self, Params)
            Params = Params or {}

            local Page = {
                Name = Params.Name or Params.name or "Page",

                Window = Self.Window,
                Page = Self,
                ColumnsData = {},
                Items = {},
                Active = false
            }

            local Items = {}
            do
                Items["Inactive"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Page.Page.Items["SubPages"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Page.Name,
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 0, 15),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                Items["Page"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.UnusedHolder.Instance,
                    BackgroundTransparency = 1,
                    Visible = false,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Padding = UDim.new(0, 12),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalFlex = Enum.UIFlexAlignment.Fill
                })

                Items["LeftColumn"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 0,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 100, 0, 100),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0)
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["LeftColumn"].Instance,
                    PaddingTop = UDim.new(0, 14),
                    PaddingLeft = UDim.new(0, 14),
                    PaddingBottom = UDim.new(0, 14)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["LeftColumn"].Instance,
                    Padding = UDim.new(0, 14),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["RightColumn"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 0,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 100, 0, 100),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0)
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["RightColumn"].Instance,
                    PaddingTop = UDim.new(0, 14),
                    PaddingRight = UDim.new(0, 14),
                    PaddingBottom = UDim.new(0, 14)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["RightColumn"].Instance,
                    Padding = UDim.new(0, 14),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Page.ColumnsData[1] = Items["LeftColumn"]
                Page.ColumnsData[2] = Items["RightColumn"]

                Page.Items = Items
            end

            local Debounce = false

            function Page:Turn(Bool)
                if Debounce then
                    return
                end

                Page.Active = Bool

                Debounce = true

                if Bool then
                    Items["Inactive"]:ChangeItemTheme({ TextColor3 = "Accent" })
                    Items["Inactive"]:Tween({ TextColor3 = Library.Theme.Accent })
                else
                    Items["Inactive"]:ChangeItemTheme({ TextColor3 = "Text" })
                    Items["Inactive"]:Tween({ TextColor3 = Library.Theme.Text })
                end

                Items["Page"]:FadeDescendants(Bool, function()
                    Debounce = false

                    if Items["Page"].Instance.Visible then
                        Items["Page"].Instance.Parent = Page.Page.Items["Columns"].Instance
                    else
                        Items["Page"].Instance.Parent = Library.UnusedHolder.Instance
                    end
                end)
            end

            Items["Inactive"]:Connect("MouseButton1Down", function()
                for Index, Value in Page.Page.Pages do
                    Value:Turn(Value == Page)
                end
            end)

            if #Page.Page.Pages == 0 then
                Page:Turn(true)
            end

            table.insert(Page.Page.Pages, Page)
            return setmetatable(Page, Library)
        end

        Library.Section = function(Self, Params)
            Params = Params or {}

            local Section = {
                Name = Params.Name or Params.name or "Section",
                Side = Params.Side or Params.side or 1,

                Window = Self.Window,
                Page = Self,
                Items = {},
            }

            local Items = {}
            do
                Items["SectionOutline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Section.Page.ColumnsData[Section.Side].Instance,
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({ BackgroundColor3 = 'Outline' })

                Items["Section"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["SectionOutline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = 'Section' })

                Items["Content"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 14, 0, 14),
                    Size = UDim2.new(1, -28, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    Padding = UDim.new(0, 7),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    PaddingBottom = UDim.new(0, 12)
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["SectionOutline"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Section.Name,
                    Size = UDim2.new(0, 0, 0, 4),
                    Position = UDim2.new(0, 6, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Section"]
                }):AddToTheme({ BackgroundColor3 = 'Section' })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Text"].Instance,
                    PaddingRight = UDim.new(0, 4),
                    PaddingLeft = UDim.new(0, 4)
                })

                Section.Items = Items
            end

            return setmetatable(Section, Library)
        end

        Library.Toggle = function(Self, Params)
            Params = Params or {}

            local Toggle = {
                Name = Params.Name or Params.name or "Toggle",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or false,
                Risky = Params.Risky or Params.risky or false,
                Tooltip = Params.Tooltip or Params.tooltip or nil,
                Callback = Params.Callback or Params.callback or function() end,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = false,
                Items = {}
            }

            local Parent

            if Params.Parent then
                Parent = Params.Parent
            else
                Parent = Toggle.Section.Items["Content"]
            end

            local Items = {}
            local ToggleButtonOffset = 0
            local ToggleTextOffset = 14
            do
                Items["Toggle"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, -ToggleButtonOffset, 0, 0),
                    Size = UDim2.new(1, ToggleButtonOffset, 0, 12),
                    BorderSizePixel = 0
                })

                local TooltipData = Toggle.Tooltip
                if Toggle.Risky and typeof(Toggle.Tooltip) == "table" then
                    TooltipData = table.clone(Toggle.Tooltip)
                    TooltipData.Risky = true
                end
                Items["Toggle"]:Tooltip(TooltipData)

                Items["Indicator"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Toggle"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.new(0, 8, 0, 8),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = 'Element' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Indicator"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({ Color = 'Border' })

                Items["Inline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Indicator"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = 'Accent' })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Toggle"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = Toggle.Name,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.new(0, 0, 0, 12),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, ToggleTextOffset, 0.5, -2),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Inactive Text' })

                if Toggle.Risky then
                    Items["Text"]:ChangeItemTheme({ TextColor3 = "Risky" })
                    Items["Text"].Instance.TextColor3 = Library.Theme["Risky"]
                end

                Items["SubElements"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Toggle"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["SubElements"].Instance,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["Toggle"]:OnHover(function()
                    Items["Indicator"]:Tween({ BackgroundColor3 = Library.Theme["Hovered Element"] })
                end, function()
                    Items["Indicator"]:Tween({ BackgroundColor3 = Library.Theme["Element"] })
                end)

                Toggle.Items = Items
            end

            function Toggle:Set(Bool)
                Toggle.Value = Bool

                if Bool then
                    Items["Inline"]:Tween({ BackgroundTransparency = 0, Size = UDim2.new(1, 0, 1, 0) })
                    if not Toggle.Risky then
                        Items["Text"]:ChangeItemTheme({ TextColor3 = "Text" })
                        Items["Text"]:Tween({ TextColor3 = Library.Theme.Text })
                    end
                else
                    Items["Inline"]:Tween({ BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 0) })
                    if not Toggle.Risky then
                        Items["Text"]:ChangeItemTheme({ TextColor3 = "Inactive Text" })
                        Items["Text"]:Tween({ TextColor3 = Library.Theme["Inactive Text"] })
                    end
                end

                Flags[Toggle.Flag] = Bool
                if Toggle.AttachedKeybind and Toggle.AttachedKeybind.SyncToggled then
                    Toggle.AttachedKeybind:SyncToggled(Bool)
                end
                Library:SafeCall(Toggle.Callback, Bool)
            end

            function Toggle:SetVisibility(Bool)
                Items["Toggle"].Instance.Visible = Bool
            end

            function Toggle:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Toggle:Settings()
                local Settingss = {
                    IsSettings = true
                }

                Items["SettingsButton"] = Library:Create("ImageButton", {
                    Name = "\0",
                    Parent = Items["SubElements"].Instance,
                    ImageColor3 = Library.Theme["Text"],
                    AutoButtonColor = false,
                    Image = "rbxassetid://124244905334583",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 12, 0, 12),
                    BorderSizePixel = 0
                }):AddToTheme({ ImageColor3 = 'Text' })

                local SettingsItems = {
                    IsOpen = false,
                    Items = {},
                }
                do
                    SettingsItems["ToggleSettings"] = Library:Create("Frame", {
                        Name = "\0",
                        Parent = Library.UnusedHolder.Instance,
                        Position = UDim2.new(0.5156353712081909, 0, 0.08411215990781784, 0),
                        Visible = false,
                        Size = UDim2.new(0, 254, 0, 242),
                        BorderSizePixel = 0,
                        BackgroundColor3 = Library.Theme["Background"]
                    }):AddToTheme({ BackgroundColor3 = 'Background' })

                    Library:Create("UIStroke", {
                        Name = "\0",
                        Parent = SettingsItems["ToggleSettings"].Instance,
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                        LineJoinMode = Enum.LineJoinMode.Miter,
                        Color = Library.Theme["Outline"]
                    }):AddToTheme({ Color = 'Outline' })

                    Library:Create("UIStroke", {
                        Name = "\0",
                        Parent = SettingsItems["ToggleSettings"].Instance,
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                        LineJoinMode = Enum.LineJoinMode.Miter,
                        Color = Library.Theme["Border"],
                        BorderOffset = UDim.new(0, 1)
                    }):AddToTheme({ Color = 'Border' })

                    SettingsItems["Text"] = Library:Create("TextLabel", {
                        Name = "\0",
                        FontFace = Library.Font,
                        TextSize = Library.FontSize,
                        Parent = SettingsItems["ToggleSettings"].Instance,
                        TextColor3 = Library.Theme["Text"],
                        Text = Toggle.Name,
                        Size = UDim2.new(0, 0, 0, 12),
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 28, 0, 9),
                        BorderSizePixel = 0,
                        AutomaticSize = Enum.AutomaticSize.X
                    }):AddToTheme({ TextColor3 = 'Text' })

                    SettingsItems["Content"] = Library:Create("ScrollingFrame", {
                        Name = "\0",
                        Parent = SettingsItems["ToggleSettings"].Instance,
                        AutomaticCanvasSize = Enum.AutomaticSize.Y,
                        BorderSizePixel = 0,
                        CanvasSize = UDim2.new(0, 0, 0, 0),
                        MidImage = "rbxassetid://86870199131153",
                        ClipsDescendants = true,
                        ScrollBarThickness = 2,
                        Size = UDim2.new(1, 0, 1, -30),
                        Selectable = false,
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 0, 0, 30),
                        BottomImage = "rbxassetid://86870199131153",
                        TopImage = "rbxassetid://86870199131153"
                    })

                    Library:Create("UIPadding", {
                        Name = "\0",
                        Parent = SettingsItems["Content"].Instance,
                        PaddingTop = UDim.new(0, 5),
                        PaddingBottom = UDim.new(0, 5),
                        PaddingRight = UDim.new(0, 10),
                        PaddingLeft = UDim.new(0, 10)
                    })

                    Library:Create("UIListLayout", {
                        Name = "\0",
                        Parent = SettingsItems["Content"].Instance,
                        Padding = UDim.new(0, 5),
                        SortOrder = Enum.SortOrder.LayoutOrder
                    })

                    SettingsItems["SettingsButton"] = Library:Create("ImageButton", {
                        Name = "\0",
                        Parent = SettingsItems["ToggleSettings"].Instance,
                        ImageColor3 = Library.Theme["Text"],
                        AutoButtonColor = false,
                        Image = "rbxassetid://124244905334583",
                        BackgroundTransparency = 1,
                        Position = UDim2.new(0, 10, 0, 10),
                        Size = UDim2.new(0, 12, 0, 12),
                        BorderSizePixel = 0
                    }):AddToTheme({ ImageColor3 = 'Text' })

                    Settingss.Items = SettingsItems
                end

                local Debounce = false
                local RenderStepped
                local SettingsHolder = SettingsItems["ToggleSettings"].Instance
                local SettingsButton = Items["SettingsButton"].Instance

                Settingss.AttachedButton = SettingsButton
                Settingss.CanUpdateNow = false
                Settingss.Frame = SettingsHolder

                function Settingss:SetOpen(Bool)
                    if Debounce then
                        return
                    end

                    Settingss.IsOpen = Bool

                    Debounce = true

                    if Settingss.IsOpen then
                        SettingsHolder.Position = UDim2.new(0, SettingsButton.AbsolutePosition.X, 0,
                            SettingsButton.AbsolutePosition.Y + SettingsButton.AbsoluteSize.Y + GuiInset)

                        SettingsHolder.Parent = Library.Holder.Instance
                        SettingsHolder.Visible = true
                        SettingsItems["ToggleSettings"]:Tween({
                            Position = UDim2.new(0, SettingsButton.AbsolutePosition
                                .X, 0, SettingsButton.AbsolutePosition.Y + SettingsButton.AbsoluteSize.Y + 10 + GuiInset)
                        })

                        SettingsItems["ToggleSettings"]:FadeDescendants(true, function()
                            Debounce = false
                            Settingss.CanUpdateNow = true
                        end)

                        for Index, Value in Library.OpenFrames do
                            Value:SetOpen(false)
                        end

                        Library.OpenFrames[Settingss] = Settingss
                    else
                        for _, OpenFrame in Library.OpenFrames do
                            if OpenFrame
                                and OpenFrame ~= Settingss
                                and OpenFrame.IsOpen
                                and OpenFrame.SetOpen
                                and OpenFrame.AttachedButton
                                and OpenFrame.AttachedButton:IsDescendantOf(SettingsHolder)
                            then
                                OpenFrame:SetOpen(false)
                            end
                        end

                        for _, OpenFrame in Library.OpenFrames do
                            if OpenFrame and OpenFrame ~= Settingss and OpenFrame.IsOpen and OpenFrame.SetOpen then
                                OpenFrame:SetOpen(false)
                            end
                        end

                        SettingsItems["ToggleSettings"]:Tween({
                            Position = UDim2.new(0, SettingsButton.AbsolutePosition
                                .X, 0, SettingsButton.AbsolutePosition.Y + SettingsButton.AbsoluteSize.Y - 10 + GuiInset)
                        })
                        SettingsItems["ToggleSettings"]:FadeDescendants(false, function()
                            SettingsHolder.Parent = Library.UnusedHolder.Instance
                            Debounce = false
                            Settingss.CanUpdateNow = false
                        end)

                        if Library.OpenFrames[Settingss] then
                            Library.OpenFrames[Settingss] = nil
                        end

                        if RenderStepped then
                            RenderStepped:Disconnect()
                            RenderStepped = nil
                        end
                    end

                    local Descendants = SettingsHolder:GetDescendants()
                    table.insert(Descendants, SettingsHolder)

                    for Index, Value in Descendants do
                        if Value.ClassName:find("UI") then
                            continue
                        end

                        Value.ZIndex = Settingss.IsOpen and 2 or 1
                    end
                end

                Items["SettingsButton"]:Connect("MouseButton1Down", function()
                    Settingss:SetOpen(not Settingss.IsOpen)
                end)

                Library:Connect(UserInputService.InputBegan, function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        if Settingss.IsOpen then
                            if SettingsItems["ToggleSettings"]:IsMouseOverFrame() then
                                return
                            end

                            for _, OpenFrame in Library.OpenFrames do
                                if OpenFrame
                                    and OpenFrame ~= Settingss
                                    and OpenFrame.IsOpen
                                    and OpenFrame.Frame
                                    and OpenFrame.Frame:IsMouseOverFrame()
                                then
                                    return
                                end
                            end

                            Settingss:SetOpen(false)
                        end
                    end
                end)

                return setmetatable(Settingss, Library)
            end

            function Toggle:Colorpicker(Data)
                Data = Data or {}

                local Colorpicker = {
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Toggle.Name),
                    Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                    Callback = Data.Callback or Data.callback or function() end,
                    Alpha = Data.Alpha or Data.alpha or 0,

                    Window = Toggle.Window,
                    Page = Toggle.Page,
                    Section = Toggle.Section,
                }

                local NewColorpicker = Library:CreateColorpicker({
                    Parent = Items["SubElements"],
                    Page = Colorpicker.Page,
                    Section = Colorpicker.Section,
                    Flag = Colorpicker.Flag,
                    Default = Colorpicker.Default,
                    Callback = Colorpicker.Callback,
                    Alpha = Colorpicker.Alpha
                })

                return NewColorpicker
            end

            function Toggle:Keybind(Data)
                Data = Data or {}

                local Keybind = {
                    Name = Data.Name or Data.name or Toggle.Name,
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Toggle.Name),
                    Default = Data.Default or Data.default,
                    Callback = Data.Callback or Data.callback or function() end,
                    Mode = Data.Mode or Data.mode or "Toggle",

                    Window = Toggle.Window,
                    Page = Toggle.Page,
                    Section = Toggle.Section,
                }

                local DefaultToggled = Data.DefaultToggled
                if DefaultToggled == nil and Keybind.Mode == "Toggle" and Toggle.Default == true then
                    DefaultToggled = Toggle.Value
                end

                local NewKeybind = Library:CreateKeybind({
                    Parent = Items["SubElements"],
                    Name = Keybind.Name,
                    Page = Keybind.Page,
                    Section = Keybind.Section,
                    Flag = Keybind.Flag,
                    Default = Keybind.Default,
                    DefaultToggled = DefaultToggled,
                    ParentToggle = Toggle,
                    Mode = Keybind.Mode,
                    Callback = Keybind.Callback
                })

                Toggle.AttachedKeybind = NewKeybind
                return NewKeybind
            end

            Items["Toggle"]:Connect("MouseButton1Down", function()
                Toggle:Set(not Toggle.Value)
            end)

            Toggle:Set(Toggle.Default)

            SetFlags[Toggle.Flag] = function(Value)
                Toggle:Set(Value)
            end

            return setmetatable(Toggle, Library)
        end

        Library.Button = function(Self, Params)
            Params = Params or {}

            local Button = {
                Name = Params.Name or Params.name or "Button",
                Callback = Params.Callback or Params.callback or function() end,
                Tooltip = Params.Tooltip or Params.tooltip or nil,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,
                Items = {}
            }

            local Items = {}
            do
                Items["Button"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Button.Section.Items["Content"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(1, 0, 0, 18),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = 'Element' })

                Items["Button"]:Tooltip(Button.Tooltip)

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Button"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Button"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Button"].Instance,
                    Rotation = -90,
                    Color = ColorSequence.new {
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(172, 172, 172))
                    }
                })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Button"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Button.Name,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Size = UDim2.new(0, 0, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0.5, -1),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                Items["Button"]:OnHover(function()
                    Items["Button"]:Tween({ BackgroundColor3 = Library.Theme["Hovered Element"] })
                end, function()
                    Items["Button"]:Tween({ BackgroundColor3 = Library.Theme["Element"] })
                end)

                Button.Items = Items
            end

            function Button:Press()
                Items["Button"]:ChangeItemTheme({ BackgroundColor3 = "Accent" })
                Items["Button"]:Tween({ BackgroundColor3 = Library.Theme.Accent })
                task.wait(0.1)
                if Items["Button"] and Items["Button"].Instance and Items["Button"].Instance.Parent then
                    Items["Button"]:ChangeItemTheme({ BackgroundColor3 = "Element" })
                    Items["Button"]:Tween({ BackgroundColor3 = Library.Theme.Element })
                end

                Library:SafeCall(Button.Callback)
            end

            function Button:SetVisibility(Bool)
                Items["Button"].Instance.Visible = Bool
            end

            function Button:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            Items["Button"]:Connect("MouseButton1Down", function()
                Button:Press()
            end)

            return setmetatable(Button, Library)
        end

        Library.Slider = function(Self, Params)
            Params = Params or {}

            local Slider = {
                Name = Params.Name or Params.name or "Slider",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or 0,
                Min = Params.Min or Params.min or 0,
                Tooltip = Params.Tooltip or Params.tooltip or nil,
                Max = Params.Max or Params.max or 100,
                Callback = Params.Callback or Params.callback or function() end,
                Decimals = Params.Decimals or Params.decimals or 1,
                Suffix = Params.Suffix or Params.suffix or "",

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = 0,
                Sliding = false,
                Items = {}
            }

            local Items = {}
            do
                Items["Slider"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Slider.Section.Items["Content"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 25),
                    BorderSizePixel = 0
                })

                Items["Slider"]:Tooltip(Slider.Tooltip)

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Slider"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Slider.Name,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 0, 12),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                Items["RealSlider"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Slider"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 6),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = 'Element' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RealSlider"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({ Color = 'Border' })

                Items["Accent"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["RealSlider"].Instance,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({ BackgroundColor3 = 'Accent' })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Accent"].Instance,
                    Rotation = -90,
                    Color = ColorSequence.new {
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(172, 172, 172))
                    }
                })

                Items["Value"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Accent"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "100%",
                    AnchorPoint = Vector2.new(1, 0),
                    Size = UDim2.new(0, 0, 0, 12),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Value"].Instance,
                    LineJoinMode = Enum.LineJoinMode.Miter
                })

                Items["RealSlider"]:OnHover(function()
                    Items["RealSlider"]:Tween({ BackgroundColor3 = Library.Theme["Hovered Element"] })
                end, function()
                    Items["RealSlider"]:Tween({ BackgroundColor3 = Library.Theme["Element"] })
                end)

                Slider.Items = Items
            end

            function Slider:Set(Value)
                local Raw = tonumber(Value) or Slider.Min
                if Raw ~= Raw then
                    Raw = Slider.Min
                end
                local Clamped = math.clamp(Raw, Slider.Min, Slider.Max)
                Slider.Value = math.clamp(Library:Round(Clamped, Slider.Decimals), Slider.Min, Slider.Max)

                local Range = Slider.Max - Slider.Min
                local Ratio = Range ~= 0 and math.clamp((Slider.Value - Slider.Min) / Range, 0, 1) or 0
                Items["Accent"]:Tween(
                    { Size = UDim2.new(Ratio, 0, 1, 0) },
                    TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Quart, Enum.EasingDirection.Out))
                Items["Value"].Instance.Text = string.format("%s%s", Slider.Value, Slider.Suffix)

                Flags[Slider.Flag] = Slider.Value
                Library:SafeCall(Slider.Callback, Slider.Value)
            end

            function Slider:SetVisibility(Bool)
                Items["Slider"].Instance.Visible = Bool
            end

            function Slider:GetSize(Input)
                local Width = Items["RealSlider"].Instance.AbsoluteSize.X
                if Width <= 0 then
                    return Slider.Value
                end
                local PosX = (Input and Input.Position and Input.Position.X) or UserInputService:GetMouseLocation().X
                local SizeX = math.clamp((PosX - Items["RealSlider"].Instance.AbsolutePosition.X) / Width, 0, 1)
                local Value = ((Slider.Max - Slider.Min) * SizeX) + Slider.Min

                return Value
            end

            function Slider:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            local InputChanged
            local Hitbox = Library:Create("TextButton", {
                Name = "\0",
                Parent = Items["Slider"].Instance,
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, 0, 1, 2),
                Size = UDim2.new(1, 0, 0, 14),
                BorderSizePixel = 0,
                ZIndex = 1
            })

            local function BeginSlide(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    Slider.Sliding = true
                    Library.IsSliding = true

                    local Value = Slider:GetSize(Input)
                    Slider:Set(Value)

                    if InputChanged then
                        return
                    end

                    InputChanged = Library:Connect(Input.Changed, function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            Slider.Sliding = false
                            Library.IsSliding = false
                            if InputChanged then
                                InputChanged:Disconnect()
                                InputChanged = nil
                            end
                        end
                    end)
                end
            end

            Items["RealSlider"]:Connect("InputBegan", BeginSlide)
            Hitbox:Connect("InputBegan", BeginSlide)

            Library:Connect(UserInputService.InputEnded, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if Slider.Sliding then
                        Slider.Sliding = false
                        Library.IsSliding = false
                        if InputChanged then
                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if Slider.Sliding then
                        local Value = Slider:GetSize(Input)

                        Slider:Set(Value)
                    end
                end
            end)

            Slider:Set(Slider.Default)

            SetFlags[Slider.Flag] = function(Value)
                Slider:Set(Value)
            end

            return setmetatable(Slider, Library)
        end

        Library.Dropdown = function(Self, Params)
            Params = Params or {}

            local Dropdown = {
                Name = Params.Name or Params.name or "Dropdown",
                OptionItems = Params.Items or Params.items or {},
                Tooltip = Params.Tooltip or Params.tooltip or nil,
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or "",
                Callback = Params.Callback or Params.callback or function() end,
                Multi = Params.Multi or Params.multi or false,
                MaxSize = Params.MaxSize or Params.maxSize or 0,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = {} :: any,
                Options = {},
                IsOpen = false,
                Items = {}
            }

            local Parent

            if Params.Parent then
                Parent = Params.Parent
            else
                Parent = Dropdown.Section.Items["Content"]
            end

            local Items = {}
            do
                Items["Dropdown"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 40),
                    BorderSizePixel = 0
                })

                Items["Dropdown"]:Tooltip(Dropdown.Tooltip)

                Items["RealDropdown"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Dropdown"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 20),
                    ClipsDescendants = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = 'Element' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance,
                    Rotation = -90,
                    Color = ColorSequence.new {
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(172, 172, 172))
                    }
                })

                Items["Value"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["RealDropdown"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "...",
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.new(1, -24, 0, 15),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 8, 0.5, -1),
                    BorderSizePixel = 0,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd
                }):AddToTheme({ TextColor3 = 'Text' })

                Items["Icon"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance,
                    ImageColor3 = Library.Theme["Text"],
                    AnchorPoint = Vector2.new(1, 0.5),
                    Image = "rbxassetid://88550711858254",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -4, 0.5, 0),
                    Size = UDim2.new(0, 14, 0, 14),
                    BorderSizePixel = 0
                }):AddToTheme({ ImageColor3 = 'Text' })

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Dropdown"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Dropdown.Name,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 0, 12),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                Items["OptionHolder"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.UnusedHolder.Instance,
                    Visible = false,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 210, 0, 50),
                    Position = UDim2.new(0, 1056, 0, 521),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({ BackgroundColor3 = 'Background' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    Padding = UDim.new(0, 3),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    PaddingTop = UDim.new(0, 4),
                    PaddingLeft = UDim.new(0, 8),
                    PaddingBottom = UDim.new(0, 6)
                })

                Items["RealDropdown"]:OnHover(function()
                    Items["RealDropdown"]:Tween({ BackgroundColor3 = Library.Theme["Hovered Element"] })
                end, function()
                    Items["RealDropdown"]:Tween({ BackgroundColor3 = Library.Theme["Element"] })
                end)

                Dropdown.Items = Items
            end

            function Dropdown:Set(Value)
                if Dropdown.Multi then
                    if type(Value) ~= "table" then
                        return
                    end

                    Dropdown.Value = Value

                    local SelectedLookup = {}
                    for _, ItemName in Value do
                        SelectedLookup[ItemName] = true
                    end

                    for Name, OptionData in Dropdown.Options do
                        if SelectedLookup[Name] then
                            OptionData.IsSelected = true
                            OptionData:ToggleState("Active")
                        else
                            OptionData.IsSelected = false
                            OptionData:ToggleState("Inactive")
                        end
                    end

                    Flags[Dropdown.Flag] = Value
                    Items["Value"].Instance.Text = #Value > 0 and table.concat(Value, ", ") or "..."
                else
                    if not Dropdown.Options[Value] then
                        return
                    end

                    local OptionData = Dropdown.Options[Value]

                    Dropdown.Value = Value

                    for Index, Option in Dropdown.Options do
                        if Option ~= OptionData then
                            Option.IsSelected = false
                            Option:ToggleState("Inactive")
                        else
                            Option.IsSelected = true
                            Option:ToggleState("Active")
                        end
                    end

                    Flags[Dropdown.Flag] = Value
                    Items["Value"].Instance.Text = Value
                end

                Library:SafeCall(Dropdown.Callback, Dropdown.Value)
            end

            function Dropdown:Add(Value)
                local OptionButton = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["OptionHolder"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Value,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, -8, 0, 15),
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = 'Text' })

                local OptionData = {
                    Button = OptionButton,
                    Name = Value,
                    IsSelected = false
                }

                function OptionData:ToggleState(Value)
                    if Value == "Active" then
                        OptionData.Button:ChangeItemTheme({ TextColor3 = "Accent" })
                        OptionData.Button:Tween({ TextColor3 = Library.Theme.Accent })
                    else
                        OptionData.Button:ChangeItemTheme({ TextColor3 = "Text" })
                        OptionData.Button:Tween({ TextColor3 = Library.Theme.Text })
                    end
                end

                function OptionData:Set()
                    if Dropdown.Multi then
                        OptionData.IsSelected = not OptionData.IsSelected

                        local Index = table.find(Dropdown.Value, OptionData.Name)

                        if Index then
                            table.remove(Dropdown.Value, Index)
                        else
                            table.insert(Dropdown.Value, OptionData.Name)
                        end

                        OptionData:ToggleState(Index and "Inactive" or "Active")

                        Flags[Dropdown.Flag] = Dropdown.Value

                        local TextFormat = #Dropdown.Value > 0 and table.concat(Dropdown.Value, ", ") or ""
                        Items["Value"].Instance.Text = TextFormat
                    else
                        Dropdown.Value = OptionData.Name
                        Flags[Dropdown.Flag] = OptionData.Name

                        OptionData.IsSelected = true
                        OptionData:ToggleState("Active")

                        for Index, Value in Dropdown.Options do
                            if Value ~= OptionData then
                                Value.IsSelected = false
                                Value:ToggleState("Inactive")
                            end
                        end

                        Items["Value"].Instance.Text = OptionData.Name
                    end

                    Library:SafeCall(Dropdown.Callback, Dropdown.Value)
                end

                OptionData.Button:Connect("MouseButton1Down", function()
                    OptionData:Set()
                end)

                Dropdown.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function Dropdown:Remove(Option)
                if Dropdown.Options[Option] then
                    Dropdown.Options[Option].Button.Instance:Destroy()
                    Dropdown.Options[Option] = nil
                end
            end

            function Dropdown:Refresh(List)
                for Index, Value in Dropdown.Options do
                    Dropdown:Remove(Value.Name)
                end

                for Index, Value in List do
                    Dropdown:Add(Value)
                end
            end

            function Dropdown:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Dropdown:SetVisibility(Bool)
                Items["Dropdown"].Instance.Visible = Bool
            end

            local Debounce = false
            local RenderStepped
            local OptionHolder = Items["OptionHolder"].Instance
            local RealDropdown = Items["RealDropdown"].Instance

            Dropdown.AttachedButton = RealDropdown
            Dropdown.CanUpdateNow = false
            Dropdown.Frame = OptionHolder

            function Dropdown:SetOpen(Bool)
                if Debounce then
                    return
                end

                Dropdown.IsOpen = Bool

                Debounce = true

                if Dropdown.IsOpen then
                    Items["Icon"]:Tween({ Rotation = -90 })
                    OptionHolder.Position = UDim2.new(0, RealDropdown.AbsolutePosition.X, 0,
                        RealDropdown.AbsolutePosition.Y + RealDropdown.AbsoluteSize.Y + GuiInset)
                    OptionHolder.Size = UDim2.new(0, RealDropdown.AbsoluteSize.X, 0, Dropdown.MaxSize)

                    OptionHolder.Parent = Library.Holder.Instance
                    OptionHolder.Visible = true
                    Items["OptionHolder"]:Tween({
                        Position = UDim2.new(0, RealDropdown.AbsolutePosition.X, 0,
                            RealDropdown.AbsolutePosition.Y + RealDropdown.AbsoluteSize.Y + 10 + GuiInset)
                    })

                    Items["OptionHolder"]:FadeDescendants(true, function()
                        Debounce = false
                        Dropdown.CanUpdateNow = true
                    end)

                    for Index, Value in Library.OpenFrames do
                        if not Params.Parent and not Dropdown.Section.IsSettings then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Dropdown] = Dropdown
                else
                    Items["Icon"]:Tween({ Rotation = 0 })
                    Items["OptionHolder"]:Tween({
                        Position = UDim2.new(0, RealDropdown.AbsolutePosition.X, 0,
                            RealDropdown.AbsolutePosition.Y + RealDropdown.AbsoluteSize.Y - 10 + GuiInset)
                    })
                    Items["OptionHolder"]:FadeDescendants(false, function()
                        OptionHolder.Parent = Library.UnusedHolder.Instance
                        Debounce = false
                        Dropdown.CanUpdateNow = false
                    end)

                    if Library.OpenFrames[Dropdown] then
                        Library.OpenFrames[Dropdown] = nil
                    end

                    if RenderStepped then
                        RenderStepped:Disconnect()
                        RenderStepped = nil
                    end
                end

                local Descendants = OptionHolder:GetDescendants()
                table.insert(Descendants, OptionHolder)

                for Index, Value in Descendants do
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    if not Params.Parent then
                        Value.ZIndex = Dropdown.IsOpen and 3 or 1
                    else
                        Value.ZIndex = Dropdown.IsOpen and 6 or 1
                    end
                end
            end

            Items["RealDropdown"]:Connect("MouseButton1Down", function()
                Dropdown:SetOpen(not Dropdown.IsOpen)
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if Dropdown.IsOpen then
                        if Items["OptionHolder"]:IsMouseOverFrame() then
                            return
                        end

                        Dropdown:SetOpen(false)
                    end
                end
            end)

            Items["RealDropdown"]:Connect("Changed", function(Property)
                if Property == "AbsolutePosition" and Dropdown.IsOpen then
                    local Section = Dropdown.Section
                    local SectionItem = Section and Section.Items and Section.Items["Section"]
                    local SectionInstance = SectionItem and SectionItem.Instance
                    local SectionParent = SectionInstance and SectionInstance.Parent

                    if SectionParent then
                        Dropdown.IsOpen = not Items["OptionHolder"]:IsClipped(SectionParent)
                    else
                        Dropdown.IsOpen = false
                    end
                    Items["OptionHolder"].Instance.Visible = Dropdown.IsOpen
                end
            end)

            for Index, Value in Dropdown.OptionItems do
                Dropdown:Add(Value)
            end

            Dropdown:Set(Dropdown.Default)

            SetFlags[Dropdown.Flag] = function(Value)
                Dropdown:Set(Value)
            end

            return setmetatable(Dropdown, Library)
        end

        Library.Label = function(Self, Params)
            Params = Params or {}

            local Label = {
                Name = Params.Name or Params.name or "Label",
                Tooltip = Params.Tooltip or Params.tooltip or nil,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Items = {}
            }

            local Items = {}
            do
                Items["Label"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Label.Section.Items["Content"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 12),
                    BorderSizePixel = 0
                })

                Items["Label"]:Tooltip(Label.Tooltip)

                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Label"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Label.Name,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Size = UDim2.new(0, 0, 0, 12),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                Items["SubElements"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Label"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["SubElements"].Instance,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Label.Items = Items
            end

            function Label:SetVisibility(Bool)
                Items["Label"].Instance.Visible = Bool
            end

            function Label:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Label:Colorpicker(Data)
                Data = Data or {}

                local Colorpicker = {
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Label.Name),
                    Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                    Callback = Data.Callback or Data.callback or function() end,
                    Alpha = Data.Alpha or Data.alpha or 0,

                    Window = Label.Window,
                    Page = Label.Page,
                    Section = Label.Section,
                }

                local NewColorpicker = Library:CreateColorpicker({
                    Parent = Items["SubElements"],
                    Page = Colorpicker.Page,
                    Section = Colorpicker.Section,
                    Flag = Colorpicker.Flag,
                    Default = Colorpicker.Default,
                    Callback = Colorpicker.Callback,
                    Alpha = Colorpicker.Alpha
                })

                return NewColorpicker
            end

            function Label:Keybind(Data)
                Data = Data or {}

                local Keybind = {
                    Name = Data.Name or Data.name or Label.Name,
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Label.Name),
                    Default = Data.Default or Data.default,
                    Callback = Data.Callback or Data.callback or function() end,
                    Mode = Data.Mode or Data.mode or "Toggle",

                    Window = Label.Window,
                    Page = Label.Page,
                    Section = Label.Section,
                }

                local NewKeybind = Library:CreateKeybind({
                    Parent = Items["SubElements"],
                    Name = Keybind.Name,
                    Page = Keybind.Page,
                    Section = Keybind.Section,
                    Flag = Keybind.Flag,
                    Default = Keybind.Default,
                    DefaultToggled = Data.DefaultToggled,
                    Mode = Keybind.Mode,
                    Callback = Keybind.Callback
                })

                return NewKeybind
            end

            Label:SetText(Label.Name)

            return setmetatable(Label, Library)
        end

        Library.Textbox = function(Self, Params)
            Params = Params or {}

            local Textbox = {
                Name = Params.Name or Params.name or "Textbox",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or "",
                Callback = Params.Callback or Params.callback or function() end,
                Tooltip = Params.Tooltip or Params.tooltip or nil,
                Finished = Params.Finished or Params.finished or false,
                Numeric = Params.Numeric or Params.numeric or false,
                Placeholder = Params.Placeholder or Params.placeholder or "...",

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,
                Value = "",

                Items = {},
            }

            local Items = {}
            do
                Items["Textbox"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Textbox.Section.Items["Content"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0
                })

                Items["Textbox"]:Tooltip(Textbox.Tooltip)

                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Textbox"].Instance,
                    ClipsDescendants = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = 'Element' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, -1)
                }):AddToTheme({ Color = 'Border' })

                Items["Input"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Background"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    PlaceholderText = Textbox.Placeholder,
                    Size = UDim2.new(1, -16, 0, 15),
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 8, 0.5, -1),
                    ClearTextOnFocus = false,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = 'Text' })

                Textbox.Items = Items
            end

            function Textbox:SetVisibility(Bool)
                Items["Textbox"].Instance.Visible = Bool
            end

            function Textbox:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Textbox:Set(Value)
                if Textbox.Numeric then
                    if (not tonumber(Value)) and string.len(tostring(Value)) > 0 then
                        Value = Textbox.Value
                    end
                end

                Textbox.Value = Value
                Items["Input"].Instance.Text = Value
                Flags[Textbox.Flag] = Value

                Library:SafeCall(Textbox.Callback, Value)
            end

            if Textbox.Finished then
                Items["Input"]:Connect("FocusLost", function(EnterPressed)
                    if EnterPressed then
                        Textbox:Set(Items["Input"].Instance.Text)
                    end
                end)
            else
                Library:Connect(Items["Input"].Instance:GetPropertyChangedSignal("Text"), function()
                    Textbox:Set(Items["Input"].Instance.Text)
                end)
            end

            Textbox:Set(Textbox.Default)

            SetFlags[Textbox.Flag] = function(Value)
                Textbox:Set(Value)
            end

            return setmetatable(Textbox, Library)
        end

        Library.Searchbox = function(Self, Params)
            Params = Params or {}

            local Dropdown = {
                OptionItems = Params.Items or Params.items or {},
                Tooltip = Params.Tooltip or Params.tooltip or nil,
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or "",
                Callback = Params.Callback or Params.callback or function() end,
                Multi = Params.Multi or Params.multi or false,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = {} :: any,
                Options = {},
                Items = {}
            }

            local Items = {}
            do
                Items["Searchbox"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Dropdown.Section.Items["Content"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 173),
                    BorderSizePixel = 0
                })

                Items["Search"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Searchbox"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0
                })

                Items["SearchBackground"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Search"].Instance,
                    ClipsDescendants = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = 'Element' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["SearchBackground"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["SearchBackground"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["SearchBackground"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, -1)
                }):AddToTheme({ Color = 'Border' })

                Items["Input"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["SearchBackground"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    PlaceholderText = "Search",
                    Size = UDim2.new(1, -16, 0, 15),
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    BackgroundTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Position = UDim2.new(0, 8, 0.5, 0),
                    ClearTextOnFocus = false,
                    BorderSizePixel = 0
                }):AddToTheme({ TextColor3 = 'Text', PlaceholderColor3 = 'Inactive Text' })

                Items["RealSearchbox"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Searchbox"].Instance,
                    Position = UDim2.new(0, 0, 0, 25),
                    Size = UDim2.new(1, 0, 1, -25),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({ BackgroundColor3 = 'Element' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RealSearchbox"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = 'Border' })

                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["RealSearchbox"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = 'Outline' })

                Items["Holder"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["RealSearchbox"].Instance,
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0),
                    ScrollBarImageColor3 = Library.Theme["Accent"],
                    MidImage = "rbxassetid://129030709932941",
                    ScrollBarThickness = 1,
                    Size = UDim2.new(1, -8, 1, -8),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 4, 0, 4),
                    BottomImage = "rbxassetid://129030709932941",
                    TopImage = "rbxassetid://129030709932941"
                }):AddToTheme({ ScrollBarImageColor3 = 'Accent' })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    Padding = UDim.new(0, 3),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    PaddingBottom = UDim.new(0, 6),
                    PaddingLeft = UDim.new(0, 6)
                })

                Dropdown.Items = Items
            end

            function Dropdown:Set(Value)
                if Dropdown.Multi then
                    if type(Value) ~= "table" then
                        return
                    end

                    Dropdown.Value = Value

                    local SelectedLookup = {}
                    for _, ItemName in Value do
                        SelectedLookup[ItemName] = true
                    end

                    for Name, OptionData in Dropdown.Options do
                        if SelectedLookup[Name] then
                            OptionData.IsSelected = true
                            OptionData:ToggleState("Active")
                        else
                            OptionData.IsSelected = false
                            OptionData:ToggleState("Inactive")
                        end
                    end

                    Flags[Dropdown.Flag] = Value
                else
                    if not Dropdown.Options[Value] then
                        return
                    end

                    local OptionData = Dropdown.Options[Value]

                    Dropdown.Value = Value

                    for Index, Option in Dropdown.Options do
                        if Option ~= OptionData then
                            Option.IsSelected = false
                            Option:ToggleState("Inactive")
                        else
                            Option.IsSelected = true
                            Option:ToggleState("Active")
                        end
                    end

                    Flags[Dropdown.Flag] = Value
                end

                Library:SafeCall(Dropdown.Callback, Dropdown.Value)
            end

            function Dropdown:Add(Value)
                local OptionButton = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Value,
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 0, 15),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({ TextColor3 = 'Text' })

                local OptionData = {
                    Button = OptionButton,
                    Name = Value,
                    IsSelected = false
                }

                function OptionData:ToggleState(Value)
                    if Value == "Active" then
                        OptionData.Button:ChangeItemTheme({ TextColor3 = "Accent" })
                        OptionData.Button:Tween({ TextColor3 = Library.Theme.Accent })
                    else
                        OptionData.Button:ChangeItemTheme({ TextColor3 = "Text" })
                        OptionData.Button:Tween({ TextColor3 = Library.Theme.Text })
                    end
                end

                function OptionData:Set()
                    OptionData.IsSelected = not OptionData.IsSelected

                    if Dropdown.Multi then
                        local Index = table.find(Dropdown.Value, OptionData.Name)

                        if Index then
                            table.remove(Dropdown.Value, Index)
                        else
                            table.insert(Dropdown.Value, OptionData.Name)
                        end

                        OptionData:ToggleState(Index and "Inactive" or "Active")

                        Flags[Dropdown.Flag] = Dropdown.Value
                    else
                        if OptionData.IsSelected then
                            Dropdown.Value = OptionData.Name
                            Flags[Dropdown.Flag] = OptionData.Name

                            OptionData.IsSelected = true
                            OptionData:ToggleState("Active")

                            for Index, Value in Dropdown.Options do
                                if Value ~= OptionData then
                                    Value.IsSelected = false
                                    Value:ToggleState("Inactive")
                                end
                            end
                        else
                            Dropdown.Value = nil
                            Flags[Dropdown.Flag] = nil

                            OptionData.IsSelected = false
                            OptionData:ToggleState("Inactive")
                        end
                    end

                    Library:SafeCall(Dropdown.Callback, Dropdown.Value)
                end

                OptionData.Button:Connect("MouseButton1Down", function()
                    OptionData:Set()
                end)

                Dropdown.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function Dropdown:Remove(Option)
                if Dropdown.Options[Option] then
                    Dropdown.Options[Option].Button.Instance:Destroy()
                    Dropdown.Options[Option] = nil
                end
            end

            function Dropdown:Refresh(List)
                for Index, Value in Dropdown.Options do
                    Dropdown:Remove(Value.Name)
                end

                for Index, Value in List do
                    Dropdown:Add(Value)
                end
            end

            function Dropdown:SetVisibility(Bool)
                Items["Searchbox"].Instance.Visible = Bool
            end

            Library:Connect(Items["Input"].Instance:GetPropertyChangedSignal("Text"), function()
                for Index, Value in Dropdown.Options do
                    if string.lower(Value.Name):find(string.lower(Items["Input"].Instance.Text)) then
                        Value.Button.Instance.Visible = true
                    else
                        Value.Button.Instance.Visible = false
                    end
                end
            end)

            for Index, Value in Dropdown.OptionItems do
                Dropdown:Add(Value)
            end

            Dropdown:Set(Dropdown.Default)

            SetFlags[Dropdown.Flag] = function(Value)
                Dropdown:Set(Value)
            end

            return setmetatable(Dropdown, Library)
        end

        Library.OpenConfirmDialog = function(Self, Config)
            Config = Config or {}

            local Title = tostring(Config.Title or "Confirm")
            local Message = tostring(Config.Message or "Are you sure you want to continue?")
            local ConfirmText = tostring(Config.ConfirmText or "Confirm")
            local CancelText = tostring(Config.CancelText or "Cancel")
            local AccentColor = Config.AccentColor or Color3.fromRGB(255, 95, 95)
            local Callback = Config.Callback or function() end

            if Self.ActiveConfirmDialog and Self.ActiveConfirmDialog.Close then
                Self.ActiveConfirmDialog:Close(false, true)
            end

            local Items = {}
            local Connections = {}
            local IsClosed = false

            local function AddConnection(Connection)
                table.insert(Connections, Connection)
                return Connection
            end

            local function DisconnectConnections()
                for _, Connection in Connections do
                    if Connection and Connection.Connected then
                        Connection:Disconnect()
                    end
                end
            end

            local function CreateModalButton(Name, Position, Width, TextColor, BackgroundTheme)
                local ButtonItems = {}

                ButtonItems["Button"] = Library:Create("TextButton", {
                    Name = "\0",
                    Parent = Items["Panel"].Instance,
                    Position = Position,
                    Size = UDim2.new(Width, 0, 0, 18),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme[BackgroundTheme]
                }):AddToTheme({ BackgroundColor3 = BackgroundTheme })

                ButtonItems["OuterStroke"] = Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = ButtonItems["Button"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({ Color = "Border" })

                ButtonItems["InnerStroke"] = Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = ButtonItems["Button"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({ Color = "Outline" })

                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = ButtonItems["Button"].Instance,
                    Rotation = -90,
                    Color = ColorSequence.new {
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(172, 172, 172))
                    }
                })

                ButtonItems["Label"] = Library:Create("TextLabel", {
                    Name = "\0",
                    Parent = ButtonItems["Button"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0.5, -1),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Size = UDim2.new(0, 0, 0, 15),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BorderSizePixel = 0,
                    Text = Name,
                    TextColor3 = TextColor,
                    FontFace = Library.Font,
                    TextSize = Library.FontSize
                })

                ButtonItems["Button"]:OnHover(function()
                    ButtonItems["Button"]:Tween({ BackgroundColor3 = Library.Theme["Hovered Element"] })
                end, function()
                    ButtonItems["Button"]:Tween({ BackgroundColor3 = Library.Theme[BackgroundTheme] })
                end)

                return ButtonItems
            end

            do
                Items["Overlay"] = Library:Create("TextButton", {
                    Name = "\0",
                    Parent = Self.Holder.Instance,
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    ZIndex = 9000
                })

                Items["PanelOutline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Overlay"].Instance,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 10),
                    Size = UDim2.new(0, 264, 0, 124),
                    BackgroundColor3 = Library.Theme["Outline"],
                    BorderSizePixel = 0,
                    ZIndex = 9001
                }):AddToTheme({ BackgroundColor3 = "Outline" })

                Items["PanelScale"] = Library:Create("UIScale", {
                    Name = "\0",
                    Parent = Items["PanelOutline"].Instance,
                    Scale = 0.94
                })

                Items["Panel"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["PanelOutline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BackgroundColor3 = Library.Theme["Section"],
                    BorderSizePixel = 0,
                    ZIndex = 9002
                }):AddToTheme({ BackgroundColor3 = "Section" })

                Items["AccentLine"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Panel"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = AccentColor,
                    ZIndex = 9003
                })

                Items["Title"] = Library:Create("TextLabel", {
                    Name = "\0",
                    Parent = Items["Panel"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 12, 0, 10),
                    Size = UDim2.new(1, -24, 0, 12),
                    BorderSizePixel = 0,
                    Text = Title,
                    TextColor3 = Library.Theme["Text"],
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 9003
                }):AddToTheme({ TextColor3 = "Text" })

                Items["Message"] = Library:Create("TextLabel", {
                    Name = "\0",
                    Parent = Items["Panel"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 12, 0, 29),
                    Size = UDim2.new(1, -24, 0, 50),
                    BorderSizePixel = 0,
                    Text = Message,
                    TextColor3 = Library.Theme["Text"],
                    TextTransparency = 0.25,
                    TextWrapped = true,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    ZIndex = 9003
                }):AddToTheme({
                    TextColor3 = function()
                        return Library.Theme["Text"]:Lerp(Color3.new(0, 0, 0), 0.25)
                    end
                })

                Items["Hint"] = Library:Create("TextLabel", {
                    Name = "\0",
                    Parent = Items["Panel"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 12, 1, -49),
                    Size = UDim2.new(1, -24, 0, 10),
                    BorderSizePixel = 0,
                    Text = "Enter to confirm / Esc to cancel",
                    TextColor3 = Library.Theme["Text"],
                    TextTransparency = 0.45,
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 9003
                }):AddToTheme({
                    TextColor3 = function()
                        return Library.Theme["Text"]:Lerp(Color3.new(0, 0, 0), 0.45)
                    end
                })

                Items["CancelButton"] = CreateModalButton(CancelText, UDim2.new(0, 12, 1, -30), 0.45,
                    Library.Theme["Text"], "Element")
                Items["ConfirmButton"] = CreateModalButton(ConfirmText, UDim2.new(0.55, 0, 1, -30), 0.45,
                    AccentColor, "Element")
            end

            local FadeItems = {
                Items["Overlay"],
                Items["PanelOutline"],
                Items["Panel"],
                Items["AccentLine"],
                Items["Title"],
                Items["Message"],
                Items["Hint"],
                Items["CancelButton"]["OuterStroke"],
                Items["CancelButton"]["InnerStroke"],
                Items["CancelButton"]["Label"],
                Items["CancelButton"]["Button"],
                Items["ConfirmButton"]["OuterStroke"],
                Items["ConfirmButton"]["InnerStroke"],
                Items["ConfirmButton"]["Label"],
                Items["ConfirmButton"]["Button"]
            }

            for _, Item in FadeItems do
                if Item.Instance:IsA("Frame") then
                    Item.Instance.BackgroundTransparency = 1
                elseif Item.Instance:IsA("TextLabel") then
                    Item.Instance.TextTransparency = 1
                elseif Item.Instance:IsA("UIStroke") then
                    Item.Instance.Transparency = 1
                elseif Item.Instance:IsA("TextButton") then
                    Item.Instance.BackgroundTransparency = 1
                end
            end

            local OpenInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
            local CloseInfo = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)

            local Dialog = {}

            function Dialog:Close(Confirmed, SkipCallback)
                if IsClosed then
                    return
                end

                IsClosed = true
                Self.ActiveConfirmDialog = nil

                Items["Overlay"]:Tween({ BackgroundTransparency = 1 }, CloseInfo)
                Items["PanelOutline"]:Tween({ BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 6) },
                    CloseInfo)
                Items["Panel"]:Tween({ BackgroundTransparency = 1 }, CloseInfo)
                Items["AccentLine"]:Tween({ BackgroundTransparency = 1 }, CloseInfo)
                Items["Title"]:Tween({ TextTransparency = 1 }, CloseInfo)
                Items["Message"]:Tween({ TextTransparency = 1 }, CloseInfo)
                Items["Hint"]:Tween({ TextTransparency = 1 }, CloseInfo)
                Items["CancelButton"]["Button"]:Tween({ BackgroundTransparency = 1 }, CloseInfo)
                Items["CancelButton"]["OuterStroke"]:Tween({ Transparency = 1 }, CloseInfo)
                Items["CancelButton"]["InnerStroke"]:Tween({ Transparency = 1 }, CloseInfo)
                Items["CancelButton"]["Label"]:Tween({ TextTransparency = 1 }, CloseInfo)
                Items["ConfirmButton"]["Button"]:Tween({ BackgroundTransparency = 1 }, CloseInfo)
                Items["ConfirmButton"]["OuterStroke"]:Tween({ Transparency = 1 }, CloseInfo)
                Items["ConfirmButton"]["InnerStroke"]:Tween({ Transparency = 1 }, CloseInfo)
                Items["ConfirmButton"]["Label"]:Tween({ TextTransparency = 1 }, CloseInfo)
                Items["PanelScale"]:Tween({ Scale = 0.97 }, CloseInfo)

                task.delay(CloseInfo.Time + 0.03, function()
                    DisconnectConnections()

                    if Items["Overlay"] and Items["Overlay"].Instance.Parent then
                        Items["Overlay"].Instance:Destroy()
                    end
                end)

                if not SkipCallback then
                    task.defer(function()
                        Library:SafeCall(Callback, Confirmed)
                    end)
                end
            end

            Self.ActiveConfirmDialog = Dialog

            Items["Overlay"]:Tween({ BackgroundTransparency = 0.35 }, OpenInfo)
            Items["PanelOutline"]:Tween({ BackgroundTransparency = 0, Position = UDim2.new(0.5, 0, 0.5, 0) }, OpenInfo)
            Items["Panel"]:Tween({ BackgroundTransparency = 0 }, OpenInfo)
            Items["AccentLine"]:Tween({ BackgroundTransparency = 0 }, OpenInfo)
            Items["Title"]:Tween({ TextTransparency = 0 }, OpenInfo)
            Items["Message"]:Tween({ TextTransparency = 0.25 }, OpenInfo)
            Items["Hint"]:Tween({ TextTransparency = 0.45 }, OpenInfo)
            Items["CancelButton"]["Button"]:Tween({ BackgroundTransparency = 0 }, OpenInfo)
            Items["CancelButton"]["OuterStroke"]:Tween({ Transparency = 0 }, OpenInfo)
            Items["CancelButton"]["InnerStroke"]:Tween({ Transparency = 0 }, OpenInfo)
            Items["CancelButton"]["Label"]:Tween({ TextTransparency = 0 }, OpenInfo)
            Items["ConfirmButton"]["Button"]:Tween({ BackgroundTransparency = 0 }, OpenInfo)
            Items["ConfirmButton"]["OuterStroke"]:Tween({ Transparency = 0 }, OpenInfo)
            Items["ConfirmButton"]["InnerStroke"]:Tween({ Transparency = 0 }, OpenInfo)
            Items["ConfirmButton"]["Label"]:Tween({ TextTransparency = 0 }, OpenInfo)
            Items["PanelScale"]:Tween({ Scale = 1 }, OpenInfo)

            AddConnection(Items["Overlay"].Instance.MouseButton1Click:Connect(function()
                Dialog:Close(false)
            end))

            AddConnection(Items["CancelButton"]["Button"].Instance.MouseButton1Click:Connect(function()
                Dialog:Close(false)
            end))

            AddConnection(Items["ConfirmButton"]["Button"].Instance.MouseButton1Click:Connect(function()
                Dialog:Close(true)
            end))

            AddConnection(UserInputService.InputBegan:Connect(function(Input, Processed)
                if Processed or IsClosed then
                    return
                end

                if Input.KeyCode == Enum.KeyCode.Escape then
                    Dialog:Close(false)
                elseif Input.KeyCode == Enum.KeyCode.Return or Input.KeyCode == Enum.KeyCode.KeypadEnter then
                    Dialog:Close(true)
                end
            end))

            return Dialog
        end

        Library.CreateSettingsPage = function(Self)
            local Page = Self:Page({ Name = "Settings", Icon = "rbxassetid://0" })

            local ConfigsSubPage = Page:SubPage({ Name = "Configs" })
            local MenuSubPage = Page:SubPage({ Name = "Menu" })

            do
                local ConfigsSection = ConfigsSubPage:Section({ Name = "Configs", Side = 1 })
                do
                    local ConfigName
                    local ConfigSelected
                    local ConfigsFolder = Library.Directory .. Library.Folders.Configs .. "/"

                    local ConfigsDropdown = ConfigsSection:Dropdown({
                        Name = "Saved",
                        Flag = "ConfigsDropdown",
                        Items = {},
                        Multi = false,
                        Callback = function(Value)
                            ConfigSelected = Value
                        end
                    })

                    ConfigsSection:Textbox({
                        Name = "Config name",
                        Flag = "ConfigName",
                        Placeholder = "config name...",
                        Callback = function(Value)
                            ConfigName = Value
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Load",
                        Callback = function()
                            if not ConfigSelected then
                                Library:Notification("No config selected", 3, Library.Theme["Risky"])
                                return
                            end
                            if type(isfile) ~= "function" or type(readfile) ~= "function" then
                                Library:Notification("Read unavailable", 3, Library.Theme["Risky"])
                                return
                            end
                            if isfile(ConfigsFolder .. ConfigSelected .. ".json") then
                                local ReadOk, ConfigContent = pcall(readfile, ConfigsFolder .. ConfigSelected .. ".json")
                                if not ReadOk or type(ConfigContent) ~= "string" then
                                    Library:Notification("Read failed: " .. tostring(ConfigContent or "unknown"), 3,
                                        Library.Theme["Risky"])
                                    return
                                end
                                local Success, Error = Library:LoadConfig(ConfigContent)

                                if Success then
                                    Library:Notification("Loaded " .. ConfigSelected, 3, Library.Theme["Accent"])
                                else
                                    Library:Notification("Load failed: " .. tostring(Error or "unknown"), 3,
                                        Library.Theme["Risky"])
                                end
                            else
                                Library:Notification("Config not found", 3, Library.Theme["Risky"])
                            end
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Save",
                        Callback = function()
                            if not ConfigSelected then
                                Library:Notification("No config selected", 3, Library.Theme["Risky"])
                                return
                            end
                            if type(isfile) ~= "function" or type(writefile) ~= "function" then
                                Library:Notification("Write unavailable", 3, Library.Theme["Risky"])
                                return
                            end
                            if isfile(ConfigsFolder .. ConfigSelected .. ".json") then
                                local Encoded = Library:GetConfig()
                                if not Encoded then
                                    Library:Notification("Config encode failed", 3, Library.Theme["Risky"])
                                    return
                                end
                                local Success, Error = pcall(writefile, ConfigsFolder .. ConfigSelected .. ".json", Encoded)

                                if Success then
                                    Library:Notification("Saved " .. ConfigSelected, 3, Library.Theme["Accent"])
                                else
                                    Library:Notification("Save failed: " .. tostring(Error or "unknown"), 3,
                                        Library.Theme["Risky"])
                                end
                            else
                                Library:Notification("Config not found", 3, Library.Theme["Risky"])
                            end
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Create",
                        Callback = function()
                            local CleanName = tostring(ConfigName or ""):gsub('[\\/:*?"<>|%.]+', ""):gsub("^%s*(.-)%s*$", "%1")
                            if CleanName == "" then
                                Library:Notification("Invalid config name", 3, Library.Theme["Risky"])
                                return
                            end
                            if type(writefile) ~= "function" then
                                Library:Notification("Write unavailable", 3, Library.Theme["Risky"])
                                return
                            end
                            local Encoded = Library:GetConfig()
                            if not Encoded then
                                Library:Notification("Config encode failed", 3, Library.Theme["Risky"])
                                return
                            end
                            local Success, Error = pcall(writefile, ConfigsFolder .. CleanName .. ".json", Encoded)
                            if Success then
                                Library:GetConfigsList(ConfigsDropdown)
                                Library:Notification("Created " .. CleanName, 3, Library.Theme["Accent"])
                            else
                                Library:Notification("Create failed: " .. tostring(Error or "unknown"), 3, Library.Theme["Risky"])
                            end
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Delete",
                        Callback = function()
                            if not ConfigSelected or type(isfile) ~= "function" or type(delfile) ~= "function" then
                                return
                            end
                            if isfile(ConfigsFolder .. ConfigSelected .. ".json") then
                                local SelectedConfig = ConfigSelected

                                Library:OpenConfirmDialog({
                                    Title = "Delete config",
                                    Message = string.format('Delete "%s"?', SelectedConfig),
                                    ConfirmText = "Delete",
                                    CancelText = "Cancel",
                                    AccentColor = Library.Theme["Risky"],
                                    Callback = function(Confirmed)
                                        if not Confirmed then
                                            return
                                        end

                                        if not isfile(ConfigsFolder .. SelectedConfig .. ".json") then
                                            Library:Notification("Config not found", 3, Library.Theme["Risky"])
                                            return
                                        end

                                        local Ok, Err = pcall(delfile, ConfigsFolder .. SelectedConfig .. ".json")
                                        if not Ok then
                                            Library:Notification("Delete failed: " .. tostring(Err or "unknown"), 3,
                                                Library.Theme["Risky"])
                                            return
                                        end
                                        ConfigSelected = nil
                                        ConfigsDropdown.Value = nil
                                        Flags[ConfigsDropdown.Flag] = nil
                                        if ConfigsDropdown.Items and ConfigsDropdown.Items["Value"] then
                                            ConfigsDropdown.Items["Value"].Instance.Text = "..."
                                        end
                                        Library:GetConfigsList(ConfigsDropdown)
                                        Library:Notification("Deleted " .. SelectedConfig, 3, Library.Theme["Accent"])
                                    end
                                })
                            end
                        end
                    })

                    Library:GetConfigsList(ConfigsDropdown)
                end
            end

            do
                local ThemingSection = MenuSubPage:Section({ Name = "Theme", Side = 1 })
                do
                    for Index, Value in Library.Theme do
                        ThemingSection:Label({ Name = Index }):Colorpicker({
                            Flag = Index .. "Theme",
                            Default = Value,
                            Callback = function(Value)
                                Library.Theme[Index] = Value
                                Library:ChangeTheme(Index, Value)
                            end
                        })
                    end
                end

                local SettingsSection = MenuSubPage:Section({ Name = "Menu", Side = 2 })
                do
                    SettingsSection:Label({ Name = "Menu Key" }):Keybind({
                        Flag = "UIBind",
                        Mode = "Toggle",
                        Default = Enum.KeyCode.RightShift,
                        Callback = function(Value)
                            Library.MenuKeybind = Flags["UIBind"].Key
                        end
                    })

                    SettingsSection:Toggle({
                        Name = "Menu Blur",
                        Flag = "UIBackgroundBlur",
                        Default = Library.BackgroundBlurEnabled,
                        Callback = function(Value)
                            Library:SetBackgroundBlurEnabled(Value)
                        end
                    })

                    SettingsSection:Toggle({
                        Name = "Menu Snow",
                        Flag = "UIBackgroundSnow",
                        Default = Library.BackgroundSnowEnabled,
                        Callback = function(Value)
                            Library:SetBackgroundSnowEnabled(Value)
                        end
                    })

                    SettingsSection:Slider({
                        Name = "Anim Speed",
                        Flag = "AnimationSpeed",
                        Default = Library.Animation.Time,
                        Min = 0,
                        Max = 0.6,
                        Decimals = .01,
                        Callback = function(Value)
                            Library.Animation.Time = Value
                        end
                    })

                    SettingsSection:Button({
                        Name = "Unload",
                        Callback = function()
                            Library:Exit()
                        end
                    })
                end

                local WidgetsSection = MenuSubPage:Section({ Name = "Overlays", Side = 2 })
                do
                    for _, WidgetData in Library.SettingsWidgets do
                        local WidgetToggle = WidgetsSection:Toggle({
                            Name = WidgetData.Name,
                            Flag = WidgetData.Flag,
                            Default = WidgetData.Default,
                            Callback = WidgetData.Callback
                        })

                        if type(WidgetData.Settings) == "function" then
                            local WidgetSettings = WidgetToggle:Settings()
                            WidgetData.Settings(WidgetSettings, WidgetToggle)
                        end
                    end
                end
            end
        end
    end
end
-- main

_G.Library = Library
getgenv().Library = Library

local Flags = Library.Flags

local Watermark = Library:Watermark({
    Name = "@m6rko1"
})

Watermark:SetDynamicTextProvider(function(Fps)
    return string.format("@m6rko1 | %d fps | %s", Fps, os.date("%H:%M:%S"))
end)

local KeybindList = Library:KeybindList({
    Name = "Keybinds"
})

local ESPPreview = Library:ESPPreview({
    Name = "Preview"
})

local Radar = Library:RadarWidget({
    Name = "Radar"
})

local Playerlist = Library:Playerlist({
    Name = "Players"
})

local Window = Library:Window({
    Title = "@m6rko1",
    ButtonName = "Menu"
})

Library:RegisterSettingsWidget({
    Name = "Watermark",
    Flag = "UIWidgetWatermark",
    Default = true,
    Callback = function(Value)
        Watermark:SetVisibility(Value)
    end
})

Library:RegisterSettingsWidget({
    Name = "Keybinds",
    Flag = "UIWidgetKeybindList",
    Default = true,
    Callback = function(Value)
        KeybindList:SetVisibility(Value)
    end
})

Library:RegisterSettingsWidget({
    Name = "Preview",
    Flag = "UIWidgetESPPreview",
    Default = true,
    Callback = function(Value)
        ESPPreview:SetVisibility(Value)
        if not Library.LoadingConfig and Library.SetFlags["ESPPreviewVisible"] and Flags["ESPPreviewVisible"] ~= Value then
            Library.SetFlags["ESPPreviewVisible"](Value)
        end
    end
})

Library:RegisterSettingsWidget({
    Name = "Radar",
    Flag = "UIWidgetRadar",
    Default = false,
    Callback = function(Value)
        Radar:SetVisibility(Value)
    end
})

Library:RegisterSettingsWidget({
    Name = "Players",
    Flag = "UIWidgetPlayerList",
    Default = false,
    Callback = function(Value)
        Playerlist:SetVisibility(Value)
    end
})

--#region UI Pages
local CombatPage = Window:Page({ Name = "Combat" })
local AimbotSubPage = CombatPage:SubPage({ Name = "Aimbot" })
local AimSection = AimbotSubPage:Section({ Name = "General", Side = 1 })
local HumanizerSection = AimbotSubPage:Section({ Name = "Smoothing & FOV", Side = 2 })

AimSection:Toggle({
    Name = "Aimbot",
    Flag = "AimEnabled",
    Default = false,
}):Keybind({
    Flag = "AimKeybind",
    Mode = "Hold",
    Default = Enum.UserInputType.MouseButton2,
})

AimSection:Dropdown({
    Name = "Method",
    Flag = "AimMethod",
    Items = { "Auto", "Mouse", "Camera" },
    Default = "Auto",
})

AimSection:Dropdown({
    Name = "Hitbox",
    Flag = "AimBone",
    Items = { "Nearest", "Head", "UpperTorso", "HumanoidRootPart" },
    Default = "Nearest",
})

AimSection:Dropdown({
    Name = "Priority",
    Flag = "AimPriority",
    Items = { "Crosshair", "Distance", "Health" },
    Default = "Crosshair",
})

AimSection:Toggle({
    Name = "Team Check",
    Flag = "AimTeamCheck",
    Default = false,
})

AimSection:Toggle({
    Name = "Visible Check",
    Flag = "AimVisibleCheck",
    Default = true,
})

AimSection:Toggle({
    Name = "Sticky Aim",
    Flag = "AimSticky",
    Default = true,
})

AimSection:Slider({
    Name = "Max Distance",
    Flag = "AimMaxDistance",
    Default = 1000,
    Min = 50,
    Max = 3000,
    Decimals = 1,
    Suffix = "m",
})

HumanizerSection:Toggle({
    Name = "Humanize",
    Flag = "AimHumanizer",
    Default = true,
})

HumanizerSection:Dropdown({
    Name = "Curve",
    Flag = "AimCurve",
    Items = { "Exponential", "Cubic", "Linear" },
    Default = "Exponential",
})

HumanizerSection:Slider({
    Name = "Smoothness",
    Flag = "AimSmoothness",
    Default = 14,
    Min = 1,
    Max = 30,
    Decimals = 0.1,
    Suffix = "",
})

HumanizerSection:Slider({
    Name = "Jitter",
    Flag = "AimJitter",
    Default = 0.12,
    Min = 0,
    Max = 3,
    Decimals = 0.01,
    Suffix = "px",
})

HumanizerSection:Slider({
    Name = "Delay",
    Flag = "AimReactionDelay",
    Default = 35,
    Min = 0,
    Max = 250,
    Decimals = 1,
    Suffix = "ms",
})

HumanizerSection:Slider({
    Name = "Deadzone",
    Flag = "AimDeadzone",
    Default = 4.0,
    Min = 0,
    Max = 12,
    Decimals = 0.1,
    Suffix = "px",
})

HumanizerSection:Toggle({
    Name = "Prediction",
    Flag = "AimPrediction",
    Default = true,
})

HumanizerSection:Slider({
    Name = "Lead Time",
    Flag = "AimPredictionScale",
    Default = 0.04,
    Min = 0,
    Max = 0.25,
    Decimals = 0.01,
    Suffix = "s",
})

HumanizerSection:Dropdown({
    Name = "FOV Unit",
    Flag = "AimFOVMode",
    Items = { "Pixels", "Degrees" },
    Default = "Pixels",
})

HumanizerSection:Dropdown({
    Name = "FOV Style",
    Flag = "AimFOVStyle",
    Items = { "Solid", "Gradient" },
    Default = "Solid",
})

HumanizerSection:Slider({
    Name = "FOV",
    Flag = "AimFOV",
    Default = 150,
    Min = 1,
    Max = 600,
    Decimals = 1,
    Suffix = "",
})

local FovToggle = HumanizerSection:Toggle({
    Name = "Draw FOV",
    Flag = "AimShowFOV",
    Default = true,
})
FovToggle:Colorpicker({
    Flag = "AimFOVColor",
    Default = Color3.fromRGB(255, 255, 255),
})

HumanizerSection:Label({ Name = "FOV Color 2" }):Colorpicker({
    Flag = "AimFOVColor2",
    Default = Color3.fromRGB(130, 160, 225),
})

HumanizerSection:Slider({
    Name = "Fill Alpha",
    Flag = "AimFOVFillTrans",
    Default = 1,
    Min = 0,
    Max = 1,
    Decimals = 0.01,
    Suffix = "",
})

HumanizerSection:Slider({
    Name = "Outline Alpha",
    Flag = "AimFOVOutlineTrans",
    Default = 0.35,
    Min = 0,
    Max = 1,
    Decimals = 0.01,
    Suffix = "",
})

HumanizerSection:Slider({
    Name = "Thickness",
    Flag = "AimFOVThickness",
    Default = 1,
    Min = 1,
    Max = 5,
    Decimals = 1,
    Suffix = "px",
})

HumanizerSection:Slider({
    Name = "Spin Speed",
    Flag = "AimFOVSpin",
    Default = 0,
    Min = 0,
    Max = 180,
    Decimals = 1,
    Suffix = "d/s",
})

local SilentSubPage = CombatPage:SubPage({ Name = "Silent Aim" })
local SilentAimSection = SilentSubPage:Section({ Name = "General", Side = 1 })
local SilentVisSection = SilentSubPage:Section({ Name = "FOV & Prediction", Side = 2 })

SilentAimSection:Toggle({
    Name = "Silent Aim",
    Flag = "SilentEnabled",
    Default = false,
}):Keybind({
    Flag = "SilentKeybind",
    Mode = "Toggle",
    Default = Enum.KeyCode.F5,
    Callback = function(Value)
        if Flags["SilentEnabled"] ~= Value and Library.SetFlags["SilentEnabled"] then
            Library.SetFlags["SilentEnabled"](Value)
        end
    end,
})

SilentAimSection:Dropdown({
    Name = "Method",
    Flag = "SilentMethod",
    Items = {
        "All",
        "FastCast",
        "Raycast",
        "FindPartOnRay",
        "Shapecast",
        "Mouse.Hit",
        "Camera.Ray",
        "Bullet Teleport",
    },
    Default = "All",
})

local scanFastCastRef = nil
SilentAimSection:Button({
    Name = "Rescan Weapons",
    Callback = function()
        if scanFastCastRef then
            local count = scanFastCastRef()
            Library:Notification("Hooked " .. tostring(count) .. " casters", 2.5, Library.Theme["Accent"])
        end
    end,
})

SilentAimSection:Slider({
    Name = "Hit Chance",
    Flag = "SilentHitChance",
    Default = 100,
    Min = 1,
    Max = 100,
    Decimals = 1,
    Suffix = "%",
})

SilentAimSection:Dropdown({
    Name = "Hitbox",
    Flag = "SilentBone",
    Items = { "Nearest", "Head", "UpperTorso", "HumanoidRootPart", "Random" },
    Default = "Head",
})

SilentAimSection:Dropdown({
    Name = "Priority",
    Flag = "SilentPriority",
    Items = { "Crosshair", "Distance", "Health" },
    Default = "Crosshair",
})

SilentAimSection:Toggle({
    Name = "Team Check",
    Flag = "SilentTeamCheck",
    Default = false,
})

SilentAimSection:Toggle({
    Name = "Visible Check",
    Flag = "SilentVisibleCheck",
    Default = true,
})

SilentAimSection:Slider({
    Name = "Max Distance",
    Flag = "SilentMaxDistance",
    Default = 1000,
    Min = 50,
    Max = 3000,
    Decimals = 1,
    Suffix = "m",
})

SilentVisSection:Toggle({
    Name = "Prediction",
    Flag = "SilentPrediction",
    Default = true,
})

SilentVisSection:Slider({
    Name = "Lead Time",
    Flag = "SilentPredictionScale",
    Default = 0.04,
    Min = 0,
    Max = 0.25,
    Decimals = 0.01,
    Suffix = "s",
})

SilentVisSection:Dropdown({
    Name = "FOV Unit",
    Flag = "SilentFOVMode",
    Items = { "Pixels", "Degrees" },
    Default = "Pixels",
})

SilentVisSection:Dropdown({
    Name = "FOV Style",
    Flag = "SilentFOVStyle",
    Items = { "Solid", "Gradient" },
    Default = "Solid",
})

SilentVisSection:Slider({
    Name = "FOV",
    Flag = "SilentFOV",
    Default = 150,
    Min = 1,
    Max = 600,
    Decimals = 1,
    Suffix = "",
})

local SilentFovToggle = SilentVisSection:Toggle({
    Name = "Draw FOV",
    Flag = "SilentShowFOV",
    Default = false,
})
SilentFovToggle:Colorpicker({
    Flag = "SilentFOVColor",
    Default = Color3.fromRGB(220, 220, 220),
})

SilentVisSection:Label({ Name = "FOV Color 2" }):Colorpicker({
    Flag = "SilentFOVColor2",
    Default = Color3.fromRGB(130, 160, 225),
})

SilentVisSection:Slider({
    Name = "Fill Alpha",
    Flag = "SilentFOVFillTrans",
    Default = 1,
    Min = 0,
    Max = 1,
    Decimals = 0.01,
    Suffix = "",
})

SilentVisSection:Slider({
    Name = "Outline Alpha",
    Flag = "SilentFOVOutlineTrans",
    Default = 0.25,
    Min = 0,
    Max = 1,
    Decimals = 0.01,
    Suffix = "",
})

SilentVisSection:Slider({
    Name = "Thickness",
    Flag = "SilentFOVThickness",
    Default = 1,
    Min = 1,
    Max = 5,
    Decimals = 1,
    Suffix = "px",
})

SilentVisSection:Slider({
    Name = "Spin Speed",
    Flag = "SilentFOVSpin",
    Default = 0,
    Min = 0,
    Max = 180,
    Decimals = 1,
    Suffix = "d/s",
})

local SilentSnapToggle = SilentVisSection:Toggle({
    Name = "Snapline",
    Flag = "SilentSnapline",
    Default = false,
})
SilentSnapToggle:Colorpicker({
    Flag = "SilentSnaplineColor",
    Default = Color3.fromRGB(255, 255, 255),
})

local MovementSubPage = CombatPage:SubPage({ Name = "Movement" })
local AirSection = MovementSubPage:Section({ Name = "Fly & Noclip", Side = 1 })
local SpeedSection = MovementSubPage:Section({ Name = "Speed", Side = 2 })

AirSection:Toggle({
    Name = "Noclip",
    Flag = "NoclipEnabled",
    Default = false,
}):Keybind({
    Flag = "NoclipKeybind",
    Mode = "Toggle",
    Default = Enum.KeyCode.N,
    Callback = function(Value)
        if Library.SetFlags["NoclipEnabled"] then
            Library.SetFlags["NoclipEnabled"](Value)
        end
    end,
})

AirSection:Dropdown({
    Name = "Noclip Method",
    Flag = "NoclipMethod",
    Items = { "Stepped", "Stepped + NoTouch", "Phase CFrame" },
    Default = "Stepped",
})

AirSection:Toggle({
    Name = "Fly",
    Flag = "FlyEnabled",
    Default = false,
}):Keybind({
    Flag = "FlyKeybind",
    Mode = "Toggle",
    Default = Enum.KeyCode.F,
    Callback = function(Value)
        if Library.SetFlags["FlyEnabled"] then
            Library.SetFlags["FlyEnabled"](Value)
        end
    end,
})

AirSection:Dropdown({
    Name = "Fly Method",
    Flag = "FlyMethod",
    Items = { "LinearVelocity", "BodyVelocity", "CFrame", "Velocity", "PlatformStand" },
    Default = "LinearVelocity",
})

AirSection:Slider({
    Name = "Fly Speed",
    Flag = "FlySpeed",
    Default = 55,
    Min = 10,
    Max = 300,
    Decimals = 1,
    Suffix = "st/s",
})

AirSection:Slider({
    Name = "Vertical Speed",
    Flag = "FlyVertSpeed",
    Default = 45,
    Min = 10,
    Max = 200,
    Decimals = 1,
    Suffix = "st/s",
})

SpeedSection:Toggle({
    Name = "Speed Hack",
    Flag = "SpeedEnabled",
    Default = false,
}):Keybind({
    Flag = "SpeedKeybind",
    Mode = "Toggle",
    Default = Enum.KeyCode.G,
    Callback = function(Value)
        if Library.SetFlags["SpeedEnabled"] then
            Library.SetFlags["SpeedEnabled"](Value)
        end
    end,
})

SpeedSection:Dropdown({
    Name = "Method",
    Flag = "SpeedMethod",
    Items = { "Humanoid", "CFrame", "Velocity", "TP Step" },
    Default = "Humanoid",
})

SpeedSection:Slider({
    Name = "Speed",
    Flag = "SpeedValue",
    Default = 32,
    Min = 16,
    Max = 200,
    Decimals = 1,
    Suffix = "st/s",
})

if game.PlaceId == 4991214437 or game.GameId == 4991214437 then
local TOWN_LOADOUTS = {
    ["All-Rounder"] = {
        Desc = "AK, Remington 870, MAC-10, med, defib, NV, ballistics vest/helmet.",
        Cmd = "!setspawn ak+com+ergo+green+coyote rem+coyo+heavysup+ergo mac+m145+erg+gre+co+ex med defib nv ballisticsv ballisticsh",
    },
    ["SWAT"] = {
        Desc = "AK, Remington 870, med, defib, SWAT armor.",
        Cmd = "!setspawn ak+com+ergo+green+coyote rem+coyo+heavysup+ergo med defib | !setspawnarmor SWAT",
    },
    ["Meta"] = {
        Desc = "AR, HK416, Remington, wrench, med, NV, defib, ballistics vest/helmet.",
        Cmd = "!setspawn ar+com+ergo+gre+coyote hk+acog+ergo+com+green rem+oil+green+bip+hun wrench med nv defib ballisticsv ballisticsh",
    },
    ["M4 Suppressed"] = {
        Desc = "M4 (angled, supp, EO), med, defib, NV, FBI armor.",
        Cmd = "!setspawn m4+ang+supp+eo med defib nv | !setspawnarmor FBI",
    },
    ["HK416"] = {
        Desc = "HK416 (ACOG, ergo, comp, green laser), med, defib, SAS armor.",
        Cmd = "!setspawn hk+acog+ergo+com+green med defib | !setspawnarmor SAS",
    },
    ["SCAR"] = {
        Desc = "SCAR (Coyote, heavy barrel, red laser), med, defib, COM armor.",
        Cmd = "!setspawn scar+coy+hea+red med defib | !setspawnarmor COM",
    },
    ["MAC-10"] = {
        Desc = "MAC-10 (ext mag, M145, ergo, green laser), med, defib, Riot armor.",
        Cmd = "!setspawn mac+m145+erg+gre+co+ex med defib | !setspawnarmor Riot",
    },
    ["TMP"] = {
        Desc = "TMP (ext mag, SRS, blue laser), med, defib, ballistics vest/helmet.",
        Cmd = "!setspawn tmp+ex+srs+bl+co med defib ballisticsv ballisticsh",
    },
    ["Remington 870"] = {
        Desc = "Remington 870 (Coyote, heavy supp, ergo), med, defib, SWAT armor.",
        Cmd = "!setspawn rem+coyo+heavysup+ergo med defib | !setspawnarmor SWAT",
    },
    ["CheyTac"] = {
        Desc = "CheyTac M200 (hunting, bipod, heavy barrel), med, defib, ghillie.",
        Cmd = "!setspawn cheytac+green+heavy+hunting+bipod med defib | !setspawnarmor ghillie",
    },
    ["P90"] = {
        Desc = "P90, Desert Eagle, med, defib, NV, ballistics vest/helmet.",
        Cmd = "!setspawn p90+coyo+com+ergo+green deserteagle med defib nv ballisticsv ballisticsh",
    },
    ["ASVAL"] = {
        Desc = "ASVAL, Glock-18, med, defib, ghillie.",
        Cmd = "!setspawn asval+coy+ergo+green glock-18 med defib | !setspawnarmor ghillie",
    },
}

local LEGACY_TOWN_LOADOUTS = {
    ["All-Rounder (Starter)"] = "All-Rounder",
    ["SWAT Breacher (Starter)"] = "SWAT",
    ["High-Kill Meta (Starter)"] = "Meta",
    ["M4 Suppressed Beam (Starter)"] = "M4 Suppressed",
    ["HK416 Mid-Range (Starter)"] = "HK416",
    ["SCAR Low-Recoil (Starter)"] = "SCAR",
    ["MAC-10 CQC Shredder (Starter)"] = "MAC-10",
    ["TMP Rush (Starter)"] = "TMP",
    ["Remington 870 Entry (Starter)"] = "Remington 870",
    ["CheyTac Sniper + Ghillie (Starter)"] = "CheyTac",
    ["P90 Spray & Pray (Starter)"] = "P90",
    ["ASVAL Silent Assassin (Starter)"] = "ASVAL",
}

local TOWN_LOADOUT_NAMES = {
    "All-Rounder",
    "SWAT",
    "Meta",
    "M4 Suppressed",
    "HK416",
    "SCAR",
    "MAC-10",
    "TMP",
    "Remington 870",
    "CheyTac",
    "P90",
    "ASVAL",
}

local TownSubPage = CombatPage:SubPage({ Name = "Loadouts" })
local TownSelectSection = TownSubPage:Section({ Name = "Presets", Side = 1 })
local TownInfoSection = TownSubPage:Section({ Name = "Command", Side = 2 })

local selectedTownLoadout = TOWN_LOADOUT_NAMES[1]

local TownDescLabel = TownInfoSection:Label({
    Name = TOWN_LOADOUTS[selectedTownLoadout].Desc,
})
TownDescLabel.Items["Label"].Instance.AutomaticSize = Enum.AutomaticSize.Y
TownDescLabel.Items["Label"].Instance.Size = UDim2.new(1, 0, 0, 0)
TownDescLabel.Items["Text"].Instance.AnchorPoint = Vector2.new(0, 0)
TownDescLabel.Items["Text"].Instance.Position = UDim2.new(0, 0, 0, 0)
TownDescLabel.Items["Text"].Instance.AutomaticSize = Enum.AutomaticSize.Y
TownDescLabel.Items["Text"].Instance.Size = UDim2.new(1, 0, 0, 0)
TownDescLabel.Items["Text"].Instance.TextWrapped = true
TownDescLabel.Items["Text"].Instance.TextXAlignment = Enum.TextXAlignment.Left
TownDescLabel.Items["Text"].Instance.TextYAlignment = Enum.TextYAlignment.Top

local TownCmdLabel = TownInfoSection:Label({
    Name = TOWN_LOADOUTS[selectedTownLoadout].Cmd,
})
TownCmdLabel.Items["Label"].Instance.AutomaticSize = Enum.AutomaticSize.Y
TownCmdLabel.Items["Label"].Instance.Size = UDim2.new(1, 0, 0, 0)
TownCmdLabel.Items["Text"].Instance.AnchorPoint = Vector2.new(0, 0)
TownCmdLabel.Items["Text"].Instance.Position = UDim2.new(0, 0, 0, 0)
TownCmdLabel.Items["Text"].Instance.AutomaticSize = Enum.AutomaticSize.Y
TownCmdLabel.Items["Text"].Instance.Size = UDim2.new(1, 0, 0, 0)
TownCmdLabel.Items["Text"].Instance.TextWrapped = true
TownCmdLabel.Items["Text"].Instance.TextXAlignment = Enum.TextXAlignment.Left
TownCmdLabel.Items["Text"].Instance.TextYAlignment = Enum.TextYAlignment.Top

TownSelectSection:Dropdown({
    Name = "Loadout",
    Flag = "TownLoadout",
    Items = TOWN_LOADOUT_NAMES,
    Default = selectedTownLoadout,
    Callback = function(Value)
        local key = TOWN_LOADOUTS[Value] and Value or LEGACY_TOWN_LOADOUTS[Value]
        local data = key and TOWN_LOADOUTS[key] or nil
        if data then
            selectedTownLoadout = key
            TownDescLabel.Items["Text"].Instance.Text = data.Desc
            TownCmdLabel.Items["Text"].Instance.Text = data.Cmd
        end
    end,
})

TownSelectSection:Button({
    Name = "Copy Command",
    Callback = function()
        local data = TOWN_LOADOUTS[selectedTownLoadout]
        if not data then
            return
        end
        local copyFn = setclipboard or toclipboard
        if typeof(copyFn) == "function" then
            copyFn(data.Cmd)
            Library:Notification("Copied " .. selectedTownLoadout, 2.5, Library.Theme["Accent"])
        else
            Library:Notification("Clipboard unsupported", 3, Library.Theme["Risky"])
        end
    end,
})
end

local VisualsPage = Window:Page({ Name = "Visuals" })
local PlayersSubPage = VisualsPage:SubPage({ Name = "Players" })
local ExtrasSubPage = VisualsPage:SubPage({ Name = "Chams" })
local ShadersSubPage = VisualsPage:SubPage({ Name = "World" })
local CameraSubPage = VisualsPage:SubPage({ Name = "Camera" })

local CoreSection = PlayersSubPage:Section({ Name = "General", Side = 1 })
local BoxSection = PlayersSubPage:Section({ Name = "Boxes", Side = 1 })
local InfoSection = PlayersSubPage:Section({ Name = "Info", Side = 2 })
local SkeletonSection = PlayersSubPage:Section({ Name = "Skeleton & Tracers", Side = 2 })

local ChamsSection = ExtrasSubPage:Section({ Name = "Chams", Side = 1 })
local ArrowsSection = ExtrasSubPage:Section({ Name = "Indicators", Side = 2 })

CoreSection:Toggle({
    Name = "ESP",
    Flag = "ESPEnabled",
    Default = true,
}):Keybind({
    Flag = "ESPKeybind",
    Mode = "Toggle",
    Default = Enum.KeyCode.F4,
    Callback = function(Value)
        if Library.SetFlags["ESPEnabled"] and Flags["ESPEnabled"] ~= Value then
            Library.SetFlags["ESPEnabled"](Value)
        end
    end,
})

CoreSection:Toggle({
    Name = "Team Check",
    Flag = "ESPTeamCheck",
    Default = false,
})

CoreSection:Toggle({
    Name = "Alive Only",
    Flag = "ESPAliveCheck",
    Default = true,
})

CoreSection:Toggle({
    Name = "Visible Check",
    Flag = "ESPVisibleCheck",
    Default = true,
})

CoreSection:Toggle({
    Name = "Death Fade",
    Flag = "ESPDeathFade",
    Default = true,
})

CoreSection:Toggle({
    Name = "Preview",
    Flag = "ESPPreviewVisible",
    Default = true,
    Callback = function(Value)
        ESPPreview:SetVisibility(Value)
        if Library.SetFlags["UIWidgetESPPreview"] and Flags["UIWidgetESPPreview"] ~= Value then
            Library.SetFlags["UIWidgetESPPreview"](Value)
        end
    end,
})

CoreSection:Slider({
    Name = "Max Distance",
    Flag = "ESPMaxDistance",
    Default = 1500,
    Min = 50,
    Max = 5000,
    Decimals = 1,
    Suffix = "m",
})

local BoxToggle = BoxSection:Toggle({
    Name = "Box",
    Flag = "ESPBox",
    Default = true,
})
BoxToggle:Colorpicker({
    Flag = "ESPBoxColor",
    Default = Color3.fromRGB(255, 255, 255),
})

local BoxOccToggle = BoxSection:Toggle({
    Name = "Hidden Color",
    Flag = "ESPUseOccludedColor",
    Default = false,
})
BoxOccToggle:Colorpicker({
    Flag = "ESPBoxOccludedColor",
    Default = Color3.fromRGB(215, 75, 75),
})

BoxSection:Dropdown({
    Name = "Style",
    Flag = "ESPBoxStyle",
    Items = { "Full", "Corners", "3D" },
    Default = "Full",
})

local BoxFillToggle = BoxSection:Toggle({
    Name = "Fill",
    Flag = "ESPBoxFill",
    Default = false,
})
BoxFillToggle:Colorpicker({
    Flag = "ESPBoxFillColor",
    Default = Color3.fromRGB(15, 17, 22),
    Alpha = 0.85,
})

BoxSection:Toggle({
    Name = "Outline",
    Flag = "ESPBoxOutline",
    Default = true,
})

BoxSection:Slider({
    Name = "Thickness",
    Flag = "ESPBoxThickness",
    Default = 1,
    Min = 1,
    Max = 4,
    Decimals = 1,
    Suffix = "px",
})

BoxSection:Slider({
    Name = "Corner Length",
    Flag = "ESPCornerLength",
    Default = 22,
    Min = 10,
    Max = 50,
    Decimals = 1,
    Suffix = "%",
})

local NameToggle = InfoSection:Toggle({
    Name = "Name",
    Flag = "ESPName",
    Default = true,
})
NameToggle:Colorpicker({
    Flag = "ESPNameColor",
    Default = Color3.fromRGB(255, 255, 255),
})

InfoSection:Dropdown({
    Name = "Name Format",
    Flag = "ESPNameMode",
    Items = { "DisplayName", "Username" },
    Default = "DisplayName",
})

InfoSection:Toggle({
    Name = "Distance",
    Flag = "ESPDistance",
    Default = true,
})

local WeaponToggle = InfoSection:Toggle({
    Name = "Weapon",
    Flag = "ESPWeapon",
    Default = true,
})
WeaponToggle:Colorpicker({
    Flag = "ESPWeaponColor",
    Default = Color3.fromRGB(230, 230, 230),
})

InfoSection:Toggle({
    Name = "Flags",
    Flag = "ESPFlags",
    Default = false,
})

InfoSection:Toggle({
    Name = "Health Bar",
    Flag = "ESPHealthBar",
    Default = true,
})

InfoSection:Dropdown({
    Name = "Bar Side",
    Flag = "ESPHealthSide",
    Items = { "Left", "Right", "Bottom" },
    Default = "Left",
})

InfoSection:Slider({
    Name = "Bar Width",
    Flag = "ESPHealthWidth",
    Default = 2,
    Min = 1,
    Max = 5,
    Decimals = 1,
    Suffix = "px",
})

InfoSection:Toggle({
    Name = "Health Value",
    Flag = "ESPHealthText",
    Default = true,
})

local ESP_FONT_NAMES = {
    "Smallest Pixel",
    "Tahoma",
    "Gotham Bold",
}

local LEGACY_ESP_FONTS = {
    ["Pixel (SmallestPixel7)"] = "Smallest Pixel",
    ["SmallestPixel7"] = "Smallest Pixel",
    ["Pixel"] = "Smallest Pixel",
    ["Smallest Pixel"] = "Smallest Pixel",
    ["Tahoma"] = "Tahoma",
    ["Gotham Bold"] = "Gotham Bold",
}

local function normalizeEspFont(Value)
    if type(Value) == "string" then
        local mapped = LEGACY_ESP_FONTS[Value]
        if mapped then
            return mapped
        end
    end
    return "Smallest Pixel"
end

Flags["ESPNameFont"] = "Smallest Pixel"
Flags["ESPInfoFont"] = "Smallest Pixel"
Flags["ESPFlagsFont"] = "Smallest Pixel"
Flags["ESPNameSize"] = 10
Flags["ESPInfoSize"] = 9
Flags["ESPFlagsSize"] = 9

do
    for _, flagName in ipairs({ "ESPNameFont", "ESPInfoFont", "ESPFlagsFont" }) do
        Library.SetFlags[flagName] = function(Value)
            Flags[flagName] = normalizeEspFont(Value)
        end
    end
    for _, flagName in ipairs({ "ESPNameSize", "ESPInfoSize", "ESPFlagsSize" }) do
        Library.SetFlags[flagName] = function(Value)
            local num = tonumber(Value)
            if not num or num ~= num then
                num = 10
            end
            Flags[flagName] = math.clamp(Library:Round(num, 1), 7, 24)
        end
    end
end

InfoSection:Dropdown({
    Name = "Font",
    Flag = "ESPFont",
    Items = ESP_FONT_NAMES,
    Default = "Smallest Pixel",
    Callback = function(Value)
        local normalized = normalizeEspFont(Value)
        if Library.SetFlags["ESPNameFont"] then Library.SetFlags["ESPNameFont"](normalized) else Flags["ESPNameFont"] = normalized end
        if Library.SetFlags["ESPInfoFont"] then Library.SetFlags["ESPInfoFont"](normalized) else Flags["ESPInfoFont"] = normalized end
        if Library.SetFlags["ESPFlagsFont"] then Library.SetFlags["ESPFlagsFont"](normalized) else Flags["ESPFlagsFont"] = normalized end
    end,
})

do
    local origSetEspFont = Library.SetFlags["ESPFont"]
    if origSetEspFont then
        Library.SetFlags["ESPFont"] = function(Value)
            origSetEspFont(normalizeEspFont(Value))
        end
    end
end

InfoSection:Slider({
    Name = "Font Size",
    Flag = "ESPTextSize",
    Default = 10,
    Min = 7,
    Max = 22,
    Decimals = 1,
    Suffix = "px",
    Callback = function(Value)
        if Library.SetFlags["ESPNameSize"] then Library.SetFlags["ESPNameSize"](Value) else Flags["ESPNameSize"] = Value end
        if Library.SetFlags["ESPInfoSize"] then Library.SetFlags["ESPInfoSize"](math.max(7, Value - 1)) else Flags["ESPInfoSize"] = math.max(7, Value - 1) end
        if Library.SetFlags["ESPFlagsSize"] then Library.SetFlags["ESPFlagsSize"](math.max(7, Value - 1)) else Flags["ESPFlagsSize"] = math.max(7, Value - 1) end
    end,
})

InfoSection:Toggle({
    Name = "Text Outline",
    Flag = "ESPTextOutline",
    Default = true,
})

local SkeletonToggle = SkeletonSection:Toggle({
    Name = "Skeleton",
    Flag = "ESPSkeleton",
    Default = false,
})
SkeletonToggle:Colorpicker({
    Flag = "ESPSkeletonColor",
    Default = Color3.fromRGB(255, 255, 255),
})

local HeadDotToggle = SkeletonSection:Toggle({
    Name = "Head Dot",
    Flag = "ESPHeadDot",
    Default = false,
})
HeadDotToggle:Colorpicker({
    Flag = "ESPHeadDotColor",
    Default = Color3.fromRGB(255, 100, 100),
})

local TracerToggle = SkeletonSection:Toggle({
    Name = "Tracers",
    Flag = "ESPTracers",
    Default = false,
})
TracerToggle:Colorpicker({
    Flag = "ESPTracerColor",
    Default = Color3.fromRGB(255, 255, 255),
})

SkeletonSection:Dropdown({
    Name = "Origin",
    Flag = "ESPTracerOrigin",
    Items = { "Bottom", "Center", "Mouse", "Top" },
    Default = "Bottom",
})

local ChamsToggle = ChamsSection:Toggle({
    Name = "Chams",
    Flag = "ESPChams",
    Default = false,
})
ChamsToggle:Colorpicker({
    Flag = "ESPChamsFillColor",
    Default = Color3.fromRGB(130, 160, 225),
    Alpha = 0.55,
})

local ChamsOutlineToggle = ChamsSection:Toggle({
    Name = "Outline",
    Flag = "ESPChamsOutline",
    Default = true,
})
ChamsOutlineToggle:Colorpicker({
    Flag = "ESPChamsOutlineColor",
    Default = Color3.fromRGB(255, 255, 255),
    Alpha = 0,
})

ChamsSection:Dropdown({
    Name = "Depth Mode",
    Flag = "ESPChamsDepth",
    Items = { "AlwaysOnTop", "Occluded" },
    Default = "AlwaysOnTop",
})

local GlowChamsToggle = ChamsSection:Toggle({
    Name = "Glow Chams",
    Flag = "ESPGlowChams",
    Default = false,
})
GlowChamsToggle:Colorpicker({
    Flag = "ESPGlowChamsColor",
    Default = Color3.fromRGB(130, 160, 225),
})

local ArrowToggle = ArrowsSection:Toggle({
    Name = "Offscreen Arrows",
    Flag = "ESPArrows",
    Default = false,
})
ArrowToggle:Colorpicker({
    Flag = "ESPArrowColor",
    Default = Color3.fromRGB(255, 255, 255),
})

ArrowsSection:Slider({
    Name = "Radius",
    Flag = "ESPArrowRadius",
    Default = 220,
    Min = 80,
    Max = 500,
    Decimals = 1,
    Suffix = "px",
})

ArrowsSection:Slider({
    Name = "Size",
    Flag = "ESPArrowSize",
    Default = 11,
    Min = 8,
    Max = 28,
    Decimals = 1,
    Suffix = "px",
})

ArrowsSection:Slider({
    Name = "Max Distance",
    Flag = "ESPArrowMaxDist",
    Default = 0,
    Min = 0,
    Max = 5000,
    Decimals = 50,
    Suffix = "m",
})

ArrowsSection:Toggle({
    Name = "Show Name",
    Flag = "ESPArrowName",
    Default = false,
})

ArrowsSection:Toggle({
    Name = "Show Distance",
    Flag = "ESPArrowDist",
    Default = true,
})

ArrowsSection:Toggle({
    Name = "Show Health",
    Flag = "ESPArrowHealth",
    Default = false,
})

local LookToggle = ArrowsSection:Toggle({
    Name = "View Line",
    Flag = "ESPLookLine",
    Default = false,
})
LookToggle:Colorpicker({
    Flag = "ESPLookColor",
    Default = Color3.fromRGB(255, 210, 90),
})

local ShaderSection = ShadersSubPage:Section({ Name = "Shaders", Side = 1 })
local WorldSection = ShadersSubPage:Section({ Name = "Lighting", Side = 2 })
local ReticleSection = ShadersSubPage:Section({ Name = "Reticle", Side = 2 })

local SHADER_PRESETS = {
    ["Custom"] = nil,
    ["Bloom"] = {
        mode = 1,
        bloomStrength = 0.85,
        bloomThresh = 0.58,
        bloomRadius = 3.2,
        caStrength = 2.2,
        vignetteStr = 0.42,
        saturation = 1.25,
        contrast = 1.12,
        brightness = 1.04,
        sharpen = 0.35,
        scanlines = 0.0,
        grain = 0.03,
        pixelate = 0,
        tintEnable = true,
        tintAmount = 0.18,
        tintColor = Color3.fromRGB(145, 200, 255),
        vignetteColor = Color3.fromRGB(18, 28, 60),
    },
    ["Warm"] = {
        mode = 1,
        bloomStrength = 0.65,
        bloomThresh = 0.62,
        bloomRadius = 2.8,
        caStrength = 1.0,
        vignetteStr = 0.45,
        saturation = 1.15,
        contrast = 1.15,
        brightness = 1.02,
        sharpen = 0.25,
        scanlines = 0.0,
        grain = 0.05,
        pixelate = 0,
        tintEnable = true,
        tintAmount = 0.22,
        tintColor = Color3.fromRGB(255, 212, 160),
        vignetteColor = Color3.fromRGB(45, 24, 12),
    },
    ["CRT"] = {
        mode = 2,
        bloomStrength = 0.70,
        bloomThresh = 0.55,
        bloomRadius = 2.6,
        caStrength = 3.0,
        vignetteStr = 0.55,
        saturation = 1.20,
        contrast = 1.18,
        brightness = 1.08,
        sharpen = 0.2,
        scanlines = 0.75,
        grain = 0.04,
        pixelate = 0,
        tintEnable = false,
        tintAmount = 0.0,
        tintColor = Color3.fromRGB(255, 255, 255),
        vignetteColor = Color3.fromRGB(0, 0, 0),
    },
    ["VHS"] = {
        mode = 3,
        bloomStrength = 0.50,
        bloomThresh = 0.60,
        bloomRadius = 2.4,
        caStrength = 5.5,
        vignetteStr = 0.50,
        saturation = 0.90,
        contrast = 1.10,
        brightness = 1.00,
        sharpen = 0.0,
        scanlines = 0.55,
        grain = 0.16,
        pixelate = 2,
        tintEnable = true,
        tintAmount = 0.12,
        tintColor = Color3.fromRGB(220, 200, 255),
        vignetteColor = Color3.fromRGB(12, 8, 22),
    },
    ["NVG"] = {
        mode = 4,
        bloomStrength = 0.75,
        bloomThresh = 0.45,
        bloomRadius = 3.0,
        caStrength = 0.5,
        vignetteStr = 0.70,
        saturation = 1.0,
        contrast = 1.22,
        brightness = 1.35,
        sharpen = 0.45,
        scanlines = 0.35,
        grain = 0.14,
        pixelate = 0,
        tintEnable = true,
        tintAmount = 0.75,
        tintColor = Color3.fromRGB(110, 255, 130),
        vignetteColor = Color3.fromRGB(0, 15, 4),
    },
    ["Thermal"] = {
        mode = 5,
        bloomStrength = 0.60,
        bloomThresh = 0.55,
        bloomRadius = 2.5,
        caStrength = 0.8,
        vignetteStr = 0.45,
        saturation = 1.25,
        contrast = 1.20,
        brightness = 1.05,
        sharpen = 0.40,
        scanlines = 0.25,
        grain = 0.04,
        pixelate = 0,
        tintEnable = false,
        tintAmount = 0.0,
        tintColor = Color3.fromRGB(255, 255, 255),
        vignetteColor = Color3.fromRGB(0, 0, 18),
    },
    ["Noir"] = {
        mode = 6,
        bloomStrength = 0.35,
        bloomThresh = 0.70,
        bloomRadius = 2.2,
        caStrength = 0.0,
        vignetteStr = 0.65,
        saturation = 0.0,
        contrast = 1.35,
        brightness = 1.02,
        sharpen = 0.50,
        scanlines = 0.0,
        grain = 0.12,
        pixelate = 0,
        tintEnable = false,
        tintAmount = 0.0,
        tintColor = Color3.fromRGB(255, 255, 255),
        vignetteColor = Color3.fromRGB(0, 0, 0),
    },
    ["Cold"] = {
        mode = 8,
        bloomStrength = 0.75,
        bloomThresh = 0.55,
        bloomRadius = 3.5,
        caStrength = 1.8,
        vignetteStr = 0.40,
        saturation = 0.92,
        contrast = 1.08,
        brightness = 1.06,
        sharpen = 0.55,
        scanlines = 0.0,
        grain = 0.02,
        pixelate = 0,
        tintEnable = true,
        tintAmount = 0.30,
        tintColor = Color3.fromRGB(165, 225, 255),
        vignetteColor = Color3.fromRGB(140, 210, 255),
    },
}

local LEGACY_SHADER_PRESETS = {
    ["Cyber Bloom"] = "Bloom",
    ["Golden Cinema"] = "Warm",
    ["CRT Arcade"] = "CRT",
    ["VHS Retro"] = "VHS",
    ["Night Vision"] = "NVG",
    ["Thermal Predator"] = "Thermal",
    ["Cryo Frost"] = "Cold",
}

local SHADER_PRESET_NAMES = {
    "Bloom",
    "Warm",
    "CRT",
    "VHS",
    "NVG",
    "Thermal",
    "Noir",
    "Cold",
    "Custom",
}

local function applyShaderPreset(name)
    local resolved = SHADER_PRESETS[name] and name or LEGACY_SHADER_PRESETS[name]
    local p = resolved and SHADER_PRESETS[resolved] or nil
    if not p then
        return
    end
    local function setFlag(flag, val)
        if Library.SetFlags[flag] then
            Library.SetFlags[flag](val)
        else
            Flags[flag] = val
        end
    end
    setFlag("ShaderBloom", p.bloomStrength)
    setFlag("ShaderBloomThresh", p.bloomThresh)
    setFlag("ShaderBloomRadius", p.bloomRadius)
    setFlag("ShaderCA", p.caStrength)
    setFlag("ShaderVignette", p.vignetteStr)
    setFlag("ShaderSaturation", p.saturation)
    setFlag("ShaderContrast", p.contrast)
    setFlag("ShaderBrightness", p.brightness)
    setFlag("ShaderSharpen", p.sharpen)
    setFlag("ShaderScanlines", p.scanlines)
    setFlag("ShaderGrain", p.grain)
    setFlag("ShaderPixelate", p.pixelate)
    setFlag("ShaderTintEnable", p.tintEnable)
    setFlag("ShaderTintAmount", p.tintAmount)
    if Library.SetFlags["ShaderTintColor"] then
        Library.SetFlags["ShaderTintColor"](p.tintColor, 0)
    end
    if Library.SetFlags["ShaderVignetteColor"] then
        Library.SetFlags["ShaderVignetteColor"](p.vignetteColor, 0)
    end
end

local shaderPresetReady = false
ShaderSection:Toggle({
    Name = "Scene Shader",
    Flag = "ShaderEnabled",
    Default = false,
}):Keybind({
    Flag = "ShaderKeybind",
    Mode = "Toggle",
    Default = Enum.KeyCode.F6,
    Callback = function(Value)
        if Library.SetFlags["ShaderEnabled"] then
            Library.SetFlags["ShaderEnabled"](Value)
        end
    end,
})

ShaderSection:Dropdown({
    Name = "Preset",
    Flag = "ShaderPreset",
    Items = SHADER_PRESET_NAMES,
    Default = "Bloom",
    Callback = function(Value)
        applyShaderPreset(Value)
        if shaderPresetReady and not Library.LoadingConfig and Value ~= "Custom" and not Flags["ShaderEnabled"] then
            if Library.SetFlags["ShaderEnabled"] then
                Library.SetFlags["ShaderEnabled"](true)
            else
                Flags["ShaderEnabled"] = true
            end
        end
    end,
})
shaderPresetReady = true

do
    local origSetShaderPreset = Library.SetFlags["ShaderPreset"]
    if origSetShaderPreset then
        Library.SetFlags["ShaderPreset"] = function(Value)
            local resolved = SHADER_PRESETS[Value] and Value or LEGACY_SHADER_PRESETS[Value] or (Value == "Custom" and "Custom" or "Bloom")
            origSetShaderPreset(resolved)
        end
    end
end

ShaderSection:Slider({
    Name = "Bloom",
    Flag = "ShaderBloom",
    Default = 0.85,
    Min = 0,
    Max = 2,
    Decimals = 0.05,
    Suffix = "",
})

ShaderSection:Slider({
    Name = "Bloom Threshold",
    Flag = "ShaderBloomThresh",
    Default = 0.58,
    Min = 0.2,
    Max = 0.95,
    Decimals = 0.05,
    Suffix = "",
})

ShaderSection:Slider({
    Name = "Bloom Radius",
    Flag = "ShaderBloomRadius",
    Default = 3.2,
    Min = 1,
    Max = 6,
    Decimals = 0.1,
    Suffix = "px",
})

ShaderSection:Slider({
    Name = "Chroma Shift",
    Flag = "ShaderCA",
    Default = 2.2,
    Min = 0,
    Max = 12,
    Decimals = 0.1,
    Suffix = "px",
})

ShaderSection:Slider({
    Name = "Sharpen",
    Flag = "ShaderSharpen",
    Default = 0.35,
    Min = 0,
    Max = 1.5,
    Decimals = 0.05,
    Suffix = "",
})

ShaderSection:Slider({
    Name = "Saturation",
    Flag = "ShaderSaturation",
    Default = 1.25,
    Min = 0,
    Max = 2,
    Decimals = 0.05,
    Suffix = "",
})

ShaderSection:Slider({
    Name = "Contrast",
    Flag = "ShaderContrast",
    Default = 1.12,
    Min = 0.5,
    Max = 2,
    Decimals = 0.05,
    Suffix = "",
})

ShaderSection:Slider({
    Name = "Brightness",
    Flag = "ShaderBrightness",
    Default = 1.04,
    Min = 0.5,
    Max = 2,
    Decimals = 0.05,
    Suffix = "",
})

local ShaderTintToggle = ShaderSection:Toggle({
    Name = "Tint",
    Flag = "ShaderTintEnable",
    Default = true,
})
ShaderTintToggle:Colorpicker({
    Flag = "ShaderTintColor",
    Default = Color3.fromRGB(145, 200, 255),
})

ShaderSection:Slider({
    Name = "Tint Strength",
    Flag = "ShaderTintAmount",
    Default = 0.18,
    Min = 0,
    Max = 1,
    Decimals = 0.05,
    Suffix = "",
})

ShaderSection:Slider({
    Name = "Vignette",
    Flag = "ShaderVignette",
    Default = 0.42,
    Min = 0,
    Max = 1,
    Decimals = 0.05,
    Suffix = "",
})

ShaderSection:Label({ Name = "Vignette Color" }):Colorpicker({
    Flag = "ShaderVignetteColor",
    Default = Color3.fromRGB(18, 28, 60),
})

ShaderSection:Slider({
    Name = "Scanlines",
    Flag = "ShaderScanlines",
    Default = 0,
    Min = 0,
    Max = 1,
    Decimals = 0.05,
    Suffix = "",
})

ShaderSection:Slider({
    Name = "Grain",
    Flag = "ShaderGrain",
    Default = 0.03,
    Min = 0,
    Max = 0.4,
    Decimals = 0.01,
    Suffix = "",
})

ShaderSection:Slider({
    Name = "Pixelate",
    Flag = "ShaderPixelate",
    Default = 0,
    Min = 0,
    Max = 16,
    Decimals = 1,
    Suffix = "px",
})

local WORLD_THEMES = {
    ["Custom"] = nil,
    ["Night"] = {
        time = 23.5,
        brightness = 1.4,
        ambient = Color3.fromRGB(28, 34, 64),
        outdoor = Color3.fromRGB(52, 68, 120),
        noFog = true,
        bloom = true,
        bloomInt = 1.1,
    },
    ["Sunset"] = {
        time = 17.8,
        brightness = 2.2,
        ambient = Color3.fromRGB(80, 52, 42),
        outdoor = Color3.fromRGB(175, 118, 86),
        noFog = false,
        bloom = true,
        bloomInt = 0.85,
    },
    ["Red"] = {
        time = 0.5,
        brightness = 1.2,
        ambient = Color3.fromRGB(70, 18, 22),
        outdoor = Color3.fromRGB(130, 32, 38),
        noFog = true,
        bloom = true,
        bloomInt = 1.2,
    },
    ["Overcast"] = {
        time = 10.5,
        brightness = 2.0,
        ambient = Color3.fromRGB(95, 125, 148),
        outdoor = Color3.fromRGB(170, 210, 235),
        noFog = false,
        bloom = true,
        bloomInt = 0.6,
    },
    ["Fullbright"] = {
        time = 14.0,
        brightness = 3.2,
        ambient = Color3.fromRGB(215, 215, 215),
        outdoor = Color3.fromRGB(235, 235, 235),
        noFog = true,
        bloom = false,
        bloomInt = 0.0,
    },
}

local LEGACY_WORLD_THEMES = {
    ["Midnight Neon"] = "Night",
    ["Golden Sunset"] = "Sunset",
    ["Blood Moon"] = "Red",
    ["Arctic Mist"] = "Overcast",
}

local worldPresetReady = false
WorldSection:Toggle({
    Name = "World Modulation",
    Flag = "WorldEnabled",
    Default = false,
})

WorldSection:Dropdown({
    Name = "Preset",
    Flag = "WorldTheme",
    Items = { "Night", "Sunset", "Red", "Overcast", "Fullbright", "Custom" },
    Default = "Night",
    Callback = function(Value)
        local key = WORLD_THEMES[Value] and Value or LEGACY_WORLD_THEMES[Value]
        local t = key and WORLD_THEMES[key] or nil
        if not t then
            return
        end
        local function setFlag(flag, val)
            if Library.SetFlags[flag] then
                Library.SetFlags[flag](val)
            else
                Flags[flag] = val
            end
        end
        setFlag("WorldClockTime", t.time)
        setFlag("WorldBrightness", t.brightness)
        setFlag("WorldNoFog", t.noFog)
        setFlag("WorldBloom", t.bloom)
        setFlag("WorldBloomIntensity", t.bloomInt)
        if Library.SetFlags["WorldAmbient"] then
            Library.SetFlags["WorldAmbient"](t.ambient, 0)
        end
        if Library.SetFlags["WorldOutdoorAmbient"] then
            Library.SetFlags["WorldOutdoorAmbient"](t.outdoor, 0)
        end
        if worldPresetReady and not Library.LoadingConfig and Value ~= "Custom" and not Flags["WorldEnabled"] then
            if Library.SetFlags["WorldEnabled"] then
                Library.SetFlags["WorldEnabled"](true)
            else
                Flags["WorldEnabled"] = true
            end
        end
    end,
})
worldPresetReady = true

do
    local origSetWorldTheme = Library.SetFlags["WorldTheme"]
    if origSetWorldTheme then
        Library.SetFlags["WorldTheme"] = function(Value)
            local resolved = WORLD_THEMES[Value] and Value or LEGACY_WORLD_THEMES[Value] or (Value == "Custom" and "Custom" or "Night")
            origSetWorldTheme(resolved)
        end
    end
end

WorldSection:Slider({
    Name = "Time",
    Flag = "WorldClockTime",
    Default = 23.5,
    Min = 0,
    Max = 24,
    Decimals = 0.25,
    Suffix = "h",
})

WorldSection:Slider({
    Name = "Brightness",
    Flag = "WorldBrightness",
    Default = 1.4,
    Min = 0,
    Max = 5,
    Decimals = 0.1,
    Suffix = "",
})

WorldSection:Label({ Name = "Ambient" }):Colorpicker({
    Flag = "WorldAmbient",
    Default = Color3.fromRGB(28, 34, 64),
})

WorldSection:Label({ Name = "Outdoor Ambient" }):Colorpicker({
    Flag = "WorldOutdoorAmbient",
    Default = Color3.fromRGB(52, 68, 120),
})

WorldSection:Toggle({
    Name = "No Fog",
    Flag = "WorldNoFog",
    Default = true,
})

WorldSection:Toggle({
    Name = "Bloom",
    Flag = "WorldBloom",
    Default = true,
})

WorldSection:Slider({
    Name = "Bloom Intensity",
    Flag = "WorldBloomIntensity",
    Default = 1.1,
    Min = 0,
    Max = 3,
    Decimals = 0.1,
    Suffix = "",
})

ReticleSection:Toggle({
    Name = "Shader Reticle",
    Flag = "ShaderReticleEnabled",
    Default = false,
})

ReticleSection:Dropdown({
    Name = "Style",
    Flag = "ShaderReticleStyle",
    Items = { "Ring", "Cross", "Pulse" },
    Default = "Ring",
})

ReticleSection:Label({ Name = "Color 1" }):Colorpicker({
    Flag = "ShaderReticleColorA",
    Default = Color3.fromRGB(255, 255, 255),
})

ReticleSection:Label({ Name = "Color 2" }):Colorpicker({
    Flag = "ShaderReticleColorB",
    Default = Color3.fromRGB(130, 160, 225),
})

ReticleSection:Slider({
    Name = "Radius",
    Flag = "ShaderReticleRadius",
    Default = 16,
    Min = 6,
    Max = 48,
    Decimals = 1,
    Suffix = "px",
})

ReticleSection:Slider({
    Name = "Spin Speed",
    Flag = "ShaderReticleSpeed",
    Default = 1.6,
    Min = 0,
    Max = 5,
    Decimals = 0.1,
    Suffix = "x",
})

local CamViewSection = CameraSubPage:Section({ Name = "View", Side = 1 })
local CrosshairSection = CameraSubPage:Section({ Name = "Crosshair", Side = 2 })

CamViewSection:Toggle({
    Name = "FOV Override",
    Flag = "CamOverrideFov",
    Default = false,
})

CamViewSection:Slider({
    Name = "FOV",
    Flag = "CamFovValue",
    Default = 90,
    Min = 60,
    Max = 120,
    Decimals = 1,
    Suffix = "deg",
})

CamViewSection:Toggle({
    Name = "Aspect Ratio",
    Flag = "CamAspectEnable",
    Default = false,
})

CamViewSection:Slider({
    Name = "Scale",
    Flag = "CamAspectStretch",
    Default = 75,
    Min = 30,
    Max = 120,
    Decimals = 1,
    Suffix = "%",
})

local CrosshairToggle = CrosshairSection:Toggle({
    Name = "Crosshair",
    Flag = "CrosshairEnabled",
    Default = false,
})
CrosshairToggle:Colorpicker({
    Flag = "CrosshairColor",
    Default = Color3.fromRGB(255, 255, 255),
})

CrosshairSection:Dropdown({
    Name = "Origin",
    Flag = "CrosshairOrigin",
    Items = { "Center", "Mouse", "Target" },
    Default = "Center",
})

CrosshairSection:Slider({
    Name = "Length",
    Flag = "CrosshairLength",
    Default = 5,
    Min = 2,
    Max = 36,
    Decimals = 1,
    Suffix = "px",
})

CrosshairSection:Slider({
    Name = "Thickness",
    Flag = "CrosshairThickness",
    Default = 1,
    Min = 1,
    Max = 8,
    Decimals = 1,
    Suffix = "px",
})

CrosshairSection:Slider({
    Name = "Gap",
    Flag = "CrosshairGap",
    Default = 3,
    Min = 0,
    Max = 30,
    Decimals = 1,
    Suffix = "px",
})

CrosshairSection:Toggle({
    Name = "Dot",
    Flag = "CrosshairDot",
    Default = true,
})

local CrosshairOutlineToggle = CrosshairSection:Toggle({
    Name = "Outline",
    Flag = "CrosshairOutline",
    Default = true,
})
CrosshairOutlineToggle:Colorpicker({
    Flag = "CrosshairOutlineColor",
    Default = Color3.fromRGB(0, 0, 0),
})

CrosshairSection:Dropdown({
    Name = "Spin",
    Flag = "CrosshairSpin",
    Items = { "None", "Linear", "Smooth" },
    Default = "None",
})

CrosshairSection:Dropdown({
    Name = "Effect",
    Flag = "CrosshairEffect",
    Items = { "None", "Pulse", "Bounce" },
    Default = "None",
})

CrosshairSection:Slider({
    Name = "Speed",
    Flag = "CrosshairSpeed",
    Default = 1.5,
    Min = 0.1,
    Max = 6,
    Decimals = 0.1,
    Suffix = "x",
})

Window:CreateSettingsPage()
--#endregion

--#region ESP Engine
local hasDrawing = typeof(Drawing) == "table" and typeof(Drawing.new) == "function"
if not hasDrawing then
    Library:Notification("Drawing unavailable (chams only)", 4, Library.Theme["Risky"])
end

local BOX_CORNERS = {
    Vector3.new(-0.5, -0.5, -0.5),
    Vector3.new(0.5, -0.5, -0.5),
    Vector3.new(-0.5, 0.5, -0.5),
    Vector3.new(0.5, 0.5, -0.5),
    Vector3.new(-0.5, -0.5, 0.5),
    Vector3.new(0.5, -0.5, 0.5),
    Vector3.new(-0.5, 0.5, 0.5),
    Vector3.new(0.5, 0.5, 0.5),
}

local BOX_3D_EDGES = {
    { 1, 2 }, { 2, 4 }, { 4, 3 }, { 3, 1 },
    { 5, 6 }, { 6, 8 }, { 8, 7 }, { 7, 5 },
    { 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
}

local R15_BONES = {
    { "Head", "UpperTorso", 0, 0.42 },
    { "UpperTorso", "LowerTorso", 0.42, -0.25 },
    { "UpperTorso", "LeftUpperArm", 0.42, 0.35 },
    { "LeftUpperArm", "LeftLowerArm", 0.35, 0.35 },
    { "LeftLowerArm", "LeftHand", 0.35, 0 },
    { "UpperTorso", "RightUpperArm", 0.42, 0.35 },
    { "RightUpperArm", "RightLowerArm", 0.35, 0.35 },
    { "RightLowerArm", "RightHand", 0.35, 0 },
    { "LowerTorso", "LeftUpperLeg", -0.25, 0.35 },
    { "LeftUpperLeg", "LeftLowerLeg", 0.35, 0.35 },
    { "LeftLowerLeg", "LeftFoot", 0.35, 0 },
    { "LowerTorso", "RightUpperLeg", -0.25, 0.35 },
    { "RightUpperLeg", "RightLowerLeg", 0.35, 0.35 },
    { "RightLowerLeg", "RightFoot", 0.35, 0 },
}

local R6_BONES = {
    { "Head", "Torso", 0, 0.4 },
    { "Torso", "Torso", 0.4, -0.38 },
    { "Torso", "Left Arm", 0.4, 0.35 },
    { "Left Arm", "Left Arm", 0.35, -0.42 },
    { "Torso", "Right Arm", 0.4, 0.35 },
    { "Right Arm", "Right Arm", 0.35, -0.42 },
    { "Torso", "Left Leg", -0.38, 0.38 },
    { "Left Leg", "Left Leg", 0.38, -0.45 },
    { "Torso", "Right Leg", -0.38, 0.38 },
    { "Right Leg", "Right Leg", 0.38, -0.45 },
}

local EspState = {
    Entries = {},
    Connections = {},
    Active = true,
    WasEnabled = false,
    UseGuiLayer = false,
    PrevUseGuiLayer = false,
    AdornFolder = nil,
    TextGui = nil,
    RayParams = nil,
    ExcludeList = { nil, nil },
    ChamCandidates = {},
    HighlightCap = 30,
    NextJitter = 0,
    HudRects = {},
    HudRectCount = 0,
    ArrowCfg = {},
    FrameCfg = {},
    Cam = {
        px = 0, py = 0, pz = 0,
        r00 = 1, r01 = 0, r02 = 0,
        r10 = 0, r11 = 1, r12 = 0,
        r20 = 0, r21 = 0, r22 = 1,
        vpX = 1920, vpY = 1080,
        halfVpX = 960, halfVpY = 540,
        focalY = 1000,
    },
    ScratchX = table.create(8, 0),
    ScratchY = table.create(8, 0),
    ScratchZ = table.create(8, 0),
    Scratch3DX = table.create(8, 0),
    Scratch3DY = table.create(8, 0),
    Scratch3DZ = table.create(8, 0),
}

do
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.IgnoreWater = true
    rp.RespectCanCollide = true
    EspState.RayParams = rp
end

local function safeFontEnum(enumFont)
    local ok, f = pcall(function()
        return Font.fromEnum(enumFont)
    end)
    if ok and f then
        return f
    end
    return Library.Font
end

local GUI_FONT_CACHE = {
    ["Smallest Pixel"] = Library.Font,
    ["Tahoma"] = Library.TahomaFont or safeFontEnum(Enum.Font.SourceSans),
    ["Gotham Bold"] = safeFontEnum(Enum.Font.GothamBold),
}

local function resolveFontKind(fontName)
    local key = normalizeEspFont(fontName)
    return true, GUI_FONT_CACHE[key] or Library.Font, nil
end

local function ensureTextGui()
    if EspState.TextGui and EspState.TextGui.Parent then
        return EspState.TextGui
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = "\0"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 2
    gui.Parent = gethui()
    EspState.TextGui = gui
    return gui
end

local function createGuiLabel(parent)
    local lbl = Instance.new("TextLabel")
    lbl.Name = "\0"
    lbl.BackgroundTransparency = 1
    lbl.BorderSizePixel = 0
    lbl.Size = UDim2.fromOffset(0, 0)
    lbl.AutomaticSize = Enum.AutomaticSize.XY
    lbl.Visible = false
    lbl.ZIndex = 5
    lbl.FontFace = Library.Font
    lbl.TextSize = 10
    lbl.Parent = parent

    local stroke = Instance.new("UIStroke")
    stroke.Name = "\0"
    stroke.Color = Color3.new(0, 0, 0)
    stroke.Thickness = 1
    stroke.LineJoinMode = Enum.LineJoinMode.Miter
    stroke.Parent = lbl
    return lbl, stroke
end

EspState.EnsureGuiLabel = function(entry, key)
    local textGui = ensureTextGui()
    local gl = entry.GuiLabels
    if not gl then
        gl = {}
        entry.GuiLabels = gl
    end
    local lbl = gl[key]
    local strokeKey = key .. "Stroke"
    if not lbl or lbl.Parent ~= textGui then
        if lbl then
            pcall(function() lbl:Destroy() end)
        end
        local newLbl, newStroke = createGuiLabel(textGui)
        gl[key] = newLbl
        gl[strokeKey] = newStroke
        lbl = newLbl
        if entry.GuiState then
            entry.GuiState[key] = nil
        end
    end
    return lbl, gl[strokeKey]
end

EspState.HideGuiLabel = function(entry, key)
    local gl = entry.GuiLabels
    if gl and gl[key] and gl[key].Visible then
        gl[key].Visible = false
    end
end

EspState.EstimateTextSize = function(text, size)
    local lines = 1
    local maxChars = 0
    local curChars = 0
    for i = 1, #text do
        if string.byte(text, i) == 10 then
            lines = lines + 1
            if curChars > maxChars then
                maxChars = curChars
            end
            curChars = 0
        else
            curChars = curChars + 1
        end
    end
    if curChars > maxChars then
        maxChars = curChars
    end
    return maxChars * size * 0.55, lines * size
end

EspState.GetTextCache = function(entry, guiKey)
    local tcs = entry.TextCache
    if not tcs then
        tcs = {}
        entry.TextCache = tcs
    end
    local tc = tcs[guiKey]
    if not tc then
        tc = {}
        tcs[guiKey] = tc
    end
    return tc
end

EspState.MeasureEspText = function(entry, guiKey, drawObj, text, size, fontName)
    local isGui, guiFont, drawFont = resolveFontKind(fontName)
    local tc = EspState.GetTextCache(entry, guiKey)
    if isGui or not drawObj then
        local guiObj = EspState.EnsureGuiLabel(entry, guiKey)
        local gStates = entry.GuiState
        if not gStates then
            gStates = {}
            entry.GuiState = gStates
        end
        local st = gStates[guiKey]
        if not st then
            st = {}
            gStates[guiKey] = st
        end
        if st.Text ~= text then
            guiObj.Text = text
            st.Text = text
        end
        if st.Font ~= guiFont then
            guiObj.FontFace = guiFont
            st.Font = guiFont
        end
        if st.Size ~= size then
            guiObj.TextSize = size
            st.Size = size
        end
        local bounds = guiObj.TextBounds
        if bounds and bounds.X > 0 and bounds.Y > 0 then
            tc.Text = text
            tc.Size = size
            tc.Font = guiFont
            tc.W = bounds.X
            tc.H = bounds.Y
            return bounds.X, bounds.Y
        end
        if tc.Text == text and tc.Size == size and tc.Font == guiFont and tc.W and tc.W > 0 then
            return tc.W, tc.H
        end
        return EspState.EstimateTextSize(text, size)
    else
        local fontId = drawFont or 0
        drawObj.Text = text
        drawObj.Size = size
        drawObj.Font = fontId
        local bounds = drawObj.TextBounds
        if bounds and bounds.X > 0 then
            local tw = bounds.X
            local th = (bounds.Y > 0) and bounds.Y or size
            tc.Text = text
            tc.Size = size
            tc.Font = fontId
            tc.W = tw
            tc.H = th
            return tw, th
        end
        if tc.Text == text and tc.Size == size and tc.Font == fontId and tc.W and tc.W > 0 then
            return tc.W, tc.H
        end
        local estW, estH = EspState.EstimateTextSize(text, size)
        if bounds and bounds.Y > 0 then
            estH = bounds.Y
        end
        return estW, estH
    end
end

local function renderEspText(entry, guiKey, drawObj, text, posX, posY, size, color, alpha, fontName, outline, anchorX, anchorY)
    local isGui, guiFont, drawFont = resolveFontKind(fontName)
    local tc = EspState.GetTextCache(entry, guiKey)
    if isGui or not drawObj then
        if drawObj and drawObj.Visible then
            drawObj.Visible = false
        end
        local guiObj, guiStroke = EspState.EnsureGuiLabel(entry, guiKey)
        local gStates = entry.GuiState
        if not gStates then
            gStates = {}
            entry.GuiState = gStates
        end
        local st = gStates[guiKey]
        if not st then
            st = {}
            gStates[guiKey] = st
        end

        local px = math.floor(posX + 0.5)
        local py = math.floor(posY + 0.5)
        local trans = 1 - alpha
        if st.Text ~= text then
            guiObj.Text = text
            st.Text = text
        end
        if st.Font ~= guiFont then
            guiObj.FontFace = guiFont
            st.Font = guiFont
        end
        if st.Size ~= size then
            guiObj.TextSize = size
            st.Size = size
        end
        if st.Color ~= color then
            guiObj.TextColor3 = color
            st.Color = color
        end
        if st.Trans ~= trans then
            guiObj.TextTransparency = trans
            st.Trans = trans
        end
        if st.AnchorX ~= anchorX or st.AnchorY ~= anchorY then
            guiObj.AnchorPoint = Vector2.new(anchorX, anchorY)
            guiObj.TextXAlignment = anchorX == 0.5 and Enum.TextXAlignment.Center or (anchorX == 1 and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left)
            guiObj.TextYAlignment = anchorY == 1 and Enum.TextYAlignment.Bottom or (anchorY == 0.5 and Enum.TextYAlignment.Center or Enum.TextYAlignment.Top)
            st.AnchorX = anchorX
            st.AnchorY = anchorY
        end
        if st.PosX ~= px or st.PosY ~= py then
            guiObj.Position = UDim2.fromOffset(px, py)
            st.PosX = px
            st.PosY = py
        end
        if guiStroke then
            if st.Outline ~= outline then
                guiStroke.Enabled = outline
                st.Outline = outline
            end
            if st.TransStroke ~= trans then
                guiStroke.Transparency = trans
                st.TransStroke = trans
            end
        end
        if not guiObj.Visible then
            guiObj.Visible = true
        end
        local bounds = guiObj.TextBounds
        if bounds and bounds.X > 0 and bounds.Y > 0 then
            tc.Text = text
            tc.Size = size
            tc.Font = guiFont
            tc.W = bounds.X
            tc.H = bounds.Y
            return bounds.X, bounds.Y
        end
        if tc.Text == text and tc.Size == size and tc.Font == guiFont and tc.W and tc.W > 0 then
            return tc.W, tc.H
        end
        return EspState.EstimateTextSize(text, size)
    else
        EspState.HideGuiLabel(entry, guiKey)
        local fontId = drawFont or 0
        drawObj.Text = text
        drawObj.Size = size
        drawObj.Font = fontId
        drawObj.Color = color
        drawObj.Transparency = alpha
        drawObj.Outline = outline
        drawObj.Center = (anchorX == 0.5)

        local bounds = drawObj.TextBounds
        local tw, th
        if bounds and bounds.X > 0 then
            tw = bounds.X
            th = (bounds.Y > 0) and bounds.Y or size
            tc.Text = text
            tc.Size = size
            tc.Font = fontId
            tc.W = tw
            tc.H = th
        elseif tc.Text == text and tc.Size == size and tc.Font == fontId and tc.W and tc.W > 0 then
            tw, th = tc.W, tc.H
        else
            tw, th = EspState.EstimateTextSize(text, size)
            if bounds and bounds.Y > 0 then
                th = bounds.Y
            end
        end

        local drawX = posX
        local drawY = posY
        if anchorX == 1 then
            drawX = posX - tw
        end
        if anchorY == 1 then
            drawY = posY - th
        elseif anchorY == 0.5 then
            drawY = posY - th * 0.5
        end
        local px = math.floor(drawX + 0.5)
        local py = math.floor(drawY + 0.5)
        if EspState.HudRectCount > 0 and EspState.RectOverlapsHud(px, py, tw, th, 1) then
            drawObj.Visible = false
        else
            drawObj.Position = Vector2.new(px, py)
            drawObj.Visible = true
        end
        return tw, th
    end
end

EspState.IsGuiHierarchyVisible = function(inst, root)
    local cur = inst
    while cur and cur ~= root do
        if cur:IsA("GuiObject") and not cur.Visible then
            return false
        end
        cur = cur.Parent
    end
    return cur == root
end

EspState.PushHudRect = function(x, y, w, h)
    local idx = EspState.HudRectCount + 1
    EspState.HudRectCount = idx
    local rect = EspState.HudRects[idx]
    if not rect then
        rect = {}
        EspState.HudRects[idx] = rect
    end
    rect.x1 = x
    rect.y1 = y
    rect.x2 = x + w
    rect.y2 = y + h
end

EspState.UpdateHudRects = function()
    EspState.HudRectCount = 0
    local holder = Library and Library.Holder and Library.Holder.Instance
    if not holder or not holder.Parent then
        return
    end
    local inset = GuiService:GetGuiInset()
    local offsetX, offsetY = inset.X, inset.Y
    for id, data in pairs(Library.LayoutRegistry) do
        if id ~= "MainWindow" and data then
            local inst = data.Instance
            if inst and inst.Parent and inst:IsA("GuiObject") and EspState.IsGuiHierarchyVisible(inst, holder) then
                local sz = inst.AbsoluteSize
                if sz.X > 1 and sz.Y > 1 then
                    local pos = inst.AbsolutePosition
                    EspState.PushHudRect(pos.X + offsetX, pos.Y + offsetY, sz.X, sz.Y)
                end
            end
        end
    end
    local notifHolder = Library.NotifHolder and Library.NotifHolder.Instance
    if notifHolder and notifHolder.Parent and notifHolder.AbsoluteSize.X > 18 and EspState.IsGuiHierarchyVisible(notifHolder, holder) then
        for _, child in ipairs(notifHolder:GetChildren()) do
            if child:IsA("GuiObject") and child.Visible and child.BackgroundTransparency < 0.95 then
                local sz = child.AbsoluteSize
                if sz.X > 2 and sz.Y > 2 then
                    local pos = child.AbsolutePosition
                    EspState.PushHudRect(pos.X + offsetX, pos.Y + offsetY, sz.X, sz.Y)
                end
            end
        end
    end
end

EspState.RectOverlapsHud = function(x, y, w, h, pad)
    local count = EspState.HudRectCount
    if count <= 0 then
        return false
    end
    local p = pad or 0
    local x1, y1 = x - p, y - p
    local x2, y2 = x + w + p, y + h + p
    local rects = EspState.HudRects
    for i = 1, count do
        local r = rects[i]
        if x1 < r.x2 and x2 > r.x1 and y1 < r.y2 and y2 > r.y1 then
            return true
        end
    end
    return false
end

EspState.SegmentHitsRect = function(x0, y0, x1, y1, rx1, ry1, rx2, ry2)
    local dx = x1 - x0
    local dy = y1 - y0
    local t0, t1 = 0, 1
    local p, q, r

    p = -dx; q = x0 - rx1
    if p == 0 then
        if q < 0 then return false end
    else
        r = q / p
        if p < 0 then
            if r > t1 then return false end
            if r > t0 then t0 = r end
        else
            if r < t0 then return false end
            if r < t1 then t1 = r end
        end
    end

    p = dx; q = rx2 - x0
    if p == 0 then
        if q < 0 then return false end
    else
        r = q / p
        if p < 0 then
            if r > t1 then return false end
            if r > t0 then t0 = r end
        else
            if r < t0 then return false end
            if r < t1 then t1 = r end
        end
    end

    p = -dy; q = y0 - ry1
    if p == 0 then
        if q < 0 then return false end
    else
        r = q / p
        if p < 0 then
            if r > t1 then return false end
            if r > t0 then t0 = r end
        else
            if r < t0 then return false end
            if r < t1 then t1 = r end
        end
    end

    p = dy; q = ry2 - y0
    if p == 0 then
        if q < 0 then return false end
    else
        r = q / p
        if p < 0 then
            if r > t1 then return false end
            if r > t0 then t0 = r end
        else
            if r < t0 then return false end
            if r < t1 then t1 = r end
        end
    end

    return t0 <= t1
end

EspState.SegmentOverlapsHud = function(x0, y0, x1, y1, pad)
    local count = EspState.HudRectCount
    if count <= 0 then
        return false
    end
    local p = pad or 0
    local minX = math.min(x0, x1) - p
    local maxX = math.max(x0, x1) + p
    local minY = math.min(y0, y1) - p
    local maxY = math.max(y0, y1) + p
    local rects = EspState.HudRects
    for i = 1, count do
        local r = rects[i]
        if minX < r.x2 and maxX > r.x1 and minY < r.y2 and maxY > r.y1 then
            if EspState.SegmentHitsRect(x0, y0, x1, y1, r.x1 - p, r.y1 - p, r.x2 + p, r.y2 + p) then
                return true
            end
        end
    end
    return false
end

EspState.SetLine = function(lineObj, isGui, x0, y0, x1, y1, color, thick, alpha)
    if not isGui then
        if EspState.HudRectCount > 0 and EspState.SegmentOverlapsHud(x0, y0, x1, y1, 1) then
            lineObj.Visible = false
            return
        end
        lineObj.From = Vector2.new(x0, y0)
        lineObj.To = Vector2.new(x1, y1)
        lineObj.Color = color
        lineObj.Thickness = thick
        lineObj.Transparency = alpha
        lineObj.Visible = true
        return
    end
    local ldx = x1 - x0
    local ldy = y1 - y0
    local dist = math.sqrt(ldx * ldx + ldy * ldy)
    lineObj.Position = UDim2.fromOffset(math.floor((x0 + x1) * 0.5 + 0.5), math.floor((y0 + y1) * 0.5 + 0.5))
    lineObj.Size = UDim2.fromOffset(math.max(1, math.floor(dist + 0.5)), math.max(1, math.floor(thick + 0.5)))
    lineObj.Rotation = math.deg(math.atan2(ldy, ldx))
    lineObj.BackgroundColor3 = color
    lineObj.BackgroundTransparency = 1 - alpha
    lineObj.Visible = true
end

local function makeProjector(camera, viewport)
    if not camera or not viewport or viewport.X <= 1 or viewport.Y <= 1 then
        return function()
            return Vector3.new(0, 0, -1), false
        end, 0
    end
    local px, py, pz, r00, r01, r02, r10, r11, r12, r20, r21, r22 = camera.CFrame:GetComponents()
    local vy = viewport.Y
    local halfFov = math.rad(math.clamp(camera.FieldOfView * 0.5, 0.5, 89.5))
    local f = (vy * 0.5) / math.tan(halfFov)
    local cx = viewport.X * 0.5
    local cy = vy * 0.5
    local vxMax, vyMax = viewport.X, vy

    return function(pos)
        local rx = pos.X - px
        local ry = pos.Y - py
        local rz = pos.Z - pz
        local depth = -(rx * r02 + ry * r12 + rz * r22)
        if depth <= 0.001 then
            local sx = cx + (rx * r00 + ry * r10 + rz * r20) * (f / math.max(math.abs(depth), 0.001))
            local sy = cy - (rx * r01 + ry * r11 + rz * r21) * (f / math.max(math.abs(depth), 0.001))
            return Vector3.new(sx, sy, depth), false
        end
        local inv = f / depth
        local sx = cx + (rx * r00 + ry * r10 + rz * r20) * inv
        local sy = cy - (rx * r01 + ry * r11 + rz * r21) * inv
        local onScreen = sx >= 0 and sx <= vxMax and sy >= 0 and sy <= vyMax
        return Vector3.new(sx, sy, depth), onScreen
    end, f
end

local function fovToPixels(camera, fovDegrees)
    local camFov = camera.FieldOfView
    if camFov <= 0 then
        return 0
    end
    local focalY = (camera.ViewportSize.Y * 0.5) / math.tan(math.rad(math.min(camFov * 0.5, 89.5)))
    return focalY * math.tan(math.rad(math.min(fovDegrees * 0.5, 89.5)))
end

local function getFlag(name, fallback)
    local val = Flags[name]
    if val == nil then
        return fallback
    end
    return val
end

local function getColorFlag(name, fallbackColor, fallbackAlpha)
    local data = Flags[name]
    if typeof(data) == "table" and data.Color then
        local alpha = data.Alpha ~= nil and data.Alpha or (fallbackAlpha or 0)
        return data.Color, math.clamp(1 - alpha, 0, 1)
    end
    return fallbackColor, fallbackAlpha ~= nil and math.clamp(1 - fallbackAlpha, 0, 1) or 1
end

local function newDrawing(kind, props)
    local obj = Drawing.new(kind)
    for k, v in pairs(props) do
        obj[k] = v
    end
    return obj
end

local function safeRemoveDrawing(obj)
    if obj then
        pcall(function()
            obj.Visible = false
            obj:Remove()
        end)
    end
end

local function safeDisconnect(conn)
    if conn and conn.Connected then
        conn:Disconnect()
    end
end

EspState.EnsureBoxGroup = function(d)
    if not d.Box then
        d.BoxOutline = newDrawing("Square", { Visible = false, Filled = false, Color = Color3.new(0, 0, 0), Thickness = 3, Transparency = 1, ZIndex = 6 })
        d.Box = newDrawing("Square", { Visible = false, Filled = false, Thickness = 1, Transparency = 1, ZIndex = 7 })
    end
end

EspState.EnsureBoxFill = function(d)
    if not d.BoxFill then
        d.BoxFill = newDrawing("Square", { Visible = false, Filled = true, Thickness = 0, Transparency = 0.15, ZIndex = 1 })
    end
end

EspState.EnsureCornerGroup = function(d)
    if not d.Corners then
        local corners = table.create(8)
        local cornerOutlines = table.create(8)
        -- Create outlines before fill segments so joints stay crisp
        for i = 1, 8 do
            cornerOutlines[i] = newDrawing("Square", { Visible = false, Filled = true, Color = Color3.new(0, 0, 0), Thickness = 0, Transparency = 1, ZIndex = 6 })
        end
        for i = 1, 8 do
            corners[i] = newDrawing("Square", { Visible = false, Filled = true, Color = Color3.new(1, 1, 1), Thickness = 0, Transparency = 1, ZIndex = 7 })
        end
        d.Corners = corners
        d.CornerOutlines = cornerOutlines
    end
end

EspState.Ensure3DGroup = function(d)
    if not d.Lines3D then
        local lines3D = table.create(12)
        for i = 1, 12 do
            lines3D[i] = newDrawing("Line", { Visible = false, Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 1, ZIndex = 5 })
        end
        d.Lines3D = lines3D
    end
end

EspState.EnsureHealthGroup = function(d)
    if not d.HealthFill then
        d.HealthOutline = newDrawing("Square", { Visible = false, Filled = true, Color = Color3.new(0, 0, 0), Thickness = 0, Transparency = 1, ZIndex = 8 })
        d.HealthFill = newDrawing("Square", { Visible = false, Filled = true, Thickness = 0, Transparency = 1, ZIndex = 9 })
    end
end

EspState.EnsureTextDrawings = function(d, key)
    if not d[key] then
        local cfg = { Visible = false, Center = (key ~= "FlagsLabel"), Outline = true, OutlineColor = Color3.new(0, 0, 0), Size = 10, Color = Color3.new(1, 1, 1), Transparency = 1, ZIndex = 15 }
        if key == "FlagsLabel" then
            cfg.Color = Color3.fromRGB(220, 220, 220)
            cfg.Size = 9
        elseif key == "DistLabel" then
            cfg.Color = Color3.fromRGB(185, 185, 185)
            cfg.Size = 9
        elseif key == "ArrowName" then
            cfg.Color = Color3.fromRGB(235, 235, 235)
            cfg.Size = 9
        elseif key == "ArrowDist" then
            cfg.Color = Color3.fromRGB(200, 200, 200)
            cfg.Size = 9
        end
        d[key] = newDrawing("Text", cfg)
    end
    return d[key]
end

EspState.EnsureSkeletonGroup = function(d)
    if not d.Skeleton then
        local skeleton = table.create(#R15_BONES)
        for i = 1, #R15_BONES do
            skeleton[i] = newDrawing("Line", { Visible = false, Color = Color3.new(1, 1, 1), Thickness = 1, Transparency = 1, ZIndex = 4 })
        end
        d.Skeleton = skeleton
    end
end

EspState.EnsureTracerGroup = function(d)
    if not d.Tracer then
        d.TracerOutline = newDrawing("Line", { Visible = false, Color = Color3.new(0, 0, 0), Thickness = 3, Transparency = 1, ZIndex = 2 })
        d.Tracer = newDrawing("Line", { Visible = false, Thickness = 1, Transparency = 1, ZIndex = 3 })
    end
end

EspState.EnsureHeadDotGroup = function(d)
    if not d.HeadDot then
        d.HeadDotOutline = newDrawing("Circle", { Visible = false, Filled = false, Color = Color3.new(0, 0, 0), Thickness = 2, NumSides = 18, Transparency = 1, ZIndex = 9 })
        d.HeadDot = newDrawing("Circle", { Visible = false, Filled = true, NumSides = 18, Transparency = 1, ZIndex = 10 })
    end
end

EspState.EnsureLookGroup = function(d)
    if not d.LookLine then
        d.LookLine = newDrawing("Line", { Visible = false, Thickness = 1, Transparency = 1, ZIndex = 4 })
    end
end

EspState.EnsureGuiEsp = function(entry)
    local textGui = ensureTextGui()
    local g = entry.GuiEsp
    if not g or not g.MainRoot or g.MainRoot.Parent ~= textGui or not g.ArrowRoot or g.ArrowRoot.Parent ~= textGui then
        if g then
            if g.MainRoot then pcall(function() g.MainRoot:Destroy() end) end
            if g.ArrowRoot then pcall(function() g.ArrowRoot:Destroy() end) end
        end
        local mainRoot = Instance.new("Frame")
        mainRoot.Name = "\0"
        mainRoot.Size = UDim2.fromScale(1, 1)
        mainRoot.BackgroundTransparency = 1
        mainRoot.BorderSizePixel = 0
        mainRoot.ZIndex = 1
        mainRoot.Visible = false
        mainRoot.Parent = textGui

        local arrowRoot = Instance.new("Frame")
        arrowRoot.Name = "\0"
        arrowRoot.Size = UDim2.fromScale(1, 1)
        arrowRoot.BackgroundTransparency = 1
        arrowRoot.BorderSizePixel = 0
        arrowRoot.ZIndex = 2
        arrowRoot.Visible = false
        arrowRoot.Parent = textGui

        g = {
            MainRoot = mainRoot,
            ArrowRoot = arrowRoot,
        }
        entry.GuiEsp = g
        entry.GuiBoxMode = "None"
    end
    return g
end

EspState.EnsureGuiBoxFill = function(g)
    if not g.BoxFill then
        local boxFill = Instance.new("Frame")
        boxFill.Name = "\0"
        boxFill.BorderSizePixel = 0
        boxFill.ZIndex = 1
        boxFill.Visible = false
        boxFill.Parent = g.MainRoot
        g.BoxFill = boxFill
    end
end

EspState.EnsureGuiBox = function(g)
    if not g.BoxBorder then
        local boxBorder = Instance.new("Frame")
        boxBorder.Name = "\0"
        boxBorder.BackgroundTransparency = 1
        boxBorder.BorderSizePixel = 0
        boxBorder.ZIndex = 2
        boxBorder.Visible = false
        boxBorder.Parent = g.MainRoot

        local boxOutStroke = Instance.new("UIStroke")
        boxOutStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        boxOutStroke.LineJoinMode = Enum.LineJoinMode.Miter
        boxOutStroke.Color = Color3.new(0, 0, 0)
        boxOutStroke.Thickness = 1
        boxOutStroke.Parent = boxBorder

        local boxInner = Instance.new("Frame")
        boxInner.Name = "\0"
        boxInner.BackgroundTransparency = 1
        boxInner.BorderSizePixel = 0
        boxInner.ZIndex = 2
        boxInner.Parent = boxBorder

        local boxStroke = Instance.new("UIStroke")
        boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        boxStroke.LineJoinMode = Enum.LineJoinMode.Miter
        boxStroke.Parent = boxInner

        local boxInnerOut = Instance.new("Frame")
        boxInnerOut.Name = "\0"
        boxInnerOut.BackgroundTransparency = 1
        boxInnerOut.BorderSizePixel = 0
        boxInnerOut.ZIndex = 2
        boxInnerOut.Parent = boxBorder

        local boxInnerOutStroke = Instance.new("UIStroke")
        boxInnerOutStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        boxInnerOutStroke.LineJoinMode = Enum.LineJoinMode.Miter
        boxInnerOutStroke.Color = Color3.new(0, 0, 0)
        boxInnerOutStroke.Thickness = 1
        boxInnerOutStroke.Parent = boxInnerOut

        g.BoxBorder = boxBorder
        g.BoxOutStroke = boxOutStroke
        g.BoxInner = boxInner
        g.BoxStroke = boxStroke
        g.BoxInnerOut = boxInnerOut
        g.BoxInnerOutStroke = boxInnerOutStroke
    end
end

EspState.EnsureGuiCorners = function(g)
    if not g.Corners then
        local corners = table.create(8)
        local outs = table.create(8)
        for i = 1, 8 do
            local out = Instance.new("Frame")
            out.Name = "\0"
            out.BorderSizePixel = 0
            out.BackgroundColor3 = Color3.new(0, 0, 0)
            out.ZIndex = 2
            out.Visible = false
            out.Parent = g.MainRoot
            outs[i] = out
        end
        for i = 1, 8 do
            local seg = Instance.new("Frame")
            seg.Name = "\0"
            seg.BorderSizePixel = 0
            seg.ZIndex = 3
            seg.Visible = false
            seg.Parent = g.MainRoot
            corners[i] = seg
        end
        g.CornerOuts = outs
        g.Corners = corners
    end
end

EspState.EnsureGui3D = function(g)
    if not g.Lines3D then
        local lines3D = table.create(12)
        for i = 1, 12 do
            local ln = Instance.new("Frame")
            ln.Name = "\0"
            ln.AnchorPoint = Vector2.new(0.5, 0.5)
            ln.BorderSizePixel = 0
            ln.ZIndex = 2
            ln.Visible = false
            ln.Parent = g.MainRoot
            lines3D[i] = ln
        end
        g.Lines3D = lines3D
    end
end

EspState.EnsureGuiHealth = function(g)
    if not g.HpBg then
        local hpBg = Instance.new("Frame")
        hpBg.Name = "\0"
        hpBg.BorderSizePixel = 0
        hpBg.BackgroundColor3 = Color3.new(0, 0, 0)
        hpBg.ZIndex = 3
        hpBg.Visible = false
        hpBg.Parent = g.MainRoot

        local hpFill = Instance.new("Frame")
        hpFill.Name = "\0"
        hpFill.BorderSizePixel = 0
        hpFill.ZIndex = 4
        hpFill.Parent = hpBg

        g.HpBg = hpBg
        g.HpFill = hpFill
    end
end

EspState.EnsureGuiSkeleton = function(g)
    if not g.Skeleton then
        local skel = table.create(#R15_BONES)
        for i = 1, #R15_BONES do
            local ln = Instance.new("Frame")
            ln.Name = "\0"
            ln.AnchorPoint = Vector2.new(0.5, 0.5)
            ln.BorderSizePixel = 0
            ln.ZIndex = 2
            ln.Visible = false
            ln.Parent = g.MainRoot
            skel[i] = ln
        end
        g.Skeleton = skel
    end
end

EspState.EnsureGuiTracer = function(g)
    if not g.Tracer then
        local trOut = Instance.new("Frame")
        trOut.Name = "\0"
        trOut.AnchorPoint = Vector2.new(0.5, 0.5)
        trOut.BorderSizePixel = 0
        trOut.BackgroundColor3 = Color3.new(0, 0, 0)
        trOut.ZIndex = 2
        trOut.Visible = false
        trOut.Parent = g.MainRoot

        local tr = Instance.new("Frame")
        tr.Name = "\0"
        tr.AnchorPoint = Vector2.new(0.5, 0.5)
        tr.BorderSizePixel = 0
        tr.ZIndex = 3
        tr.Visible = false
        tr.Parent = g.MainRoot

        g.TracerOutline = trOut
        g.Tracer = tr
    end
end

EspState.EnsureGuiHeadDot = function(g)
    if not g.HeadDot then
        local headDot = Instance.new("Frame")
        headDot.Name = "\0"
        headDot.AnchorPoint = Vector2.new(0.5, 0.5)
        headDot.BorderSizePixel = 0
        headDot.ZIndex = 3
        headDot.Visible = false
        headDot.Parent = g.MainRoot

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = headDot

        local stroke = Instance.new("UIStroke")
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Color = Color3.new(0, 0, 0)
        stroke.Thickness = 1
        stroke.Parent = headDot

        g.HeadDot = headDot
        g.HeadDotStroke = stroke
    end
end

EspState.EnsureGuiLook = function(g)
    if not g.LookLine then
        local ln = Instance.new("Frame")
        ln.Name = "\0"
        ln.AnchorPoint = Vector2.new(0.5, 0.5)
        ln.BorderSizePixel = 0
        ln.ZIndex = 2
        ln.Visible = false
        ln.Parent = g.MainRoot
        g.LookLine = ln
    end
end

EspState.EnsureGuiArrow = function(g)
    if not g.ArrowContainer then
        local container = Instance.new("Frame")
        container.Name = "\0"
        container.AnchorPoint = Vector2.new(0.5, 0.5)
        container.BackgroundTransparency = 1
        container.BorderSizePixel = 0
        container.ZIndex = 2
        container.Parent = g.ArrowRoot

        local outSlices = table.create(8)
        local fillSlices = table.create(8)
        for i = 1, 8 do
            local out = Instance.new("Frame")
            out.Name = "\0"
            out.BorderSizePixel = 0
            out.BackgroundColor3 = Color3.new(0, 0, 0)
            out.ZIndex = 1
            out.Parent = container
            outSlices[i] = out
        end
        for i = 1, 8 do
            local fill = Instance.new("Frame")
            fill.Name = "\0"
            fill.BorderSizePixel = 0
            fill.ZIndex = 2
            fill.Parent = container
            fillSlices[i] = fill
        end

        local hpBg = Instance.new("Frame")
        hpBg.Name = "\0"
        hpBg.BorderSizePixel = 0
        hpBg.BackgroundColor3 = Color3.new(0, 0, 0)
        hpBg.ZIndex = 3
        hpBg.Visible = false
        hpBg.Parent = g.ArrowRoot

        local hpFill = Instance.new("Frame")
        hpFill.Name = "\0"
        hpFill.BorderSizePixel = 0
        hpFill.ZIndex = 4
        hpFill.Parent = hpBg

        g.ArrowContainer = container
        g.ArrowOutSlices = outSlices
        g.ArrowFillSlices = fillSlices
        g.ArrowHealthBg = hpBg
        g.ArrowHealthFill = hpFill
        g.ArrowLastSize = nil
    end
end

EspState.DrawGuiCornerBox = function(g, bx, by, bw, bh, color, thickness, outlineEnabled, fadeAlpha, pct)
    local t = math.max(1, math.floor(thickness + 0.5))
    local trans = 1 - fadeAlpha
    local maxLenX = math.max(1, math.floor(bw * 0.5))
    local maxLenY = math.max(1, math.floor(bh * 0.5))
    local lx = math.min(maxLenX, math.max(math.min(maxLenX, 4), math.floor(bw * pct + 0.5)))
    local ly = math.min(maxLenY, math.max(math.min(maxLenY, 4), math.floor(bh * pct + 0.5)))
    local corners = g.Corners
    local outs = g.CornerOuts

    local function setRect(idx, rx, ry, rw, rh, ox, oy, ow, oh)
        local seg = corners[idx]
        local out = outs[idx]
        if rw <= 0 or rh <= 0 then
            seg.Visible = false
            out.Visible = false
            return
        end
        seg.Position = UDim2.fromOffset(rx, ry)
        seg.Size = UDim2.fromOffset(rw, rh)
        seg.BackgroundColor3 = color
        seg.BackgroundTransparency = trans
        seg.Visible = true

        if outlineEnabled then
            out.Position = UDim2.fromOffset(ox, oy)
            out.Size = UDim2.fromOffset(ow, oh)
            out.BackgroundTransparency = trans
            out.Visible = true
        else
            out.Visible = false
        end
    end

    local vLen = math.max(0, ly - t)
    setRect(1, bx, by, lx, t, bx - 1, by - 1, lx + 2, t + 2)
    setRect(2, bx, by + t, t, vLen, bx - 1, by + t + 1, t + 2, vLen)
    setRect(3, bx + bw - lx, by, lx, t, bx + bw - lx - 1, by - 1, lx + 2, t + 2)
    setRect(4, bx + bw - t, by + t, t, vLen, bx + bw - t - 1, by + t + 1, t + 2, vLen)
    setRect(5, bx, by + bh - t, lx, t, bx - 1, by + bh - t - 1, lx + 2, t + 2)
    setRect(6, bx, by + bh - ly, t, vLen, bx - 1, by + bh - ly - 1, t + 2, vLen)
    setRect(7, bx + bw - lx, by + bh - t, lx, t, bx + bw - lx - 1, by + bh - t - 1, lx + 2, t + 2)
    setRect(8, bx + bw - t, by + bh - ly, t, vLen, bx + bw - t - 1, by + bh - ly - 1, t + 2, vLen)
end

EspState.HideMainGuiLabels = function(entry)
    local gl = entry.GuiLabels
    if gl then
        if gl.Health and gl.Health.Visible then gl.Health.Visible = false end
        if gl.Name and gl.Name.Visible then gl.Name.Visible = false end
        if gl.Bottom and gl.Bottom.Visible then gl.Bottom.Visible = false end
        if gl.Dist and gl.Dist.Visible then gl.Dist.Visible = false end
        if gl.Flags and gl.Flags.Visible then gl.Flags.Visible = false end
    end
end

EspState.HideArrowGuiLabels = function(entry)
    local gl = entry.GuiLabels
    if gl then
        if gl.ArrowName and gl.ArrowName.Visible then gl.ArrowName.Visible = false end
        if gl.ArrowDist and gl.ArrowDist.Visible then gl.ArrowDist.Visible = false end
    end
end

EspState.HideGuiEsp = function(entry)
    entry.GuiBoxMode = "None"
    local g = entry.GuiEsp
    if g then
        if g.MainRoot and g.MainRoot.Visible then
            g.MainRoot.Visible = false
        end
        if g.ArrowRoot and g.ArrowRoot.Visible then
            g.ArrowRoot.Visible = false
        end
    end
    EspState.HideMainGuiLabels(entry)
    EspState.HideArrowGuiLabels(entry)
end

EspState.HideDrawingObjects = function(entry)
    entry.MainHidden = true
    entry.ArrowsHidden = true
    entry.BoxMode = "None"
    local d = entry.Drawings
    if not d then
        return
    end
    if d.BoxFill then d.BoxFill.Visible = false end
    if d.BoxOutline then d.BoxOutline.Visible = false end
    if d.Box then d.Box.Visible = false end
    if d.HealthOutline then d.HealthOutline.Visible = false end
    if d.HealthFill then d.HealthFill.Visible = false end
    if d.HealthText then d.HealthText.Visible = false end
    if d.NameLabel then d.NameLabel.Visible = false end
    if d.BottomLabel then d.BottomLabel.Visible = false end
    if d.DistLabel then d.DistLabel.Visible = false end
    if d.FlagsLabel then d.FlagsLabel.Visible = false end
    if d.TracerOutline then d.TracerOutline.Visible = false end
    if d.Tracer then d.Tracer.Visible = false end
    if d.HeadDotOutline then d.HeadDotOutline.Visible = false end
    if d.HeadDot then d.HeadDot.Visible = false end
    if d.LookLine then d.LookLine.Visible = false end
    if d.Arrow then d.Arrow.Visible = false end
    if d.ArrowOutline then d.ArrowOutline.Visible = false end
    if d.ArrowName then d.ArrowName.Visible = false end
    if d.ArrowDist then d.ArrowDist.Visible = false end
    if d.ArrowHealthBg then d.ArrowHealthBg.Visible = false end
    if d.ArrowHealthFill then d.ArrowHealthFill.Visible = false end
    if d.Corners then
        for i = 1, 8 do
            d.Corners[i].Visible = false
            d.CornerOutlines[i].Visible = false
        end
    end
    if d.Lines3D then
        for i = 1, 12 do
            d.Lines3D[i].Visible = false
        end
    end
    if d.Skeleton then
        for i = 1, #d.Skeleton do
            d.Skeleton[i].Visible = false
        end
    end
end

EspState.DestroyGuiEsp = function(entry)
    local g = entry.GuiEsp
    if g then
        if g.MainRoot then pcall(function() g.MainRoot:Destroy() end) end
        if g.ArrowRoot then pcall(function() g.ArrowRoot:Destroy() end) end
        entry.GuiEsp = nil
    end
    entry.GuiBoxMode = "None"
end

EspState.SyncGuiBoxMode = function(entry, g, targetMode)
    if targetMode ~= "Full" and g.BoxBorder and g.BoxBorder.Visible then
        g.BoxBorder.Visible = false
    end
    if targetMode ~= "Corners" and g.Corners then
        for i = 1, 8 do
            if g.Corners[i].Visible then g.Corners[i].Visible = false end
            if g.CornerOuts[i].Visible then g.CornerOuts[i].Visible = false end
        end
    end
    if targetMode ~= "3D" and g.Lines3D then
        for i = 1, 12 do
            if g.Lines3D[i].Visible then g.Lines3D[i].Visible = false end
        end
    end
    entry.GuiBoxMode = targetMode
end

EspState.RenderGuiBox = function(entry, g, bx, by, bw, bh, boxColor, fadeAlpha, cfg, allow3D)
    local trans = 1 - fadeAlpha
    local t = math.max(1, math.floor(cfg.boxThickness + 0.5))

    if cfg.espBoxFill then
        EspState.EnsureGuiBoxFill(g)
        local fillInset = (cfg.espBox and cfg.boxStyle ~= "3D") and t or 0
        g.BoxFill.Position = UDim2.fromOffset(bx + fillInset, by + fillInset)
        g.BoxFill.Size = UDim2.fromOffset(math.max(1, bw - 2 * fillInset), math.max(1, bh - 2 * fillInset))
        g.BoxFill.BackgroundColor3 = cfg.boxFillColor
        g.BoxFill.BackgroundTransparency = 1 - cfg.boxFillAlpha * fadeAlpha
        g.BoxFill.Visible = true
    elseif g.BoxFill and g.BoxFill.Visible then
        g.BoxFill.Visible = false
    end

    local targetMode = (cfg.espBox and (allow3D or cfg.boxStyle ~= "3D")) and cfg.boxStyle or "None"
    EspState.SyncGuiBoxMode(entry, g, targetMode)

    if targetMode == "Full" then
        EspState.EnsureGuiBox(g)
        g.BoxBorder.Position = UDim2.fromOffset(bx, by)
        g.BoxBorder.Size = UDim2.fromOffset(bw, bh)
        g.BoxOutStroke.Enabled = cfg.outlineEnabled
        g.BoxOutStroke.Transparency = trans
        g.BoxInner.Position = UDim2.fromOffset(t, t)
        g.BoxInner.Size = UDim2.fromOffset(math.max(1, bw - 2 * t), math.max(1, bh - 2 * t))
        g.BoxStroke.Color = boxColor
        g.BoxStroke.Thickness = t
        g.BoxStroke.Transparency = trans
        g.BoxInnerOut.Position = UDim2.fromOffset(t + 1, t + 1)
        g.BoxInnerOut.Size = UDim2.fromOffset(math.max(1, bw - 2 * t - 2), math.max(1, bh - 2 * t - 2))
        g.BoxInnerOutStroke.Transparency = trans
        g.BoxInnerOut.Visible = cfg.outlineEnabled and bw > (2 * t + 2) and bh > (2 * t + 2)
        g.BoxBorder.Visible = true
    elseif targetMode == "Corners" then
        EspState.EnsureGuiCorners(g)
        EspState.DrawGuiCornerBox(g, bx, by, bw, bh, boxColor, cfg.boxThickness, cfg.outlineEnabled, fadeAlpha, cfg.cornerPct)
    end
end

EspState.RenderGuiFrozen = function(entry, bx, by, bw, bh, fadeAlpha, cfg)
    local g = EspState.EnsureGuiEsp(entry)
    g.MainRoot.Visible = true
    EspState.HideMainGuiLabels(entry)
    EspState.RenderGuiBox(entry, g, bx, by, bw, bh, cfg.visColor, fadeAlpha, cfg, false)

    if g.HpBg and g.HpBg.Visible then g.HpBg.Visible = false end
    if g.HeadDot and g.HeadDot.Visible then g.HeadDot.Visible = false end
    if g.LookLine and g.LookLine.Visible then g.LookLine.Visible = false end
    if g.Tracer and g.Tracer.Visible then
        g.Tracer.Visible = false
        g.TracerOutline.Visible = false
    end
    if g.Skeleton then
        for i = 1, #g.Skeleton do
            if g.Skeleton[i].Visible then g.Skeleton[i].Visible = false end
        end
    end
end

EspState.RenderGuiMain = function(entry, character, cache, head, bx, by, bw, bh, fillH, fillW, activeBoxColor, hpColor, fadeAlpha, cfg)
    local g = EspState.EnsureGuiEsp(entry)
    g.MainRoot.Visible = true
    local c = EspState.Cam
    local trans = 1 - fadeAlpha
    EspState.RenderGuiBox(entry, g, bx, by, bw, bh, activeBoxColor, fadeAlpha, cfg, true)

    if cfg.espHealthBar then
        EspState.EnsureGuiHealth(g)
        local barW = cfg.barW
        if cfg.healthSide == "Left" then
            local barX = bx - 3 - barW
            g.HpBg.Position = UDim2.fromOffset(barX - 1, by - 1)
            g.HpBg.Size = UDim2.fromOffset(barW + 2, bh + 2)
            g.HpFill.Position = UDim2.fromOffset(1, 1 + (bh - fillH))
            g.HpFill.Size = UDim2.fromOffset(barW, fillH)
        elseif cfg.healthSide == "Right" then
            local barX = bx + bw + 3
            g.HpBg.Position = UDim2.fromOffset(barX - 1, by - 1)
            g.HpBg.Size = UDim2.fromOffset(barW + 2, bh + 2)
            g.HpFill.Position = UDim2.fromOffset(1, 1 + (bh - fillH))
            g.HpFill.Size = UDim2.fromOffset(barW, fillH)
        else
            local barY = by + bh + 3
            g.HpBg.Position = UDim2.fromOffset(bx - 1, barY - 1)
            g.HpBg.Size = UDim2.fromOffset(bw + 2, barW + 2)
            g.HpFill.Position = UDim2.fromOffset(1, 1)
            g.HpFill.Size = UDim2.fromOffset(fillW, barW)
        end
        g.HpBg.BackgroundTransparency = trans
        g.HpFill.BackgroundColor3 = hpColor
        g.HpFill.BackgroundTransparency = trans
        g.HpBg.Visible = true
        g.HpFill.Visible = true
    elseif g.HpBg and g.HpBg.Visible then
        g.HpBg.Visible = false
    end

    if cfg.espSkeleton and cache.Bones then
        EspState.EnsureGuiSkeleton(g)
        local skel = g.Skeleton
        local bones = cache.Bones
        local b0 = cache.BoneParts0
        local b1 = cache.BoneParts1
        for i = 1, #skel do
            local pair = bones[i]
            local p0 = pair and b0[i]
            local p1 = pair and b1[i]
            if p0 and p1 and p0.Parent == character and p1.Parent == character then
                local w0 = EspState.BoneWorldPos(p0, pair[3])
                local w1 = EspState.BoneWorldPos(p1, pair[4])
                local ok, sx0, sy0, sx1, sy1 = EspState.ProjectSegment(w0, w1)
                if ok then
                    EspState.SetLine(skel[i], true, sx0, sy0, sx1, sy1, cfg.skelColor, 1, fadeAlpha)
                else
                    skel[i].Visible = false
                end
            else
                skel[i].Visible = false
            end
        end
    elseif g.Skeleton then
        for i = 1, #g.Skeleton do
            if g.Skeleton[i].Visible then
                g.Skeleton[i].Visible = false
            end
        end
    end

    if cfg.espHeadDot and head and head.Parent == character then
        EspState.EnsureGuiHeadDot(g)
        local hPos = head.Position
        local hdx, hdy, hdz = hPos.X - c.px, hPos.Y - c.py, hPos.Z - c.pz
        local hz = -(hdx * c.r02 + hdy * c.r12 + hdz * c.r22)
        if hz > 0.1 then
            local invH = c.focalY / hz
            local hsx = math.floor(c.halfVpX + (hdx * c.r00 + hdy * c.r10 + hdz * c.r20) * invH + 0.5)
            local hsy = math.floor(c.halfVpY - (hdx * c.r01 + hdy * c.r11 + hdz * c.r21) * invH + 0.5)
            if hsx >= -10 and hsx <= c.vpX + 10 and hsy >= -10 and hsy <= c.vpY + 10 then
                local r = math.clamp(math.floor(head.Size.Y * invH * 0.22 + 0.5), 2, 6)
                g.HeadDot.Position = UDim2.fromOffset(hsx, hsy)
                g.HeadDot.Size = UDim2.fromOffset(r * 2, r * 2)
                g.HeadDot.BackgroundColor3 = cfg.dotColor
                g.HeadDot.BackgroundTransparency = trans
                g.HeadDotStroke.Transparency = trans
                g.HeadDot.Visible = true
            else
                g.HeadDot.Visible = false
            end
        else
            g.HeadDot.Visible = false
        end
    elseif g.HeadDot and g.HeadDot.Visible then
        g.HeadDot.Visible = false
    end

    if cfg.espLookLine and head and head.Parent == character then
        EspState.EnsureGuiLook(g)
        local hPos = head.Position
        local ok, sx0, sy0, sx1, sy1 = EspState.ProjectSegment(hPos, hPos + head.CFrame.LookVector * 8)
        if ok then
            EspState.SetLine(g.LookLine, true, sx0, sy0, sx1, sy1, cfg.lookColor, 1, fadeAlpha)
        else
            g.LookLine.Visible = false
        end
    elseif g.LookLine and g.LookLine.Visible then
        g.LookLine.Visible = false
    end

    if cfg.espTracers then
        EspState.EnsureGuiTracer(g)
        local trOrigin = cfg.tracerOrigin
        local destX, destY = bx + math.floor(bw * 0.5), by + bh
        local okTr, tx0, ty0, tx1, ty1 = EspState.ClipScreenSegment(trOrigin.X, trOrigin.Y, destX, destY, 0, 0, c.vpX, c.vpY)
        if okTr then
            local tc = cfg.hasTracerColor and cfg.tracerColor or activeBoxColor
            EspState.SetLine(g.Tracer, true, tx0, ty0, tx1, ty1, tc, 1, fadeAlpha)
            if cfg.outlineEnabled then
                EspState.SetLine(g.TracerOutline, true, tx0, ty0, tx1, ty1, Color3.new(0, 0, 0), 3, 0.6 * fadeAlpha)
            else
                g.TracerOutline.Visible = false
            end
        else
            g.Tracer.Visible = false
            g.TracerOutline.Visible = false
        end
    elseif g.Tracer and g.Tracer.Visible then
        g.Tracer.Visible = false
        g.TracerOutline.Visible = false
    end
end

EspState.EnsureArrowGroup = function(d)
    if not d.Arrow then
        d.ArrowOutline = newDrawing("Triangle", { Visible = false, Filled = false, Color = Color3.new(0, 0, 0), Thickness = 2, Transparency = 1, ZIndex = 10 })
        d.Arrow = newDrawing("Triangle", { Visible = false, Filled = true, Transparency = 1, ZIndex = 11 })
        d.ArrowHealthBg = newDrawing("Square", { Visible = false, Filled = true, Color = Color3.new(0, 0, 0), Thickness = 0, Transparency = 1, ZIndex = 11 })
        d.ArrowHealthFill = newDrawing("Square", { Visible = false, Filled = true, Thickness = 0, Transparency = 1, ZIndex = 12 })
    end
end

local function createEntry(player)
    EspState.NextJitter = (EspState.NextJitter + 1) % 3
    local entry = {
        Player = player,
        SmoothHealth = 1,
        FadeAlpha = 0,
        ArrowFade = 0,
        FrozenBox = nil,
        Highlight = nil,
        HighlightState = nil,
        Adorns = {},
        AdornState = {},
        Drawings = hasDrawing and {} or nil,
        GuiLabels = nil,
        GuiState = nil,
        GuiEsp = nil,
        GuiBoxMode = "None",
        MainHidden = true,
        ArrowsHidden = true,
        BoxMode = "None",
        LastVisCheck = 0,
        ForceVisCheck = true,
        CachedVisible = true,
        VisJitter = EspState.NextJitter,
        ChamScore = math.huge,
        ChamChar = nil,
        ChamFade = 0,
        PlayerConns = {},
        Cache = {
            Character = nil,
            Humanoid = nil,
            Root = nil,
            Head = nil,
            Tool = nil,
            BodyParts = {},
            Bones = nil,
            BoneParts0 = {},
            BoneParts1 = {},
            Dirty = true,
            Conns = {},
        },
    }
    return entry
end

local function hideDrawings(entry)
    entry.GuiBoxMode = "None"
    if entry.GuiEsp and entry.GuiEsp.MainRoot and entry.GuiEsp.MainRoot.Visible then
        entry.GuiEsp.MainRoot.Visible = false
    end
    EspState.HideMainGuiLabels(entry)
    if not entry.MainHidden then
        entry.MainHidden = true
        entry.BoxMode = "None"
        local d = entry.Drawings
        if d then
            if d.BoxFill then d.BoxFill.Visible = false end
            if d.BoxOutline then d.BoxOutline.Visible = false end
            if d.Box then d.Box.Visible = false end
            if d.HealthOutline then d.HealthOutline.Visible = false end
            if d.HealthFill then d.HealthFill.Visible = false end
            if d.HealthText then d.HealthText.Visible = false end
            if d.NameLabel then d.NameLabel.Visible = false end
            if d.BottomLabel then d.BottomLabel.Visible = false end
            if d.DistLabel then d.DistLabel.Visible = false end
            if d.FlagsLabel then d.FlagsLabel.Visible = false end
            if d.TracerOutline then d.TracerOutline.Visible = false end
            if d.Tracer then d.Tracer.Visible = false end
            if d.HeadDotOutline then d.HeadDotOutline.Visible = false end
            if d.HeadDot then d.HeadDot.Visible = false end
            if d.LookLine then d.LookLine.Visible = false end
            if d.Corners then
                for i = 1, 8 do
                    d.Corners[i].Visible = false
                    d.CornerOutlines[i].Visible = false
                end
            end
            if d.Lines3D then
                for i = 1, 12 do
                    d.Lines3D[i].Visible = false
                end
            end
            if d.Skeleton then
                for i = 1, #d.Skeleton do
                    d.Skeleton[i].Visible = false
                end
            end
        end
    end
end

local function removeHighlight(entry)
    if entry.Highlight then
        pcall(function()
            entry.Highlight:Destroy()
        end)
        entry.Highlight = nil
    end
    entry.HighlightState = nil
end

local function hideArrows(entry)
    if entry.GuiEsp and entry.GuiEsp.ArrowRoot and entry.GuiEsp.ArrowRoot.Visible then
        entry.GuiEsp.ArrowRoot.Visible = false
    end
    EspState.HideArrowGuiLabels(entry)
    if entry.ArrowsHidden then
        return
    end
    entry.ArrowsHidden = true
    local d = entry.Drawings
    if not d then
        return
    end
    if d.Arrow then d.Arrow.Visible = false end
    if d.ArrowOutline then d.ArrowOutline.Visible = false end
    if d.ArrowName then d.ArrowName.Visible = false end
    if d.ArrowDist then d.ArrowDist.Visible = false end
    if d.ArrowHealthBg then d.ArrowHealthBg.Visible = false end
    if d.ArrowHealthFill then d.ArrowHealthFill.Visible = false end
end

local function removeAdorns(entry)
    for part, adorn in pairs(entry.Adorns) do
        pcall(function()
            adorn:Destroy()
        end)
        entry.Adorns[part] = nil
        entry.AdornState[adorn] = nil
    end
end

EspState.ClearCharacterCache = function(entry)
    local cache = entry.Cache
    if cache then
        for i = #cache.Conns, 1, -1 do
            safeDisconnect(cache.Conns[i])
            cache.Conns[i] = nil
        end
        cache.Character = nil
        cache.Humanoid = nil
        cache.Root = nil
        cache.Head = nil
        cache.Tool = nil
        cache.Bones = nil
        table.clear(cache.BodyParts)
        table.clear(cache.BoneParts0)
        table.clear(cache.BoneParts1)
        cache.Dirty = true
    end
end

local function releasePlayer(player)
    local entry = EspState.Entries[player]
    if not entry then
        return
    end
    EspState.Entries[player] = nil
    for i = #entry.PlayerConns, 1, -1 do
        safeDisconnect(entry.PlayerConns[i])
        entry.PlayerConns[i] = nil
    end
    EspState.ClearCharacterCache(entry)
    removeHighlight(entry)
    removeAdorns(entry)
    EspState.DestroyGuiEsp(entry)

    local gl = entry.GuiLabels
    if gl then
        for _, obj in pairs(gl) do
            if typeof(obj) == "Instance" then
                pcall(function() obj:Destroy() end)
            end
        end
        entry.GuiLabels = nil
    end

    local d = entry.Drawings
    if d then
        safeRemoveDrawing(d.BoxFill)
        safeRemoveDrawing(d.BoxOutline)
        safeRemoveDrawing(d.Box)
        safeRemoveDrawing(d.HealthOutline)
        safeRemoveDrawing(d.HealthFill)
        safeRemoveDrawing(d.HealthText)
        safeRemoveDrawing(d.NameLabel)
        safeRemoveDrawing(d.BottomLabel)
        safeRemoveDrawing(d.DistLabel)
        safeRemoveDrawing(d.FlagsLabel)
        safeRemoveDrawing(d.TracerOutline)
        safeRemoveDrawing(d.Tracer)
        safeRemoveDrawing(d.HeadDotOutline)
        safeRemoveDrawing(d.HeadDot)
        safeRemoveDrawing(d.LookLine)
        safeRemoveDrawing(d.ArrowOutline)
        safeRemoveDrawing(d.Arrow)
        safeRemoveDrawing(d.ArrowName)
        safeRemoveDrawing(d.ArrowDist)
        safeRemoveDrawing(d.ArrowHealthBg)
        safeRemoveDrawing(d.ArrowHealthFill)
        if d.Corners then
            for i = 1, 8 do
                safeRemoveDrawing(d.Corners[i])
                safeRemoveDrawing(d.CornerOutlines[i])
            end
        end
        if d.Lines3D then
            for i = 1, 12 do
                safeRemoveDrawing(d.Lines3D[i])
            end
        end
        if d.Skeleton then
            for i = 1, #d.Skeleton do
                safeRemoveDrawing(d.Skeleton[i])
            end
        end
    end
end

local function registerPlayer(player)
    if player == LocalPlayer or EspState.Entries[player] then
        return
    end
    local entry = createEntry(player)
    EspState.Entries[player] = entry
    table.insert(entry.PlayerConns, Library:Connect(player.CharacterAdded, function()
        EspState.ClearCharacterCache(entry)
        entry.ForceVisCheck = true
        entry.FrozenBox = nil
        entry.SmoothHealth = 1
        entry.FadeAlpha = 0
    end))
    table.insert(entry.PlayerConns, Library:Connect(player.CharacterRemoving, function(char)
        if entry.Cache.Character == char then
            EspState.ClearCharacterCache(entry)
        end
        removeAdorns(entry)
        if not getFlag("ESPDeathFade", true) or not getFlag("ESPEnabled", true) then
            removeHighlight(entry)
            hideDrawings(entry)
            hideArrows(entry)
        end
    end))
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function isCharacterVisible(camera, character, targetPart, fallbackPart)
    if not getFlag("ESPVisibleCheck", true) then
        return true
    end
    local rp = EspState.RayParams
    local exclude = EspState.ExcludeList
    exclude[1] = character
    exclude[2] = (LocalPlayer and LocalPlayer.Character) or nil
    exclude[3] = nil
    rp.FilterDescendantsInstances = exclude

    local origin = camera.CFrame.Position
    for attempt = 1, 2 do
        local checkPart = (attempt == 1) and targetPart or fallbackPart
        if not checkPart then
            break
        end
        local direction = checkPart.Position - origin
        local result = Workspace:Raycast(origin, direction, rp)
        if result == nil then
            exclude[3] = nil
            return true
        end
        if result.Instance and result.Instance.Transparency >= 0.9 then
            exclude[3] = result.Instance
            rp.FilterDescendantsInstances = exclude
            local result2 = Workspace:Raycast(origin, direction, rp)
            exclude[3] = nil
            rp.FilterDescendantsInstances = exclude
            if result2 == nil then
                return true
            end
        end
    end
    return false
end

local function getHealthColor(ratio)
    if ratio ~= ratio then
        ratio = 0
    end
    ratio = math.clamp(ratio, 0, 1)
    if ratio > 0.5 then
        return Color3.fromRGB(235, 200, 65):Lerp(Color3.fromRGB(115, 220, 100), (ratio - 0.5) * 2)
    end
    return Color3.fromRGB(215, 50, 50):Lerp(Color3.fromRGB(235, 200, 65), ratio * 2)
end

local BODY_PART_NAMES = {
    ["Head"] = true,
    ["Torso"] = true,
    ["UpperTorso"] = true,
    ["LowerTorso"] = true,
    ["Left Arm"] = true,
    ["Right Arm"] = true,
    ["Left Leg"] = true,
    ["Right Leg"] = true,
    ["LeftUpperArm"] = true,
    ["LeftLowerArm"] = true,
    ["LeftHand"] = true,
    ["RightUpperArm"] = true,
    ["RightLowerArm"] = true,
    ["RightHand"] = true,
    ["LeftUpperLeg"] = true,
    ["LeftLowerLeg"] = true,
    ["LeftFoot"] = true,
    ["RightUpperLeg"] = true,
    ["RightLowerLeg"] = true,
    ["RightFoot"] = true,
}

EspState.RefreshCharacterCache = function(entry, character)
    local cache = entry.Cache
    if cache.Character ~= character then
        EspState.ClearCharacterCache(entry)
        cache.Character = character
        table.insert(cache.Conns, Library:Connect(character.ChildAdded, function(child)
            if child:IsA("Tool") then
                cache.Tool = child
            elseif child:IsA("Humanoid") or child:IsA("BasePart") then
                cache.Dirty = true
            end
        end))
        table.insert(cache.Conns, Library:Connect(character.ChildRemoved, function(child)
            if child == cache.Tool then
                cache.Tool = character:FindFirstChildOfClass("Tool")
            elseif child:IsA("Humanoid") or child:IsA("BasePart") then
                cache.Dirty = true
            end
        end))
        cache.Dirty = true
    end

    if not cache.Dirty and cache.Root and cache.Root.Parent == character and cache.Humanoid and cache.Humanoid.Parent == character then
        return cache
    end

    cache.Dirty = false
    cache.Humanoid = character:FindFirstChildOfClass("Humanoid")
    cache.Head = nil
    cache.Tool = nil
    table.clear(cache.BodyParts)

    local hrp = nil
    local torsoFallback = nil
    local children = character:GetChildren()
    for _, child in ipairs(children) do
        if child:IsA("BasePart") then
            local nm = child.Name
            if nm == "HumanoidRootPart" then
                hrp = child
            elseif nm == "Torso" or nm == "UpperTorso" then
                torsoFallback = torsoFallback or child
            elseif nm == "Head" then
                cache.Head = child
            end
            if BODY_PART_NAMES[nm] then
                local s = child.Size
                if not (child.Transparency >= 0.99 and math.max(s.X, s.Y, s.Z) > 8) then
                    table.insert(cache.BodyParts, child)
                end
            end
        elseif child:IsA("Tool") then
            cache.Tool = child
        end
    end

    if #cache.BodyParts == 0 then
        for _, child in ipairs(children) do
            if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" and child.Transparency < 1 then
                local s = child.Size
                if math.max(s.X, s.Y, s.Z) <= 12 then
                    table.insert(cache.BodyParts, child)
                end
            end
        end
    end

    local humRoot = cache.Humanoid and cache.Humanoid.RootPart
    cache.Root = (humRoot and humRoot.Parent == character and humRoot) or hrp or character.PrimaryPart or torsoFallback or cache.Head

    if cache.Humanoid then
        local bones = (cache.Humanoid.RigType == Enum.HumanoidRigType.R15) and R15_BONES or R6_BONES
        cache.Bones = bones
        table.clear(cache.BoneParts0)
        table.clear(cache.BoneParts1)
        for i = 1, #bones do
            local pair = bones[i]
            local p0 = character:FindFirstChild(pair[1])
            local p1 = character:FindFirstChild(pair[2])
            if p0 and p1 and p0:IsA("BasePart") and p1:IsA("BasePart") then
                cache.BoneParts0[i] = p0
                cache.BoneParts1[i] = p1
            end
        end
    else
        cache.Bones = nil
        table.clear(cache.BoneParts0)
        table.clear(cache.BoneParts1)
    end

    return cache
end

EspState.BoneWorldPos = function(part, yFrac)
    if not yFrac or yFrac == 0 then
        return part.Position
    end
    return part.Position + part.CFrame.UpVector * (part.Size.Y * yFrac)
end

EspState.ClipScreenSegment = function(sx0, sy0, sx1, sy1, minX, minY, maxX, maxY)
    local dx = sx1 - sx0
    local dy = sy1 - sy0
    local t0, t1 = 0, 1
    local p, q, r

    p = -dx; q = sx0 - minX
    if p == 0 then
        if q < 0 then return false, 0, 0, 0, 0 end
    else
        r = q / p
        if p < 0 then
            if r > t1 then return false, 0, 0, 0, 0 end
            if r > t0 then t0 = r end
        else
            if r < t0 then return false, 0, 0, 0, 0 end
            if r < t1 then t1 = r end
        end
    end

    p = dx; q = maxX - sx0
    if p == 0 then
        if q < 0 then return false, 0, 0, 0, 0 end
    else
        r = q / p
        if p < 0 then
            if r > t1 then return false, 0, 0, 0, 0 end
            if r > t0 then t0 = r end
        else
            if r < t0 then return false, 0, 0, 0, 0 end
            if r < t1 then t1 = r end
        end
    end

    p = -dy; q = sy0 - minY
    if p == 0 then
        if q < 0 then return false, 0, 0, 0, 0 end
    else
        r = q / p
        if p < 0 then
            if r > t1 then return false, 0, 0, 0, 0 end
            if r > t0 then t0 = r end
        else
            if r < t0 then return false, 0, 0, 0, 0 end
            if r < t1 then t1 = r end
        end
    end

    p = dy; q = maxY - sy0
    if p == 0 then
        if q < 0 then return false, 0, 0, 0, 0 end
    else
        r = q / p
        if p < 0 then
            if r > t1 then return false, 0, 0, 0, 0 end
            if r > t0 then t0 = r end
        else
            if r < t0 then return false, 0, 0, 0, 0 end
            if r < t1 then t1 = r end
        end
    end

    return true, math.floor(sx0 + t0 * dx + 0.5), math.floor(sy0 + t0 * dy + 0.5), math.floor(sx0 + t1 * dx + 0.5), math.floor(sy0 + t1 * dy + 0.5)
end

EspState.ProjectCameraSegment = function(x0, y0, z0, x1, y1, z1)
    local c = EspState.Cam
    local nearZ = 0.1
    if z0 < nearZ and z1 < nearZ then
        return false, 0, 0, 0, 0
    end
    if z0 < nearZ then
        local t = (nearZ - z0) / (z1 - z0)
        x0 = x0 + (x1 - x0) * t
        y0 = y0 + (y1 - y0) * t
        z0 = nearZ
    elseif z1 < nearZ then
        local t = (nearZ - z1) / (z0 - z1)
        x1 = x1 + (x0 - x1) * t
        y1 = y1 + (y0 - y1) * t
        z1 = nearZ
    end

    local inv0 = c.focalY / z0
    local inv1 = c.focalY / z1
    local sx0 = c.halfVpX + x0 * inv0
    local sy0 = c.halfVpY - y0 * inv0
    local sx1 = c.halfVpX + x1 * inv1
    local sy1 = c.halfVpY - y1 * inv1

    return EspState.ClipScreenSegment(sx0, sy0, sx1, sy1, 0, 0, c.vpX, c.vpY)
end

EspState.ProjectSegment = function(p0, p1)
    local c = EspState.Cam
    local dx0, dy0, dz0 = p0.X - c.px, p0.Y - c.py, p0.Z - c.pz
    local x0 = dx0 * c.r00 + dy0 * c.r10 + dz0 * c.r20
    local y0 = dx0 * c.r01 + dy0 * c.r11 + dz0 * c.r21
    local z0 = -(dx0 * c.r02 + dy0 * c.r12 + dz0 * c.r22)

    local dx1, dy1, dz1 = p1.X - c.px, p1.Y - c.py, p1.Z - c.pz
    local x1 = dx1 * c.r00 + dy1 * c.r10 + dz1 * c.r20
    local y1 = dx1 * c.r01 + dy1 * c.r11 + dz1 * c.r21
    local z1 = -(dx1 * c.r02 + dy1 * c.r12 + dz1 * c.r22)

    return EspState.ProjectCameraSegment(x0, y0, z0, x1, y1, z1)
end

EspState.ProjectCharacter = function(cache, character, root, need3D, lines3D, boxColor, boxThick, fadeAlpha, isGui3D)
    local c = EspState.Cam
    local f = c.focalY
    local halfX, halfY = c.halfVpX, c.halfVpY
    local vpX, vpY = c.vpX, c.vpY
    local nearZ = 0.1

    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local anyInFront = false

    local rMinX, rMinY, rMinZ = math.huge, math.huge, math.huge
    local rMaxX, rMaxY, rMaxZ = -math.huge, -math.huge, -math.huge
    local rootCF = need3D and root and root.CFrame or nil

    local sxArr, syArr, szArr = EspState.ScratchX, EspState.ScratchY, EspState.ScratchZ
    local parts = cache.BodyParts
    local partCount = #parts

    if partCount > 0 then
        for pIdx = 1, partCount do
            local child = parts[pIdx]
            if not child or not child.Parent then
                continue
            end
            local pSize = child.Size
            if pSize.X <= 0.001 and pSize.Y <= 0.001 and pSize.Z <= 0.001 then
                continue
            end
            local pCF = child.CFrame
            local hx, hy, hz = pSize.X * 0.5, pSize.Y * 0.5, pSize.Z * 0.5
            local px, py, pz, m00, m01, m02, m10, m11, m12, m20, m21, m22 = pCF:GetComponents()

            local dx, dy, dz = px - c.px, py - c.py, pz - c.pz
            local cX = dx * c.r00 + dy * c.r10 + dz * c.r20
            local cY = dx * c.r01 + dy * c.r11 + dz * c.r21
            local cZ = -(dx * c.r02 + dy * c.r12 + dz * c.r22)

            local wx0, wy0, wz0 = m00 * hx, m10 * hx, m20 * hx
            local wx1, wy1, wz1 = m01 * hy, m11 * hy, m21 * hy
            local wx2, wy2, wz2 = m02 * hz, m12 * hz, m22 * hz

            local axX = wx0 * c.r00 + wy0 * c.r10 + wz0 * c.r20
            local axY = wx0 * c.r01 + wy0 * c.r11 + wz0 * c.r21
            local axZ = -(wx0 * c.r02 + wy0 * c.r12 + wz0 * c.r22)

            local ayX = wx1 * c.r00 + wy1 * c.r10 + wz1 * c.r20
            local ayY = wx1 * c.r01 + wy1 * c.r11 + wz1 * c.r21
            local ayZ = -(wx1 * c.r02 + wy1 * c.r12 + wz1 * c.r22)

            local azX = wx2 * c.r00 + wy2 * c.r10 + wz2 * c.r20
            local azY = wx2 * c.r01 + wy2 * c.r11 + wz2 * c.r21
            local azZ = -(wx2 * c.r02 + wy2 * c.r12 + wz2 * c.r22)

            local maxAbsZ = math.abs(axZ) + math.abs(ayZ) + math.abs(azZ)
            if cZ + maxAbsZ > nearZ then
                anyInFront = true
                if cZ - maxAbsZ >= nearZ then
                    for s1 = -1, 1, 2 do
                        local x1 = cX + s1 * axX
                        local y1 = cY + s1 * axY
                        local z1 = cZ + s1 * axZ
                        for s2 = -1, 1, 2 do
                            local x2 = x1 + s2 * ayX
                            local y2 = y1 + s2 * ayY
                            local z2 = z1 + s2 * ayZ
                            for s3 = -1, 1, 2 do
                                local inv = f / (z2 + s3 * azZ)
                                local px2 = halfX + (x2 + s3 * azX) * inv
                                local py2 = halfY - (y2 + s3 * azY) * inv
                                if px2 < minX then minX = px2 end
                                if py2 < minY then minY = py2 end
                                if px2 > maxX then maxX = px2 end
                                if py2 > maxY then maxY = py2 end
                            end
                        end
                    end
                else
                    local idx = 1
                    for s3 = -1, 1, 2 do
                        for s2 = -1, 1, 2 do
                            for s1 = -1, 1, 2 do
                                sxArr[idx] = cX + s1 * axX + s2 * ayX + s3 * azX
                                syArr[idx] = cY + s1 * axY + s2 * ayY + s3 * azY
                                szArr[idx] = cZ + s1 * axZ + s2 * ayZ + s3 * azZ
                                idx = idx + 1
                            end
                        end
                    end
                    for e = 1, 12 do
                        local edge = BOX_3D_EDGES[e]
                        local ia, ib = edge[1], edge[2]
                        local xa, ya, za = sxArr[ia], syArr[ia], szArr[ia]
                        local xb, yb, zb = sxArr[ib], syArr[ib], szArr[ib]
                        if za >= nearZ or zb >= nearZ then
                            if za < nearZ then
                                local t = (nearZ - za) / (zb - za)
                                xa, ya, za = xa + (xb - xa) * t, ya + (yb - ya) * t, nearZ
                            elseif zb < nearZ then
                                local t = (nearZ - zb) / (za - zb)
                                xb, yb, zb = xb + (xa - xb) * t, yb + (ya - yb) * t, nearZ
                            end
                            local invA = f / za
                            local pax, pay = halfX + xa * invA, halfY - ya * invA
                            local invB = f / zb
                            local pbx, pby = halfX + xb * invB, halfY - yb * invB
                            if pax < minX then minX = pax end
                            if pay < minY then minY = pay end
                            if pax > maxX then maxX = pax end
                            if pay > maxY then maxY = pay end
                            if pbx < minX then minX = pbx end
                            if pby < minY then minY = pby end
                            if pbx > maxX then maxX = pbx end
                            if pby > maxY then maxY = pby end
                        end
                    end
                end
            end

            if rootCF then
                local cr = rootCF:PointToObjectSpace(pCF.Position)
                local arX = rootCF:VectorToObjectSpace(pCF.RightVector * hx)
                local arY = rootCF:VectorToObjectSpace(pCF.UpVector * hy)
                local arZ = rootCF:VectorToObjectSpace(pCF.LookVector * hz)
                local ex = math.abs(arX.X) + math.abs(arY.X) + math.abs(arZ.X)
                local ey = math.abs(arX.Y) + math.abs(arY.Y) + math.abs(arZ.Y)
                local ez = math.abs(arX.Z) + math.abs(arY.Z) + math.abs(arZ.Z)
                if cr.X - ex < rMinX then rMinX = cr.X - ex end
                if cr.Y - ey < rMinY then rMinY = cr.Y - ey end
                if cr.Z - ez < rMinZ then rMinZ = cr.Z - ez end
                if cr.X + ex > rMaxX then rMaxX = cr.X + ex end
                if cr.Y + ey > rMaxY then rMaxY = cr.Y + ey end
                if cr.Z + ez > rMaxZ then rMaxZ = cr.Z + ez end
            end
        end
    else
        local cf, size = character:GetBoundingBox()
        local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
        local px, py, pz, m00, m01, m02, m10, m11, m12, m20, m21, m22 = cf:GetComponents()
        local dx, dy, dz = px - c.px, py - c.py, pz - c.pz
        local cX = dx * c.r00 + dy * c.r10 + dz * c.r20
        local cY = dx * c.r01 + dy * c.r11 + dz * c.r21
        local cZ = -(dx * c.r02 + dy * c.r12 + dz * c.r22)
        local wx0, wy0, wz0 = m00 * hx, m10 * hx, m20 * hx
        local wx1, wy1, wz1 = m01 * hy, m11 * hy, m21 * hy
        local wx2, wy2, wz2 = m02 * hz, m12 * hz, m22 * hz
        local axX = wx0 * c.r00 + wy0 * c.r10 + wz0 * c.r20
        local axY = wx0 * c.r01 + wy0 * c.r11 + wz0 * c.r21
        local axZ = -(wx0 * c.r02 + wy0 * c.r12 + wz0 * c.r22)
        local ayX = wx1 * c.r00 + wy1 * c.r10 + wz1 * c.r20
        local ayY = wx1 * c.r01 + wy1 * c.r11 + wz1 * c.r21
        local ayZ = -(wx1 * c.r02 + wy1 * c.r12 + wz1 * c.r22)
        local azX = wx2 * c.r00 + wy2 * c.r10 + wz2 * c.r20
        local azY = wx2 * c.r01 + wy2 * c.r11 + wz2 * c.r21
        local azZ = -(wx2 * c.r02 + wy2 * c.r12 + wz2 * c.r22)
        local idx = 1
        for s3 = -1, 1, 2 do
            for s2 = -1, 1, 2 do
                for s1 = -1, 1, 2 do
                    sxArr[idx] = cX + s1 * axX + s2 * ayX + s3 * azX
                    syArr[idx] = cY + s1 * axY + s2 * ayY + s3 * azY
                    szArr[idx] = cZ + s1 * axZ + s2 * ayZ + s3 * azZ
                    idx = idx + 1
                end
            end
        end
        for e = 1, 12 do
            local edge = BOX_3D_EDGES[e]
            local ia, ib = edge[1], edge[2]
            local xa, ya, za = sxArr[ia], syArr[ia], szArr[ia]
            local xb, yb, zb = sxArr[ib], syArr[ib], szArr[ib]
            if za >= nearZ or zb >= nearZ then
                anyInFront = true
                if za < nearZ then
                    local t = (nearZ - za) / (zb - za)
                    xa, ya, za = xa + (xb - xa) * t, ya + (yb - ya) * t, nearZ
                elseif zb < nearZ then
                    local t = (nearZ - zb) / (za - zb)
                    xb, yb, zb = xb + (xa - xb) * t, yb + (ya - yb) * t, nearZ
                end
                local invA = f / za
                local pax, pay = halfX + xa * invA, halfY - ya * invA
                local invB = f / zb
                local pbx, pby = halfX + xb * invB, halfY - yb * invB
                if pax < minX then minX = pax end
                if pay < minY then minY = pay end
                if pax > maxX then maxX = pax end
                if pay > maxY then maxY = pay end
                if pbx < minX then minX = pbx end
                if pby < minY then minY = pby end
                if pbx > maxX then maxX = pbx end
                if pby > maxY then maxY = pby end
                if need3D and lines3D then
                    local ok3D, l0x, l0y, l1x, l1y = EspState.ProjectCameraSegment(sxArr[ia], syArr[ia], szArr[ia], sxArr[ib], syArr[ib], szArr[ib])
                    if ok3D then
                        EspState.SetLine(lines3D[e], isGui3D, l0x, l0y, l1x, l1y, boxColor, boxThick, fadeAlpha)
                    else
                        lines3D[e].Visible = false
                    end
                end
            elseif need3D and lines3D then
                lines3D[e].Visible = false
            end
        end
        rootCF = nil
    end

    if not anyInFront or maxX < 0 or minX > vpX or maxY < 0 or minY > vpY then
        return nil
    end

    if need3D and lines3D and partCount > 0 then
        if rootCF and rMinX < rMaxX then
            local centerLocal = Vector3.new((rMinX + rMaxX) * 0.5, (rMinY + rMaxY) * 0.5, (rMinZ + rMaxZ) * 0.5)
            local boxCF = rootCF * CFrame.new(centerLocal)
            local hx, hy, hz = (rMaxX - rMinX) * 0.5, (rMaxY - rMinY) * 0.5, (rMaxZ - rMinZ) * 0.5
            local px, py, pz, m00, m01, m02, m10, m11, m12, m20, m21, m22 = boxCF:GetComponents()
            local dx, dy, dz = px - c.px, py - c.py, pz - c.pz
            local cX = dx * c.r00 + dy * c.r10 + dz * c.r20
            local cY = dx * c.r01 + dy * c.r11 + dz * c.r21
            local cZ = -(dx * c.r02 + dy * c.r12 + dz * c.r22)
            local wx0, wy0, wz0 = m00 * hx, m10 * hx, m20 * hx
            local wx1, wy1, wz1 = m01 * hy, m11 * hy, m21 * hy
            local wx2, wy2, wz2 = m02 * hz, m12 * hz, m22 * hz
            local axX = wx0 * c.r00 + wy0 * c.r10 + wz0 * c.r20
            local axY = wx0 * c.r01 + wy0 * c.r11 + wz0 * c.r21
            local axZ = -(wx0 * c.r02 + wy0 * c.r12 + wz0 * c.r22)
            local ayX = wx1 * c.r00 + wy1 * c.r10 + wz1 * c.r20
            local ayY = wx1 * c.r01 + wy1 * c.r11 + wz1 * c.r21
            local ayZ = -(wx1 * c.r02 + wy1 * c.r12 + wz1 * c.r22)
            local azX = wx2 * c.r00 + wy2 * c.r10 + wz2 * c.r20
            local azY = wx2 * c.r01 + wy2 * c.r11 + wz2 * c.r21
            local azZ = -(wx2 * c.r02 + wy2 * c.r12 + wz2 * c.r22)

            local bxArr, byArr, bzArr = EspState.Scratch3DX, EspState.Scratch3DY, EspState.Scratch3DZ
            local idx = 1
            for s3 = -1, 1, 2 do
                for s2 = -1, 1, 2 do
                    for s1 = -1, 1, 2 do
                        bxArr[idx] = cX + s1 * axX + s2 * ayX + s3 * azX
                        byArr[idx] = cY + s1 * axY + s2 * ayY + s3 * azY
                        bzArr[idx] = cZ + s1 * axZ + s2 * ayZ + s3 * azZ
                        idx = idx + 1
                    end
                end
            end
            for e = 1, 12 do
                local edge = BOX_3D_EDGES[e]
                local ia, ib = edge[1], edge[2]
                local ok3D, l0x, l0y, l1x, l1y = EspState.ProjectCameraSegment(bxArr[ia], byArr[ia], bzArr[ia], bxArr[ib], byArr[ib], bzArr[ib])
                if ok3D then
                    EspState.SetLine(lines3D[e], isGui3D, l0x, l0y, l1x, l1y, boxColor, boxThick, fadeAlpha)
                else
                    lines3D[e].Visible = false
                end
            end
        else
            for e = 1, 12 do
                lines3D[e].Visible = false
            end
        end
    end

    minX = math.clamp(minX, -vpX * 0.25, vpX * 1.25)
    maxX = math.clamp(maxX, -vpX * 0.25, vpX * 1.25)
    minY = math.clamp(minY, -vpY * 0.25, vpY * 1.25)
    maxY = math.clamp(maxY, -vpY * 0.25, vpY * 1.25)

    local pad = 2
    local bx = math.floor(minX - pad + 0.5)
    local by = math.floor(minY - pad + 0.5)
    local bw = math.max(2, math.floor(maxX + pad + 0.5) - bx)
    local bh = math.max(2, math.floor(maxY + pad + 0.5) - by)
    return bx, by, bw, bh
end

EspState.ProjectPreview3D = function(vm, pCam, szX, szY, lines3D, boxCol, boxThick)
    local root = vm and (vm:FindFirstChild("HumanoidRootPart") or vm.PrimaryPart or vm:FindFirstChild("Torso") or vm:FindFirstChild("UpperTorso")) or nil
    if not vm or not pCam or not root or not lines3D then
        return false
    end
    local rootCF = root.CFrame
    local rMinX, rMinY, rMinZ = math.huge, math.huge, math.huge
    local rMaxX, rMaxY, rMaxZ = -math.huge, -math.huge, -math.huge
    local count = 0
    for _, child in ipairs(vm:GetChildren()) do
        if child:IsA("BasePart") and BODY_PART_NAMES[child.Name] then
            local pSize = child.Size
            if not (child.Transparency >= 0.99 and math.max(pSize.X, pSize.Y, pSize.Z) > 8) and pSize.Magnitude > 0.001 then
                count = count + 1
                local pCF = child.CFrame
                local hx, hy, hz = pSize.X * 0.5, pSize.Y * 0.5, pSize.Z * 0.5
                local cr = rootCF:PointToObjectSpace(pCF.Position)
                local arX = rootCF:VectorToObjectSpace(pCF.RightVector * hx)
                local arY = rootCF:VectorToObjectSpace(pCF.UpVector * hy)
                local arZ = rootCF:VectorToObjectSpace(pCF.LookVector * hz)
                local ex = math.abs(arX.X) + math.abs(arY.X) + math.abs(arZ.X)
                local ey = math.abs(arX.Y) + math.abs(arY.Y) + math.abs(arZ.Y)
                local ez = math.abs(arX.Z) + math.abs(arY.Z) + math.abs(arZ.Z)
                if cr.X - ex < rMinX then rMinX = cr.X - ex end
                if cr.Y - ey < rMinY then rMinY = cr.Y - ey end
                if cr.Z - ez < rMinZ then rMinZ = cr.Z - ez end
                if cr.X + ex > rMaxX then rMaxX = cr.X + ex end
                if cr.Y + ey > rMaxY then rMaxY = cr.Y + ey end
                if cr.Z + ez > rMaxZ then rMaxZ = cr.Z + ez end
            end
        end
    end
    if count == 0 or rMinX >= rMaxX then
        return false
    end

    local cpx, cpy, cpz, cr00, cr01, cr02, cr10, cr11, cr12, cr20, cr21, cr22 = pCam.CFrame:GetComponents()
    local halfFov = math.rad(math.clamp(pCam.FieldOfView * 0.5, 0.5, 89.5))
    local halfVpX, halfVpY = szX * 0.5, szY * 0.5
    local f = halfVpY / math.tan(halfFov)
    local nearZ = 0.1

    local centerLocal = Vector3.new((rMinX + rMaxX) * 0.5, (rMinY + rMaxY) * 0.5, (rMinZ + rMaxZ) * 0.5)
    local boxCF = rootCF * CFrame.new(centerLocal)
    local hx, hy, hz = (rMaxX - rMinX) * 0.5, (rMaxY - rMinY) * 0.5, (rMaxZ - rMinZ) * 0.5
    local px, py, pz, m00, m01, m02, m10, m11, m12, m20, m21, m22 = boxCF:GetComponents()
    local dx, dy, dz = px - cpx, py - cpy, pz - cpz
    local cX = dx * cr00 + dy * cr10 + dz * cr20
    local cY = dx * cr01 + dy * cr11 + dz * cr21
    local cZ = -(dx * cr02 + dy * cr12 + dz * cr22)
    local wx0, wy0, wz0 = m00 * hx, m10 * hx, m20 * hx
    local wx1, wy1, wz1 = m01 * hy, m11 * hy, m21 * hy
    local wx2, wy2, wz2 = m02 * hz, m12 * hz, m22 * hz
    local axX = wx0 * cr00 + wy0 * cr10 + wz0 * cr20
    local axY = wx0 * cr01 + wy0 * cr11 + wz0 * cr21
    local axZ = -(wx0 * cr02 + wy0 * cr12 + wz0 * cr22)
    local ayX = wx1 * cr00 + wy1 * cr10 + wz1 * cr20
    local ayY = wx1 * cr01 + wy1 * cr11 + wz1 * cr21
    local ayZ = -(wx1 * cr02 + wy1 * cr12 + wz1 * cr22)
    local azX = wx2 * cr00 + wy2 * cr10 + wz2 * cr20
    local azY = wx2 * cr01 + wy2 * cr11 + wz2 * cr21
    local azZ = -(wx2 * cr02 + wy2 * cr12 + wz2 * cr22)

    local bxArr, byArr, bzArr = EspState.Scratch3DX, EspState.Scratch3DY, EspState.Scratch3DZ
    local idx = 1
    for s3 = -1, 1, 2 do
        for s2 = -1, 1, 2 do
            for s1 = -1, 1, 2 do
                bxArr[idx] = cX + s1 * axX + s2 * ayX + s3 * azX
                byArr[idx] = cY + s1 * axY + s2 * ayY + s3 * azY
                bzArr[idx] = cZ + s1 * axZ + s2 * ayZ + s3 * azZ
                idx = idx + 1
            end
        end
    end

    local t = math.max(1, math.floor(boxThick + 0.5))
    for e = 1, 12 do
        local edge = BOX_3D_EDGES[e]
        local ia, ib = edge[1], edge[2]
        local xa, ya, za = bxArr[ia], byArr[ia], bzArr[ia]
        local xb, yb, zb = bxArr[ib], byArr[ib], bzArr[ib]
        local ln = lines3D[e]
        if za >= nearZ or zb >= nearZ then
            if za < nearZ then
                local frac = (nearZ - za) / (zb - za)
                xa, ya, za = xa + (xb - xa) * frac, ya + (yb - ya) * frac, nearZ
            elseif zb < nearZ then
                local frac = (nearZ - zb) / (za - zb)
                xb, yb, zb = xb + (xa - xb) * frac, yb + (ya - yb) * frac, nearZ
            end
            local invA = f / za
            local invB = f / zb
            local ok3D, sx0, sy0, sx1, sy1 = EspState.ClipScreenSegment(
                halfVpX + xa * invA, halfVpY - ya * invA,
                halfVpX + xb * invB, halfVpY - yb * invB,
                0, 0, szX, szY
            )
            if ok3D then
                local ldx = sx1 - sx0
                local ldy = sy1 - sy0
                local dist = math.sqrt(ldx * ldx + ldy * ldy)
                ln.Position = UDim2.fromOffset(math.floor((sx0 + sx1) * 0.5 + 0.5), math.floor((sy0 + sy1) * 0.5 + 0.5))
                ln.Size = UDim2.fromOffset(math.max(1, math.floor(dist + 0.5)), t)
                ln.Rotation = math.deg(math.atan2(ldy, ldx))
                ln.BackgroundColor3 = boxCol
                ln.Visible = true
            else
                ln.Visible = false
            end
        else
            ln.Visible = false
        end
    end
    return true
end

local function projectCorners(character, project, rootCF)
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    local anyVisible = false
    local anyInFront = false

    local rMinX, rMinY, rMinZ = math.huge, math.huge, math.huge
    local rMaxX, rMaxY, rMaxZ = -math.huge, -math.huge, -math.huge
    local partCount = 0

    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("BasePart") and BODY_PART_NAMES[child.Name] then
            local pSize = child.Size
            if (child.Transparency >= 0.99 and math.max(pSize.X, pSize.Y, pSize.Z) > 8) or pSize.Magnitude <= 0.001 then
                continue
            end
            partCount = partCount + 1
            local pCF = child.CFrame
            for i = 1, 8 do
                local worldCorner = pCF:PointToWorldSpace(BOX_CORNERS[i] * pSize)
                local sp, onScreen = project(worldCorner)
                if sp.Z > 0.001 then
                    anyInFront = true
                    if onScreen then
                        anyVisible = true
                    end
                    if sp.X < minX then minX = sp.X end
                    if sp.Y < minY then minY = sp.Y end
                    if sp.X > maxX then maxX = sp.X end
                    if sp.Y > maxY then maxY = sp.Y end
                end

                if rootCF then
                    local localCorner = rootCF:PointToObjectSpace(worldCorner)
                    if localCorner.X < rMinX then rMinX = localCorner.X end
                    if localCorner.Y < rMinY then rMinY = localCorner.Y end
                    if localCorner.Z < rMinZ then rMinZ = localCorner.Z end
                    if localCorner.X > rMaxX then rMaxX = localCorner.X end
                    if localCorner.Y > rMaxY then rMaxY = localCorner.Y end
                    if localCorner.Z > rMaxZ then rMaxZ = localCorner.Z end
                end
            end
        end
    end

    if partCount == 0 then
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" and child.Transparency < 1 then
                local pSize = child.Size
                if math.max(pSize.X, pSize.Y, pSize.Z) <= 12 and pSize.Magnitude > 0.001 then
                    partCount = partCount + 1
                    local pCF = child.CFrame
                    for i = 1, 8 do
                        local sp, onScreen = project(pCF:PointToWorldSpace(BOX_CORNERS[i] * pSize))
                        if sp.Z > 0.001 then
                            anyInFront = true
                            if onScreen then
                                anyVisible = true
                            end
                            if sp.X < minX then minX = sp.X end
                            if sp.Y < minY then minY = sp.Y end
                            if sp.X > maxX then maxX = sp.X end
                            if sp.Y > maxY then maxY = sp.Y end
                        end
                    end
                end
            end
        end
    end

    if partCount == 0 then
        local cf, size = character:GetBoundingBox()
        local screenPts = {}
        for i = 1, 8 do
            local sp, onScreen = project(cf:PointToWorldSpace(BOX_CORNERS[i] * size))
            if sp.Z > 0.001 then
                anyInFront = true
                if onScreen then
                    anyVisible = true
                end
                screenPts[i] = Vector2.new(sp.X, sp.Y)
                if sp.X < minX then minX = sp.X end
                if sp.Y < minY then minY = sp.Y end
                if sp.X > maxX then maxX = sp.X end
                if sp.Y > maxY then maxY = sp.Y end
            else
                screenPts = nil
            end
        end
        if not anyInFront or not anyVisible then
            return nil
        end
        local pad = 2
        local bx = math.floor(minX - pad + 0.5)
        local by = math.floor(minY - pad + 0.5)
        local bw = math.max(2, math.floor(maxX + pad + 0.5) - bx)
        local bh = math.max(2, math.floor(maxY + pad + 0.5) - by)
        return bx, by, bw, bh, screenPts
    end

    if not anyInFront or not anyVisible then
        return nil
    end

    local screenPts = nil
    if rootCF then
        local centerLocal = Vector3.new((rMinX + rMaxX) * 0.5, (rMinY + rMaxY) * 0.5, (rMinZ + rMaxZ) * 0.5)
        local sizeLocal = Vector3.new(rMaxX - rMinX, rMaxY - rMinY, rMaxZ - rMinZ)
        local boxCF = rootCF * CFrame.new(centerLocal)
        screenPts = {}
        for i = 1, 8 do
            local sp = project(boxCF:PointToWorldSpace(BOX_CORNERS[i] * sizeLocal))
            if sp.Z <= 0.001 then
                screenPts = nil
                break
            end
            screenPts[i] = Vector2.new(sp.X, sp.Y)
        end
    end

    local pad = 2
    local bx = math.floor(minX - pad + 0.5)
    local by = math.floor(minY - pad + 0.5)
    local bw = math.max(2, math.floor(maxX + pad + 0.5) - bx)
    local bh = math.max(2, math.floor(maxY + pad + 0.5) - by)

    return bx, by, bw, bh, screenPts
end

EspState.SetCornerSegment = function(d, idx, rx, ry, rw, rh, ox, oy, ow, oh, color, outlineEnabled, fadeAlpha)
    local seg = d.Corners[idx]
    local out = d.CornerOutlines[idx]
    if rw <= 0 or rh <= 0 or (EspState.HudRectCount > 0 and EspState.RectOverlapsHud(ox, oy, ow, oh, 0)) then
        seg.Visible = false
        out.Visible = false
        return
    end
    seg.Position = Vector2.new(rx, ry)
    seg.Size = Vector2.new(rw, rh)
    seg.Color = color
    seg.Transparency = fadeAlpha
    seg.Visible = true

    if outlineEnabled then
        out.Position = Vector2.new(ox, oy)
        out.Size = Vector2.new(ow, oh)
        out.Transparency = fadeAlpha
        out.Visible = true
    else
        out.Visible = false
    end
end

local function drawCornerBox(d, x, y, w, h, color, thickness, outlineEnabled, fadeAlpha, pct)
    local bx = math.floor(x + 0.5)
    local by = math.floor(y + 0.5)
    local bw = math.max(2, math.floor(x + w + 0.5) - bx)
    local bh = math.max(2, math.floor(y + h + 0.5) - by)
    local t = math.max(1, math.floor(thickness + 0.5))

    local maxLenX = math.max(1, math.floor(bw * 0.5))
    local maxLenY = math.max(1, math.floor(bh * 0.5))
    local lx = math.min(maxLenX, math.max(math.min(maxLenX, 4), math.floor(bw * pct + 0.5)))
    local ly = math.min(maxLenY, math.max(math.min(maxLenY, 4), math.floor(bh * pct + 0.5)))
    local vLen = math.max(0, ly - t)

    local setSeg = EspState.SetCornerSegment
    -- Top-Left
    setSeg(d, 1, bx, by, lx, t, bx - 1, by - 1, lx + 2, t + 2, color, outlineEnabled, fadeAlpha)
    setSeg(d, 2, bx, by + t, t, vLen, bx - 1, by + t + 1, t + 2, vLen, color, outlineEnabled, fadeAlpha)
    -- Top-Right
    setSeg(d, 3, bx + bw - lx, by, lx, t, bx + bw - lx - 1, by - 1, lx + 2, t + 2, color, outlineEnabled, fadeAlpha)
    setSeg(d, 4, bx + bw - t, by + t, t, vLen, bx + bw - t - 1, by + t + 1, t + 2, vLen, color, outlineEnabled, fadeAlpha)
    -- Bottom-Left
    setSeg(d, 5, bx, by + bh - t, lx, t, bx - 1, by + bh - t - 1, lx + 2, t + 2, color, outlineEnabled, fadeAlpha)
    setSeg(d, 6, bx, by + bh - ly, t, vLen, bx - 1, by + bh - ly - 1, t + 2, vLen, color, outlineEnabled, fadeAlpha)
    -- Bottom-Right
    setSeg(d, 7, bx + bw - lx, by + bh - t, lx, t, bx + bw - lx - 1, by + bh - t - 1, lx + 2, t + 2, color, outlineEnabled, fadeAlpha)
    setSeg(d, 8, bx + bw - t, by + bh - ly, t, vLen, bx + bw - t - 1, by + bh - ly - 1, t + 2, vLen, color, outlineEnabled, fadeAlpha)
end

local function drawOffscreenArrow(entry, d, camera, worldPos, color, player, distance, hpRatio, hpColor, fadeAlpha, arrowCfg)
    if arrowCfg.MaxDist > 0 and distance > arrowCfg.MaxDist then
        hideArrows(entry)
        return
    end
    local useGui = EspState.UseGuiLayer
    if not useGui and not d then
        return
    end

    if not useGui then
        EspState.EnsureArrowGroup(d)
    end
    entry.ArrowsHidden = false

    local vp = camera.ViewportSize
    local centerX, centerY = vp.X * 0.5, vp.Y * 0.5
    local localPos = camera.CFrame:PointToObjectSpace(worldPos)
    local size = arrowCfg.Size
    local maxRadius = math.max(32, math.min(vp.X, vp.Y) * 0.5 - size - 24)
    local radius = math.min(arrowCfg.Radius, maxRadius)

    local len = math.sqrt(localPos.X * localPos.X + localPos.Y * localPos.Y)
    local dirX, dirY
    if len > 1e-5 then
        dirX = localPos.X / len
        dirY = -localPos.Y / len
    else
        dirX, dirY = 0, 1
    end

    local perpX, perpY = -dirY, dirX
    local tipX = math.floor(centerX + dirX * radius + 0.5)
    local tipY = math.floor(centerY + dirY * radius + 0.5)
    local baseX = centerX + dirX * (radius - size)
    local baseY = centerY + dirY * (radius - size)
    local halfBase = size * 0.45
    local leftX = math.floor(baseX + perpX * halfBase + 0.5)
    local leftY = math.floor(baseY + perpY * halfBase + 0.5)
    local rightX = math.floor(baseX - perpX * halfBase + 0.5)
    local rightY = math.floor(baseY - perpY * halfBase + 0.5)

    local triMinX = math.min(tipX, leftX, rightX)
    local triMaxX = math.max(tipX, leftX, rightX)
    local triMinY = math.min(tipY, leftY, rightY)
    local triMaxY = math.max(tipY, leftY, rightY)

    local g = nil
    if useGui then
        if d then
            if d.Arrow then d.Arrow.Visible = false end
            if d.ArrowOutline then d.ArrowOutline.Visible = false end
            if d.ArrowHealthBg then d.ArrowHealthBg.Visible = false end
            if d.ArrowHealthFill then d.ArrowHealthFill.Visible = false end
            if d.ArrowName then d.ArrowName.Visible = false end
            if d.ArrowDist then d.ArrowDist.Visible = false end
        end
        g = EspState.EnsureGuiEsp(entry)
        EspState.EnsureGuiArrow(g)
        g.ArrowRoot.Visible = true
        local arrowW = math.max(4, math.floor(size + 0.5))
        local arrowH = math.max(4, math.floor(size * 0.9 + 0.5))
        local container = g.ArrowContainer
        if g.ArrowLastSize ~= arrowW then
            g.ArrowLastSize = arrowW
            container.Size = UDim2.fromOffset(arrowW, arrowH)
            local outSlices = g.ArrowOutSlices
            local fillSlices = g.ArrowFillSlices
            for i = 1, 8 do
                local f0 = (i - 1) / 8
                local f1 = i / 8
                local sx = math.floor(f0 * arrowW)
                local sw = math.max(1, math.floor(f1 * arrowW) - sx)
                local sh = math.max(1, math.floor(arrowH * (1 - f0 * 0.88) + 0.5))
                local sy = math.floor((arrowH - sh) * 0.5)
                local fill = fillSlices[i]
                fill.Position = UDim2.fromOffset(sx, sy)
                fill.Size = UDim2.fromOffset(sw, sh)
                local ox = (i == 1) and (sx - 1) or sx
                local ow = sw + ((i == 1) and 1 or 0) + ((i == 8) and 1 or 0)
                local out = outSlices[i]
                out.Position = UDim2.fromOffset(ox, sy - 1)
                out.Size = UDim2.fromOffset(ow, sh + 2)
            end
        end
        container.Position = UDim2.fromOffset(
            math.floor(baseX + dirX * (size * 0.5) + 0.5),
            math.floor(baseY + dirY * (size * 0.5) + 0.5)
        )
        container.Rotation = math.deg(math.atan2(dirY, dirX))
        local trans = 1 - fadeAlpha
        local outSlices = g.ArrowOutSlices
        local fillSlices = g.ArrowFillSlices
        for i = 1, 8 do
            fillSlices[i].BackgroundColor3 = color
            fillSlices[i].BackgroundTransparency = trans
            outSlices[i].BackgroundTransparency = trans
        end
    else
        if entry.GuiEsp and entry.GuiEsp.ArrowRoot and entry.GuiEsp.ArrowRoot.Visible then
            entry.GuiEsp.ArrowRoot.Visible = false
        end
        if EspState.HudRectCount > 0 and EspState.RectOverlapsHud(triMinX, triMinY, triMaxX - triMinX, triMaxY - triMinY, 2) then
            d.Arrow.Visible = false
            d.ArrowOutline.Visible = false
        else
            local tip = Vector2.new(tipX, tipY)
            local left = Vector2.new(leftX, leftY)
            local right = Vector2.new(rightX, rightY)

            d.Arrow.PointA = tip
            d.Arrow.PointB = left
            d.Arrow.PointC = right
            d.Arrow.Color = color
            d.Arrow.Transparency = fadeAlpha
            d.Arrow.Visible = true

            d.ArrowOutline.PointA = tip
            d.ArrowOutline.PointB = left
            d.ArrowOutline.PointC = right
            d.ArrowOutline.Transparency = fadeAlpha
            d.ArrowOutline.Visible = true
        end
    end

    local display = arrowCfg.ShowName and ((arrowCfg.NameMode == "DisplayName" and player.DisplayName ~= "") and player.DisplayName or player.Name) or nil
    local distStr = arrowCfg.ShowDist and string.format("%dm", math.floor(distance + 0.5)) or nil
    local distFontSize = math.max(7, arrowCfg.InfoSize - 1)

    local nameW, nameH = 0, 0
    local nameDraw = nil
    if display then
        nameDraw = d and EspState.EnsureTextDrawings(d, "ArrowName") or nil
        nameW, nameH = EspState.MeasureEspText(entry, "ArrowName", nameDraw, display, arrowCfg.InfoSize, arrowCfg.InfoFont)
    else
        if d and d.ArrowName then d.ArrowName.Visible = false end
        EspState.HideGuiLabel(entry, "ArrowName")
    end

    local distW, distH = 0, 0
    local distDraw = nil
    if distStr then
        distDraw = d and EspState.EnsureTextDrawings(d, "ArrowDist") or nil
        distW, distH = EspState.MeasureEspText(entry, "ArrowDist", distDraw, distStr, distFontSize, arrowCfg.InfoFont)
    else
        if d and d.ArrowDist then d.ArrowDist.Visible = false end
        EspState.HideGuiLabel(entry, "ArrowDist")
    end

    if not display and not distStr and not arrowCfg.ShowHealth then
        if useGui and g then
            g.ArrowHealthBg.Visible = false
        elseif d then
            d.ArrowHealthBg.Visible = false
            d.ArrowHealthFill.Visible = false
        end
        return
    end

    local textW = math.max(nameW, distW)
    local textH = 0
    if display and distStr then
        textH = nameH + 2 + distH
    elseif display then
        textH = nameH
    elseif distStr then
        textH = distH
    end

    local barW = 2
    local barH = arrowCfg.ShowHealth and math.clamp(math.floor(math.max(size, textH) + 0.5), 12, 28) or 0
    local barBlockW = arrowCfg.ShowHealth and (barW + 2) or 0
    local barGap = (arrowCfg.ShowHealth and textW > 0) and 4 or 0
    local blockW = barBlockW + barGap + textW
    local blockH = math.max(barH + (arrowCfg.ShowHealth and 2 or 0), textH)

    local triCx = (triMinX + triMaxX) * 0.5
    local triCy = (triMinY + triMaxY) * 0.5
    local triHalfW = (triMaxX - triMinX) * 0.5 + 2
    local triHalfH = (triMaxY - triMinY) * 0.5 + 2

    -- Offset label/health block outside arrow bounds
    local ux, uy = -dirX, -dirY
    local gap = 5
    local reqX = (math.abs(ux) > 1e-4) and ((triHalfW + blockW * 0.5 + gap) / math.abs(ux)) or math.huge
    local reqY = (math.abs(uy) > 1e-4) and ((triHalfH + blockH * 0.5 + gap) / math.abs(uy)) or math.huge
    local sepDist = math.min(reqX, reqY)
    local blockCx = math.floor(triCx + ux * sepDist + 0.5)
    local blockCy = math.floor(triCy + uy * sepDist + 0.5)

    local blockLeft = math.floor(blockCx - blockW * 0.5 + 0.5)
    local textCx = math.floor(blockLeft + barBlockW + barGap + textW * 0.5 + 0.5)
    local textTopY = math.floor(blockCy - textH * 0.5 + 0.5)

    if display then
        renderEspText(
            entry, "ArrowName", nameDraw,
            display, textCx, textTopY,
            arrowCfg.InfoSize, Color3.fromRGB(235, 235, 235), fadeAlpha,
            arrowCfg.InfoFont, arrowCfg.Outline, 0.5, 0
        )
    end

    if distStr then
        local distTopY = display and math.floor(textTopY + nameH + 2 + 0.5) or textTopY
        renderEspText(
            entry, "ArrowDist", distDraw,
            distStr, textCx, distTopY,
            distFontSize, Color3.fromRGB(200, 200, 200), fadeAlpha,
            arrowCfg.InfoFont, arrowCfg.Outline, 0.5, 0
        )
    end

    if arrowCfg.ShowHealth then
        local bx = blockLeft + 1
        local by = math.floor(blockCy - barH * 0.5 + 0.5)
        local fillH = math.clamp(math.floor(barH * hpRatio + 0.5), hpRatio > 0 and 1 or 0, barH)
        if useGui and g then
            g.ArrowHealthBg.Position = UDim2.fromOffset(bx - 1, by - 1)
            g.ArrowHealthBg.Size = UDim2.fromOffset(barW + 2, barH + 2)
            g.ArrowHealthBg.BackgroundTransparency = 1 - fadeAlpha
            g.ArrowHealthBg.Visible = true

            g.ArrowHealthFill.Position = UDim2.fromOffset(1, 1 + (barH - fillH))
            g.ArrowHealthFill.Size = UDim2.fromOffset(barW, fillH)
            g.ArrowHealthFill.BackgroundColor3 = hpColor
            g.ArrowHealthFill.BackgroundTransparency = 1 - fadeAlpha
            g.ArrowHealthFill.Visible = true
        elseif d then
            if EspState.HudRectCount > 0 and EspState.RectOverlapsHud(bx - 1, by - 1, barW + 2, barH + 2, 0) then
                d.ArrowHealthBg.Visible = false
                d.ArrowHealthFill.Visible = false
            else
                d.ArrowHealthBg.Position = Vector2.new(bx - 1, by - 1)
                d.ArrowHealthBg.Size = Vector2.new(barW + 2, barH + 2)
                d.ArrowHealthBg.Transparency = fadeAlpha
                d.ArrowHealthBg.Visible = true

                d.ArrowHealthFill.Position = Vector2.new(bx, by + (barH - fillH))
                d.ArrowHealthFill.Size = Vector2.new(barW, fillH)
                d.ArrowHealthFill.Color = hpColor
                d.ArrowHealthFill.Transparency = fadeAlpha
                d.ArrowHealthFill.Visible = true
            end
        end
    else
        if useGui and g then
            g.ArrowHealthBg.Visible = false
        elseif d then
            d.ArrowHealthBg.Visible = false
            d.ArrowHealthFill.Visible = false
        end
    end
end

local function ensureAdornFolder()
    if EspState.AdornFolder and EspState.AdornFolder.Parent then
        return EspState.AdornFolder
    end
    local folder = Instance.new("Folder")
    folder.Name = "\0"
    folder.Parent = gethui()
    EspState.AdornFolder = folder
    return folder
end

EspState.SortChams = function(a, b)
    return a.ChamScore < b.ChamScore
end

EspState.ApplyHighlight = function(entry, character, fadeAlpha, fillColor, fillAlpha, outColor, outAlpha, outOn, depthMode)
    local folder = ensureAdornFolder()
    if not entry.Highlight or entry.Highlight.Parent ~= folder then
        removeHighlight(entry)
        local hl = Instance.new("Highlight")
        hl.Name = "\0"
        hl.Adornee = character
        hl.Parent = folder
        entry.Highlight = hl
        entry.HighlightState = nil
    end

    local hl = entry.Highlight
    local hs = entry.HighlightState
    if not hs then
        hs = {}
        entry.HighlightState = hs
    end

    local fillTrans = 1 - fillAlpha * fadeAlpha
    local outTrans = outOn and (1 - outAlpha * fadeAlpha) or 1

    if hs.Adornee ~= character then
        hl.Adornee = character
        hs.Adornee = character
    end
    if hs.FillColor ~= fillColor then
        hl.FillColor = fillColor
        hs.FillColor = fillColor
    end
    if hs.FillTrans ~= fillTrans then
        hl.FillTransparency = fillTrans
        hs.FillTrans = fillTrans
    end
    if hs.OutColor ~= outColor then
        hl.OutlineColor = outColor
        hs.OutColor = outColor
    end
    if hs.OutTrans ~= outTrans then
        hl.OutlineTransparency = outTrans
        hs.OutTrans = outTrans
    end
    if hs.DepthMode ~= depthMode then
        hl.DepthMode = depthMode
        hs.DepthMode = depthMode
    end
    if not hl.Enabled then
        hl.Enabled = true
    end
end

local function updateChams(entry, character, active, fadeAlpha, glowColor)
    -- Glow chams (adornments)
    if not active or not getFlag("ESPGlowChams", false) then
        if next(entry.Adorns) ~= nil then
            removeAdorns(entry)
        end
        return
    end

    local folder = ensureAdornFolder()
    local glowTrans = 1 - 2 * fadeAlpha
    local parts = entry.Cache.BodyParts

    for i = 1, #parts do
        local child = parts[i]
        if child and child.Parent == character and child.Transparency < 1 then
            local adorn = entry.Adorns[child]
            if not adorn or adorn.Parent ~= folder then
                if adorn then
                    pcall(function() adorn:Destroy() end)
                    entry.AdornState[adorn] = nil
                end
                if child.Name == "Head" then
                    local cyl = Instance.new("CylinderHandleAdornment")
                    cyl.Radius = math.max(child.Size.X, child.Size.Z) * 0.5 + 0.03
                    cyl.Height = child.Size.Y * 1.01
                    cyl.Angle = 360
                    cyl.CFrame = CFrame.Angles(math.rad(90), 0, 0)
                    cyl.AlwaysOnTop = true
                    cyl.ZIndex = 10
                    cyl.Adornee = child
                    pcall(function() cyl.Shading = Enum.AdornShading.XRayShaded end)
                    cyl.Parent = folder
                    adorn = cyl
                else
                    local box = Instance.new("BoxHandleAdornment")
                    box.Size = child.Size + Vector3.new(0.03, 0.03, 0.03)
                    box.AlwaysOnTop = true
                    box.ZIndex = 9
                    box.Adornee = child
                    pcall(function() box.Shading = Enum.AdornShading.XRayShaded end)
                    box.Parent = folder
                    adorn = box
                end
                entry.Adorns[child] = adorn
                entry.AdornState[adorn] = { Size = child.Size }
            else
                local aSt = entry.AdornState[adorn]
                if not aSt then
                    aSt = {}
                    entry.AdornState[adorn] = aSt
                end
                if aSt.Size ~= child.Size then
                    if child.Name == "Head" then
                        adorn.Radius = math.max(child.Size.X, child.Size.Z) * 0.5 + 0.03
                        adorn.Height = child.Size.Y * 1.01
                    else
                        adorn.Size = child.Size + Vector3.new(0.03, 0.03, 0.03)
                    end
                    aSt.Size = child.Size
                end
                if aSt.Color ~= glowColor then
                    adorn.Color3 = glowColor
                    aSt.Color = glowColor
                end
                if aSt.Trans ~= glowTrans then
                    adorn.Transparency = glowTrans
                    aSt.Trans = glowTrans
                end
                if not adorn.Visible then
                    adorn.Visible = true
                end
            end
        elseif entry.Adorns[child] then
            local dead = entry.Adorns[child]
            pcall(function() dead:Destroy() end)
            entry.Adorns[child] = nil
            entry.AdornState[dead] = nil
        end
    end

    for part, adorn in pairs(entry.Adorns) do
        if not part or part.Parent ~= character or part.Transparency >= 1 then
            pcall(function() adorn:Destroy() end)
            entry.Adorns[part] = nil
            entry.AdornState[adorn] = nil
        end
    end
end

local function isEspEnabled()
    return getFlag("ESPEnabled", true)
end

local function updateFrame(dt)
    if not EspState.Active then
        return
    end

    local enabled = isEspEnabled()
    local camera = Workspace.CurrentCamera
    if not enabled or not camera then
        EspState.HudRectCount = 0
        if EspState.WasEnabled then
            EspState.WasEnabled = false
            for _, entry in pairs(EspState.Entries) do
                entry.FadeAlpha = 0
                entry.FrozenBox = nil
                hideDrawings(entry)
                hideArrows(entry)
                EspState.HideGuiEsp(entry)
                removeHighlight(entry)
                removeAdorns(entry)
            end
        end
        return
    end

    local viewport = camera.ViewportSize
    if viewport.X <= 1 or viewport.Y <= 1 then
        return
    end
    EspState.WasEnabled = true

    local menuVisible = Library.IsMenuGuiVisible()
    local useGuiLayer = menuVisible or (not hasDrawing)
    EspState.UseGuiLayer = useGuiLayer
    if useGuiLayer ~= EspState.PrevUseGuiLayer then
        for _, entry in pairs(EspState.Entries) do
            if useGuiLayer then
                EspState.HideDrawingObjects(entry)
            else
                EspState.HideGuiEsp(entry)
                entry.MainHidden = true
                entry.ArrowsHidden = true
                entry.BoxMode = "None"
            end
        end
        EspState.PrevUseGuiLayer = useGuiLayer
    end
    if not useGuiLayer then
        EspState.UpdateHudRects()
    else
        EspState.HudRectCount = 0
    end
    local hudMask = (not useGuiLayer) and (EspState.HudRectCount > 0)

    -- Cache camera projection basis
    local c = EspState.Cam
    local px, py, pz, r00, r01, r02, r10, r11, r12, r20, r21, r22 = camera.CFrame:GetComponents()
    local halfFov = math.rad(math.clamp(camera.FieldOfView * 0.5, 0.5, 89.5))
    c.px, c.py, c.pz = px, py, pz
    c.r00, c.r01, c.r02 = r00, r01, r02
    c.r10, c.r11, c.r12 = r10, r11, r12
    c.r20, c.r21, c.r22 = r20, r21, r22
    c.vpX, c.vpY = viewport.X, viewport.Y
    c.halfVpX, c.halfVpY = viewport.X * 0.5, viewport.Y * 0.5
    c.focalY = c.halfVpY / math.tan(halfFov)

    local maxDist = tonumber(getFlag("ESPMaxDistance", 1500)) or 1500
    if maxDist ~= maxDist then
        maxDist = 1500
    end
    local aliveCheck = getFlag("ESPAliveCheck", true)
    local deathFade = getFlag("ESPDeathFade", true)
    local fadeBlend = deathFade and (1 - math.exp(-dt * 12)) or 1
    local hpBlend = 1 - math.exp(-dt * 10)
    local espVisibleCheck = getFlag("ESPVisibleCheck", true)
    local espTeamCheck = getFlag("ESPTeamCheck", false)
    local myTeam = LocalPlayer and LocalPlayer.Team or nil

    local espBox = getFlag("ESPBox", true)
    local boxStyle = getFlag("ESPBoxStyle", "Full")
    local espBoxFill = getFlag("ESPBoxFill", false) and boxStyle ~= "3D"
    local boxThickness = tonumber(getFlag("ESPBoxThickness", 1)) or 1
    if boxThickness ~= boxThickness then
        boxThickness = 1
    end
    local boxT = math.max(1, math.floor(math.clamp(boxThickness, 1, 4) + 0.5))
    local outlineEnabled = getFlag("ESPBoxOutline", true)
    local cornerPct = math.clamp(tonumber(getFlag("ESPCornerLength", 22)) or 22, 10, 50) / 100
    local visColor = getColorFlag("ESPBoxColor", Color3.fromRGB(255, 255, 255))
    local occColor = getColorFlag("ESPBoxOccludedColor", Color3.fromRGB(215, 75, 75))
    local useOccColor = getFlag("ESPUseOccludedColor", false)
    local boxFillColor, boxFillAlpha = getColorFlag("ESPBoxFillColor", Color3.fromRGB(15, 17, 22), 0.85)

    local espHealthBar = getFlag("ESPHealthBar", true)
    local healthSide = getFlag("ESPHealthSide", "Left")
    local barW = math.clamp(tonumber(getFlag("ESPHealthWidth", 2)) or 2, 1, 5)
    local espHealthText = getFlag("ESPHealthText", true)

    local espName = getFlag("ESPName", true)
    local nameColor = getColorFlag("ESPNameColor", Color3.fromRGB(255, 255, 255))
    local nameMode = getFlag("ESPNameMode", "DisplayName")
    local espWeapon = getFlag("ESPWeapon", true)
    local espDistance = getFlag("ESPDistance", true)
    local wepColor = getColorFlag("ESPWeaponColor", Color3.fromRGB(230, 230, 230))
    local espFlags = getFlag("ESPFlags", false)

    local textOutline = getFlag("ESPTextOutline", true)
    local defaultFont = normalizeEspFont(getFlag("ESPFont", "Smallest Pixel"))
    local nameFont = normalizeEspFont(getFlag("ESPNameFont", defaultFont))
    local infoFont = normalizeEspFont(getFlag("ESPInfoFont", defaultFont))
    local flagsFont = normalizeEspFont(getFlag("ESPFlagsFont", defaultFont))
    local defaultSize = tonumber(getFlag("ESPTextSize", 10)) or 10
    local nameSize = math.clamp(tonumber(getFlag("ESPNameSize", defaultSize)) or 10, 7, 24)
    local infoSize = math.clamp(tonumber(getFlag("ESPInfoSize", math.max(7, nameSize - 1))) or 9, 7, 24)
    local flagsSize = math.clamp(tonumber(getFlag("ESPFlagsSize", math.max(7, nameSize - 1))) or 9, 7, 24)

    local espSkeleton = getFlag("ESPSkeleton", false)
    local skelColor = getColorFlag("ESPSkeletonColor", Color3.fromRGB(255, 255, 255))
    local espHeadDot = getFlag("ESPHeadDot", false)
    local dotColor = getColorFlag("ESPHeadDotColor", Color3.fromRGB(255, 100, 100))
    local espLookLine = getFlag("ESPLookLine", false)
    local lookColor = getColorFlag("ESPLookColor", Color3.fromRGB(255, 210, 90))

    local espTracers = getFlag("ESPTracers", false)
    local tracerOriginMode = getFlag("ESPTracerOrigin", "Bottom")
    local hasTracerColor = typeof(Flags["ESPTracerColor"]) == "table" and Flags["ESPTracerColor"].Color ~= nil
    local tracerColor = hasTracerColor and getColorFlag("ESPTracerColor", visColor) or visColor
    local tracerOrigin
    if espTracers then
        if tracerOriginMode == "Bottom" then
            tracerOrigin = Vector2.new(math.floor(c.halfVpX + 0.5), math.floor(c.vpY + 0.5))
        elseif tracerOriginMode == "Center" then
            tracerOrigin = Vector2.new(math.floor(c.halfVpX + 0.5), math.floor(c.halfVpY + 0.5))
        elseif tracerOriginMode == "Top" then
            tracerOrigin = Vector2.new(math.floor(c.halfVpX + 0.5), 0)
        else
            local mLoc = UserInputService:GetMouseLocation()
            tracerOrigin = Vector2.new(math.floor(mLoc.X + 0.5), math.floor(mLoc.Y + 0.5))
        end
    end

    local espArrows = getFlag("ESPArrows", false)
    local arrowColor = getColorFlag("ESPArrowColor", visColor)
    local arrowCfg = EspState.ArrowCfg
    arrowCfg.MaxDist = tonumber(getFlag("ESPArrowMaxDist", 0)) or 0
    arrowCfg.Radius = tonumber(getFlag("ESPArrowRadius", 220)) or 220
    arrowCfg.Size = tonumber(getFlag("ESPArrowSize", 11)) or 11
    arrowCfg.ShowName = getFlag("ESPArrowName", false)
    arrowCfg.ShowDist = getFlag("ESPArrowDist", true)
    arrowCfg.ShowHealth = getFlag("ESPArrowHealth", false)
    arrowCfg.NameMode = nameMode
    arrowCfg.InfoFont = infoFont
    arrowCfg.InfoSize = infoSize
    arrowCfg.Outline = textOutline

    local frameCfg = EspState.FrameCfg
    frameCfg.espBox = espBox
    frameCfg.boxStyle = boxStyle
    frameCfg.espBoxFill = espBoxFill
    frameCfg.boxThickness = boxT
    frameCfg.outlineEnabled = outlineEnabled
    frameCfg.cornerPct = cornerPct
    frameCfg.visColor = visColor
    frameCfg.boxFillColor = boxFillColor
    frameCfg.boxFillAlpha = boxFillAlpha
    frameCfg.espHealthBar = espHealthBar
    frameCfg.healthSide = healthSide
    frameCfg.barW = barW
    frameCfg.espSkeleton = espSkeleton
    frameCfg.skelColor = skelColor
    frameCfg.espHeadDot = espHeadDot
    frameCfg.dotColor = dotColor
    frameCfg.espLookLine = espLookLine
    frameCfg.lookColor = lookColor
    frameCfg.espTracers = espTracers
    frameCfg.hasTracerColor = hasTracerColor
    frameCfg.tracerColor = tracerColor
    frameCfg.tracerOrigin = tracerOrigin

    local espChams = getFlag("ESPChams", false)
    local chamsFillColor, chamsFillAlpha = getColorFlag("ESPChamsFillColor", Color3.fromRGB(130, 160, 225), 0.55)
    local chamsOutColor, chamsOutAlpha = getColorFlag("ESPChamsOutlineColor", Color3.fromRGB(255, 255, 255), 0)
    local chamsOutOn = getFlag("ESPChamsOutline", true)
    local chamsDepth = getFlag("ESPChamsDepth", "AlwaysOnTop") == "Occluded" and Enum.HighlightDepthMode.Occluded or Enum.HighlightDepthMode.AlwaysOnTop

    local espGlow = getFlag("ESPGlowChams", false)
    local glowColor
    if espGlow then
        local baseGlow = getColorFlag("ESPGlowChamsColor", Color3.fromRGB(130, 160, 225))
        glowColor = Color3.new(baseGlow.R * 5, baseGlow.G * 5, baseGlow.B * 5)
    end

    local needVisibilityRay = espVisibleCheck and (useOccColor or espFlags)
    local now = os.clock()
    local chamCandidates = EspState.ChamCandidates
    table.clear(chamCandidates)

    for player, entry in pairs(EspState.Entries) do
        local teammate = espTeamCheck and myTeam ~= nil and player.Team == myTeam
        local character = not teammate and player.Character or nil
        if not character then
            if deathFade and entry.FadeAlpha > 0.005 and entry.FrozenBox then
                entry.FadeAlpha = entry.FadeAlpha * (1 - fadeBlend)
                if entry.FadeAlpha < 0.005 then
                    entry.FadeAlpha = 0
                end
            else
                entry.FadeAlpha = 0
            end
            if entry.FadeAlpha <= 0 then
                entry.FrozenBox = nil
                hideDrawings(entry)
                hideArrows(entry)
                removeHighlight(entry)
                removeAdorns(entry)
                continue
            end
        end

        local cache, root, humanoid, head
        local distance = 0
        local alive = false
        local shouldShow = false

        if character then
            cache = EspState.RefreshCharacterCache(entry, character)
            root = cache.Root
            humanoid = cache.Humanoid
            head = cache.Head

            if root and humanoid then
                local rPos = root.Position
                local dx, dy, dz = rPos.X - px, rPos.Y - py, rPos.Z - pz
                distance = math.sqrt(dx * dx + dy * dy + dz * dz)
                local hpVal = humanoid.Health
                alive = (hpVal == hpVal) and hpVal > 0
                shouldShow = (not aliveCheck or alive) and (distance <= maxDist)
            end
        end

        if shouldShow then
            entry.FadeAlpha = entry.FadeAlpha + (1 - entry.FadeAlpha) * fadeBlend
        else
            entry.FadeAlpha = entry.FadeAlpha * (1 - fadeBlend)
        end
        if entry.FadeAlpha > 0.995 then
            entry.FadeAlpha = 1
        elseif entry.FadeAlpha < 0.005 then
            entry.FadeAlpha = 0
        end

        local fadeAlpha = entry.FadeAlpha
        if fadeAlpha <= 0 then
            entry.FrozenBox = nil
            hideDrawings(entry)
            hideArrows(entry)
            removeHighlight(entry)
            removeAdorns(entry)
            continue
        end

        -- Death fade for removed characters
        if not character or not root or not humanoid then
            removeHighlight(entry)
            removeAdorns(entry)
            hideArrows(entry)
            local fb = entry.FrozenBox
            local d = entry.Drawings
            if fb and fb.x then
                local bx = math.floor(fb.x + 0.5)
                local by = math.floor(fb.y + 0.5)
                local bw = math.max(2, math.floor(fb.x + fb.w + 0.5) - bx)
                local bh = math.max(2, math.floor(fb.y + fb.h + 0.5) - by)
                if useGuiLayer then
                    EspState.HideDrawingObjects(entry)
                    EspState.RenderGuiFrozen(entry, bx, by, bw, bh, fadeAlpha, frameCfg)
                elseif d then
                    if not entry.MainHidden then
                        hideDrawings(entry)
                    end
                    entry.MainHidden = false
                    local fillInset = (espBox and boxStyle ~= "3D") and boxT or 0
                    if espBoxFill then
                        EspState.EnsureBoxFill(d)
                        local fw = math.max(1, bw - 2 * fillInset)
                        local fh = math.max(1, bh - 2 * fillInset)
                        if hudMask and EspState.RectOverlapsHud(bx + fillInset, by + fillInset, fw, fh, 0) then
                            d.BoxFill.Visible = false
                        else
                            d.BoxFill.Position = Vector2.new(bx + fillInset, by + fillInset)
                            d.BoxFill.Size = Vector2.new(fw, fh)
                            d.BoxFill.Color = boxFillColor
                            d.BoxFill.Transparency = boxFillAlpha * fadeAlpha
                            d.BoxFill.Visible = true
                        end
                    end
                    if espBox and boxStyle == "Full" then
                        EspState.EnsureBoxGroup(d)
                        local boxHidden = hudMask and (
                            EspState.SegmentOverlapsHud(bx, by, bx + bw, by, 2)
                            or EspState.SegmentOverlapsHud(bx, by + bh, bx + bw, by + bh, 2)
                            or EspState.SegmentOverlapsHud(bx, by, bx, by + bh, 2)
                            or EspState.SegmentOverlapsHud(bx + bw, by, bx + bw, by + bh, 2)
                        )
                        if boxHidden then
                            d.Box.Visible = false
                            d.BoxOutline.Visible = false
                        else
                            local inset = math.floor(boxT * 0.5)
                            local boxPos = Vector2.new(bx + inset, by + inset)
                            local boxSz = Vector2.new(math.max(1, bw - inset * 2), math.max(1, bh - inset * 2))
                            d.Box.Position = boxPos
                            d.Box.Size = boxSz
                            d.Box.Color = visColor
                            d.Box.Thickness = boxT
                            d.Box.Transparency = fadeAlpha
                            d.Box.Visible = true
                            if outlineEnabled then
                                d.BoxOutline.Position = boxPos
                                d.BoxOutline.Size = boxSz
                                d.BoxOutline.Thickness = boxT + 2
                                d.BoxOutline.Transparency = fadeAlpha
                                d.BoxOutline.Visible = true
                            end
                        end
                    elseif espBox and boxStyle == "Corners" then
                        EspState.EnsureCornerGroup(d)
                        drawCornerBox(d, bx, by, bw, bh, visColor, boxT, outlineEnabled, fadeAlpha, cornerPct)
                    end
                else
                    hideDrawings(entry)
                end
            else
                hideDrawings(entry)
            end
            continue
        end

        -- Frustum cull
        local rootPos = root.Position
        local drx, dry, drz = rootPos.X - px, rootPos.Y - py, rootPos.Z - pz
        local camDepth = -(drx * r02 + dry * r12 + drz * r22)
        local onScreenCandidate = camDepth > -5.5
        if onScreenCandidate and camDepth > 0.1 then
            local camX = drx * r00 + dry * r10 + drz * r20
            local camY = drx * r01 + dry * r11 + drz * r21
            local invD = c.focalY / camDepth
            local sx = c.halfVpX + camX * invD
            local sy = c.halfVpY - camY * invD
            local padPx = 6 * invD + 16
            if sx + padPx < 0 or sx - padPx > c.vpX or sy + padPx < 0 or sy - padPx > c.vpY then
                onScreenCandidate = false
            end
        end

        if espChams then
            entry.ChamScore = (onScreenCandidate and 0 or 1000000) + distance
            entry.ChamChar = character
            entry.ChamFade = fadeAlpha
            table.insert(chamCandidates, entry)
        elseif entry.Highlight then
            removeHighlight(entry)
        end

        if espGlow then
            updateChams(entry, character, true, fadeAlpha, glowColor)
        elseif next(entry.Adorns) ~= nil then
            removeAdorns(entry)
        end

        local maxHp = humanoid.MaxHealth
        if maxHp ~= maxHp or maxHp <= 0 then
            maxHp = 1
        end
        local rawHp = humanoid.Health
        local targetRatio = (rawHp == rawHp) and math.clamp(rawHp / maxHp, 0, 1) or 0
        entry.SmoothHealth = entry.SmoothHealth + (targetRatio - entry.SmoothHealth) * hpBlend
        if entry.SmoothHealth ~= entry.SmoothHealth then
            entry.SmoothHealth = targetRatio
        end
        local hpRatio = entry.SmoothHealth
        local hpColor = getHealthColor(hpRatio)

        local d = entry.Drawings

        if not onScreenCandidate then
            hideDrawings(entry)
            if espArrows and (d or useGuiLayer) then
                drawOffscreenArrow(entry, d, camera, rootPos, arrowColor, player, distance, hpRatio, hpColor, fadeAlpha, arrowCfg)
            else
                hideArrows(entry)
            end
            continue
        end

        local visible = true
        if needVisibilityRay then
            if entry.ForceVisCheck or (now - entry.LastVisCheck) >= 0.06 then
                entry.LastVisCheck = now + entry.VisJitter * 0.02
                entry.ForceVisCheck = false
                entry.CachedVisible = isCharacterVisible(camera, character, head or root, root)
            end
            visible = entry.CachedVisible
        else
            entry.ForceVisCheck = true
        end

        local activeBoxColor = (not visible and useOccColor) and occColor or visColor

        local need3D = espBox and (boxStyle == "3D") and (useGuiLayer or d ~= nil)
        local lines3DTarget = nil
        if need3D then
            if useGuiLayer then
                local g3d = EspState.EnsureGuiEsp(entry)
                EspState.EnsureGui3D(g3d)
                lines3DTarget = g3d.Lines3D
            elseif d then
                EspState.Ensure3DGroup(d)
                lines3DTarget = d.Lines3D
            end
        end
        local x, y, w, h = EspState.ProjectCharacter(
            cache, character, root, need3D, lines3DTarget,
            activeBoxColor, boxT, fadeAlpha, useGuiLayer
        )

        if not x then
            hideDrawings(entry)
            if espArrows and (d or useGuiLayer) then
                drawOffscreenArrow(entry, d, camera, rootPos, arrowColor, player, distance, hpRatio, hpColor, fadeAlpha, arrowCfg)
            else
                hideArrows(entry)
            end
            continue
        end

        hideArrows(entry)
        entry.MainHidden = false

        local bx = math.floor(x + 0.5)
        local by = math.floor(y + 0.5)
        local bw = math.max(2, math.floor(x + w + 0.5) - bx)
        local bh = math.max(2, math.floor(y + h + 0.5) - by)

        local fb = entry.FrozenBox
        if not fb then
            fb = {}
            entry.FrozenBox = fb
        end
        fb.x, fb.y, fb.w, fb.h = bx, by, bw, bh

        local fillH = (bh > 0) and math.clamp(math.floor(bh * hpRatio + 0.5), hpRatio > 0 and 1 or 0, bh) or 0
        local fillW = (bw > 0) and math.clamp(math.floor(bw * hpRatio + 0.5), hpRatio > 0 and 1 or 0, bw) or 0

        if useGuiLayer then
            EspState.RenderGuiMain(
                entry, character, cache, head,
                bx, by, bw, bh, fillH, fillW,
                activeBoxColor, hpColor, fadeAlpha, frameCfg
            )
        elseif d then
            if espBoxFill then
                EspState.EnsureBoxFill(d)
                local fillInset = (espBox and boxStyle ~= "3D") and boxT or 0
                local fw = math.max(1, bw - 2 * fillInset)
                local fh = math.max(1, bh - 2 * fillInset)
                if hudMask and EspState.RectOverlapsHud(bx + fillInset, by + fillInset, fw, fh, 0) then
                    d.BoxFill.Visible = false
                else
                    d.BoxFill.Position = Vector2.new(bx + fillInset, by + fillInset)
                    d.BoxFill.Size = Vector2.new(fw, fh)
                    d.BoxFill.Color = boxFillColor
                    d.BoxFill.Transparency = boxFillAlpha * fadeAlpha
                    d.BoxFill.Visible = true
                end
            elseif d.BoxFill and d.BoxFill.Visible then
                d.BoxFill.Visible = false
            end

            local targetMode = espBox and boxStyle or "None"
            if entry.BoxMode ~= targetMode then
                if entry.BoxMode == "Full" and d.Box then
                    d.Box.Visible = false
                    d.BoxOutline.Visible = false
                elseif entry.BoxMode == "Corners" and d.Corners then
                    for i = 1, 8 do
                        d.Corners[i].Visible = false
                        d.CornerOutlines[i].Visible = false
                    end
                elseif entry.BoxMode == "3D" and d.Lines3D then
                    for i = 1, 12 do
                        d.Lines3D[i].Visible = false
                    end
                end
                entry.BoxMode = targetMode
            end

            if targetMode == "Full" then
                EspState.EnsureBoxGroup(d)
                local boxHidden = hudMask and (
                    EspState.SegmentOverlapsHud(bx, by, bx + bw, by, 2)
                    or EspState.SegmentOverlapsHud(bx, by + bh, bx + bw, by + bh, 2)
                    or EspState.SegmentOverlapsHud(bx, by, bx, by + bh, 2)
                    or EspState.SegmentOverlapsHud(bx + bw, by, bx + bw, by + bh, 2)
                )
                if boxHidden then
                    d.Box.Visible = false
                    d.BoxOutline.Visible = false
                else
                    local inset = math.floor(boxT * 0.5)
                    local boxPos = Vector2.new(bx + inset, by + inset)
                    local boxSz = Vector2.new(math.max(1, bw - inset * 2), math.max(1, bh - inset * 2))
                    d.Box.Position = boxPos
                    d.Box.Size = boxSz
                    d.Box.Color = activeBoxColor
                    d.Box.Thickness = boxT
                    d.Box.Transparency = fadeAlpha
                    d.Box.Visible = true
                    if outlineEnabled then
                        d.BoxOutline.Position = boxPos
                        d.BoxOutline.Size = boxSz
                        d.BoxOutline.Thickness = boxT + 2
                        d.BoxOutline.Transparency = fadeAlpha
                        d.BoxOutline.Visible = true
                    else
                        d.BoxOutline.Visible = false
                    end
                end
            elseif targetMode == "Corners" then
                EspState.EnsureCornerGroup(d)
                drawCornerBox(d, bx, by, bw, bh, activeBoxColor, boxT, outlineEnabled, fadeAlpha, cornerPct)
            end

            if espHealthBar then
                EspState.EnsureHealthGroup(d)
                local hbX, hbY, hbW, hbH
                local hfX, hfY, hfW, hfH
                if healthSide == "Left" then
                    local barX = bx - 3 - barW
                    hbX, hbY, hbW, hbH = barX - 1, by - 1, barW + 2, bh + 2
                    hfX, hfY, hfW, hfH = barX, by + (bh - fillH), barW, fillH
                elseif healthSide == "Right" then
                    local barX = bx + bw + 3
                    hbX, hbY, hbW, hbH = barX - 1, by - 1, barW + 2, bh + 2
                    hfX, hfY, hfW, hfH = barX, by + (bh - fillH), barW, fillH
                else
                    local barY = by + bh + 3
                    hbX, hbY, hbW, hbH = bx - 1, barY - 1, bw + 2, barW + 2
                    hfX, hfY, hfW, hfH = bx, barY, fillW, barW
                end
                if hudMask and EspState.RectOverlapsHud(hbX, hbY, hbW, hbH, 0) then
                    d.HealthOutline.Visible = false
                    d.HealthFill.Visible = false
                else
                    d.HealthOutline.Position = Vector2.new(hbX, hbY)
                    d.HealthOutline.Size = Vector2.new(hbW, hbH)
                    d.HealthOutline.Transparency = fadeAlpha
                    d.HealthOutline.Visible = true
                    d.HealthFill.Position = Vector2.new(hfX, hfY)
                    d.HealthFill.Size = Vector2.new(hfW, hfH)
                    d.HealthFill.Color = hpColor
                    d.HealthFill.Transparency = fadeAlpha
                    d.HealthFill.Visible = true
                end
            elseif d.HealthOutline and d.HealthOutline.Visible then
                d.HealthOutline.Visible = false
                d.HealthFill.Visible = false
            end

            -- Skeleton
            if espSkeleton and cache.Bones then
                EspState.EnsureSkeletonGroup(d)
                local skel = d.Skeleton
                local bones = cache.Bones
                local b0 = cache.BoneParts0
                local b1 = cache.BoneParts1
                for i = 1, #skel do
                    local pair = bones[i]
                    local p0 = pair and b0[i]
                    local p1 = pair and b1[i]
                    if p0 and p1 and p0.Parent == character and p1.Parent == character then
                        local w0 = EspState.BoneWorldPos(p0, pair[3])
                        local w1 = EspState.BoneWorldPos(p1, pair[4])
                        local ok, sx0, sy0, sx1, sy1 = EspState.ProjectSegment(w0, w1)
                        if ok then
                            EspState.SetLine(skel[i], false, sx0, sy0, sx1, sy1, skelColor, 1, fadeAlpha * 0.92)
                        else
                            skel[i].Visible = false
                        end
                    else
                        skel[i].Visible = false
                    end
                end
            elseif d.Skeleton then
                for i = 1, #d.Skeleton do
                    if d.Skeleton[i].Visible then
                        d.Skeleton[i].Visible = false
                    end
                end
            end

            -- Head dot
            if espHeadDot and head and head.Parent == character then
                EspState.EnsureHeadDotGroup(d)
                local hPos = head.Position
                local hdx, hdy, hdz = hPos.X - px, hPos.Y - py, hPos.Z - pz
                local hz = -(hdx * r02 + hdy * r12 + hdz * r22)
                if hz > 0.1 then
                    local invH = c.focalY / hz
                    local hsx = math.floor(c.halfVpX + (hdx * r00 + hdy * r10 + hdz * r20) * invH + 0.5)
                    local hsy = math.floor(c.halfVpY - (hdx * r01 + hdy * r11 + hdz * r21) * invH + 0.5)
                    if hsx >= -10 and hsx <= c.vpX + 10 and hsy >= -10 and hsy <= c.vpY + 10 then
                        local r = math.clamp(math.floor(head.Size.Y * invH * 0.22 + 0.5), 2, 6)
                        if hudMask and EspState.RectOverlapsHud(hsx - r - 1, hsy - r - 1, (r + 1) * 2, (r + 1) * 2, 0) then
                            d.HeadDot.Visible = false
                            d.HeadDotOutline.Visible = false
                        else
                            local pt = Vector2.new(hsx, hsy)
                            d.HeadDot.Position = pt
                            d.HeadDot.Radius = r
                            d.HeadDot.Color = dotColor
                            d.HeadDot.Transparency = fadeAlpha
                            d.HeadDot.Visible = true
                            d.HeadDotOutline.Position = pt
                            d.HeadDotOutline.Radius = r
                            d.HeadDotOutline.Transparency = fadeAlpha
                            d.HeadDotOutline.Visible = true
                        end
                    else
                        d.HeadDot.Visible = false
                        d.HeadDotOutline.Visible = false
                    end
                else
                    d.HeadDot.Visible = false
                    d.HeadDotOutline.Visible = false
                end
            elseif d.HeadDot and d.HeadDot.Visible then
                d.HeadDot.Visible = false
                d.HeadDotOutline.Visible = false
            end

            -- View line
            if espLookLine and head and head.Parent == character then
                EspState.EnsureLookGroup(d)
                local hPos = head.Position
                local ok, sx0, sy0, sx1, sy1 = EspState.ProjectSegment(hPos, hPos + head.CFrame.LookVector * 8)
                if ok then
                    EspState.SetLine(d.LookLine, false, sx0, sy0, sx1, sy1, lookColor, 1, fadeAlpha)
                else
                    d.LookLine.Visible = false
                end
            elseif d.LookLine and d.LookLine.Visible then
                d.LookLine.Visible = false
            end

            -- Tracers
            if espTracers then
                EspState.EnsureTracerGroup(d)
                local destX = bx + math.floor(bw * 0.5)
                local destY = by + bh
                if hudMask and EspState.SegmentOverlapsHud(tracerOrigin.X, tracerOrigin.Y, destX, destY, 1) then
                    d.Tracer.Visible = false
                    d.TracerOutline.Visible = false
                else
                    local dest = Vector2.new(destX, destY)
                    local tc = hasTracerColor and tracerColor or activeBoxColor
                    d.Tracer.From = tracerOrigin
                    d.Tracer.To = dest
                    d.Tracer.Color = tc
                    d.Tracer.Transparency = fadeAlpha
                    d.Tracer.Visible = true
                    if outlineEnabled then
                        d.TracerOutline.From = tracerOrigin
                        d.TracerOutline.To = dest
                        d.TracerOutline.Transparency = 0.6 * fadeAlpha
                        d.TracerOutline.Visible = true
                    else
                        d.TracerOutline.Visible = false
                    end
                end
            elseif d.Tracer and d.Tracer.Visible then
                d.Tracer.Visible = false
                d.TracerOutline.Visible = false
            end
        end

        -- Health text
        local hpTextSize = math.max(7, infoSize - 1)
        local showHealthText = espHealthBar and espHealthText and targetRatio < 0.99
        local htW = 0
        if showHealthText then
            local hpStr = tostring(math.floor((rawHp == rawHp and rawHp or 0) + 0.5))
            local htDraw = d and EspState.EnsureTextDrawings(d, "HealthText") or nil
            local measuredW, htH = EspState.MeasureEspText(entry, "Health", htDraw, hpStr, hpTextSize, infoFont)
            local htX, htY, htAnchorX
            if healthSide == "Left" then
                local barX = bx - 3 - barW
                htX = barX - 3
                htY = math.clamp(by + (bh - fillH) - math.floor(htH * 0.5), by - 1, math.max(by - 1, by + bh - htH + 1))
                htAnchorX = 1
            elseif healthSide == "Right" then
                local barX = bx + bw + 3
                htX = barX + barW + 3
                htY = math.clamp(by + (bh - fillH) - math.floor(htH * 0.5), by - 1, math.max(by - 1, by + bh - htH + 1))
                htAnchorX = 0
            else
                local barY = by + bh + 3
                htX = bx + math.floor(bw * 0.5)
                htY = barY + barW + 2
                htAnchorX = 0.5
            end
            htW = renderEspText(
                entry, "Health", htDraw,
                hpStr,
                htX, htY, hpTextSize, Color3.fromRGB(255, 255, 255), fadeAlpha,
                infoFont, textOutline, htAnchorX, 0
            ) or measuredW
        else
            if d and d.HealthText and d.HealthText.Visible then d.HealthText.Visible = false end
            EspState.HideGuiLabel(entry, "Health")
        end

        local centerX = bx + math.floor(bw * 0.5)

        -- Name
        if espName then
            local display = (nameMode == "DisplayName" and player.DisplayName ~= "") and player.DisplayName or player.Name
            local nmDraw = d and EspState.EnsureTextDrawings(d, "NameLabel") or nil
            renderEspText(
                entry, "Name", nmDraw,
                display, centerX, by - 3,
                nameSize, nameColor, fadeAlpha, nameFont, textOutline, 0.5, 1
            )
        else
            if d and d.NameLabel and d.NameLabel.Visible then d.NameLabel.Visible = false end
            EspState.HideGuiLabel(entry, "Name")
        end

        -- Weapon & distance
        local tool = espWeapon and cache.Tool or nil
        local toolName = (tool and tool.Parent == character) and tool.Name or nil
        local curY = by + bh + ((espHealthBar and healthSide == "Bottom") and (barW + (showHealthText and (hpTextSize + 8) or 6)) or 3)

        if toolName then
            local botDraw = d and EspState.EnsureTextDrawings(d, "BottomLabel") or nil
            local _, wepH = renderEspText(
                entry, "Bottom", botDraw,
                toolName, centerX, curY,
                infoSize, wepColor, fadeAlpha, infoFont, textOutline, 0.5, 0
            )
            curY = curY + math.floor((wepH or infoSize) + 0.5) + 1
        else
            if d and d.BottomLabel and d.BottomLabel.Visible then d.BottomLabel.Visible = false end
            EspState.HideGuiLabel(entry, "Bottom")
        end

        if espDistance then
            local distStr = string.format("%dm", math.floor(distance + 0.5))
            local distDraw = d and EspState.EnsureTextDrawings(d, "DistLabel") or nil
            renderEspText(
                entry, "Dist", distDraw,
                distStr, centerX, curY,
                infoSize, Color3.fromRGB(185, 185, 185), fadeAlpha, infoFont, textOutline, 0.5, 0
            )
        else
            if d and d.DistLabel and d.DistLabel.Visible then d.DistLabel.Visible = false end
            EspState.HideGuiLabel(entry, "Dist")
        end

        -- Flags
        if espFlags then
            local visTag = (espVisibleCheck and visible) and "VIS" or nil
            local stateTag = nil
            if humanoid:GetState() == Enum.HumanoidStateType.Freefall then
                stateTag = "AIR"
            elseif humanoid.Sit then
                stateTag = "SIT"
            end
            local flagText = nil
            if visTag and stateTag then
                flagText = visTag .. "\n" .. stateTag
            else
                flagText = visTag or stateTag
            end
            if flagText then
                local fx
                if espHealthBar and healthSide == "Right" then
                    local barX = bx + bw + 3
                    fx = barX + barW + (showHealthText and (3 + math.floor(htW + 0.5) + 3) or 4)
                else
                    fx = bx + bw + 3
                end
                local flDraw = d and EspState.EnsureTextDrawings(d, "FlagsLabel") or nil
                renderEspText(
                    entry, "Flags", flDraw,
                    flagText, fx, by,
                    flagsSize, Color3.fromRGB(220, 220, 220), fadeAlpha, flagsFont, textOutline, 0, 0
                )
            else
                if d and d.FlagsLabel and d.FlagsLabel.Visible then d.FlagsLabel.Visible = false end
                EspState.HideGuiLabel(entry, "Flags")
            end
        else
            if d and d.FlagsLabel and d.FlagsLabel.Visible then d.FlagsLabel.Visible = false end
            EspState.HideGuiLabel(entry, "Flags")
        end
    end

    -- Pooled highlight chams
    if espChams and #chamCandidates > 0 then
        if #chamCandidates > EspState.HighlightCap then
            table.sort(chamCandidates, EspState.SortChams)
        end
        local limit = math.min(#chamCandidates, EspState.HighlightCap)
        for i = 1, limit do
            local ce = chamCandidates[i]
            EspState.ApplyHighlight(ce, ce.ChamChar, ce.ChamFade, chamsFillColor, chamsFillAlpha, chamsOutColor, chamsOutAlpha, chamsOutOn, chamsDepth)
        end
        for i = limit + 1, #chamCandidates do
            removeHighlight(chamCandidates[i])
        end
    end
end

local FOVOutline = hasDrawing and newDrawing("Circle", {
    Visible = false,
    Filled = false,
    Color = Color3.new(0, 0, 0),
    Thickness = 3,
    NumSides = 64,
    Transparency = 0.45,
    ZIndex = 16,
}) or nil

local FOVCircle = hasDrawing and newDrawing("Circle", {
    Visible = false,
    Filled = false,
    Color = Color3.fromRGB(255, 255, 255),
    Thickness = 1,
    NumSides = 64,
    Transparency = 0.65,
    ZIndex = 17,
}) or nil

pcall(function()
    rayParams.RespectCanCollide = true
end)

local AimState = {
    Target = nil,
    TargetPart = nil,
    AcquireTime = 0,
    SmoothedVel = Vector3.new(0, 0, 0),
    HasVel = false,
    RemX = 0,
    RemY = 0,
    ExcludeList = {},
    SensCache = 1,
    SensCheckAt = 0,
}

local BONE_CANDIDATES = { "Head", "UpperTorso", "Torso", "HumanoidRootPart" }

AimState.GetMouseSensitivity = function()
    local now = os.clock()
    if (now - AimState.SensCheckAt) > 1.0 then
        AimState.SensCheckAt = now
        local ok, sens = pcall(function()
            return UserSettings():GetService("UserGameSettings").MouseSensitivity
        end)
        if ok and type(sens) == "number" and sens == sens and sens > 0 then
            AimState.SensCache = math.clamp(sens, 0.05, 10)
        end
    end
    return AimState.SensCache
end

AimState.IsTeammate = function(player, flagName)
    if not getFlag(flagName, false) or not LocalPlayer then
        return false
    end
    return player.Team ~= nil and player.Team == LocalPlayer.Team
end

AimState.IsPartVisible = function(camera, character, part, flagName)
    if not getFlag(flagName, true) then
        return true
    end
    local exclude = AimState.ExcludeList
    local idx = 1
    exclude[idx] = character
    local localChar = LocalPlayer and LocalPlayer.Character
    if localChar then
        idx = idx + 1
        exclude[idx] = localChar
    end
    if camera then
        idx = idx + 1
        exclude[idx] = camera
    end
    for i = idx + 1, #exclude do
        exclude[i] = nil
    end
    rayParams.FilterDescendantsInstances = exclude

    local origin = camera.CFrame.Position
    local direction = part.Position - origin
    local result = Workspace:Raycast(origin, direction, rayParams)
    if result == nil then
        return true
    end
    if result.Instance and result.Instance.Transparency >= 0.95 then
        idx = idx + 1
        exclude[idx] = result.Instance
        rayParams.FilterDescendantsInstances = exclude
        local result2 = Workspace:Raycast(origin, direction, rayParams)
        exclude[idx] = nil
        rayParams.FilterDescendantsInstances = exclude
        return result2 == nil
    end
    return false
end

AimState.GetTargetData = function(player, entry, teamFlag)
    if not player or player == LocalPlayer or AimState.IsTeammate(player, teamFlag) then
        return nil
    end
    local character = player.Character
    if not character then
        return nil
    end
    if character:FindFirstChildOfClass("ForceField") then
        return nil
    end
    local cache = entry and EspState.RefreshCharacterCache(entry, character) or nil
    local humanoid = cache and cache.Humanoid or character:FindFirstChildOfClass("Humanoid")
    if not humanoid or not (humanoid.Health > 0) or humanoid:GetState() == Enum.HumanoidStateType.Dead then
        return nil
    end
    local root = (cache and cache.Root) or humanoid.RootPart or character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart or character:FindFirstChild("Torso") or character:FindFirstChild("UpperTorso")
    if not root or not root:IsA("BasePart") then
        return nil
    end
    return character, humanoid, root, cache
end

AimState.ResolveBone = function(character, cache, mode, camera, aimOrigin, scratchBones)
    if mode == "Random" then
        if scratchBones then
            table.clear(scratchBones)
            for i = 1, #BONE_CANDIDATES do
                local p = character:FindFirstChild(BONE_CANDIDATES[i])
                if p and p:IsA("BasePart") then
                    table.insert(scratchBones, p)
                end
            end
            if #scratchBones > 0 then
                local chosen = scratchBones[math.random(1, #scratchBones)]
                local sp = camera:WorldToViewportPoint(chosen.Position)
                return chosen, sp
            end
        end
        return nil, nil
    elseif mode ~= "Nearest" then
        local part = (mode == "Head" and cache and cache.Head) or character:FindFirstChild(mode)
        if not part and mode == "UpperTorso" then
            part = character:FindFirstChild("Torso")
        end
        if not part then
            part = (cache and cache.Root) or character:FindFirstChild("HumanoidRootPart")
        end
        if part and part:IsA("BasePart") then
            local sp = camera:WorldToViewportPoint(part.Position)
            return part, sp
        end
        return nil, nil
    end

    local bestPart, bestSp = nil, nil
    local bestDistSq = math.huge
    local ox, oy = aimOrigin.X, aimOrigin.Y
    for i = 1, #BONE_CANDIDATES do
        local name = BONE_CANDIDATES[i]
        local part = (name == "Head" and cache and cache.Head) or character:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            local sp = camera:WorldToViewportPoint(part.Position)
            if sp.Z > 0 then
                local dx = sp.X - ox
                local dy = sp.Y - oy
                local dSq = dx * dx + dy * dy
                if dSq < bestDistSq then
                    bestDistSq = dSq
                    bestPart = part
                    bestSp = sp
                end
            end
        end
    end
    return bestPart, bestSp, math.sqrt(bestDistSq)
end

local function getAimOrigin(camera, forceCenter)
    if forceCenter or UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
        return camera.ViewportSize * 0.5
    end
    return UserInputService:GetMouseLocation()
end

local function isAimKeyActive()
    local kb = Flags["AimKeybind"]
    if typeof(kb) == "table" then
        if kb.Mode == "Always" then
            return true
        end
        if kb.Toggled then
            return true
        end
    end
    return false
end

local function isAimTeammate(player)
    return AimState.IsTeammate(player, "AimTeamCheck")
end

local function isAimPartVisible(camera, character, part)
    return AimState.IsPartVisible(camera, character, part, "AimVisibleCheck")
end

local function resolveTargetBone(character, camera, aimOrigin, cache)
    return AimState.ResolveBone(character, cache, getFlag("AimBone", "Nearest"), camera, aimOrigin, nil)
end

local function readCharacterLinearVelocity(character, fallbackPart)
    local root = character and character:FindFirstChild("HumanoidRootPart") or fallbackPart
    if not root or not root:IsA("BasePart") then
        return Vector3.new(0, 0, 0)
    end

    local lv = root:FindFirstChildOfClass("LinearVelocity")
    local rawVel
    if lv and lv.Enabled then
        rawVel = lv.VectorVelocity
    else
        rawVel = root.AssemblyLinearVelocity
    end

    local mag = rawVel.Magnitude
    if mag < 0.8 then
        return Vector3.new(0, 0, 0)
    end
    if mag > 180 then
        rawVel = rawVel * (180 / mag)
    end
    if math.abs(rawVel.Y) < 2.2 then
        rawVel = Vector3.new(rawVel.X, 0, rawVel.Z)
    end
    return rawVel
end

local function getPredictedPosition(targetPlayer, part, dt, stateTable, predFlag, scaleFlag)
    local state = stateTable or AimState
    local pos = part.Position
    if not getFlag(predFlag or "AimPrediction", true) then
        state.SmoothedVel = Vector3.new(0, 0, 0)
        state.HasVel = false
        return pos
    end

    local character = targetPlayer and targetPlayer.Character or part.Parent
    local rawVel = readCharacterLinearVelocity(character, part)
    if not state.HasVel then
        state.SmoothedVel = rawVel
        state.HasVel = true
    else
        local velBlend = 1 - math.exp(-math.min(math.max(dt, 0.0001), 0.1) * 14)
        state.SmoothedVel = state.SmoothedVel:Lerp(rawVel, velBlend)
    end

    local scale = math.clamp(tonumber(getFlag(scaleFlag or "AimPredictionScale", 0.04)) or 0.04, 0, 0.25)
    local lead = state.SmoothedVel * scale
    local leadMag = lead.Magnitude
    if leadMag > 12 then
        lead = lead * (12 / leadMag)
    end
    return pos + lead
end

local function isValidAimTarget(player, camera, aimOrigin, fov, entry)
    local character, humanoid, root, cache = AimState.GetTargetData(player, entry, "AimTeamCheck")
    if not character then
        return false
    end
    local maxDist = tonumber(getFlag("AimMaxDistance", 1000)) or 1000
    if maxDist ~= maxDist then
        maxDist = 1000
    end
    local worldDist = (root.Position - camera.CFrame.Position).Magnitude
    if worldDist > maxDist then
        return false
    end
    local part, sp, knownFovDist = resolveTargetBone(character, camera, aimOrigin, cache)
    if not part or not sp or sp.Z <= 0 then
        return false
    end
    local fovDist = knownFovDist or (Vector2.new(sp.X, sp.Y) - aimOrigin).Magnitude
    if fovDist > fov then
        return false
    end
    if not isAimPartVisible(camera, character, part) then
        return false
    end
    return true, part, fovDist, worldDist, humanoid.Health
end

local function pickAimTarget(camera, aimOrigin, fov)
    if getFlag("AimSticky", true) and AimState.Target then
        local stickyEntry = EspState.Entries[AimState.Target]
        local ok, part = isValidAimTarget(AimState.Target, camera, aimOrigin, fov * 1.15 + 8, stickyEntry)
        if ok then
            return AimState.Target, part
        end
    end

    local priority = getFlag("AimPriority", "Crosshair")
    local bestPlayer, bestPart = nil, nil
    local bestScore = math.huge

    for player, entry in pairs(EspState.Entries) do
        local ok, part, fovDist, worldDist, hp = isValidAimTarget(player, camera, aimOrigin, fov, entry)
        if ok then
            local score = fovDist
            if priority == "Distance" then
                score = worldDist
            elseif priority == "Health" then
                score = hp
            end
            if score < bestScore then
                bestScore = score
                bestPlayer = player
                bestPart = part
            end
        end
    end

    return bestPlayer, bestPart
end

local FOVState = {
    Gui = nil,
    Circle = nil,
    Stroke = nil,
    FillGrad = nil,
    StrokeGrad = nil,
    AimVis = false,
    SilentVis = false,
    Rot = 0,
    Color1 = nil,
    Color2 = nil,
    Seq = nil,
    LastStyle = nil,
    LastX = nil,
    LastY = nil,
    LastR = nil,
    LastFillT = nil,
    LastOutT = nil,
    LastThick = nil,
    LastRot = nil,
}

local function ensureFovGui()
    if FOVState.Gui and FOVState.Gui.Parent then
        return
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = "\0"
    gui.IgnoreGuiInset = true
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 5
    gui.Enabled = false
    gui.Parent = gethui()

    local circle = Instance.new("Frame")
    circle.Name = "\0"
    circle.AnchorPoint = Vector2.new(0.5, 0.5)
    circle.Position = UDim2.fromScale(0.5, 0.5)
    circle.BackgroundColor3 = Color3.new(1, 1, 1)
    circle.BackgroundTransparency = 1
    circle.BorderSizePixel = 0
    circle.Visible = false
    circle.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = circle

    local fillGrad = Instance.new("UIGradient")
    fillGrad.Parent = circle

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.new(1, 1, 1)
    stroke.Thickness = 1
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = circle

    local strokeGrad = Instance.new("UIGradient")
    strokeGrad.Parent = stroke

    FOVState.Gui = gui
    FOVState.Circle = circle
    FOVState.Stroke = stroke
    FOVState.FillGrad = fillGrad
    FOVState.StrokeGrad = strokeGrad
    FOVState.Seq = nil
    FOVState.LastX = nil
    FOVState.LastR = nil
end

FOVState.SyncGuiEnabled = function()
    if FOVState.Gui then
        local shouldEnable = (FOVState.AimVis == true) or (FOVState.SilentVis == true)
        if FOVState.Gui.Enabled ~= shouldEnable then
            FOVState.Gui.Enabled = shouldEnable
        end
    end
end

local function destroyFovGui()
    FOVState.AimVis = false
    FOVState.SilentVis = false
    if FOVState.Gui then
        pcall(function() FOVState.Gui:Destroy() end)
        FOVState.Gui = nil
        FOVState.Circle = nil
        FOVState.Stroke = nil
        FOVState.FillGrad = nil
        FOVState.StrokeGrad = nil
        FOVState.Seq = nil
        FOVState.LastStyle = nil
        FOVState.LastX = nil
        FOVState.LastY = nil
        FOVState.LastR = nil
    end
end

local function getEffectiveFovPx(camera)
    local raw = tonumber(getFlag("AimFOV", 150)) or 150
    if raw ~= raw then raw = 150 end
    local fm = getFlag("AimFOVMode", "Pixels")
    if fm == "Degrees" or fm == "Angular (Deg)" then
        local vp = camera.ViewportSize
        local maxPx = math.max(vp.X, vp.Y) * 2
        return math.clamp(fovToPixels(camera, math.clamp(raw, 1, 179)), 4, math.max(4, maxPx))
    end
    return math.max(4, raw)
end

local function updateAimbot(dt)
    local dtSafe = math.min(math.max(dt or 0, 0.0001), 0.1)
    local camera = Workspace.CurrentCamera
    if not EspState.Active or not camera then
        if FOVCircle and FOVCircle.Visible then FOVCircle.Visible = false end
        if FOVOutline and FOVOutline.Visible then FOVOutline.Visible = false end
        FOVState.AimVis = false
        if FOVState.Circle and FOVState.Circle.Visible then FOVState.Circle.Visible = false end
        FOVState.SyncGuiEnabled()
        FOVState.LastStyle = nil
        return
    end

    local enabled = getFlag("AimEnabled", false)
    local method = getFlag("AimMethod", "Auto")
    local mouseBehavior = UserInputService.MouseBehavior
    local useMouse = (method == "Mouse" or (method == "Auto" and mouseBehavior == Enum.MouseBehavior.LockCenter)) and typeof(mousemoverel) == "function"
    local fov = getEffectiveFovPx(camera)
    local aimOrigin = getAimOrigin(camera, not useMouse)

    local showFov = enabled and getFlag("AimShowFOV", true)
    local fovStyle = getFlag("AimFOVStyle", "Solid")
    local fovColor1 = getColorFlag("AimFOVColor", Color3.fromRGB(255, 255, 255))
    local fovColor2 = getColorFlag("AimFOVColor2", Color3.fromRGB(130, 160, 225))
    local fillTrans = math.clamp(tonumber(getFlag("AimFOVFillTrans", 1)) or 1, 0, 1)
    local outTrans = math.clamp(tonumber(getFlag("AimFOVOutlineTrans", 0.35)) or 0.35, 0, 1)
    local fovThick = math.max(1, math.floor(math.clamp(tonumber(getFlag("AimFOVThickness", 1)) or 1, 1, 5) + 0.5))
    local spinSpeed = tonumber(getFlag("AimFOVSpin", 0)) or 0
    local fovR = math.max(4, math.floor(fov + 0.5))
    local ox, oy = math.floor(aimOrigin.X + 0.5), math.floor(aimOrigin.Y + 0.5)
    local snappedOrigin = Vector2.new(ox, oy)
    local menuVisible = Library.IsMenuGuiVisible()
    local isGrad = (fovStyle == "Gradient" or fovStyle == "Gradient Ring")
    local useGuiFov = showFov and (isGrad or menuVisible or not (FOVCircle and FOVOutline))

    if useGuiFov then
        ensureFovGui()
        if FOVCircle and FOVCircle.Visible then FOVCircle.Visible = false end
        if FOVOutline and FOVOutline.Visible then FOVOutline.Visible = false end
        local targetStyle = isGrad and "Gradient" or "GuiSolid"
        local styleChanged = (FOVState.LastStyle ~= targetStyle)
        FOVState.LastStyle = targetStyle
        FOVState.AimVis = true
        if not FOVState.Circle.Visible then
            FOVState.Circle.Visible = true
        end
        FOVState.SyncGuiEnabled()

        if isGrad then
            if styleChanged then
                FOVState.FillGrad.Enabled = true
                FOVState.StrokeGrad.Enabled = true
                FOVState.Stroke.Color = Color3.new(1, 1, 1)
                FOVState.LastFillT = nil
                FOVState.LastOutT = nil
                FOVState.LastThick = nil
            end
            if spinSpeed ~= 0 then
                FOVState.Rot = (FOVState.Rot + spinSpeed * dtSafe) % 360
            end
            if not FOVState.Seq or FOVState.Color1 ~= fovColor1 or FOVState.Color2 ~= fovColor2 then
                FOVState.Color1 = fovColor1
                FOVState.Color2 = fovColor2
                FOVState.Seq = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, fovColor1),
                    ColorSequenceKeypoint.new(1, fovColor2),
                })
                FOVState.FillGrad.Color = FOVState.Seq
                FOVState.StrokeGrad.Color = FOVState.Seq
            end
            if FOVState.LastFillT ~= fillTrans then
                FOVState.LastFillT = fillTrans
                FOVState.Circle.BackgroundTransparency = fillTrans
            end
            if FOVState.LastRot ~= FOVState.Rot then
                FOVState.LastRot = FOVState.Rot
                FOVState.FillGrad.Rotation = FOVState.Rot
                FOVState.StrokeGrad.Rotation = FOVState.Rot
            end
        else
            if styleChanged then
                FOVState.FillGrad.Enabled = false
                FOVState.StrokeGrad.Enabled = false
                FOVState.Color1 = nil
                FOVState.LastFillT = nil
                FOVState.LastOutT = nil
                FOVState.LastThick = nil
            end
            if FOVState.LastFillT ~= 1 then
                FOVState.LastFillT = 1
                FOVState.Circle.BackgroundTransparency = 1
            end
            if FOVState.Color1 ~= fovColor1 then
                FOVState.Color1 = fovColor1
                FOVState.Stroke.Color = fovColor1
            end
        end

        if styleChanged or FOVState.LastX ~= ox or FOVState.LastY ~= oy then
            FOVState.LastX = ox
            FOVState.LastY = oy
            FOVState.Circle.Position = UDim2.fromOffset(ox, oy)
        end
        if styleChanged or FOVState.LastR ~= fovR then
            FOVState.LastR = fovR
            FOVState.Circle.Size = UDim2.fromOffset(fovR * 2, fovR * 2)
        end
        if FOVState.LastThick ~= fovThick then
            FOVState.LastThick = fovThick
            FOVState.Stroke.Thickness = fovThick
        end
        if FOVState.LastOutT ~= outTrans then
            FOVState.LastOutT = outTrans
            FOVState.Stroke.Transparency = outTrans
        end
    elseif showFov and FOVCircle and FOVOutline then
        FOVState.AimVis = false
        if FOVState.Circle and FOVState.Circle.Visible then
            FOVState.Circle.Visible = false
        end
        FOVState.SyncGuiEnabled()
        if FOVState.LastStyle ~= "Drawing" or FOVState.LastX ~= ox or FOVState.LastY ~= oy then
            FOVState.LastX = ox
            FOVState.LastY = oy
            FOVCircle.Position = snappedOrigin
            FOVOutline.Position = snappedOrigin
        end
        if FOVState.LastStyle ~= "Drawing" or FOVState.LastR ~= fovR then
            FOVState.LastR = fovR
            FOVCircle.Radius = fovR
            FOVOutline.Radius = fovR
        end
        if FOVState.LastStyle ~= "Drawing" or FOVState.Color1 ~= fovColor1 then
            FOVState.Color1 = fovColor1
            FOVCircle.Color = fovColor1
        end
        if FOVState.LastStyle ~= "Drawing" or FOVState.LastThick ~= fovThick then
            FOVState.LastThick = fovThick
            FOVCircle.Thickness = fovThick
            FOVOutline.Thickness = fovThick + 2
        end
        if FOVState.LastStyle ~= "Drawing" or FOVState.LastOutT ~= outTrans then
            FOVState.LastOutT = outTrans
            local drawAlpha = 1 - outTrans
            FOVCircle.Transparency = drawAlpha
            FOVOutline.Transparency = drawAlpha * 0.55
        end
        if FOVState.LastStyle ~= "Drawing" then
            FOVCircle.Visible = true
            FOVOutline.Visible = true
            FOVState.LastStyle = "Drawing"
        end
    elseif FOVState.LastStyle ~= nil or FOVState.AimVis then
        if FOVCircle then FOVCircle.Visible = false end
        if FOVOutline then FOVOutline.Visible = false end
        FOVState.AimVis = false
        if FOVState.Circle and FOVState.Circle.Visible then FOVState.Circle.Visible = false end
        FOVState.SyncGuiEnabled()
        FOVState.LastStyle = nil
    end

    if not enabled or Library.WindowOpenState or not isAimKeyActive() then
        AimState.Target = nil
        AimState.TargetPart = nil
        AimState.SmoothedVel = Vector3.new(0, 0, 0)
        AimState.HasVel = false
        AimState.RemX = 0
        AimState.RemY = 0
        return
    end

    local target, part = pickAimTarget(camera, aimOrigin, fov)
    if not target or not part then
        AimState.Target = nil
        AimState.TargetPart = nil
        AimState.SmoothedVel = Vector3.new(0, 0, 0)
        AimState.HasVel = false
        AimState.RemX = 0
        AimState.RemY = 0
        return
    end

    if target ~= AimState.Target then
        AimState.Target = target
        AimState.AcquireTime = os.clock()
        AimState.SmoothedVel = Vector3.new(0, 0, 0)
        AimState.HasVel = false
        AimState.RemX = 0
        AimState.RemY = 0
    end
    AimState.TargetPart = part

    local aimWorld = getPredictedPosition(target, part, dtSafe, AimState, "AimPrediction", "AimPredictionScale")

    local humanizer = getFlag("AimHumanizer", true)
    if humanizer then
        local delaySec = (tonumber(getFlag("AimReactionDelay", 35)) or 35) / 1000
        if (os.clock() - AimState.AcquireTime) < delaySec then
            return
        end
    end

    local sp = camera:WorldToViewportPoint(aimWorld)
    if sp.Z <= 0 then
        return
    end

    local deltaX = sp.X - aimOrigin.X
    local deltaY = sp.Y - aimOrigin.Y
    local distPx = math.sqrt(deltaX * deltaX + deltaY * deltaY)

    local smooth = math.max(1, tonumber(getFlag("AimSmoothness", 14)) or 14)
    local closureFactor = 1
    local jx, jy = 0, 0
    if humanizer then
        local deadzone = math.max(0, tonumber(getFlag("AimDeadzone", 4.0)) or 4.0)
        if deadzone > 0 and distPx <= deadzone * 0.25 then
            AimState.RemX = 0
            AimState.RemY = 0
            return
        end

        local curve = getFlag("AimCurve", "Exponential")
        if smooth <= 1.001 then
            closureFactor = 1
        elseif curve == "Linear" then
            local maxStepPx = (2400 / smooth) * dtSafe
            closureFactor = math.min(1, maxStepPx / math.max(distPx, 0.001))
        elseif curve == "Cubic" then
            local distNorm = math.clamp(distPx / math.max(fov, 1), 0, 1)
            local rate = (60 / smooth) * (0.35 + 1.45 * distNorm * distNorm)
            closureFactor = 1 - math.exp(-dtSafe * rate)
        else
            local rate = 60 / smooth
            closureFactor = 1 - math.exp(-dtSafe * rate)
        end

        if deadzone > 0 and distPx < deadzone then
            local t = (distPx - deadzone * 0.25) / (deadzone * 0.75)
            closureFactor = closureFactor * t * t * (3 - 2 * t)
        end

        local jitter = tonumber(getFlag("AimJitter", 0.12)) or 0
        if jitter > 0 then
            local jScale = math.clamp(distPx / 25, 0.25, 1) * math.min(dtSafe * 60, 1.5)
            local t = os.clock() * 7.5
            local nx = type(math.noise) == "function" and (math.noise(t, 0.37) * 2) or math.sin(t * 1.7)
            local ny = type(math.noise) == "function" and (math.noise(0.73, t) * 2) or math.cos(t * 1.3)
            jx = nx * jitter * jScale
            jy = ny * jitter * jScale
        end
    end

    closureFactor = math.clamp(closureFactor, 0.001, 1)

    if useMouse then
        local stepX = deltaX * closureFactor + jx
        local stepY = deltaY * closureFactor + jy
        if mouseBehavior ~= Enum.MouseBehavior.Default then
            local sensInv = 1 / AimState.GetMouseSensitivity()
            stepX = stepX * sensInv
            stepY = stepY * sensInv
        end
        local moveX = stepX + AimState.RemX
        local moveY = stepY + AimState.RemY
        local intX = moveX >= 0 and math.floor(moveX + 0.5) or math.ceil(moveX - 0.5)
        local intY = moveY >= 0 and math.floor(moveY + 0.5) or math.ceil(moveY - 0.5)
        AimState.RemX = moveX - intX
        AimState.RemY = moveY - intY
        if intX ~= 0 or intY ~= 0 then
            mousemoverel(intX, intY)
        end
    else
        local camCF = camera.CFrame
        local camPos = camCF.Position
        local upScale = camCF.UpVector.Magnitude
        local baseCF = math.abs(upScale - 1) > 0.002 and CFrame.lookAt(camPos, camPos + camCF.LookVector) or camCF
        local aimPoint = aimWorld
        if jx ~= 0 or jy ~= 0 then
            local halfFov = math.rad(math.clamp(camera.FieldOfView * 0.5, 0.5, 89.5))
            local focalY = (camera.ViewportSize.Y * 0.5) / math.tan(halfFov)
            if focalY > 1 then
                local distW = (aimWorld - camPos).Magnitude
                local pxToWorld = distW / focalY
                aimPoint = aimWorld + baseCF.RightVector * (jx * pxToWorld) - baseCF.UpVector * (jy * pxToWorld)
            end
        end
        local toAim = aimPoint - camPos
        if toAim.Magnitude > 0.001 then
            local targetCF = CFrame.lookAt(camPos, aimPoint)
            local lerpedCF = baseCF:Lerp(targetCF, closureFactor)
            if math.abs(upScale - 1) > 0.002 then
                lerpedCF = lerpedCF * CFrame.new(0, 0, 0, 1, 0, 0, 0, upScale, 0, 0, 0, 1)
            end
            camera.CFrame = lerpedCF
        end
    end
end

--#region Shaders & World
local FULLSCREEN_VERTEX_HLSL = [[
struct VSOut
{
    float4 pos : SV_POSITION;
    float2 uv  : TEXCOORD0;
};

VSOut main(uint id : SV_VertexID)
{
    VSOut o;
    o.uv  = float2((id << 1) & 2, id & 2);
    o.pos = float4(o.uv * float2(2.0, -2.0) + float2(-1.0, 1.0), 0.0, 1.0);
    return o;
}
]]

local SCENE_PIXEL_HLSL = [[
Texture2D    Scene  : register(t0);
SamplerState Linear : register(s0);

cbuffer Params : register(b0)
{
    float  time;
    float2 resolution;
    float2 mouse;
};

cbuffer User : register(b1)
{
    float  mode;
    float  bloomStrength;
    float  bloomThresh;
    float  bloomRadius;
    float  caStrength;
    float  vignetteStr;
    float  saturation;
    float  contrast;
    float  brightness;
    float  sharpen;
    float  scanlines;
    float  grain;
    float  pixelate;
    float  tintAmount;
    float3 tintColor;
    float3 vignetteColor;
};

float hash12(float2 p)
{
    float3 p3 = frac(float3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return frac((p3.x + p3.y) * p3.z);
}

float3 thermalPalette(float t)
{
    float3 c0 = float3(0.05, 0.04, 0.28);
    float3 c1 = float3(0.45, 0.06, 0.62);
    float3 c2 = float3(0.95, 0.22, 0.08);
    float3 c3 = float3(1.00, 0.86, 0.18);
    float3 c4 = float3(1.00, 1.00, 0.96);
    float3 col = lerp(c0, c1, smoothstep(0.00, 0.28, t));
    col = lerp(col, c2, smoothstep(0.28, 0.56, t));
    col = lerp(col, c3, smoothstep(0.56, 0.82, t));
    col = lerp(col, c4, smoothstep(0.82, 1.00, t));
    return col;
}

float4 main(float4 pos : SV_Position, float2 uv : TEXCOORD0) : SV_Target
{
    float2 res = max(resolution, float2(1.0, 1.0));
    int m = (int)(mode + 0.5);
    float2 suv = uv;

    // CRT barrel distortion
    if (m == 2)
    {
        float2 c = suv * 2.0 - 1.0;
        float2 offset = abs(c.yx) / float2(5.2, 4.4);
        c = c + c * offset * offset;
        suv = c * 0.5 + 0.5;
    }

    // VHS horizontal tracking warp
    if (m == 3)
    {
        float wave = sin(suv.y * 24.0 + time * 9.0) * 0.0012;
        float bar = smoothstep(0.94, 1.0, sin(suv.y * 4.5 - time * 2.4));
        suv.x += wave + bar * (hash12(float2(floor(suv.y * 120.0), floor(time * 24.0))) - 0.5) * 0.018;
    }

    float px = max(pixelate, 0.0);
    float2 grid = max(res / max(px, 1.0), float2(1.0, 1.0));
    float2 puv = (px >= 1.0) ? ((floor(suv * grid) + 0.5) / grid) : suv;

    // Chromatic aberration
    float2 caDir = (puv - 0.5) * (caStrength / res.x) * 2.2;
    float r = Scene.Sample(Linear, saturate(puv + caDir)).r;
    float g = Scene.Sample(Linear, saturate(puv)).g;
    float b = Scene.Sample(Linear, saturate(puv - caDir)).b;
    float3 col = float3(r, g, b);

    // Unsharp sharpen (4-tap)
    if (sharpen > 0.001)
    {
        float2 texel = 1.0 / res;
        float3 n0 = Scene.Sample(Linear, saturate(puv + float2(texel.x, 0.0))).rgb;
        float3 n1 = Scene.Sample(Linear, saturate(puv - float2(texel.x, 0.0))).rgb;
        float3 n2 = Scene.Sample(Linear, saturate(puv + float2(0.0, texel.y))).rgb;
        float3 n3 = Scene.Sample(Linear, saturate(puv - float2(0.0, texel.y))).rgb;
        float3 blurAvg = (n0 + n1 + n2 + n3) * 0.25;
        col = col + (col - blurAvg) * sharpen;
    }

    // 8-tap bright-pass GPU Bloom
    if (bloomStrength > 0.001)
    {
        float2 bStep = max(bloomRadius, 0.5) / res;
        float2 bDirs[8] = {
            float2( 1.0,  0.0), float2(-1.0,  0.0),
            float2( 0.0,  1.0), float2( 0.0, -1.0),
            float2( 0.707,  0.707), float2(-0.707,  0.707),
            float2( 0.707, -0.707), float2(-0.707, -0.707)
        };
        float3 bloomAcc = float3(0.0, 0.0, 0.0);
        [unroll]
        for (int i = 0; i < 8; i++)
        {
            float3 s1 = Scene.Sample(Linear, saturate(puv + bDirs[i] * bStep)).rgb;
            float3 s2 = Scene.Sample(Linear, saturate(puv + bDirs[i] * bStep * 2.1)).rgb;
            float l1 = dot(s1, float3(0.2126, 0.7152, 0.0722));
            float l2 = dot(s2, float3(0.2126, 0.7152, 0.0722));
            bloomAcc += s1 * smoothstep(bloomThresh, min(bloomThresh + 0.28, 1.0), l1);
            bloomAcc += s2 * smoothstep(bloomThresh, min(bloomThresh + 0.28, 1.0), l2) * 0.65;
        }
        col += (bloomAcc / 13.2) * bloomStrength;
    }

    // Saturation, contrast, brightness
    float lum = dot(col, float3(0.2126, 0.7152, 0.0722));
    col = lerp(float3(lum, lum, lum), col, saturation);
    col = (col - 0.5) * contrast + 0.5;
    col = col * brightness;

    // Mode-specific color grades
    if (m == 4)
    {
        // Night Vision phosphor curve
        float nv = pow(saturate(dot(col, float3(0.299, 0.587, 0.114))), 0.85);
        col = float3(nv * 0.25, nv * 1.15, nv * 0.32);
    }
    else if (m == 5)
    {
        // Thermal false-color map
        float heat = saturate(dot(col, float3(0.2126, 0.7152, 0.0722)));
        col = thermalPalette(heat);
    }
    else if (m == 6)
    {
        // Noir
        float bw = saturate(dot(col, float3(0.299, 0.587, 0.114)));
        col = float3(bw, bw, bw);
    }
    else if (m == 8)
    {
        // Cryo Frost edge shimmer
        float edge = smoothstep(0.32, 0.95, length(suv - 0.5));
        float frost = hash12(floor(suv * res * 0.5)) * edge * 0.12;
        col += float3(frost * 0.7, frost * 0.95, frost);
    }

    // Color tint
    col = lerp(col, col * tintColor, saturate(tintAmount));

    // Scanlines
    float sl = 1.0 - saturate(scanlines) * 0.35 * (0.5 + 0.5 * sin(suv.y * res.y * 3.14159));
    col *= sl;

    // Film grain
    float n = (hash12(suv * res + frac(time * 60.0) * 131.0) - 0.5) * grain;
    col += float3(n, n, n);

    // Vignette
    float vig = smoothstep(0.32, 1.02, length((suv - 0.5) * float2(1.22, 1.0)));
    col = lerp(col, col * vignetteColor * 0.35 + vignetteColor * 0.06, saturate(vig * vignetteStr));

    // CRT outer border mask
    if (m == 2 && (suv.x < 0.0 || suv.x > 1.0 || suv.y < 0.0 || suv.y > 1.0))
    {
        col = float3(0.0, 0.0, 0.0);
    }

    // Keep b0 layout active
    float mTouch = saturate(length(mouse) * 0.0);
    col += mTouch;

    return float4(saturate(col), 1.0);
}
]]

local RETICLE_PIXEL_HLSL = [[
cbuffer Params : register(b0)
{
    float  time;
    float2 resolution;
    float2 mouse;
};

cbuffer User : register(b1)
{
    float  reticleStyle;
    float  radius;
    float  thickness;
    float  spinSpeed;
    float  opacity;
    float3 colorA;
    float3 colorB;
};

float4 main(float4 pos : SV_Position, float2 uv : TEXCOORD0) : SV_Target
{
    float2 boxPx = (uv - 0.5) * 128.0;
    float dist = length(boxPx);
    float angle = atan2(boxPx.y, boxPx.x) + time * spinSpeed;
    float grad = 0.5 + 0.5 * sin(angle * 2.0 + time * 1.5);
    float3 gradCol = lerp(colorA, colorB, grad);

    int st = (int)(reticleStyle + 0.5);
    float alpha = 0.0;
    float3 col = gradCol;

    if (st == 0)
    {
        // Ring + inner dot + soft halo
        float ring = 1.0 - smoothstep(thickness * 0.5, thickness * 0.5 + 1.2, abs(dist - radius));
        float arcMask = smoothstep(-0.15, 0.25, sin(angle * 3.0));
        float halo = exp(-abs(dist - radius) * 0.35) * 0.45;
        float dotMask = 1.0 - smoothstep(1.4, 2.5, dist);
        alpha = saturate(ring * (0.35 + 0.65 * arcMask) + halo + dotMask);
    }
    else if (st == 1)
    {
        // Crosshair ticks
        float c = cos(time * spinSpeed);
        float s = sin(time * spinSpeed);
        float2 rp = float2(boxPx.x * c - boxPx.y * s, boxPx.x * s + boxPx.y * c);
        float inBand = step(radius * 0.45, dist) * (1.0 - step(radius * 1.15, dist));
        float tickX = (1.0 - smoothstep(thickness * 0.5, thickness * 0.5 + 1.1, abs(rp.y))) * inBand;
        float tickY = (1.0 - smoothstep(thickness * 0.5, thickness * 0.5 + 1.1, abs(rp.x))) * inBand;
        float ring = (1.0 - smoothstep(0.8, 1.8, abs(dist - radius * 0.78))) * 0.4;
        float dotMask = 1.0 - smoothstep(1.2, 2.2, dist);
        alpha = saturate(max(tickX, tickY) + ring + dotMask);
    }
    else
    {
        // Pulse
        float pulseR = radius + sin(time * (2.0 + spinSpeed * 2.0)) * 3.0;
        float ring = 1.0 - smoothstep(thickness * 0.5, thickness * 0.5 + 1.4, abs(dist - pulseR));
        float glow = exp(-abs(dist - pulseR) * 0.28) * 0.65;
        float core = 1.0 - smoothstep(1.8, 3.2, dist);
        alpha = saturate(ring + glow + core);
    }

    alpha *= saturate(opacity);
    col = col + mouse.x * 0.0 + resolution.x * 0.0;
    return float4(col * alpha, alpha);
}
]]

local ShaderState = {
    Supported = false,
    Scene = nil,
    Reticle = nil,
    LastMode = 1,
    LastScene = {},
    LastReticle = {},
    LastReticleOrigin = nil,
    SceneVisible = false,
    ReticleVisible = false,
    FallbackCC = nil,
    FallbackBloom = nil,
    FallbackGui = nil,
    VignetteHolder = nil,
    VignetteEdges = nil,
    ScanlineHolder = nil,
    ScanlineBars = nil,
    FallbackReticleRoot = nil,
    FallbackReticleRing = nil,
    FallbackReticleStroke = nil,
    FallbackReticleGrad = nil,
    FallbackReticleDot = nil,
    FallbackReticleArms = nil,
    FallbackReticleRot = 0,
    FallbackReticlePhase = 0,
    FallbackCache = {},
}

function ShaderState.SetUniform(shader, cache, key, val)
    if cache[key] == val then
        return
    end
    local ok = pcall(function()
        shader:Set(key, val)
    end)
    if ok then
        cache[key] = val
    end
end

function ShaderState.EnsureFallbackGui()
    if ShaderState.FallbackGui and ShaderState.FallbackGui.Parent then
        return ShaderState.FallbackGui
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = "\0"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 1
    gui.Enabled = false
    gui.Parent = gethui()

    local vigHolder = Instance.new("Frame")
    vigHolder.Name = "\0"
    vigHolder.Size = UDim2.fromScale(1, 1)
    vigHolder.BackgroundTransparency = 1
    vigHolder.BorderSizePixel = 0
    vigHolder.Visible = false
    vigHolder.ZIndex = 1
    vigHolder.Parent = gui

    local edgeSpecs = {
        { pos = UDim2.fromScale(0, 0), size = UDim2.fromScale(1, 0.28), rot = 90 },
        { pos = UDim2.fromScale(0, 0.72), size = UDim2.fromScale(1, 0.28), rot = -90 },
        { pos = UDim2.fromScale(0, 0), size = UDim2.fromScale(0.22, 1), rot = 0 },
        { pos = UDim2.fromScale(0.78, 0), size = UDim2.fromScale(0.22, 1), rot = 180 },
    }
    local vigEdges = table.create(4)
    for i, spec in ipairs(edgeSpecs) do
        local f = Instance.new("Frame")
        f.Name = "\0"
        f.Position = spec.pos
        f.Size = spec.size
        f.BorderSizePixel = 0
        f.BackgroundColor3 = Color3.new(0, 0, 0)
        f.BackgroundTransparency = 0
        f.ZIndex = 1
        f.Parent = vigHolder
        local grad = Instance.new("UIGradient")
        grad.Rotation = spec.rot
        grad.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.35),
            NumberSequenceKeypoint.new(0.55, 0.85),
            NumberSequenceKeypoint.new(1, 1),
        })
        grad.Parent = f
        vigEdges[i] = { Frame = f, Grad = grad }
    end

    local scanHolder = Instance.new("Frame")
    scanHolder.Name = "\0"
    scanHolder.Size = UDim2.fromScale(1, 1)
    scanHolder.BackgroundTransparency = 1
    scanHolder.BorderSizePixel = 0
    scanHolder.Visible = false
    scanHolder.ZIndex = 2
    scanHolder.Parent = gui

    local scanCount = 72
    local scanBars = table.create(scanCount)
    for i = 1, scanCount do
        local bar = Instance.new("Frame")
        bar.Name = "\0"
        bar.Position = UDim2.new(0, 0, (i - 1) / scanCount, 0)
        bar.Size = UDim2.new(1, 0, 0, 1)
        bar.BorderSizePixel = 0
        bar.BackgroundColor3 = Color3.new(0, 0, 0)
        bar.BackgroundTransparency = 0.85
        bar.ZIndex = 2
        bar.Parent = scanHolder
        scanBars[i] = bar
    end

    local retRoot = Instance.new("Frame")
    retRoot.Name = "\0"
    retRoot.AnchorPoint = Vector2.new(0.5, 0.5)
    retRoot.Position = UDim2.fromScale(0.5, 0.5)
    retRoot.Size = UDim2.fromOffset(0, 0)
    retRoot.BackgroundTransparency = 1
    retRoot.BorderSizePixel = 0
    retRoot.Visible = false
    retRoot.ZIndex = 3
    retRoot.Parent = gui

    local retRing = Instance.new("Frame")
    retRing.Name = "\0"
    retRing.AnchorPoint = Vector2.new(0.5, 0.5)
    retRing.Position = UDim2.fromOffset(0, 0)
    retRing.Size = UDim2.fromOffset(32, 32)
    retRing.BackgroundTransparency = 1
    retRing.BorderSizePixel = 0
    retRing.ZIndex = 3
    retRing.Parent = retRoot

    local retCorner = Instance.new("UICorner")
    retCorner.CornerRadius = UDim.new(1, 0)
    retCorner.Parent = retRing

    local retStroke = Instance.new("UIStroke")
    retStroke.Color = Color3.new(1, 1, 1)
    retStroke.Thickness = 2
    retStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    retStroke.Parent = retRing

    local retGrad = Instance.new("UIGradient")
    retGrad.Parent = retStroke

    local retDot = Instance.new("Frame")
    retDot.Name = "\0"
    retDot.AnchorPoint = Vector2.new(0.5, 0.5)
    retDot.Position = UDim2.fromOffset(0, 0)
    retDot.Size = UDim2.fromOffset(3, 3)
    retDot.BackgroundColor3 = Color3.new(1, 1, 1)
    retDot.BorderSizePixel = 0
    retDot.ZIndex = 4
    retDot.Parent = retRoot
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = retDot

    local retArms = table.create(4)
    for i = 1, 4 do
        local arm = Instance.new("Frame")
        arm.Name = "\0"
        arm.AnchorPoint = Vector2.new(0.5, 0.5)
        arm.BorderSizePixel = 0
        arm.BackgroundColor3 = Color3.new(1, 1, 1)
        arm.Visible = false
        arm.ZIndex = 4
        arm.Parent = retRoot
        retArms[i] = arm
    end

    ShaderState.FallbackGui = gui
    ShaderState.VignetteHolder = vigHolder
    ShaderState.VignetteEdges = vigEdges
    ShaderState.ScanlineHolder = scanHolder
    ShaderState.ScanlineBars = scanBars
    ShaderState.FallbackReticleRoot = retRoot
    ShaderState.FallbackReticleRing = retRing
    ShaderState.FallbackReticleStroke = retStroke
    ShaderState.FallbackReticleGrad = retGrad
    ShaderState.FallbackReticleDot = retDot
    ShaderState.FallbackReticleArms = retArms
    ShaderState.FallbackCache = {}
    return gui
end

function ShaderState.DisableFallbackScene()
    if ShaderState.FallbackCC and ShaderState.FallbackCC.Enabled then
        ShaderState.FallbackCC.Enabled = false
    end
    if ShaderState.FallbackBloom and ShaderState.FallbackBloom.Enabled then
        ShaderState.FallbackBloom.Enabled = false
    end
    if ShaderState.VignetteHolder and ShaderState.VignetteHolder.Visible then
        ShaderState.VignetteHolder.Visible = false
    end
    if ShaderState.ScanlineHolder and ShaderState.ScanlineHolder.Visible then
        ShaderState.ScanlineHolder.Visible = false
    end
    if ShaderState.FallbackGui and ShaderState.FallbackGui.Enabled then
        local retVis = ShaderState.FallbackReticleRoot and ShaderState.FallbackReticleRoot.Visible
        if not retVis then
            ShaderState.FallbackGui.Enabled = false
        end
    end
end

function ShaderState.DisableFallbackReticle()
    if ShaderState.FallbackReticleRoot and ShaderState.FallbackReticleRoot.Visible then
        ShaderState.FallbackReticleRoot.Visible = false
    end
    if ShaderState.FallbackGui and ShaderState.FallbackGui.Enabled then
        local vigVis = ShaderState.VignetteHolder and ShaderState.VignetteHolder.Visible
        local scanVis = ShaderState.ScanlineHolder and ShaderState.ScanlineHolder.Visible
        if not vigVis and not scanVis then
            ShaderState.FallbackGui.Enabled = false
        end
    end
end

function ShaderState.DestroyFallback()
    if ShaderState.FallbackCC then
        pcall(function() ShaderState.FallbackCC:Destroy() end)
        ShaderState.FallbackCC = nil
    end
    if ShaderState.FallbackBloom then
        pcall(function() ShaderState.FallbackBloom:Destroy() end)
        ShaderState.FallbackBloom = nil
    end
    if ShaderState.FallbackGui then
        pcall(function() ShaderState.FallbackGui:Destroy() end)
        ShaderState.FallbackGui = nil
    end
    ShaderState.VignetteHolder = nil
    ShaderState.VignetteEdges = nil
    ShaderState.ScanlineHolder = nil
    ShaderState.ScanlineBars = nil
    ShaderState.FallbackReticleRoot = nil
    ShaderState.FallbackReticleRing = nil
    ShaderState.FallbackReticleStroke = nil
    ShaderState.FallbackReticleGrad = nil
    ShaderState.FallbackReticleDot = nil
    ShaderState.FallbackReticleArms = nil
    ShaderState.FallbackCache = {}
end

if hasDrawing then
    do
        local s, r
        local ok, err = pcall(function()
            s = Drawing.new("Shader")
            s.Vertex = FULLSCREEN_VERTEX_HLSL
            s.Pixel = SCENE_PIXEL_HLSL
            s.Position = Vector2.new(0, 0)
            s.Size = Vector2.new(0, 0)
            s.ZIndex = 0
            s.Visible = false
            s:Create()
            s:Set("mode", 1)

            r = Drawing.new("Shader")
            r.Vertex = FULLSCREEN_VERTEX_HLSL
            r.Pixel = RETICLE_PIXEL_HLSL
            r.Position = Vector2.new(0, 0)
            r.Size = Vector2.new(128, 128)
            r.ZIndex = 2
            r.Visible = false
            r:Create()
            r:Set("reticleStyle", 0)

            ShaderState.Scene = s
            ShaderState.Reticle = r
            ShaderState.Supported = true
        end)
        if not ok then
            if s then safeRemoveDrawing(s) end
            if r then safeRemoveDrawing(r) end
            ShaderState.Scene = nil
            ShaderState.Reticle = nil
            ShaderState.Supported = false
        end
    end
end

local WorldState = {
    Applied = false,
    Saved = nil,
    SavedAtmosphere = nil,
    CreatedBloom = nil,
}

local function captureWorldDefaults()
    if not WorldState.Saved then
        WorldState.Saved = {
            ClockTime = Lighting.ClockTime,
            Brightness = Lighting.Brightness,
            Ambient = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            FogEnd = Lighting.FogEnd,
            FogStart = Lighting.FogStart,
        }
    end
    if not WorldState.SavedAtmosphere or not WorldState.SavedAtmosphere.Instance or not WorldState.SavedAtmosphere.Instance.Parent then
        local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
        if atmo then
            WorldState.SavedAtmosphere = {
                Instance = atmo,
                Density = atmo.Density,
                Haze = atmo.Haze,
            }
        else
            WorldState.SavedAtmosphere = nil
        end
    end
end

local function restoreWorldDefaults()
    if not WorldState.Applied or not WorldState.Saved then
        return
    end
    WorldState.Applied = false
    local saved = WorldState.Saved
    pcall(function()
        Lighting.ClockTime = saved.ClockTime
        Lighting.Brightness = saved.Brightness
        Lighting.Ambient = saved.Ambient
        Lighting.OutdoorAmbient = saved.OutdoorAmbient
        Lighting.FogEnd = saved.FogEnd
        Lighting.FogStart = saved.FogStart
    end)
    if WorldState.SavedAtmosphere and WorldState.SavedAtmosphere.Instance and WorldState.SavedAtmosphere.Instance.Parent then
        pcall(function()
            WorldState.SavedAtmosphere.Instance.Density = WorldState.SavedAtmosphere.Density
            WorldState.SavedAtmosphere.Instance.Haze = WorldState.SavedAtmosphere.Haze
        end)
    end
    if WorldState.CreatedBloom then
        pcall(function()
            WorldState.CreatedBloom:Destroy()
        end)
        WorldState.CreatedBloom = nil
    end
    WorldState.Saved = nil
    WorldState.SavedAtmosphere = nil
end

local function updateShadersAndWorld(dt)
    if not EspState.Active then
        return
    end
    local dtSafe = math.min(math.max(dt or 0, 0.0001), 0.1)

    -- Scene shader (GPU HLSL when supported, native Lighting PostEffects + GUI fallback otherwise)
    local shaderOn = getFlag("ShaderEnabled", false)
    if ShaderState.Supported and ShaderState.Scene then
        local s = ShaderState.Scene
        if shaderOn then
            local presetName = getFlag("ShaderPreset", "Bloom")
            local resolvedPreset = SHADER_PRESETS[presetName] and presetName or LEGACY_SHADER_PRESETS[presetName]
            local preset = resolvedPreset and SHADER_PRESETS[resolvedPreset] or nil
            if preset and preset.mode then
                ShaderState.LastMode = preset.mode
            end
            local mode = preset and preset.mode or (presetName == "Custom" and (ShaderState.LastMode or 1) or 0)
            local tintEnable = getFlag("ShaderTintEnable", true)
            local tintColor = getColorFlag("ShaderTintColor", Color3.fromRGB(145, 200, 255))
            local vigColor = getColorFlag("ShaderVignetteColor", Color3.fromRGB(18, 28, 60))

            if not ShaderState.SceneVisible then
                s.Visible = true
                ShaderState.SceneVisible = true
            end
            local c = ShaderState.LastScene
            local setU = ShaderState.SetUniform
            setU(s, c, "mode", mode)
            setU(s, c, "bloomStrength", tonumber(getFlag("ShaderBloom", 0.85)) or 0)
            setU(s, c, "bloomThresh", tonumber(getFlag("ShaderBloomThresh", 0.58)) or 0.58)
            setU(s, c, "bloomRadius", tonumber(getFlag("ShaderBloomRadius", 3.2)) or 3.2)
            setU(s, c, "caStrength", tonumber(getFlag("ShaderCA", 2.2)) or 0)
            setU(s, c, "vignetteStr", tonumber(getFlag("ShaderVignette", 0.42)) or 0)
            setU(s, c, "saturation", tonumber(getFlag("ShaderSaturation", 1.25)) or 1)
            setU(s, c, "contrast", tonumber(getFlag("ShaderContrast", 1.12)) or 1)
            setU(s, c, "brightness", tonumber(getFlag("ShaderBrightness", 1.04)) or 1)
            setU(s, c, "sharpen", tonumber(getFlag("ShaderSharpen", 0.35)) or 0)
            setU(s, c, "scanlines", tonumber(getFlag("ShaderScanlines", 0)) or 0)
            setU(s, c, "grain", tonumber(getFlag("ShaderGrain", 0.03)) or 0)
            setU(s, c, "pixelate", tonumber(getFlag("ShaderPixelate", 0)) or 0)
            setU(s, c, "tintAmount", tintEnable and (tonumber(getFlag("ShaderTintAmount", 0.18)) or 0) or 0)
            setU(s, c, "tintColor", tintColor)
            setU(s, c, "vignetteColor", vigColor)
        elseif ShaderState.SceneVisible then
            s.Visible = false
            ShaderState.SceneVisible = false
        end
    elseif shaderOn then
        local presetName = getFlag("ShaderPreset", "Bloom")
        local resolvedPreset = SHADER_PRESETS[presetName] and presetName or LEGACY_SHADER_PRESETS[presetName]
        local preset = resolvedPreset and SHADER_PRESETS[resolvedPreset] or nil
        if preset and preset.mode then
            ShaderState.LastMode = preset.mode
        end
        local mode = preset and preset.mode or (presetName == "Custom" and (ShaderState.LastMode or 1) or 1)

        local bloomStr = math.max(0, tonumber(getFlag("ShaderBloom", 0.85)) or 0)
        local bloomThresh = math.clamp(tonumber(getFlag("ShaderBloomThresh", 0.58)) or 0.58, 0.2, 0.95)
        local bloomRadius = math.clamp(tonumber(getFlag("ShaderBloomRadius", 3.2)) or 3.2, 1, 6)
        local satRaw = math.clamp(tonumber(getFlag("ShaderSaturation", 1.25)) or 1, 0, 2)
        local conRaw = math.clamp(tonumber(getFlag("ShaderContrast", 1.12)) or 1, 0.5, 2)
        local briRaw = math.clamp(tonumber(getFlag("ShaderBrightness", 1.04)) or 1, 0.5, 2)
        local tintEnable = getFlag("ShaderTintEnable", true)
        local tintAmt = tintEnable and math.clamp(tonumber(getFlag("ShaderTintAmount", 0.18)) or 0, 0, 1) or 0
        local tintColor = getColorFlag("ShaderTintColor", Color3.fromRGB(145, 200, 255))
        local vigStr = math.clamp(tonumber(getFlag("ShaderVignette", 0.42)) or 0, 0, 1)
        local vigColor = getColorFlag("ShaderVignetteColor", Color3.fromRGB(18, 28, 60))
        local scanStr = math.clamp(tonumber(getFlag("ShaderScanlines", 0)) or 0, 0, 1)

        local ccSat = math.clamp(satRaw - 1, -1, 1)
        local ccCon = math.clamp((conRaw - 1) * 1.1, -1, 2)
        local ccBri = math.clamp((briRaw - 1) * 0.6, -0.5, 0.5)
        local ccTint = tintAmt > 0.001 and Color3.new(1, 1, 1):Lerp(tintColor, tintAmt) or Color3.new(1, 1, 1)

        if presetName ~= "Custom" then
            if mode == 4 then
                ccSat = -0.78
                ccCon = math.clamp(ccCon + 0.18, -1, 2)
                ccBri = math.clamp(ccBri + 0.08, -0.5, 0.5)
                ccTint = Color3.fromRGB(95, 255, 115):Lerp(tintColor, 0.25)
            elseif mode == 5 then
                ccSat = 0.7
                ccCon = math.clamp(ccCon + 0.45, -1, 2)
                ccBri = math.clamp(ccBri + 0.06, -0.5, 0.5)
                ccTint = Color3.fromRGB(255, 130, 75)
            elseif mode == 6 then
                ccSat = -1
                ccCon = math.clamp(ccCon + 0.22, -1, 2)
                ccTint = Color3.new(1, 1, 1)
            elseif mode == 8 then
                ccSat = math.clamp(ccSat - 0.12, -1, 1)
                ccTint = Color3.new(1, 1, 1):Lerp(tintColor, math.max(tintAmt, 0.28))
            end
        end

        if not ShaderState.FallbackCC or not ShaderState.FallbackCC.Parent then
            local cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "\0"
            cc.Parent = Lighting
            ShaderState.FallbackCC = cc
            ShaderState.FallbackCache.ccSet = false
        end
        local cc = ShaderState.FallbackCC
        local fc = ShaderState.FallbackCache
        if not cc.Enabled then cc.Enabled = true end
        if not fc.ccSet or fc.ccSat ~= ccSat then cc.Saturation = ccSat; fc.ccSat = ccSat end
        if not fc.ccSet or fc.ccCon ~= ccCon then cc.Contrast = ccCon; fc.ccCon = ccCon end
        if not fc.ccSet or fc.ccBri ~= ccBri then cc.Brightness = ccBri; fc.ccBri = ccBri end
        if not fc.ccSet or fc.ccTint ~= ccTint then cc.TintColor = ccTint; fc.ccTint = ccTint end
        fc.ccSet = true

        if bloomStr > 0.01 then
            if not ShaderState.FallbackBloom or not ShaderState.FallbackBloom.Parent then
                local bloom = Instance.new("BloomEffect")
                bloom.Name = "\0"
                bloom.Parent = Lighting
                ShaderState.FallbackBloom = bloom
                fc.blSet = false
            end
            local bl = ShaderState.FallbackBloom
            local blInt = math.clamp(bloomStr * 1.15, 0, 4)
            local blThr = math.clamp(0.55 + bloomThresh * 1.1, 0.5, 2.0)
            local blSz = math.clamp(math.floor(bloomRadius * 8 + 0.5), 8, 56)
            if not bl.Enabled then bl.Enabled = true end
            if not fc.blSet or fc.blInt ~= blInt then bl.Intensity = blInt; fc.blInt = blInt end
            if not fc.blSet or fc.blThr ~= blThr then bl.Threshold = blThr; fc.blThr = blThr end
            if not fc.blSet or fc.blSz ~= blSz then bl.Size = blSz; fc.blSz = blSz end
            fc.blSet = true
        elseif ShaderState.FallbackBloom and ShaderState.FallbackBloom.Enabled then
            ShaderState.FallbackBloom.Enabled = false
        end

        local needVig = vigStr > 0.01
        local needScan = scanStr > 0.01
        if needVig or needScan then
            local gui = ShaderState.EnsureFallbackGui()
            if not gui.Enabled then gui.Enabled = true end

            if needVig then
                if not ShaderState.VignetteHolder.Visible then ShaderState.VignetteHolder.Visible = true end
                if fc.vigStr ~= vigStr or fc.vigColor ~= vigColor then
                    fc.vigStr = vigStr
                    fc.vigColor = vigColor
                    local edgeAlpha = math.clamp(1 - vigStr * 0.72, 0.15, 1)
                    local midAlpha = math.clamp(1 - vigStr * 0.22, 0.55, 1)
                    local seq = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, edgeAlpha),
                        NumberSequenceKeypoint.new(0.55, midAlpha),
                        NumberSequenceKeypoint.new(1, 1),
                    })
                    for i = 1, 4 do
                        local e = ShaderState.VignetteEdges[i]
                        e.Frame.BackgroundColor3 = vigColor
                        e.Grad.Transparency = seq
                    end
                end
            elseif ShaderState.VignetteHolder and ShaderState.VignetteHolder.Visible then
                ShaderState.VignetteHolder.Visible = false
            end

            if needScan then
                if not ShaderState.ScanlineHolder.Visible then ShaderState.ScanlineHolder.Visible = true end
                if fc.scanStr ~= scanStr then
                    fc.scanStr = scanStr
                    local barTrans = math.clamp(1 - scanStr * 0.24, 0.65, 1)
                    local bars = ShaderState.ScanlineBars
                    for i = 1, #bars do
                        bars[i].BackgroundTransparency = barTrans
                    end
                end
            elseif ShaderState.ScanlineHolder and ShaderState.ScanlineHolder.Visible then
                ShaderState.ScanlineHolder.Visible = false
            end
        else
            if ShaderState.VignetteHolder and ShaderState.VignetteHolder.Visible then
                ShaderState.VignetteHolder.Visible = false
            end
            if ShaderState.ScanlineHolder and ShaderState.ScanlineHolder.Visible then
                ShaderState.ScanlineHolder.Visible = false
            end
        end
    else
        ShaderState.DisableFallbackScene()
    end

    -- Reticle shader (GPU HLSL when supported, GUI fallback otherwise)
    local reticleOn = getFlag("ShaderReticleEnabled", false)
    if ShaderState.Supported and ShaderState.Reticle then
        local r = ShaderState.Reticle
        local camera = Workspace.CurrentCamera
        if reticleOn and camera then
            local origin = getAimOrigin(camera)
            local styleName = getFlag("ShaderReticleStyle", "Ring")
            local styleIdx = (styleName == "Cross" or styleName == "Spinning Cross") and 1 or ((styleName == "Pulse" or styleName == "Pulse Core") and 2 or 0)
            local colA = getColorFlag("ShaderReticleColorA", Color3.fromRGB(255, 255, 255))
            local colB = getColorFlag("ShaderReticleColorB", Color3.fromRGB(130, 160, 225))

            if ShaderState.LastReticleOrigin ~= origin then
                r.Position = origin - Vector2.new(64, 64)
                ShaderState.LastReticleOrigin = origin
            end
            if not ShaderState.ReticleVisible then
                r.Visible = true
                ShaderState.ReticleVisible = true
            end
            local c = ShaderState.LastReticle
            local setU = ShaderState.SetUniform
            setU(r, c, "reticleStyle", styleIdx)
            setU(r, c, "radius", tonumber(getFlag("ShaderReticleRadius", 16)) or 16)
            setU(r, c, "thickness", 2.0)
            setU(r, c, "spinSpeed", tonumber(getFlag("ShaderReticleSpeed", 1.6)) or 1.6)
            setU(r, c, "opacity", 1.0)
            setU(r, c, "colorA", colA)
            setU(r, c, "colorB", colB)
        elseif ShaderState.ReticleVisible then
            r.Visible = false
            ShaderState.ReticleVisible = false
        end
    elseif reticleOn then
        local camera = Workspace.CurrentCamera
        if camera then
            local gui = ShaderState.EnsureFallbackGui()
            if not gui.Enabled then gui.Enabled = true end
            local origin = getAimOrigin(camera)
            local ox, oy = math.floor(origin.X + 0.5), math.floor(origin.Y + 0.5)
            local styleName = getFlag("ShaderReticleStyle", "Ring")
            local styleIdx = (styleName == "Cross" or styleName == "Spinning Cross") and 1 or ((styleName == "Pulse" or styleName == "Pulse Core") and 2 or 0)
            local colA = getColorFlag("ShaderReticleColorA", Color3.fromRGB(255, 255, 255))
            local colB = getColorFlag("ShaderReticleColorB", Color3.fromRGB(130, 160, 225))
            local rad = math.clamp(tonumber(getFlag("ShaderReticleRadius", 16)) or 16, 6, 48)
            local spd = tonumber(getFlag("ShaderReticleSpeed", 1.6)) or 1.6

            ShaderState.FallbackReticleRot = (ShaderState.FallbackReticleRot + spd * 65 * dtSafe) % 360
            ShaderState.FallbackReticlePhase = (ShaderState.FallbackReticlePhase + (2 + spd * 2) * dtSafe) % (math.pi * 2)

            local drawR = rad
            if styleIdx == 2 then
                drawR = math.max(4, math.floor(rad + math.sin(ShaderState.FallbackReticlePhase) * 3 + 0.5))
            else
                drawR = math.max(4, math.floor(rad + 0.5))
            end

            local root = ShaderState.FallbackReticleRoot
            local ring = ShaderState.FallbackReticleRing
            local fc = ShaderState.FallbackCache
            if not root.Visible then root.Visible = true end
            if fc.retX ~= ox or fc.retY ~= oy then
                fc.retX, fc.retY = ox, oy
                root.Position = UDim2.fromOffset(ox, oy)
            end
            if fc.retColA ~= colA or fc.retColB ~= colB then
                fc.retColA, fc.retColB = colA, colB
                ShaderState.FallbackReticleGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, colA),
                    ColorSequenceKeypoint.new(1, colB),
                })
                ShaderState.FallbackReticleDot.BackgroundColor3 = colA
                for i = 1, 4 do
                    ShaderState.FallbackReticleArms[i].BackgroundColor3 = colA
                end
            end

            ShaderState.FallbackReticleGrad.Rotation = ShaderState.FallbackReticleRot
            ring.Size = UDim2.fromOffset(drawR * 2, drawR * 2)
            ShaderState.FallbackReticleStroke.Transparency = (styleIdx == 1) and 0.55 or 0.15

            local showArms = (styleIdx == 1)
            root.Rotation = showArms and ShaderState.FallbackReticleRot or 0
            local arms = ShaderState.FallbackReticleArms
            if showArms then
                local armLen = math.max(4, math.floor(drawR * 0.6 + 0.5))
                local armOff = math.floor(drawR * 0.8 + 0.5)
                arms[1].Position = UDim2.fromOffset(0, -armOff); arms[1].Size = UDim2.fromOffset(2, armLen)
                arms[2].Position = UDim2.fromOffset(0, armOff);  arms[2].Size = UDim2.fromOffset(2, armLen)
                arms[3].Position = UDim2.fromOffset(-armOff, 0); arms[3].Size = UDim2.fromOffset(armLen, 2)
                arms[4].Position = UDim2.fromOffset(armOff, 0);  arms[4].Size = UDim2.fromOffset(armLen, 2)
                for i = 1, 4 do arms[i].Visible = true end
            elseif fc.retShowArms then
                for i = 1, 4 do arms[i].Visible = false end
            end
            fc.retShowArms = showArms
        else
            ShaderState.DisableFallbackReticle()
        end
    else
        ShaderState.DisableFallbackReticle()
    end

    -- World lighting
    if getFlag("WorldEnabled", false) then
        captureWorldDefaults()
        WorldState.Applied = true

        local targetTime = tonumber(getFlag("WorldClockTime", 23.5)) or 14
        local targetBright = tonumber(getFlag("WorldBrightness", 1.4)) or 2
        local targetAmbient = getColorFlag("WorldAmbient", Color3.fromRGB(28, 34, 64))
        local targetOutdoor = getColorFlag("WorldOutdoorAmbient", Color3.fromRGB(52, 68, 120))

        if math.abs(Lighting.ClockTime - targetTime) > 0.001 then
            Lighting.ClockTime = targetTime
        end
        if math.abs(Lighting.Brightness - targetBright) > 0.001 then
            Lighting.Brightness = targetBright
        end
        if Lighting.Ambient ~= targetAmbient then
            Lighting.Ambient = targetAmbient
        end
        if Lighting.OutdoorAmbient ~= targetOutdoor then
            Lighting.OutdoorAmbient = targetOutdoor
        end

        if getFlag("WorldNoFog", true) then
            if Lighting.FogEnd ~= 100000 then
                Lighting.FogEnd = 100000
            end
            if Lighting.FogStart ~= 100000 then
                Lighting.FogStart = 100000
            end
            local atmo = WorldState.SavedAtmosphere and WorldState.SavedAtmosphere.Instance
            if atmo and atmo.Parent then
                if atmo.Density ~= 0 then atmo.Density = 0 end
                if atmo.Haze ~= 0 then atmo.Haze = 0 end
            end
        elseif WorldState.Saved then
            if Lighting.FogEnd ~= WorldState.Saved.FogEnd then
                Lighting.FogEnd = WorldState.Saved.FogEnd
            end
            if Lighting.FogStart ~= WorldState.Saved.FogStart then
                Lighting.FogStart = WorldState.Saved.FogStart
            end
            local atmo = WorldState.SavedAtmosphere and WorldState.SavedAtmosphere.Instance
            if atmo and atmo.Parent then
                if atmo.Density ~= WorldState.SavedAtmosphere.Density then
                    atmo.Density = WorldState.SavedAtmosphere.Density
                end
                if atmo.Haze ~= WorldState.SavedAtmosphere.Haze then
                    atmo.Haze = WorldState.SavedAtmosphere.Haze
                end
            end
        end

        if getFlag("WorldBloom", true) then
            if not WorldState.CreatedBloom or not WorldState.CreatedBloom.Parent then
                local bloom = Instance.new("BloomEffect")
                bloom.Name = "\0"
                bloom.Threshold = 0.88
                bloom.Size = 24
                bloom.Parent = Lighting
                WorldState.CreatedBloom = bloom
            end
            local targetIntensity = tonumber(getFlag("WorldBloomIntensity", 1.1)) or 1.1
            if not WorldState.CreatedBloom.Enabled then
                WorldState.CreatedBloom.Enabled = true
            end
            if math.abs(WorldState.CreatedBloom.Intensity - targetIntensity) > 0.001 then
                WorldState.CreatedBloom.Intensity = targetIntensity
            end
        elseif WorldState.CreatedBloom and WorldState.CreatedBloom.Enabled then
            WorldState.CreatedBloom.Enabled = false
        end
    else
        restoreWorldDefaults()
    end
end
--#endregion

--#region Camera & Crosshair
local CamState = {
    FovBound = false,
    AspectBound = false,
    OriginalFov = nil,
    CurrentAspect = 1,
}

local CAM_FOV_BIND = "cam_fov_override"
local CAM_ASPECT_BIND = "cam_aspect_ratio"
local CAM_PRIORITY = Enum.RenderPriority.Camera.Value + 1

local function updateCameraAndAspect(dt)
    if not EspState.Active then
        return
    end

    local camera = Workspace.CurrentCamera
    if getFlag("CamOverrideFov", false) then
        if CamState.OriginalFov == nil and camera then
            CamState.OriginalFov = camera.FieldOfView
        end
        if not CamState.FovBound then
            CamState.FovBound = true
            RunService:BindToRenderStep(CAM_FOV_BIND, CAM_PRIORITY, function()
                local cam = Workspace.CurrentCamera
                if cam and getFlag("CamOverrideFov", false) then
                    cam.FieldOfView = math.clamp(tonumber(getFlag("CamFovValue", 90)) or 90, 30, 120)
                end
            end)
        end
    else
        if CamState.FovBound then
            pcall(function() RunService:UnbindFromRenderStep(CAM_FOV_BIND) end)
            CamState.FovBound = false
        end
        if CamState.OriginalFov ~= nil and camera then
            camera.FieldOfView = CamState.OriginalFov
            CamState.OriginalFov = nil
        end
    end

    local targetAspect = getFlag("CamAspectEnable", false) and (math.clamp(tonumber(getFlag("CamAspectStretch", 75)) or 75, 25, 150) / 100) or 1
    CamState.CurrentAspect = CamState.CurrentAspect + (targetAspect - CamState.CurrentAspect) * (1 - math.exp(-dt * 14))
    if math.abs(CamState.CurrentAspect - 1) > 0.002 then
        if not CamState.AspectBound then
            CamState.AspectBound = true
            RunService:BindToRenderStep(CAM_ASPECT_BIND, CAM_PRIORITY, function()
                local cam = Workspace.CurrentCamera
                if cam and math.abs(CamState.CurrentAspect - 1) > 0.002 then
                    cam.CFrame = cam.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, CamState.CurrentAspect, 0, 0, 0, 1)
                end
            end)
        end
    elseif CamState.AspectBound then
        pcall(function() RunService:UnbindFromRenderStep(CAM_ASPECT_BIND) end)
        CamState.AspectBound = false
    end
end

local function destroyCameraAndAspect()
    if CamState.FovBound then
        pcall(function() RunService:UnbindFromRenderStep(CAM_FOV_BIND) end)
        CamState.FovBound = false
    end
    if CamState.AspectBound then
        pcall(function() RunService:UnbindFromRenderStep(CAM_ASPECT_BIND) end)
        CamState.AspectBound = false
    end
    CamState.CurrentAspect = 1
    local camera = Workspace.CurrentCamera
    if CamState.OriginalFov ~= nil and camera then
        camera.FieldOfView = CamState.OriginalFov
        CamState.OriginalFov = nil
    end
end

local CrossState = {
    Gui = nil,
    Container = nil,
    Spinner = nil,
    Scale = nil,
    Arms = {},
    Dot = nil,
    Strokes = {},
    PosX = 0,
    PosY = 0,
    HasPos = false,
    StartTime = os.clock(),
    Angle = 0,
    SpinPhase = 0,
    EffectPhase = 0,
    Cache = {},
}

local function ensureCrosshair()
    if CrossState.Gui and CrossState.Gui.Parent then
        return
    end
    local gui = Instance.new("ScreenGui")
    gui.Name = "\0"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.DisplayOrder = 9
    gui.Parent = gethui()

    local container = Instance.new("Frame")
    container.Name = "\0"
    container.AnchorPoint = Vector2.new(0.5, 0.5)
    container.Position = UDim2.fromScale(0.5, 0.5)
    container.Size = UDim2.fromOffset(0, 0)
    container.BackgroundTransparency = 1
    container.Parent = gui

    local scale = Instance.new("UIScale")
    scale.Scale = 1
    scale.Parent = container

    local spinner = Instance.new("Frame")
    spinner.Name = "\0"
    spinner.AnchorPoint = Vector2.new(0.5, 0.5)
    spinner.Position = UDim2.fromScale(0.5, 0.5)
    spinner.Size = UDim2.fromOffset(0, 0)
    spinner.BackgroundTransparency = 1
    spinner.Parent = container

    local arms = {}
    local strokes = {}
    for i = 1, 4 do
        local arm = Instance.new("Frame")
        arm.Name = "\0"
        arm.BorderSizePixel = 0
        arm.Parent = spinner
        local s = Instance.new("UIStroke")
        s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        s.LineJoinMode = Enum.LineJoinMode.Miter
        s.Thickness = 1
        s.Parent = arm
        arms[i] = arm
        strokes[i] = s
    end

    local dot = Instance.new("Frame")
    dot.Name = "\0"
    dot.BorderSizePixel = 0
    dot.Parent = container
    local dotStroke = Instance.new("UIStroke")
    dotStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    dotStroke.LineJoinMode = Enum.LineJoinMode.Miter
    dotStroke.Thickness = 1
    dotStroke.Parent = dot
    strokes[5] = dotStroke

    CrossState.Gui = gui
    CrossState.Container = container
    CrossState.Spinner = spinner
    CrossState.Scale = scale
    CrossState.Arms = arms
    CrossState.Dot = dot
    CrossState.Strokes = strokes
end

local function destroyCrosshair()
    if CrossState.Gui then
        pcall(function() CrossState.Gui:Destroy() end)
        CrossState.Gui = nil
        CrossState.Container = nil
        CrossState.Spinner = nil
        CrossState.Scale = nil
        CrossState.Arms = {}
        CrossState.Dot = nil
        CrossState.Strokes = {}
    end
    CrossState.HasPos = false
    CrossState.Angle = 0
    CrossState.SpinPhase = 0
    CrossState.EffectPhase = 0
    CrossState.Cache = {}
end

local function updateCrosshair(dt)
    if not EspState.Active then
        return
    end
    if not getFlag("CrosshairEnabled", false) then
        if CrossState.Gui and CrossState.Gui.Enabled then
            CrossState.Gui.Enabled = false
        end
        CrossState.HasPos = false
        return
    end

    ensureCrosshair()
    if not CrossState.Gui.Enabled then
        CrossState.Gui.Enabled = true
        CrossState.Cache = {}
    end

    local cache = CrossState.Cache
    local camera = Workspace.CurrentCamera
    if camera then
        local vp = camera.ViewportSize
        local originMode = getFlag("CrosshairOrigin", "Center")
        if cache.originMode ~= originMode then
            CrossState.HasPos = false
            cache.originMode = originMode
        end
        local tx, ty = vp.X * 0.5, vp.Y * 0.5
        local instant = true
        if originMode == "Mouse" or originMode == "Mouse Cursor" then
            local ml = UserInputService:GetMouseLocation()
            tx, ty = ml.X, ml.Y
        elseif (originMode == "Target" or originMode == "Aimbot Target") and AimState.TargetPart and AimState.TargetPart.Parent then
            local sp = camera:WorldToViewportPoint(AimState.TargetPart.Position)
            if sp.Z > 0 then
                tx, ty = sp.X, sp.Y
                instant = false
            end
        end

        if not CrossState.HasPos or instant then
            CrossState.PosX, CrossState.PosY = tx, ty
            CrossState.HasPos = true
        else
            local blend = 1 - math.exp(-dt * 22)
            CrossState.PosX = CrossState.PosX + (tx - CrossState.PosX) * blend
            CrossState.PosY = CrossState.PosY + (ty - CrossState.PosY) * blend
        end
        local px = math.floor(CrossState.PosX + 0.5)
        local py = math.floor(CrossState.PosY + 0.5)
        if cache.px ~= px or cache.py ~= py then
            CrossState.Container.Position = UDim2.fromOffset(px, py)
            cache.px, cache.py = px, py
        end
    end

    local len = math.floor(tonumber(getFlag("CrosshairLength", 5)) or 5)
    local thick = math.floor(tonumber(getFlag("CrosshairThickness", 1)) or 1)
    local gap = math.floor(tonumber(getFlag("CrosshairGap", 3)) or 3)
    local col, alpha = getColorFlag("CrosshairColor", Color3.fromRGB(255, 255, 255))
    local outOn = getFlag("CrosshairOutline", true)
    local outCol, outAlpha = getColorFlag("CrosshairOutlineColor", Color3.fromRGB(0, 0, 0))
    local showDot = getFlag("CrosshairDot", true)

    local geomChanged = (cache.len ~= len or cache.thick ~= thick or cache.gap ~= gap)
    local colChanged = (cache.col ~= col or cache.alpha ~= alpha)
    local outChanged = (cache.outOn ~= outOn or cache.outCol ~= outCol or cache.outAlpha ~= outAlpha)
    local dotChanged = (cache.showDot ~= showDot)

    if geomChanged or colChanged or outChanged then
        local half = math.floor(thick * 0.5)
        local far = gap + len
        local rects = {
            { -half, -far, thick, len },
            { -half, gap, thick, len },
            { -far, -half, len, thick },
            { gap, -half, len, thick },
        }
        for i = 1, 4 do
            local arm = CrossState.Arms[i]
            if geomChanged then
                local r = rects[i]
                arm.Position = UDim2.fromOffset(r[1], r[2])
                arm.Size = UDim2.fromOffset(r[3], r[4])
            end
            if colChanged then
                arm.BackgroundColor3 = col
                arm.BackgroundTransparency = 1 - alpha
            end
            if outChanged then
                CrossState.Strokes[i].Enabled = outOn
                CrossState.Strokes[i].Color = outCol
                CrossState.Strokes[i].Transparency = 1 - outAlpha
            end
        end
    end

    if dotChanged or (showDot and (geomChanged or colChanged or outChanged)) then
        CrossState.Dot.Visible = showDot
        if showDot then
            if geomChanged or dotChanged then
                local dotSz = math.max(2, thick)
                local dHalf = math.floor(dotSz * 0.5)
                CrossState.Dot.Position = UDim2.fromOffset(-dHalf, -dHalf)
                CrossState.Dot.Size = UDim2.fromOffset(dotSz, dotSz)
            end
            if colChanged or dotChanged then
                CrossState.Dot.BackgroundColor3 = col
                CrossState.Dot.BackgroundTransparency = 1 - alpha
            end
            if outChanged or dotChanged then
                CrossState.Strokes[5].Enabled = outOn
                CrossState.Strokes[5].Color = outCol
                CrossState.Strokes[5].Transparency = 1 - outAlpha
            end
        end
    end

    cache.len, cache.thick, cache.gap = len, thick, gap
    cache.col, cache.alpha = col, alpha
    cache.outOn, cache.outCol, cache.outAlpha = outOn, outCol, outAlpha
    cache.showDot = showDot

    local spinMode = getFlag("CrosshairSpin", "None")
    local effectMode = getFlag("CrosshairEffect", "None")
    local speed = tonumber(getFlag("CrosshairSpeed", 1.5)) or 1.5

    local rot = 0
    if spinMode == "Linear" then
        CrossState.Angle = (CrossState.Angle + dt * speed * 140) % 360
        rot = CrossState.Angle
    elseif spinMode == "Smooth" then
        CrossState.SpinPhase = (CrossState.SpinPhase + dt * speed) % 18
        local cycle = CrossState.SpinPhase
        rot = ((cycle - math.sin(cycle * math.pi * 2) / (math.pi * 2)) * 140) % 360
    else
        CrossState.Angle = 0
        CrossState.SpinPhase = 0
    end
    if cache.rot ~= rot then
        CrossState.Spinner.Rotation = rot
        cache.rot = rot
    end

    local sc = 1
    if effectMode == "Pulse" then
        CrossState.EffectPhase = (CrossState.EffectPhase + dt * speed) % 2
        sc = 1 + 0.22 * math.sin(CrossState.EffectPhase * math.pi * 2)
    elseif effectMode == "Bounce" then
        CrossState.EffectPhase = (CrossState.EffectPhase + dt * speed) % 2
        sc = 1 + 0.32 * (math.abs(math.sin(CrossState.EffectPhase * math.pi)) ^ 0.6)
    else
        CrossState.EffectPhase = 0
    end
    if cache.sc ~= sc then
        CrossState.Scale.Scale = sc
        cache.sc = sc
    end
end
--#endregion

--#region Movement
local NoclipState = {
    Active = false,
    SavedParts = {},
    CachedChar = nil,
    CachedParts = {},
    CharConns = {},
}

function NoclipState.GetRoot(character, humanoid)
    if not character then
        return nil
    end
    return (humanoid and humanoid.RootPart) or character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
end

function NoclipState.ClearCharCache()
    for i = #NoclipState.CharConns, 1, -1 do
        safeDisconnect(NoclipState.CharConns[i])
        NoclipState.CharConns[i] = nil
    end
    table.clear(NoclipState.CachedParts)
    NoclipState.CachedChar = nil
end

function NoclipState.BindCharacter(character)
    NoclipState.ClearCharCache()
    NoclipState.CachedChar = character
    if not character then
        return
    end
    for _, desc in ipairs(character:GetDescendants()) do
        if desc:IsA("BasePart") then
            NoclipState.CachedParts[desc] = true
        end
    end
    table.insert(NoclipState.CharConns, Library:Connect(character.DescendantAdded, function(desc)
        if desc:IsA("BasePart") then
            NoclipState.CachedParts[desc] = true
        end
    end))
    table.insert(NoclipState.CharConns, Library:Connect(character.DescendantRemoving, function(desc)
        NoclipState.CachedParts[desc] = nil
    end))
end

local function restoreNoclip()
    NoclipState.ClearCharCache()
    if not NoclipState.Active and not next(NoclipState.SavedParts) then
        return
    end
    NoclipState.Active = false
    for part, saved in pairs(NoclipState.SavedParts) do
        if part and part.Parent then
            pcall(function()
                part.CanCollide = saved.CanCollide
                part.CanTouch = saved.CanTouch
            end)
        end
        NoclipState.SavedParts[part] = nil
    end
end

local function updateNoclip(_, dt)
    if not EspState.Active then
        return
    end
    if not getFlag("NoclipEnabled", false) then
        if NoclipState.Active then
            restoreNoclip()
        end
        return
    end

    local character = LocalPlayer and LocalPlayer.Character
    if not character then
        NoclipState.ClearCharCache()
        return
    end

    if NoclipState.CachedChar ~= character then
        for part in pairs(NoclipState.SavedParts) do
            if not part or not part.Parent then
                NoclipState.SavedParts[part] = nil
            end
        end
        NoclipState.BindCharacter(character)
    end

    NoclipState.Active = true
    local method = getFlag("NoclipMethod", "Stepped")
    local noTouch = method == "Stepped + NoTouch"

    for desc in pairs(NoclipState.CachedParts) do
        if not desc or not desc.Parent then
            NoclipState.CachedParts[desc] = nil
            NoclipState.SavedParts[desc] = nil
            continue
        end
        local saved = NoclipState.SavedParts[desc]
        if not saved then
            saved = {
                CanCollide = desc.CanCollide,
                CanTouch = desc.CanTouch,
            }
            NoclipState.SavedParts[desc] = saved
        end
        if desc.CanCollide then
            desc.CanCollide = false
        end
        if noTouch then
            if desc.CanTouch then
                desc.CanTouch = false
            end
        elseif desc.CanTouch ~= saved.CanTouch then
            desc.CanTouch = saved.CanTouch
        end
    end

    if method == "Phase CFrame" and not UserInputService:GetFocusedTextBox() then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local root = NoclipState.GetRoot(character, humanoid)
        if root and humanoid and humanoid.MoveDirection.Magnitude > 0.05 then
            local dir = humanoid.MoveDirection.Unit
            local step = math.clamp(humanoid.WalkSpeed * math.min(dt, 0.05) * 0.45, 0.05, 0.65)
            root.CFrame = root.CFrame + dir * step
        end
    end
end

local FlyState = {
    Active = false,
    Method = nil,
    Character = nil,
    Attachment = nil,
    LinearVel = nil,
    AlignOrient = nil,
    BodyVel = nil,
    BodyGyro = nil,
}

local function destroyFlyConstraints(resetStand)
    if FlyState.LinearVel then pcall(function() FlyState.LinearVel:Destroy() end); FlyState.LinearVel = nil end
    if FlyState.AlignOrient then pcall(function() FlyState.AlignOrient:Destroy() end); FlyState.AlignOrient = nil end
    if FlyState.Attachment then pcall(function() FlyState.Attachment:Destroy() end); FlyState.Attachment = nil end
    if FlyState.BodyVel then pcall(function() FlyState.BodyVel:Destroy() end); FlyState.BodyVel = nil end
    if FlyState.BodyGyro then pcall(function() FlyState.BodyGyro:Destroy() end); FlyState.BodyGyro = nil end
    if resetStand and FlyState.Character and FlyState.Character.Parent then
        local hum = FlyState.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.PlatformStand = false
        end
    end
    FlyState.Method = nil
    FlyState.Character = nil
    FlyState.Active = false
end

local function getFlyInputVector(camera, hSpeed, vSpeed)
    if UserInputService:GetFocusedTextBox() then
        return Vector3.new(0, 0, 0)
    end
    local cf = camera.CFrame
    local look = cf.LookVector
    local right = cf.RightVector
    local move = Vector3.new(0, 0, 0)

    if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + look end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - look end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + right end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - right end

    local vert = 0
    if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsKeyDown(Enum.KeyCode.E) then
        vert = vert + 1
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then
        vert = vert - 1
    end

    local horiz = move.Magnitude > 0.001 and (move.Unit * hSpeed) or Vector3.new(0, 0, 0)
    return horiz + Vector3.new(0, vert * vSpeed, 0)
end

local function updateFly(dt)
    if not EspState.Active then
        return
    end
    if not getFlag("FlyEnabled", false) then
        if FlyState.Active then
            destroyFlyConstraints(true)
        end
        return
    end

    local camera = Workspace.CurrentCamera
    local character = LocalPlayer and LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = NoclipState.GetRoot(character, humanoid)
    if not camera or not character or not root or not humanoid or humanoid.Health <= 0 then
        if FlyState.Active then
            destroyFlyConstraints(true)
        end
        return
    end

    local method = getFlag("FlyMethod", "LinearVelocity")
    if FlyState.Method ~= method or FlyState.Character ~= character then
        destroyFlyConstraints(true)
        FlyState.Method = method
        FlyState.Character = character
    end
    FlyState.Active = true

    local hSpeed = math.max(1, tonumber(getFlag("FlySpeed", 55)) or 55)
    local vSpeed = math.max(1, tonumber(getFlag("FlyVertSpeed", 45)) or 45)
    local velVec = getFlyInputVector(camera, hSpeed, vSpeed)

    if method == "LinearVelocity" then
        humanoid.PlatformStand = true
        if not FlyState.Attachment or not FlyState.Attachment.Parent then
            local att = Instance.new("Attachment")
            att.Name = "\0"
            att.Parent = root
            FlyState.Attachment = att
        end
        if not FlyState.LinearVel or not FlyState.LinearVel.Parent then
            local lv = Instance.new("LinearVelocity")
            lv.Name = "\0"
            lv.Attachment0 = FlyState.Attachment
            lv.MaxForce = math.huge
            lv.RelativeTo = Enum.ActuatorRelativeTo.World
            lv.Parent = root
            FlyState.LinearVel = lv
        end
        if not FlyState.AlignOrient or not FlyState.AlignOrient.Parent then
            local ao = Instance.new("AlignOrientation")
            ao.Name = "\0"
            ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
            ao.Attachment0 = FlyState.Attachment
            ao.MaxTorque = math.huge
            ao.Responsiveness = 50
            ao.Parent = root
            FlyState.AlignOrient = ao
        end
        FlyState.LinearVel.VectorVelocity = velVec
        FlyState.AlignOrient.CFrame = CFrame.lookAt(root.Position, root.Position + camera.CFrame.LookVector, camera.CFrame.UpVector)
    elseif method == "BodyVelocity" then
        humanoid.PlatformStand = true
        if not FlyState.BodyVel or not FlyState.BodyVel.Parent then
            local bv = Instance.new("BodyVelocity")
            bv.Name = "\0"
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.P = 9000
            bv.Parent = root
            FlyState.BodyVel = bv
        end
        if not FlyState.BodyGyro or not FlyState.BodyGyro.Parent then
            local bg = Instance.new("BodyGyro")
            bg.Name = "\0"
            bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bg.P = 9000
            bg.D = 500
            bg.Parent = root
            FlyState.BodyGyro = bg
        end
        FlyState.BodyVel.Velocity = velVec
        FlyState.BodyGyro.CFrame = CFrame.lookAt(root.Position, root.Position + camera.CFrame.LookVector, camera.CFrame.UpVector)
    elseif method == "CFrame" then
        humanoid.PlatformStand = false
        root.AssemblyLinearVelocity = Vector3.new(0, Workspace.Gravity * math.min(dt, 0.05) * 0.5, 0)
        root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        if velVec.Magnitude > 0.01 then
            local pos = root.Position + velVec * math.min(dt, 0.08)
            local look = camera.CFrame.LookVector
            local flatLook = Vector3.new(look.X, 0, look.Z)
            if flatLook.Magnitude > 0.01 then
                root.CFrame = CFrame.lookAt(pos, pos + flatLook)
            else
                root.CFrame = CFrame.new(pos) * root.CFrame.Rotation
            end
        end
    elseif method == "Velocity" then
        humanoid.PlatformStand = false
        root.AssemblyLinearVelocity = velVec + Vector3.new(0, Workspace.Gravity * math.min(dt, 0.05) * 0.5, 0)
    else -- PlatformStand
        humanoid.PlatformStand = true
        root.AssemblyLinearVelocity = velVec
        root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        local pos = root.Position
        root.CFrame = CFrame.lookAt(pos, pos + camera.CFrame.LookVector, camera.CFrame.UpVector)
    end
end

local SpeedState = {
    Active = false,
    TrackedHumanoid = nil,
    OriginalWalkSpeed = nil,
    FilterChar = nil,
}

local function restoreSpeed()
    if SpeedState.TrackedHumanoid and SpeedState.TrackedHumanoid.Parent and SpeedState.OriginalWalkSpeed ~= nil then
        pcall(function()
            SpeedState.TrackedHumanoid.WalkSpeed = SpeedState.OriginalWalkSpeed
        end)
    end
    SpeedState.TrackedHumanoid = nil
    SpeedState.OriginalWalkSpeed = nil
    SpeedState.FilterChar = nil
    SpeedState.Active = false
end

local speedRayParams = RaycastParams.new()
speedRayParams.FilterType = Enum.RaycastFilterType.Exclude
speedRayParams.IgnoreWater = true
speedRayParams.RespectCanCollide = true

local function updateSpeed(dt)
    if not EspState.Active then
        return
    end
    if not getFlag("SpeedEnabled", false) or getFlag("FlyEnabled", false) then
        if SpeedState.Active then
            restoreSpeed()
        end
        return
    end

    local character = LocalPlayer and LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local root = NoclipState.GetRoot(character, humanoid)
    if not character or not root or not humanoid or humanoid.Health <= 0 then
        return
    end

    SpeedState.Active = true
    local method = getFlag("SpeedMethod", "Humanoid")
    local targetSpeed = math.max(1, tonumber(getFlag("SpeedValue", 32)) or 32)

    if method == "Humanoid" then
        if SpeedState.TrackedHumanoid ~= humanoid then
            if SpeedState.TrackedHumanoid and SpeedState.OriginalWalkSpeed ~= nil and SpeedState.TrackedHumanoid.Parent then
                pcall(function() SpeedState.TrackedHumanoid.WalkSpeed = SpeedState.OriginalWalkSpeed end)
            end
            SpeedState.TrackedHumanoid = humanoid
            SpeedState.OriginalWalkSpeed = humanoid.WalkSpeed
        end
        if math.abs(humanoid.WalkSpeed - targetSpeed) > 0.01 then
            humanoid.WalkSpeed = targetSpeed
        end
    else
        if SpeedState.TrackedHumanoid and SpeedState.OriginalWalkSpeed ~= nil then
            if SpeedState.TrackedHumanoid.Parent then
                pcall(function() SpeedState.TrackedHumanoid.WalkSpeed = SpeedState.OriginalWalkSpeed end)
            end
            SpeedState.TrackedHumanoid = nil
            SpeedState.OriginalWalkSpeed = nil
        end

        local moveDir = humanoid.MoveDirection
        if moveDir.Magnitude <= 0.01 then
            return
        end
        local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z)
        if flatDir.Magnitude <= 0.01 then
            return
        end
        flatDir = flatDir.Unit

        if method == "CFrame" then
            local extra = math.max(0, targetSpeed - humanoid.WalkSpeed)
            if extra > 0 then
                root.CFrame = root.CFrame + flatDir * extra * math.min(dt, 0.08)
            end
        elseif method == "Velocity" then
            local curVel = root.AssemblyLinearVelocity
            root.AssemblyLinearVelocity = Vector3.new(flatDir.X * targetSpeed, curVel.Y, flatDir.Z * targetSpeed)
        elseif method == "TP Step" then
            local extra = math.max(0, targetSpeed - humanoid.WalkSpeed)
            if extra > 0 then
                local stepDist = extra * math.min(dt, 0.08)
                if SpeedState.FilterChar ~= character then
                    speedRayParams.FilterDescendantsInstances = { character }
                    SpeedState.FilterChar = character
                end
                local hit = Workspace:Raycast(root.Position, flatDir * (stepDist + 1.5), speedRayParams)
                if not hit then
                    root.CFrame = root.CFrame + flatDir * stepDist
                else
                    local safe = math.max(0, hit.Distance - 1.5)
                    if safe > 0.01 then
                        root.CFrame = root.CFrame + flatDir * safe
                    end
                end
            end
        end
    end
end
--#endregion

--#region ESP Preview
local PREVIEW_FONT_MAP = {
    ["Smallest Pixel"] = Library.Font,
    ["Tahoma"] = Library.TahomaFont or safeFontEnum(Enum.Font.SourceSans),
    ["Gotham Bold"] = safeFontEnum(Enum.Font.GothamBold),
}

local SWATCH_COLORS = {
    Color3.fromRGB(255, 255, 255),
    Color3.fromRGB(152, 188, 255),
    Color3.fromRGB(255, 85, 85),
    Color3.fromRGB(70, 235, 130),
    Color3.fromRGB(255, 210, 80),
    Color3.fromRGB(80, 235, 255),
    Color3.fromRGB(255, 110, 195),
    Color3.fromRGB(180, 120, 255),
    Color3.fromRGB(255, 145, 65),
    Color3.fromRGB(22, 24, 30),
}

local PreviewState = {
    Overlay = nil,
    Hint = nil,
    BoxFill = nil,
    BoxBorder = nil,
    BoxInner = nil,
    BoxInnerOut = nil,
    BoxOutline = nil,
    Box3DLines = {},
    Corners = {},
    CornerOuts = {},
    HpBg = nil,
    HpFill = nil,
    HpText = nil,
    NameLbl = nil,
    InfoLbl = nil,
    DistLbl = nil,
    DistStroke = nil,
    FlagsLbl = nil,
    HeadDot = nil,
    SkelLines = {},
    Hits = {},
    Editor = nil,
    EditorOpen = false,
    ActiveElement = nil,
    HoveredElement = nil,
    OutsideConn = nil,
    HueMoveConn = nil,
    HueEndConn = nil,
    LastKey = nil,
}

local function setAnyFlag(flagName, value)
    if Library.SetFlags[flagName] then
        Library.SetFlags[flagName](value)
    else
        Flags[flagName] = value
    end
end

local function setAnyColorFlag(flagName, color, alpha)
    if Library.SetFlags[flagName] then
        Library.SetFlags[flagName](color, alpha or 0)
    else
        Flags[flagName] = { Color = color, Alpha = alpha or 0 }
    end
end

local function closePreviewEditor()
    PreviewState.EditorOpen = false
    PreviewState.ActiveElement = nil
    PreviewState.LastKey = nil
    if PreviewState.HueMoveConn then
        safeDisconnect(PreviewState.HueMoveConn)
        PreviewState.HueMoveConn = nil
    end
    if PreviewState.HueEndConn then
        safeDisconnect(PreviewState.HueEndConn)
        PreviewState.HueEndConn = nil
    end
    if PreviewState.Editor then
        PreviewState.Editor.Visible = false
        for _, c in ipairs(PreviewState.Editor:GetChildren()) do
            if c.Name == "Content" then
                c:Destroy()
            end
        end
    end
end

local function destroyPreviewEditor()
    closePreviewEditor()
    if PreviewState.HueMoveConn then
        safeDisconnect(PreviewState.HueMoveConn)
        PreviewState.HueMoveConn = nil
    end
    if PreviewState.HueEndConn then
        safeDisconnect(PreviewState.HueEndConn)
        PreviewState.HueEndConn = nil
    end
    if PreviewState.OutsideConn then
        safeDisconnect(PreviewState.OutsideConn)
        PreviewState.OutsideConn = nil
    end
    if PreviewState.Editor then
        pcall(function() PreviewState.Editor:Destroy() end)
        PreviewState.Editor = nil
    end
    if PreviewState.Overlay then
        pcall(function() PreviewState.Overlay:Destroy() end)
        PreviewState.Overlay = nil
    end
    PreviewState.LastKey = nil
end

local function ensurePreviewEditorFrame()
    if PreviewState.Editor and PreviewState.Editor.Parent then
        return PreviewState.Editor
    end

    local panel = Instance.new("Frame")
    panel.Name = "\0"
    panel.Visible = false
    panel.Active = true
    panel.BackgroundColor3 = Library.Theme["Background"]
    panel.BorderSizePixel = 0
    panel.Size = UDim2.fromOffset(224, 0)
    panel.AutomaticSize = Enum.AutomaticSize.Y
    panel.ZIndex = 65
    panel.Parent = Library.Holder.Instance

    local s1 = Instance.new("UIStroke")
    s1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s1.LineJoinMode = Enum.LineJoinMode.Miter
    s1.Color = Library.Theme["Outline"]
    s1.Parent = panel

    local s2 = Instance.new("UIStroke")
    s2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s2.LineJoinMode = Enum.LineJoinMode.Miter
    s2.Color = Library.Theme["Border"]
    s2.BorderOffset = UDim.new(0, 1)
    s2.Parent = panel

    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(1, 0, 0, 1)
    accent.BorderSizePixel = 0
    accent.BackgroundColor3 = Library.Theme["Accent"]
    accent.ZIndex = 66
    accent.Parent = panel

    PreviewState.Editor = panel

    PreviewState.OutsideConn = UserInputService.InputBegan:Connect(function(input)
        if not PreviewState.EditorOpen or not PreviewState.Editor or not PreviewState.Editor.Visible then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local p = PreviewState.Editor.AbsolutePosition
            local sz = PreviewState.Editor.AbsoluteSize
            if sz.X <= 0 or sz.Y <= 0 then
                return
            end
            local inset = GuiService:GetGuiInset()
            local m = input.UserInputType == Enum.UserInputType.Touch
                and Vector2.new(input.Position.X, input.Position.Y)
                or (UserInputService:GetMouseLocation() - inset)
            if m.X < p.X or m.X > p.X + sz.X or m.Y < p.Y or m.Y > p.Y + sz.Y then
                closePreviewEditor()
            end
        elseif input.KeyCode == Enum.KeyCode.Escape then
            closePreviewEditor()
        end
    end)

    return panel
end

local openPreviewEditor

local function addEditorHeader(container, title)
    local hdr = Instance.new("Frame")
    hdr.Size = UDim2.new(1, 0, 0, 18)
    hdr.BackgroundTransparency = 1
    hdr.ZIndex = 66
    hdr.Parent = container

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.FontFace = Library.Font
    lbl.TextSize = Library.FontSize
    lbl.TextColor3 = Library.Theme["Accent"]
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = title
    lbl.ZIndex = 66
    lbl.Parent = hdr

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(16, 16)
    closeBtn.Position = UDim2.new(1, -16, 0, 1)
    closeBtn.BackgroundColor3 = Library.Theme["Element"]
    closeBtn.BorderSizePixel = 0
    closeBtn.AutoButtonColor = false
    closeBtn.FontFace = Library.Font
    closeBtn.TextSize = Library.FontSize
    closeBtn.TextColor3 = Library.Theme["Text"]
    closeBtn.Text = "X"
    closeBtn.ZIndex = 66
    closeBtn.Parent = hdr
    closeBtn.MouseButton1Click:Connect(closePreviewEditor)
end

local function makeEditorBtn(parent, text, w, h, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, h)
    b.BackgroundColor3 = Library.Theme["Element"]
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.FontFace = Library.Font
    b.TextSize = Library.FontSize
    b.TextColor3 = Library.Theme["Text"]
    b.Text = text
    b.ZIndex = 67
    b.Parent = parent

    local st = Instance.new("UIStroke")
    st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    st.LineJoinMode = Enum.LineJoinMode.Miter
    st.Color = Library.Theme["Outline"]
    st.Parent = b

    b.MouseButton1Click:Connect(cb)
    return b
end

local function addEditorToggleRow(container, label, flagName, elementId, defaultFallback)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 20)
    row.BackgroundTransparency = 1
    row.ZIndex = 66
    row.Parent = container

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -48, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.FontFace = Library.Font
    lbl.TextSize = Library.FontSize
    lbl.TextColor3 = Library.Theme["Text"]
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label
    lbl.ZIndex = 66
    lbl.Parent = row

    local fallback = defaultFallback ~= nil and defaultFallback or true
    local on = getFlag(flagName, fallback)
    local btn = makeEditorBtn(row, on and "ON" or "OFF", 44, 18, function()
        setAnyFlag(flagName, not getFlag(flagName, fallback))
        openPreviewEditor(elementId)
    end)
    btn.Position = UDim2.new(1, -44, 0, 1)
    btn.TextColor3 = on and Library.Theme["Accent"] or Library.Theme["Inactive Text"]
end

local function addEditorStepperRow(container, label, flagName, minV, maxV, stepV, suffix, elementId)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 20)
    row.BackgroundTransparency = 1
    row.ZIndex = 66
    row.Parent = container

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -92, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.FontFace = Library.Font
    lbl.TextSize = Library.FontSize
    lbl.TextColor3 = Library.Theme["Text"]
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label
    lbl.ZIndex = 66
    lbl.Parent = row

    local cur = tonumber(getFlag(flagName, minV)) or minV
    local minus = makeEditorBtn(row, "-", 18, 18, function()
        local nv = math.clamp(Library:Round(cur - stepV, stepV), minV, maxV)
        setAnyFlag(flagName, nv)
        openPreviewEditor(elementId)
    end)
    minus.Position = UDim2.new(1, -90, 0, 1)

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.fromOffset(50, 18)
    valLbl.Position = UDim2.new(1, -70, 0, 1)
    valLbl.BackgroundTransparency = 1
    valLbl.FontFace = Library.Font
    valLbl.TextSize = Library.FontSize
    valLbl.TextColor3 = Library.Theme["Accent"]
    valLbl.Text = tostring(cur) .. (suffix or "")
    valLbl.ZIndex = 66
    valLbl.Parent = row

    local plus = makeEditorBtn(row, "+", 18, 18, function()
        local nv = math.clamp(Library:Round(cur + stepV, stepV), minV, maxV)
        setAnyFlag(flagName, nv)
        openPreviewEditor(elementId)
    end)
    plus.Position = UDim2.new(1, -18, 0, 1)
end

local function addEditorCycleRow(container, label, flagName, options, elementId)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 20)
    row.BackgroundTransparency = 1
    row.ZIndex = 66
    row.Parent = container

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0, 48, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.FontFace = Library.Font
    lbl.TextSize = Library.FontSize
    lbl.TextColor3 = Library.Theme["Text"]
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label
    lbl.ZIndex = 66
    lbl.Parent = row

    local cur = getFlag(flagName, options[1])
    local idx = 1
    for i, opt in ipairs(options) do
        if opt == cur then
            idx = i
            break
        end
    end

    local prevBtn = makeEditorBtn(row, "<", 18, 18, function()
        local ni = ((idx - 2) % #options) + 1
        setAnyFlag(flagName, options[ni])
        openPreviewEditor(elementId)
    end)
    prevBtn.Position = UDim2.new(1, -152, 0, 1)

    local curLbl = Instance.new("TextLabel")
    curLbl.Size = UDim2.fromOffset(112, 18)
    curLbl.Position = UDim2.new(1, -132, 0, 1)
    curLbl.BackgroundColor3 = Library.Theme["Section"]
    curLbl.BorderSizePixel = 0
    curLbl.FontFace = Library.Font
    curLbl.TextSize = Library.FontSize
    curLbl.TextColor3 = Library.Theme["Text"]
    curLbl.Text = tostring(cur)
    curLbl.TextTruncate = Enum.TextTruncate.AtEnd
    curLbl.ZIndex = 66
    curLbl.Parent = row

    local nextBtn = makeEditorBtn(row, ">", 18, 18, function()
        local ni = (idx % #options) + 1
        setAnyFlag(flagName, options[ni])
        openPreviewEditor(elementId)
    end)
    nextBtn.Position = UDim2.new(1, -18, 0, 1)
end

local function addEditorColorRow(container, label, flagName, elementId)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 0, 14)
    lbl.BackgroundTransparency = 1
    lbl.FontFace = Library.Font
    lbl.TextSize = Library.FontSize
    lbl.TextColor3 = Library.Theme["Text"]
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = label
    lbl.ZIndex = 66
    lbl.Parent = container

    local swatchRow = Instance.new("Frame")
    swatchRow.Size = UDim2.new(1, 0, 0, 18)
    swatchRow.BackgroundTransparency = 1
    swatchRow.ZIndex = 66
    swatchRow.Parent = container

    local grid = Instance.new("UIListLayout")
    grid.FillDirection = Enum.FillDirection.Horizontal
    grid.Padding = UDim.new(0, 3)
    grid.Parent = swatchRow

    local _, curAlpha = getColorFlag(flagName, Color3.new(1, 1, 1), 0)
    local rawData = Flags[flagName]
    local rawAlpha = (typeof(rawData) == "table" and rawData.Alpha) or 0

    for _, col in ipairs(SWATCH_COLORS) do
        local sw = Instance.new("TextButton")
        sw.Size = UDim2.fromOffset(17, 16)
        sw.BackgroundColor3 = col
        sw.BorderSizePixel = 0
        sw.AutoButtonColor = false
        sw.Text = ""
        sw.ZIndex = 67
        sw.Parent = swatchRow

        local st = Instance.new("UIStroke")
        st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        st.Color = Library.Theme["Border"]
        st.Parent = sw

        sw.MouseButton1Click:Connect(function()
            setAnyColorFlag(flagName, col, rawAlpha)
            openPreviewEditor(elementId)
        end)
    end

    -- Rainbow hue bar for custom colors
    local hueBar = Instance.new("TextButton")
    hueBar.Size = UDim2.new(1, 0, 0, 10)
    hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
    hueBar.BorderSizePixel = 0
    hueBar.AutoButtonColor = false
    hueBar.Text = ""
    hueBar.ZIndex = 67
    hueBar.Parent = container

    local grad = Instance.new("UIGradient")
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
        ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
        ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
    })
    grad.Parent = hueBar

    local function pickHue(posX)
        local w = hueBar.AbsoluteSize.X
        if w <= 0 then return end
        local inset = GuiService:GetGuiInset()
        local h = math.clamp((posX - inset.X - hueBar.AbsolutePosition.X) / w, 0, 1)
        setAnyColorFlag(flagName, Color3.fromHSV(h, 0.85, 1), rawAlpha)
    end
    hueBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            pickHue(UserInputService:GetMouseLocation().X)
            if PreviewState.HueMoveConn then
                safeDisconnect(PreviewState.HueMoveConn)
                PreviewState.HueMoveConn = nil
            end
            if PreviewState.HueEndConn then
                safeDisconnect(PreviewState.HueEndConn)
                PreviewState.HueEndConn = nil
            end
            PreviewState.HueMoveConn = UserInputService.InputChanged:Connect(function(moveInput)
                if moveInput.UserInputType == Enum.UserInputType.MouseMovement then
                    pickHue(UserInputService:GetMouseLocation().X)
                end
            end)
            PreviewState.HueEndConn = UserInputService.InputEnded:Connect(function(endInput)
                if endInput.UserInputType == Enum.UserInputType.MouseButton1 then
                    safeDisconnect(PreviewState.HueMoveConn)
                    PreviewState.HueMoveConn = nil
                    safeDisconnect(PreviewState.HueEndConn)
                    PreviewState.HueEndConn = nil
                end
            end)
        end
    end)
    local _ = curAlpha
end

local ELEMENT_TITLES = {
    box = "Box",
    health = "Health",
    name = "Name",
    info = "Info",
    flags = "Flags",
    headdot = "Head Dot",
    skeleton = "Skeleton",
}

openPreviewEditor = function(elementId, atMouse)
    if PreviewState.HueMoveConn then
        safeDisconnect(PreviewState.HueMoveConn)
        PreviewState.HueMoveConn = nil
    end
    if PreviewState.HueEndConn then
        safeDisconnect(PreviewState.HueEndConn)
        PreviewState.HueEndConn = nil
    end
    local panel = ensurePreviewEditorFrame()
    for _, c in ipairs(panel:GetChildren()) do
        if c.Name == "Content" then
            c:Destroy()
        end
    end

    PreviewState.ActiveElement = elementId
    PreviewState.EditorOpen = true

    local content = Instance.new("Frame")
    content.Name = "Content"
    content.Size = UDim2.new(1, 0, 0, 0)
    content.AutomaticSize = Enum.AutomaticSize.Y
    content.BackgroundTransparency = 1
    content.ZIndex = 66
    content.Parent = panel

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.Parent = content

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = content

    addEditorHeader(content, ELEMENT_TITLES[elementId] or elementId)

    if elementId == "box" then
        addEditorToggleRow(content, "Enabled", "ESPBox", elementId)
        addEditorCycleRow(content, "Style", "ESPBoxStyle", { "Full", "Corners", "3D" }, elementId)
        addEditorToggleRow(content, "Fill", "ESPBoxFill", elementId)
        addEditorToggleRow(content, "Outline", "ESPBoxOutline", elementId)
        addEditorStepperRow(content, "Thickness", "ESPBoxThickness", 1, 4, 1, "px", elementId)
        addEditorStepperRow(content, "Corner %", "ESPCornerLength", 10, 50, 5, "%", elementId)
        addEditorColorRow(content, "Color", "ESPBoxColor", elementId)
    elseif elementId == "health" then
        addEditorToggleRow(content, "Enabled", "ESPHealthBar", elementId)
        addEditorCycleRow(content, "Side", "ESPHealthSide", { "Left", "Right", "Bottom" }, elementId)
        addEditorStepperRow(content, "Width", "ESPHealthWidth", 1, 5, 1, "px", elementId)
        addEditorToggleRow(content, "Value", "ESPHealthText", elementId)
    elseif elementId == "name" then
        addEditorToggleRow(content, "Enabled", "ESPName", elementId)
        addEditorCycleRow(content, "Font", "ESPNameFont", ESP_FONT_NAMES, elementId)
        addEditorStepperRow(content, "Size", "ESPNameSize", 7, 24, 1, "px", elementId)
        addEditorCycleRow(content, "Mode", "ESPNameMode", { "DisplayName", "Username" }, elementId)
        addEditorToggleRow(content, "Outline", "ESPTextOutline", elementId)
        addEditorColorRow(content, "Color", "ESPNameColor", elementId)
    elseif elementId == "info" then
        addEditorToggleRow(content, "Weapon", "ESPWeapon", elementId)
        addEditorToggleRow(content, "Distance", "ESPDistance", elementId)
        addEditorCycleRow(content, "Font", "ESPInfoFont", ESP_FONT_NAMES, elementId)
        addEditorStepperRow(content, "Size", "ESPInfoSize", 7, 24, 1, "px", elementId)
        addEditorToggleRow(content, "Outline", "ESPTextOutline", elementId)
        addEditorColorRow(content, "Color", "ESPWeaponColor", elementId)
    elseif elementId == "flags" then
        addEditorToggleRow(content, "Enabled", "ESPFlags", elementId)
        addEditorCycleRow(content, "Font", "ESPFlagsFont", ESP_FONT_NAMES, elementId)
        addEditorStepperRow(content, "Size", "ESPFlagsSize", 7, 24, 1, "px", elementId)
        addEditorToggleRow(content, "Outline", "ESPTextOutline", elementId)
    elseif elementId == "headdot" then
        addEditorToggleRow(content, "Enabled", "ESPHeadDot", elementId, false)
        addEditorColorRow(content, "Color", "ESPHeadDotColor", elementId)
    elseif elementId == "skeleton" then
        addEditorToggleRow(content, "Enabled", "ESPSkeleton", elementId, false)
        addEditorColorRow(content, "Color", "ESPSkeletonColor", elementId)
    end

    if atMouse then
        local m = UserInputService:GetMouseLocation()
        local vp = Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize
            or (Library.Holder and Library.Holder.Instance and Library.Holder.Instance.AbsoluteSize)
            or Vector2.new(1920, 1080)
        local px = math.clamp(m.X + 8, 8, math.max(8, vp.X - 236))
        local py = math.clamp(m.Y + 8, 8, math.max(8, vp.Y - 276))
        panel.Position = UDim2.fromOffset(px, py)
    end
    panel.Visible = true
end

local function ensurePreviewOverlay()
    if PreviewState.Overlay and PreviewState.Overlay.Parent then
        return
    end
    if not ESPPreview or not ESPPreview.Background then
        return
    end

    local ov = Instance.new("Frame")
    ov.Name = "\0"
    ov.Size = UDim2.fromScale(1, 1)
    ov.BackgroundTransparency = 1
    ov.ClipsDescendants = true
    ov.ZIndex = 4
    ov.Parent = ESPPreview.Background

    local boxFill = Instance.new("Frame")
    boxFill.BorderSizePixel = 0
    boxFill.ZIndex = 4
    boxFill.Parent = ov

    local boxBorder = Instance.new("Frame")
    boxBorder.BackgroundTransparency = 1
    boxBorder.BorderSizePixel = 0
    boxBorder.ZIndex = 5
    boxBorder.Parent = ov
    local boxOutStroke = Instance.new("UIStroke")
    boxOutStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    boxOutStroke.LineJoinMode = Enum.LineJoinMode.Miter
    boxOutStroke.Color = Color3.new(0, 0, 0)
    boxOutStroke.Thickness = 1
    boxOutStroke.Parent = boxBorder

    local boxInner = Instance.new("Frame")
    boxInner.BackgroundTransparency = 1
    boxInner.BorderSizePixel = 0
    boxInner.ZIndex = 5
    boxInner.Parent = boxBorder
    local boxStroke = Instance.new("UIStroke")
    boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    boxStroke.LineJoinMode = Enum.LineJoinMode.Miter
    boxStroke.Parent = boxInner

    local boxInnerOut = Instance.new("Frame")
    boxInnerOut.BackgroundTransparency = 1
    boxInnerOut.BorderSizePixel = 0
    boxInnerOut.ZIndex = 5
    boxInnerOut.Parent = boxBorder
    local boxInnerOutStroke = Instance.new("UIStroke")
    boxInnerOutStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    boxInnerOutStroke.LineJoinMode = Enum.LineJoinMode.Miter
    boxInnerOutStroke.Color = Color3.new(0, 0, 0)
    boxInnerOutStroke.Thickness = 1
    boxInnerOutStroke.Parent = boxInnerOut

    for i = 1, 12 do
        local ln3d = Instance.new("Frame")
        ln3d.AnchorPoint = Vector2.new(0.5, 0.5)
        ln3d.BorderSizePixel = 0
        ln3d.ZIndex = 5
        ln3d.Visible = false
        ln3d.Parent = ov
        PreviewState.Box3DLines[i] = ln3d
    end

    for i = 1, 8 do
        local out = Instance.new("Frame")
        out.BorderSizePixel = 0
        out.BackgroundColor3 = Color3.new(0, 0, 0)
        out.ZIndex = 5
        out.Parent = ov
        PreviewState.CornerOuts[i] = out

        local seg = Instance.new("Frame")
        seg.BorderSizePixel = 0
        seg.ZIndex = 6
        seg.Parent = ov
        PreviewState.Corners[i] = seg
    end

    local hpBg = Instance.new("Frame")
    hpBg.BorderSizePixel = 0
    hpBg.BackgroundColor3 = Color3.new(0, 0, 0)
    hpBg.ZIndex = 5
    hpBg.Parent = ov

    local hpFill = Instance.new("Frame")
    hpFill.BorderSizePixel = 0
    hpFill.ZIndex = 6
    hpFill.Parent = hpBg

    local hpText = Instance.new("TextLabel")
    hpText.BackgroundTransparency = 1
    hpText.Size = UDim2.fromOffset(0, 0)
    hpText.AutomaticSize = Enum.AutomaticSize.XY
    hpText.ZIndex = 6
    hpText.Parent = ov
    local hpTextStroke = Instance.new("UIStroke")
    hpTextStroke.Color = Color3.new(0, 0, 0)
    hpTextStroke.Thickness = 1
    hpTextStroke.Parent = hpText

    local nameLbl = Instance.new("TextLabel")
    nameLbl.BackgroundTransparency = 1
    nameLbl.Size = UDim2.fromOffset(0, 0)
    nameLbl.AutomaticSize = Enum.AutomaticSize.XY
    nameLbl.AnchorPoint = Vector2.new(0.5, 1)
    nameLbl.ZIndex = 6
    nameLbl.Parent = ov
    local nameStroke = Instance.new("UIStroke")
    nameStroke.Color = Color3.new(0, 0, 0)
    nameStroke.Thickness = 1
    nameStroke.Parent = nameLbl

    local infoLbl = Instance.new("TextLabel")
    infoLbl.BackgroundTransparency = 1
    infoLbl.Size = UDim2.fromOffset(0, 0)
    infoLbl.AutomaticSize = Enum.AutomaticSize.XY
    infoLbl.AnchorPoint = Vector2.new(0.5, 0)
    infoLbl.ZIndex = 6
    infoLbl.Parent = ov
    local infoStroke = Instance.new("UIStroke")
    infoStroke.Color = Color3.new(0, 0, 0)
    infoStroke.Thickness = 1
    infoStroke.Parent = infoLbl

    local distLbl = Instance.new("TextLabel")
    distLbl.BackgroundTransparency = 1
    distLbl.Size = UDim2.fromOffset(0, 0)
    distLbl.AutomaticSize = Enum.AutomaticSize.XY
    distLbl.AnchorPoint = Vector2.new(0.5, 0)
    distLbl.ZIndex = 6
    distLbl.Parent = ov
    local distStroke = Instance.new("UIStroke")
    distStroke.Color = Color3.new(0, 0, 0)
    distStroke.Thickness = 1
    distStroke.Parent = distLbl

    local flagsLbl = Instance.new("TextLabel")
    flagsLbl.BackgroundTransparency = 1
    flagsLbl.Size = UDim2.fromOffset(0, 0)
    flagsLbl.AutomaticSize = Enum.AutomaticSize.XY
    flagsLbl.TextXAlignment = Enum.TextXAlignment.Left
    flagsLbl.TextYAlignment = Enum.TextYAlignment.Top
    flagsLbl.ZIndex = 6
    flagsLbl.Parent = ov
    local flagsStroke = Instance.new("UIStroke")
    flagsStroke.Color = Color3.new(0, 0, 0)
    flagsStroke.Thickness = 1
    flagsStroke.Parent = flagsLbl

    local headDot = Instance.new("Frame")
    headDot.AnchorPoint = Vector2.new(0.5, 0.5)
    headDot.Size = UDim2.fromOffset(8, 8)
    headDot.BorderSizePixel = 0
    headDot.ZIndex = 6
    headDot.Parent = ov
    local hdCorner = Instance.new("UICorner")
    hdCorner.CornerRadius = UDim.new(1, 0)
    hdCorner.Parent = headDot
    local hdStroke = Instance.new("UIStroke")
    hdStroke.Color = Color3.new(0, 0, 0)
    hdStroke.Thickness = 1
    hdStroke.Parent = headDot

    for i = 1, #R15_BONES do
        local ln = Instance.new("Frame")
        ln.AnchorPoint = Vector2.new(0.5, 0.5)
        ln.BorderSizePixel = 0
        ln.ZIndex = 5
        ln.Visible = false
        ln.Parent = ov
        PreviewState.SkelLines[i] = ln
    end

    local hint = Instance.new("TextLabel")
    hint.Size = UDim2.new(1, -8, 0, 14)
    hint.Position = UDim2.new(0, 4, 1, -16)
    hint.BackgroundTransparency = 1
    hint.FontFace = Library.Font
    hint.TextSize = Library.FontSize
    hint.TextColor3 = Library.Theme["Inactive Text"]
    hint.Text = "RMB element to edit"
    hint.ZIndex = 6
    hint.Parent = ov

    local function makeHit(id, z)
        local btn = Instance.new("TextButton")
        btn.BackgroundTransparency = 1
        btn.BorderSizePixel = 0
        btn.AutoButtonColor = false
        btn.Text = ""
        btn.ZIndex = z
        btn.Parent = ov
        local st = Instance.new("UIStroke")
        st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        st.Color = Library.Theme["Accent"]
        st.Thickness = 1
        st.Transparency = 1
        st.Parent = btn

        btn.MouseEnter:Connect(function()
            PreviewState.HoveredElement = id
            st.Transparency = 0.25
            hint.TextColor3 = Library.Theme["Accent"]
            hint.Text = "RMB: " .. (ELEMENT_TITLES[id] or id)
        end)
        btn.MouseLeave:Connect(function()
            if PreviewState.HoveredElement == id then
                PreviewState.HoveredElement = nil
            end
            st.Transparency = 1
            hint.TextColor3 = Library.Theme["Inactive Text"]
            hint.Text = "RMB element to edit"
        end)
        btn.MouseButton2Down:Connect(function()
            openPreviewEditor(id, true)
        end)
        PreviewState.Hits[id] = btn
    end

    makeHit("box", 7)
    makeHit("skeleton", 8)
    makeHit("health", 9)
    makeHit("name", 9)
    makeHit("info", 9)
    makeHit("flags", 9)
    makeHit("headdot", 10)

    PreviewState.Overlay = ov
    PreviewState.Hint = hint
    PreviewState.BoxFill = boxFill
    PreviewState.BoxBorder = boxBorder
    PreviewState.BoxInner = boxInner
    PreviewState.BoxInnerOut = boxInnerOut
    PreviewState.BoxStroke = boxStroke
    PreviewState.BoxOutStroke = boxOutStroke
    PreviewState.BoxInnerOutStroke = boxInnerOutStroke
    PreviewState.HpBg = hpBg
    PreviewState.HpFill = hpFill
    PreviewState.HpText = hpText
    PreviewState.HpTextStroke = hpTextStroke
    PreviewState.NameLbl = nameLbl
    PreviewState.NameStroke = nameStroke
    PreviewState.InfoLbl = infoLbl
    PreviewState.InfoStroke = infoStroke
    PreviewState.DistLbl = distLbl
    PreviewState.DistStroke = distStroke
    PreviewState.FlagsLbl = flagsLbl
    PreviewState.FlagsStroke = flagsStroke
    PreviewState.HeadDot = headDot
end

local function updatePreviewOverlay()
    if not EspState.Active or not ESPPreview or not ESPPreview.WindowFrame then
        return
    end
    if not ESPPreview.WindowFrame.Visible then
        if PreviewState.EditorOpen then
            closePreviewEditor()
        end
        return
    end

    ensurePreviewOverlay()
    local ov = PreviewState.Overlay
    if not ov then
        return
    end
    local sz = ov.AbsoluteSize
    if sz.X <= 10 or sz.Y <= 10 then
        return
    end

    local vm = ESPPreview.GetViewmodel and ESPPreview.GetViewmodel() or nil
    local pCam = ESPPreview.Camera
    local root = vm and (vm:FindFirstChild("HumanoidRootPart") or vm.PrimaryPart) or nil
    local headPart = vm and vm:FindFirstChild("Head") or nil

    local boxCol, boxColA = getColorFlag("ESPBoxColor", Color3.fromRGB(255, 255, 255))
    local fillCol, fillAlpha = getColorFlag("ESPBoxFillColor", Color3.fromRGB(15, 17, 22), 0.85)
    local boxStyle = getFlag("ESPBoxStyle", "Full")
    local boxThick = math.max(1, math.floor(math.clamp(tonumber(getFlag("ESPBoxThickness", 1)) or 1, 1, 4) + 0.5))
    local boxOutline = getFlag("ESPBoxOutline", true)
    local boxOn = getFlag("ESPBox", true)
    local boxFillOn = getFlag("ESPBoxFill", false) and boxStyle ~= "3D"
    local cornerPct = math.clamp(tonumber(getFlag("ESPCornerLength", 22)) or 22, 10, 50) / 100

    local hpOn = getFlag("ESPHealthBar", true)
    local hpSide = getFlag("ESPHealthSide", "Left")
    local barW = math.clamp(tonumber(getFlag("ESPHealthWidth", 2)) or 2, 1, 5)
    local hpTextOn = getFlag("ESPHealthText", true)

    local outlineOn = getFlag("ESPTextOutline", true)
    local defaultFont = normalizeEspFont(getFlag("ESPFont", "Smallest Pixel"))
    local infoFontName = normalizeEspFont(getFlag("ESPInfoFont", defaultFont))
    local nameFontName = normalizeEspFont(getFlag("ESPNameFont", defaultFont))
    local flagsFontName = normalizeEspFont(getFlag("ESPFlagsFont", defaultFont))
    local defaultSize = tonumber(getFlag("ESPTextSize", 10)) or 10
    local nameSize = math.clamp(tonumber(getFlag("ESPNameSize", defaultSize)) or 10, 7, 24)
    local infoSize = math.clamp(tonumber(getFlag("ESPInfoSize", math.max(7, nameSize - 1))) or 9, 7, 24)
    local flagsSize = math.clamp(tonumber(getFlag("ESPFlagsSize", math.max(7, nameSize - 1))) or 9, 7, 24)

    local nameOn = getFlag("ESPName", true)
    local nameCol = getColorFlag("ESPNameColor", Color3.fromRGB(255, 255, 255))
    local nameMode = getFlag("ESPNameMode", "DisplayName")
    local sampleName = LocalPlayer and ((nameMode == "DisplayName" and LocalPlayer.DisplayName ~= "") and LocalPlayer.DisplayName or LocalPlayer.Name) or "Player"
    local wepOn = getFlag("ESPWeapon", true)
    local distOn = getFlag("ESPDistance", true)
    local infoCol = getColorFlag("ESPWeaponColor", Color3.fromRGB(230, 230, 230))
    local flagsOn = getFlag("ESPFlags", false)
    local hdOn = getFlag("ESPHeadDot", false)
    local hdCol = getColorFlag("ESPHeadDotColor", Color3.fromRGB(255, 100, 100))
    local skelOn = getFlag("ESPSkeleton", false)
    local skelCol = getColorFlag("ESPSkeletonColor", Color3.fromRGB(255, 255, 255))

    -- Dirty check
    local rootPos = root and root.Position or Vector3.zero
    local headPos = (headPart and headPart:IsA("BasePart")) and headPart.Position or Vector3.zero
    local camPos = pCam and pCam.CFrame.Position or Vector3.zero
    local pk = PreviewState.LastKey
    if type(pk) ~= "table" then
        pk = {}
        PreviewState.LastKey = pk
    end
    local hpTextVis = hpOn and hpTextOn
    local curHpBoundsW = (hpOn and hpSide == "Right" and hpTextOn and flagsOn and PreviewState.HpText) and PreviewState.HpText.TextBounds.X or nil
    local curHpBoundsH = (hpOn and (hpSide == "Left" or hpSide == "Right") and hpTextOn and PreviewState.HpText) and PreviewState.HpText.TextBounds.Y or nil
    local curWepBoundsH = (wepOn and distOn and PreviewState.InfoLbl) and PreviewState.InfoLbl.TextBounds.Y or nil
    local dirty = skelOn or (boxOn and boxStyle == "3D")
        or pk.w ~= sz.X or pk.h ~= sz.Y or pk.vm ~= vm
        or pk.rp ~= rootPos or pk.hp ~= headPos or pk.cp ~= camPos
        or pk.boxOn ~= boxOn or pk.boxStyle ~= boxStyle or pk.boxFillOn ~= boxFillOn or pk.boxOutline ~= boxOutline
        or pk.boxCol ~= boxCol or pk.boxThick ~= boxThick or pk.cornerPct ~= cornerPct
        or pk.fillCol ~= fillCol or pk.fillAlpha ~= fillAlpha
        or pk.hpOn ~= hpOn or pk.hpSide ~= hpSide or pk.barW ~= barW or pk.hpTextOn ~= hpTextOn
        or pk.nameSize ~= nameSize or pk.infoSize ~= infoSize or pk.flagsSize ~= flagsSize
        or pk.nameFont ~= nameFontName or pk.infoFont ~= infoFontName or pk.flagsFont ~= flagsFontName
        or pk.outlineOn ~= outlineOn or pk.nameOn ~= nameOn or pk.sampleName ~= sampleName or pk.nameCol ~= nameCol
        or pk.wepOn ~= wepOn or pk.distOn ~= distOn or pk.infoCol ~= infoCol
        or pk.flagsOn ~= flagsOn or pk.hdOn ~= hdOn or pk.hdCol ~= hdCol
        or pk.skelOn ~= skelOn or pk.skelCol ~= skelCol
        or pk.hpTextW ~= curHpBoundsW or pk.hpTextH ~= curHpBoundsH or pk.wepTextH ~= curWepBoundsH
    if not dirty then
        return
    end
    pk.w, pk.h, pk.vm = sz.X, sz.Y, vm
    pk.rp, pk.hp, pk.cp = rootPos, headPos, camPos
    pk.boxOn, pk.boxStyle, pk.boxFillOn, pk.boxOutline = boxOn, boxStyle, boxFillOn, boxOutline
    pk.boxCol, pk.boxThick, pk.cornerPct = boxCol, boxThick, cornerPct
    pk.fillCol, pk.fillAlpha = fillCol, fillAlpha
    pk.hpOn, pk.hpSide, pk.barW, pk.hpTextOn = hpOn, hpSide, barW, hpTextOn
    pk.nameSize, pk.infoSize, pk.flagsSize = nameSize, infoSize, flagsSize
    pk.nameFont, pk.infoFont, pk.flagsFont = nameFontName, infoFontName, flagsFontName
    pk.outlineOn, pk.nameOn, pk.sampleName, pk.nameCol = outlineOn, nameOn, sampleName, nameCol
    pk.wepOn, pk.distOn, pk.infoCol = wepOn, distOn, infoCol
    pk.flagsOn, pk.hdOn, pk.hdCol = flagsOn, hdOn, hdCol
    pk.skelOn, pk.skelCol = skelOn, skelCol
    pk.hpTextW, pk.hpTextH, pk.wepTextH = curHpBoundsW, curHpBoundsH, curWepBoundsH

    local x, y, w, h
    local headPos2D = nil
    local headRad = 4
    local project = nil

    if vm and pCam then
        project = makeProjector(pCam, sz)
        x, y, w, h = projectCorners(vm, project, nil)
        if headPart and headPart:IsA("BasePart") then
            local hs = project(headPart.Position)
            if hs.Z > 0.001 then
                headPos2D = Vector2.new(math.floor(hs.X + 0.5), math.floor(hs.Y + 0.5))
                local halfFov = math.rad(math.clamp(pCam.FieldOfView * 0.5, 0.5, 89.5))
                local focalY = (sz.Y * 0.5) / math.tan(halfFov)
                local invH = focalY / math.max(hs.Z, 0.1)
                headRad = math.clamp(math.floor(headPart.Size.Y * invH * 0.22 + 0.5), 2, 6)
            end
        end
    end

    if not x then
        w = math.max(2, math.floor(sz.X * 0.44 + 0.5))
        h = math.max(2, math.floor(sz.Y * 0.62 + 0.5))
        x = math.floor((sz.X - w) * 0.5 + 0.5)
        y = math.floor((sz.Y - h) * 0.5 + 0.5)
    end
    local bx = math.floor(x + 0.5)
    local by = math.floor(y + 0.5)
    local bw = math.max(2, math.floor(x + w + 0.5) - bx)
    local bh = math.max(2, math.floor(y + h + 0.5) - by)

    if not headPos2D then
        headPos2D = Vector2.new(bx + math.floor(bw * 0.5), by + math.floor(bh * 0.14 + 0.5))
    end

    local _ = boxColA
    local t = math.max(1, math.floor(boxThick + 0.5))
    local fillInset = (boxOn and boxStyle ~= "3D") and t or 0
    PreviewState.BoxFill.Position = UDim2.fromOffset(bx + fillInset, by + fillInset)
    PreviewState.BoxFill.Size = UDim2.fromOffset(math.max(1, bw - 2 * fillInset), math.max(1, bh - 2 * fillInset))
    PreviewState.BoxFill.BackgroundColor3 = fillCol
    PreviewState.BoxFill.BackgroundTransparency = 1 - fillAlpha
    PreviewState.BoxFill.Visible = boxFillOn

    local drawn3D = false
    if boxOn and boxStyle == "3D" then
        drawn3D = EspState.ProjectPreview3D(vm, pCam, sz.X, sz.Y, PreviewState.Box3DLines, boxCol, boxThick)
    end
    if not drawn3D then
        for i = 1, 12 do
            if PreviewState.Box3DLines[i].Visible then
                PreviewState.Box3DLines[i].Visible = false
            end
        end
    end

    local showFullRect = boxOn and (boxStyle == "Full" or (boxStyle == "3D" and not drawn3D))
    PreviewState.BoxBorder.Position = UDim2.fromOffset(bx, by)
    PreviewState.BoxBorder.Size = UDim2.fromOffset(bw, bh)
    PreviewState.BoxBorder.Visible = showFullRect
    PreviewState.BoxOutStroke.Enabled = boxOutline
    PreviewState.BoxInner.Position = UDim2.fromOffset(t, t)
    PreviewState.BoxInner.Size = UDim2.fromOffset(math.max(1, bw - 2 * t), math.max(1, bh - 2 * t))
    PreviewState.BoxStroke.Color = boxCol
    PreviewState.BoxStroke.Thickness = t
    PreviewState.BoxInnerOut.Position = UDim2.fromOffset(t + 1, t + 1)
    PreviewState.BoxInnerOut.Size = UDim2.fromOffset(math.max(1, bw - 2 * t - 2), math.max(1, bh - 2 * t - 2))
    PreviewState.BoxInnerOut.Visible = boxOutline and bw > (2 * t + 2) and bh > (2 * t + 2)

    local showCorners = boxOn and boxStyle == "Corners"
    if showCorners then
        local maxLenX = math.max(1, math.floor(bw * 0.5))
        local maxLenY = math.max(1, math.floor(bh * 0.5))
        local lx = math.min(maxLenX, math.max(math.min(maxLenX, 4), math.floor(bw * cornerPct + 0.5)))
        local ly = math.min(maxLenY, math.max(math.min(maxLenY, 4), math.floor(bh * cornerPct + 0.5)))
        local vLen = math.max(0, ly - t)
        local function setCornerRect(idx, rx, ry, rw, rh, ox, oy, ow, oh)
            local seg = PreviewState.Corners[idx]
            local out = PreviewState.CornerOuts[idx]
            if rw <= 0 or rh <= 0 then
                seg.Visible = false
                out.Visible = false
                return
            end
            seg.Position = UDim2.fromOffset(rx, ry)
            seg.Size = UDim2.fromOffset(rw, rh)
            seg.BackgroundColor3 = boxCol
            seg.Visible = true
            out.Position = UDim2.fromOffset(ox, oy)
            out.Size = UDim2.fromOffset(ow, oh)
            out.Visible = boxOutline
        end
        setCornerRect(1, bx, by, lx, t, bx - 1, by - 1, lx + 2, t + 2)
        setCornerRect(2, bx, by + t, t, vLen, bx - 1, by + t + 1, t + 2, vLen)
        setCornerRect(3, bx + bw - lx, by, lx, t, bx + bw - lx - 1, by - 1, lx + 2, t + 2)
        setCornerRect(4, bx + bw - t, by + t, t, vLen, bx + bw - t - 1, by + t + 1, t + 2, vLen)
        setCornerRect(5, bx, by + bh - t, lx, t, bx - 1, by + bh - t - 1, lx + 2, t + 2)
        setCornerRect(6, bx, by + bh - ly, t, vLen, bx - 1, by + bh - ly - 1, t + 2, vLen)
        setCornerRect(7, bx + bw - lx, by + bh - t, lx, t, bx + bw - lx - 1, by + bh - t - 1, lx + 2, t + 2)
        setCornerRect(8, bx + bw - t, by + bh - ly, t, vLen, bx + bw - t - 1, by + bh - ly - 1, t + 2, vLen)
    else
        for i = 1, 8 do
            PreviewState.Corners[i].Visible = false
            PreviewState.CornerOuts[i].Visible = false
        end
    end
    PreviewState.Hits.box.Position = UDim2.fromOffset(bx, by)
    PreviewState.Hits.box.Size = UDim2.fromOffset(bw, bh)
    PreviewState.Hits.box.Visible = true

    -- Health bar & text
    local demoRatio = 0.84
    local hpCol = getHealthColor(demoRatio)
    local hpTextSize = math.max(7, infoSize - 1)
    PreviewState.HpText.Visible = hpTextVis
    PreviewState.HpText.Text = "84"
    PreviewState.HpText.FontFace = PREVIEW_FONT_MAP[infoFontName] or Library.Font
    PreviewState.HpText.TextSize = hpTextSize
    PreviewState.HpText.TextColor3 = Color3.fromRGB(255, 255, 255)
    PreviewState.HpTextStroke.Enabled = outlineOn

    local hpBounds = PreviewState.HpText.TextBounds
    local htW = (hpBounds and hpBounds.X > 0) and hpBounds.X or (2 * hpTextSize * 0.55)
    local htH = (hpBounds and hpBounds.Y > 0) and hpBounds.Y or hpTextSize

    PreviewState.HpBg.Visible = hpOn
    PreviewState.HpFill.Visible = hpOn
    PreviewState.HpFill.BackgroundColor3 = hpCol

    local fillH = (bh > 0) and math.clamp(math.floor(bh * demoRatio + 0.5), 1, bh) or 0
    local fillW = (bw > 0) and math.clamp(math.floor(bw * demoRatio + 0.5), 1, bw) or 0
    local hx, hy, hw, hh
    if hpSide == "Left" then
        local barX = bx - 3 - barW
        hx, hy, hw, hh = barX - 1, by - 1, barW + 2, bh + 2
        PreviewState.HpFill.Position = UDim2.fromOffset(1, 1 + (bh - fillH))
        PreviewState.HpFill.Size = UDim2.fromOffset(barW, fillH)
        PreviewState.HpText.AnchorPoint = Vector2.new(1, 0)
        PreviewState.HpText.Position = UDim2.fromOffset(barX - 3, math.clamp(by + (bh - fillH) - math.floor(htH * 0.5), by - 1, math.max(by - 1, by + bh - htH + 1)))
    elseif hpSide == "Right" then
        local barX = bx + bw + 3
        hx, hy, hw, hh = barX - 1, by - 1, barW + 2, bh + 2
        PreviewState.HpFill.Position = UDim2.fromOffset(1, 1 + (bh - fillH))
        PreviewState.HpFill.Size = UDim2.fromOffset(barW, fillH)
        PreviewState.HpText.AnchorPoint = Vector2.new(0, 0)
        PreviewState.HpText.Position = UDim2.fromOffset(barX + barW + 3, math.clamp(by + (bh - fillH) - math.floor(htH * 0.5), by - 1, math.max(by - 1, by + bh - htH + 1)))
    else
        local barY = by + bh + 3
        hx, hy, hw, hh = bx - 1, barY - 1, bw + 2, barW + 2
        PreviewState.HpFill.Position = UDim2.fromOffset(1, 1)
        PreviewState.HpFill.Size = UDim2.fromOffset(fillW, barW)
        PreviewState.HpText.AnchorPoint = Vector2.new(0.5, 0)
        PreviewState.HpText.Position = UDim2.fromOffset(bx + math.floor(bw * 0.5), barY + barW + 2)
    end
    PreviewState.HpBg.Position = UDim2.fromOffset(hx, hy)
    PreviewState.HpBg.Size = UDim2.fromOffset(hw, hh)
    PreviewState.Hits.health.Position = UDim2.fromOffset(hx - 2, hy - 1)
    PreviewState.Hits.health.Size = UDim2.fromOffset(math.max(12, hw + 4), math.max(12, hh + 2))
    PreviewState.Hits.health.Visible = hpOn

    local centerX = bx + math.floor(bw * 0.5)

    -- Name
    PreviewState.NameLbl.Visible = nameOn
    PreviewState.NameLbl.Text = sampleName
    PreviewState.NameLbl.FontFace = PREVIEW_FONT_MAP[nameFontName] or Library.Font
    PreviewState.NameLbl.TextSize = nameSize
    PreviewState.NameLbl.TextColor3 = nameCol
    PreviewState.NameLbl.Position = UDim2.fromOffset(centerX, by - 3)
    PreviewState.NameStroke.Enabled = outlineOn
    local nameHitW = math.max(bw, 60)
    PreviewState.Hits.name.Position = UDim2.fromOffset(centerX - math.floor(nameHitW * 0.5), by - nameSize - 6)
    PreviewState.Hits.name.Size = UDim2.fromOffset(nameHitW, nameSize + 6)
    PreviewState.Hits.name.Visible = nameOn

    -- Weapon & distance
    local extraY = 3
    if hpOn and hpSide == "Bottom" then
        extraY = barW + (hpTextVis and (hpTextSize + 8) or 6)
    end
    local infoFontFace = PREVIEW_FONT_MAP[infoFontName] or Library.Font
    local curY = by + bh + extraY
    local infoTopY = curY
    local infoTotalH = 0

    PreviewState.InfoLbl.Visible = wepOn
    if wepOn then
        PreviewState.InfoLbl.Text = "AK-47"
        PreviewState.InfoLbl.FontFace = infoFontFace
        PreviewState.InfoLbl.TextSize = infoSize
        PreviewState.InfoLbl.TextColor3 = infoCol
        PreviewState.InfoLbl.Position = UDim2.fromOffset(centerX, curY)
        PreviewState.InfoStroke.Enabled = outlineOn
        local wepH = (PreviewState.InfoLbl.TextBounds and PreviewState.InfoLbl.TextBounds.Y > 0) and PreviewState.InfoLbl.TextBounds.Y or infoSize
        curY = curY + math.floor(wepH + 0.5) + 1
        infoTotalH = infoTotalH + math.floor(wepH + 0.5)
    end

    PreviewState.DistLbl.Visible = distOn
    if distOn then
        PreviewState.DistLbl.Text = "42m"
        PreviewState.DistLbl.FontFace = infoFontFace
        PreviewState.DistLbl.TextSize = infoSize
        PreviewState.DistLbl.TextColor3 = Color3.fromRGB(185, 185, 185)
        PreviewState.DistLbl.Position = UDim2.fromOffset(centerX, curY)
        PreviewState.DistStroke.Enabled = outlineOn
        local distH = (PreviewState.DistLbl.TextBounds and PreviewState.DistLbl.TextBounds.Y > 0) and PreviewState.DistLbl.TextBounds.Y or infoSize
        infoTotalH = (wepOn and (infoTotalH + 1) or 0) + math.floor(distH + 0.5)
    end

    local infoOn = wepOn or distOn
    local infoHitW = math.max(bw, 64)
    PreviewState.Hits.info.Position = UDim2.fromOffset(centerX - math.floor(infoHitW * 0.5), infoTopY - 1)
    PreviewState.Hits.info.Size = UDim2.fromOffset(infoHitW, math.max(infoSize, infoTotalH) + 6)
    PreviewState.Hits.info.Visible = infoOn

    -- Flags
    local fx
    if hpOn and hpSide == "Right" then
        local barX = bx + bw + 3
        fx = barX + barW + (hpTextVis and (3 + math.floor(htW + 0.5) + 3) or 4)
    else
        fx = bx + bw + 3
    end
    PreviewState.FlagsLbl.Visible = flagsOn
    PreviewState.FlagsLbl.Text = "VIS\nAIR"
    PreviewState.FlagsLbl.FontFace = PREVIEW_FONT_MAP[flagsFontName] or Library.Font
    PreviewState.FlagsLbl.TextSize = flagsSize
    PreviewState.FlagsLbl.TextColor3 = Color3.fromRGB(220, 220, 220)
    PreviewState.FlagsLbl.Position = UDim2.fromOffset(fx, by)
    PreviewState.FlagsStroke.Enabled = outlineOn
    PreviewState.Hits.flags.Position = UDim2.fromOffset(fx - 2, by)
    PreviewState.Hits.flags.Size = UDim2.fromOffset(30, flagsSize * 2 + 8)
    PreviewState.Hits.flags.Visible = flagsOn

    -- Head Dot
    PreviewState.HeadDot.Visible = hdOn
    PreviewState.HeadDot.BackgroundColor3 = hdCol
    PreviewState.HeadDot.Size = UDim2.fromOffset(headRad * 2, headRad * 2)
    PreviewState.HeadDot.Position = UDim2.fromOffset(headPos2D.X, headPos2D.Y)
    PreviewState.Hits.headdot.Position = UDim2.fromOffset(headPos2D.X - 10, headPos2D.Y - 10)
    PreviewState.Hits.headdot.Size = UDim2.fromOffset(20, 20)
    PreviewState.Hits.headdot.Visible = hdOn

    -- Skeleton
    if skelOn and vm and project then
        local hum = vm:FindFirstChildOfClass("Humanoid")
        local bones = (hum and hum.RigType == Enum.HumanoidRigType.R6) and R6_BONES or R15_BONES
        for i = 1, #PreviewState.SkelLines do
            local pair = bones[i]
            local ln = PreviewState.SkelLines[i]
            local p0 = pair and vm:FindFirstChild(pair[1])
            local p1 = pair and vm:FindFirstChild(pair[2])
            if p0 and p1 and p0:IsA("BasePart") and p1:IsA("BasePart") then
                local s0 = project(EspState.BoneWorldPos(p0, pair[3]))
                local s1 = project(EspState.BoneWorldPos(p1, pair[4]))
                if s0.Z > 0.001 and s1.Z > 0.001 then
                    local okSeg, sx0, sy0, sx1, sy1 = EspState.ClipScreenSegment(s0.X, s0.Y, s1.X, s1.Y, 0, 0, sz.X, sz.Y)
                    if okSeg then
                        local ldx = sx1 - sx0
                        local ldy = sy1 - sy0
                        local dist = math.sqrt(ldx * ldx + ldy * ldy)
                        ln.Position = UDim2.fromOffset(math.floor((sx0 + sx1) * 0.5 + 0.5), math.floor((sy0 + sy1) * 0.5 + 0.5))
                        ln.Size = UDim2.fromOffset(math.max(1, math.floor(dist + 0.5)), 1)
                        ln.Rotation = math.deg(math.atan2(ldy, ldx))
                        ln.BackgroundColor3 = skelCol
                        ln.Visible = true
                    else
                        ln.Visible = false
                    end
                else
                    ln.Visible = false
                end
            else
                ln.Visible = false
            end
        end
    else
        for i = 1, #PreviewState.SkelLines do
            if PreviewState.SkelLines[i].Visible then
                PreviewState.SkelLines[i].Visible = false
            end
        end
    end
    PreviewState.Hits.skeleton.Position = UDim2.fromOffset(bx + math.floor(bw * 0.25), by + math.floor(bh * 0.2))
    PreviewState.Hits.skeleton.Size = UDim2.fromOffset(math.max(12, math.floor(bw * 0.5)), math.max(12, math.floor(bh * 0.6)))
    PreviewState.Hits.skeleton.Visible = skelOn

    if PreviewState.HoveredElement then
        local hoveredHit = PreviewState.Hits[PreviewState.HoveredElement]
        if hoveredHit and not hoveredHit.Visible then
            PreviewState.HoveredElement = nil
            if PreviewState.Hint then
                PreviewState.Hint.TextColor3 = Library.Theme["Inactive Text"]
                PreviewState.Hint.Text = "RMB element to edit"
            end
        end
    end
end
--#endregion

--#region Silent Aim
local SilentState = {
    Target = nil,
    TargetPart = nil,
    TargetPos = nil,
    RawTargetPos = nil,
    SmoothedVel = Vector3.new(0, 0, 0),
    HasVel = false,
    HooksInstalled = false,
    HooksActive = false,
    OrigNamecall = nil,
    OrigIndex = nil,
    HookedFuncs = {},
    ToolConn = nil,
    CharConn = nil,
    RawMouse = LocalPlayer and LocalPlayer:GetMouse() or nil,
    LastMethod = nil,
    ModeFlags = {
        all = true,
        fastcast = true,
        raycast = true,
        findray = true,
        shapecast = true,
        mouse = true,
        camray = true,
        teleport = false,
    },
    FastCastScanned = false,
    SeenToolNames = {},
    LastGcScan = 0,
    ScratchBones = {},
    RandomBoneName = nil,
    RandomBoneTime = 0,
    InNamecall = false,
    InFastCast = false,
    FrameId = 0,
    MouseRollFrame = -1,
    MouseRollPass = true,
    LastFovVis = false,
    LastFovStyle = nil,
    LastFovX = nil,
    LastFovY = nil,
    LastFovR = nil,
    LastFovCol = nil,
    LastFovCol2 = nil,
    LastFovThick = nil,
    LastFovOutT = nil,
    LastFovFillT = nil,
    FovSeq = nil,
    FovRot = 0,
    LastFovRot = nil,
    LastSnapVis = false,
    GuiCircle = nil,
    GuiStroke = nil,
    GuiOutStroke = nil,
    GuiFillGrad = nil,
    GuiStrokeGrad = nil,
    GuiSnapOutline = nil,
    GuiSnapLine = nil,
    LastGuiFovX = nil,
    LastGuiFovY = nil,
    LastGuiFovR = nil,
    LastGuiFovCol = nil,
    FOVOutline = hasDrawing and newDrawing("Circle", {
        Visible = false,
        Filled = false,
        Color = Color3.new(0, 0, 0),
        Thickness = 3,
        NumSides = 64,
        Transparency = 0.45,
        ZIndex = 16,
    }) or nil,
    FOVCircle = hasDrawing and newDrawing("Circle", {
        Visible = false,
        Filled = false,
        Color = Color3.fromRGB(220, 220, 220),
        Thickness = 1,
        NumSides = 64,
        Transparency = 0.75,
        ZIndex = 17,
    }) or nil,
    SnapOutline = hasDrawing and newDrawing("Line", {
        Visible = false,
        Color = Color3.new(0, 0, 0),
        Thickness = 3,
        Transparency = 0.6,
        ZIndex = 16,
    }) or nil,
    SnapLine = hasDrawing and newDrawing("Line", {
        Visible = false,
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = 1,
        Transparency = 0.85,
        ZIndex = 17,
    }) or nil,
}

local function isSilentTeammate(player)
    return AimState.IsTeammate(player, "SilentTeamCheck")
end

local function isSilentPartVisible(camera, character, part)
    return AimState.IsPartVisible(camera, character, part, "SilentVisibleCheck")
end

local function resolveSilentBone(character, camera, aimOrigin, cache)
    local mode = getFlag("SilentBone", "Head")
    if mode == "Random" then
        local now = os.clock()
        if SilentState.RandomBoneName and (now - SilentState.RandomBoneTime) < 0.25 then
            local stickyPart = character:FindFirstChild(SilentState.RandomBoneName)
            if stickyPart and stickyPart:IsA("BasePart") then
                local sp = camera:WorldToViewportPoint(stickyPart.Position)
                return stickyPart, sp
            end
        end
        local chosen, sp = AimState.ResolveBone(character, cache, "Random", camera, aimOrigin, SilentState.ScratchBones)
        if chosen then
            SilentState.RandomBoneName = chosen.Name
            SilentState.RandomBoneTime = now
        end
        return chosen, sp
    end
    return AimState.ResolveBone(character, cache, mode, camera, aimOrigin, nil)
end

local function pickSilentTarget(camera, aimOrigin, fov)
    local priority = getFlag("SilentPriority", "Crosshair")
    local maxDist = tonumber(getFlag("SilentMaxDistance", 1000)) or 1000
    if maxDist ~= maxDist then maxDist = 1000 end
    local boneMode = getFlag("SilentBone", "Head")
    local bestPlayer, bestPart = nil, nil
    local bestScore = math.huge

    for player, entry in pairs(EspState.Entries) do
        local character, humanoid, root, cache = AimState.GetTargetData(player, entry, "SilentTeamCheck")
        if not character then
            continue
        end
        local worldDist = (root.Position - camera.CFrame.Position).Magnitude
        if worldDist > maxDist then
            continue
        end

        local part, sp, knownFovDist
        if boneMode == "Random" and player ~= SilentState.Target then
            local probe = (cache and cache.Head) or root
            sp = camera:WorldToViewportPoint(probe.Position)
            part = probe
        else
            part, sp, knownFovDist = resolveSilentBone(character, camera, aimOrigin, cache)
        end

        if not part or not sp or sp.Z <= 0 then
            continue
        end
        local fovDist = knownFovDist or (Vector2.new(sp.X, sp.Y) - aimOrigin).Magnitude
        if fovDist > fov then
            continue
        end
        if not isSilentPartVisible(camera, character, part) then
            continue
        end
        local score = fovDist
        if priority == "Distance" then
            score = worldDist
        elseif priority == "Health" then
            score = humanoid.Health
        end
        if score < bestScore then
            bestScore = score
            bestPlayer = player
            bestPart = part
        end
    end

    if bestPlayer and boneMode == "Random" and bestPlayer ~= SilentState.Target then
        SilentState.RandomBoneName = nil
        local bestChar = bestPlayer.Character
        local bestEntry = EspState.Entries[bestPlayer]
        local bestCache = bestChar and bestEntry and EspState.RefreshCharacterCache(bestEntry, bestChar) or nil
        if bestChar then
            local randPart = resolveSilentBone(bestChar, camera, aimOrigin, bestCache)
            if randPart and isSilentPartVisible(camera, bestChar, randPart) then
                bestPart = randPart
            end
        end
    end

    return bestPlayer, bestPart
end

local function rollSilentChance()
    local chance = tonumber(getFlag("SilentHitChance", 100)) or 100
    return chance >= 100 or math.random(1, 100) <= chance
end

SilentState.RollMouseChance = function()
    if SilentState.MouseRollFrame ~= SilentState.FrameId then
        SilentState.MouseRollFrame = SilentState.FrameId
        SilentState.MouseRollPass = rollSilentChance()
    end
    return SilentState.MouseRollPass
end

local function getSilentModeFlags()
    local mode = Flags["SilentMethod"] or "All"
    if SilentState.LastMethod ~= mode then
        SilentState.LastMethod = mode
        local mf = SilentState.ModeFlags
        local all = (mode == "All" or mode == "Universal (All)")
        mf.all = all
        mf.fastcast = all or mode == "FastCast" or mode == "FireWithBlacklist (FastCast)"
        mf.raycast = all or mode == "Raycast" or mode == "Bullet Teleport"
        mf.findray = all or mode == "FindPartOnRay" or mode == "Bullet Teleport"
        mf.shapecast = all or mode == "Shapecast" or mode == "Spherecast / Blockcast"
        mf.mouse = all or mode == "Mouse.Hit"
        mf.camray = all or mode == "Camera.Ray"
        mf.teleport = mode == "Bullet Teleport"
    end
    return SilentState.ModeFlags
end

local function hookSingleFunc(fn, wrapperFactory)
    if type(fn) ~= "function" or SilentState.HookedFuncs[fn] then
        return false
    end
    if typeof(hookfunction) ~= "function" or typeof(newcclosure) ~= "function" then
        return false
    end
    local ok, orig = pcall(function()
        local capturedOrig
        capturedOrig = hookfunction(fn, newcclosure(wrapperFactory(function()
            return capturedOrig
        end)))
        return capturedOrig
    end)
    if ok and type(orig) == "function" then
        SilentState.HookedFuncs[fn] = orig
        return true
    end
    return false
end

local function scanFastCastCasters()
    if typeof(getgc) ~= "function" or typeof(hookfunction) ~= "function" or typeof(newcclosure) ~= "function" then
        return 0
    end
    SilentState.FastCastScanned = true
    SilentState.LastGcScan = os.clock()
    local hookedCount = 0
    local ok, gc = pcall(getgc, true)
    if not ok or type(gc) ~= "table" then
        return 0
    end

    for _, obj in ipairs(gc) do
        if type(obj) == "table" then
            local fBl = rawget(obj, "FireWithBlacklist")
            local fWl = rawget(obj, "FireWithWhitelist")
            local fFire = rawget(obj, "Fire")
            local isFastCast = (type(fBl) == "function" or type(fWl) == "function")
                or (type(fFire) == "function" and (
                    rawget(obj, "RayHit") ~= nil
                    or rawget(obj, "LengthChanged") ~= nil
                    or rawget(obj, "CastTerminating") ~= nil
                    or rawget(obj, "WorldRoot") ~= nil
                    or type(rawget(obj, "NewBehavior")) == "function"
                ))

            if isFastCast then
                for _, methodName in ipairs({ "FireWithBlacklist", "FireWithWhitelist", "Fire" }) do
                    local fn = rawget(obj, methodName)
                    if type(fn) == "function" and not SilentState.HookedFuncs[fn] then
                        local hooked = hookSingleFunc(fn, function(getOrig)
                            return function(self, origin, direction, ...)
                                local targetPos = SilentState.TargetPos
                                if SilentState.HooksActive and targetPos and not SilentState.InFastCast and not checkcaller() and not Library.WindowOpenState then
                                    local mf = getSilentModeFlags()
                                    if mf.fastcast and typeof(origin) == "Vector3" and typeof(direction) == "Vector3" then
                                        SilentState.InFastCast = true
                                        local res
                                        if rollSilentChance() then
                                            local toTarget = targetPos - origin
                                            if toTarget.Magnitude > 0.001 then
                                                local mag = direction.Magnitude
                                                local newDir = toTarget.Unit * (mag > 0.001 and mag or 1)
                                                res = table.pack(pcall(getOrig(), self, origin, newDir, ...))
                                            else
                                                res = table.pack(pcall(getOrig(), self, origin, direction, ...))
                                            end
                                        else
                                            res = table.pack(pcall(getOrig(), self, origin, direction, ...))
                                        end
                                        SilentState.InFastCast = false
                                        if res[1] then
                                            return table.unpack(res, 2, res.n)
                                        end
                                        error(res[2], 0)
                                    end
                                end
                                return getOrig()(self, origin, direction, ...)
                            end
                        end)
                        if hooked then
                            hookedCount = hookedCount + 1
                        end
                    end
                end
            end
        end
    end
    return hookedCount
end

scanFastCastRef = scanFastCastCasters

local function installWorkspaceDotHooks()
    if typeof(hookfunction) ~= "function" then
        return
    end
    -- Catches scripts that cache workspace.Raycast / workspace.FindPartOnRayWithIgnoreList instead of : method calls
    local rayMethods = { "Raycast", "FindPartOnRay", "FindPartOnRayWithIgnoreList", "FindPartOnRayWithWhitelist", "Spherecast", "Blockcast" }
    for _, mName in ipairs(rayMethods) do
        local ok, fn = pcall(function() return Workspace[mName] end)
        if ok and type(fn) == "function" and not SilentState.HookedFuncs[fn] then
            hookSingleFunc(fn, function(getOrig)
                return function(self, a1, a2, a3, ...)
                    local targetPos = SilentState.TargetPos
                    if SilentState.HooksActive and targetPos and not SilentState.InNamecall and self == Workspace and not checkcaller() and not Library.WindowOpenState then
                        local mf = getSilentModeFlags()
                        if mName == "Raycast" and mf.raycast and typeof(a1) == "Vector3" and typeof(a2) == "Vector3" and a2.Magnitude > 0.01 and rollSilentChance() then
                            if mf.teleport then
                                local tp = SilentState.RawTargetPos or targetPos
                                local toTarget = tp - a1
                                local unit = toTarget.Magnitude > 0.001 and toTarget.Unit or a2.Unit
                                return getOrig()(self, tp - unit * 2, unit * 2.5, a3, ...)
                            end
                            local toTarget = targetPos - a1
                            if toTarget.Magnitude > 0.001 then
                                return getOrig()(self, a1, toTarget.Unit * a2.Magnitude, a3, ...)
                            end
                        elseif (mName == "FindPartOnRay" or mName == "FindPartOnRayWithIgnoreList" or mName == "FindPartOnRayWithWhitelist") and mf.findray and typeof(a1) == "Ray" and a1.Direction.Magnitude > 0.01 and rollSilentChance() then
                            local newRay = a1
                            if mf.teleport then
                                local tp = SilentState.RawTargetPos or targetPos
                                local toTarget = tp - a1.Origin
                                local unit = toTarget.Magnitude > 0.001 and toTarget.Unit or a1.Direction.Unit
                                newRay = Ray.new(tp - unit * 2, unit * 2.5)
                            else
                                local toTarget = targetPos - a1.Origin
                                if toTarget.Magnitude > 0.001 then
                                    newRay = Ray.new(a1.Origin, toTarget.Unit * a1.Direction.Magnitude)
                                end
                            end
                            return getOrig()(self, newRay, a2, a3, ...)
                        elseif mName == "Spherecast" and mf.shapecast and typeof(a1) == "Vector3" and typeof(a3) == "Vector3" and a3.Magnitude > 0.01 and rollSilentChance() then
                            local toTarget = targetPos - a1
                            if toTarget.Magnitude > 0.001 then
                                return getOrig()(self, a1, a2, toTarget.Unit * a3.Magnitude, ...)
                            end
                        elseif mName == "Blockcast" and mf.shapecast and typeof(a1) == "CFrame" and typeof(a3) == "Vector3" and a3.Magnitude > 0.01 and rollSilentChance() then
                            local toTarget = targetPos - a1.Position
                            if toTarget.Magnitude > 0.001 then
                                return getOrig()(self, a1, a2, toTarget.Unit * a3.Magnitude, ...)
                            end
                        end
                    end
                    return getOrig()(self, a1, a2, a3, ...)
                end
            end)
        end
    end
end

local function bindFastCastToolWatcher()
    if SilentState.ToolConn then
        safeDisconnect(SilentState.ToolConn)
        SilentState.ToolConn = nil
    end
    if SilentState.CharConn then
        safeDisconnect(SilentState.CharConn)
        SilentState.CharConn = nil
    end
    local function watchChar(char)
        if SilentState.ToolConn then
            safeDisconnect(SilentState.ToolConn)
            SilentState.ToolConn = nil
        end
        if not char then return end
        SilentState.ToolConn = char.ChildAdded:Connect(function(child)
            if child:IsA("Tool") and SilentState.HooksActive then
                local mf = getSilentModeFlags()
                local toolKey = child.Name
                if mf.fastcast and not SilentState.SeenToolNames[toolKey] and (os.clock() - SilentState.LastGcScan) > 1.5 then
                    SilentState.SeenToolNames[toolKey] = true
                    task.delay(0.15, function()
                        if EspState.Active and SilentState.HooksActive then
                            scanFastCastCasters()
                        end
                    end)
                end
            end
        end)
    end
    if LocalPlayer then
        watchChar(LocalPlayer.Character)
        SilentState.CharConn = LocalPlayer.CharacterAdded:Connect(watchChar)
    end
end

local function installSilentHooks()
    if SilentState.HooksInstalled then
        SilentState.HooksActive = true
        return
    end
    if typeof(hookmetamethod) ~= "function" or typeof(getnamecallmethod) ~= "function" or typeof(newcclosure) ~= "function" or typeof(checkcaller) ~= "function" then
        Library:Notification("Silent aim unavailable (no hookmetamethod)", 3.5, Library.Theme["Risky"])
        return
    end

    SilentState.RawMouse = LocalPlayer and LocalPlayer:GetMouse() or SilentState.RawMouse

    local ok, err = pcall(function()
        local origNamecall
        local function callOrigWorkspace(self, ...)
            SilentState.InNamecall = true
            local callOk, r1, r2, r3, r4 = pcall(origNamecall, self, ...)
            SilentState.InNamecall = false
            if not callOk then
                error(r1, 0)
            end
            return r1, r2, r3, r4
        end

        local function handleRaycast(self, targetPos, mf, origin, dir, ...)
            if typeof(origin) == "Vector3" and typeof(dir) == "Vector3" and dir.Magnitude > 0.01 and rollSilentChance() then
                if mf.teleport then
                    local tp = SilentState.RawTargetPos or targetPos
                    local toTarget = tp - origin
                    local unit = toTarget.Magnitude > 0.001 and toTarget.Unit or dir.Unit
                    return callOrigWorkspace(self, tp - unit * 2, unit * 2.5, ...)
                end
                local toTarget = targetPos - origin
                if toTarget.Magnitude > 0.001 then
                    return callOrigWorkspace(self, origin, toTarget.Unit * dir.Magnitude, ...)
                end
            end
            return callOrigWorkspace(self, origin, dir, ...)
        end

        local function handleFindRay(self, targetPos, mf, ray, ...)
            if typeof(ray) == "Ray" and ray.Direction.Magnitude > 0.01 and rollSilentChance() then
                if mf.teleport then
                    local tp = SilentState.RawTargetPos or targetPos
                    local toTarget = tp - ray.Origin
                    local unit = toTarget.Magnitude > 0.001 and toTarget.Unit or ray.Direction.Unit
                    return callOrigWorkspace(self, Ray.new(tp - unit * 2, unit * 2.5), ...)
                end
                local toTarget = targetPos - ray.Origin
                if toTarget.Magnitude > 0.001 then
                    return callOrigWorkspace(self, Ray.new(ray.Origin, toTarget.Unit * ray.Direction.Magnitude), ...)
                end
            end
            return callOrigWorkspace(self, ray, ...)
        end

        local function handleShapecast(self, targetPos, isBlock, originOrCf, sizeOrRadius, dir, ...)
            if typeof(dir) == "Vector3" and dir.Magnitude > 0.01 then
                local originPos = isBlock and (typeof(originOrCf) == "CFrame" and originOrCf.Position or nil) or (typeof(originOrCf) == "Vector3" and originOrCf or nil)
                if originPos and rollSilentChance() then
                    local toTarget = targetPos - originPos
                    if toTarget.Magnitude > 0.001 then
                        return callOrigWorkspace(self, originOrCf, sizeOrRadius, toTarget.Unit * dir.Magnitude, ...)
                    end
                end
            end
            return callOrigWorkspace(self, originOrCf, sizeOrRadius, dir, ...)
        end

        local function handleFastCastNamecall(self, targetPos, origin, dir, ...)
            if typeof(origin) == "Vector3" and typeof(dir) == "Vector3" and rollSilentChance() then
                local toTarget = targetPos - origin
                if toTarget.Magnitude > 0.001 then
                    return origNamecall(self, origin, toTarget.Unit * (dir.Magnitude > 0.001 and dir.Magnitude or 1), ...)
                end
            end
            return origNamecall(self, origin, dir, ...)
        end

        origNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local targetPos = SilentState.TargetPos
            if SilentState.HooksActive and targetPos then
                local method = getnamecallmethod()
                if self == Workspace then
                    if (method == "Raycast" or method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" or method == "Spherecast" or method == "Blockcast") and not checkcaller() and not Library.WindowOpenState then
                        local mf = getSilentModeFlags()
                        if method == "Raycast" and mf.raycast then
                            return handleRaycast(self, targetPos, mf, ...)
                        elseif (method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist") and mf.findray then
                            return handleFindRay(self, targetPos, mf, ...)
                        elseif method == "Spherecast" and mf.shapecast then
                            return handleShapecast(self, targetPos, false, ...)
                        elseif method == "Blockcast" and mf.shapecast then
                            return handleShapecast(self, targetPos, true, ...)
                        end
                    end
                elseif (method == "ViewportPointToRay" or method == "ScreenPointToRay") and self == Workspace.CurrentCamera and not checkcaller() and not Library.WindowOpenState then
                    local mf = getSilentModeFlags()
                    if mf.camray and rollSilentChance() then
                        local realRay = origNamecall(self, ...)
                        if typeof(realRay) == "Ray" then
                            local delta = targetPos - realRay.Origin
                            if delta.Magnitude > 0.001 then
                                return Ray.new(realRay.Origin, delta.Unit)
                            end
                        end
                        return realRay
                    end
                elseif (method == "FireWithBlacklist" or method == "FireWithWhitelist" or method == "CastWithBlacklist") and not checkcaller() and not Library.WindowOpenState then
                    local mf = getSilentModeFlags()
                    if mf.fastcast then
                        return handleFastCastNamecall(self, targetPos, ...)
                    end
                end
            end
            return origNamecall(self, ...)
        end))

        SilentState.OrigNamecall = origNamecall

        local origIndex
        origIndex = hookmetamethod(game, "__index", newcclosure(function(self, key)
            local targetPos = SilentState.TargetPos
            if SilentState.HooksActive and targetPos and (key == "Hit" or key == "Target" or key == "UnitRay" or key == "Origin") then
                if (self == Mouse or (SilentState.RawMouse and self == SilentState.RawMouse)) and not checkcaller() and not Library.WindowOpenState then
                    local mf = getSilentModeFlags()
                    if mf.mouse then
                        local targetPart = SilentState.TargetPart
                        if key == "Target" then
                            if targetPart and targetPart.Parent and SilentState.RollMouseChance() then
                                return targetPart
                            end
                        elseif SilentState.RollMouseChance() then
                            local cam = Workspace.CurrentCamera
                            local orig = cam and cam.CFrame.Position or Vector3.new(0, 0, 0)
                            local delta = targetPos - orig
                            if delta.Magnitude > 0.001 then
                                local unit = delta.Unit
                                if key == "Hit" then
                                    return CFrame.lookAt(targetPos, targetPos + unit)
                                elseif key == "UnitRay" then
                                    return Ray.new(orig, unit)
                                elseif key == "Origin" then
                                    return CFrame.lookAt(orig, targetPos)
                                end
                            elseif key == "Hit" then
                                return CFrame.new(targetPos)
                            end
                        end
                    end
                end
            end
            return origIndex(self, key)
        end))

        SilentState.OrigIndex = origIndex
        SilentState.HooksInstalled = true
        SilentState.HooksActive = true
    end)

    if ok then
        installWorkspaceDotHooks()
        local mf = getSilentModeFlags()
        if mf.fastcast then
            scanFastCastCasters()
        end
        bindFastCastToolWatcher()
    else
        warn("[@m6rko1] Silent Aim hook error: " .. tostring(err))
    end
end

local function uninstallSilentHooks()
    SilentState.HooksActive = false
    SilentState.Target = nil
    SilentState.TargetPart = nil
    SilentState.TargetPos = nil
    SilentState.RawTargetPos = nil
    SilentState.HasVel = false
    if SilentState.ToolConn then
        safeDisconnect(SilentState.ToolConn)
        SilentState.ToolConn = nil
    end
    if SilentState.CharConn then
        safeDisconnect(SilentState.CharConn)
        SilentState.CharConn = nil
    end
    for fn, orig in pairs(SilentState.HookedFuncs) do
        pcall(function()
            if typeof(restorefunction) == "function" then
                restorefunction(fn)
            elseif typeof(hookfunction) == "function" then
                hookfunction(fn, orig)
            end
        end)
        SilentState.HookedFuncs[fn] = nil
    end
    if typeof(hookmetamethod) == "function" then
        pcall(function()
            if SilentState.OrigNamecall then
                hookmetamethod(game, "__namecall", SilentState.OrigNamecall)
            end
            if SilentState.OrigIndex then
                hookmetamethod(game, "__index", SilentState.OrigIndex)
            end
        end)
        SilentState.OrigNamecall = nil
        SilentState.OrigIndex = nil
        SilentState.HooksInstalled = false
    end
end

SilentState.EnsureGui = function()
    ensureFovGui()
    local gui = FOVState.Gui
    if not SilentState.GuiCircle or SilentState.GuiCircle.Parent ~= gui then
        if SilentState.GuiCircle then pcall(function() SilentState.GuiCircle:Destroy() end) end
        if SilentState.GuiSnapOutline then pcall(function() SilentState.GuiSnapOutline:Destroy() end) end
        if SilentState.GuiSnapLine then pcall(function() SilentState.GuiSnapLine:Destroy() end) end

        local circle = Instance.new("Frame")
        circle.Name = "\0"
        circle.AnchorPoint = Vector2.new(0.5, 0.5)
        circle.BackgroundColor3 = Color3.new(1, 1, 1)
        circle.BackgroundTransparency = 1
        circle.BorderSizePixel = 0
        circle.ZIndex = 2
        circle.Visible = false
        circle.Parent = gui

        local outCorner = Instance.new("UICorner")
        outCorner.CornerRadius = UDim.new(1, 0)
        outCorner.Parent = circle

        local fillGrad = Instance.new("UIGradient")
        fillGrad.Enabled = false
        fillGrad.Parent = circle

        local outStroke = Instance.new("UIStroke")
        outStroke.Color = Color3.new(0, 0, 0)
        outStroke.Thickness = 3
        outStroke.Transparency = 0.55
        outStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        outStroke.Parent = circle

        local inner = Instance.new("Frame")
        inner.Name = "\0"
        inner.Size = UDim2.fromScale(1, 1)
        inner.BackgroundTransparency = 1
        inner.BorderSizePixel = 0
        inner.ZIndex = 3
        inner.Parent = circle

        local inCorner = Instance.new("UICorner")
        inCorner.CornerRadius = UDim.new(1, 0)
        inCorner.Parent = inner

        local inStroke = Instance.new("UIStroke")
        inStroke.Color = Color3.fromRGB(220, 220, 220)
        inStroke.Thickness = 1
        inStroke.Transparency = 0.25
        inStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        inStroke.Parent = inner

        local strokeGrad = Instance.new("UIGradient")
        strokeGrad.Enabled = false
        strokeGrad.Parent = inStroke

        local snapOut = Instance.new("Frame")
        snapOut.Name = "\0"
        snapOut.AnchorPoint = Vector2.new(0.5, 0.5)
        snapOut.BorderSizePixel = 0
        snapOut.BackgroundColor3 = Color3.new(0, 0, 0)
        snapOut.BackgroundTransparency = 0.4
        snapOut.ZIndex = 1
        snapOut.Visible = false
        snapOut.Parent = gui

        local snapLine = Instance.new("Frame")
        snapLine.Name = "\0"
        snapLine.AnchorPoint = Vector2.new(0.5, 0.5)
        snapLine.BorderSizePixel = 0
        snapLine.BackgroundTransparency = 0.15
        snapLine.ZIndex = 2
        snapLine.Visible = false
        snapLine.Parent = gui

        SilentState.GuiCircle = circle
        SilentState.GuiOutStroke = outStroke
        SilentState.GuiStroke = inStroke
        SilentState.GuiFillGrad = fillGrad
        SilentState.GuiStrokeGrad = strokeGrad
        SilentState.GuiSnapOutline = snapOut
        SilentState.GuiSnapLine = snapLine
        SilentState.LastFovStyle = nil
        SilentState.LastFovCol = nil
        SilentState.LastFovCol2 = nil
        SilentState.LastFovThick = nil
        SilentState.LastFovOutT = nil
        SilentState.LastFovFillT = nil
        SilentState.FovSeq = nil
        SilentState.LastFovRot = nil
        SilentState.LastGuiFovX = nil
        SilentState.LastGuiFovY = nil
        SilentState.LastGuiFovR = nil
        SilentState.LastGuiFovCol = nil
    end
end

SilentState.HideGui = function()
    if SilentState.GuiCircle and SilentState.GuiCircle.Visible then
        SilentState.GuiCircle.Visible = false
    end
    if SilentState.GuiSnapLine and SilentState.GuiSnapLine.Visible then
        SilentState.GuiSnapLine.Visible = false
    end
    if SilentState.GuiSnapOutline and SilentState.GuiSnapOutline.Visible then
        SilentState.GuiSnapOutline.Visible = false
    end
    SilentState.LastFovStyle = nil
    FOVState.SilentVis = false
    FOVState.SyncGuiEnabled()
end

SilentState.DestroyGui = function()
    if SilentState.GuiCircle then pcall(function() SilentState.GuiCircle:Destroy() end) end
    if SilentState.GuiSnapOutline then pcall(function() SilentState.GuiSnapOutline:Destroy() end) end
    if SilentState.GuiSnapLine then pcall(function() SilentState.GuiSnapLine:Destroy() end) end
    SilentState.GuiCircle = nil
    SilentState.GuiStroke = nil
    SilentState.GuiOutStroke = nil
    SilentState.GuiFillGrad = nil
    SilentState.GuiStrokeGrad = nil
    SilentState.GuiSnapOutline = nil
    SilentState.GuiSnapLine = nil
    SilentState.LastFovStyle = nil
    SilentState.LastFovCol = nil
    SilentState.LastFovCol2 = nil
    SilentState.LastFovThick = nil
    SilentState.LastFovOutT = nil
    SilentState.LastFovFillT = nil
    SilentState.FovSeq = nil
    SilentState.LastFovRot = nil
    SilentState.LastGuiFovX = nil
    SilentState.LastGuiFovY = nil
    SilentState.LastGuiFovR = nil
    SilentState.LastGuiFovCol = nil
    FOVState.SilentVis = false
    FOVState.SyncGuiEnabled()
end

local function getEffectiveSilentFovPx(camera)
    local raw = tonumber(getFlag("SilentFOV", 150)) or 150
    if raw ~= raw then raw = 150 end
    local fm = getFlag("SilentFOVMode", "Pixels")
    if fm == "Degrees" or fm == "Angular (Deg)" then
        local vp = camera.ViewportSize
        local maxPx = math.max(vp.X, vp.Y) * 2
        return math.clamp(fovToPixels(camera, math.clamp(raw, 1, 179)), 4, math.max(4, maxPx))
    end
    return math.max(4, raw)
end

local function updateSilentAim(dt)
    local dtSafe = math.min(math.max(dt or 0, 0.0001), 0.1)
    SilentState.FrameId = SilentState.FrameId + 1
    local camera = Workspace.CurrentCamera
    if not EspState.Active or not camera then
        SilentState.Target = nil
        SilentState.TargetPart = nil
        SilentState.TargetPos = nil
        SilentState.RawTargetPos = nil
        SilentState.SmoothedVel = Vector3.new(0, 0, 0)
        SilentState.HasVel = false
        SilentState.HooksActive = false
        if SilentState.LastFovVis then
            if SilentState.FOVCircle then SilentState.FOVCircle.Visible = false end
            if SilentState.FOVOutline then SilentState.FOVOutline.Visible = false end
            SilentState.LastFovVis = false
        end
        if SilentState.LastSnapVis then
            if SilentState.SnapLine then SilentState.SnapLine.Visible = false end
            if SilentState.SnapOutline then SilentState.SnapOutline.Visible = false end
            SilentState.LastSnapVis = false
        end
        SilentState.HideGui()
        return
    end

    local enabled = getFlag("SilentEnabled", false)
    local aimOrigin = getAimOrigin(camera, false)
    local ox, oy = math.floor(aimOrigin.X + 0.5), math.floor(aimOrigin.Y + 0.5)
    local snappedOrigin = Vector2.new(ox, oy)
    local fov = getEffectiveSilentFovPx(camera)
    local fovR = math.max(4, math.floor(fov + 0.5))
    local menuVisible = Library.IsMenuGuiVisible()
    local useGui = menuVisible or not hasDrawing
    local silentGuiVis = false

    local showFov = getFlag("SilentShowFOV", false)
    if showFov then
        local fovStyle = getFlag("SilentFOVStyle", "Solid")
        local col1 = getColorFlag("SilentFOVColor", Color3.fromRGB(220, 220, 220))
        local col2 = getColorFlag("SilentFOVColor2", Color3.fromRGB(130, 160, 225))
        local fillTrans = math.clamp(tonumber(getFlag("SilentFOVFillTrans", 1)) or 1, 0, 1)
        local outTrans = math.clamp(tonumber(getFlag("SilentFOVOutlineTrans", 0.25)) or 0.25, 0, 1)
        local fovThick = math.max(1, math.floor(math.clamp(tonumber(getFlag("SilentFOVThickness", 1)) or 1, 1, 5) + 0.5))
        local spinSpeed = tonumber(getFlag("SilentFOVSpin", 0)) or 0
        local isGrad = (fovStyle == "Gradient" or fovStyle == "Gradient Ring")
        local useGuiFov = isGrad or fillTrans < 0.999 or useGui or not (SilentState.FOVCircle and SilentState.FOVOutline)

        if useGuiFov then
            if SilentState.LastFovVis then
                if SilentState.FOVCircle then SilentState.FOVCircle.Visible = false end
                if SilentState.FOVOutline then SilentState.FOVOutline.Visible = false end
                SilentState.LastFovVis = false
            end
            SilentState.EnsureGui()
            local targetStyle = isGrad and "Gradient" or "GuiSolid"
            local styleChanged = (SilentState.LastFovStyle ~= targetStyle)
            SilentState.LastFovStyle = targetStyle

            if isGrad then
                if styleChanged then
                    SilentState.GuiFillGrad.Enabled = true
                    SilentState.GuiStrokeGrad.Enabled = true
                    SilentState.GuiOutStroke.Enabled = false
                    SilentState.GuiCircle.BackgroundColor3 = Color3.new(1, 1, 1)
                    SilentState.GuiStroke.Color = Color3.new(1, 1, 1)
                    SilentState.LastFovFillT = nil
                    SilentState.LastFovOutT = nil
                    SilentState.LastFovThick = nil
                    SilentState.LastFovCol = nil
                    SilentState.LastFovCol2 = nil
                end
                if spinSpeed ~= 0 then
                    SilentState.FovRot = (SilentState.FovRot + spinSpeed * dtSafe) % 360
                end
                if not SilentState.FovSeq or SilentState.LastFovCol ~= col1 or SilentState.LastFovCol2 ~= col2 then
                    SilentState.LastFovCol = col1
                    SilentState.LastFovCol2 = col2
                    SilentState.FovSeq = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, col1),
                        ColorSequenceKeypoint.new(1, col2),
                    })
                    SilentState.GuiFillGrad.Color = SilentState.FovSeq
                    SilentState.GuiStrokeGrad.Color = SilentState.FovSeq
                end
                if SilentState.LastFovRot ~= SilentState.FovRot then
                    SilentState.LastFovRot = SilentState.FovRot
                    SilentState.GuiFillGrad.Rotation = SilentState.FovRot
                    SilentState.GuiStrokeGrad.Rotation = SilentState.FovRot
                end
            else
                if styleChanged then
                    SilentState.GuiFillGrad.Enabled = false
                    SilentState.GuiStrokeGrad.Enabled = false
                    SilentState.GuiOutStroke.Enabled = true
                    SilentState.LastGuiFovCol = nil
                    SilentState.LastFovFillT = nil
                    SilentState.LastFovOutT = nil
                    SilentState.LastFovThick = nil
                end
                if SilentState.LastGuiFovCol ~= col1 then
                    SilentState.LastGuiFovCol = col1
                    SilentState.GuiStroke.Color = col1
                    SilentState.GuiCircle.BackgroundColor3 = col1
                end
            end

            if styleChanged or SilentState.LastFovFillT ~= fillTrans then
                SilentState.LastFovFillT = fillTrans
                SilentState.GuiCircle.BackgroundTransparency = fillTrans
            end
            if styleChanged or SilentState.LastGuiFovX ~= ox or SilentState.LastGuiFovY ~= oy then
                SilentState.LastGuiFovX = ox
                SilentState.LastGuiFovY = oy
                SilentState.GuiCircle.Position = UDim2.fromOffset(ox, oy)
            end
            if styleChanged or SilentState.LastGuiFovR ~= fovR then
                SilentState.LastGuiFovR = fovR
                SilentState.GuiCircle.Size = UDim2.fromOffset(fovR * 2, fovR * 2)
            end
            if styleChanged or SilentState.LastFovThick ~= fovThick then
                SilentState.LastFovThick = fovThick
                SilentState.GuiStroke.Thickness = fovThick
                SilentState.GuiOutStroke.Thickness = fovThick + 2
            end
            if styleChanged or SilentState.LastFovOutT ~= outTrans then
                SilentState.LastFovOutT = outTrans
                SilentState.GuiStroke.Transparency = outTrans
                SilentState.GuiOutStroke.Transparency = math.clamp(1 - (1 - outTrans) * 0.55, 0, 1)
            end
            if not SilentState.GuiCircle.Visible then
                SilentState.GuiCircle.Visible = true
            end
            silentGuiVis = true
        else
            if SilentState.GuiCircle and SilentState.GuiCircle.Visible then
                SilentState.GuiCircle.Visible = false
            end
            local styleChanged = (SilentState.LastFovStyle ~= "Drawing")
            SilentState.LastFovStyle = "Drawing"
            if styleChanged or not SilentState.LastFovVis or SilentState.LastFovX ~= ox or SilentState.LastFovY ~= oy then
                SilentState.LastFovX = ox
                SilentState.LastFovY = oy
                SilentState.FOVCircle.Position = snappedOrigin
                SilentState.FOVOutline.Position = snappedOrigin
            end
            if styleChanged or not SilentState.LastFovVis or SilentState.LastFovR ~= fovR then
                SilentState.LastFovR = fovR
                SilentState.FOVCircle.Radius = fovR
                SilentState.FOVOutline.Radius = fovR
            end
            if styleChanged or not SilentState.LastFovVis or SilentState.LastFovCol ~= col1 then
                SilentState.LastFovCol = col1
                SilentState.FOVCircle.Color = col1
            end
            if styleChanged or not SilentState.LastFovVis or SilentState.LastFovThick ~= fovThick then
                SilentState.LastFovThick = fovThick
                SilentState.FOVCircle.Thickness = fovThick
                SilentState.FOVOutline.Thickness = fovThick + 2
            end
            if styleChanged or not SilentState.LastFovVis or SilentState.LastFovOutT ~= outTrans then
                SilentState.LastFovOutT = outTrans
                local drawAlpha = 1 - outTrans
                SilentState.FOVCircle.Transparency = drawAlpha
                SilentState.FOVOutline.Transparency = drawAlpha * 0.55
            end
            if not SilentState.LastFovVis then
                SilentState.FOVCircle.Visible = true
                SilentState.FOVOutline.Visible = true
                SilentState.LastFovVis = true
            end
        end
    else
        if SilentState.LastFovVis then
            if SilentState.FOVCircle then SilentState.FOVCircle.Visible = false end
            if SilentState.FOVOutline then SilentState.FOVOutline.Visible = false end
            SilentState.LastFovVis = false
        end
        if SilentState.GuiCircle and SilentState.GuiCircle.Visible then
            SilentState.GuiCircle.Visible = false
        end
        SilentState.LastFovStyle = nil
    end

    if not enabled then
        SilentState.Target = nil
        SilentState.TargetPart = nil
        SilentState.TargetPos = nil
        SilentState.RawTargetPos = nil
        SilentState.SmoothedVel = Vector3.new(0, 0, 0)
        SilentState.HasVel = false
        SilentState.HooksActive = false
        if SilentState.LastSnapVis then
            if SilentState.SnapLine then SilentState.SnapLine.Visible = false end
            if SilentState.SnapOutline then SilentState.SnapOutline.Visible = false end
            SilentState.LastSnapVis = false
        end
        if SilentState.GuiSnapLine and SilentState.GuiSnapLine.Visible then SilentState.GuiSnapLine.Visible = false end
        if SilentState.GuiSnapOutline and SilentState.GuiSnapOutline.Visible then SilentState.GuiSnapOutline.Visible = false end
        FOVState.SilentVis = silentGuiVis
        FOVState.SyncGuiEnabled()
        return
    end

    if not SilentState.HooksInstalled then
        installSilentHooks()
    else
        SilentState.HooksActive = true
        local mf = getSilentModeFlags()
        if mf.fastcast and not SilentState.FastCastScanned then
            scanFastCastCasters()
        end
    end

    if Library.WindowOpenState then
        SilentState.Target = nil
        SilentState.TargetPart = nil
        SilentState.TargetPos = nil
        SilentState.RawTargetPos = nil
        SilentState.SmoothedVel = Vector3.new(0, 0, 0)
        SilentState.HasVel = false
        if SilentState.LastSnapVis then
            if SilentState.SnapLine then SilentState.SnapLine.Visible = false end
            if SilentState.SnapOutline then SilentState.SnapOutline.Visible = false end
            SilentState.LastSnapVis = false
        end
        if SilentState.GuiSnapLine and SilentState.GuiSnapLine.Visible then SilentState.GuiSnapLine.Visible = false end
        if SilentState.GuiSnapOutline and SilentState.GuiSnapOutline.Visible then SilentState.GuiSnapOutline.Visible = false end
        FOVState.SilentVis = silentGuiVis
        FOVState.SyncGuiEnabled()
        return
    end

    local target, part = pickSilentTarget(camera, aimOrigin, fov)
    if not target or not part then
        SilentState.Target = nil
        SilentState.TargetPart = nil
        SilentState.TargetPos = nil
        SilentState.RawTargetPos = nil
        SilentState.SmoothedVel = Vector3.new(0, 0, 0)
        SilentState.HasVel = false
        if SilentState.LastSnapVis then
            if SilentState.SnapLine then SilentState.SnapLine.Visible = false end
            if SilentState.SnapOutline then SilentState.SnapOutline.Visible = false end
            SilentState.LastSnapVis = false
        end
        if SilentState.GuiSnapLine and SilentState.GuiSnapLine.Visible then SilentState.GuiSnapLine.Visible = false end
        if SilentState.GuiSnapOutline and SilentState.GuiSnapOutline.Visible then SilentState.GuiSnapOutline.Visible = false end
        FOVState.SilentVis = silentGuiVis
        FOVState.SyncGuiEnabled()
        return
    end

    if target ~= SilentState.Target then
        SilentState.SmoothedVel = Vector3.new(0, 0, 0)
        SilentState.HasVel = false
    end
    SilentState.Target = target
    SilentState.TargetPart = part
    SilentState.RawTargetPos = part.Position

    local pos = getPredictedPosition(target, part, dtSafe, SilentState, "SilentPrediction", "SilentPredictionScale")
    SilentState.TargetPos = pos

    if getFlag("SilentSnapline", false) then
        local sp = camera:WorldToViewportPoint(pos)
        if sp.Z > 0 then
            local col = getColorFlag("SilentSnaplineColor", Color3.fromRGB(255, 255, 255))
            local dx, dy = math.floor(sp.X + 0.5), math.floor(sp.Y + 0.5)
            if useGui or not (SilentState.SnapLine and SilentState.SnapOutline) then
                if SilentState.LastSnapVis then
                    if SilentState.SnapLine then SilentState.SnapLine.Visible = false end
                    if SilentState.SnapOutline then SilentState.SnapOutline.Visible = false end
                    SilentState.LastSnapVis = false
                end
                SilentState.EnsureGui()
                local vp = camera.ViewportSize
                local okSnap, sx0, sy0, sx1, sy1 = EspState.ClipScreenSegment(ox, oy, dx, dy, 0, 0, vp.X, vp.Y)
                if okSnap then
                    EspState.SetLine(SilentState.GuiSnapLine, true, sx0, sy0, sx1, sy1, col, 1, 0.85)
                    EspState.SetLine(SilentState.GuiSnapOutline, true, sx0, sy0, sx1, sy1, Color3.new(0, 0, 0), 3, 0.6)
                    silentGuiVis = true
                else
                    SilentState.GuiSnapLine.Visible = false
                    SilentState.GuiSnapOutline.Visible = false
                end
            else
                if SilentState.GuiSnapLine and SilentState.GuiSnapLine.Visible then SilentState.GuiSnapLine.Visible = false end
                if SilentState.GuiSnapOutline and SilentState.GuiSnapOutline.Visible then SilentState.GuiSnapOutline.Visible = false end
                local dest = Vector2.new(dx, dy)
                SilentState.SnapLine.From = snappedOrigin
                SilentState.SnapLine.To = dest
                SilentState.SnapLine.Color = col
                SilentState.SnapLine.Visible = true
                SilentState.SnapOutline.From = snappedOrigin
                SilentState.SnapOutline.To = dest
                SilentState.SnapOutline.Visible = true
                SilentState.LastSnapVis = true
            end
        else
            if SilentState.LastSnapVis then
                if SilentState.SnapLine then SilentState.SnapLine.Visible = false end
                if SilentState.SnapOutline then SilentState.SnapOutline.Visible = false end
                SilentState.LastSnapVis = false
            end
            if SilentState.GuiSnapLine and SilentState.GuiSnapLine.Visible then SilentState.GuiSnapLine.Visible = false end
            if SilentState.GuiSnapOutline and SilentState.GuiSnapOutline.Visible then SilentState.GuiSnapOutline.Visible = false end
        end
    else
        if SilentState.LastSnapVis then
            if SilentState.SnapLine then SilentState.SnapLine.Visible = false end
            if SilentState.SnapOutline then SilentState.SnapOutline.Visible = false end
            SilentState.LastSnapVis = false
        end
        if SilentState.GuiSnapLine and SilentState.GuiSnapLine.Visible then SilentState.GuiSnapLine.Visible = false end
        if SilentState.GuiSnapOutline and SilentState.GuiSnapOutline.Visible then SilentState.GuiSnapOutline.Visible = false end
    end

    FOVState.SilentVis = silentGuiVis
    FOVState.SyncGuiEnabled()
end
--#endregion

local function destroyEsp()
    if not EspState.Active then
        return
    end
    EspState.Active = false

    for i = #EspState.Connections, 1, -1 do
        safeDisconnect(EspState.Connections[i])
        EspState.Connections[i] = nil
    end

    uninstallSilentHooks()
    SilentState.DestroyGui()
    safeRemoveDrawing(SilentState.FOVCircle)
    safeRemoveDrawing(SilentState.FOVOutline)
    safeRemoveDrawing(SilentState.SnapLine)
    safeRemoveDrawing(SilentState.SnapOutline)
    SilentState.FOVCircle = nil
    SilentState.FOVOutline = nil
    SilentState.SnapLine = nil
    SilentState.SnapOutline = nil
    SilentState.RawMouse = nil
    destroyPreviewEditor()
    restoreNoclip()
    destroyFlyConstraints(true)
    restoreSpeed()
    safeRemoveDrawing(FOVCircle)
    safeRemoveDrawing(FOVOutline)
    FOVCircle = nil
    FOVOutline = nil
    destroyFovGui()
    destroyCameraAndAspect()
    destroyCrosshair()
    safeRemoveDrawing(ShaderState.Scene)
    safeRemoveDrawing(ShaderState.Reticle)
    ShaderState.DestroyFallback()
    restoreWorldDefaults()

    for player in pairs(EspState.Entries) do
        releasePlayer(player)
    end
    table.clear(EspState.ChamCandidates)
    table.clear(EspState.HudRects)
    EspState.HudRectCount = 0
    EspState.ExcludeList[1] = nil
    EspState.ExcludeList[2] = nil
    EspState.ExcludeList[3] = nil
    if EspState.TextGui then
        pcall(function() EspState.TextGui:Destroy() end)
        EspState.TextGui = nil
    end
    if EspState.AdornFolder then
        pcall(function() EspState.AdornFolder:Destroy() end)
        EspState.AdornFolder = nil
    end
end

Library:OnExit(destroyEsp)

for _, player in ipairs(Players:GetPlayers()) do
    registerPlayer(player)
end

table.insert(EspState.Connections, Players.PlayerAdded:Connect(registerPlayer))
table.insert(EspState.Connections, Players.PlayerRemoving:Connect(releasePlayer))
table.insert(EspState.Connections, RunService.RenderStepped:Connect(updateFrame))
table.insert(EspState.Connections, RunService.RenderStepped:Connect(updateAimbot))
table.insert(EspState.Connections, RunService.RenderStepped:Connect(updateSilentAim))
table.insert(EspState.Connections, RunService.RenderStepped:Connect(updatePreviewOverlay))
table.insert(EspState.Connections, RunService.RenderStepped:Connect(updateShadersAndWorld))
table.insert(EspState.Connections, RunService.RenderStepped:Connect(updateCrosshair))
table.insert(EspState.Connections, RunService.RenderStepped:Connect(updateCameraAndAspect))
table.insert(EspState.Connections, RunService.Stepped:Connect(updateNoclip))
table.insert(EspState.Connections, RunService.Heartbeat:Connect(updateFly))
table.insert(EspState.Connections, RunService.Heartbeat:Connect(updateSpeed))

local OriginalExit = Library.Exit
Library.Exit = function(Self)
    destroyEsp()
    return OriginalExit(Self)
end

Library:Notification("@m6rko1 loaded", 3, Library.Theme["Accent"])

return {
    Library = Library,
    Destroy = function()
        if getgenv().Library and getgenv().Library.Exit then
            getgenv().Library:Exit()
        else
            destroyEsp()
        end
    end,
}
--#STANDM6RKOFORVEA

