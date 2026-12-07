# Changelog

Builds of `derpy_iron_court.pack`, newest first. The detail behind each entry is in
`docs/history/`. On the Steam Workshop as item 3832328087 since 2026-11-02 (build 7BEF2B95);
builds before that were only ever deployed to the game's `data/` folder. Early builds
recorded a SHA-256 or only a size, not an MD5.

## 2026-12-07 - build 9B6AEA00

Uploaded 2026-12-07 13:31. MD5 `9B6AEA0076E3DE7215B7D0973A841CEE`, 17,603,767 bytes. Build
663B65C0 below with four Lua files changed and 882 images added, the seat art for the 14
confederated Dwarf holds. Thirteen DB tables were rewritten with the same rows. The detail is in
`docs/history/HANDOFF_20261206_IRON_COURT_EDGE_CASES.md`.

- **A wounded lord keeps his place.** A wound gives a character a new CQI, so he lost his
  influence, ambition, seat and province. `IC.reborn` now moves all of it to the new CQI.
  Checked in game.
- **A confederation seats its party.** The court now records who is in each court at turn start,
  so the lords who arrive by confederation are no longer counted as the host's own. Checked in
  game for Chaos Dwarfs and Dwarfs.
- Confederated Dwarf holds have seat colours. A seat's weight comes off the party it was
  credited to. A seat whose holder is gone is freed. Renown draws give the party's culture.
- Switching courts off and on keeps the Book's fired bands and voids an open demand. The
  Governments switch works both ways.
- A party with nowhere to rise dissolves. Bribe, Pledge and the calm offer clear the pressure.
  Provoke is refused on a sworn party. A second battle in one turn counts. Plot odds round toward
  zero. Risings hold no war council. A co-op partner's dead faction is never woken as a rising.
- The MCT relock fires on every close. Vote percentages add up to 100. "1 turn" is singular.
- Harness 1285 checks, 1,520 mutants. Release-tested on the author's 84-mod list as
  `cr_chd_skullstack` in Immortal Empires Expanded: the court seeded 5 of 5 lords with no
  Iron Court error. Only turn 1 was played.

## 2026-11-18 - build 663B65C0

Uploaded 2026-11-18 23:10. MD5 `663B65C02EF25CB3A2074EDD66C54F8A`, 15,534,475 bytes. Build
D6864509 below with two Lua files changed, from a multiplayer desync audit. No confirmed
desync was found; these close the risks it did find. Not run on two machines.

- **Court events resolve in one order on every machine.** Four loops whose `pairs()` order
  decided an outcome now walk the court's slugs sorted (`IC.house_slugs`): which leaderless
  party gets which idle Crown lord, which seceding party takes the first free rebel faction,
  which house gets which rolled name and traits, and the court's total weight, a float sum.
  CA calls `pairs()` order unsafe in multiplayer.
- **A late appointment or governorship is refused where it lands.** A multiplayer click is
  checked on one machine and lands a round trip later, so the `appoint` and `gov` ops now
  refuse a man who holds another post (`busy`) and a province no longer held (`lost`), the
  pickers' own rule in the panel's own words.
- **Opening the edicts no longer marks the court rolled.** That marker is saved and read
  before a roll, and the panel runs on one machine, so `IC.court_rolled` takes a `peek` the
  panel passes. Only a save from before 2026-09-25 could have diverged.
- Harness 1252 checks. The four new ones include a run of the court under two different
  `pairs()` orders; each fix broken on purpose fails its own check. Three mutants whose
  anchors sat on changed lines were re-aimed and are caught; all 1,458 anchors match.
- Tools: `check_lua_api.py` knows `cm:faction_set_total_potential_override_value`, and
  `sync_derpy_hub.py` has the Director's hub tags.

## 2026-11-13 - build D6864509

Uploaded 2026-11-13 09:06. MD5 `D68645097D0F220F1AE7DF7AE57761E4`, 15,532,107 bytes. Build
205EE234 below with one Lua file changed; checked in game on the shipped build and on the fix.

- **Escape works again after closing the court with it.** A Workshop report: once Escape had
  closed the court, the next Escape did nothing until the court was reopened and closed with its
  X. CA's `on_key_press_up` drops a fired key-steal entry but never gives the key back to the
  game; only `release_escape_key_with_callback` calls `steal_escape_key(false)`, once no entry is
  left. `ICUI.hold_esc`'s callback now releases by name first, as CA's own movie player does.
- The harness's Escape stub now models the engine's own flag (on at a steal, off only when a
  release leaves no entry), and the new mutant "Escape closes the court and never gives the key
  back" is caught. Harness 1248 checks.
- Tools: `rpfm_client.py` starts `rpfm_server` headless through the new `rpfm_mcp_bridge.py`;
  the other RPFM tools' docstrings and messages match.

## 2026-11-08 - build 205EE234

Uploaded 2026-11-08 17:20. MD5 `205EE2345C77D67FB52FF734833AA964`, 15,531,692 bytes. Build
14D3A767 below, plus:

- **Governor bonuses no longer stack across the realm** (two Workshop reports: -100%
  Workload, +34 and +60 Control from faction). The governor base bundle sits on one
  province, but its Control and Workload (Dwarfs: growth) were scoped `faction_to_province_own`,
  which on a province bundle reaches every province of the faction, so each governor added
  his bonus everywhere. Measured in game: +50 Control on one province's bundle moved another
  province 0 to 48 in one turn. All base effects are now `province_to_province_own_unseen`:
  CA's edict Control, and for the Dwarfs the commandment growth. CA ships no province-scoped
  Workload, so a Chaos Dwarf governor now eases Labour loss by 5% instead.
- `check_gov_rank_constants` refuses any governor base effect not scoped `province_to_*`,
  proven on both races.
- Checks: harness 1248, 58 governor mutants caught, release gate 0 findings (snapshot
  re-pinned: the 4 junction rows and 1 loc line, all read).

## 2026-11-08 - build 14D3A767

Uploaded 2026-11-08. MD5 `14D3A767777FE01C82D825A0C20DA576`, 15,531,684 bytes. Build
3E6601FF below, plus:

- **The war council's wait and price are on the MCT page** (asked for on the Workshop):
  `war_prep_turns` (1 to 10, default 3) and `plot_council_cost` (0 to 500 in steps of 25,
  default 150), under a new War Council section. No difficulty sets them, so the sliders
  count on every difficulty, as the starting-court ones do. Appended to `IC.TUNE_ORDER`, so a
  save from before them plays on the defaults.
- The Call the War Council text is built at load, before the save's numbers apply, so
  `ICUI.plot_effect` now rewrites its "declared N turns later" from the frozen value.
- Checks: harness 1248 checks, one new (both read on Harsh, an older save falls back, the
  move's text follows the setting for both races). 3 new mutants, all caught. Release gate
  0 findings, MP sim no desyncs.

## 2026-11-08 - build 3E6601FF

Uploaded 2026-11-08. MD5 `3E6601FFE07234DDBAE87FAD236954AC`, 15,530,824 bytes. Build
11275BE2 below, plus:

- **Turn-1 crash with Call Allied Warband (Workshop 2853965122).** Each starting lord the
  court sends to the pool is made as an army and then wounded, and the engine selects every
  army a script makes. That mod's CharacterSelected listener keeps the selected lord until
  the next units panel opens; on a new campaign the intro screen is up, so none opens, and
  the first click of the game ran it on lords the wound had destroyed - freed memory. The
  seeding now removes that mod's waiting listeners before each wound. A no-op without it.
- Seen in game, new Zhatan campaign under intro skip + bridge + Allied Warband + this pack:
  11275BE2 left 6 of its listeners waiting on destroyed lords, all run by the first click
  (no crash in that short list - reading freed memory only crashes once it is reused);
  3E6601FF left 0, and the first click opened Zhatan's panel.
- `check_ic_release.py` read the live pack from `data/`, which the Workshop move removed;
  it reads the Workshop copy now.
- Checks: harness 1247 checks, one new (no seeded lord is wounded while that listener is
  waiting); its 2 new mutants caught. The full mutant run was not repeated. Release gate 0
  findings; all 13 tables row-identical to 11275BE2, only `zzz_derpy_iron_court.lua` moved.

## 2026-11-07 - build 11275BE2

Uploaded 2026-11-07. MD5 `11275BE221C4640094F5274DD2F64A60`, 15,530,223 bytes. Build
5DA3DF5E below, plus:

- **Crash when selecting a settlement.** The edict check kept the SettlementSelected event's
  region and read it 0.1 s and 0.5 s later, a native crash once that memory was reused
  (seen after taking settlements). It keeps the region key and looks the region up when the
  callback runs. The harness holds the callbacks until the event is over; a mutant that keeps
  the region is caught.

## 2026-11-02 - build 5DA3DF5E

Uploaded 2026-11-02. MD5 `5DA3DF5E34EA06288E8F8897933BCA8D`, 15,529,894 bytes. Build
7BEF2B95 below, plus:

- **The court button was missing for all of turn 1** on a new campaign: placing it gave up
  during CA's intro cutscene. It is placed again on `ScriptEventCampaignIntroComplete`.
- An office's requirement cell cut two-digit ranks: the cell is 122 wide and the button 84.
- Names in office cells were cut at the first word: `ICUI.cut_text` measures with
  `WidthOfTextLine`, which matches the drawn width.
- "+0 of 1 strength" reads "strength 0 of 1".
- Checks: harness 1246 checks; mutants for the intro listener and the cut metric caught.

## 2026-11-02 - build 7BEF2B95

Built 2026-11-02. MD5 `7BEF2B9508E74B407E0812DDBCB48BC0`, 15,529,381 bytes. Not seen in
game yet. Build 75D3F280 below, plus:

- **No more "Trait Removed" cards.** Every trait the court took off one of your men (a
  party trait, an office title, a corrected trade or birthplace) raised CA's "Trait Removed"
  card, which has no accept button. A party leaving or splitting moved several at once, and an
  old save raised 8 to 14 on load. The court now shuts that one event for its own removals
  and opens it again a second later, so CA's own trait cards still show.
- Checks: harness 1245 checks, two new: no removal anywhere in the run is made with the card
  open, and the event is shut, then opened after the last removal and never in the middle of
  the first-turn lord seeding. 1,450 mutants, every anchor matching; the six new ones and the
  eight re-aimed at the removals all caught. Release gate 0 findings (no table or loc moved).

## 2026-11-02 - build 75D3F280

Deployed 2026-11-02. MD5 `75D3F28039905414B4EDD10D426F3CFF`, 15,528,675 bytes. Seen in game
the same evening. Build CB7E4918 below, plus:

- **Tooltips laid out line by line.** Effects one to a line, boons green and drawbacks red,
  instead of a comma run: the governor picker, the culture and office traits, the government.
  Stats as "Influence: 5" and "Holds: None", not "5 influence. Holds: None." Trait conditions
  as a list ("No seat: 0", "One seat: -1"). A party's provinces one to a line. Every
  multi-sentence tooltip one sentence to a line. Feuds count turns left, not a turn number.
- The governor picker's first line now says "Culture:", so a culture is not read as a province.
- Generated text can now carry line breaks into the pack.
- Checks: harness 1243 checks; 1,444 mutants, every anchor matching, the 25 aimed at the
  changed lines all caught; release gate 0 findings, snapshot re-pinned after reading the 140
  moved lines (effect lists and the "Culture:" prefix only, every figure unchanged);
  multiplayer simulator no desync.
- Seen in game: the picker, pin, crest, party, trait and government tooltips; the two warning
  cards; the Help tab's new lines; four turns of AI war votes, none on its own kind; and a
  battle where the counting-down party's army showed "Other: -8" leadership in CA's own
  breakdown.

## 2026-11-02 - build CB7E4918

Deployed 2026-11-02, once the game closed. MD5 `CB7E4918B5EC6BF23C90C5EA38FD35EC`, 15,515,916
bytes. Seen in game the same evening in build 75D3F280 above. Build 69AB38E7 below, plus:

- **Rival courts never vote for war on their own kind.** In game, Thorgrim's court picked
  Zhufbar and Karak Kadrin's passed a war on it. A rival court now refuses a target of its own
  race. Your own court still may.
- **The whole mod's text rewritten.** 383 loc lines and about 130 panel, Help and settings
  strings. Trait, bundle and party text stays in the world: no "unless" clauses, no
  "legendary character" or "faction leader", no settings, turn numbers or map names. The rules
  those lines used to carry now sit in the Help tab: the ruler and legends sit with the Crown,
  no party leaves in the first turns, home-province bonuses only on the Old World map. One
  sentence to a line, no semicolon chains, no em dashes. Each culture's governor bundle now
  says how that culture governs instead of "The Clerk's way of governing."
- Event cards can no longer name a turn number, a setting or an exception: the generator
  refuses the build.
- Checks: harness 1243 checks; 1,444 mutants, every anchor matching (the new kin mutant and the
  three re-aimed text mutants caught); release gate 0 findings, snapshot re-pinned to
  `CB7E4918` after reading every moved line; multiplayer simulator no desync.

## 2026-11-02 - build 69AB38E7

Deployed 2026-11-02. MD5 `69AB38E71359EB126DD6CDBAB912DBCB`, 15,562,366 bytes. Seen in game the
same afternoon: every new feature worked, and the run found the kin bug fixed in CB7E4918.

- **Rival courts vote on wars.** An AI court's parties put wars on neighbouring factions to its
  war council, and a war it passes is declared 3 turns later, the same as yours. Never on a
  player, never by a rising. Players who have met the court get a Record line. New MCT switch
  "Rival courts vote on wars".
- **Rival courts grant claims.** Taking a new province raises claims in AI courts too, and the
  ruler grants one at once, to the least loyal claimant.
- **Disloyal armies.** An army led by a rival party's lord loses 4 leadership while that party
  is at or under the line where it would leave (20 on Default), and 8 while it counts down.
  Secure Loyalty takes the heavier one off at once. Every court, the player's and the AI's. New
  MCT switch "Disloyal armies". The countdown card says so.
- Checks: harness 1243 checks; 1,443 mutants (the 27 new war, claim and army mutants run
  clean); release gate 0 findings, snapshot re-pinned to `1BB222C5` for the 4 new bundles and
  their loc; multiplayer simulator no desync.

## 2026-10-24 - build 1589E7FC

Deployed 2026-10-24. MD5 `1589E7FCB6997529E51827AEDFD81C42`, 15,550,824 bytes. Not seen in game yet. The four author
decisions from the 10-19 live test (`docs/history/LIVE_TEST_20261019_IRON_COURT_WAR_CLAIMS_SECRETS.md`,
"For the author to decide").

- **A secret no longer breaks the party it is spent on.** A blackmail use (votes, demand, scheme,
  countdown) whose 5 loyalty would take the party to 0 is refused, "Would Break". Expose is still
  allowed; its button reads "Break Them" and its tooltip says the party leaves next turn.
- **No line claims a loss nobody took.** Each war line that says parties lost loyalty now records
  how many paid and says "No party..." when none did: the overrule and call-off notices, and the
  call-off, bypass, treaty-ended vote and broken-war lines. The unasked-war and peace lines name
  only the side that moved. Lines from older saves keep their old words.
- **An overrule writes one line.** Overruling a law or a war vote no longer adds "the court
  passed/failed" or raises the court's vote card; a war overrule keeps its "declared on turn N".
- **A planned war started early on a turn the court declared its own war** now clears and gets its
  Record line, instead of staying on Petitions with a paid Call Off.
- Checks: harness 1238 checks; 1,418 mutants (the 135 war, secret and law mutants run clean); the
  release gate re-run with the saved pack. No DB row or loc line moved.

## 2026-10-19 - build 58D5347C

Deployed 2026-10-19. MD5 `58D5347C248BB2866EEE452C3142FCC5`, 15,545,769 bytes. Seen in game the
same day, in a Chaos Dwarf court (turns 1 to 8) and a Dwarf court
(`docs/history/LIVE_TEST_20261019_IRON_COURT_WAR_CLAIMS_SECRETS.md`). Design in
`docs/design/2026-10-17-iron-court-war-claims-secrets-design.md`, plan in
`docs/plans/2026-10-17-iron-court-war-claims-secrets.md`.

- **The war council.** You or a party put a war on a faction to the court, which votes on it the
  way it votes on laws. A passed war is declared 3 turns later. You can overrule the vote or call
  the war off, for gold or influence. A Dwarf court can also name a faction in the Book of
  Grudges.
- **Claims on conquest.** Taking a province new to the court makes up to three rival parties
  claim its governorship, granted or refused on the Petitions tab.
- **Secrets.** Dig for Secrets finds leverage on one party, spent once on its votes, its demand,
  its scheme, its countdown to leave, or to expose it.
- MCT switches "War council" and "Claims on conquest".
- Checks: harness 1234 checks; 1,385 mutants; the release snapshot re-pinned after every moved
  line was read (64 rows and 32 loc lines added, nothing moved).
- Known, for the author: spending a secret on a party at 5 loyalty or less takes it to the
  breaking point, which the countdown's protection does not hold off. The overrule notice and
  the bypass Record line claim losses when no party was against.

## 2026-10-16 - build F5CF88CB

Deployed 2026-10-16. MD5
`F5CF88CB2BA7DB5414BA4578124C1E73`, 15,373,891 bytes. Not yet seen in game.

- **Player text made true.** An antislop audit of every trait, bundle, event, Help line,
  tooltip and MCT setting found 74 problems, 24 of them statements that were false about the
  game. All 74 are fixed, along with 6 of 7 more found by a final review. Examples: the origin
  trait said it had no effect at court; Ride the Circuit said Control where it adds loyalty; the
  MCT gave Chaos Dwarf numbers to Dwarf courts.
- **The Taur'ruk trade goes only to Bull Centaur Taur'ruks.** Before, any Priesthood man could
  be told he was half bull. Old saves are converted once, inside the same party.
- **Dwarf courts say "the Crown" and name their own moves.** The action bar reads Insult and Cast
  Out; the purge button is 20 px wider on both races so the name fits.
- Checks: harness 1155 checks; 1,287 mutants, all anchored; the release snapshot re-pinned after
  every moved line was read.

## 2026-10-16 - build 32BF4AC6

Deployed 2026-10-16. MD5 `32BF4AC6290C640F253E8CDE78025C59`, 15,310,138 bytes. Not yet seen in
game. Design in `docs/design/2026-10-15-iron-court-cultures-design.md`, plan in
`docs/plans/2026-10-15-iron-court-cultures.md`.

- **Cultures.** Every lord is dealt one of eight cultures a race, in place of the old rolled
  birthplaces. A governor's culture sets his province effects, stronger in a province his
  culture calls home on the Old World map and costing Control in another culture's home. It
  feeds a main and a side party, and gives each man a stance on laws, so a party's loyalty
  moves by how its men voted.
- **Karak Kadrin's men in the Dwarf Legion are Slayers**, on every path a man is dealt a trade.
- **The hub's left bar.** The hub copy (version 6) sits in CA's top-left menu bar when
  `derpy_hub_left_bar.pack` is installed.
- Checks: harness 1149 checks; 1,269 mutants.

## 2026-10-11 - build B0B772A9

Deployed 2026-10-11. MD5 `B0B772A909B6E5EBE318E64349AD596F`, 15,197,299 bytes. Only the hub's
copy changed from 43D8B246. Not yet seen in game.

- **The shared HUD button hides off the main screen.** The Derpy HUD hub (version 5,
  `derpy_hub_ic.lua`) hides itself, its column and a lone opener button while a panel on CA's
  own blocking list is open (diplomacy, technology, character details, the Escape menu, the
  Tower of Zharr) or the resource strip has slid away for a cutscene or the end of turn, and
  brings back only what it hid. The other mods' copies carry the same change; the newest copy
  serves them all.
- Checks: four new `_hub_harness.lua` checks; six mutants of the new code caught.

## 2026-10-10 - build 43D8B246

Deployed 2026-10-10. MD5 `43D8B246001F6432A134CCA166DF9635`, 15,194,884 bytes. Includes
build 633093F9, deployed earlier the same day and not recorded here. Not yet seen in game.

- **Event cards read the way CA's do.** The large line under a card's title is now a short
  subtitle and the sentences sit in the box below; the body used to fill the large line over
  a one-word box ("Failure"). All 38 events rewritten.
- **An office's name is the subtitle.** When one office is involved, `IC.raise_feed` puts its
  title in the large line; a deed line from `party_drawn` goes in the box. `IC.EVENTS`'s
  third field now says which slot a caller's key fills.
- **No more empty black box.** An event with no `_secondary` key passed `""` whenever two
  offices were involved, which draws an empty plate. Every event now ships both keys.
- **Two statements corrected.** A term running out does not anger the holder's party, and a
  split starts at low loyalty, not when it runs out.
- **The click listeners leave core's queue altogether.** Moving them to the front was not
  enough: `core:event_callback` tests every listener's condition before calling any
  callback, so one mod's throwing condition still dropped the click. `ICUI.click_first`
  moves the four into `events.ComponentLClickUp`, wrapped so they never throw into the
  engine.
- Checks: generator check 16j (subtitle length, no full stop, non-empty body), harness
  1,093 checks, three new mutants; `check_ic_release.py` re-pinned to the reviewed text.

## 2026-10-09 - build 481F17DB

Deployed 2026-10-09. MD5 `481F17DBFA258CAEFF8FB478AAC34B50`, 15,189,159 bytes. Includes the
two builds deployed earlier the same day that were not recorded here. Not yet seen in game.

- **The court's buttons work when another mod's click script has an error.** Since game patch
  9.1 one mod's `ComponentLClickUp` listener that throws stops every listener queued behind
  it. The court's four click listeners now move to the front of that queue at the first tick,
  and the two with real bodies (`ic_click`, `ic_map_click`) run under `pcall`, so they cannot
  block other mods' clicks in turn. A failed click writes a line through `IC.warn`.
- **Closing MCT no longer throws a script error** after leaving the court's settings page.
- Player text: the trait tooltip, the help page and three warnings rewritten (antislop pass
  006).
- Harness: 1,093 checks, one new for the click queue.

## 2026-10-09 - build 14D517DD

Deployed 2026-10-09. MD5 `14D517DD1951F8FDBC626706538718AA`, 15,185,867 bytes. A cleanup pass
against an outside audit of the text, the colours and the comments. Not yet seen in game.

- **Refused buttons grey out on a Chaos Dwarf court too.** They kept CA's red plate with red
  text and looked clickable.
- Warning text on list rows is readable: the row wash is darker, and the release gate now
  measures every ink, not only cream.
- Empty pickers and an empty mission list say why they are empty and what to do.
- Dial crests, Governors plates and the pager no longer click with nothing behind them.
- A held seat's rim is still; only a term ending this turn or next breathes. The government
  icon glows only while the court is moving toward a new government.
- Section headings are 24px against 20px card names. Government cards are left-aligned
  under a centred name.
- "Change Doctrine" is now "New Government"; "-> 5/6" reads "5 of 6"; "lvl" reads "rank".
- "Overseer" is now "Governor" on the party cards and the Governors list.
- An empty seat says "Vacant" once and shows what the seat grants when filled. The waiting
  line ("Last holder waits 3 turns") no longer overruns its cell.
- The law vote bar uses CA's own green and red.
- Mission and event text: "Its card names both" rewritten.
- README and docs: the move, slider and switch counts corrected.
- Code comments: dates, plan references and history notes cut to the rule they carry.
  Every file compared code-identical before and after.

## 2026-10-06 - build F4CF5CA4

Deployed 2026-10-06. MD5 `F4CF5CA4DFA28C4FF9638E42B8BE3EA3`, 15,087,079 bytes. Covers the Dwarf
work's phase builds since F4C63911. The detail is in
`docs/history/HANDOFF_20261006_IRON_COURT_DWARFS_RELEASE.md`; the design in
`docs/design/2026-10-04-iron-court-dwarfs-design.md`. Not yet seen in game.

- **Dwarf factions get an Iron Court** in the same pack: Dwarf parties, offices, governments,
  laws, moves, names and art. The Chaos Dwarf court is unchanged, row for row.
- **Grudges inside the court**, -1 loyalty a turn each, up to 4 a party; Pay the Weregild settles one.
- **Kin of the Karak**: +1 loyalty a turn for every party; secession countdowns 1.5 times as long.
- **The Book of Grudges**: the Court tab names the top three factions; relations sour once
  per band at 500, 1,000 and 2,000.
- **Seats in the Great Hall** round the faction leader's throne, in CA's Book of Grudges look.
- **MCT switch "Dwarf courts"**, live.
- Tests: two fifty-turn both-races scenarios and the switch-off in the harness;
  `tools/check_ic_release.py`, the release gate (both races at three screens, the saved pack
  read back with RPFM shut).

## 2026-10-04 - build F4C63911

Deployed 2026-10-04. MD5 `F4C6391183A7AA76309558640068318B`, 10,914,962 bytes. Covers builds
E64B290E and 6DE3D85C on the way. The detail is in `docs/history/HANDOFF_20261004_IRON_COURT_UI_POLISH.md`.
Not yet seen in game.

- **The government in force glows.** A Hell-Forge heat glow breathes behind its icon, and
  choosing a new government bursts there.
- **The chosen party card and the chosen law card breathe.** The laws in force stay still.
- **The government chooser sits centred down the page.**
- **Law card text moved in from the edge** (10 to 14px).
- The preview tool no longer draws the government line on every tab, a blank Fill button, two
  footers on Intrigue or "0 seats filled". The panel itself was right each time.

## 2026-10-03 - build 05C8F762

Deployed 2026-10-03. MD5 `05C8F762FB6CEEDC5F129E10B88468C0`, 10,911,050 bytes. The detail is in section 5 of `docs/history/HANDOFF_20261003_IRON_COURT_BAR_BORDER_AND_LIVE_CHECKS.md`. Not yet seen in game.

- **The vote screen's buttons fit their words.** The bottom box has two rows: Your side and
  Decide it now on the first, Your support on the second. Sized for 1600x900 too.
- **A bronze border on the vote screen's support bar.**
- **The bar's labels follow the bar.** Nay ends where the bar ends; Abstaining sits over the
  abstaining share and never runs into the Aye or Nay figures.
- Check 20k now allows a tab-art button only the room between its skull caps, which is why it
  had passed the overrunning labels.

## 2026-10-03 - build 65333E8C

Deployed 2026-10-03. MD5 `65333E8C28459E66362D743F49D8D149`, 10,907,906 bytes. Seen working in game.

- **A bronze border on the laws board's projection bar.**

## 2026-10-03 - build 47E345D7

Deployed 2026-10-03. MD5 `47E345D79E8A73A91678AA69681CFA54`, 10,905,484 bytes. The detail is in section 10 of `docs/history/HANDOFF_20261002_IRON_COURT_GOVERNMENTS.md`.

- **Fewer rivals by default.** Default now rolls two rival parties (was three) and Harsh
  three (was four). Ruthless is renamed Political Chaos and keeps five; Gentle keeps one.
  Saved MCT choices carry over. Only a new court rolls the new size.

## 2026-10-03 - build 74A26316

Deployed 2026-10-03. MD5 `74A26316F0D07B1037DDDF3AB5F2BD9E`, 10,905,465 bytes.

- **No growth anywhere in the court.** Chaos Dwarfs have no use for it. Rule of the High
  Priest now gives Conclave Influence +10%, a Priesthood governor's province gets Control +3
  from its slaves, every governor's base gives 5% less workload, and the Iron Grip and
  Court Is Not Yours bands give and take 5% Conclave Influence.

## 2026-10-03 - build 5B9242D2

Deployed 2026-10-03. MD5 `5B9242D26288231C6398B588C0B70334`, 10,905,241 bytes.

- **Sharper government pictures.** The six card pictures ship at 224px, upscaled from CA's
  72px tech icons, instead of being stretched by the game.
- **The Offices tab's title reads THE ZIGGURAT OF ZHARR.**
- **The laws board shows its projection as a bar** under the percentages: aye in green from
  the left, nay in red from the right, the grey between is the share that would abstain.

## 2026-10-03 - build A08AC983

Deployed 2026-10-03. MD5 `A08AC9837D3B9858F776367AA43F42C3`, 10,464,837 bytes.

- **Change Doctrine opens five cards** centred on the screen, one per other government:
  its picture, rule, effect, who it pleases and angers in this court, and a Choose button
  with the price or, in red, why not. A title above names the government in force.
- **Absent parties are greyed out on the laws tab.** A party not at this court shows a grey
  crest on the law cards and in the side pane.
- **A title on the ziggurat** on the Offices tab.

## 2026-10-03 - build CE214EAB

Deployed 2026-10-03. MD5 `CE214EABA038799178CC4F19D2485DC5`, 10,223,228 bytes.

- **The laws tab's category names are titles**, centred over each column on the heading
  plate the Intrigue tab uses.
- Five small laws fixes from the final review, and the Help page explains that a man you
  win over keeps his side for the whole vote.

## 2026-10-03 - build F745426B

Deployed 2026-10-03. MD5 `F745426B3FAFFB1835CFB873524F7FE5`, 10,240,710 bytes.

- The laws review's three fixes, the day after the first laws build.

## 2026-10-02 - build 57B2FFB9

Deployed 2026-10-02. MD5 `57B2FFB9EA89AF241C5B5A2A73DAE18A`, 10,240,072 bytes. The detail is in section 9 of `docs/history/HANDOFF_20261002_IRON_COURT_GOVERNMENTS.md`.

- **Laws and votes.** A seventh tab, Laws: four categories (Labour, Tribute, Worship and
  War) of five laws each, one in force per category, each with real effects and a party
  for and against it. Propose a law for 150 influence, or a party proposes one; the vote
  runs two turns. Every man votes with his own influence on his party's line. Push your
  side, win individual men over, or overrule the vote. Live switch: Laws.

## 2026-10-02 - build E23D3F9D

Deployed 2026-10-02. MD5 `E23D3F9D63B078E1AD31303E4D9BE80D`, 9,808,319 bytes. The detail is in section 8 of `docs/history/HANDOFF_20261002_IRON_COURT_GOVERNMENTS.md`.

- **Deeds move the court.** Battles, Hell-Forge work, Tower rites and temples, slaves and
  razing, convoys and research give the matching party renown that counts towards its
  share and fades. A party not at court that reaches 15 renown takes the next lord you
  recruit. Live switch: Your deeds move the court.

## 2026-10-02 - build EAC30CC3

Deployed 2026-10-02. MD5 `EAC30CC3AF185453B2B2036A38E8C17E`, 9,787,587 bytes.

- **Each government wears its own picture**, on the Court tab, in the chooser and on its
  effect bundle.

## 2026-10-02 - build FA9EED2D

Deployed 2026-10-02. MD5 `FA9EED2DB157D4861454D1D06A1E9EC1`, 9,786,887 bytes.

- **The government line is labelled** "Government: <name>".

## 2026-10-02 - build FEA1936D

Deployed 2026-10-02. MD5 `FEA1936DC34023ABE1131A10F99F3A40`, 9,786,842 bytes. The detail is in sections 1-5 of `docs/history/HANDOFF_20261002_IRON_COURT_GOVERNMENTS.md`.

- **Six governments.** The Conclave, Rule of the High Priest, Rule of the Daemonsmiths,
  Command of the Legion, Rule of the Slave-Lords and the Convoy Concern. Each changes one
  rule of the court and gives a faction-wide effect, and each house starts with its lore's.
  A leading rival party asks for its own on the Petitions tab: accept, or hold the old one
  at a rising price. Change Doctrine forces one for influence, the dropped government's
  loyalty and a cooldown. Live switches: Governments, and Governments change with the court.

## 2026-10-02 - build 9A66C3C8

Deployed 2026-10-02. MD5 `9A66C3C84E95594D2CEF5F888C1C5BE7`, 9,741,137 bytes, 1,797 files.
The detail is in section 8 of `docs/history/HANDOFF_20261002_IRON_COURT_KNOWN_BUG_PASS.md`.

- **The Governors column scrolls without redrawing.** Every entry's card is drawn once, under
  one holder inside the list's clip window, and scrolling only moves the holder, every frame.
  Before, seven cards were redrawn for each new scroll position, which on the Zharr Exchange
  measured 25-200ms a redraw. Card lines already on screen are no longer rewritten on a refresh.
- Fixed: backing out of a candidate list the same length as the Provinces list brought
  the Provinces list back still scrolled.

## 2026-10-02 - build DE2E446C

Deployed 2026-10-02. MD5 `DE2E446C25A72A486CF08BFF0D99E183`, 9,738,989 bytes, 1,797 files. The detail is in
`docs/history/HANDOFF_20261002_IRON_COURT_KNOWN_BUG_PASS.md`.

- **Fixed: three silent sounds.** Appointing a governor, removing one and dismissing an officer
  played nothing: their names were engine hook keys, not sound events. A new check holds every
  sound name in the court's scripts to the game's list of sound events.
- **A rising with no free rebel faction wakes a dead house.** With all four rebel factions
  already in use, a party that secedes now rises under a dead or confederated Chaos Dwarf house,
  flying that house's banner under the party's name. It joins a running rebellion only when
  every house is alive.
- **Rebels are disliked as well as disliking.** Each step of the souring that follows a
  secession now moves both sides' regard. Before, it moved only the other side's, and so always
  ran its full thirty steps.
- **Fixed: governing a province re-enabled edicts the game had locked.** Only the edict buttons
  the court disabled are re-enabled now.
- Smaller fixes: an office card's confirmation pulse no longer touches a card the court has
  closed; the Send Diplomats check stops searching once it finds the faction.

## 2026-10-01 - build 3FBD2B1A

Deployed 2026-10-01. The detail is in section 13 of
`docs/history/HANDOFF_20260930_IRON_COURT_GOVERNORS_MAP.md`.

- **The Governors column scrolls.** CA's own scrolling list, with the mouse wheel and a slider,
  on all three pages; the pager is gone.
- **Candidates sort** by Available, Rank or Influence.
- Text pass against CA's own writing style: about seventy strings rewritten, "overseer"
  became "governor" and "house" became "party" wherever they meant the court's role.

## 2026-10-01 - build 92AF83D6

Deployed 2026-10-01. MD5 `92AF83D6CE748B6E9A2565F53DAAC8A1`, 9,740,671 bytes, 1,795 files.

- **One top-bar button for the author's mods.** With two or more of The Iron Court, The Great
  Guilds and the Zharr Exchange installed, one button beside the top bar replaces their
  three. Hovering it unfolds their buttons in a column on a plate; moving away folds them
  back. With one of them installed, nothing changes. The same hub file ships in each mod,
  and the newest copy serves all three. Detail: `docs/history/HANDOFF_20261001_HUD_HUB_PLAN.md`.
- **The party highlight survives a zoom.** Zooming the map out and back in used to drop the
  Governors tab's party highlight. It now comes back once the camera stops.

## 2026-10-01 - build 88EE51F2

Deployed 2026-10-01. MD5 `88EE51F2B29F6BC21F3A0CD37A703062`, 9,702,675 bytes, 1,791 files.
The detail is in section 12 of `docs/history/HANDOFF_20260930_IRON_COURT_GOVERNORS_MAP.md`.

- **A party's provinces light up.** Choosing a party on the Governors tab's Parties page lights
  the regions it governs with CA's own map overlay (mode 13, the engine's one highlight: it takes
  no colour, so there is no colour per party). "No governor" lights the ungoverned provinces.
  Clearing the choice, another page, another tab or closing the court turns it off, and the
  court only turns off an overlay it lit. Probed in game first; seen working with the court open.
- **New setting: settlement levels per point of governor weight.** A Custom slider, 1 to 5,
  default 2, the rule as it shipped. Every difficulty keeps 2, and an older save plays at 2.
- Harness 853 -> 855 checks, 958 -> 965 mutants, 0 unexplained.

## 2026-10-01 - build 032D28A3

Deployed 2026-10-01. MD5 `032D28A37A873CFDEF0772E67AB0F891`, 9,700,060 bytes, 1,791 files. It
gathers three builds after 780A41C5, all from the author's in-game look at the Governors tab:
BCD7264A, 5D2C688C and this one. The detail is in sections 9 to 11 of
`docs/history/HANDOFF_20260930_IRON_COURT_GOVERNORS_MAP.md`.

- **The Governors strip and labels are no longer stretched.** The top strip and footer slice
  CA's plate with its own rail thickness, so the section line no longer sits on a rail, and
  "Parties" and "Provinces" fit their fields.
- **The Governors column runs the full height of the screen.** CA's side panel art is a whole
  screen tall. Squeezed between the strip and the footer, it left the map showing under the
  column whenever the footer was hidden. Its title is back at CA's 90px, spikes whole.
- **Party rows start their text beside the crest**, not where a portrait's text would start.
  A row with no loyalty icon lines its third line up with the other two.
- **The Offices tab stands on a ziggurat**: a stepped tower behind the office cards, one tier
  per row of seats.
- New checks: the strip's rails, the column's full height and its stack, the ziggurat behind
  every card, and the Parties rows' line positions.
- Harness 852 -> 853 checks, 954 -> 958 mutants, 0 unexplained.

## 2026-10-01 - build 780A41C5

Deployed 2026-10-01. MD5 `780A41C5E6826840A6E261564ECC2313`, 9,686,440 bytes, 1,790 files. It
gathers every build since CCF16A5E: the party map finished (1C3AEB24), then the Governors map
plan's seven tasks and its final review (AE791478), then a cleanup. The detail is in
`docs/history/HANDOFF_20260930_IRON_COURT_PARTY_MAP.md` and
`docs/history/HANDOFF_20260930_IRON_COURT_GOVERNORS_MAP.md`; the plan is in `docs/plans/` and
the spec in `docs/design/`.

- **The Governors tab is the map.** It clears the court's backdrop so the live campaign map
  shows through, with the court still open and the camera free. Each province you hold wears
  CA's Chaos Dwarf map pin: the governor's face masked round, his party's colour as a ring and
  across the name plate, his party's flag, and the province's loyalty. A click opens the
  governor picker. The Map tab, which closed the court to show the same markers, is gone.
- **A column beside the map.** Parties (what each governs and would take if it walked out,
  ringed in red when chosen), Provinces (sortable, paged, the camera moves to the one chosen,
  a check to appoint and a cross to release) and Candidates (the governor picker as cards; a
  man the court would refuse is drawn greyed with the reason first).
- **Weight from developed provinces.** A governorship gives its party one weight for every two
  settlement levels in the province, at least one, instead of a flat 3, earned one step a turn.
  An older save's governors count in full.
- **Turn 1** puts a leaderless party's lord in the recruitment pool, not in the field, and a
  lord hired from it starts at the court's recruit rank.
- **Make Peace** fits its button and has its own tooltip; **Escape** closes the court first.
- Found by the final review: each redraw of the Governors tab asked every party what it
  would take once per pin and once per row, a freeze of seconds per click in a large realm.
  It is now once per redraw. The column row's lines crossed its frame; a rail check measured off
  CA's art now refuses that.
- Cleanup: the old Governors list's row rim, its empty-seat branch and its column headers
  are removed, with the rim's art.
- Harness 804 -> 852 checks, 833 -> 954 mutants, 0 unexplained. Owed in game: CA's own map
  tooltips with the court open, and whether a settlement click reaches the settlement.

## 2026-09-29 - build CCF16A5E

Deployed 2026-09-29. MD5 `CCF16A5E6C166FD8DE703E9C7D1185CD`, 9,605,693 bytes, 1,761 files. It
gathers three builds since B4BC1409: D3712F85 (the grace period), A06C68A6 (the party map's
first slice) and the civil missions. The detail is in sections 8 to 10 of
`docs/history/HANDOFF_20260929_IRON_COURT_FULL_SWEEP.md`; the plans are in `docs/plans/` and
the specs in `docs/design/`.

- **A quiet start** (D3712F85). For the first 10 turns no party can break with you and your
  own party cannot split; Provoke is refused until then. A fixed value, not a setting, so the
  save format did not change.
- **Civil missions.** A fifth Intrigue column. Send an Envoy (120 influence) to one of your
  provinces for five turns of +6 control, +20% armaments, +20% raw materials or 15% fewer
  labourers lost: four new effect bundles whose values the generator reads out of
  `IC.TUNE`. Send Diplomats (100 influence) to a faction you have met for +4 on CA's -6..+6
  diplomatic bonus; that faction then rests for five turns, the court string's new
  thirteenth section.
- **Shorter move cards.** Five columns left 17 of 18 cards overflowing, so every flavour
  line was cut to one short sentence and three names shortened (Recall Governors,
  Blood-Oath, Embezzle). Every number and effect sentence is unchanged.
- **The Map tab, a first slice** (A06C68A6), not yet checked in game: it closes the court
  and pins a party-coloured marker to each province you hold on the live campaign map, with
  CA's own world-space callbacks. Choosing a party, clicking a marker and closing on turn end
  are still to come.
- Found by the final review: the Diplomats bonus was first written with its factions the
  wrong way round, which would have raised your regard for them instead of theirs for you.
  All five of CA's own calls put the one who acts first; fixed before this build left the
  author's machine.
- Harness 786 -> 804 checks, 798 -> 833 mutants, 0 unexplained.
  `check_lua_undeclared.py` now counts every target of a one-line multi-assignment as
  declared.

## 2026-09-29 - build B4BC1409

Deployed 2026-09-29. MD5 `B4BC14091DDAF79F835B5796FE46F8CB`, 9,498,698 bytes. It gathers
16E76FC3 (the four leftovers after 1BE494B4) and a full sweep of the mod: every check re-run,
the game's script logs read, and five fresh code reviewers. The detail is in the last addendum
of `docs/history/HANDOFF_20260925_IRON_COURT_MCT_MULTIPLAYER.md` (16E76FC3) and in
`docs/history/HANDOFF_20260929_IRON_COURT_FULL_SWEEP.md` (the sweep).

- The four leftovers (16E76FC3): a new campaign or a confederation no longer opens on a
  Trait Gained card for every man; a plot that lands bursts over its target's card; a gift
  says the loyalty it really gives; a governor's tooltip says control.
- **Confederation fixed.** Absorbing a Chaos Dwarf faction whose own court had run a turn
  added no party at all: its men already wore a birthplace, and the stamp refused them all.
- **No text read inside a turn handler.** The court button's tooltip was written from every
  faction's turn start when the button moved, and from the player's turn end through
  closing the court; reading the game's text there is a known first-turn crash.
- **Rival plots at the player's odds.** They paid before the odds were read, so every party
  move rolled worse than the same move made by the player (unseat 50% -> 28%).
- **Weight follows a split.** Seats held by men who leave in a Crown split move their weight
  to the new party instead of staying with the Crown for good.
- The rest (fourteen more, all in the patch notes): the control bonus now changes on the
  turn a split moves it; a breaking party reads SECEDES 1 whatever its count or business; the
  page counter reaches the last page; PLOTTING only where a party can plot; the Forge
  Accident card says 38, not 30; Refuse on a post already given away is a refusal; an offer
  about a departed party goes with it; rebellions sour relations only as far as intended (the
  call took a faction key, as CA's own script shows, and the test stub had demanded the
  interface); a purged party's office title and burst; a released province logged twice;
  news naming confederate parties; a late multiplayer answer; 24 script-log errors on every
  launch from the loading screen.
- Harness 775 -> 786 checks; mutation run 776 -> 798 mutants, 0 unexplained.

## 2026-09-29 - build 1BE494B4

Deployed 2026-09-29. MD5 `1BE494B489E18A1E4F42B7601B66331B`, 9,493,022 bytes. It gathers the
builds since 3DFB28D1 (C0E394F5, D3924CEC, 607ABD91, 3E2F8570, EE3EF1D5); the detail is in
the last six addenda of `docs/history/HANDOFF_20260925_IRON_COURT_MCT_MULTIPLAYER.md`.

- **Three new messages** (C0E394F5): an officer who dies and leaves his office or province
  empty, a party that stops preparing to leave (or your own party that stops preparing to
  split), and a stopped office going back to work. Each is written to the Record too.
- **Every man shows his party** (C0E394F5): a `derpy_ic_member_*` trait names the party he
  sits with, and changes when his party forms, breaks away or breaks up.
- **A sound for each answer** (C0E394F5): appointing, dismissing, a province given or
  released, a plot that works or fails, a demand, an offer, a feud, a gift and Fill Empty
  Seats each have their own, and a refused click plays one too.
- **Pictures** (1BE494B4): influence, gold, loyalty and turns carry their icons in the
  Record, the Petitions tab, the notice bar and the tooltips; the help page marks each
  point and topic. Each kind of trait has its own `trait_categories` row, so a trait card
  shows the party's sigil, the origin, the office, the influence band or the ambition
  instead of CA's Chaos Dwarf helmet.
- **A five-reviewer audit and every finding fixed** (D3924CEC to EE3EF1D5), 34 of them
  in the patch notes. The larger ones: a party that leaves takes its offices, provinces and business
  with it; men who leave in a secession no longer count as your party's dead; every
  governor gives his bonus from wherever he is, and still does after a load; Provoke keeps
  its countdown; a move that would cost its own man his seat says so; the Record keeps each
  party's name; a dismissed man waits as long as a renewed one before he is re-seated; a
  lapsed demand says why; the Crown's band changes the moment a move changes it; rebel
  courts join the rotation; a failed plot flashes ash grey, not the red of a held seat; two
  flashes or bursts in quick succession no longer cut each other short.
- Fixed (1BE494B4): the influence plate stayed on screen after the character panel
  closed.
- Tests. Harness 771 checks, mutation runner 760 mutants, all caught. `gen_iron_court.py
  --selftest` had failed since C0E394F5 on a trait count that never learned the member
  traits; it now counts them and checks every trait wears a category the pack ships.
  Not yet seen in game: the trait pictures (the Trait Gained card may not read the
  category) and the icons.

## 2026-09-28 - build 3DFB28D1

Deployed 2026-09-28. MD5 `3DFB28D14E443B25615B8C703993D221`, 9,382,627 bytes. It gathers
62C28B4D; the detail is in the last addenda of
`docs/history/HANDOFF_20260925_IRON_COURT_MCT_MULTIPLAYER.md`.

- **The court button says why it is glowing.** Its tooltip opens with "Waiting for you:"
  and each reason with the tab to open, then the summary.
- **Empty seats glow only when someone can take them.** The button and the Offices tab
  follow the Fill button's own plan (rank, one post per man, the claimed-seat rule, and for
  the player's men the seat's influence), so a young court whose every seat is empty for
  want of influence no longer glows every turn. The summary still counts every empty seat.
- Tests. A full mutation run (629 mutants) caught everything but two stale anchors,
  both retargeted onto the rewritten lines and caught.

## 2026-09-28 - build B6E69375

Deployed 2026-09-28. MD5 `B6E693757B1E83F2D9A88BAC946EE3B6`, 9,381,355 bytes. It gathers the
builds since 7B34D727 (9588EE3E, 52BCA382, 2BA85110, 4CB01AE8, A431EEF1, F29A1A11); the detail
is in the addenda at the end of `docs/history/HANDOFF_20260925_IRON_COURT_MCT_MULTIPLAYER.md`.

- **Help page.** A gold question mark beside the court's name opens a topic list and a page:
  parties, influence, loyalty, offices, governors, the Crown, intrigue, petitions, leaving
  the court and settings. Its numbers are read from the campaign's own settings.
- **Edicts need a governor.** A province with no governor has its edict buttons greyed out
  until one is appointed, and a note beside them says so. An edict already running is not
  cancelled; no script call can cancel one.
- **The court button rests between turns.** Greyed and shut while other factions move, like
  the Exchange's; ending the turn closes the court.
- **The character panel's influence plate** sits on the Hell-Forge plate the court uses for
  the same figure, sized to its words, and follows the character picked inside the panel.
- **Rebels fight,** with the Chaos Dwarf endgame invasion's war plan.
- **Recruit officers from the recruitment panel.** Hiring left the office list; a recruit
  joins with influence by level (100 to level 5, 200 at 12, 300 at 20, 400 at 30).
- **The Crown's block** has an icon on every line and rules between them; portrait frames
  are thicker.
- Tools. `deploy_iron_court.py` backs the live pack up, byte-compares the copy, can wait
  for the game to close (`--wait`), ships the last build (`--deploy-only`), has a
  `--selftest`, and refuses an unknown argument. `check_lua_api.py` flags an anchored
  `string.find` pattern, which returns nothing at all in WH3's Lua. The harness's
  `core:add_listener` stub now drops a listener registered without its persist flag, the way
  the engine does; that is what let the edict lock grey only the first settlement selected.

## 2026-09-28 - build 7B34D727

Deployed 2026-09-28. MD5 `7B34D7270FFCE04271B2142FB99A756F`, 9,240,059 bytes. It gathers the
builds since 5B0F8999 (160A02AE, 67CB2EC7, 6406707F, A54792C5); the detail is in the last
three addenda of `docs/history/HANDOFF_20260925_IRON_COURT_MCT_MULTIPLAYER.md`, and the
feedback design and plan are in `docs/design/` and `docs/plans/`, argued from
`docs/history/CA_CHD_UI_FX_20260928.md` and `IC_FEEDBACK_AUDIT_20260928.md`.

- **Seats glow.** A held office wears a slowly breathing red edge (CA's Tower of Zharr glow,
  redrawn with square corners), dim while the seat is stalled. A governed province's row is
  lit, and dim while its governor is away.
- **Filling a seat is felt.** Appointing an officer or a governor plays CA's warband-upgrade
  starburst over it with the ritual sound. Releasing a governor is answered at last.
- **Answers in words.** Granting a demand, accepting an offer, settling a feud, a gift and an
  oath each say what happened, and the party's card lights up. A failed plot flashes its
  target party red.
- **Tabs show what is waiting,** with the Hell-Forge's heat glow on the tab's skull. The court
  button pulses while the court needs an answer, and its tooltip lists every reason.
- **What moved this turn.** A party's share and loyalty turn green or red since the turn
  began; the figure is on the hover.
- **Portrait frames:** the Hell-Forge's bronze unit-card frame on every portrait.
- **The Steward of the Ash Fields** now cuts Hobgoblin upkeep by 15% (5% dearer while
  vacant) instead of adding Growth.
- Ten bug fixes from the "what else is missing" review: AI courts wiped after a load,
  Ruthless never showing the last warning, dead courts padding the rotation, the sabotage
  message never firing, Chaos Dwarf news reaching other races, switches not fully off, the
  AI ruler skipping its gift on plot turns, and the governor tooltip ignoring absence.
- Tests: harness 713 checks, 560 mutants all anchored. A fresh final review found five
  faults the harness had been green over, and each now has a check that failed first.

## 2026-09-27 - build 5B0F8999

Deployed 2026-09-27. MD5 `5B0F8999BEEB2FEF03DA6087FA8C41D5`, 9,195,929 bytes. It gathers the
builds in `data/` since D4CC1CE1 (86E7E611, 77344618, 9C190A43, 81506DDF, 1260D08A,
E9D6E2F0, 6B33E464, 50342536); the detail is in
`docs/history/HANDOFF_20260925_IRON_COURT_MCT_MULTIPLAYER.md` sections 14-19, and the living
courts design and plan are in `docs/design/` and `docs/plans/`.

- **The AI's courts act.** Their rival parties scheme, feud and make demands too, three AI
  courts a round in a fixed rotation so both machines of a multiplayer game agree. An AI
  ruler answers a demand at once and sends a gift to a party counting down, if the treasury
  allows. Offers and overseers' wages stay the player's.
- **News from other courts.** The Record tab lists what happens in the courts of Chaos Dwarf
  factions you have met, and a card with a camera button shows where one has split.
- **Sabotage and withholding.** A feuding party can switch off an office its enemy holds for
  three turns; an angry party can stop its men's offices working until it calms down or you
  Secure its loyalty. The office card says so in red and names who did it.
- **Settle a feud** on the Petitions tab: Back Them or Make Peace.
- **An overseer's bonus grows with his rank:** +1 public order per five ranks, +1% income
  per two, in his province. The bonus now also comes off a province when he leaves it; it
  used to stay.
- **A confederated court brings its loyalty,** weighted by its parties' weight and held to
  25-75.
- **Rebel armies are Chaos Dwarf armies.** A party that leaves with no lord of its own no
  longer rises as a copy of the ruler's stack. The host is rolled role by role (line,
  missile troops, hobgoblin screen, cavalry, beasts, war machines) with the units and
  weights of CA's Will of Hashut crisis, no more than two of one unit. A lord who leaves
  brings his own army, filled out the same way. Every other Chaos Dwarf faction now thinks
  less of the rebels too.
- **Parties are dealt evenly,** and a party of yours with no leader gets a lord on the map
  once.
- **A refused party waits five turns** before it demands again.
- **The panel wears the Hell-Forge's art,** with the Hell-Forge's title bar on each section
  and embers on every held office.
- **Send a Gift once per party per turn.** The victim list names why a man cannot be chosen
  in plain words, with the full reason in its tooltip, instead of reading Yours for all.
- Fixed: a province taken by a seceding party kept its old governor until the next turn.
- Built and then cut the same day: Chaos Dwarf vassals as a party of their own. The game has
  a vassal tab; a save that has one loses it on its next turn.

## 2026-09-25 - build D4CC1CE1

Deployed 2026-09-25, the last of several builds that day after 272C876B. MD5
`D4CC1CE112ABDE5256C024D538D60D8E`, 8,991,481 bytes.

- **Fixed: build 226121E7 crashed the game on every new campaign.** The settings page asked
  the game whether it was multiplayer while the campaign was still loading, before the game
  had built it. It now takes that answer from MCT, which works it out before the load starts.
  226121E7 was only ever in the author's `data/` folder.

- **An MCT settings page.** Difficulty (Gentle, Default, Harsh, Ruthless, Custom), seven
  switches and fourteen Custom numbers. The settings are fixed into the save when a campaign
  starts, except six switches that can be changed at any time in single player: rival
  parties acting, secession, pressure, your own party splitting, routine event messages and
  the detailed log. Switching one off stops any countdown it had running.
- **The difficulty sets the size of the court:** 1, 3, 4 or 5 rival parties. Ruthless fills
  the grid.
- **Multiplayer support.** Every panel action goes through the game's multiplayer channel
  and lands on both machines. MCT is not read in multiplayer. Not yet tried on two machines.
- **Offices are held for ten turns,** up from five. A man whose term ended cannot take the
  same seat for three turns, and his party gets no loyalty for the renewal.
- **Fill Empty Seats** on the Offices tab fills every empty seat by the court's own rules,
  and its tooltip lists each choice first.
- **Find** on a party's roster moves the camera to a man on the map.
- A card warns you the turn before a term ends. The court button's tooltip sums up the
  court. An empty seat's card says how long its last holder must wait. In single player the
  panel reopens on the tab you left it on.
- Fixed: a move could not fail unless the man making it held twice its price, so a purge
  landed while the panel showed 85%.
- Fixed: a court whose last rival was purged or seceded was rolled again at full size the
  next turn. The Crown now rules alone until it splits.
- Fixed: every ended term leaked six weight into the party that held the seat.
- Fixed: a fresh Ruthless court pushed a rival out from turn 1. Its pressure line is now 15.

## 2026-09-25 - build 272C876B

Deployed 2026-09-25. MD5 `272C876BFEC4A5D4F1AFFD3D79BA48BE`, 8,930,970 bytes.

- **Fixed: build 7EF8F281 broke the game's text handling the first time the court was
  opened.** The close button did nothing, the action bar showed blank plates, and CA's own
  UI scripts and other mods logged hundreds of errors. The action bar's visibility was
  handed `nil` instead of `false` when no party was chosen. The test harness now refuses
  any engine setter given something other than true or false.
- **Send a Gift is back,** as a fourth button on the party bar between Provoke and Secure
  Loyalty. It is red at 100 loyalty. With the pager showing, the bar now sits under the
  Crown's box.
- **Button and tab labels are title case.** The game draws capitals wider than the build
  check measured, so GOVERNORS and PETITIONS ran over their plates.
- The seats counter ("0 of 14 seats filled") sits on a plate of its own.
- Checked in a running game: the panel opens and closes, the text handling stays healthy,
  and the bar hides with nothing chosen and shows four buttons for a chosen rival.

## 2026-09-25 - build 7EF8F281

Deployed 2026-09-25 and replaced the same day by 272C876B (see above). MD5
`7EF8F281CED2C232BE1A5D455AE52859`, 8,922,887 bytes.

- The party bar is centred under the party cards, and moves beside the pager when there is
  one.
- The Crown's box is split in two: on the left, your share of the court, its band and the
  band's effects one to a line; on the right, the Crown's portrait, name, party and three
  traits.

## 2026-09-24 - build B5C21FF4

Deployed 2026-09-24. MD5 `B5C21FF4B9FC4B6F38CE1A0562582381`, 8,909,544 bytes. The first
build after game patch 9.0; the packing gate ran against the 9.0 packs.

- **Party cards are the control.** Click a card to choose it (it takes a gold frame), click
  again to see its members. A bar under the cards acts on the chosen rival: Provoke, Secure
  Loyalty and Purge the House, with the two moves aimed at its leader. A button the court
  will not allow is red and its tooltip says why.
- Provoke and Purge left the Intrigue tab for the bar.
- **The Petitions tab.** The live demand and every offer, each with Accept and Refuse.
  Accepting a demand seats the man in the office or province he asked for.
- More on each party card: its state, its leader and his trait, share, loyalty, loyalty a
  turn, and how many members, offices and overseers it has.
- Tabs are now Court, Offices, Governors, Intrigue, Petitions, Record.
- The favour list was removed, which left Send a Gift with no button until 272C876B.

## 2026-09-24 - panel scaling

Deployed 2026-09-24. 8,859,564 bytes, SHA-256 beginning `b5ac9c81`.

- **The panel is sized to the screen,** from 1600x900 up to 2560x1440. Below 1920 wide it
  uses a compact layout one font size down, since no script can change a font size.
- Fixed: on screens over 1080p a redraw dropped the panel's content offset.
- Fixed after the first run at 1600x900: the Intrigue tab stacked its move cards. The
  game's Lua compiler miscompiles a number on the left of an arithmetic operator in a large
  function; a new build check finds that shape.
- Thin light lines over the dial and the move cards were seen at 1600x900. Their cause was
  not found.

## 2026-09-23 - eight builds

The last deployed 2026-09-23. 8,588,591 bytes, SHA-256 beginning `9171c143`.

New:

- **The rival parties act on their own,** in the player's court, one thing a turn. They
  scheme against the Crown (rumours and discredit from loyalty 55 down, unseating your men
  or recalling your overseers from 25, murder from 10; the serious moves are warned a turn
  ahead), feud with each other over a stolen seat or an even share, demand an office or a
  province for one of their men as a five-turn mission, or offer gold, backing, calm or
  troops when content.
- Overseers gain 750 experience a turn. One who cannot gain rank, such as a garrison
  commander, is paid influence instead.

Fixed:

- **Every AI rival party was born empty,** because backgrounds were dealt before the court
  was rolled. A party with no leader now takes an idle lord, or has one made for it.
- A party with no men and no province dissolves with a card instead of seceding into an
  empty war.
- Party names take one Chaos Dwarf shape, such as *Keepers of the Black Ledger*.
- Influence came in too slowly (2 of 14 seats filled at turn 32). Earnings were raised, and
  garrison commanders now earn the turn trickle.
- An AI court no longer gives a party's claimed seat to an outsider while that party sits
  in court.
- Only a lord in the field can be away from the province he governs.
- Saves from earlier builds are repaired on load.
- The last "standing" in the panel's text is now "influence".

## 2026-09-20 to 2026-09-22

Several builds. The last deployed 2026-09-22: 8,512,170 bytes, SHA-256 beginning `ffdccd52`.

- **Ambition.** Every courtier is Cautious, Steady or Ambitious, which scales how much his
  influence adds to his party's share.
- **Military Doctrine.** A party whose overseer runs a province under that commandment
  gains 2 loyalty a turn.
- **Fixed: the panel was breaking other mods.** Its listener threw an error on every panel
  open and close, which stopped most other mods' panel listeners from running (31 of 40 on
  opening). Reported as another Workshop mod doing nothing; that mod was blameless.
- A province no longer asks any influence of its overseer.
- The AI can run its court: it fills offices from the claiming party first, fills its
  provinces, and is exempt from the player's influence bar and from pressure. In a measured
  120-turn run, AI courts went from keeping 3 or 4 of 9 parties to keeping 7.
- The player-facing text was rewritten in plain English.

## 2026-09-16 to 2026-09-18

The last deployed 2026-09-18, 8,672,151 bytes.

- **Six bugs from the first long live session.** Among them: the court ran in silence, so
  it now raises event cards (offices lost, plots, parties joining, secession warnings) and
  panel clicks answer with a sound; a vacant seat's line drew outside its card; a snub was
  written to the record every turn; the panel's wording was cut down to plain sentences.
- The currency was renamed from standing to influence. The character picker can be sorted,
  by party among others, and says whether each man is a general, a lord or a hero.
- **Secession bites.** A party at zero loyalty leaves with provinces, up to three lords at
  the head of armies and two heroes, takes its own name and goes to war. Getting there cost
  five crashes, fixed by making one world change per frame.
- **Four rebel banners,** so two rebellions no longer share one green flag.
- **Three turns of warning** before a secession, which had one card five turns out, and
  before your own party splits, which had none.
- If the Crown's own loyalty falls far enough, your men split off into a party of their own.
- The panel no longer hides the game's interface to clear the screen; hiding it flooded every
  other mod with UI errors. One build on 2026-09-16 broke the panel on first open and the
  game went back to the 2026-09-15 build until it was fixed.

## 2026-09-12 to 2026-09-15

Added over several builds. The 2026-09-15 build was 7,646,430 bytes, SHA-256 beginning
`04ea554b`.

- **Fixed: offices, overseers and influence vanished a turn after being set,** on every
  load, since the save format first shipped. The game's `string.find` returns nothing when
  given a start position, so the whole save was read as one field.
- From Rome II's politics: a loyalty tooltip that lists every term, party traits and a
  party leader, Secure Loyalty, gifts, generals leading armies earn no influence, and
  battles and deaths move party loyalty.
- The Court tab became a grid of party cards beside the dial.
- **Intrigue became four columns of move cards with icons,** and grew from four moves to
  sixteen, including Provoke and Purge. Moves can fail, and the panel says why a move is
  refused.
- Two text sizes across the whole panel. The build check had been measuring text about 19%
  narrower than the game draws it; measured properly, seventeen labels that had passed were
  clipped, and each was fixed or cut to fit.

## 2026-09-11 - first build

Designed, built and packed in one session: the court model (the ten Chaos Dwarf houses as
parties, six offices held by characters, overseers as governors, influence (then called
standing) and loyalty) and
a four-view panel with its opener, 147,353 bytes. The game refused it at database load: every effect
junction row left a required column empty, and the error named an unrelated row. Fixed and
redeployed the same day at 147,853 bytes.
