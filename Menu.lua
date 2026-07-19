local Library = {}

-- TODO:
-- Maybe re-do section resizing/repositioning, to match skeet?
-- Tooltips (?)

function Library:Load(Parameters)
    -- Variables 1
    local Game = game
    local Enum = Enum


    -- Functions 1
    local Base64Decode = crypt and crypt.base64 and crypt.base64.decode
    local Tick = tick


    -- Functions 2
    local GetPropertyChangedSignal = Game.GetPropertyChangedSignal
    local GetDescendants = Game.GetDescendants
    local GetService = Game.GetService
    local Destroy = Game.Destroy
    local HttpGet = Game.HttpGet


    -- Functions 3
    local NewNumberSequenceKeypoint = NumberSequenceKeypoint.new
    local NewColorSequenceKeypoint = ColorSequenceKeypoint.new
    local NewNumberSequence = NumberSequence.new
    local NewColorSequence = ColorSequence.new
    local NewInstance = Instance.new
    local NewVector2 = Vector2.new
    local NewRGB = Color3.fromRGB
    local NewUDim2 = UDim2.new
    local NewFont = Font.new
    local NewHSV = Color3.fromHSV
    local ToHSV = Color3.toHSV


    -- Functions 4
    local Traceback = debug.traceback
    local Remove = table.remove
    local Concat = table.concat
    local Unpack = table.unpack
    local Find = table.find
    local Sort = table.sort

    local Cancel = task.cancel
    local Spawn = task.spawn
    local Wait = task.wait

    local Clamp = math.clamp
    local Floor = math.floor

    local Gmatch = string.gmatch
    local Match = string.match
    local Lower = string.lower
    local StringFind = string.find
    local Gsub = string.gsub
    local Sub = string.sub


    -- Misc
    local White = NewRGB(255, 255, 255)
    local Black = NewRGB(0, 0, 0)


    -- Services
    local UserInputService = GetService(Game, "UserInputService")
    local HttpService = GetService(Game, "HttpService")
    local TextService = GetService(Game, "TextService")
    local RunService = GetService(Game, "RunService")
    local GuiService = GetService(Game, "GuiService")
    local Workspace = GetService(Game, "Workspace")
    local Players = GetService(Game, "Players")

    local IsMouseButtonPressed = UserInputService.IsMouseButtonPressed

    local JSONEncode = HttpService.JSONEncode
    local JSONDecode = HttpService.JSONDecode

    local GetTextBoundsAsync = TextService.GetTextBoundsAsync

    local RenderStepped = RunService.RenderStepped

    local GetGuiInset = GuiService.GetGuiInset

    local CurrentCamera = Workspace.CurrentCamera
    local ScreenSize = CurrentCamera.ViewportSize

    local LocalPlayer = Players.LocalPlayer
    local PlayerAdded = Players.PlayerAdded
    local PlayerRemoved = Players.PlayerRemoving
    local Mouse = LocalPlayer:GetMouse()


    -- Parameters
    local DefaultParameters = {
        CheatName  = "Skeet",
        CheatGame  = "Debug",
        CheatUser  = "???",
        Parent     = gethui(),
        ZIndex     = 1000,

        Window = {
            Position    = NewUDim2(0.5, 0, 0.5, 0),
            Size        = NewUDim2(0, 660, 0, 560),

            Tabs = {
                {"Rage"},
                {"AA"},
                {"Legit"},
                {"Visuals"},
                {"Misc"},
                {"Skins"},
                {"Players"},
                {"Config", Open = true}
            }
        },

        Theme = {
            ["Accent"] = NewRGB(150, 200, 60),
            ["Risky"] = NewRGB(182, 182, 101)
        }
    }

    local function MergeParameters(Default, Parameters)
        local Merged = {}

        for Index, Value in next, Default do
            if typeof(Value) == "table" then
                Merged[Index] = MergeParameters(Value, (Parameters and Parameters[Index]) or {})
            else
                Merged[Index] = (Parameters and Parameters[Index]) or Value
            end
        end

        return Merged
    end

    local Parameters = MergeParameters(DefaultParameters, Parameters)
    local CheatName = Parameters.CheatName
    local CheatGame = Parameters.CheatGame
    local CheatUser = Parameters.CheatUser
    local ZIndex = Parameters.ZIndex


    local Menu = {
        Theme = Parameters.Theme,

        Shared = {
            Name = CheatName,
            Game = CheatGame,
            User = CheatUser
        },

        InputBegan = {},
        InputEnded = {},
        InputChanged = {},

        CurrentNotifications = {},
        CurrentContent = nil,

        Colors = {},
        Flags = {},

        Assets = {},
        Fonts = {},
        Draw = {}
    }
    Menu.__index = Menu


    -- Shortcuts
    local Theme = Menu.Theme
    local Colors = Menu.Colors
    local Flags = Menu.Flags

    local Assets = Menu.Assets
    local Fonts = Menu.Fonts
    local Draw = Menu.Draw


    -- Classes
    local Window      = {} Window.__index      = Window
    local Toggle      = {} Toggle.__index      = Toggle
    local Slider      = {} Slider.__index      = Slider
    local Dropdown    = {} Dropdown.__index    = Dropdown
    local Combobox    = {} Combobox.__index    = Combobox
    local Button      = {} Button.__index      = Button
    local Label       = {} Label.__index       = Label
    local Colorpicker = {} Colorpicker.__index = Colorpicker
    local Hotkey      = {} Hotkey.__index      = Hotkey
    local Textbox     = {} Textbox.__index     = Textbox
    local List        = {} List.__index        = List



    local InputTypes, InputShorts, KeyCodes = 
    { "MouseButton1", "MouseButton2", "MouseButton3" },
    {
        MouseButton1 = "M1", MouseButton2 = "M2", MouseButton3 = "M3",
        LeftAlt = "ALT", LeftControl = "CONTROL", LeftShift = "SHIFT",
        RightAlt = "ALT", RightControl = "CONTROL", RightShift = "SHIFT",
        Insert = "INSERT", CapsLock = "CAPSLOCK", Delete = "DELETE", Backspace = "BACKSPACE",
        Space = "SPACE", Plus = "+", Minus = "-"
    },
    {
        "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L",
        "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z",

        "Zero", "One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Plus", "Minus",

        "F1", "F2", "F3", "F4", "F5", "F6", "F7", "F8", "F9", "F10", "F11", "F12",

        "Delete", "End", "Home", "Insert", "Tab",

        "CapsLock", "LeftAlt", "LeftControl", "LeftShift",
        "RightAlt", "RightControl", "RightShift", "Space"
    }


    -- File Setup
    do
		if not isfolder(CheatName) then
			makefolder(CheatName)
		end

		if not isfolder(CheatName .. "/" .. CheatGame) then
			makefolder(CheatName .. "/" .. CheatGame)
		end

        if not isfolder(CheatName .. "/" .. CheatGame .. "/Assets") then
			makefolder(CheatName .. "/" .. CheatGame .. "/Assets")
		end

		if not isfolder(CheatName .. "/" .. CheatGame .. "/Scripts") then
			makefolder(CheatName .. "/" .. CheatGame .. "/Scripts")
		end

        if not isfolder(CheatName .. "/" .. CheatGame .. "/Configurations") then
			makefolder(CheatName .. "/" .. CheatGame .. "/Configurations")
		end
	end


    -- Assets
    do
        local EncodedAssets = {
            [1] = "iVBORw0KGgoAAAANSUhEUgAAAMgAAADICAYAAACtWK6eAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAAYdEVYdFNvZnR3YXJlAFBhaW50Lk5FVCA1LjEuOWxu2j4AAAC2ZVhJ",
        }

        for Name, Encoded in next, EncodedAssets do
            local ImagePath = CheatName .. "/" .. CheatGame .. "/Assets/" .. Name

            if isfile(ImagePath) then
                delfile(ImagePath)
                writefile(ImagePath, Base64Decode(Encoded))
            else
                writefile(ImagePath, Base64Decode(Encoded))
            end

            Assets[Name] = getcustomasset(ImagePath)
        end
    end


    -- Fonts
    do
        function Menu:ImportFont(Name, Link, Weight, FontWeight, FontStyle)
            local DotTTF  = Name .. ".ttf"
            local DotFONT = Name .. ".font"

            writefile(DotTTF, HttpGet(Game, Link))

            writefile(DotFONT, JSONEncode(HttpService, {
                name = Name,
                faces = {{
                    name = "Regular",
                    weight = Weight,
                    style = "normal",
                    assetId = getcustomasset(DotTTF)
                }}
            }))

            return NewFont(getcustomasset(DotFONT), FontWeight, FontStyle)
        end

        Fonts[1] = {
            [1] = NewFont("rbxasset://fonts/families/Ubuntu.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            [2] = 10,
            [3] = NewRGB(205, 205, 205)
        }

        Fonts[2] = {
            [1] = Menu:ImportFont("Verdana Bold", "https://github.com/Vendolius/Fonts/raw/refs/heads/main/Verdana%20Bold.ttf", 700, Enum.FontWeight.Bold, Enum.FontStyle.Normal),
            [2] = 10,
            [3] = NewRGB(204, 204, 204)
        }

        Fonts[3] = {
            [1] = Menu:ImportFont("Smallest Pixel 7", "https://github.com/Vendolius/Fonts/raw/refs/heads/main/Smallest%20Pixel%207.ttf", 400, Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            [2] = 9,
            [3] = NewRGB(114, 114, 114)
        }

        Fonts[4] = {
            [1] = Menu:ImportFont("Proggy Clean", "https://github.com/Vendolius/Fonts/raw/refs/heads/main/Proggy%20Clean.ttf", 400, Enum.FontWeight.Regular, Enum.FontStyle.Normal),
            [2] = 12,
            [3] = White
        }
    end


    -- Draw
	do
		function Draw:ScreenGui(Properties)
			assert(Properties, "No properties for [ScreenGui] - " .. Traceback())

			local Render = NewInstance("ScreenGui")
			Render.ZIndexBehavior = Enum.ZIndexBehavior.Global
			Render.IgnoreGuiInset = true
			Render.DisplayOrder = 10

			for Index, Value in next, Properties do
				Render[Index] = Value
			end

			return Render
		end
		
		function Draw:Frame(Properties)
			assert(Properties, "No properties for [Frame] - " .. Traceback())

			local Render = NewInstance("Frame")
			Render.BorderSizePixel = 1
			Render.BackgroundTransparency = 0
			Render.BackgroundColor3 = Black
			Render.BorderColor3 = Black
			Render.ZIndex = 1
			Render.Visible = true

			for Index, Value in next, Properties do
				Render[Index] = Value
			end

			return Render
		end
		
		function Draw:ScrollingFrame(Properties)
			assert(Properties, "No properties for [ScrollingFrame] - " .. Traceback())

			local Render = NewInstance("ScrollingFrame")
			Render.BorderSizePixel = 1
			Render.BackgroundTransparency = 0
			Render.BorderColor3 = Black
			Render.BackgroundColor3 = Black
			Render.ZIndex = 1
			Render.Visible = true
			
			for Index, Value in next, Properties do
				Render[Index] = Value
			end

			return Render
		end
		
		function Draw:ImageLabel(Properties)
			assert(Properties, "No properties for [ImageLabel] - " .. Traceback())

			local Render = NewInstance("ImageLabel")
			Render.BorderSizePixel = 1
			Render.BackgroundTransparency = 0
			Render.BackgroundColor3 = White
			Render.ImageColor3 = White
			Render.BorderColor3 = Black
			Render.ResampleMode = Enum.ResamplerMode.Default
			Render.ZIndex = 1
			Render.Visible = true
			
			for Index, Value in next, Properties do
				Render[Index] = Value
			end

			return Render
		end
		
		function Draw:ImageButton(Properties)
			assert(Properties, "No properties for [ImageButton] - " .. Traceback())

			local Render = NewInstance("ImageButton")
			Render.BorderSizePixel = 1
			Render.BackgroundTransparency = 0
			Render.BackgroundColor3 = White
			Render.ImageColor3 = White
			Render.BorderColor3 = Black
			Render.ResampleMode = Enum.ResamplerMode.Default
			Render.AutoButtonColor = false
			Render.ZIndex = 1
			Render.Visible = true
			
			for Index, Value in next, Properties do
				Render[Index] = Value
			end

			return Render
		end
		
		function Draw:TextLabel(Properties)
			assert(Properties, "No properties for [TextLabel] - " .. Traceback())

			local Render = NewInstance("TextLabel")
			Render.BackgroundTransparency = 1
			Render.TextStrokeTransparency = 1
			Render.TextTransparency = 0
			Render.BorderSizePixel = 0
			Render.Text = "TextLabel"
			Render.TextStrokeColor3 = Black
			Render.FontFace = Fonts[1][1]
			Render.TextSize = Fonts[1][2]
            Render.TextColor3 = Fonts[1][3]
			Render.ZIndex = 1
			Render.Visible = true
			
			for Index, Value in next, Properties do
				Render[Index] = Value
			end

			return Render
		end

        function Draw:TextButton(Properties)
            assert(Properties, "No properties for [TextButton] - " .. Traceback())

            local Render = NewInstance("TextButton")
            Render.BorderSizePixel = 1
            Render.BackgroundTransparency = 0
            Render.TextStrokeTransparency = 1
            Render.BorderColor3 = Black
            Render.BackgroundColor3 = Black
            Render.TextStrokeColor3 = Black
            Render.FontFace = Fonts[1][1]
            Render.TextSize = Fonts[1][2]
            Render.TextColor3 = Fonts[1][3]
            Render.AutoButtonColor = false
            Render.RichText = true
            Render.ZIndex = 1
            Render.Visible = true

			for Index, Value in next, Properties do
				Render[Index] = Value
			end

			return Render
        end

        function Draw:Textbox(Properties)
            assert(Properties, "No properties for [Textbox] - " .. Traceback())

            local Render = NewInstance("TextBox")
            Render.BorderSizePixel = 1
            Render.BackgroundTransparency = 0
            Render.TextStrokeTransparency = 1
            Render.PlaceholderText = ""
            Render.BorderColor3 = Black
            Render.BackgroundColor3 = Black
            Render.TextStrokeColor3 = Black
            Render.FontFace = Fonts[1][1]
            Render.TextSize = Fonts[1][2]
            Render.TextColor3 = Fonts[1][3]
            Render.ClearTextOnFocus = false
            Render.ZIndex = 1
            Render.Visible = true

			for Index, Value in next, Properties do
				Render[Index] = Value
			end

			return Render
        end
		
		function Draw:UIListLayout(Properties)
			assert(Properties, "No properties for [UIListLayout] - " .. Traceback())

			local Render = NewInstance("UIListLayout")
			Render.ItemLineAlignment = "Start"
            Render.FillDirection = "Vertical"
			Render.VerticalFlex = "Fill"
			Render.Padding = NewUDim(0, 0)
			Render.Wraps = false

			for Index, Value in next, Properties do
				Render[Index] = Value
			end

			return Render
		end

        function Draw:UIStroke(Properties)
			assert(Properties, "No properties for [UIStroke] - " .. Traceback())

            local Render = NewInstance("UIStroke")
            Render.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
            Render.LineJoinMode = Enum.LineJoinMode.Miter
            Render.Color = Black
            Render.Transparency = 0
            Render.Thickness = 1
            Render.Enabled = true

			for Index, Value in next, Properties do
				Render[Index] = Value
			end

			return Render
        end

        function Draw:UIGradient(Properties)
            assert(Properties, "No properties for [UIGradient] - " .. Traceback())

            local Render = NewInstance("UIGradient")
            Render.Offset = NewVector2(0, 0)
            Render.Rotation = 90
            Render.Enabled = true

            for Index, Value in next, Properties do
                Render[Index] = Value
            end

            return Render
        end
	end


    -- Menu Functions
    do
        Menu.Overlay = Draw:ScreenGui({
			Parent = Parameters.Parent,
            IgnoreGuiInset = true,
            Enabled = true
		})

        function Menu:GetTextBounds(Text, Font)
            local Params = NewInstance("GetTextBoundsParams")

            Params.Text = Text
            Params.Font = Font[1]
            Params.Size = Font[2]
            Params.Width = ScreenSize.X

            local Bounds = GetTextBoundsAsync(TextService, Params)

            Destroy(Params)

            return Bounds
		end

        function Menu:TruncateText(Text, Font, MaxWidth)
            local FullBounds = Menu:GetTextBounds(Text, Font)
            
            if FullBounds.X <= MaxWidth then
                return Text
            end
            
            local Ellipsis = "..."
            local AvailableWidth = MaxWidth - Menu:GetTextBounds(Ellipsis, Font).X
            
            if AvailableWidth <= 0 then
                return Ellipsis
            end
            
            local Low, High = 1, #Text
            local BestLength = 1
            
            while Low <= High do
                local Mid = Floor((Low + High) / 2 + 0.5)
                local TestText = Sub(Text, 1, Mid)
                local TestBounds = Menu:GetTextBounds(TestText, Font)
                
                if TestBounds.X <= AvailableWidth then
                    BestLength = Mid
                    Low = Mid + 1
                else
                    High = Mid - 1
                end
            end
            
            return Sub(Text, 1, BestLength) .. Ellipsis
        end

        function Menu:ChangeThemeColor(ColorIndex, ColorValue)
            for Index, Value in next, Colors do
                for i = 1, #Value do
                    local ThemeTable = Value[i]

                    if ThemeTable[1] ~= ColorIndex then
                        continue
                    end

                    Index[ThemeTable[2]] = ColorValue
                end

                Theme[ColorIndex] = ColorValue
            end
        end

        function Menu:RegisterFlag(Element, Flag)
            if not Element or not Flag then return end

            if typeof(Flag) == "table" then
                local Current = Flags

                for i = 1, #Flag - 1 do
                    local Key = Flag[i]

                    assert(not StringFind(tostring(Key), "\\."), "RegisterFlag - Nested flag key '" .. tostring(Key) .. "' contains a dot!\n" .. Traceback())

                    Current[Key] = Current[Key] or {}
                    Current = Current[Key]
                end

                local FinalKey = Flag[#Flag]

                assert(not StringFind(tostring(FinalKey), "\\."), "RegisterFlag - Nested flag key '" .. tostring(FinalKey) .. "' contains a dot!\n" .. Traceback())
                assert(Current[FinalKey] == nil, "RegisterFlag - Nested flag path already contains key '" .. tostring(FinalKey) .. "'!\n" .. Traceback())

                Current[FinalKey] = Element
            elseif typeof(Flag) == "string" then

                assert(not StringFind(Flag, "\\."), "RegisterFlag - Flag '" .. Flag .. "' contains a dot!\n" .. Traceback())
                assert(Flags[Flag] == nil, "RegisterFlag - Flag '" .. Flag .. "' already exists!\n" .. Traceback())

                Flags[Flag] = Element
            else
                warn("Invalid flag type!\n" .. Traceback())
            end
        end
    end


    return Menu, Flags
end

return Library
