# PriceCheck Reply – Guild

A World of Warcraft add-on that answers guild price checks. Use the movable **Reply** button to post prices in guild chat.

## Installation

1. Install [PriceCheck Reply](https://github.com/Archydude/PriceCheckReply) and keep it enabled. The Guild add-on uses its pricing preferences.
2. Install **TradeSkillMaster** or **Auctionator** as a price source.
3. Download this repository as a ZIP and extract it. Rename the extracted folder to `PriceCheckReplyGuild` and place it in your client's `Interface/AddOns` folder. The file should be at `Interface/AddOns/PriceCheckReplyGuild/PriceCheckReplyGuild.toc`.
4. Enable **PriceCheck Reply – Guild** in WoW.

## Using the Reply button

Click **Reply** once per line. If your client blocks direct guild sending, shift-click **Reply** to fill the guild chat box, then press Enter to send.

When multiple replies are ready, **Reply (3)** means three requests are queued, including the one shown in the tooltip. Finish each request's lines or click the **×** to skip that request and move to the next one.

The Guild add-on turns off the main add-on's automatic guild replies when it loads. Hover over **Reply** to preview the next line. Right-drag to move the button, or Shift-right-drag to resize it. Its size and position are saved.

## Guild settings

Open **Settings → AddOns → PriceCheck Reply** and scroll to **Guild replies**. Choose a sound or **Off**, preview the alert, show or clear sample replies, or enable a one-time Say test.

## Requesting a price

In guild chat, type `?pc` followed by an item link, such as `?pc [Copper Ore]`. You can also put `?` immediately before the item link. Shift-click the item to insert its link.

To test a real item, click **Enable once** under **Test a price in Say**, then send `/say ?pc [item link]`. Nearby players can see your request. Only you see the price reply.

If TSM realm data age is missing, run `powershell -NoProfile -ExecutionPolicy Bypass -File .\Refresh-TSMRealmData.ps1` from the guild add-on folder. This reads TSM AppHelper's realm timestamps and writes a separate `PriceCheckReplyGuild_TSMData` add-on. Restart WoW after the first import. To use a newer TSM Desktop App snapshot, run the importer again and `/reload`.

The default alert is Whisper and uses the Master audio channel. Click **Show reply** or **Show queue** to try one or three sample requests. Sample replies print only in your chat. Click **Hide samples** to clear them.

## License

[MIT](LICENSE)
