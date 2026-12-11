local E, L, _, P = unpack(ElvUI)
local AB = E.ActionBars
local ACH = E.Libs.ACH
local _, SAB = ...

local function CreateBarOptions(barName, title)
	local function SplitDisabled()
		return not E.db.actionbar[barName].splitToggle
	end

	local splitButtonsGroup = ACH:Group(title, nil, 5.5, nil, function(info)
		return E.db.actionbar[barName][info[#info]]
	end, function(info, value)
		E.db.actionbar[barName][info[#info]] = value
		-- ElvUI defers protected bar updates until combat ends.
		AB:UpdateButtonSettings(barName)
	end)
	splitButtonsGroup.args.splitToggle = ACH:Toggle(L["Enable"], L["Use a custom gap before the selected button."], 0)
	splitButtonsGroup.args.splitStart = ACH:Range(L["Split Before Button"], L["The button that starts the second section. At the start of a row, the gap is vertical; otherwise, it is horizontal."], 1, { min = 2, max = _G.NUM_ACTIONBAR_BUTTONS, step = 1 }, nil, nil, nil, SplitDisabled)
	splitButtonsGroup.args.splitSpacing = ACH:Range(L["Split Spacing"], L["Replaces the normal button spacing at the split. Set to 0 for no gap or use a negative value to overlap buttons."], 2, { min = -3, max = 512, step = 1 }, nil, nil, nil, SplitDisabled)
	splitButtonsGroup.args.splitNotice = ACH:Description(L["The selected split button is not displayed. Increase the bar's button count or choose an earlier split button."], 3)
	splitButtonsGroup.args.splitNotice.hidden = function()
		local db = E.db.actionbar[barName]
		return not db.splitToggle or db.splitStart <= db.buttons
	end
	splitButtonsGroup.args.splitHalf = ACH:Execute(L["Split in Half"], L["Split the displayed buttons into two sections. With an odd button count, the second section gets the extra button."], 4, function()
		local db = E.db.actionbar[barName]
		db.splitStart = math.floor(db.buttons / 2) + 1
		AB:UpdateButtonSettings(barName)
	end, nil, nil, 160, nil, nil, function() return SplitDisabled() or E.db.actionbar[barName].buttons < 2 end)
	splitButtonsGroup.args.reset = ACH:Execute(L["Reset Split Settings"], L["Restore this bar's split settings to their defaults."], 5, function()
		local db, defaults = E.db.actionbar[barName], P.actionbar[barName]
		db.splitToggle = defaults.splitToggle
		db.splitStart = defaults.splitStart
		db.splitSpacing = defaults.splitSpacing
		AB:UpdateButtonSettings(barName)
	end, nil, nil, 160)

	return splitButtonsGroup
end

local function GetMainCategory()
	local rrp = E.Options.args.rrp
	if not rrp then
		rrp = ACH:Group('|cff00FF98Repooc Reforged|r |cffA330C9'..L["Plugins"]..'|r', nil, 6)
		E.Options.args.rrp = rrp
	end

	-- Share the legacy library's category without replacing other plugins or Help.
	if not rrp.args.help then
		local help = ACH:Group(L["Help"], nil, 99)
		rrp.args.help = help
		help.args.support = ACH:Group(L["Support"], nil, 1)
		help.args.support.inline = true
		local links = {
			{ 'curse', L["Addons on CurseForge"], 'https://legacy.curseforge.com/members/repooc/projects' },
			{ 'wago', L["Addons on Wago"], 'https://addons.wago.io/user/Repooc' },
			{ 'discord', L["Discord"], 'https://repoocreforged.dev/discord' }
		}
		for index, link in ipairs(links) do
			local url = link[3]
			help.args.support.args[link[1]] = ACH:Execute(link[2], nil, index, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, url) end, nil, nil, 140)
		end

		local supporters = {
			'|cFF08E8DEBotanica|r',
			E:TextGradient('Eltreum', 0.50, 0.70, 1, 0.67, 0.95, 1),
			'Jiberish',
			E:TextGradient('Simpy but my name needs to be longer.', 0.18, 1.00, 0.49, 0.32, 0.85, 1.00, 0.55, 0.38, 0.85, 1.00, 0.55, 0.71, 1.00, 0.68, 0.32),
			'|cFFb8bb26Thurin|r',
			'Tsxy'
		}
		table.sort(supporters, function(a, b) return E:StripString(a) < E:StripString(b) end)
		help.args.supporters = ACH:Group(L["Supporters"], nil, 8)
		help.args.supporters.inline = true
		help.args.supporters.args.string = ACH:Description('|cff00FF98Repooc Reforged|r |cffA330C9'..L["Community"]..'|r|n'..table.concat(supporters, '|n'), 1, 'medium')
	end

	return rrp
end

function SAB.GetOptions()
	local rrp = GetMainCategory()
	local title = gsub(SAB.Title, "^.-|r%s", "")
	local options = ACH:Group(title, nil, 6, 'tab')
	rrp.args.sab = options
	options.args.version = ACH:Header(title..' — |cff99ff33'..SAB.Version..'|r', 0)
	options.args.actionBarsDisabled = ACH:Description(L["Enable ElvUI's action bars and reload your UI to use split controls. Help and download links remain available."], 1, 'medium', nil, nil, nil, nil, 'full', function() return AB.Initialized end)

	local playerBars = ACH:Group(L["Player Bars"], nil, 2, 'tab', nil, nil, function() return not AB.Initialized end)
	options.args.playerBars = playerBars

	for barName in next, SAB.SupportedBars do
		local bar = E.Options.args.actionbar.args.playerBars.args[barName]
		if bar and bar.args then
			local splitOptions = CreateBarOptions(barName, title)
			bar.args.splitButtonsGroup = splitOptions

			local number = tonumber(string.match(barName, '^bar(%d+)$'))
			local rrpBar = CopyTable(splitOptions)
			rrpBar.name, rrpBar.order = tostring(number), number
			playerBars.args[barName] = rrpBar
		end
	end

	local help = ACH:Group(L["Help"], nil, 99)
	options.args.help = help
	help.args.setup = ACH:Description(L["Choose a numbered bar under Player Bars to configure its split. These controls are also available under ActionBars > Player Bars > a bar > Split ActionBars."], 1, 'medium')
	help.args.spacing = ACH:Description(L["Split Before Button selects the first button after the gap. Split Spacing replaces normal button spacing at that button. At the start of a row, the gap is vertical; elsewhere, it is horizontal. Zero removes the gap, and negative spacing overlaps buttons."], 2, 'medium')
	help.args.profiles = ACH:Description(L["Split settings are saved with your ElvUI profile. If the selected button is outside the displayed button count, the setting is kept until that button is displayed again. Reset Split Settings restores only the selected bar's split defaults."], 3, 'medium')

	local support = ACH:Group(L["Support"], nil, 4)
	help.args.support = support
	support.inline = true
	support.args.wago = ACH:Execute(L["Wago Page"], nil, 1, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://addons.wago.io/addons/split-actionbars-elvui-plugin') end, nil, nil, 140)
	support.args.curse = ACH:Execute(L["CurseForge Page"], nil, 2, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://www.curseforge.com/wow/addons/split-actionbars-elvui-plugin') end, nil, nil, 140)
	support.args.git = ACH:Execute(L["Ticket Tracker"], nil, 3, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://github.com/Repooc/ElvUI_SplitActionBars/issues') end, nil, nil, 140)
	support.args.discord = ACH:Execute(L["Discord"], nil, 4, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://repoocreforged.dev/discord') end, nil, nil, 140)

	local download = ACH:Group(L["Download"], nil, 5)
	help.args.download = download
	download.inline = true
	download.args.development = ACH:Execute(L["Development Builds"], L["Open packaged development builds in GitHub Actions."], 1, function() E:StaticPopup_Show('ELVUI_EDITBOX', nil, nil, 'https://github.com/Repooc/ElvUI_SplitActionBars/actions/workflows/commits.yml') end, nil, nil, 140)
end
