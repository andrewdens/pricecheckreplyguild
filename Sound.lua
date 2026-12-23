local _, ns = ...

local choices = {
	{ key = "whisper", label = "Whisper", kit = "TELL_MESSAGE", id = 3081 },
	{ key = "ping", label = "Map ping", kit = "MAP_PING", id = 3175 },
	{ key = "ready", label = "Ready check", kit = "READY_CHECK", id = 8960 },
	{ key = "raid", label = "Raid warning", kit = "RAID_WARNING", id = 8959 },
	{ key = "off", label = "Off" },
}

local function findSound(key)
	for _, choice in ipairs(choices) do
		if choice.key == key then return choice end
	end
end

local function selectedSound()
	return findSound(ns.settings.replySound) or choices[1]
end

ns.soundChoices = choices
ns.SelectedSound = selectedSound

local function playSound(choice, preview)
	if not choice.id then
		if preview then ns.Print("Reply sound is off.") end
		return
	end

	local id = (SOUNDKIT and SOUNDKIT[choice.kit]) or choice.id
	local play = (C_Sound and C_Sound.PlaySound) or PlaySound
	local played = play and play(id, "Master")
	if preview then
		local sound = string.format("%s (%s, ID %d)", choice.label, choice.kit, id)
		if played then
			ns.Print("Playing " .. sound .. " on the Master channel.")
		else
			ns.Print("WoW did not start " .. sound .. ". Check that Sound is enabled in WoW's Audio settings.")
		end
	end
end

function ns.PlayReplySound()
	playSound(selectedSound())
end

function ns.PreviewReplySound()
	playSound(selectedSound(), true)
end
