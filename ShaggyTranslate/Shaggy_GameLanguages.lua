-- ShaggyTranslate (standalone): when the ShaggyAIO pack is loaded with its own ShaggyTranslate module switched on, this copy
-- stays off (switch that module off in Shaggy_Hub to use this one)
if Shaggy_ModuleIsOn and Shaggy_ModuleIsOn("Translate") then return end
--[[
	ShaggyTranslate, the game's own languages (new code by Shaggy): Orcish, Common, Darnassian and the rest.

	What the game does with a line said in a language you do not speak: every word is swapped for a made-up word of
	that language with as many letters, picked by a sum worked out from the word's letters. "lol" said in Orcish is
	always shown as "kek", and so are a good many other three-letter words: Orcish has twelve made-up words of three
	letters for all the three-letter words there are. So what was said cannot be got back for certain. What can be
	done, and is done here:

	  Reading   every made-up word says how long the real word was and which of a dozen or so groups it is in. Of
	            the words the phrasebook knows, the likeliest one of that group is taken, and whole lines and turns of
	            phrase people often say ("follow me", "thank you", "need help?") are known as a whole. The result is a
	            guess and is marked as one; a word it is unsure of gets a "?".
	  Writing   the other side only ever sees made-up words of YOUR language, whatever you type. A few of those happen
	            to be real words ("no", "ha", "me", "kek" for lol). /stsay sends words that will be shown as the ones
	            you ask for; /stwords lists what your language has; /stsee shows what a line will look like to them,
	            and what somebody with ShaggyTranslate will read out of it.

	The made-up words are the game's (LanguageWords.dbc), in the order the game has them: the order is what the
	sum picks from. The sum is the one the game's engine uses for its name tables (known from the open server
	projects; checked against "lol" being "kek" in Orcish and "bur" in Common).
	  ShaggyGameLanguages.Read(text)            ->  language, guess, sure (or nil: not a language it knows)
	  ShaggyGameLanguages.Scramble(text, lang)  ->  what those who do not speak it see
]]
local GL = {}
ShaggyGameLanguages = GL

-- the languages players speak (by their English names), each with its made-up words in the game's order
local WORDS = {
	Orcish = "A N G O L Ha Ko No Mu Ag Ka Gi Il Lok Tar Kaz Ruk Kek Mog Zug Gul Nuk Aaz Kil Ogg Rega Nogu Tago Uruk Kagg Zaga Grom Ogar Gesh Thok Dogg Maka Regas Nogah Kazum Magan No'bu Golar Throm Zugas Re'ka No'ku Maza Ro'th Thrakk Revash Nakazz Moguna No'gor Goth'a Raznos Ogerin Gezzno Thukad Makogg Aaz'no Lok'Tar Gul'rok Kazreth Tov'osh Zil'Nok Rath'is Kil'azi Throm'ka Osh'Kava Gul'nath Kog'zela Ragath'a Zuggossh Moth'aga Tov'nokaz Osh'kazil No'throma Gesh'nuka Lok'mogul Lok'bolar Ruk'ka'ha Regasnogah Kazum'nobu Throm'bola Gesh'zugas Maza'rotha Ogerin'naz Thrakk'reva Kaz'goth'no No'gor'goth Kil'azi'aga Zug-zug'ama Maza'thrakk Lokando'nash Ul'gammathar Khaz'rogg'ahn Moth'kazoroth Golgonnashar Dalggo'mazah",
	Darnassian = "A N I O E D Da Lo An Ni Al Do Ri Su No Ano Dur Tal Nei Ash Dor Anu Fal Tur Ala Nor Osa Alah Andu Dath Mush Shar Thus Fulo Aman Diel Dieb Rini Anar Talah Adore Ishnu Bandu Balah Fandu Thera Turus Shari Shano Terro Eburi Dorini Shando Ethala Falla Belore Do'rah Neph'o Asto're Man'ar Ishura U'phol T'as'e Anoduna Alah'ni Dor'Ano Al'shar Mush'al Aman'ni Shan're Mandalas Eraburis Dorithur Dal'dieb Thoribas D'ana'no Il'amare Neph'anis Dune'adah Banthalos Fala'andu Dath'anar Shari'fal Thori'dal Thero'shan Isera'duna Ash'therod Dorados'no Shar'adore U'phol'belore Fandu'talah Dor'ana'badu Thoribas'no'thera Turus'il'amare Shari'adune T'ase'mushal Shindu'falla'na Ando'meth'derador Anu'dorannador Anu'dorinni'talah Esh'thero'mannash Asto're'dunadah",
	Taurahe = "A Wa Ish Shne Porah Abalo Tatanka Kichalo Awaihilo N Tu Zhi A'ke A'iah Washte Hetawa Pikialo Ovaktalo I Te Uku Hale Yakee Lakota Ichnee Towateke Akiticha O Ni Awa Mani Tanka Pawene Owakeri Tihikea Ishnelo E Po Kee Eche Ti'ha Washte Sechalo Shtumani Shteawa Ta Alo Shte Towa Pawni Owachi Owatanka Porahalo Ne Rah Halo Shush Sho'wa O'ba'chi Shtealo Orahpajo Ki Owa Isha Ahmen Aloaki Neahok Ba Aki Awak Anohe Nokee Taisha Lo Paw Nahe Kashu Poalo Lomani No Ich Tawa Awak Ishte Nitawa Chi Balo A'hok Nechi Washte Ishne'alo Awakeekielo Ishne'awahalo Echeyakee Lakota'mani Ishamuhale Ishnialo Ichnee'awa Neashushahmen Tatahalo Aloaki'shne Awaka'nahe Haloyakee Shteowachi Ishne'alo'porah Tawaporah Shtumanialo Awakeeahmenalo",
	Dwarvish = "We Gar Gear Mitta Mogoth Geardum Gefrunon Mund-helm Nagga-roth Thros-am-Kha Scyld-modor-ok Lo Dum Kost Angor Modoss Haldren Misfaran Ke Kha Khaz Thros Haldir Thorneb Khazrega Angor-dum Thros-gare Azgol-haman Gol'gethrunon Zu Dun Modr Gimil Haldji Godkend Thulmane Ok Mos Guma Havar Rugosh Kost-um Mogodune Kost-Guma Gar-Mogoth Guma-syddan Gimil-thumane Um Eft Hine Havas Syddan Zu-Modr Azregahn Ta Red Helm Goten Drugan Ganrokh Khaz-dum Khaz-rand Angor-Magi Dun-haldren Haldren-Lo-Modoss A Am Hor Rand Modor Skolde Mok-kha Moth-tur Go Ahz Gosh Modan Farode Dun-fel Golganar Midd-Havas Ahz-Dagum Robush-mogan Haldji-drugan Ga Mok Rune Algaz Bergum Havagun Gor Hoga Dagum Modgud Ok-Hoga Arad-Khaz Hoga-Modan Ge'ar-anvil Gosh-algaz-dun Ruk Thon Scyld Robush Loch Weard Grum-mana Grum Frean Hrim Skalf Gor-skalf Kaelsag",
	Common = "A Lo Vil Nuff Wirsh Ruftos Novaedi Thorniss Gloinador Vastrungen Wershaesire Nevrenrothas E Ne Bor Thor Novas Aesire Lithtos Ruftvess Veldbarad I Ve Ras Ruff Regen Rothas Ewiddan Aldonoth Gothalgos Falhedring Thorlithtos Forthasador O Ru Gol Odes Gloin Nevren Forthis Endirvis Udenmajis U An Nud Noth Tiras Rogesh Faergas Landowar Danagarde Cynewalden Vassildador Mandosdaegil Y Ti Far Ador Barad Skilde Sturume Hamerung Vandarwos Me Wos Dana Garde Vandar Vassild Cynegold Firalaine Dyrstigost Agolandovis Waldirskilde Lu Mod Vrum Majis Valesh Nostyec Methrine Aetwinter Re Ver Veld Ergin Engoth Andovis Lordaere Eloderung Aelgestron Bornevalesh Adorstaerume Se Ash Vohl Nagan Aziris Koshvel Regenthor Va Lon Lars Algos Mandos Nandige Danavandar Farlandowar Golveldbarad Ko Bur Goth Eynes Goibon Kaelsig Hir Agol Borne Danieb Uden Melka Daegil Waldir Ealdor",
	Thalassian = "A N I O E D Da Lo An Ni Al Do Ri Su No Ano Dur Tal Nei Ash Dor Anu Fal Tur Ala Nor Osa Alah Andu Dath Mush Shar Thus Fulo Aman Diel Dieb Rini Anar Talah Adore Ishnu Bandu Balah Fandu Thera Turus Shari Shano Terro Eburi Dorini Shando Ethala Fallah Belore Do'rah Neph'o Asto're Man'ar Ishura U'phol T'as'e Anoduna Alah'ni Dor'Ano Al'shar Mush'al Aman'ni Shan're Mandalas Eraburis Dorithur Dal'dieb Thoribas D'ana'no Il'amare Neph'anis Dune'adah Banthalos Fala'andu Dath'anar Shari'fal Thori'dal Thero'shan Isera'duna Ash'therod Dorados'no Shar'adore U'phol'belore Fandu'talah Dor'ana'badu Thoribas'no'thera Turus'il'amare Shari'adune T'ase'mushal Shindu'fallah'na Ando'meth'derador Anu'dorannador Anu'dorinni'talah Esh'thero'mannash Asto're'dunadah",
	Gnomish = "A E I O D C G T F We Lo Ke So Ok Um Ti Am Ga Va Mor Fez Zah Dun Mos Nid Rod Her Bur Gar Mik Giz Gal Gear Cost Kahs Riff Buma Hine Helm Rand Gosh Rune Huge Dani Lock Grum Mitta Angor Thros Nagin Haven Havis Goten Modor Modan Algos Dagem Tiras Weird Frend Gizber Protos Haldir Shermt Rugosh Helmok Drugan Dumssi Ferdosr Bergrim Mergud Revosh Danieb Waldor Geardum Haidren Thorneb Godling Costirm Botlikin Ganrokh Sturome Noxtyec Havagun Bolthelm Scrutin Gefrunon Misfaran Kahzregi Thulmane Godunmug Azregorn Kahsgear Aldanoth Dimligar Elodergim Nandiger Landivar Methrine Vustrangin Naggirath Falhadrink Throsigear Sihnvulden Nockhavis Dyrstagist Elodmodor Alegaskron Grumgizr Danavandar Mikthros Mundgizber Angordame Ferdosmodan Mosgodunan Ahzodaugum Algosgoten Haldjinagin Frendgalva Gizbarlodun Thrunon'gol Lockrevoshi Naginbumat Helmokheram Robuswaldir Kahzhaldren Thumanerand Skalfgizgar",
	Troll = "A O H J U E M N S Fi Im Yu Wi Ju Di Fu Ir So Is Noh Mek Weh Wha Deh Han Dim Fus Sca Tor Yudo Cyaa Worl Riva Iyaz Ting T'ief Duti Skam Wi'mek Fidong Siame Wassa Difus Caang Deh'yo Nehjo Ackee Atuad Iman Saakes Icense Lok'dim Smadda Honnah Italaf Quashi Bwoyar Reespek Stoosh Tanponi Craaweh Whutless Uptfeel Rivasuf Chakari Yahsoda Ziondeh Flimeff Yuutee Ginnalka Zutopong Godehsi Wehnehjo Oondasta Yeyewata Or'manley Machette Fus'obeah Nyamanpo",
	Gutterspeak = "A E I O U Y Lo Ne Ve Ru An Ti Me Lu Re Se Va Ko Vil Bor Ras Gol Nud Far Wos Mod Ver Ash Lon Bur Hir Nuff Thor Ruff Odes Noth Ador Dana Vrum Veld Vohl Lars Goth Agol Uden Wirsh Novas Regen Gloin Tiras Barad Garde Majis Ergin Nagan Algos Eynes Borne Melka Ruftos Aesire Rothas Nevren Rogesh Skilde Vandar Valesh Engoth Aziris Mandos Goibon Danieb Daegil Waldir Ealdor Novaedi Lithtos Ewiddan Forthis Faergas Sturume Vassild Nostyec Andovis Koshvel Nandige Kaelsig Thorniss Ruftvess Aldonoth Endirvis Landowar Hamerung Cynegold Methrine Lordaere Gloinador Veldbarad Gothalgos Udenmajis Danagarde Vandarwos Firalaine Aetwinter Eloderung Regenthor Vastrungen Falhedring Cynewalden Dyrstigost Aelgestron Danavandar Wershaesire Thorlithtos Vassildador Agolandovis Bornevalesh Farlandowar Nevrenrothas Forthasador Mandosdaegil Waldirskilde Adorstaerume Golveldbarad",
	Draenei = "A E I O U Y G X Il No Az Te Ur Za Ze Re Ul Me Xi Tor Gul Lok Asj Kar Lek Daz Maz Ril Ruk Laz Shi Zar Ashj Alar Orah Amir Aman Ante Kiel Maez Maev Veni Raka Zila Zenn Parn Rikk Melar Rakir Tiros Modas Belan Zekul Soran Gular Enkil Adare Golad Buras Nagas Revos Refir Kamil Rethul Rakkan Rakkas Tichar Mannor Archim Azgala Karkun Revola Mishun Arakal Kazile Thorje Belaros Tiriosh Faramos Danashj Amanare Faralos Kieldaz Karaman Gulamir Toralar Rethule Zennshi Maladath Kirasath Romathis Theramas Azrathud Mordanas Amanalar Ashjraka Azgalada Rukadare Sorankar Enkilzar Naztheros Zilthuras Kanrethad Matheredor Ticharamir Melarorah Arakalada Soranaman Nagasraka Belankar Pathrebosh Benthadoom Amanemodas Teamanare Enkilgular Burasadare Melamagas Zennrakkan Ashjrethul Zekulrakkas Archimtiros Mannorgulan Mishunadare Zennshinagas Ashjrakamas Kamilgolad",
}
local ORDER = { "Common", "Orcish", "Darnassian", "Dwarvish", "Gnomish", "Draenei", "Taurahe", "Troll", "Gutterspeak", "Thalassian" }
-- made-up words that are, or read as, real ones: what /stwords shows first
local REAL = {
	Common = "a i u me lo re an ko far ash mod nuff ruff goth thor regen borne",
	Orcish = "a no ha ko kek mog zug lok'tar throm'ka dogg",
	Gutterspeak = "a i u me lo re an ko far ash mod nuff ruff goth thor",
}

-- the words people say most to the other side, the commonest first (the phrasebook's other words come after these)
local COMMON = [[
you i me the to a is it u and are my this that for do what no yes in on of can not im have want need help here with
your ok lol we be so but how go come just where why who please thanks thank hi hello hey follow kill quest group
there was will if or at all one get got know like good now up out dont can't cant me? he she they them him her us
from by an as did does am i'm it's its that's too very much more some any then when back off down over again
sorry wait stop friend friendly attack fight fun nice luck bye later see invite level mount horde alliance dungeon
healer tank heal dps gold sell buy trade yeah nope okay haha hehe noob gg ty np omg wtf lmao rofl kek plz pls thx brb
afk dead die died ress rez run mob boss elite rare loot mine yours give take let make say tell look think time
first last next only still also well right left way day night new old big little long great bad better best
love hate hard easy fast slow high low full done ready sure maybe never always nothing something anything
everyone anyone someone nobody people man guy guys dude bro mate pvp flag camp camping gank ganking spawn corpse
city guard vendor repair bank mail auction hunter mage priest rogue warrior paladin druid shaman warlock dk
duel truce peace war enemy together team join leave stay away near far inside outside behind front
two three four five ten many few both other another same different really pretty kind little bit
here's what's who's let's you're we're they're i'll you'll won't didn't doesn't isn't aren't wasn't
going coming doing looking waiting trying killing helping farming questing leveling fighting running
was were had has been being would could should must may might shall
cool awesome lucky unlucky funny crazy strong weak rich poor safe dead alive
play game server guild raid party name class race talk speak understand language english spanish
money item gear weapon sword armor potion food water drink bag key door chest herb ore fish
north south east west road cave camp town village flight path boat zeppelin portal summon
]]
-- what people often say as a whole, the commonest first. Two words only count when they are the whole line.
local PHRASES = [[
follow me; thank you; thanks; hello; hi there; how are you; need help; do you need help; can you help me; help me;
i need help; come here; come with me; wait for me; wait here; go away; leave me alone; stop killing me; stop it;
dont attack; dont attack me; i am friendly; im friendly; friendly; peace; truce; no fight; dont kill me;
want to group; want to duel; lets duel; good fight; nice fight; good duel; well played; good game; good luck;
have fun; good luck have fun; see you; see you later; bye bye; good bye; take care; nice mount; nice gear;
nice to meet you; what level are you; what are you doing; where are you going; where is it; what is that;
this is my mob; that was mine; it is mine; your turn; my turn; you first; after you; let me kill it;
let me kill this; i will help you; i will help; thank you very much; thanks a lot; thanks for the help;
thanks for helping; no problem; you are welcome; youre welcome; sorry about that; im sorry; my bad; it is ok;
are you ok; i am ok; are you alliance; are you horde; can you understand me; do you understand; i dont understand;
do you speak english; do you speak spanish; help me kill this; help me with this quest; can you help me with this quest;
i need this for a quest; do you need this; do you need it; kill it; kill him; kill them; dont do that; do it;
lets go; lets kill it; lets kill them together; lets work together; stay here; stay with me; stay back;
look out; watch out; run away; behind you; over here; over there; this way; that way; not that way;
one more time; one more; again please; again; not now; not yet; maybe later; right now; wait a second; one second;
one moment; be right back; i am back; i have to go; i must go; got to go; see you next time;
happy new year; merry christmas; happy birthday; good morning; good night; good evening;
i love you; i hate you; you are funny; you are nice; you are good; you are bad; you are dead;
please stop; please help; please wait; please leave; please dont; yes please; no thanks; no thank you;
what do you want; what do you need; what is your name; my name is; who are you; why did you do that; why;
how much; how many; too much; not enough; i dont know; i know; i think so; i dont think so; of course; for sure
]]

-- ------------------------------------------------------------------------------------------------
-- the sum the game works out of a word (letters as capitals), in 32 bits
-- ------------------------------------------------------------------------------------------------
local T = { [0] = 0x486E26EE, 0xDCAA16B3, 0xE1918EEF, 0x202DAFDB, 0x341C7DC7, 0x1C365303, 0x40EF2D37, 0x65FD5E49,
	0xD6057177, 0x904ECE93, 0x1C38024F, 0x98FD323B, 0xE3061AE7, 0xA39B0FA1, 0x9797F25F, 0xE4444563 }
local M = 4294967296
local bxor = bit.bxor
local function Sum(word)
	local seed, shift = 0x7FED7FED, 0xEEEEEEEE
	for i = 1, #word do
		local c = word:byte(i)
		if c == 47 then c = 92 elseif c >= 97 and c <= 122 then c = c - 32 end
		local lo = c % 16
		seed = bxor((T[(c - lo) / 16] - T[lo]) % M, (shift + seed) % M) % M
		shift = (c + seed + 33 * shift + 3) % M
	end
	return seed == 0 and 1 or seed
end
GL.Sum = Sum

-- ------------------------------------------------------------------------------------------------
-- the tables of a language, made when first asked for
-- ------------------------------------------------------------------------------------------------
local LANG = {}          -- name -> { byLen = { [letters] = { words } }, place = { word = { letters, which } } }
local function Language(name)
	local l = LANG[name]
	if l or not WORDS[name] then return l end
	l = { byLen = {}, place = {} }
	for w in WORDS[name]:gmatch("%S+") do
		local n = math.min(18, #w)
		local list = l.byLen[n]
		if not list then list = {} l.byLen[n] = list end
		list[#list + 1] = w
		-- (a word the game has twice stands for the first place it is in)
		if not l.place[w:lower()] then l.place[w:lower()] = { n, #list } end
	end
	LANG[name] = l
	return l
end
-- which made-up word a real word turns into: how many letters, and which of them (nil: the language has none so long)
local function Place(l, word)
	local n = math.min(18, #word)
	local list = l.byLen[n]
	if not list then return end
	return n, Sum(word) % #list + 1
end

-- the real words to guess from: { word = weight }, and for a language [letters][which] = { words, likeliest first }
local dict, total
local function Dictionary()
	if dict then return dict end
	dict = {}
	local known = ShaggyPhrasebook and ShaggyPhrasebook.Known and ShaggyPhrasebook.Known("en")
	if known then for w in pairs(known) do if w:find("^[%a']+$") and (#w > 1 or w == "a" or w == "i" or w == "u") then dict[w] = 1 end end end
	local rank = 0
	for w in COMMON:gmatch("%S+") do
		w = w:gsub("%?", "")
		rank = rank + 1
		local weight = 3000 / (rank + 8)
		if weight < 3 then weight = 3 end
		if not dict[w] or dict[w] < weight then dict[w] = weight end
	end
	for p in PHRASES:gmatch("[^;]+") do for w in p:gmatch("%S+") do if not dict[w] then dict[w] = 2 end end end
	return dict
end
local function Guesses(name)
	local l = Language(name)
	if l.guess then return l.guess end
	local g = {}
	for w, weight in pairs(Dictionary()) do
		local n, k = Place(l, w)
		if n then
			g[n] = g[n] or {}
			local list = g[n][k]
			if not list then list = { sum = 0 } g[n][k] = list end
			list[#list + 1] = { w, weight }
			list.sum = list.sum + weight
		end
	end
	for _, by in pairs(g) do for _, list in pairs(by) do
		table.sort(list, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
	end end
	-- the phrases: by the place of their first word, the longest first
	local ph = {}
	local order = 0
	for p in PHRASES:gmatch("[^;]+") do
		local words, sig = {}, {}
		for w in p:gmatch("%S+") do
			local n, k = Place(l, w)
			if not n then words = nil break end
			words[#words + 1] = w
			sig[#sig + 1] = n * 100 + k
		end
		if words and #words > 0 then
			order = order + 1
			local list = ph[sig[1]]
			if not list then list = {} ph[sig[1]] = list end
			list[#list + 1] = { words = words, sig = sig, order = order }
		end
	end
	for _, list in pairs(ph) do table.sort(list, function(a, b) if #a.words ~= #b.words then return #a.words > #b.words end return a.order < b.order end) end
	l.guess, l.phrase = g, ph
	return g
end

-- ------------------------------------------------------------------------------------------------
-- reading
-- ------------------------------------------------------------------------------------------------
local function Split(text)
	local t = {}
	for w in text:gmatch("%S+") do t[#t + 1] = w end
	return t
end
-- which language a line of made-up words is in: the one that has (nearly) all of its words
function GL.Which(text)
	local words = Split(text:lower())
	if #words == 0 then return end
	local best, most
	for _, name in ipairs(ORDER) do
		local l, hit = Language(name), 0
		for _, w in ipairs(words) do if l.place[w] then hit = hit + 1 end end
		if hit > 0 and (not most or hit > most) then best, most = name, hit end
	end
	if best and most * 5 >= #words * 4 then return best end
end
-- text: a line as the game shows it. Returns the language, the guess, whether it is a line known as a whole, and for
-- each word its guesses ({ { word, share }... }, a share of 1 being certain as far as the phrasebook's words go).
function GL.Read(text, name)
	name = name and WORDS[name] and name or GL.Which(text)
	if not name then return end
	local l = Language(name)
	local g = Guesses(name)
	local words = Split(text)
	local sig, cand = {}, {}
	for i, w in ipairs(words) do
		local at = l.place[w:lower()]
		if at then
			sig[i] = at[1] * 100 + at[2]
			cand[i] = g[at[1]] and g[at[1]][at[2]]
		end
	end
	local out, detail, whole = {}, {}, false
	local i = 1
	while i <= #words do
		local took
		if sig[i] then
			for _, p in ipairs(l.phrase[sig[i]] or {}) do
				local n = #p.words
				-- (two words are too few to go by, unless they are all that was said; one word is never a phrase)
				if n >= 2 and i + n - 1 <= #words and (n >= 3 or (i == 1 and n == #words)) then
					local same = true
					for k = 2, n do if sig[i + k - 1] ~= p.sig[k] then same = false break end end
					if same then took = p break end
				end
			end
		end
		if took then
			if i == 1 and #took.words == #words then whole = true end
			for k, w in ipairs(took.words) do out[#out + 1] = w detail[#detail + 1] = { { w, 1 } } end
			i = i + #took.words
		else
			local c = cand[i]
			if not sig[i] then
				out[#out + 1] = words[i]              -- (not a word of the language: a number, a name the game left)
				detail[#detail + 1] = { { words[i], 1 } }
			elseif not c then
				out[#out + 1] = "..."
				detail[#detail + 1] = {}
			else
				local share = c[1][2] / c.sum
				out[#out + 1] = c[1][1] .. (share < 0.5 and "?" or "")
				local d = {}
				for k = 1, math.min(4, #c) do d[k] = { c[k][1], c[k][2] / c.sum } end
				detail[#detail + 1] = d
			end
			i = i + 1
		end
	end
	return name, table.concat(out, " "), whole, detail
end

-- ------------------------------------------------------------------------------------------------
-- writing
-- ------------------------------------------------------------------------------------------------
-- what a line said in this language looks like to somebody who does not speak it
function GL.Scramble(text, name)
	local l = Language(name)
	if not l then return end
	local out = {}
	for w in text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|H.-|h", ""):gsub("|h", ""):gsub("[^%w'\128-\255]", " "):gmatch("%S+") do
		local n, k = Place(l, w)
		if n then
			local made = l.byLen[n][k]:lower()
			if w:find("^%u") then made = made:sub(1, 1):upper() .. made:sub(2) end
			out[#out + 1] = made
		end
	end
	return table.concat(out, " ")
end
-- a word to type that is shown as this made-up word: a real word if the phrasebook has one, or else letters
local LETTERS = "etaoinsrhldcumfpgwybvkxjqz"
function GL.TypeFor(made, name)
	local l = Language(name)
	local at = l and l.place[made:lower()]
	if not at then return end
	local c = Guesses(name)[at[1]] and Guesses(name)[at[1]][at[2]]
	if c and c[1] then return c[1][1] end
	-- (no real word of that length lands there: letters are tried until some do)
	local n = at[1]
	local idx = {}
	for i = 1, n do idx[i] = 1 end
	for _ = 1, 20000 do
		local t = {}
		for i = 1, n do t[i] = LETTERS:sub(idx[i], idx[i]) end
		local w = table.concat(t)
		local _, k = Place(l, w)
		if k == at[2] then return w end
		local i = n
		while i >= 1 do
			idx[i] = idx[i] + 1
			if idx[i] <= #LETTERS then break end
			idx[i] = 1
			i = i - 1
		end
		if i < 1 then break end
	end
end
function GL.Real(name) return REAL[name] end
function GL.Has(name) return WORDS[name] ~= nil end
function GL.All(name)
	local l = Language(name)
	if not l then return end
	local t = {}
	for w in WORDS[name]:gmatch("%S+") do t[#t + 1] = w end
	return t
end
