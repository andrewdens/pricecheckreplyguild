local _, ns = ...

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
	button("Sample guild reply", "Show reply", "Show a sample Reply button. Clicking it prints only to your chat.",
		function() ns.ShowTestReply() end)
	button("Sample guild queue", "Show queue", "Show three sample requests.",
		function() ns.ShowTestReply(true) end)
	button("Clear sample replies", "Hide samples", "Remove sample requests without affecting real replies.",
		function() ns.HideTestReply() end)
	button("Test a price in Say", "Enable once", "Your next Say request is visible to nearby players. Only you see the test result.",
		function() ns.ArmSayTest() end)
end
