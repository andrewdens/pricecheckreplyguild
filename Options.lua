local _, ns = ...

local function showSnapshot()
	local data = WowfahPrices
	if type(data) ~= "table" or type(data.p) ~= "table" or not next(data.p)
		or type(data.at) ~= "number" then
		ns.Print("WoWFAH: No prices loaded. Check Ledger and WoWFAH Sync.")
		return
	end
	local age = math.max(0, time() - data.at)
	local house = data.house
	if type(house) ~= "string" or house == "" then house = "House unspecified" end
	local message = "Ready."
	if age > 36 * 3600 then
		message = "Snapshot is over 36 hours old."
	elseif not ns.WoWFAHAvailable() then
		message = "Could not match this snapshot to your auction house."
	end
	ns.Print(string.format("WoWFAH: %s, loaded prices are %dh %dm old. %s", house,
		math.floor(age / 3600), math.floor(age / 60) % 60, message))
end

local function reloadPrices()
	if InCombatLockdown() then
		ns.Print("Wait until combat ends before reloading the UI.")
		return
	end
	local reload = (C_UI and C_UI.Reload) or ReloadUI
	reload()
end

local function soundOptions()
	local options = Settings.CreateControlTextContainer()
	for _, sound in ipairs(ns.soundChoices) do
		options:Add(sound.key, sound.label)
	end
	return options:GetData()
end

function ns.CreateOptions()
	-- The parent keeps its category private. Find it through its master checkbox.
	local enabled = Settings.GetSetting("PRICECHECKREPLY_ENABLED")
	local category = SettingsPanel.settings and SettingsPanel.settings[enabled]
	if not category then return end
	local layout = SettingsPanel:GetLayout(category)
	if not layout or not layout.AddInitializer then return end

	if CreateSettingsListSectionHeaderInitializer then
		layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Guild replies"))
	end
	ns.settings.replySound = ns.SelectedSound().key
	ns.soundSetting = Settings.RegisterAddOnSetting(category, "PRICECHECKREPLYGUILD_SOUND",
		"replySound", ns.settings, "string", "Guild reply sound", ns.soundChoices[1].key)
	layout:AddInitializer(Settings.CreateControlInitializer("PriceCheckReplySettingsDropdownTemplate",
		ns.soundSetting, soundOptions, "Play this sound when a guild price request brings up the Reply button."))

	local function button(name, label, tooltip, click)
		local row = Settings.CreateElementInitializer("PriceCheckReplyGuildButtonTemplate", {
			name = name, buttonText = label, tooltip = tooltip, buttonClick = click,
		})
		row:AddSearchTags(name, label)
		layout:AddInitializer(row)
	end
	button("Guild reply sound", "Preview", "Hear the selected alert on the Master channel.",
		ns.PreviewReplySound)
	button("Guild requests", "Check status", "Show guild message counts and the last request status in your chat.",
		ns.GuildStatus)
	button("Sample guild reply", "Show reply", "Show a sample Reply button. Clicking it prints only to your chat.",
		function() ns.ShowTestReply() end)
	button("Sample guild queue", "Show queue", "Show three sample requests.",
		function() ns.ShowTestReply(true) end)
	button("Clear sample replies", "Hide samples", "Remove sample requests without affecting real replies.",
		function() ns.HideTestReply() end)
	button("Private price test", "Test privately", "Close settings and Shift-click an item within 60 seconds. Only you see the result.",
		ns.ArmPrivateTest)
	if CreateSettingsListSectionHeaderInitializer then
		layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("WoWFAH Sync"))
	end
	local only = Settings.RegisterAddOnSetting(category, "PRICECHECKREPLYGUILD_WOWFAH_ONLY",
		"wowfahOnly", ns.settings, "boolean", "WoWFAH only for guild and personal lookups", false)
	layout:AddInitializer(Settings.CreateControlInitializer("PriceCheckReplySettingsCheckboxTemplate",
		only, nil, "When unchecked, Automatic tries WoWFAH before TSM and Auctionator. Other players' non-guild requests use PriceCheck Reply's own sources."))
	button("Loaded market prices", "Check status", "Print the loaded auction house, price age and availability in chat.",
		showSnapshot)
	button("Load downloaded prices", "Reload UI", "Immediately reload the entire UI to read the latest file from WoWFAH Sync. This does not start a download.",
		reloadPrices)
end
