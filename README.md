# PriceCheck Reply – Guild

A World of Warcraft add-on that adds a movable guild-reply button to [PriceCheck Reply](https://github.com/Archydude/PriceCheckReply).

## Installation

1. Install **PriceCheck Reply** and keep it enabled.
2. Install **TradeSkillMaster**, **Auctionator**, or **WoWFAH Ledger** with Sync for price data.
3. Download this repository and extract it as `densfix - PriceCheck Reply Guild`.
4. Place the folder in `Interface/AddOns/densfix - PriceCheck Reply Guild` and enable **densfix - PriceCheck Reply Guild** in WoW.

## Requesting a Price

In guild chat, enter `?pc` followed by an item link:

```text
?pc [Copper Ore]
```

You can also place `?` directly before an item link:

```text
?[Copper Ore]
```

Shift-click an item to insert its link.

## Reply Button

When a guild request is detected, the **Reply** button appears.

- Click to send the next reply line.
- Shift-click to fill the guild chat box instead, then press Enter to send.
- Hover to preview the next line.
- Right-drag to move the button.
- Shift-right-drag to resize it.

Multiple requests are queued, for example **Reply (3)**. The `×` beside the button dismisses the current request.

## WoWFAH prices

Keep the original PriceCheck Reply installed and enabled. The densfix companion handles guild requests and your own lookups. Other players' non-guild requests use the original addon's price sources and permissions.

Select **Automatic** under **Price addon** to try WoWFAH first, then TSM and Auctionator. To use just WoWFAH, check **WoWFAH only for guild and personal lookups** under **WoWFAH Sync**. With **Askers can pick the price addon** enabled, use `?pc wowfah [Copper Ore]` for one lookup. The companion skips snapshots older than 36 hours or for a known different auction house. WoWFAH does not price battle pets.

Choose **Lowest auction right now** under **Also say** to include the lowest listing from the same WoWFAH snapshot. **Say how many sell per day** adds estimated sales for your auction house. The optional region sale rate still requires TSM.

### Checking synced prices with the Guild companion

Keep WoWFAH Sync running. Ledger loads the downloaded price file at login or when the UI reloads. In **Settings → AddOns → PriceCheck Reply → WoWFAH Sync**, click **Check status** to print the loaded price age and auction house in chat. **Reload UI** reloads the entire interface and reads the latest file already on disk. It does not request a download.

## Guild Settings

Open **Settings → AddOns → PriceCheck Reply** and scroll to **Guild replies**.

- Choose **Whisper** (the default), **Map ping**, **Ready check**, **Raid warning**, or **Off**. Click **Preview** to hear the selected sound on the Master channel.
- Click **Show reply** for one sample request or **Show queue** for three. Sample replies appear only in your chat. Click **Hide samples** to clear them.
- Whisper yourself `?pc [item link]` or `?[item link]` for a private lookup. Your own requests in guild, officer, party, raid and instance chats also print locally, even with **Answer price requests** switched off. When guild replies are enabled, your own guild requests also queue a manual Reply button.
- To check an item without sending a message, click **Test privately**, close settings and Shift-click an item in your bags within 60 seconds.

## License

This project is available under the [MIT License](LICENSE).
