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

Open **Settings → AddOns → PriceCheck Reply** and scroll to **Densfix - guild and personal prices**. In **Guild and personal price addon**, choose **Automatic (WoWFAH first)** to try WoWFAH, TSM and Auctionator in order, or select one provider. With **Askers can pick the price addon** enabled, use `?pc wowfah [Copper Ore]` for one lookup. The companion skips snapshots older than 36 hours or for a known different auction house. WoWFAH does not price battle pets.

The same section has separate switches for the WoWFAH lowest listing, daily sales and snapshot age. The companion starts with your previous display preferences and saves subsequent changes separately. The optional region sale rate still requires TSM.

### Checking synced prices with the Guild companion

Keep WoWFAH Sync running. Ledger loads the downloaded price file at login or when the UI reloads. In **Settings → AddOns → PriceCheck Reply → WoWFAH Sync**, click **Check status** to print the loaded price age and auction house in chat. **Reload UI** reloads the entire interface and reads the latest file already on disk. It does not request a download.

## Guild Settings

Open **Settings → AddOns → PriceCheck Reply** and scroll to **Guild replies**.

- Choose **Whisper** (the default), **Map ping**, **Ready check**, **Raid warning**, or **Off**. Click **Preview** to hear the selected sound on the Master channel.
- Click **Show reply** for one sample request or **Show queue** for three. Sample replies appear only in your chat. Click **Hide samples** to clear them.
- **Test my requests in any chat** is on by default. It shows private results for your own `?pc [item link]` and `?[item link]` requests in self-whispers and shared chats, even with automatic replies off. Others can see requests you send in shared chats. **Show Reply for my guild requests** controls the manual button separately.
- To check an item without sending a message, click **Test privately**, close settings and Shift-click an item in your bags within 60 seconds.

## License

This project is available under the [MIT License](LICENSE).
