local _, ns = ...
local floor, format = math.floor, string.format

-- Ledger's SitePrice is private, so read
-- the Sync snapshot using the same 36-hour and auction-house checks.
local function matchesHouse(house)
	if not house or house == "" then return true end
	local regions = { "US", "KR", "EU", "TW", "CN" }
	local region = GetCurrentRegion and regions[GetCurrentRegion()]
	local faction = UnitFactionGroup and UnitFactionGroup("player")
	local rules = Enum and Enum.GameRule
	local active = C_GameRules and C_GameRules.IsGameRuleActive
	if not region or not faction or faction == "Neutral" or not active or not rules
		or not rules.PvPRuleset or not rules.RPRuleset then return true end
	local pvp, rp = active(rules.PvPRuleset), active(rules.RPRuleset)
	if pvp == nil or rp == nil then return true end
	local mode = pvp and (rp and "RP-PvP" or "PvP") or (rp and "RP" or "Normal")
	local prefix = region .. " " .. mode .. " "
	return house == prefix .. faction or house == prefix .. "Blackwater"
end

function ns.WoWFAHAvailable()
	local data = WowfahPrices
	if type(data) ~= "table" or type(data.p) ~= "table" or not next(data.p)
		or type(data.at) ~= "number" or time() - data.at > 36 * 3600 then return false end
	local ok, matches = pcall(matchesHouse, data.house)
	return ok and matches
end

function ns.WoWFAHPrice(link, kind)
	if kind ~= "item" or not ns.WoWFAHAvailable() then return end
	local data = WowfahPrices
	local row = data.p[tonumber(link:match("|Hitem:(%d+)"))]
	local price = type(row) == "table" and row[1] or row
	if type(price) ~= "number" or price <= 0 then return end
	local age = math.max(0, time() - data.at)
	local updated = age < 3600 and format("updated %d min ago", floor(age / 60))
		or format("updated %dh ago", floor(age / 3600))
	-- Ledger rows contain market, lowest listing, daily volume and last week's market.
	-- Older snapshots only store the market price.
	return price, "WoWFAH market", updated, type(row) == "table" and row or false
end
