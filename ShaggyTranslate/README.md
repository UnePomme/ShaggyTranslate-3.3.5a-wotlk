# ShaggyTranslate 3.20

English / Spanish / Portuguese chat translation done entirely inside the game: chat in the other languages is shown
translated, and `/spanish`, `/portuguese` and `/english` translate what you type (also in a WIM or ShaggyMessenger
whisper window, where translations of whispers appear under the lines they belong to). Options with `/stranslate`.

## Portuguese: two phrasebooks

Portuguese is written differently in Brazil and in Portugal, so there is a phrasebook for each:

- `/portuguese` or `/ptbr` (also `/brazilian`): Brazil. "você" with the he / she forms, "me ajuda", "estou fazendo",
  and Brazilian words (tela, time, ônibus, legal, valeu).
- `/portugal` or `/ptpt`: Portugal. "tu" with its own forms, "ajuda-me", "estou a fazer", "o meu grupo", and the
  words used there (ecrã, equipa, autocarro, fixe, obrigado).

Reading is the same for both: a line in Portuguese is understood whichever country it comes from, chat shorthand
included (vc, blz, vlw, tmj, kkkk, tás, bué). Spanish and Portuguese share many words; a line that could be either
is read as the one picked as "The other language" in the options, which is also the language `/st` writes in.
Spanish to Portuguese and back goes by way of English, so it is rougher than the rest.

Part of the Shaggy addons for World of Warcraft 3.3.5a (Wrath of the Lich King). Each one works on its
own and they work together when installed side by side. Written by Shaggy.

If the ShaggyAIO pack is installed with its own ShaggyTranslate module switched on, this copy switches itself off (and says so
once in chat at login). Switch the module off in Shaggy_Hub to use this one; its settings and data are brought over
the first time it runs.

## The game's own languages (Orcish, Common, Darnassian ...)

When someone speaks a language your character does not know, the game swaps every word for a made-up word of the
same length. ShaggyTranslate knows those made-up words and prints its best reading under the line, marked
"a guess". It is a guess and no more: many real words turn into the same made-up word, so whole well-known
lines ("looking for group", "thank you") come out right, single words about half the time, and a word it is
unsure of is marked with "?". Switch it off in the options (`/stranslate`).

- `/stsee <text>`: what the other side will see when you say this, and what ShaggyTranslate would read back.
- `/stwords`: the made-up words of the language you speak that read as real words to the other side.
- `/stsay <word>`: says one of those words.
- `/stlast`: the last line it guessed at, word by word.

The game decides what the other side sees, so you can only "write" to the other side with the words `/stwords`
lists. Punctuation and numbers pass through as they are.

## What changed in 3.20

- Portuguese, gone through as whole conversations in both directions (meeting someone, making a group, a dungeon
  run, loot, trading, saying goodbye). Reading: questions come out as questions ("tá pronto?" = "are you ready?",
  "vc precisa desse item?" = "do you need that item?", "alguém sabe ...?" = "does anyone know ...?"), orders
  ("me adiciona" = "add me"), "qual seu nível", "vou te convidar", "faz dois anos", "tem ..." = "there is ...", and
  more everyday phrases from both countries. Writing: "i have played", "you will be fine", "is this your ...",
  "thanks for waiting", "paladin tank", days and times ("at night", "on friday"), loot and raid-mark words.
- Spanish gets the same writing fixes where they apply.

## What changed in 3.19

- A translated whisper that does not arrive (the player is offline or ignoring you) now says "not delivered"; the note
  with what you typed is only shown once the whisper has really gone out.
- "how about now", "how about ...", "what about you".

## What changed in 3.18

- Writing, all three languages: a line that opens with "testing ...", "working on ..." is "I am testing ..."; "the addon
  I am working on" keeps its "that" (em que / en que); "how does this sound", "does that work"; "test out", "try out",
  "work on", "find out".

## What changed in 3.17

- The two Portuguese phrasebooks above, and "The other language" in the options.

## What changed in 3.16

- The game-language reader above.
- Spanish: orders with a pronoun get their accent (espérame, sígueme, dámelo); "stop attacking" = "deja de
  atacar" and back; "has no mana" = "no tiene maná"; "one more dps" = "un dps más"; questions that open with a
  question word read in English order ("what level are you", "how much gold do you want", "why don't you
  come"); "my bags are full"; "I sell it to you"; "we are going to die" against "let's go"; more everyday
  phrases and chat words.
