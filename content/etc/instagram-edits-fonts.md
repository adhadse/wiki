# Instagram Edits fonts

Install the fonts from Instagram's **Edits** app on your own machines, so text in DaVinci Resolve / CapCut / etc. matches what you design on the phone.

Edits (`com.instagram.basel` v457) offers **520** entries in its text font picker. I read the list straight from the app over `adb` (the picker exposes each item as `<name> text style` to the accessibility tree), then traced every font to its original source and license.

## Install

Works on macOS and Linux, safe to re-run (skips what is already present).

```bash
curl -fsSL https://wiki.adhadse.com/assets/files/install-edits-fonts.sh | bash                      # open-licence tiers
curl -fsSL https://wiki.adhadse.com/assets/files/install-edits-fonts.sh | bash -s -- --include-personal  # + personal-use fonts
```

```bash
bash install-edits-fonts.sh --dry-run             # list what would be installed
bash install-edits-fonts.sh --uninstall           # remove everything it installed
```

| OS | Destination |
| --- | --- |
| macOS | `~/Library/Fonts/edits-fonts/` |
| Linux | `~/.local/share/fonts/edits-fonts/` (runs `fc-cache`) |

Restart DaVinci Resolve (or any editor) afterwards. Other options: `--dest DIR`, `--jobs N`.

## What gets installed

| Tier | Flag | Families | Licence |
| --- | --- | --- | --- |
| Google Fonts | default | 189 | OFL / Apache / UFL |
| Open / free for commercial use | default | 5 | see below |
| Free for personal use / demo | `--include-personal` | 28 | **you** must respect the licence: fine for personal projects, buy a licence for paid or commercial work |
| Paid | not installable (free substitute installed) | 77 | commercial licence required |
| Unidentified or Instagram-exclusive | not installable (free substitute installed) | 12 | no public download |

!!! warning "Personal-use fonts"
    The `--include-personal` tier downloads free-for-personal-use or demo versions straight from the original distributor (dafont, 1001fonts, the foundry). Many are cut-down demos (limited glyphs or one weight) and are **not licensed for commercial video work**. Leave the flag off for client or monetised content.

!!! info "Variable fonts"
    Google Fonts ships many families as variable fonts (`Name[wght].ttf`). They work in Resolve on macOS; on Linux, Resolve may show only the default weight.

## Intentionally skipped

* Fonts whose primary script isn't Latin: Bengali, Gujarati, Kannada, Tamil, most Devanagari, Thai, Korean and Chinese/Japanese families. Latin-capable display faces from those groups (Poppins, Baloo 2, Rajdhani, Teko, Kalam, Kanit, Prompt, Dela Gothic One, ...) are kept.
* Non-Latin commercial/regional Edits fonts: alibaba puhuiti 3.0 - 115, alibaba puhuiti 3.0 - 55, alimama dongfangdakai, alimama fangyuanti vf, anek gujarati, anek kannada, ankoku zonji, arita dotum, baloo thambi, chill round gothic, corporate logo, dingtalk jinbuti, euljiro, gensenrounded2 tw - h, gensenrounded2 tw - m, genyogothic2 tw - el, glow sans sc, glow sans sc compressed, hyugos rounded, jasonhandwriting4, kill gothic u, kinkakuji, logosc unbounded sans, magari, nanum handwriting, nanum square round.
* Symbol / dingbat fonts such as Wingdings are **not in Edits at all**.
* Edits' own style presets (Modern Bold, Signature, Mono, Poster, Bubble, Deco, SQUEEZE, Typewriter, Meme, Elegant, DIRECTIONAL, Literature) have no separate font file.

## Open / free-for-commercial extras

| Edits name | Real font | Designer | License | Link |
| --- | --- | --- | --- | --- |
| Edu QLD Hand Med | Edu QLD Hand | Edu Australia fonts project (Google Fonts) | SIL OFL 1.1 (Google Fonts); variable wght 400-700 | [source](https://fonts.google.com/specimen/Edu+QLD+Hand) |
| Glacial | Glacial Indifference | Alfredo Marco Pradil (Hanken Design Co.) | SIL Open Font License 1.1 | [source](https://www.fontsquirrel.com/fonts/glacial-indifference) |
| Lovestruck | Love Struck | Font Fabulous | dafont: '100% Free' (no explicit license text; treat as free incl. commercial, verify) | [source](https://www.dafont.com/lovestruck.font) |
| Marker | Marker | MeetDean | dafont: donationware, no explicit license text; likely free to use, verify | [source](https://www.dafont.com/marker.font) |
| Samanco | Binggrae Samanco | Binggrae | Free for personal and commercial use except BI/CI/logo use; no resale or modification/redistribution (not OFL) | [source](https://www.bing.co.kr/news/media_font) |

Notes: Samanco is free for commercial use but not for logos/brand identity; Tallica is a free sample with a no-redistribution licence (see manual downloads).

## Personal-use extras (`--include-personal`)

| Edits name | Real font | Designer | License | Link |
| --- | --- | --- | --- | --- |
| Advercase | Advercase Font | Roberto Perrino / Indieground Design | Free demo (limited charset, 4 styles) for personal non-commercial use only; full version $19 | [source](https://indieground.net/product/advercase-font/) |
| Auckland, Auckland ital | Auckland | Saridezra | dafont free version, personal use only (zip has only 'Auckland Free.otf', no italic) | [source](https://www.dafont.com/auckland.font) |
| Brown hunter vic regular | Brown Hunter Vic | Alit Suarnegara (Alit Design) | Demo Regular on dafont, free for personal use only; full 30-font Victorian set paid | [source](https://www.dafont.com/brown-hunter-vic.font) |
| Chunko bold | Chunko Bold | Azzam Ridhamalik / Zarma Type | Demo (98 glyphs) free for personal use via 1001fonts; full version $19+ | [source](https://zarmatype.com/font/chunko-bold) |
| Coldia bold | Coldia | Anugrah Pasau / Lafontype | Free for personal use (1001fonts FFP: Bold + ExtraLight only); commercial via Creative Market | [source](https://www.1001fonts.com/coldia-font.html) |
| Crucial noise regular | Crucial Noise | Rony Rizki Jaya / Ronny Studio | DEMO free for personal use on dafont; full $99 | [source](https://www.dafont.com/crucial-noise.font) |
| Desire | Desire | Scratchones | dafont: free for personal use only, donation | [source](https://www.dafont.com/desire.font) |
| Diagramm black, Diagramm black ital | Diagramm | Harmnessless Type | dafont DEMO (Regular only) free for personal use; Black/Medium/Italics need paid license | [source](https://www.dafont.com/diagramm.font) |
| Emotiq | Emotiq | Enxyclo Studio | dafont: demo free for personal use only; full at enxyclo.com | [source](https://www.dafont.com/emotiq.font) |
| Infamous regular | Infamous | Balpirick Studio | dafont demo, personal use only | [source](https://www.dafont.com/infamous.font) |
| Jack stanislav regular | Jack Stanislav | deFharo | dafont demo (Jack-Stanislav-demo-FFP), free for personal use; full version at defharo.com | [source](https://www.dafont.com/jack-stanislav.font) |
| Jennie | Jennie | Thomas Aradea / Letterara Studio | Free for personal use (1001fonts); commercial license at letterara.com | [source](https://www.1001fonts.com/jennie-font.html) |
| Lucidity condensed | Lucidity (Ballpoint) | Jon Jennings / DogHead Studio | dafont: free for personal use. Only ballpoint style available; 'Lucidity Condensed' style likely not included | [source](https://www.dafont.com/lucidity.font) |
| Monigue | Monigue | Zarma Type Foundry | Demo, personal use only | [source](https://www.dafont.com/monigue.font) |
| Monolog black | Monolog | Sandylukee | Free version personal use only; Black weight may need paid version | [source](https://www.dafont.com/monolog.font) |
| Monstera black regular | Monstera | AminMario | Demo, personal use only; 'black' weight may be a different/full version | [source](https://www.dafont.com/monstera.font) |
| Monteilga | Monteilga | Hishand Studio | Free for personal use only | [source](https://www.dafont.com/monteilga.font) |
| Moon chief | Moon Chief | Pentagonistudio | Demo, free for personal use | [source](https://www.dafont.com/moonchief.font) |
| Nigelina | Nigelina | Pixesia Studio (Abul Almaududu) | Demo, personal use only; commercial license at pixesia.com | [source](https://pixesia.com/product/nigelina) |
| Pamors regular | Pamors | Kana Widana (Alit Design) | dafont: Free for personal use | [source](https://www.dafont.com/pamors.font) |
| Power grotesk regular, Power grotesk black | Power Grotesk | Power Type Foundry | dafont: Free for personal use (Regular only; Black/italics are paid) | [source](https://www.dafont.com/power-grotesk.font) |
| Primal sailor regular | Primal Sailor | Prioritype Co (Prio Nurokhim Aji) | DEMO version free for personal use only; full version at prioritypeco.com | [source](https://prioritypeco.com/product/primal-sailor) |
| Snippity snap regular | DK Snippity Snap | David Kerkhoff (Hanoded) | dafont: Demo (free for personal use); full version paid | [source](https://www.dafont.com/dk-snippity-snap.font) |
| Stay dreaming | Stay Dreaming | Ramli Setiadi (RasdiType) | dafont: Free for personal use; commercial via creativefabrica.com/designer/rasditype | [source](https://www.dafont.com/stay-dreaming.font) |
| Sweetheart | Sweetheart (SweetheartPersonal) | Septiandika Pratama | dafont: Free for personal use (calligraphy script); identification is a best guess since many fonts are named  | [source](https://www.dafont.com/sweetheart.font) |
| Thinker regular | Thinker | PiPi Creative Studio | dafont: Free for personal use only; commercial license from designer | [source](https://www.dafont.com/thinker.font) |
| Vector regular | Vector (Vector + Vector Inverse) | Vladimir Nikolic | dafont: Free for personal use; commercial via Creative Fabrica. Name match is a best guess | [source](https://www.dafont.com/vector.font) |
| VinPoireFont | VinPoiré | Alfinu Zafir / ClevUs | Free demo for personal use; full version via Creative Fabrica/Envato. Downloaded from CufonFonts, not the desi | [source](https://www.cufonfonts.com/font/vinpoire) |

## Manual downloads

Free for personal use, but the distributor blocks scripted downloads. Get them from the link, then drop the files into the destination folder.

| Edits name | Real font | Designer | License | Link |
| --- | --- | --- | --- | --- |
| Airone regular | Airone Font | Indieground Design | Free demo for personal use only exists on official page, but demo zip URL (indieground.net/product/indieground | [source](https://indieground.net/product/airone-font/) |
| Clodice regular | Clodice | Craft Supply Co. | Demo free for personal use (distributed on Befonts, login/redirect gated - not downloaded); full version at cr | [source](https://befonts.com/clodice-font.html) |
| Motherlane | Motherlane | Letterhend Studio | Free for personal use on FontSpace; download blocked by Cloudflare, not downloaded | [source](https://www.fontspace.com/motherlane-font-f120736) |
| Tallica | Tallica | Unio Creative Solutions | Official freebie (Medium + Medium Oblique) with Unio Freebie License: unlimited personal and commercial use, n | [source](https://fontesk.com/tallica-font/) |
| Union clan rounded regular | Union Clan Rounded | Fateh.Lab | Free demo for personal use only (via Befonts, whose download is JS-gated, so not downloaded); full license at  | [source](https://supply.family/shop/union-clan) |
| Unytour med | Unytour | Nikolay Savchuk (NicolassFonts) | Demo free for personal use (Fontspring-DEMO files via Befonts/Fontlot, download JS-gated so not downloaded); f | [source](https://www.fontspring.com/fonts/nicolassfonts/unytour) |

## Paid fonts (not installable)

These are commercial typefaces Instagram licensed for Edits. Buy them from the foundry if you need an exact match.

| Edits name | Real font | Designer | License | Link |
| --- | --- | --- | --- | --- |
| Acid tm reg | Acid TM | Type Mania | Commercial only (EUR19.99 desktop); no free download from official source | [source](https://typemania.eu/products/acid-tm) |
| Almoneda bold regular | Almoneda | Ales Santos / Alejandro Paul (Sudtipos) | Commercial only, from $49 per style | [source](https://sudtipos.com/font/almoneda) |
| Amelie fierce | SLTF Amelie Fierce | SilverStag Type Foundry | Commercial only, from EUR39 | [source](https://silverstagtype.com/products/amelie-fierce-display-serif-font) |
| Antiga regular | Antiga | Rafael Serra (FAEL) | Commercial only, $25 | [source](https://www.fael.pt/work/antiga-typeface) |
| Atomic marker | Atomic Marker | Sam Parrett (Set Sail Studios) | Commercial only, $19; no official free demo found | [source](https://setsailstudios.com/downloads/atomic-marker-font-extras/) |
| ATPPleasurize regular | ATP-Pleasurize (Pleasurize) | Typeparties (Thufail Al Ghifary) | Sold on Creative Market $15; only third-party 'demo' mirrors found, none official | [source](https://creativemarket.com/typeparties/284842799-Pleasurize-Handwritten-Font) |
| ATPStages regular | ATP Stages (Stages Brush Fonts) | Typeparties | Sold on Creative Market $16 / YWFT; no official free version | [source](https://creativemarket.com/typeparties/290865649-Stages-Brush-Fonts) |
| Big sexy sans | Big Sexy Sans | Tropical Type | Commercial only ($16); designer states no free trial | [source](https://tropicaltype.com/products/big-sexy-sans) |
| BLTNorfolk inline | BLT Norfolk (Inline/Fill/Outline) | Kenny Li (Black Lab Type) | Commercial only, from $12 per style on MyFonts | [source](https://www.myfonts.com/collections/blt-norfolk-font-black-lab-type) |
| Boomer tm regular | Boomer TM | Type Mania | Commercial only (EUR12.99) | [source](https://typemania.eu/products/boomer-tm) |
| Bootzy condensed tm regular | Bootzy Condensed TM | Type Mania | Commercial only ($29); also on YWFT/Supply Family | [source](https://typemania.eu/) |
| Britti sans regular, Britti sans bold | Britti Sans |  | Listed on YouWorkForThem (T12190); YWFT confirms it is licensed to Meta for Edits; commercial only, designer n | [source](https://www.youworkforthem.com/font/T12190/britti-sans) |
| Cactus jack regular | Cactus Jack | Michael Gilliam (Flycatcher Design) | Commercial only ($12 YWFT/$15 Creative Market); only third-party mirrors offer 'free' | [source](https://www.youworkforthem.com/font/T12729/cactus-jack) |
| Cargo d regular | Cargo standard (D) | URW | URW commercial font, $43.50 at ParaType | [source](https://www.paratype.com/fonts/urw/cargo/standard-d) |
| Ccs belvare light | CCS Belvare | CCS Type / Creative Corner Studio (Kaligra) | Commercial only, from $24.99 | [source](https://ccs-type.com/b/zJMNv) |
| Celandine | ED Celandine (probable) | Eko Setiawan (Emyself Design) | Probable match (blackletter, sold on YWFT $14); other 'Celandine' script exists; commercial only | [source](https://emyselfdesign.com/product/ed-celandine-typeface) |
| Cherry tm regular | Cherry TM | Type Mania | Commercial only (Type Mania) | [source](https://typemania.eu/products/cherry-tm) |
| City boy tm regular | City Boy TM | Type Mania | Commercial only, 15.99 EUR | [source](https://typemania.eu/products/city-boy-tm) |
| Classical calligraphy | Classical Calligraphy | HKL Studio (T Haikal Budillah) | Commercial; $25 on Creative Market/YWFT | [source](https://creativemarket.com/hklstudio/11008906-Classical-Calligraphy) |
| Cobbler bold | Cobbler | Juri Zaech | Commercial $40/style, $150 family; official site offers no free download (only third-party demo mirrors) | [source](https://www.juri-zaech.com/fonts/cobbler) |
| Collidge | Collidge | SilverStag Type Foundry | Commercial only $39-79 | [source](https://creativemarket.com/SilverStag/92152383-Collidge-Bold-Ligature-Rich-Font) |
| Collsmith Regular | Collsmith | ikiiko type | Commercial only | [source](https://www.youworkforthem.com/font/T23038/collsmith) |
| Dakota rough regular | Dakota Rough Sans | Amir Muhammad / Any-Type Foundry | Commercial $15 | [source](https://creativemarket.com/Any-Type/7159129-Dakota-Rough-Sans-Bonus) |
| Danmark | Danmark | Henrik Kubel / A2-TYPE | Commercial; A2-TYPE offers trial only via purchase flow (URW also has an unrelated Danmark) | [source](https://a2-type.co.uk/danmark) |
| Ding heavy | Ding Heavy | Rodrigo Araya, Andrey Kudryavtsev, Franco Jonas / RodrigoTypo | Commercial, $25 on MyFonts | [source](https://www.myfonts.com/products/heavy-ding-pro-33129) |
| Dreamer bold, Dreamer tm regular | Dreamer TM / Dreamer Bold | Type Mania (TM); unknown for Bold | Dreamer TM presumed Type Mania commercial font; the unrelated dafont 'Dreamer' by Kylie Morris is personal-use | [source](https://typemania.eu/products/dreamer-tm) |
| Dripdrop | Dripdrop | Sam Parrett / Set Sail Studios | Commercial, $18 (6-font set) | [source](https://creativemarket.com/SamParrett/290974152-Dripdrop-Liquid-Font-Set) |
| Ed fenelton font | ED Fenelton | Emyself Design | Commercial only ($16); only third-party mirror 'demo' copies exist | [source](https://emyselfdesign.com/product/ed-fenelton-classy-script-font) |
| Ernest | Ernest (ambiguous: Claude Type 2026 / Tomo 2012 / Mieps pixel) | Claude Type (Sacha Falsata) or TOMO | Most likely Claude Type Ernest (2026, from $95) or TOMO's Ernest (YWFT/Fontpath $15). dafont has an unrelated  | [source](https://claudetype.com/typefaces/ernest) |
| Fairville | ED Fairville | Eko Setiawan / Emyself Design | Commercial only ($14+) | [source](https://emyselfdesign.com/product/ed-fairville-blackletter-font) |
| Fbs doms regular | FBS Doms | Febspace Studio | Commercial only ($29-36) | [source](https://supply.family/shop/fbs-doms) |
| Fluffy morning bold | Fluffy Morning (Bold/Outline) | AnMark | Commercial only ($23); only third-party mirror copies | [source](https://creativemarket.com/anmark/290838778-Fluffy-Morning-Bubble-Font-DUO) |
| Fragilita regular | Fragilità | SilverStag Type Foundry | Commercial only ($39) | [source](https://silverstagtype.com/products/fragilita-retro-ligature-serif-font) |
| Grand slam script regular | Grand Slam (Script Regular/Swash) | Victoria Kingsley Design Studio (YWFT exclusive) | Commercial only ($29) | [source](https://www.youworkforthem.com/font/T19363/grand-slam) |
| Gream | Gream (Clean/Rough) | Aiyari | Commercial only ($27-30); only third-party mirror copies | [source](https://aiyaristudio.com/) |
| Have heart two | Have Heart Two | Sam Parrett / Set Sail Studios | Commercial only ($9); also available inside Canva Pro | [source](https://setsailstudios.com/downloads/have-heart-font) |
| Hello sister script | Hello Sister (Script) | Letterhend Studio | Commercial only ($19). dafont has only a demo of 'Hello Sister Sans' (different style) and an unrelated MJType | [source](https://www.letterhend.com/product/hello-sister-fun-girly-font-duo/) |
| Hernandez niu ultrabold | Hernández Niu | Daniel Hernández & César Araya / Latinotype | Commercial ($29/style); Latinotype offers a trial via a request form (not directly downloadable) | [source](https://www.latinotype.com/typefaces/hernandez-niu) |
| Higer black | Higer | Typeface Design Studio (YWFT exclusive) | Commercial only ($22) | [source](https://www.youworkforthem.com/font/T16687/higer) |
| Hopelessromanticsociety regular | Hopeless Romantic Society | Gulya Yeap / PeachCreme | Commercial only ($20) | [source](https://www.peachcreme.com/products/hopeless-romantic-society-script) |
| Hyper bleach regular | Hyper Bleach | ikiiko type | Commercial only ($19); demo exists only on mirror sites | [source](https://www.youworkforthem.com/font/T19445/hyper-bleach) |
| Inktoner regular | Inktoner | ikiiko type | Commercial only (YWFT) | [source](https://www.youworkforthem.com/font/T27878/inktoner) |
| Karben 105 mono medium | Karben 105 Mono | Adrian Talbot / Talbot Type | Commercial only (from $26) | [source](https://www.youworkforthem.com/font/T6887/karben-105-mono) |
| Kith regular | Kith | VP Creative Shop | Commercial only ($20); 'personal demo' only on third-party mirrors | [source](https://www.youworkforthem.com/font/T17497/kith) |
| Knerd filled regular | Knerd | Any-Type Foundry | Commercial only | [source](https://fontspring.com/fonts/any-type-foundry/knerd) |
| Kotka bold | Kotka | Letterhend Studio | Commercial only | [source](https://www.letterhend.com/product/kotka-rounded-sans/) |
| La luxes serif pro med, La luxes serif pro med italic | La Luxes Serif Pro | Sam Parrett / Set Sail Studios | Commercial only | [source](https://setsailstudios.com/downloads/la-luxes-serif-pro-12-font-family) |
| Loser tm regular | Loser TM | Type Mania | Commercial only | [source](https://typemania.eu/products/loser-tm) |
| Lysergic regular | Lysergic | Mysterylab Designs | Commercial only (MyFonts $24) | [source](https://myfonts.com/products/regular-lysergic-460029) |
| Magnies | Magnies | Arterfak Project (Ahmad Ramzi Fahruddin) | Commercial only | [source](https://arterfakproject.com/product/magnies/) |
| Manteca | ED Manteca | Emyself Design | Commercial only; best guess match | [source](https://emyselfdesign.com/product/ed-manteca-combination-font/) |
| Mirtha display med, Mirtha display med ital | Mirtha Display | Guillermo / Nois Type Studio | Commercial only | [source](https://myfonts.com/collections/mirtha-display-font-nois) |
| Mushpit tm regular | Mushpit TM | Type Mania | Commercial only | [source](https://typemania.eu/products/mushpit-tm) |
| Naive sans shake medium regular | Naive Sans Shake | S&C Type (Fanny Coulez, Julien Saurin) | Commercial only ($8 Fontspring) | [source](https://www.fontspring.com/fonts/sc-type/naive-sans) |
| National forest regular | National Forest | Rachel Kick (Mini Press) | Commercial; no official free version | [source](https://myfonts.com/fonts/mini-press/national-forest) |
| Neue mylon medium, Neue mylon medium ital | Neue Mylon | Nasir Udin Studio | Commercial only | [source](https://studionasir.com/fonts/neue-mylon) |
| New icon script regular | New Icon Script | Sam Parrett / Set Sail Studios | Commercial only | [source](https://setsailstudios.com/downloads/new-icon-font-duo/) |
| Oddball tm regular | Oddball TM | Type Mania | Commercial only (from $23-29); no free demo found | [source](https://typemania.eu/products/oddball-tm) |
| Poool regular | Poool | Ryan Thomas / Drawwwn | Commercial (MyFonts/Creative Market $15, 4 styles); only third-party mirrors host a demo, not downloaded | [source](https://www.myfonts.com/collections/poool-font-drawwwn) |
| Prosecco and baguette font | Prosecco and Baguette | Gulya Yeap / PeachCreme | Commercial only ($18-23); no free version | [source](https://www.peachcreme.com/products/prosecco-and-baguette-quirky-font) |
| Psych handlettering bold | Psych Handlettering | Mott Jordan / Mysterylab | Commercial only (MyFonts/Creative Market) | [source](https://creativemarket.com/MottJordanDesigns) |
| Psychoactive regular | Psychoactive | Mysterylab (Mott Jordan) | Commercial only (MyFonts $22) | [source](https://www.fontfreak.com/buy-fonts/Psychoactive) |
| Pure psychedelia bold italic | Pure Psychedelia | Mott Jordan / Mysterylab | Commercial only (Creative Market $16); only mirror demos exist | [source](https://creativemarket.com/MottJordanDesigns/5833702-Pure-Psychedelia-Font) |
| Regonia | Regonia | Andrej Sevcik / Narrow Type | Commercial; trial only via email signup at narrowtype.com | [source](https://narrowtype.com/fonts/regonia) |
| Reklam semi wide | Reklam | Lund Design Co. | Commercial only (from $20) | [source](https://www.youworkforthem.com/font/T25161/reklam) |
| Sltf night WindfallSerif | SLTF Night Windfall (Serif) | SilverStag Type Foundry | Commercial only (duo from EUR 39) | [source](https://silverstagtype.com/products/night-windfall-sans-serif-font-duo) |
| Sp monorium | SP Monorium | Sup-Port Studio | Commercial only (Creative Market $25 / YWFT) | [source](https://creativemarket.com/sup.port/34178655-SP-MONORIUM-MODULAR-FONT-DINGBAT) |
| Tan the myths | TAN - THE MYTHS | TanType Co. (N J) | Commercial only, $19-25 | [source](https://creativemarket.com/tantype/286161314-TAN-THE-MYTHS) |
| Termina heavy | Termina | Mattox Shuler (Fort Foundry) | Commercial; Fort Foundry/YWFT sell it, Adobe Fonts includes it. A 'Termina Test' demo exists but is only on mi | [source](https://fortfoundry.com/fonts/termina) |
| The editorial method font | The Editorial Method | Gulya Yeap (PeachCreme) | Commercial only, from $15-19 | [source](https://www.myfonts.com/collections/the-editorial-method-font-peach-creme) |
| Tomo pillo normal | TOMO Pillo | TOMO Fonts (Nicolas Massi) | Commercial only, $15-20; only unofficial mirrors offer a demo | [source](https://creativemarket.com/tomofonts/5337129-TOMO-Pillo) |
| Total disorder font | Total Disorder | TypeArt Foundry | Commercial only, from $45 | [source](https://www.youworkforthem.com/font/T4067/total-disorder) |
| Tracklist regular | Tracklist (Rough Bold) | Sarid Ezra | Commercial only, $17 | [source](https://www.myfonts.com/collections/tracklist-font-sarid-ezra) |
| Trompa normal | Trompa (TOMO Trompa) | TOMO Fonts | Commercial only, $8-20 | [source](https://www.youworkforthem.com/font/T3085/trompa) |
| Wascally wabbit bold | CC Wascally Wabbit | John Roshell (Comicraft) | Commercial only, from $49 | [source](https://www.comicbookfonts.com/Wascally-Wabbit-font-p/bl077.htm) |
| Ywft expos regular | YWFT Expos | Michael Cina (YouWorkForThem) | Commercial only, $22 | [source](https://www.youworkforthem.com/font/T0029/ywft-expos) |
| Ywft black slabbath regular | YWFT Black Slabbath | Stefan Kjartansson (YouWorkForThem) | Commercial only, $19 | [source](https://www.youworkforthem.com/font/T0133/ywft-black-slabbath) |

## Not identified / Instagram-exclusive

| Edits name | Real font | Designer | License | Link |
| --- | --- | --- | --- | --- |
| Attached |  |  | Could not identify a font named 'Attached' from searches | - |
| Boteco | Boteco (unidentified) |  | No matching font found (dafont 'Buteco' by Billy Argel is a different name; not claimed) | - |
| Ccsavagesword regular | CCSavageSword | unknown (likely Comicraft, 'CC' prefix) | Could not identify the font; likely a commercial Comicraft font | [source](https://www.comicbookfonts.com) |
| Ccshiver regular | CCShiver | unknown (likely Comicraft, 'CC' prefix) | Could not identify the font; likely a commercial Comicraft font | [source](https://www.comicbookfonts.com) |
| Charli | Charli (Instagram custom font) | Charli XCX / Instagram Design team | Custom font made from Charli XCX's handwriting with Instagram; exclusive to the Edits app, no public download | [source](https://community.designtaxi.com/topic/37934-charli-xcx-turns-her-handwriting-into-a-custom-instagram-font) |
| Dhurandhar | Dhurandhar (Instagram custom font) | Instagram / film Dhurandhar: The Revenge promo | Custom limited-time promotional font exclusive to Edits in India; film title typeface unidentified | [source](https://www.bollywoodhungama.com/news/bollywood/instagram-edits-app-rolls-dhurandhar-revenge-inspired-font-reels-india) |
| Olivia | Olivia | unknown | Name too generic (dozens of fonts called Olivia on dafont); could not identify which one | [source](https://www.dafont.com/search.php?q=olivia) |
| Redwing | Redwing | unknown | Could not identify the font (dafont only has unrelated 'Redwinger') | [source](https://www.dafont.com/search.php?q=redwing) |
| Black Sans | Black Sans (unidentified) |  | Family key 'sans' / 'Black Sans' too generic; no specific font identified | - |
| Seed | Seed | unknown | Name too generic; could not identify | [source](https://www.dafont.com/search.php?q=seed) |
| Sign labeling regular | Sign Labeling | unknown | Could not identify the font | [source](https://www.dafont.com/search.php?q=sign) |
| Story tailing 01 regular | unknown (no match for 'Story Tailing 01'; 'Storytail' by Balpirick is a different font) | unknown | Could not identify; searches only found unrelated Storytail (Balpirick) and Story Tales (Resistenza) | - |

??? note "Google families dropped (71)"
    Amiri, Amita, Anek Bangla, Anek Gujarati, Anek Kannada, Anek Tamil, Asar, Athiti, Bai Jamjuree, Baloo Bhai 2, Baloo Da 2, Baloo Tamma 2, Benne, Charm, Charmonman, Chiron Hei HK, Chiron Sung HK, Do Hyeon, Fahkwang, Gajraj One, Gothic A1, Gotu, Hind Madurai, Hind Siliguri, Hubballi, IBM Plex Sans Thai, IBM Plex Sans Thai Looped, Kavivanar, Klee One, Kosugi Maru, LXGW Marker Gothic, Langar, M PLUS Rounded 1c, Mali, Meera Inimai, Mukta, Mukta Malar, Mukta Vaani, New Tegomin, Noto Sans Gujarati, Noto Sans HK, Noto Sans Kannada, Noto Sans Tamil, Noto Serif Gujarati, Noto Serif Kannada, Noto Serif SC, Noto Serif TC, Noto Serif Tamil, Pavanam, Potta One, Pragati Narrow, Pridi, Rampart One, Rasa, Sriracha, Srisakdi, Stick, Sumana, Sunflower, Tiro Bangla, Tiro Tamil, Train One, Trirong, WDXL Lubrifont SC, Yuji Syuku, ZCOOL KuaiLe, Zen Antique, Zen Antique Soft, Zen Kaku Gothic New, Zen Kurenaido, Zen Old Mincho

??? note "Google families installed (189)"
    Aboreto, Aguafina Script, Akronim, Albert Sans, Alkatra, Alumni Sans, Anek Latin, Anton, Archivo Black, Arima, Asset, Bad Script, Bakbak One, Baloo 2, Balthazar, Bangers, Barrio, Bebas Neue, Bigshot One, Bodoni Moda, Bona Nova SC, Bowlby One, Bungee, Catamaran, Caveat, Chakra Petch, Chela One, Cherry Bomb One, Chivo, Chonburi, Cinzel, Climate Crisis, Coiny, Comfortaa, Comic Relief, Cormorant, Cormorant Infant, Cormorant SC, Creepster, Crimson Text, DM Sans, Danfo, Dela Gothic One, DotGothic16, Doto, Dr Sugiyama, EB Garamond, Engagement, Epilogue, Erica One, Estonia, Fjalla One, Fraunces, Freckle Face, Frijole, Fruktur, GFS Neohellenic, Galada, Give You Glory, Glegoo, Goldman, Gorditas, Gravitas One, Hanalei Fill, IBM Plex Sans, Inknut Antiqua, Instrument Serif, Inter, JetBrains Mono, Jua, Kalam, Kanit, Karla, Kavoon, Knewave, Kode Mono, Koulen, League Gothic, Libertinus Math, Lily Script One, Limelight, Lobster, Lobster Two, Loved by the King, Luckiest Guy, Manrope, Mansalva, Margarine, MedievalSharp, Merriweather, Michroma, Miniver, Mitr, Mochiy Pop One, Modak, Monoton, Montserrat, Mr Dafoe, Mrs Sheppards, Mynerve, Norican, Noto Sans, Noto Serif, Noto Serif Display, Nova Square, Nunito, Offside, Oi, Ojuju, Open Sans, Orbit, Oregano, Oswald, Outfit, PT Sans, Pacifico, Pangolin, Parisienne, Patrick Hand, Pattaya, Paytone One, Peralta, Petit Formal Script, Pirata One, Pixelify Sans, Playfair, Playfair Display, Playpen Sans, Plus Jakarta Sans, Poppins, Praise, Press Start 2P, Prompt, Quicksand, Racing Sans One, Rajdhani, Raleway, Reggae One, Rethink Sans, Rhodium Libre, Ribeye, Road Rage, Roboto, Roboto Condensed, Roboto Mono, Roboto Serif, Roboto Slab, Rochester, RocknRoll One, Romanesco, Rosarivo, Rozha One, Rubik, Rubik Dirt, Sacramento, Sancreek, Sarina, Send Flowers, Seymour One, Shadows Into Light, Shantell Sans, Shrikhand, Silkscreen, Slabo 27px, Smooch Sans, Sofia, Sono, Sora, Space Grotesk, Special Elite, Special Gothic Expanded One, Strong, Syne, Tac One, Teko, Tektur, Texturina, Ubuntu, Ubuntu Condensed, Ultra, Unbounded, Uncial Antiqua, VT323, Vesper Libre, Vina Sans, Yatra One, Yesteryear, Ysabeau, Zen Dots

## Substitutes for the unavailable fonts

For every paid or unidentified font I matched the closest **free Google Fonts** family by comparing how each one renders in the Edits picker. They install by default, so text still looks about right in Resolve. These are lookalikes, not the real fonts, so metrics and glyph shapes differ.

| Edits font | Why unavailable | Free substitute (installed) |
| --- | --- | --- |
| Acid tm reg | paid | Anton |
| Almoneda bold regular | paid | Bodoni Moda |
| Amelie fierce | paid | Almendra Display |
| Antiga regular | paid | Gilda Display |
| Atomic marker | paid | Permanent Marker |
| ATPPleasurize regular | paid | Yesteryear |
| ATPStages regular | paid | Kaushan Script |
| Attached | unidentified / Instagram-exclusive | Pirata One |
| Big sexy sans | paid | Unbounded |
| BLTNorfolk inline | paid | Bungee Inline |
| Boomer tm regular | paid | Fjalla One |
| Bootzy condensed tm regular | paid | Anton |
| Boteco | unidentified / Instagram-exclusive | League Gothic |
| Britti sans regular +3 | paid | Inter |
| Cactus jack regular | paid | Amatic SC |
| Cargo d regular | paid | Paytone One |
| Ccs belvare light | paid | Bellefair |
| Ccsavagesword regular | unidentified / Instagram-exclusive | Bangers |
| Ccshiver regular | unidentified / Instagram-exclusive | Creepster |
| Celandine | paid | Rozha One |
| Charli | unidentified / Instagram-exclusive | Caveat |
| Cherry tm regular | paid | Chewy |
| City boy tm regular | paid | Titan One |
| Classical calligraphy | paid | Pinyon Script |
| Cobbler bold | paid | Fredoka |
| Collidge | paid | Lilita One |
| Collsmith Regular | paid | Caveat Brush |
| Dakota rough regular | paid | Bungee |
| Danmark | paid | Fraunces |
| Dhurandhar | unidentified / Instagram-exclusive | DM Serif Display |
| Ding heavy | paid | Archivo Black |
| Dreamer bold +1 | paid | Rubik Dirt, Ultra |
| Dripdrop | paid | Pacifico |
| Ed fenelton font | paid | Norican |
| Ernest | paid | Rubik Glitch |
| Fairville | paid | UnifrakturMaguntia |
| Fbs doms regular | paid | Oswald |
| Fluffy morning bold | paid | Chewy |
| Fragilita regular | paid | Italiana |
| Grand slam script regular | paid | Lobster |
| Gream | paid | Bowlby One |
| Have heart two | paid | Knewave |
| Hello sister script | paid | Reenie Beanie |
| Hernandez niu ultrabold | paid | Alfa Slab One |
| Higer black | paid | Rubik |
| Hopelessromanticsociety regular | paid | Mrs Saint Delafield |
| Hyper bleach regular | paid | Chango |
| Inktoner regular | paid | Outfit |
| Karben 105 mono medium | paid | JetBrains Mono |
| Kith regular | paid | Herr Von Muellerhoff |
| Knerd filled regular | paid | Modak |
| Kotka bold | paid | Titan One |
| La luxes serif pro med +1 | paid | Cormorant |
| Loser tm regular | paid | Londrina Outline |
| Lysergic regular | paid | Sigmar |
| Magnies | paid | Cinzel Decorative |
| Manteca | paid | UnifrakturCook |
| Mirtha display med +1 | paid | Playfair Display |
| Mushpit tm regular | paid | Boogaloo |
| Naive sans shake medium regular | paid | Poiret One |
| National forest regular | paid | Chango |
| Neue mylon medium +1 | paid | Figtree |
| New icon script regular | paid | Great Vibes |
| Oddball tm regular | paid | Sniglet |
| Olivia | unidentified / Instagram-exclusive | Playball |
| Poool regular | paid | Bebas Neue |
| Prosecco and baguette font | paid | Patrick Hand |
| Psych handlettering bold | paid | Staatliches |
| Psychoactive regular | paid | Rammetto One |
| Pure psychedelia bold italic | paid | Barlow Condensed |
| Redwing | unidentified / Instagram-exclusive | Oswald |
| Regonia | paid | Gilda Display |
| Reklam semi wide | paid | Marcellus |
| Black Sans | unidentified / Instagram-exclusive | Archivo Black |
| Seed | unidentified / Instagram-exclusive | Quicksand |
| Sign labeling regular | unidentified / Instagram-exclusive | Russo One |
| Sltf night WindfallSerif | paid | Bodoni Moda |
| Sp monorium | paid | Space Mono |
| Story tailing 01 regular | unidentified / Instagram-exclusive | Yellowtail |
| Tan the myths | paid | Italianno |
| Termina heavy | paid | Syne |
| The editorial method font | paid | Nothing You Could Do |
| Tomo pillo normal | paid | Rubik Mono One |
| Total disorder font | paid | Rubik Distressed |
| Tracklist regular | paid | Black Ops One |
| Trompa normal | paid | Bungee |
| Wascally wabbit bold | paid | Luckiest Guy |
| Ywft expos regular | paid | Syncopate |
| Ywft black slabbath regular | paid | Alfa Slab One |

## Google Drive backup

Everything the script installs is mirrored to `gdrive:edits-fonts/` (folders `google/`, `substitutes/`, `open/`, `personal-use/`, plus the script and report). To install from the backup instead of the original sources, with rclone configured:

```bash
bash install-edits-fonts.sh --from-drive gdrive:edits-fonts                     # google + substitutes + open
bash install-edits-fonts.sh --from-drive gdrive:edits-fonts --include-personal  # + personal-use
```

## Cleaning up useless fonts

Optional, and separate from installing. Each action runs on its own:

```bash
bash install-edits-fonts.sh --cleanup --dry-run     # list useless fonts in your own font folders
bash install-edits-fonts.sh --cleanup               # move them to ~/.edits-fonts-cleanup/<timestamp>/ (asks first; --yes skips)
bash install-edits-fonts.sh --restore-cleanup       # undo the last cleanup
bash install-edits-fonts.sh --prune                 # drop stale files from edits-fonts/ after the list changes
```

`--cleanup` reads each font's real metadata and flags **symbol/dingbat fonts** (Wingdings, Webdings, Zapf Dingbats, ...) and **non-Latin fonts**: no Basic Latin coverage, or a family named after a script (Devanagari, Bengali, Tamil, Thai, CJK, ...). Fonts that merely *include* extra scripts next to Latin, like Poppins, are kept.

Safety rules: it only scans your own font folders (`~/Library/Fonts`, `~/.local/share/fonts`, `~/.fonts`; add more with `--scan DIR`), never system fonts, and never the `edits-fonts/` folder the script owns. Nothing is deleted, files are moved with a manifest so `--restore-cleanup` can put them back.

### System fonts (`--system`)

```bash
bash install-edits-fonts.sh --cleanup --system --dry-run   # also scan system font folders
```

The list of what counts as useless lives in the `__USELESS__` section at the bottom of the script (symbol/dingbat names and script-only families), on top of the metadata checks, so it travels with the script to a new machine. Emoji fonts and internal dot-fonts (`.SF…`) are always kept.

!!! warning "macOS: system fonts are protected"
    On a Mac, Wingdings, Webdings, Zapf Dingbats and the Indic/Thai/Arabic script fonts live in `/System/Library/Fonts` on the sealed system volume. With System Integrity Protection on, **they cannot be deleted** (not even with `sudo`). `--system` lists them as "protected"; hide them in **Font Book → select the font → Edit → Disable**. Anything outside `/System` (for example `/Library/Fonts`, Office-installed fonts) is moved to the backup with `sudo`. On Linux, system folders are moved with `sudo`.

??? note "What a stock macOS has that the script flags (207 files)"
    **Symbol / dingbat / ornament / math (39):** Apple Braille Outline 6 Dot.ttf, Apple Braille Outline 8 Dot.ttf, Apple Braille Pinpoint 6 Dot.ttf, Apple Braille Pinpoint 8 Dot.ttf, Apple Braille.ttf, Bodoni Ornaments.ttf, Hoefler Text Ornaments.ttf, STIXIntDBol.otf, STIXIntDReg.otf, STIXIntSmBol.otf, STIXIntSmReg.otf, STIXIntUpBol.otf, STIXIntUpDBol.otf, STIXIntUpDReg.otf, STIXIntUpReg.otf, STIXIntUpSmBol.otf, STIXIntUpSmReg.otf, STIXNonUni.otf, STIXNonUniBol.otf, STIXNonUniBolIta.otf, STIXNonUniIta.otf, STIXSizFiveSymReg.otf, STIXSizFourSymBol.otf, STIXSizFourSymReg.otf, STIXSizOneSymBol.otf, STIXSizOneSymReg.otf, STIXSizThreeSymBol.otf, STIXSizThreeSymReg.otf, STIXSizTwoSymBol.otf, STIXSizTwoSymReg.otf, STIXTwoMath.otf, STIXVar.otf, STIXVarBol.otf, Symbol.ttf, Webdings.ttf, Wingdings 2.ttf, Wingdings 3.ttf, Wingdings.ttf, ZapfDingbats.ttf

    **Script-only families (168):** Al Nile.ttc, Al Tarikh.ttc, AlBayan.ttc, Baghdad.ttc, Bangla MN.ttc, Bangla Sangam MN.ttc, Corsiva.ttc, Damascus.ttc, DecoTypeNaskh.ttc, Devanagari Sangam MN.ttc, DevanagariMT.ttc, Diwan Kufi.ttc, Diwan Thuluth.ttf, EuphemiaCAS.ttc, Farah.ttc, Farisi.ttf, GeezaPro.ttc, Gujarati Sangam MN.ttc, GujaratiMT.ttc, Gurmukhi MN.ttc, Gurmukhi Sangam MN.ttc, Gurmukhi.ttf, Hiragino Sans GB.ttc, ITFDevanagari.ttc, Kailasa.ttc, Kannada MN.ttc, Kannada Sangam MN.ttc, Khmer MN.ttc, Khmer Sangam MN.ttf, KohinoorBangla.ttc, KohinoorGujarati.ttc, KohinoorTelugu.ttc, Kokonor.ttf, KufiStandardGK.ttc, Lao MN.ttc, Lao Sangam MN.ttf, Malayalam MN.ttc, Malayalam Sangam MN.ttc, Mishafi.ttf, Mshtakan.ttc, Muna.ttc, Myanmar MN.ttc, Myanmar Sangam MN.ttc, NISC18030.ttf, Nadeem.ttc, NewPeninimMT.ttc, NotoNastaliq.ttc, NotoSansAdlam-Regular.ttf, NotoSansArmenian.ttc, NotoSansAvestan-Regular.ttf, NotoSansBamum-Regular.ttf, NotoSansBassaVah-Regular.ttf, NotoSansBatak-Regular.ttf, NotoSansBhaiksuki-Regular.ttf, NotoSansBuginese-Regular.ttf, NotoSansBuhid-Regular.ttf, NotoSansCarian-Regular.ttf, NotoSansCaucasianAlbanian-Regular.ttf, NotoSansChakma-Regular.ttf, NotoSansCham-Regular.ttf, NotoSansCoptic-Regular.ttf, NotoSansCuneiform-Regular.ttf, NotoSansCypriot-Regular.ttf, NotoSansDuployan-Regular.ttf, NotoSansEgyptianHieroglyphs-Regular.ttf, NotoSansElbasan-Regular.ttf, NotoSansGlagolitic-Regular.ttf, NotoSansGothic-Regular.ttf, NotoSansGunjalaGondi-Regular.otf, NotoSansHanifiRohingya-Regular.ttf, NotoSansHanunoo-Regular.ttf, NotoSansHatran-Regular.ttf, NotoSansImperialAramaic-Regular.ttf, NotoSansInscriptionalPahlavi-Regular.ttf, NotoSansInscriptionalParthian-Regular.ttf, NotoSansJavanese-Regular.otf, NotoSansKaithi-Regular.ttf, NotoSansKannada.ttc, NotoSansKayahLi-Regular.ttf, NotoSansKharoshthi-Regular.ttf, NotoSansKhojki-Regular.ttf, NotoSansKhudawadi-Regular.ttf, NotoSansLepcha-Regular.ttf, NotoSansLimbu-Regular.ttf, NotoSansLinearA-Regular.ttf, NotoSansLinearB-Regular.ttf, NotoSansLisu-Regular.ttf, NotoSansLycian-Regular.ttf, NotoSansLydian-Regular.ttf, NotoSansMahajani-Regular.ttf, NotoSansMandaic-Regular.ttf, NotoSansManichaean-Regular.ttf, NotoSansMarchen-Regular.ttf, NotoSansMasaramGondi-Regular.otf, NotoSansMeeteiMayek-Regular.ttf, NotoSansMendeKikakui-Regular.ttf, NotoSansMeroitic-Regular.ttf, NotoSansMiao-Regular.ttf, NotoSansModi-Regular.ttf, NotoSansMongolian-Regular.ttf, NotoSansMro-Regular.ttf, NotoSansMultani-Regular.ttf, NotoSansMyanmar.ttc, NotoSansNKo-Regular.ttf, NotoSansNabataean-Regular.ttf, NotoSansNagMundari-Regular.ttf, NotoSansNewTaiLue-Regular.ttf, NotoSansNewa-Regular.ttf, NotoSansOlChiki-Regular.ttf, NotoSansOldHungarian-Regular.ttf, NotoSansOldItalic-Regular.ttf, NotoSansOldNorthArabian-Regular.ttf, NotoSansOldPermic-Regular.ttf, NotoSansOldPersian-Regular.ttf, NotoSansOldSouthArabian-Regular.ttf, NotoSansOldTurkic-Regular.ttf, NotoSansOriya.ttc, NotoSansOsage-Regular.ttf, NotoSansOsmanya-Regular.ttf, NotoSansPahawhHmong-Regular.ttf, NotoSansPalmyrene-Regular.ttf, NotoSansPauCinHau-Regular.ttf, NotoSansPhagsPa-Regular.ttf, NotoSansPhoenician-Regular.ttf, NotoSansPsalterPahlavi-Regular.ttf, NotoSansRejang-Regular.ttf, NotoSansSamaritan-Regular.ttf, NotoSansSaurashtra-Regular.ttf, NotoSansSharada-Regular.ttf, NotoSansSiddham-Regular.otf, NotoSansSoraSompeng-Regular.ttf, NotoSansSundanese-Regular.ttf, NotoSansSunuwar-Regular.otf, NotoSansSylotiNagri-Regular.ttf, NotoSansSyriac-Regular.ttf, NotoSansTagalog-Regular.ttf, NotoSansTagbanwa-Regular.ttf, NotoSansTaiLe-Regular.ttf, NotoSansTaiTham-Regular.ttf, NotoSansTaiViet-Regular.ttf, NotoSansTakri-Regular.ttf, NotoSansThaana-Regular.ttf, NotoSansTifinagh-Regular.otf, NotoSansTirhuta-Regular.ttf, NotoSansUgaritic-Regular.ttf, NotoSansVai-Regular.ttf, NotoSansWancho-Regular.ttf, NotoSansWarangCiti-Regular.ttf, NotoSansYi-Regular.ttf, NotoSerifAhom-Regular.ttf, NotoSerifBalinese-Regular.ttf, NotoSerifMyanmar.ttc, NotoSerifNyiakengPuachueHmong-Regular.ttf, NotoSerifYezidi-Regular.otf, Oriya MN.ttc, Oriya Sangam MN.ttc, Raanana.ttc, STHeiti Light.ttc, STHeiti Medium.ttc, Sana.ttc, Shree714.ttc, Sinhala MN.ttc, Sinhala Sangam MN.ttc, Tamil MN.ttc, Tamil Sangam MN.ttc, Telugu MN.ttc, Telugu Sangam MN.ttc, Waseem.ttc

## Script

Download: [install-edits-fonts.sh](../assets/files/install-edits-fonts.sh)

??? example "Show source"
    ```bash
    --8<-- "content/assets/files/install-edits-fonts.sh"
    ```
