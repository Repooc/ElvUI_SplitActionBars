local E, L, _, P = unpack(ElvUI)
local AB = E.ActionBars
local ACH = E.Libs.ACH

local AddOnName = ...
local SAB = {
	Title = C_AddOns.GetAddOnMetadata(AddOnName, 'Title')
}

-- Use ElvUI's player bar definitions for both defaults and options on every client.
local supportedBars = {}
for barName in next, AB.barDefaults do
	local defaults = P.actionbar[barName]
	if defaults then
		supportedBars[barName] = true
		defaults.splitToggle = false
		defaults.splitStart = 7
		defaults.splitSpacing = 2
	end
end

local function GetOptions()
	local function SplitDisabled(info)
		return not E.db.actionbar[info[#info-3]].splitToggle
	end

	local splitButtonsGroup = ACH:Group(gsub(SAB.Title, "^.-|r%s", ""), nil, 29, nil, function(info)
		return E.db.actionbar[info[#info-3]][info[#info]]
	end, function(info, value)
		local barName = info[#info-3]
		E.db.actionbar[barName][info[#info]] = value
		-- ElvUI defers protected bar updates until combat ends.
		AB:UpdateButtonSettings(barName)
	end)
	splitButtonsGroup.inline = true
	splitButtonsGroup.args.splitToggle = ACH:Toggle(L["Enable"], L["Use a custom gap before the selected button."], 0)
	splitButtonsGroup.args.splitStart = ACH:Range(L["Split Before Button"], L["The button that starts the second section. At the start of a row, the gap is vertical; otherwise, it is horizontal."], 1, { min = 2, max = _G.NUM_ACTIONBAR_BUTTONS, step = 1 }, nil, nil, nil, SplitDisabled)
	splitButtonsGroup.args.splitSpacing = ACH:Range(L["Split Spacing"], L["Replaces the normal button spacing at the split. Set 0 for no gap or use a negative value to overlap buttons."], 2, { min = -3, max = 512, step = 1 }, nil, nil, nil, SplitDisabled)
	splitButtonsGroup.args.splitNotice = ACH:Description(L["The selected split button is not displayed. Increase the bar's button count or choose an earlier split button."], 3)
	splitButtonsGroup.args.splitNotice.hidden = function(info)
		local db = E.db.actionbar[info[#info-3]]
		return not db.splitToggle or db.splitStart <= db.buttons
	end

	for barName in next, supportedBars do
		local bar = E.Options.args.actionbar.args.playerBars.args[barName]
		if bar and bar.args and bar.args.barGroup then
			bar.args.barGroup.args.splitButtonsGroup = CopyTable(splitButtonsGroup)
		end
	end
end

local function HandleBackdropMultiplier(_, bar)
	local db = bar.db
	if not db.splitToggle then return end

	local numButtons = math.min(db.buttons, bar.LastButton or db.buttons)
	local buttonsPerRow = math.min(db.buttonsPerRow, numButtons)
	if numButtons <= buttonsPerRow or db.splitStart > numButtons then return end

	local buttonWidth = E:Scale(db.buttonSize)
	local buttonSpacing = E:Scale(db.buttonSpacing)
	local splitSpacing = E:Scale(db.splitSpacing)
	local widestWidth, widestButton = 0

	for rowStart = 1, numButtons, buttonsPerRow do
		local rowEnd = math.min(rowStart + buttonsPerRow - 1, numButtons)
		local columns = rowEnd - rowStart + 1
		local width = columns * buttonWidth + (columns - 1) * buttonSpacing
		if db.splitStart > rowStart and db.splitStart <= rowEnd then
			width = width + splitSpacing - buttonSpacing
		end

		if width > widestWidth then
			widestWidth, widestButton = width, bar.buttons[rowEnd]
		end
	end

	-- Match ElvUI's width multiplier using the widest row instead of the first.
	local offset = db.backdropSpacing
	if db.backdrop and db.widthMult > 1 then
		local width = widestWidth + 2 * E:Scale(db.backdropSpacing)
		offset = ((width - db.backdropSpacing + db.buttonSpacing) * (db.widthMult - 1)) - (db.backdropSpacing * (db.widthMult - 2))
	end

	local _, horizontal, _, anchorLeft = AB:GetGrowth(db.point)
	bar.backdrop:Point(horizontal, widestButton, horizontal, anchorLeft and -offset or offset, 0)
end

local function HandleButton(_, bar, button, index)
	local db = bar.db
	if not db.splitToggle or index ~= db.splitStart or index == 1 then return end

	-- Keep ElvUI's anchor and change only the gap before the split button.
	local point = button:GetPoint()
	if point == 'LEFT' or point == 'RIGHT' then
		button:PointXY(point == 'LEFT' and db.splitSpacing or -db.splitSpacing)
	elseif point == 'TOP' or point == 'BOTTOM' then
		button:PointXY(nil, point == 'BOTTOM' and db.splitSpacing or -db.splitSpacing)
	end
end

local function Initialize()
	hooksecurefunc(AB, 'HandleButton', HandleButton)
	-- Correct backdrop width before ElvUI copies its dimensions to the bar/mover.
	hooksecurefunc(AB, 'HandleBackdropMultiplier', HandleBackdropMultiplier)

	E.Libs.EP:RegisterPlugin('ElvUI_SplitActionBars', GetOptions)
	LibStub('RepoocReforged-1.0'):LoadMainCategory()
end
hooksecurefunc(E, 'LoadAPI', Initialize)
