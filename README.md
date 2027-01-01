<!-- written by export-translate. Delete this line to stop the export from replacing this file. -->
# ShaggyTranslate

English / Spanish / Portuguese chat translation for World of Warcraft 3.3.5a (Wrath of the Lich King), done entirely inside
the game. It also takes a guess at Orcish, Common and the other game languages your character does not speak.

Current version: 3.20

<img src="images/ShaggyTranslate.png" width="478" alt="ShaggyTranslate">

## What it does

- **Reading:** chat you receive in Spanish or Portuguese is printed translated under the original line.
- **Sending:** `/spanish`, `/portuguese` and `/english` translate what you type and post it to the channel you typed it in.
- **Portuguese comes as two phrasebooks:** Brazil (`/portuguese`, `/ptbr`) and Portugal (`/portugal`, `/ptpt`). Reading understands both.
- **Game languages:** a line in Orcish, Common, Darnassian ... gets a best reading, marked "a guess".
- Works in say, yell, party, raid, raid warning, battleground, guild, officer, whispers and numbered channels.
- With ShaggyMessenger or WIM (WoW Instant Messenger) installed, whisper translations also show in their windows, and the send commands work from them. Neither is needed.

| You type | Posted to chat |
|---|---|
| `/spanish need a tank for heroic` | necesito un tanque para heroico |
| `/spanish selling a new sword for 50g` | vendo una espada nueva por 50g |
| `/portuguese can you help me with this quest` | pode me ajudar com essa missão |
| `/portugal can you help me with this quest` | podes ajudar-me com esta missão |
| `/english busco grupo para icc 25` | I look for group for icc 25 |

| Someone says | You also see |
|---|---|
| estoy buscando una hermandad activa | `ST [Guild] Name (es): I am looking for an active guild` |
| gracias por el grupo, nos vemos | `ST [Party] Name (es): thank you for the group, see you` |
| vc precisa desse item? | `ST [Party] Name (pt): do you need that item?` |
| tás a gozar? | `ST [Whisper] Name (pt): are you kidding?` |

## Install

1. Download this repository (Code > Download ZIP) and unzip it.
2. Copy the `ShaggyTranslate` folder into `World of Warcraft\Interface\AddOns`.
3. Restart the game.

## Commands

| Command | What it does |
|---|---|
| `/spanish text` | Translates English to Spanish and posts it |
| `/portuguese text` or `/ptbr text` | Translates English to Portuguese as written in Brazil and posts it |
| `/portugal text` or `/ptpt text` | The same, as written in Portugal |
| `/english text` | Translates Spanish or Portuguese to English and posts it |
| `/st text` | Translates into "the other language" picked in the options |
| `/stsee text` | Shows what the other faction will see when you say this |
| `/stwords`, `/stsay word` | The made-up words of your language that read as real words to the other faction, and saying one |
| `/stlast` | The last game-language guess, word by word |
| `/stranslate` | Options: your language, the other language, which chats are translated, incoming translation and game-language guesses on or off |

After a send command, what you originally typed is shown to you under the posted line. Only you see it. A translated
whisper that does not arrive (the player is offline or ignoring you) says "not delivered" instead.

## How good is it

Rough on purpose. It is a rule-based phrasebook (word lists, whole phrases, chat shorthand and a few grammar
rules), not a real translator.

- Group-finding, trade and short everyday lines come out well.
- Long or unusual sentences come out closer to word by word.
- Words it does not know are left as they are.
- Incoming lines are skipped when it cannot tell the language or knows fewer than half the words.
- Spanish and Portuguese share many words; a line that could be either is read as "the other language" from the options.
- Spanish to Portuguese goes by way of English, so it is rougher.
- Game languages: the game swaps each word for a made-up one and many words share the same one, so the reading is a
  guess. Whole well-known lines come out right, single words about half the time.

To teach it words, add them to the lists at the top of `Shaggy_Phrasebook.lua` (`english=spanish;`) or
`Shaggy_Phrasebook_PT.lua` (`english=portuguese;`, or `english=brazil|portugal;` where the two countries differ).

## Credits and license

Written by Shaggy. One of the Shaggy addons; it works on its own. See `LICENSE` for the license.
The made-up words of the game languages are the game's own word lists (Blizzard Entertainment).
The window's look uses art from DiabolicUI (MIT license, in the addon's `skin` folder). See `CREDITS.md` in the addon folder.
WIM (WoW Instant Messenger) is by Pazza and is not included.
