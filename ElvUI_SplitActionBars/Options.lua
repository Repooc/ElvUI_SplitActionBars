local E, L = unpack(ElvUI)
local AB = E.ActionBars
local ACH = E.Libs.ACH
local _, SAB = ...

function SAB.GetOptions()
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

	for barName in next, SAB.SupportedBars do
		local bar = E.Options.args.actionbar.args.playerBars.args[barName]
		if bar and bar.args and bar.args.barGroup then
			bar.args.barGroup.args.splitButtonsGroup = CopyTable(splitButtonsGroup)
		end
	end
end
