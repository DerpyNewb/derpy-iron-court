# Iron Court edge-case pass, 2026-12-06

The 2026-12-06 pass was offline only. The 2026-12-07 follow-up, at the end of this file, tested
in game with a test pack loaded from the session scratchpad. The work starts from build 663B65C0.
Both passes shipped together as build 9B6AEA00, uploaded on 2026-12-07 (see "Release" at the end).

## What was wrong and what changed

Every fix has a harness check, and every check was watched failing against the Lua carved out
of 663B65C0. A mutant in `tools/mutate_iron_court.py` undoes each fix.

- **Renown draws skipped the culture.** `IC.deed_join` handed out a trade before drawing the
  man's culture, so a Kadrin lord drawn into the Dwarf Legion by its renown wasn't made a
  Slayer. It now draws the culture first and returns it, and `ic_born` stamps that culture
  instead of drawing again.
- **A seat's weight came off the wrong party.** Appointing a man credits his party with the
  seat's weight. Dismissal, death and the party sweep then took it off whichever party he
  belonged to by that time. `court.seat_by` now records the party each seat was credited to,
  and `IC.seat_debit` takes the weight off that party. `seat_by` is saved as an optional
  third field of each office entry, so old saves still load. When a court splits, the weight
  and the record for the seats the new party's men hold move from the Crown together.
- **A seat-holder whose CQI changed left a ghost seat.** `IC.reconcile_offices` runs each
  turn. It finds the man again by his office title, then moves the seat, his influence and
  his ambition to the new CQI. If nobody wears the title any more, it vacates the seat.
  `cm:wound_character` is known to give a new CQI
  (`HANDOFF_20261007_IRON_COURT_LIVE_BRIDGE_CHECKS.md`, 2695 came back as 2696). Whether a
  battle wound does the same is unverified, and the code is safe either way.
- **Dismantling a court lost state or left it hanging.** Switching AI or Dwarf courts off now
  voids an open demand mission. It also keeps the Book's fired bands in
  `derpy_ic_book_kept_<faction>`, so switching the court back on doesn't fire them again.
- **Governments switched back on.** The MCT change was ignored, because the code tested
  `off.governments` for truth when it needed `~= nil`. The government's bundle now follows the
  switch both ways.
- **A party with nowhere to rise seceded anyway.** If a party's lords hold no province and the
  faction has no settlement to rise in, the party now dissolves. It no longer founds an empty
  rising whose only act is a war.
- **Pressure lived on after a calming move.** Bribe, Pledge and the calm offer stopped the
  countdown but left `pressed` set, so the count started again next turn.
- **Provoke on a sworn party.** Provoke is now refused on a party under Secure Loyalty, because
  the next turn would clear the countdown it paid for. This is a design call: the refusal
  also blocks Provoke's loyalty cost and grudge, which the next turn would not have cleared.
  Both the victim list and the Court tab's Provoke button give the turns left.
- **A second battle in one turn wasn't scored.** `IC.battles_seen` now resets on `PendingBattle`.
- **Plot odds** rounded a deficit down, away from zero. `IC.plot_edge` now rounds toward zero,
  and both the player's plots (`IC.plot_chance`) and rival parties' strikes (`IC.party_strike`,
  which had its own copy of the formula) use it.
- **Risings.** A house that rose under its own banner is now marked a rising
  (`derpy_ic_rising_<faction>`). A rising holds no war council and can't be named in a war
  vote, and it drops a dead rising's name instead of wearing it. The marker is never cleared,
  so a faction that once rose stays a rising for good.
- **UI.**
  - The standing plate no longer reads loc from the turn-start handler, which risked a turn-1
    crash that pcall can't catch.
  - The vote bar's three percentages add up to 100, including the no-abstainer case where both
    halves end in .5.
  - The victim list shows "Not Yet" in the grace period instead of a bare "No".
  - A figure of one turn reads "1 turn", not "1 turns", in every help line (`ICUI.help_fill`
    decides the plural for any `{name} turns`) and in the seats line and seat picker's title.
    Under the Conclave at default settings the help said "must wait 1 turns".
  - A war council candidate's line no longer reads 0% three times when nobody at court has
    influence; it says so instead, as the law panel already did.
- **Confederated Dwarf holds had no art.** Their seats drew blank white squares. `gen_ic_ui.py`
  now gives each of the 14 holds a colour (`DWF_CONFED_COLOUR`).
  - **How the colours were made.** Every colour starts from the hold's `banner_colour_primary`
    in CA's factions table. Every colour was brought to the brightness and saturation band the
    seat colours use, so none is the banner exactly. That alone moved Ironbrow from near-white
    to teal (ΔE 32 from its banner), and Karaz, Throng and Kadrin by ΔE 14 to 16.
  - **Hue moves.** On top of that, a colour was turned in hue where it came within ΔE 20 of
    another colour. Azorn moved +51° of hue, Malakai +36° (orange to olive, ΔE 48 from its
    banner), Norn -20°, and Throng, Zhufbar, Kraka Drak and Hirn 8° each.
  - **Lifts.** Where a colour was darker than the darkest party, it was lifted: Barak Varr
    (+32°), Azul (+19°, ΔE 53 from its banner) and Angrund (ΔE 4).
  - **Checks.** The generator now refuses a hold colour that is missing, is darker than every
    party, or comes within ΔE 20 (CIE76) of a party or another hold. The closest pair is
    Zhufbar and Kraka Drak at 20.0.
  - **Approval.** The swatch sheet is `docs/previews/iron_court_hold_colours_20261206.png`. The
    user hasn't approved it, and the art on disk already uses these colours.

## Tests

- Harness: 1,252 checks before, 1,276 after, green.
- Mutants: 1,495 (was 1,450). The last full run caught all of the first 1,491, with no stale
  anchors. The four added after it (the plurals and the empty council line) were run on their
  own and are caught. Ten older mutants pointed at rewritten code and were re-aimed,
  and two more followed `IC.plot_edge`. The first full run caught all but seven new mutants and
  one older gap ("the check appoints a man no longer free", which survived on 663B65C0 too).
  Each of those eight got an assertion that catches it.
- `import_iron_court.py` verify ok. `gen_iron_court.py --check`,
  `check_mp_sim.py --staged ic` (no desyncs, planted fault caught) and `check_ic_release.py`
  (0 findings) are green.
- The fast-anything Rust ports in `gen_ic_ui.py` run only when another tool imports the module
  (`check_ic_release`, `import_iron_court`, `preview_iron_court`). A run of `gen_ic_ui.py`
  itself, bare or with `--check` or `--selftest`, uses Python, because the `__main__` guard
  sits above the swap blocks. It has to stay there: run as a script, the ports read a second
  `gen_ic_ui` import's constants, so `--selftest`'s injected faults never reach them. With the
  guard moved below once for the test, the Rust build of all 2,668 art files was byte-identical
  to the Python build. That Rust build is the art on disk.

## Review items, checked live on 2026-12-07

Each item from review was checked in the game through the wh3 bridge, on the seeded Astragoth
save (`derpy_ic_chd_seeded_t1`) and the Dwarf start (`derpy_ic_dwf_t1`), with a test pack
built into the session scratchpad. Nothing went into `Modpacks/`, `data/` or a Workshop folder.

Fixed (harness 1,276 to 1,285 checks; 25 mutants added, 1,520 in all, each new one caught):

- **A wound gives a man a new CQI**, so he lost his standing, ambition, office and province,
  and the province was dropped without a card. `ic_dead` now notes a wounded man, `ic_born`
  matches the new CQI on subtype and both names, and `IC.reborn` moves everything the court
  keys on him, including an open province demand's sitting governor and a backing or troops
  offer's target. Live: lord 498 came back as 1083 with his 4,321 standing, his ambition, the
  Banners seat and Zorn Uzkul, and kept them over a turn. Thorgrim, killed as faction leader,
  came back as 1085 with his standing and ambition. A wound is matched on subtype and both
  names only, so two lords of one faction with the same subtype and the same names, one wounded
  and one recruited in the same turn, could be confused. Nobody has checked whether a hero's
  wound also gives a new CQI.
- **A confederation never seated its party.** The joiners are already in the host's list when
  `FactionJoinsConfederation` fires, so the snapshot in the handler counted them as the host's
  own. `IC.know_all` now takes the snapshot at turn start, at the first tick for every court
  faction (AI courts included), and for every court when Dwarf courts are switched on
  mid-campaign. Births and each confederation add to it. Live: Zhatan joined Astragoth's court
  and Zhufbar joined Thorgrim's, each with a "join" log line. The panel draws Zhufbar's dial wedges from the pack and its crest from CA's
  `ui.pack`. The same runs answer the review item about confederated lords going to the recruit
  pool: all of Zhatan's men landed in Astragoth's character list, and `prune_confed` kept the
  party at the next turn start. A second live run checked the first-tick snapshot: all 21
  living court factions had one matching their character lists, and Zhatan, an AI court with
  no turn start yet, absorbed the Legion of Azgorh and seated it. In that run the engine did
  not carry generic lords across: it killed them and created new lords with different names to
  lead their armies. Those new lords count as the host's own recruits and join no confederated
  party. Named characters crossed with their CQI and were stamped. So a faction whose lords are
  all generic leaves no party behind when it confederates: nobody is stamped, and the seat is
  never taken. That follows from the engine replacing the men and is left for a design call.
- **The MCT relock listener fired once.** It is persistent now. Live: three closes, three
  relocks.
- **A co-op partner's dead hall could be woken as a rising.** `IC.rebel_faction` skips human
  factions. Live, with the rebel pool emptied and the dead hall reported as human, the rising
  picked nothing; reported as AI, it picked the hall.

Not a bug, or already fixed:

- **`cut_text` on UTF-8.** In game, `string.len` and `string.sub` count UTF-8 characters (CA's
  `lib_lua_extensions.lua` replaces them; `#` and `string.byte` still count bytes), so the
  original code never splits a character. Stock `lua.exe` counts bytes, which is where the
  finding came from. A byte-based fix was tried, found wrong in game, and reverted. Live: every
  cut of a mixed Latin and Cyrillic name was valid UTF-8 and fit its room.
- A stray birth during seeding, `raise_hired`'s CQI match, secession deferral against an
  autosave, the death order of a generic faction leader, the float32 government price
  (`IC.tune_layer(250, {mul=0.65})` is 163 in game), `ICUI.player`'s fallback, "1 turns"
  (no hits with the settings at 1) and the law bar (guarded). These were checked earlier in the
  round, before the notes were cut short, and this section has no fresh output for them.
- A second battle in one turn and the governments switch, both fixed on 2026-12-06 (above),
  behaved as fixed in the game.

For the user to decide:

- A law stance flip: a bought man keeps his side after the flip and can't be bought again.
- The Book keeps dead factions in its tooltip's "Remembered" list; the panel line drops them.
- The rising marker is never cleared.
- A confederating faction whose lords are all generic leaves no party behind (see above).
- The hold colours still await approval.

Not reproduced: a battle wound. One test battle killed a generic lord outright instead of
wounding him. The scripted wound and the faction-leader kill both go through the same events,
so the fix should cover it, but no battle has shown it.

The public repo (`repos/derpy-iron-court`) was synced at commit eca2fa3.

## Release, 2026-12-07

Build 9B6AEA00 (17,603,767 bytes) was deployed to Workshop folder 3832328087 and uploaded at
13:31 with `Modding Files/Backup/pre_upload_20261207_iron_court/`; Steam's workshop log says
"Upload finished ... OK" and the published size moved from 15,534,475 to 17,603,767. Against
663B65C0 it changes four Lua files and adds 882 hold-art images. Thirteen DB tables differ in
bytes, but every row decodes the same. The hold colours went out unapproved; before this
they drew blank white squares.

The release test ran on the author's 84-mod list in Immortal Empires Expanded. Mixu's three
Chaos Dwarf factions (Gargath, Black Kraken, Lost Slavers) start dead there; as Gargath the
court found no settlement, logged "no spawn point" and stopped seeding without an error.
`cr_chd_skullstack` seeded 5 of 5 lords (Crown, Legion, Ledger), and the panel opened and closed
cleanly. Every script error in both logs came from other mods or from CA's scripts reacting to
modded factions. The test stopped during the AI's turn 1 at the author's request, so no turn
start and no Dwarf faction were played on that list.
