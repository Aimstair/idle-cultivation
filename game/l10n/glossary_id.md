# Glossary · Bahasa Indonesia (`id`)

The Indonesian column of `glossary.md`, kept in its own file so translators of other languages can work in
parallel. Every term below is used the same way in `lib/l10n/app_id.arb` and `assets/l10n/content_id.json`.

Conventions:
- **Realms are translated** in the style of Indonesian cultivation-novel and donghua translations
  (Kondensasi Qi, Pembentukan Fondasi, Inti Emas, Jiwa Baru Lahir). Mahayana stays Mahayana.
- **Short realm names (`realmAbbr`)** are short words, not initials (English MO/QC initials mean nothing in
  Indonesian): Meridian, Kondensasi, Lautan Qi, Fondasi, Inti Emas, Jiwa Baru, Bentuk Jiwa, Kehampaan,
  Mahayana, Kenaikan. Chapter and region bands use them too ("Meridian–Lautan Qi").
- Stats keep the gamer abbreviations ATK / DEF / HP / SPD; Crit = Krit; Damage stays "Damage" / "Dmg".
- Adjectives follow the noun: a rarity goes after the item ("Jubah Roh" = Spirit Robe; `gear.rarityName` =
  `{name} {rarity}`).
- Chinese proper names stay in pinyin (Zhao, Qilin, Taotie, Kunpeng, Jian, the rank names).
- Address the player as **kau / -mu** (calm, wuxia voice), not "Anda".
- Units: dtk (s), mnt (min), jam (h, written "j" in tight rates like "/j" and "{h}j {m}m"), h (days, "{n} h").
- Numbers in literal strings use Indonesian grouping (1.000.000); formatted numbers keep the game's short
  suffixes (1.24M).
- Keep the brush-seal hanzi as they are.
- The game title **Idle Cultivation** is kept in English (brand / store name).

## Cultivation

| English | Indonesia | Note |
|---|---|---|
| Qi | Qi | "Qi rate" Laju Qi, "Max Qi" Qi Maks |
| cultivate / Cultivation | berkultivasi / Kultivasi | Hub tile "Kultivasi" |
| cultivator | kultivator | |
| Meditate (activity) | Meditasi | verb: bermeditasi |
| Train (activity) | Latihan | verb: berlatih |
| Battle (activity) | Bertarung | noun in prose: pertarungan; "Combat" = Tempur |
| Auto | Auto | |
| level | level (Lv) | "Golden Core 3" = Inti Emas 3 |
| realm | ranah | |
| Breakthrough | Terobosan | verb: menerobos |
| gate | gerbang | "Gate pill" Pil gerbang |
| Qi Deviation | Penyimpangan Qi | |
| Internal Injury / Injury | Luka Dalam / luka | |
| stack | tumpukan | |
| Insight | Pencerahan | |
| Comprehension | Pemahaman | |
| Tempering | Tempaan | "Temper" verb: menempa |
| Body Cultivation | Kultivasi Tubuh | |
| Mastery | Penguasaan | chip "P{level}" |
| Heavenly Tribulation / Tribulation | Tribulasi Langit / Tribulasi | "Tribulation II" Tribulasi II |
| strike (lightning) | sambaran | |
| Heart Demon | Iblis Hati | |
| Paralysis | Lumpuh | |
| Rebirth | Lahir Ulang | |
| Reincarnate | Bereinkarnasi / Reinkarnasi | |
| Karma | Karma | |
| Past Life | Kehidupan Lalu | |
| Memory Fragment | Serpihan Memori | |
| Mortal Plane | Alam Fana | |
| the Heavens | Langit | capitalised |
| Dao | Dao | |
| sect | sekte | |
| Elder | Tetua | |
| disciple | murid | Outer / Inner / Core Disciple = Murid Luar / Dalam / Inti |
| pool (Qi/HP) | wadah | |
| dantian / meridian | dantian / meridian | |
| retreat point / resume point | titik mundur / titik lanjut | |

## Realms and body stages

| English | Indonesia | short (realmAbbr) |
|---|---|---|
| Meridian Opening (MO) | Pembukaan Meridian | Meridian |
| Qi Condensation (QC) | Kondensasi Qi | Kondensasi |
| Qi Sea (QS) | Lautan Qi | Lautan Qi |
| Foundation Establishment (FE) | Pembentukan Fondasi | Fondasi |
| Golden Core (GC) | Inti Emas | Inti Emas |
| Nascent Soul (NS) | Jiwa Baru Lahir | Jiwa Baru |
| Soul Formation (SF) | Pembentukan Jiwa | Bentuk Jiwa |
| Void Breaking (VB) | Pemecah Kehampaan | Kehampaan |
| Mahayana (MA) | Mahayana | Mahayana |
| Great Ascension (GA) | Kenaikan Agung | Kenaikan |
| Mortal Body | Tubuh Fana | |
| Copper Skin | Kulit Tembaga | |
| Iron Bone | Tulang Besi | |
| Silver Marrow | Sumsum Perak | |
| Jade Flesh | Daging Giok | |
| Golden Body | Tubuh Emas | |
| Diamond Vajra Body | Tubuh Vajra Intan | |
| Immortal Body | Tubuh Abadi | |
| layer (body-stage layer) | lapis | "Lapis 3 / 9" |

## Elements, rarity, stats, statuses

| English | Indonesia | Note |
|---|---|---|
| Metal / Wood / Water / Fire / Earth | Logam / Kayu / Air / Api / Tanah | element |
| Lightning / Ice / Wind / Poison | Petir / Es / Angin / Racun | |
| Mortal / Spirit / Earth / Heaven / Immortal (rarity) | Fana / Roh / Bumi / Langit / Abadi | Earth the rarity = Bumi |
| Legendary | Legendaris | |
| pill grade Low / Mid / High / Perfect | Rendah / Sedang / Tinggi / Sempurna | "Mutu {grade}" |
| ATK / DEF / HP / SPD | ATK / DEF / HP / SPD | |
| Crit / Crit Dmg | Krit / Dmg Krit | |
| Dodge | Elak | |
| Armor Pierce | Tembus Zirah | |
| Damage | Damage (Dmg) | |
| Power (combat power) | Kekuatan / Kekuatan Tempur | |
| resist | tahan | "Tahan Petir" |
| Poison / Burn / Bleed / Freeze / Root / Stun / Slow | Racun / Bakar / Pendarahan / Beku / Terjerat / Pingsan / Lambat | |
| Shield / Weaken / Armor Break / Enrage / Regen / Taunt | Perisai / Lemah / Zirah Pecah / Mengamuk / Regen / Provokasi | |
| Chill | Dingin | |
| Guard (DEF buff) | Jaga | |

## Currencies and items

| English | Indonesia | Note |
|---|---|---|
| Spirit Stones | Batu Roh | |
| Jade | Giok | premium currency |
| Lanterns | Lentera | event currency |
| Refining Stones | Batu Pemurni | |
| Beast Core | Inti Buas | |
| Beast Blood | Darah Binatang | |
| Manual / Manual Fragments | Kitab / Serpihan Kitab | |
| pill | pil | names: Pil Fondasi, Pil Inti Emas, Pil Penyembuh … |
| Medicinal Bath / bath | Rendaman Obat / rendaman | |
| meal | hidangan | |
| Spirit Pearl | Mutiara Roh | |
| Dao Pattern Stone | Batu Pola Dao | |
| ore / wood / herb / fish / seed | bijih / kayu / herba / ikan / benih | |
| material | bahan | |
| gear / equipment | perlengkapan | |
| Sword | Pedang | gear slot |
| Jian / Saber / Greatsword / Twin Swords / Flying Sword | Jian / Golok / Pedang Besar / Pedang Kembar / Pedang Terbang | |
| Robe / Bracers / Boots | Jubah / Gelang Zirah / Sepatu | |
| Talisman / Ring / Pendant | Jimat / Cincin / Liontin | |
| Name Talisman | Jimat Ganti Nama | the rename item (Jade shop), not an accessory |
| affix | afiks | |
| tier (T1 …) | tier | "T3" stays T3 |
| Bag | Tas | |
| loot / spoils | jarahan | |
| drop | drop | |

## Systems and screens

| English | Indonesia | Note |
|---|---|---|
| Hub | Beranda | |
| Cultivation Grounds / ground | Tanah Kultivasi / tanah | |
| Meditation Site | Tempat Meditasi | |
| Training Ground | Lapangan Latihan | |
| Techniques | Teknik | |
| Cultivation Method | Metode Kultivasi / metode | |
| Combat Art | Seni Tempur / seni | |
| school (element set) | aliran | |
| Alchemy / brew | Alkimia / racik | |
| Furnace | Tungku | |
| Forging / Forge | Menempa / Tempaan | |
| Enhance / Reforge / Salvage / Reroll | Tingkatkan / Tempa Ulang / Urai / Acak | |
| Mining / Woodcutting / Fishing / Cooking | Menambang / Menebang / Memancing / Memasak | |
| Farming / Spirit Fields / plot | Bertani / Ladang Roh / petak | |
| Life skills | Keahlian hidup | |
| Worker | Pekerja | |
| node | simpul | |
| Routine | Rutinitas | |
| Loadout | Loadout | |
| Map / Region / Zone | Peta / Wilayah / Zona | "Zone 3" Zona 3, "R2" W2 |
| Boss / Mini-boss / Elite | Bos / Elit / Elit | |
| Dungeon / Secret Realm | Dungeon / Alam Rahasia | |
| entry (dungeon) / sweep | masuk / sapu | |
| Trial Tower / floor | Menara Ujian / lantai | |
| Pets / Spirit Beast | Pet / Binatang Roh | |
| Bond | Ikatan | |
| Evolve | Evolusi | |
| Incubator / egg | Inkubator / telur | |
| Sword Pavilion | Paviliun Pedang | |
| Jade Shop / Shop | Toko Giok / Toko | |
| Immortal Cave | Gua Abadi | |
| Quests / Daily / Weekly | Misi / Harian / Mingguan | |
| Merit / Sect Merit | Jasa / Jasa Sekte | |
| The Path (of Cultivation) | Jalan Kultivasi / Jalan | |
| Chapter | Bab | |
| Achievements / Titles / Honours | Pencapaian / Gelar / Kehormatan | |
| Ranks / Leaderboard | Peringkat / Papan Peringkat | |
| Cosmetics / dye / aura / trail / frame | Kosmetik / pewarna / aura / jejak / bingkai | |
| Event | Event | |
| Fortune Wheel | Roda Keberuntungan | |
| Mail | Surat | |
| Settings | Pengaturan | |
| Offline (gains) | hasil offline | |
| upkeep | biaya rawat | |
| Retreat | Mundur | |
| Unlock / Locked | Buka, terbuka / Terkunci | |
| Claim | Klaim | |
| Login rewards / Monthly Sign-in (the F72 calendar) | Hadiah login / Absen Bulanan | |
| Equip / Unequip | Pakai / Lepas | |
| Perk | Perk | Karma perks |
| ad | iklan | |
