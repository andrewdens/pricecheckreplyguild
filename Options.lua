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

local function providerOptions()
	local options = Settings.CreateControlTextContainer()
	options:Add("auto", "Automatic (WoWFAH first)")
	options:Add("wowfah", "WoWFAH only")
	options:Add("tsm", "TradeSkillMaster only")
	options:Add("auctionator", "Auctionator only")
	return options:GetData()
end

function ns.CreateOptions()
	-- The parent keeps its category private. Find it through its master checkbox.
	local enabled = Settings.GetSetting("PRICECHECKREPLY_ENABLED")
	local category = SettingsPanel.settings and SettingsPanel.settings[enabled]
	if not category then return end
	local layout = SettingsPanel:GetLayout(category)
	if not layout or not layout.AddInitializer then return end

	local function header(title)
		if CreateSettingsListSectionHeaderInitializer then
			layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(title))
		end
	end
	local function checkbox(key, name, default, tooltip)
		local setting = Settings.RegisterAddOnSetting(category, "PRICECHECKREPLYGUILD_" .. key:upper(),
			key, ns.settings, "boolean", name, default)
		layout:AddInitializer(Settings.CreateControlInitializer("PriceCheckReplySettingsCheckboxTemplate",
			setting, nil, tooltip))
	end

	header("Densfix - guild and personal prices")
	local provider = Settings.RegisterAddOnSetting(category, "PRICECHECKREPLYGUILD_PROVIDER",
		"provider", ns.settings, "string", "Guild and personal price addon", "auto")
	layout:AddInitializer(Settings.CreateControlInitializer("PriceCheckReplySettingsDropdownTemplate",
		provider, providerOptions, "Automatic tries WoWFAH, TSM, then Auctionator. The Price addon setting above controls other players' non-guild requests."))
	checkbox("wowfahLowest", "Show WoWFAH lowest listing", true,
		"Include the lowest listing alongside the market price when available.")
	checkbox("wowfahDaily", "Show WoWFAH daily sales", true,
		"Include estimated sales per day for your auction house.")
	checkbox("wowfahAge", "Show WoWFAH price age", true,
		"Include the age of the loaded WoWFAH Sync snapshot.")
	checkbox("testOwnChat", "Test my requests in any chat", true,
		"Show prices privately for your own ? and ?pc requests in self-whispers and shared chats, even with automatic replies off. Others can see requests you send in shared chats.")
	checkbox("promptOwn", "Show Reply for my guild requests", true,
		"Offer the manual Reply button for your own guild requests when guild replies are enabled. This is separate from private testing.")

	header("Guild replies")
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
	header("WoWFAH Sync")
	button("Loaded market prices", "Check status", "Print the loaded auction house, price age and availability in chat.",
		showSnapshot)
	button("Load downloaded prices", "Reload UI", "Immediately reload the entire UI to read the latest file from WoWFAH Sync. This does not start a download.",
		reloadPrices)
end
