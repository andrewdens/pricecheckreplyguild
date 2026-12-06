# PriceCheck Reply – Guild

A World of Warcraft add-on that adds a movable guild-reply button to [PriceCheck Reply](https://github.com/Archydude/PriceCheckReply).

## Installation

1. Install **PriceCheck Reply** and keep it enabled.
2. Install **TradeSkillMaster** or **Auctionator** for price data.
3. Download this repository and extract it as `PriceCheckReplyGuild`.
4. Place the folder in `Interface/AddOns/PriceCheckReplyGuild` and enable **PriceCheck Reply – Guild** in WoW.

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

## Commands

| Command | Action |
| --- | --- |
| `/pcrguild test [item link]` | Preview a real price reply privately |
| `/pcrguild test say` | Arm a private test using `/say ?pc [item link]` |
| `/pcrguild test` | Show a sample reply |
| `/pcrguild test queue` | Show a three-request queue |
| `/pcrguild test hide` | Hide the test reply |
| `/pcrguild sound` | Show the current reply sound and choices |
| `/pcrguild sound preview` | Preview the current reply sound |
| `/pcrguild sound [name]` | Preview a sound without changing it |
| `/pcrguild sound [name]` | Save a reply sound |
| `/pcrguild` | Show basic testing help |

Available sound choices are **Whisper**, **Map ping**, **Ready check**, **Raid warning**, and **Off**.

## License

This project is available under the [MIT License](LICENSE).
