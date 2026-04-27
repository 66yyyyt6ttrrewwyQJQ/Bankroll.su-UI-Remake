-- BankrollUI Library
-- Recreated from bankroll.su CS2 cheat menu aesthetic
-- Roblox Lua UI Library | Draggable | Mobile Support | No Comments

local BankrollUI = {}
BankrollUI.__index = BankrollUI

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BankrollUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999
ScreenGui.IgnoreGuiInset = true

if syn and syn.protect_gui then
	syn.protect_gui(ScreenGui)
	ScreenGui.Parent = game:GetService("CoreGui")
elseif gethui then
	ScreenGui.Parent = gethui()
else
	ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local COLORS = {
	BG          = Color3.fromRGB(18, 18, 20),
	PANEL       = Color3.fromRGB(24, 24, 27),
	BORDER      = Color3.fromRGB(45, 45, 50),
	TITLEBAR    = Color3.fromRGB(28, 28, 32),
	TEXT        = Color3.fromRGB(220, 220, 225),
	TEXTDIM     = Color3.fromRGB(130, 130, 140),
	ACCENT1     = Color3.fromRGB(220, 80, 100),
	ACCENT2     = Color3.fromRGB(180, 80, 220),
	TOGGLE_ON   = Color3.fromRGB(200, 200, 210),
	TOGGLE_OFF  = Color3.fromRGB(55, 55, 62),
	TAB_ACTIVE  = Color3.fromRGB(200, 200, 210),
	TAB_INACTIVE= Color3.fromRGB(90, 90, 100),
	SLIDER_BG   = Color3.fromRGB(38, 38, 44),
	SLIDER_FILL = Color3.fromRGB(200, 200, 210),
	SWATCH_BG   = Color3.fromRGB(32, 32, 38),
	COLPICK_BG  = Color3.fromRGB(22, 22, 26),
	SEPARATOR   = Color3.fromRGB(40, 40, 46),
	GLOW1       = Color3.fromRGB(220, 60, 90),
	GLOW2       = Color3.fromRGB(80, 60, 220),
}

local FONT = Enum.Font.Code
local FONT_SIZE_TITLE = 13
local FONT_SIZE_TAB   = 11
local FONT_SIZE_ITEM  = 11
local FONT_SIZE_SMALL = 10

local function Create(class, props)
	local obj = Instance.new(class)
	for k, v in pairs(props) do
		if k ~= "Parent" then
			obj[k] = v
		end
	end
	if props.Parent then obj.Parent = props.Parent end
	return obj
end

local function MakeStroke(parent, color, thickness, transparency)
	return Create("UIStroke", {
		Parent = parent,
		Color = color or COLORS.BORDER,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

local function MakeGradient(parent, seq)
	return Create("UIGradient", {
		Parent = parent,
		Color = seq,
	})
end

local function Lerp(a, b, t)
	return a + (b - a) * t
end

local function HSVtoColor3(h, s, v)
	return Color3.fromHSV(h, s, v)
end

local function Color3toHSV(c)
	return Color3.toHSV(c)
end

local function DraggableMake(frame, handle)
	handle = handle or frame
	local dragging, dragStart, startPos = false, nil, nil

	local function onInput(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
		end
	end

	local function onRelease(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end

	local function onMove(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end

	handle.InputBegan:Connect(onInput)
	handle.InputEnded:Connect(onRelease)
	UserInputService.InputChanged:Connect(onMove)
end

local function MakeColorPicker(parent, defaultColor, onChange)
	local pickerOpen = false
	local currentColor = defaultColor or Color3.fromRGB(220, 80, 220)
	local h, s, v = Color3toHSV(currentColor)
	local alpha = 1

	local swatchSize = UDim2.new(0, 22, 0, 12)

	local swatchBtn = Create("TextButton", {
		Parent = parent,
		Size = swatchSize,
		BackgroundColor3 = currentColor,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
	})
	MakeStroke(swatchBtn, COLORS.BORDER, 1)

	local pickerFrame = Create("Frame", {
		Parent = ScreenGui,
		Size = UDim2.new(0, 200, 0, 200),
		BackgroundColor3 = COLORS.COLPICK_BG,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 50,
	})
	MakeStroke(pickerFrame, COLORS.BORDER, 1)

	local svCanvas = Create("ImageLabel", {
		Parent = pickerFrame,
		Size = UDim2.new(1, -22, 1, -30),
		Position = UDim2.new(0, 4, 0, 4),
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		Image = "rbxassetid://6020299385",
		BorderSizePixel = 0,
		ZIndex = 51,
	})

	local svCursor = Create("Frame", {
		Parent = svCanvas,
		Size = UDim2.new(0, 8, 0, 8),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(s, 0, 1 - v, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 53,
	})
	Create("UICorner", {Parent = svCursor, CornerRadius = UDim.new(1, 0)})
	MakeStroke(svCursor, Color3.new(0, 0, 0), 1)

	local hueBar = Create("Frame", {
		Parent = pickerFrame,
		Size = UDim2.new(0, 12, 1, -30),
		Position = UDim2.new(1, -18, 0, 4),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 51,
	})
	Create("UIGradient", {
		Parent = hueBar,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
		}),
		Rotation = 90,
	})

	local hueCursor = Create("Frame", {
		Parent = hueBar,
		Size = UDim2.new(1, 2, 0, 3),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, h, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 53,
	})
	MakeStroke(hueCursor, Color3.new(0, 0, 0), 1)

	local alphaBar = Create("Frame", {
		Parent = pickerFrame,
		Size = UDim2.new(1, -8, 0, 10),
		Position = UDim2.new(0, 4, 1, -24),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 51,
	})
	Create("UIGradient", {
		Parent = alphaBar,
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.new(1,1,1)),
			ColorSequenceKeypoint.new(1, Color3.new(0,0,0)),
		}),
	})

	local alphaCursor = Create("Frame", {
		Parent = alphaBar,
		Size = UDim2.new(0, 3, 1, 2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1 - alpha, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = 53,
	})
	MakeStroke(alphaCursor, Color3.new(0, 0, 0), 1)

	local function UpdateColor()
		currentColor = Color3.fromHSV(h, s, v)
		swatchBtn.BackgroundColor3 = currentColor
		svCanvas.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
		hueCursor.Position = UDim2.new(0.5, 0, h, 0)
		alphaCursor.Position = UDim2.new(1 - alpha, 0, 0.5, 0)
		if onChange then onChange(currentColor, alpha) end
	end

	local function OpenPicker()
		local absPos = swatchBtn.AbsolutePosition
		pickerFrame.Position = UDim2.new(0, absPos.X, 0, absPos.Y - 210)
		pickerFrame.Visible = true
		pickerOpen = true
	end

	local function ClosePicker()
		pickerFrame.Visible = false
		pickerOpen = false
	end

	swatchBtn.MouseButton1Click:Connect(function()
		if pickerOpen then ClosePicker() else OpenPicker() end
	end)

	local svDragging = false
	svCanvas.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			svDragging = true
		end
	end)
	svCanvas.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			svDragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if svDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local rel = svCanvas.AbsolutePosition
			local sz = svCanvas.AbsoluteSize
			s = math.clamp((input.Position.X - rel.X) / sz.X, 0, 1)
			v = math.clamp(1 - (input.Position.Y - rel.Y) / sz.Y, 0, 1)
			UpdateColor()
		end
	end)

	local hueDragging = false
	hueBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			hueDragging = true
		end
	end)
	hueBar.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			hueDragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if hueDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local rel = hueBar.AbsolutePosition
			local sz = hueBar.AbsoluteSize
			h = math.clamp((input.Position.Y - rel.Y) / sz.Y, 0, 1)
			UpdateColor()
		end
	end)

	local alphaDragging = false
	alphaBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			alphaDragging = true
		end
	end)
	alphaBar.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			alphaDragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if alphaDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local rel = alphaBar.AbsolutePosition
			local sz = alphaBar.AbsoluteSize
			alpha = math.clamp(1 - (input.Position.X - rel.X) / sz.X, 0, 1)
			UpdateColor()
		end
	end)

	UserInputService.InputBegan:Connect(function(input)
		if pickerOpen and (input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch) then
			local pos = input.Position
			local pf = pickerFrame.AbsolutePosition
			local ps = pickerFrame.AbsoluteSize
			if not (pos.X >= pf.X and pos.X <= pf.X + ps.X
				and pos.Y >= pf.Y and pos.Y <= pf.Y + ps.Y) then
				local sp = swatchBtn.AbsolutePosition
				local ss = swatchBtn.AbsoluteSize
				if not (pos.X >= sp.X and pos.X <= sp.X + ss.X
					and pos.Y >= sp.Y and pos.Y <= sp.Y + ss.Y) then
					ClosePicker()
				end
			end
		end
	end)

	return swatchBtn, pickerFrame
end

function BankrollUI.new(title)
	local self = setmetatable({}, BankrollUI)
	self.Tabs = {}
	self.ActiveTab = nil
	self.Visible = true

	local W, H = 500, 340
	local mainFrame = Create("Frame", {
		Parent = ScreenGui,
		Size = UDim2.new(0, W, 0, H),
		Position = UDim2.new(0.5, -W/2, 0.5, -H/2),
		BackgroundColor3 = COLORS.BG,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	})
	MakeStroke(mainFrame, COLORS.BORDER, 1)
	self.MainFrame = mainFrame

	local titleBar = Create("Frame", {
		Parent = mainFrame,
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundColor3 = COLORS.TITLEBAR,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	MakeStroke(titleBar, COLORS.BORDER, 1)
	MakeGradient(titleBar, ColorSequence.new({
		ColorSequenceKeypoint.new(0, COLORS.TITLEBAR),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(32, 28, 36)),
		ColorSequenceKeypoint.new(1, COLORS.TITLEBAR),
	}))

	Create("TextLabel", {
		Parent = titleBar,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = title or "bankroll mafia",
		Font = FONT,
		TextSize = FONT_SIZE_TITLE,
		TextColor3 = COLORS.TEXT,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 3,
	})

	DraggableMake(mainFrame, titleBar)

	local topTabBar = Create("Frame", {
		Parent = mainFrame,
		Size = UDim2.new(1, 0, 0, 18),
		Position = UDim2.new(0, 0, 0, 22),
		BackgroundColor3 = COLORS.PANEL,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Create("Frame", {
		Parent = topTabBar,
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = COLORS.BORDER,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	self.TopTabBar = topTabBar
	self.TopTabLayout = Create("UIListLayout", {
		Parent = topTabBar,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
	})

	local contentArea = Create("Frame", {
		Parent = mainFrame,
		Size = UDim2.new(1, 0, 0, H - 22 - 18 - 20),
		Position = UDim2.new(0, 0, 0, 40),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 2,
		ClipsDescendants = true,
	})
	self.ContentArea = contentArea

	local bottomTabBar = Create("Frame", {
		Parent = mainFrame,
		Size = UDim2.new(1, 0, 0, 20),
		Position = UDim2.new(0, 0, 1, -20),
		BackgroundColor3 = COLORS.PANEL,
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	Create("Frame", {
		Parent = bottomTabBar,
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundColor3 = COLORS.BORDER,
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	self.BottomTabBar = bottomTabBar
	self.BottomTabLayout = Create("UIListLayout", {
		Parent = bottomTabBar,
		FillDirection = Enum.FillDirection.Horizontal,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
	})

	return self
end

function BankrollUI:AddTopTab(name)
	local tabData = {
		Name = name,
		SubTabs = {},
		ActiveSubTab = nil,
		Button = nil,
		SubTabBar = nil,
	}

	local tabBtn = Create("TextButton", {
		Parent = self.TopTabBar,
		Size = UDim2.new(0, 80, 1, 0),
		BackgroundTransparency = 1,
		Text = name,
		Font = FONT,
		TextSize = FONT_SIZE_TAB,
		TextColor3 = COLORS.TAB_INACTIVE,
		BorderSizePixel = 0,
		ZIndex = 3,
		AutoButtonColor = false,
	})

	local tabUnderline = Create("Frame", {
		Parent = tabBtn,
		Size = UDim2.new(0, 0, 0, 1),
		Position = UDim2.new(0.5, 0, 1, -1),
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundColor3 = COLORS.TEXT,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
	tabData.Button = tabBtn
	tabData.Underline = tabUnderline

	local subTabContainer = Create("Frame", {
		Parent = self.ContentArea,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ZIndex = 2,
	})
	tabData.Container = subTabContainer

	local columnLeft = Create("ScrollingFrame", {
		Parent = subTabContainer,
		Size = UDim2.new(0.5, -1, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = COLORS.BORDER,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 3,
	})
	Create("UIListLayout", {
		Parent = columnLeft,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
	})
	Create("UIPadding", {
		Parent = columnLeft,
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 4),
		PaddingTop = UDim.new(0, 4),
	})
	tabData.ColumnLeft = columnLeft

	Create("Frame", {
		Parent = subTabContainer,
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		BackgroundColor3 = COLORS.SEPARATOR,
		BorderSizePixel = 0,
		ZIndex = 3,
	})

	local columnRight = Create("ScrollingFrame", {
		Parent = subTabContainer,
		Size = UDim2.new(0.5, -1, 1, 0),
		Position = UDim2.new(0.5, 1, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = COLORS.BORDER,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 3,
	})
	Create("UIListLayout", {
		Parent = columnRight,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 0),
	})
	Create("UIPadding", {
		Parent = columnRight,
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 4),
		PaddingTop = UDim.new(0, 4),
	})
	tabData.ColumnRight = columnRight

	tabBtn.MouseButton1Click:Connect(function()
		self:SelectTopTab(tabData)
	end)

	table.insert(self.Tabs, tabData)

	if #self.Tabs == 1 then
		self:SelectTopTab(tabData)
	end

	return tabData
end

function BankrollUI:SelectTopTab(tabData)
	for _, t in ipairs(self.Tabs) do
		t.Container.Visible = false
		t.Button.TextColor3 = COLORS.TAB_INACTIVE
		TweenService:Create(t.Underline, TweenInfo.new(0.15), {Size = UDim2.new(0, 0, 0, 1)}):Play()
	end
	tabData.Container.Visible = true
	tabData.Button.TextColor3 = COLORS.TAB_ACTIVE
	TweenService:Create(tabData.Underline, TweenInfo.new(0.15), {
		Size = UDim2.new(1, -8, 0, 1),
		Position = UDim2.new(0, 4, 1, -1),
	}):Play()
	self.ActiveTab = tabData
end

function BankrollUI:AddBottomTab(name)
	local btnSize = UDim2.new(0, 80, 1, 0)

	local tabBtn = Create("TextButton", {
		Parent = self.BottomTabBar,
		Size = btnSize,
		BackgroundTransparency = 1,
		Text = name,
		Font = FONT,
		TextSize = FONT_SIZE_TAB,
		TextColor3 = COLORS.TAB_INACTIVE,
		BorderSizePixel = 0,
		ZIndex = 3,
		AutoButtonColor = false,
	})

	return tabBtn
end

local function SectionHeader(parent, text)
	local lbl = Create("TextLabel", {
		Parent = parent,
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundTransparency = 1,
		Text = text,
		Font = FONT,
		TextSize = FONT_SIZE_SMALL,
		TextColor3 = COLORS.TEXTDIM,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 4,
		LayoutOrder = 0,
	})
	return lbl
end

local function ItemRow(parent, order)
	local row = Create("Frame", {
		Parent = parent,
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		ZIndex = 4,
		LayoutOrder = order or 0,
	})
	return row
end

function BankrollUI:AddToggle(column, label, default, color1, color2, onChange)
	local row = ItemRow(column)
	local lbl = Create("TextLabel", {
		Parent = row,
		Size = UDim2.new(1, -60, 1, 0),
		BackgroundTransparency = 1,
		Text = label,
		Font = FONT,
		TextSize = FONT_SIZE_ITEM,
		TextColor3 = COLORS.TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})

	local enabled = default or false

	local toggleHolder = Create("Frame", {
		Parent = row,
		Size = UDim2.new(0, 50, 0, 12),
		Position = UDim2.new(1, -52, 0.5, -6),
		BackgroundTransparency = 1,
		ZIndex = 5,
	})

	local toggleLayout = Create("UIListLayout", {
		Parent = toggleHolder,
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 3),
	})

	local swatch1, picker1
	local swatch2, picker2

	if color1 then
		swatch1, picker1 = MakeColorPicker(toggleHolder, color1, function(c, a)
			if onChange then onChange(enabled, c, color2) end
		end)
	end

	if color2 then
		swatch2, picker2 = MakeColorPicker(toggleHolder, color2, function(c, a)
			if onChange then onChange(enabled, color1, c) end
		end)
	end

	local toggleBox = Create("TextButton", {
		Parent = toggleHolder,
		Size = UDim2.new(0, 22, 0, 12),
		BackgroundColor3 = enabled and COLORS.TOGGLE_ON or COLORS.TOGGLE_OFF,
		Text = "",
		AutoButtonColor = false,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	MakeStroke(toggleBox, COLORS.BORDER, 1)

	local function SetState(val)
		enabled = val
		toggleBox.BackgroundColor3 = enabled and COLORS.TOGGLE_ON or COLORS.TOGGLE_OFF
		if onChange then onChange(enabled, color1, color2) end
	end

	toggleBox.MouseButton1Click:Connect(function()
		SetState(not enabled)
	end)

	local toggleAPI = {
		SetValue = SetState,
		GetValue = function() return enabled end,
		Label = lbl,
	}
	return toggleAPI
end

function BankrollUI:AddSlider(column, label, min, max, default, onChange)
	local row = Create("Frame", {
		Parent = column,
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		ZIndex = 4,
	})

	local topRow = Create("Frame", {
		Parent = row,
		Size = UDim2.new(1, 0, 0, 12),
		BackgroundTransparency = 1,
		ZIndex = 5,
	})

	Create("TextLabel", {
		Parent = topRow,
		Size = UDim2.new(0.7, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = label,
		Font = FONT,
		TextSize = FONT_SIZE_ITEM,
		TextColor3 = COLORS.TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})

	local valLabel = Create("TextLabel", {
		Parent = topRow,
		Size = UDim2.new(0.3, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = tostring(default or min),
		Font = FONT,
		TextSize = FONT_SIZE_SMALL,
		TextColor3 = COLORS.TEXTDIM,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 5,
	})

	local sliderBg = Create("Frame", {
		Parent = row,
		Size = UDim2.new(1, 0, 0, 8),
		Position = UDim2.new(0, 0, 0, 14),
		BackgroundColor3 = COLORS.SLIDER_BG,
		BorderSizePixel = 0,
		ZIndex = 5,
	})
	MakeStroke(sliderBg, COLORS.BORDER, 1)

	local value = default or min
	local pct = (value - min) / (max - min)

	local sliderFill = Create("Frame", {
		Parent = sliderBg,
		Size = UDim2.new(pct, 0, 1, 0),
		BackgroundColor3 = COLORS.SLIDER_FILL,
		BorderSizePixel = 0,
		ZIndex = 6,
	})

	local sliderDragging = false

	sliderBg.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliderDragging = true
			local rel = sliderBg.AbsolutePosition
			local sz = sliderBg.AbsoluteSize
			pct = math.clamp((input.Position.X - rel.X) / sz.X, 0, 1)
			value = math.floor(Lerp(min, max, pct) + 0.5)
			sliderFill.Size = UDim2.new(pct, 0, 1, 0)
			valLabel.Text = tostring(value)
			if onChange then onChange(value) end
		end
	end)

	sliderBg.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			sliderDragging = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if sliderDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local rel = sliderBg.AbsolutePosition
			local sz = sliderBg.AbsoluteSize
			pct = math.clamp((input.Position.X - rel.X) / sz.X, 0, 1)
			value = math.floor(Lerp(min, max, pct) + 0.5)
			sliderFill.Size = UDim2.new(pct, 0, 1, 0)
			valLabel.Text = tostring(value)
			if onChange then onChange(value) end
		end
	end)

	return {
		SetValue = function(v)
			value = math.clamp(v, min, max)
			pct = (value - min) / (max - min)
			sliderFill.Size = UDim2.new(pct, 0, 1, 0)
			valLabel.Text = tostring(value)
		end,
		GetValue = function() return value end,
	}
end

function BankrollUI:AddDropdown(column, label, options, default, onChange)
	local row = Create("Frame", {
		Parent = column,
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		ZIndex = 4,
		ClipsDescendants = false,
	})

	Create("TextLabel", {
		Parent = row,
		Size = UDim2.new(0.5, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = label,
		Font = FONT,
		TextSize = FONT_SIZE_ITEM,
		TextColor3 = COLORS.TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})

	local selectedVal = default or options[1]
	local open = false

	local dropBtn = Create("TextButton", {
		Parent = row,
		Size = UDim2.new(0.45, 0, 0, 14),
		Position = UDim2.new(0.55, 0, 0.5, -7),
		BackgroundColor3 = COLORS.TOGGLE_OFF,
		Text = selectedVal .. " v",
		Font = FONT,
		TextSize = FONT_SIZE_SMALL,
		TextColor3 = COLORS.TEXT,
		BorderSizePixel = 0,
		ZIndex = 5,
		AutoButtonColor = false,
	})
	MakeStroke(dropBtn, COLORS.BORDER, 1)

	local dropList = Create("Frame", {
		Parent = ScreenGui,
		BackgroundColor3 = COLORS.PANEL,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 60,
	})
	MakeStroke(dropList, COLORS.BORDER, 1)

	local listLayout = Create("UIListLayout", {
		Parent = dropList,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	for i, opt in ipairs(options) do
		local optBtn = Create("TextButton", {
			Parent = dropList,
			Size = UDim2.new(1, 0, 0, 16),
			BackgroundTransparency = 1,
			Text = opt,
			Font = FONT,
			TextSize = FONT_SIZE_SMALL,
			TextColor3 = opt == selectedVal and COLORS.TEXT or COLORS.TEXTDIM,
			BorderSizePixel = 0,
			ZIndex = 61,
			AutoButtonColor = false,
		})
		optBtn.MouseEnter:Connect(function()
			optBtn.TextColor3 = COLORS.TEXT
		end)
		optBtn.MouseLeave:Connect(function()
			optBtn.TextColor3 = opt == selectedVal and COLORS.TEXT or COLORS.TEXTDIM
		end)
		optBtn.MouseButton1Click:Connect(function()
			selectedVal = opt
			dropBtn.Text = opt .. " v"
			dropList.Visible = false
			open = false
			if onChange then onChange(opt) end
		end)
	end

	dropList.Size = UDim2.new(0, 100, 0, #options * 16)

	dropBtn.MouseButton1Click:Connect(function()
		open = not open
		if open then
			local abs = dropBtn.AbsolutePosition
			local sz = dropBtn.AbsoluteSize
			dropList.Position = UDim2.new(0, abs.X, 0, abs.Y + sz.Y + 2)
			dropList.Size = UDim2.new(0, sz.X, 0, #options * 16)
		end
		dropList.Visible = open
	end)

	return {
		GetValue = function() return selectedVal end,
		SetValue = function(v)
			selectedVal = v
			dropBtn.Text = v .. " v"
		end,
	}
end

function BankrollUI:AddSection(column, name, side)
	local headerRow = Create("Frame", {
		Parent = column,
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		ZIndex = 4,
	})

	Create("TextLabel", {
		Parent = headerRow,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = name,
		Font = FONT,
		TextSize = FONT_SIZE_SMALL,
		TextColor3 = COLORS.TEXTDIM,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 5,
	})

	Create("Frame", {
		Parent = headerRow,
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = COLORS.SEPARATOR,
		BorderSizePixel = 0,
		ZIndex = 4,
	})
end

function BankrollUI:SetVisible(val)
	self.Visible = val
	self.MainFrame.Visible = val
end

function BankrollUI:ToggleVisible()
	self:SetVisible(not self.Visible)
end

return BankrollUI
