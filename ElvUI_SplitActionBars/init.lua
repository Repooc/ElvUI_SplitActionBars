local E, L, _, P = unpack(ElvUI)
local AB = E.ActionBars

local AddOnName, SAB = ...
SAB.Title = C_AddOns.GetAddOnMetadata(AddOnName, 'Title')
SAB.RequiredVersion = 16.04

local function GetVersion()
	local version = C_AddOns.GetAddOnMetadata(AddOnName, 'Version') or ''
	if version == '' or string.find(version, 'project%-version') then
		local previousVersion = C_AddOns.GetAddOnMetadata(AddOnName, 'X-PreviousVersion') or '0.0.0'
		return previousVersion..'-git'
	end

	return (string.gsub(version, '^v(%d)', '%1'))
end
SAB.Version = GetVersion()

if (E.version or 0) < SAB.RequiredVersion then
	E:Print(string.format(L["Split ActionBars requires ElvUI %s or later. Update ElvUI, then reload your UI."], SAB.RequiredVersion))
	return
end

-- Use ElvUI's player bar definitions for both defaults and options on every client.
SAB.SupportedBars = {}
for barName in next, AB.barDefaults do
	local defaults = P.actionbar[barName]
	if defaults then
		SAB.SupportedBars[barName] = true
		defaults.splitToggle = false
		defaults.splitStart = 7
		defaults.splitSpacing = 2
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

	E.Libs.EP:RegisterPlugin(AddOnName, SAB.GetOptions, nil, SAB.Version)
	LibStub('RepoocReforged-1.0'):LoadMainCategory()
end
hooksecurefunc(E, 'LoadAPI', Initialize)
