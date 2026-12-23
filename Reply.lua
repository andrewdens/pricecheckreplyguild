local _, ns = ...

local function hasShortTrigger(text)
	local from = 1
	while true do
		local at = text:find("?", from, true)
		if not at then return false end
		if at == 1 or text:sub(at - 1, at - 1):find("%s") then
			local rest = text:sub(at + 1)
			if rest:find("^%s*|c") or rest:find("^%s*[xX]?%s*%d+%s*[xX]?%s*|c") then return true end
		end
		from = at + 1
	end
end

-- Whether the message is a request: "?pc" as a word of its own outside item links (upper and
-- lower case don't matter), or "?" right before an item link.
local function hasTrigger(text)
	return ns.HasWord(ns.Words(text), ns.TRIGGER) or hasShortTrigger(text)
end

local warnedNoAddon = false
local lastRequest = "No price request detected since login or reload."
local guildMessages, restricted = 0, 0

local replyQueue = {}
local guildReplyButton

function ns.GuildStatus()
	local status = lastRequest
	if not ns.CanReply() then
		status = IsInGuild() and "Answer price requests is disabled." or "You are not in a guild."
	elseif #replyQueue > 0 then
		status = string.format("%d queued. Reply button %s.", #replyQueue,
			guildReplyButton:IsVisible() and "visible" or "hidden")
	end
	ns.Print(string.format("Guild messages: %d, restricted: %d. %s", guildMessages, restricted, status))
end

local function showReplyPreview(button)
	local draft = replyQueue[1]
	if not draft then return end
	GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
	GameTooltip:SetText(draft.lines[1], 1, 1, 1, 1, true)
	if draft.sender then GameTooltip:AddLine("Requested by " .. draft.sender, 1, 1, 1, true) end
	if #replyQueue > 1 then GameTooltip:AddLine((#replyQueue - 1) .. " more waiting", 1, 1, 1) end
	GameTooltip:AddLine("Right-drag to move. Shift-right-drag to resize.", 0.8, 0.8, 0.8, true)
	GameTooltip:Show()
end

local function updateReplyButton()
	if #replyQueue == 0 then
		guildReplyButton:Hide()
		return
	end
	guildReplyButton:SetText(#replyQueue > 1 and string.format("Reply (%d)", #replyQueue) or "Reply")
	guildReplyButton:Show()
	if GameTooltip:IsOwned(guildReplyButton) then showReplyPreview(guildReplyButton) end
end

local function dismissReply()
	table.remove(replyQueue, 1)
	updateReplyButton()
end

local function replyInGuild()
	local draft = replyQueue[1]
	if not draft then return end
	if draft.isTest then
		dismissReply()
		ns.Print(draft.lines[1])
		return
	end
	if not ns.CanReply() then
		dismissReply()
		return
	end
	local line = draft.lines[1]
	if IsShiftKeyDown() then
		local openChat = (ChatFrameUtil and ChatFrameUtil.OpenChat) or ChatFrame_OpenChat
		if not openChat then
			ns.Print("your client couldn't open the guild chat box.")
			return
		end
		openChat((SLASH_GUILD1 or "/g") .. " " .. line, DEFAULT_CHAT_FRAME)
	else
		if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then
			ns.Print("WoW is blocking addon chat sends. Shift-click Reply to fill the guild chat box.")
			return
		end
		-- Send one line within the hardware click, as in the custom Price Answer button.
		local sendGuild = (C_ChatInfo and C_ChatInfo.SendChatMessage) or SendChatMessage
		sendGuild(line, "GUILD")
	end
	table.remove(draft.lines, 1)
	if #draft.lines == 0 then dismissReply() else updateReplyButton() end
end

local function showGuildReply(lines, isTest, sender)
	if not guildReplyButton then
		guildReplyButton = CreateFrame("Button", nil, UIParent, "UIPanelButtonTemplate")
		guildReplyButton:SetFrameStrata("DIALOG")
		local size = ns.settings.size
		local width = type(size) == "table" and tonumber(size.width) or 64
		local height = type(size) == "table" and tonumber(size.height) or 26
		guildReplyButton:SetSize(math.max(64, width), math.max(26, height))
		guildReplyButton:SetMovable(true)
		guildReplyButton:SetResizable(true)
		if guildReplyButton.SetResizeBounds then
			guildReplyButton:SetResizeBounds(64, 26)
		else
			guildReplyButton:SetMinResize(64, 26)
		end
		guildReplyButton:SetClampedToScreen(true)
		local position = ns.settings.position
		if type(position) == "table" and type(position.x) == "number" and type(position.y) == "number" then
			guildReplyButton:SetPoint("CENTER", UIParent, "BOTTOMLEFT",
				position.x * UIParent:GetWidth(), position.y * UIParent:GetHeight())
		else
			guildReplyButton:SetPoint("LEFT", UIParent, "LEFT", 4, 0)
		end
		local close = CreateFrame("Button", nil, guildReplyButton, "UIPanelCloseButton")
		close:SetSize(10, 10)
		close:SetPoint("BOTTOMLEFT", guildReplyButton, "TOPRIGHT", -3, -3)
		close:SetScript("OnClick", dismissReply)
		guildReplyButton:RegisterForClicks("LeftButtonUp")
		guildReplyButton:RegisterForDrag("RightButton")
		guildReplyButton:SetScript("OnClick", replyInGuild)
		guildReplyButton:SetScript("OnEnter", showReplyPreview)
		guildReplyButton:SetScript("OnLeave", function(button)
			if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
		end)
		guildReplyButton:SetScript("OnHide", guildReplyButton:GetScript("OnLeave"))
		guildReplyButton:SetScript("OnDragStart", function(button)
			if GameTooltip:IsOwned(button) then GameTooltip:Hide() end
			if IsShiftKeyDown() then
				button:StartSizing("BOTTOMRIGHT")
			else
				button:StartMoving()
			end
		end)
		guildReplyButton:SetScript("OnDragStop", function(button)
			button:StopMovingOrSizing()
			button:SetUserPlaced(false)
			local x, y = button:GetCenter()
			local left, bottom = UIParent:GetLeft(), UIParent:GetBottom()
			ns.settings.position = {
				x = (x - left) / UIParent:GetWidth(),
				y = (y - bottom) / UIParent:GetHeight(),
			}
			ns.settings.size = { width = button:GetWidth(), height = button:GetHeight() }
		end)
	end
	if replyQueue[1] and replyQueue[1].isTest then replyQueue = {} end
	replyQueue[#replyQueue + 1] = { lines = lines, isTest = isTest, sender = sender }
	updateReplyButton()
	ns.PlayReplySound()
end

function ns.ShowTestReply(showQueue)
	if replyQueue[1] and not replyQueue[1].isTest then
		ns.Print("Finish or dismiss the queued guild replies before testing.")
		return
	end
	local age = ns.db.provider ~= "wowfah" and ns.db.showAge and ns.TSMScanAge()
	local line = "Test price reply: Copper Ore, 25 silver."
	if age then line = line .. " (" .. age .. ")" end
	showGuildReply({ line }, true, showQueue and "Sample requester 1" or nil)
	if showQueue then
		replyQueue[2] = { lines = { "Test price reply: Linen Cloth, 40 silver." }, isTest = true, sender = "Sample requester 2" }
		replyQueue[3] = { lines = { "Test price reply: Peacebloom, 1 gold." }, isTest = true, sender = "Sample requester 3" }
		updateReplyButton()
	end
	if age then ns.Print(age) end
end

function ns.HideTestReply()
	if replyQueue[1] and replyQueue[1].isTest then
		replyQueue = {}
		updateReplyButton()
	end
end


local privateTestUntil = 0

local function previewPrivate(text, fromClick)
	if #ns.ReadItems(text) == 0 then return end
	if fromClick then privateTestUntil = 0 end
	if not ns.CanAnswer(text) then
		ns.Print(ns.MissingPriceAddon() .. ".")
		return
	end
	ns.WhenLoaded(text, function()
		for _, line in ipairs(ns.BuildReply(text) or {}) do ns.Print(line) end
	end)
end

local function onItemClick(link)
	if GetTime() >= privateTestUntil or not IsShiftKeyDown() then return end
	if ns.Readable(link) and type(link) == "string" then previewPrivate(link, true) end
end

function ns.ArmPrivateTest()
	privateTestUntil = GetTime() + 60
	ns.Print("Private test ready for 60 seconds. Close settings and Shift-click an item.")
end

local function isPlayer(sender, guid)
	if not ns.Readable(guid) then return false end
	if guid and guid ~= "" then return guid == UnitGUID("player") end
	if not ns.Readable(sender) or type(sender) ~= "string" then return false end
	local name, surname = UnitName("player")
	if surname and surname ~= "" then name = name .. " " .. surname end
	return sender == name or (Ambiguate and Ambiguate(sender, "none") == name)
end

local function onChat(_, event, text, sender, _, _, _, flags, _, _, _, _, _, guid)
	local guild = event == "CHAT_MSG_GUILD"
	if guild then guildMessages = guildMessages + 1 end
	if not ns.Readable(text) or not ns.Readable(flags) then
		if guild then restricted = restricted + 1 end
		return
	end
	if type(text) ~= "string" or flags == "GM" or flags == "DEV" then return end
	if not text:find("?", 1, true) then return end
	local own = isPlayer(sender, guid)
	local test = ns.settings.testOwnChat
	local queue = guild and ns.CanReply() and (not own or ns.settings.promptOwn)
	if not queue and not (own and test) then return end
	-- Some links arrive without the color wrapper expected by ReadItems.
	if text:find("|Hitem:", 1, true) then
		text = text:gsub("()(|Hitem:%d+[^|]*|h.-|h)()", function(start, link, after)
			if text:sub(1, start - 1):find("|c[^|]*$") then return link end
			local reset = text:sub(after, after + 1) == "|r" and "" or "|r"
			return "|cffffffff" .. link .. reset
		end)
	end
	if guild and text:match("^%s*%?") and not text:find("|H", 1, true) then
		lastRequest = "A message starting with ? had no item link. Shift-click an item to link it."
	end
	if not hasTrigger(text) then return end
	-- Stock PriceCheckReply ignores self requests. Personal results never send chat.
	if not queue then
		previewPrivate(text)
		return
	end
	if #ns.ReadItems(text) == 0 then
		lastRequest = "Request had no recognized item or battle pet link."
		return
	end
	local shortName
	if ns.Readable(sender) and type(sender) == "string" then
		shortName = Ambiguate and Ambiguate(sender, "none") or sender
	end
	if not ns.CanAnswer(text) then
		lastRequest = ns.MissingPriceAddon() .. "."
		if own or not warnedNoAddon then
			warnedNoAddon = true
			ns.Print((shortName or "A guildmate") .. " asked for a price, but " .. lastRequest)
		end
		return
	end
	lastRequest = "Waiting for item details."
	ns.WhenLoaded(text, function()
		if not ns.CanReply() then
			lastRequest = "Guild replies became unavailable while loading the item."
			return
		end
		lastRequest = "Looking up prices."
		local lines = ns.BuildReply(text)
		if not lines then lastRequest = "No reply was generated." return end
		lastRequest = "Opening the Reply button."
		if own and test then
			for _, line in ipairs(lines) do ns.Print(line) end
		end
		showGuildReply(lines, false, shortName)
		lastRequest = "Last request reached the Reply button."
	end)
end

function ns.StartListening()
	local frame = CreateFrame("Frame")
	frame:RegisterEvent("CHAT_MSG_GUILD")
	for _, event in ipairs({
		"CHAT_MSG_SAY", "CHAT_MSG_YELL", "CHAT_MSG_CHANNEL", "CHAT_MSG_EMOTE", "CHAT_MSG_RAID_WARNING",
		"CHAT_MSG_WHISPER", "CHAT_MSG_OFFICER", "CHAT_MSG_PARTY", "CHAT_MSG_PARTY_LEADER",
		"CHAT_MSG_RAID", "CHAT_MSG_RAID_LEADER", "CHAT_MSG_INSTANCE_CHAT", "CHAT_MSG_INSTANCE_CHAT_LEADER",
	}) do
		pcall(frame.RegisterEvent, frame, event)
	end
	frame:SetScript("OnEvent", onChat)
	if HandleModifiedItemClick then hooksecurefunc("HandleModifiedItemClick", onItemClick) end
end
