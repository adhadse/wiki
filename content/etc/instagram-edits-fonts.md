# Instagram Edits fonts

Install the fonts from Instagram's **Edits** app on your own machines, so text in DaVinci Resolve / CapCut / etc. matches what you design on the phone.

Edits (`com.instagram.basel` v457) offers **520** entries in its text font picker. I read the list straight from the app over `adb` (the picker exposes each item as `<name> text style` to the accessibility tree), then matched it against Google Fonts.

| | Count |
| --- | --- |
| Fonts in the Edits picker | 520 |
| Matched to a Google Fonts family | 334 entries &rarr; 258 families |
| **Installed by the script** | **187 families, 339 files, ~132 MB** |
| Dropped (script not useful for Latin video text) | 71 families |
| Not downloadable (commercial / third-party) | 186 entries |

## Install

Works on macOS and Linux, safe to re-run (skips files already present).

```bash
curl -fsSL https://wiki.adhadse.com/assets/files/install-edits-fonts.sh | bash
# or download first, then:
bash install-edits-fonts.sh --dry-run     # list what would be installed
bash install-edits-fonts.sh               # install
bash install-edits-fonts.sh --uninstall   # remove everything it installed
```

| OS | Destination |
| --- | --- |
| macOS | `~/Library/Fonts/edits-fonts/` |
| Linux | `~/.local/share/fonts/edits-fonts/` (runs `fc-cache`) |

Restart DaVinci Resolve (or any editor) afterwards. Options: `--dest DIR`, `--jobs N`.

!!! info "Variable fonts"
    Google Fonts ships many families as variable fonts (`Name[wght].ttf`). They work in Resolve on macOS; on Linux, Resolve may show only the default weight.

## What was removed

* Anything whose primary script isn't Latin: Bengali, Gujarati, Kannada, Tamil, most Devanagari, Thai, Korean and Chinese/Japanese families (Anek *, Baloo Bhai/Tamma/Thambi/Da, Noto *Gujarati/Kannada/Tamil*, Hind Madurai/Siliguri, Mukta *, Zen *, ...).
* Latin-capable display faces from those groups were **kept** (Poppins, Baloo 2, Rajdhani, Teko, Kalam, Yatra One, Modak, Kanit, Prompt, Dela Gothic One, ...).
* Symbol / dingbat fonts such as Wingdings are **not in Edits at all**, so there was nothing to remove.

??? note "Dropped families (71)"
    Amiri, Amita, Anek Bangla, Anek Gujarati, Anek Kannada, Anek Tamil, Asar, Athiti, Bai Jamjuree, Baloo Bhai 2, Baloo Da 2, Baloo Tamma 2, Benne, Charm, Charmonman, Chiron Hei HK, Chiron Sung HK, Do Hyeon, Fahkwang, Gajraj One, Gothic A1, Gotu, Hind Madurai, Hind Siliguri, Hubballi, IBM Plex Sans Thai, IBM Plex Sans Thai Looped, Kavivanar, Klee One, Kosugi Maru, LXGW Marker Gothic, Langar, M PLUS Rounded 1c, Mali, Meera Inimai, Mukta, Mukta Malar, Mukta Vaani, New Tegomin, Noto Sans Gujarati, Noto Sans HK, Noto Sans Kannada, Noto Sans Tamil, Noto Serif Gujarati, Noto Serif Kannada, Noto Serif SC, Noto Serif TC, Noto Serif Tamil, Pavanam, Potta One, Pragati Narrow, Pridi, Rampart One, Rasa, Sriracha, Srisakdi, Stick, Sumana, Sunflower, Tiro Bangla, Tiro Tamil, Train One, Trirong, WDXL Lubrifont SC, Yuji Syuku, ZCOOL KuaiLe, Zen Antique, Zen Antique Soft, Zen Kaku Gothic New, Zen Kurenaido, Zen Old Mincho

??? note "Installed families (187)"
    Aboreto, Aguafina Script, Akronim, Albert Sans, Alkatra, Alumni Sans, Anek Latin, Anton, Archivo Black, Arima, Asset, Bad Script, Bakbak One, Baloo 2, Balthazar, Bangers, Barrio, Bebas Neue, Bigshot One, Bodoni Moda, Bona Nova SC, Bowlby One, Bungee, Catamaran, Caveat, Chakra Petch, Chela One, Cherry Bomb One, Chivo, Chonburi, Cinzel, Climate Crisis, Coiny, Comfortaa, Comic Relief, Cormorant, Cormorant Infant, Cormorant SC, Creepster, Crimson Text, DM Sans, Dela Gothic One, DotGothic16, Doto, Dr Sugiyama, EB Garamond, Engagement, Epilogue, Erica One, Estonia, Fjalla One, Fraunces, Freckle Face, Frijole, Fruktur, GFS Neohellenic, Galada, Give You Glory, Glegoo, Goldman, Gorditas, Gravitas One, Hanalei Fill, IBM Plex Sans, Inknut Antiqua, Instrument Serif, Inter, JetBrains Mono, Jua, Kalam, Kanit, Karla, Kavoon, Knewave, Kode Mono, Koulen, League Gothic, Libertinus Math, Lily Script One, Limelight, Lobster, Lobster Two, Loved by the King, Luckiest Guy, Manrope, Mansalva, Margarine, MedievalSharp, Merriweather, Michroma, Miniver, Mitr, Mochiy Pop One, Modak, Monoton, Montserrat, Mr Dafoe, Mrs Sheppards, Mynerve, Norican, Noto Sans, Noto Serif, Noto Serif Display, Nova Square, Nunito, Offside, Oi, Ojuju, Open Sans, Orbit, Oregano, Oswald, Outfit, PT Sans, Pacifico, Pangolin, Parisienne, Patrick Hand, Pattaya, Paytone One, Peralta, Pirata One, Pixelify Sans, Playfair, Playfair Display, Playpen Sans, Plus Jakarta Sans, Poppins, Praise, Press Start 2P, Prompt, Quicksand, Racing Sans One, Rajdhani, Raleway, Reggae One, Rethink Sans, Rhodium Libre, Ribeye, Road Rage, Roboto, Roboto Condensed, Roboto Mono, Roboto Serif, Roboto Slab, Rochester, RocknRoll One, Romanesco, Rosarivo, Rozha One, Rubik, Rubik Dirt, Sacramento, Sancreek, Sarina, Send Flowers, Seymour One, Shadows Into Light, Shantell Sans, Shrikhand, Silkscreen, Slabo 27px, Smooch Sans, Sofia, Sono, Sora, Space Grotesk, Special Elite, Special Gothic Expanded One, Strong, Syne, Tac One, Teko, Tektur, Texturina, Ubuntu, Ubuntu Condensed, Ultra, Unbounded, Uncial Antiqua, VT323, Vesper Libre, Vina Sans, Yatra One, Yesteryear, Ysabeau, Zen Dots

??? warning "Not installable: commercial / third-party fonts (186)"
    These appear in Edits but are not on Google Fonts and have no redistributable source, so the script skips them. Some are Edits' own style presets (Modern Bold, Signature, Mono, Poster, Bubble, Deco, SQUEEZE, Typewriter, Strong, Meme, ...).

    Modern Bold, Signature, Mono, Poster, Bubble, Deco, SQUEEZE, Typewriter, Meme, Elegant, DIRECTIONAL, Literature, Petit Formal, Acid tm reg, Advercase, Airone regular, Alibaba PuHuiTi 3.0 - 55 regular, Alibaba PuHuiTi 3.0 - 115 black, Alimama DongFangDaKai, Alimama FangYuanTi VF, Almoneda bold regular, Amelie fierce, Anek Gujarati Semi Expanded, Anek Kannada Semi Expanded Semi Bold, Ankoku Zonji, Antiga regular, Arita Dotum, Atomic marker, ATPPleasurize regular, ATPStages regular, Attached, Baloo Thambi Extra Bold, Baloo Thambi Semi Bold, Big sexy sans, Black Sans, BLTNorfolk inline, Boomer tm regular, Bootzy condensed tm regular, Boteco, Britti sans regular, Britti sans bold, Britti sans bold ital, Britti sans regular ital, Brown hunter vic regular, Cactus jack regular, Cargo d regular, Ccs belvare light, Celandine, Charli, Cherry tm regular, Chill Round Gothic, Chunko bold, City boy tm regular, Classical calligraphy, Clodice regular, Cobbler bold, Coldia bold, Collidge, Collsmith Regular, Corporate Logo, Crucial noise regular, Dakota rough regular, Danfoe, Danmark, Desire, Dhurandhar, Diagramm black, Diagramm black ital, Diagramm med, Diagramm med italics, Ding heavy, DingTalk JinBuTi, Dreamer bold, Dreamer tm regular, Dripdrop, Edu QLD Hand Med, Emotiq, Ernest, Euljiro, Fairville, Fbs doms regular, Ed fenelton font, Fluffy morning bold, Fragilita regular, GenSenRounded2 TW - H, GenSenRounded2 TW - M, GenYoGothic2 TW - EL, Glacial, Glow Sans SC Compressed Regular, Glow Sans SC Condensed Extra Bold, Goblin tm regular, Grand slam script regular, Gream, Have heart two, Hello sister script, Hernandez niu ultrabold, Higer black, Hopelessromanticsociety regular, Auckland, Auckland ital, Hyper bleach regular, Hyugos dx rounded regular, Hyugos dx rounded oblique regular, Infamous regular, Inktoner regular, Jack stanislav regular, JasonHandwriting4, Jennie, Karben 105 mono medium, Kill Gothic U, Kinkakuji, Kith regular, Knerd filled regular, Kotka bold, La luxes serif pro med, La luxes serif pro med italic, LogoSC Unbounded Sans, Loser tm regular, Lovestruck, Lucidity condensed, Lysergic regular, Magari sb, Magnies, Manteca, Marker, Mirtha display med, Mirtha display med ital, Monigue, Monolog black, Monstera black regular, Monteilga, Moon chief, Motherlane, Mushpit tm regular, Naive sans shake medium regular, Nanum Handwriting, Nanum Square Round, National forest regular, Neue mylon medium, Neue mylon medium ital, New icon script regular, Nigelina, Oddball tm regular, Olivia, Pamors regular, Poool regular, Power grotesk regular, Power grotesk black, Power grotesk black ital, Power grotesk regular ital, Primal sailor regular, Prosecco and baguette font, Psych handlettering bold, Psychoactive regular, Pure psychedelia bold italic, Redwing, Regonia, Reklam semi wide, Samanco, Ccsavagesword regular, Seed, Ccshiver regular, Sign labeling regular, Sltf night WindfallSerif, Smiley Sans, Snippity snap regular, Sp monorium, Stay dreaming, Story tailing 01 regular, Sweetheart, Tallica, Tan the myths, Termina heavy, The editorial method font, Thinker regular, Tomo pillo normal, Total disorder font, Tracklist regular, Trompa normal, Union clan rounded regular, Unytour med, Vector regular, VinPoireFont, Wascally wabbit bold, Ywft black slabbath regular, Ywft expos regular

## Script

Download: [install-edits-fonts.sh](../assets/files/install-edits-fonts.sh)

??? example "Show source"
    ```bash
    --8<-- "content/assets/files/install-edits-fonts.sh"
    ```
