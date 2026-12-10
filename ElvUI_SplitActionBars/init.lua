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
	local color = E:ClassColor(E.myclass)

	local splitButtonsGroup = ACH:Group(gsub(SAB.Title, "^.-|r%s", ""), nil, 29, nil, function(info)
		return E.db.actionbar[info[#info-3]][info[#info]]
	end, function(info, value)
		local barName = info[#info-3]
		E.db.actionbar[barName][info[#info]] = value
		-- ElvUI defers protected bar updates until combat ends.
		AB:UpdateButtonSettings(barName)
	end)
	splitButtonsGroup.inline = true
	splitButtonsGroup.args.splitToggle = ACH:Toggle(L["Enable"], L["Split bar into two sections."], 0, nil, nil, nil, nil, nil, nil, false)
	splitButtonsGroup.args.splitStart = ACH:Range(L["Split Start"], L["Split bar from this button."], 1, { min = 2, max = _G.NUM_ACTIONBAR_BUTTONS, step = 1 }, nil, nil, nil, nil, function(info) return not E.db.actionbar[info[#info-3]].splitToggle end)
	splitButtonsGroup.args.splitSpacing = ACH:Range(L["Split Spacing"], L["Split bar with this spacing."], 2, { min = -3, max = 512, step = 1 }, nil, nil, nil, nil, function(info) return not E.db.actionbar[info[#info-3]].splitToggle end)

	for barName in next, supportedBars do
		local bar = E.Options.args.actionbar.args.playerBars.args[barName]
		if bar and bar.args and bar.args.barGroup then
			bar.args.barGroup.args.splitButtonsGroup = CopyTable(splitButtonsGroup)
		end
	end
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

	E.Libs.EP:RegisterPlugin('ElvUI_SplitActionBars', GetOptions)
	LibStub('RepoocReforged-1.0'):LoadMainCategory()
end
hooksecurefunc(E, 'LoadAPI', Initialize)
