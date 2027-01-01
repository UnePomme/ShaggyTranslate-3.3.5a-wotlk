<!-- written by export-translate. Delete this line to stop the export from replacing this file. -->
# ShaggyTranslate

English / Spanish chat translation for World of Warcraft 3.3.5a (Wrath of the Lich King), done entirely inside the game.

Current version: 3.15

<img src="images/ShaggyTranslate.png" width="478" alt="ShaggyTranslate">

## What it does

- **Reading:** chat you receive in the other language is printed translated under the original line.
- **Sending:** `/spanish` and `/english` translate what you type and post it to the channel you typed it in.
- Works in say, yell, party, raid, raid warning, battleground, guild, officer, whispers and numbered channels.
- With ShaggyMessenger or WIM (WoW Instant Messenger) installed, whisper translations also show in their windows, and the send commands work from them. Neither is needed.

| You type | Posted to chat |
|---|---|
| `/spanish need a tank for heroic` | necesito un tanque para heroico |
| `/spanish selling a new sword for 50g` | vendo una espada nueva por 50g |
| `/english busco grupo para icc 25` | I look for group for icc 25 |

| Someone says | You also see |
|---|---|
| estoy buscando una hermandad activa | `ST [Guild] Name (es): I am looking for an active guild` |
| gracias por el grupo, nos vemos | `ST [Party] Name (es): thank you for the group, see you` |

## Install

1. Download this repository (Code > Download ZIP) and unzip it.
2. Copy the `ShaggyTranslate` folder into `World of Warcraft\Interface\AddOns`.
3. Restart the game.

## Commands

| Command | What it does |
|---|---|
| `/spanish text` | Translates English to Spanish and posts it |
| `/english text` | Translates Spanish to English and posts it |
| `/st text` | Translates into the language that is not yours |
| `/stranslate` | Options: your language, which chats are translated, incoming translation on or off |

After a send command, what you originally typed is shown to you under the posted line. Only you see it.

## How good is it

Rough on purpose. It is a rule-based phrasebook (word lists, whole phrases, chat shorthand and a few grammar
rules), not a real translator.

- Group-finding, trade and short everyday lines come out well.
- Long or unusual sentences come out closer to word by word.
- Words it does not know are left as they are.
- Incoming lines are skipped when it cannot tell the language or knows fewer than half the words.

To teach it words, add them to the lists at the top of `Shaggy_Phrasebook.lua` (`english=spanish;`).

## Credits and license

Written by Shaggy. One of the Shaggy addons; it works on its own. See `LICENSE` for the license.
The window's look uses art from DiabolicUI (MIT license, in the addon's `skin` folder). See `CREDITS.md` in the addon folder.
WIM (WoW Instant Messenger) is by Pazza and is not included.
