-- The Iron Court - the panel and its HUD opener.
--
-- See docs/superpowers/specs/2026-09-11-iron-court-design.md and
-- docs/mockups/politics_panel.png. Read docs/CUSTOM_UI.md before editing.
--
-- THIS FILE IS BUILT ON THE GREAT GUILDS' AND THE ZHARR EXCHANGE'S PROVEN SHAPE.
-- Every structural choice below exists because one of those two measured it in a
-- running campaign; the comments name what each one costs when it is got wrong.
--
-- Loc calls ARE allowed here and nowhere near a turn handler: this file resolves
-- names at DRAW time, which is the whole reason zzz_derpy_iron_court.lua stores
-- keys and numbers and never a display string.

ICUI = ICUI or {}

ICUI.PANEL  = "derpy_ic_panel"
ICUI.ROW    = "derpy_ic_row"
ICUI.CARD   = "derpy_ic_card"
-- ONE PER PARTY, on the court tab.
ICUI.PARTY  = "derpy_ic_party"
-- ONE PER MOVE, on the intrigue tab. SAME FILE as the office card and so
-- the same GUID set - a pool is instances, and only a second .twui.xml would
-- need a prefix of its own. It is a second POOL rather than the offices one
-- reused because ICUI.layout runs once: sharing would mean moving cards on
-- every tab switch, and a missed move leaves cards under the court rows.
ICUI.PLOT   = "derpy_ic_plot"
ICUI.BTN    = "derpy_ic_opener"

ICUI.PATH_PANEL  = "ui/campaign ui/derpy_ic_panel"
ICUI.PATH_ROW    = "ui/campaign ui/derpy_ic_row"
ICUI.PATH_CARD   = "ui/campaign ui/derpy_ic_card"
ICUI.PATH_PARTY  = "ui/campaign ui/derpy_ic_party"
ICUI.PATH_PLOT   = "ui/campaign ui/derpy_ic_plot"
-- THE LAWS TAB: a law card and a party block, each its own file and each
-- instanced at open.
ICUI.LAW = "derpy_ic_law"
ICUI.PATH_LAW = "ui/campaign ui/derpy_ic_law"
ICUI.LAWBLOCK = "derpy_ic_lawblock"
ICUI.PATH_LAWBLOCK = "ui/campaign ui/derpy_ic_lawblock"
ICUI.PATH_OPENER = "ui/campaign ui/derpy_ic_opener"

-- THE RACE'S SKIN, set by ICUI.use_race at open. The Chaos Dwarf court's is
-- empty: the twui as shipped.
ICUI.ART = {}
ICUI.SUFFIX = ""

-- A RACE'S OWN PANEL CELLS at 1920. Must match gen_ic_ui.py's Dwarf layout (DWF,
-- DWF_CELLS); import_iron_court.py compares them. The closer stays in column 0.
ICUI.RACE_XY = {
    dwf = {
        ic_title = {18, 4, 1100, 56},
        ic_help = {1126, 8, 48, 48},
        ic_off_title = {703, 120, 514, 44},
        ic_throne = {778, 192, 364, 184},
        ic_throne_of = {794, 288, 332, 18},
        ic_throne_name = {794, 306, 332, 26},
        ic_throne_leader = {794, 334, 332, 22},
    },
}

-- A RACE'S OWN WORDS. The faction's name is read at runtime.
-- gen_ic_ui.check_dwf_text measures every one against its cell.
ICUI.RACE_WORDS = {
    dwf = {
        title = "The Council of %s",
        hall = "THE GREAT HALL",
        throne_of = "THE THRONE OF",
        no_leader = "The throne stands empty",
        -- THE MOVES' OWN LINES (ICUI.said), in Dwarf words: their Slayer Oath,
        -- Ancestor Oath, feast, hall and anvil, not the Chaos Dwarf ones.
        rec_secure = "%s swears before the Ancestors for %d gold: they will not break with you for %d turns.",
        rec_murder = "%s pays %d influence to drive a man of %s to the Slayer Oath.",
        rec_oath = "%s and %s swear before the Ancestors for %d influence.",
        rec_oath_provoked = "The oath with %s is broken. You insulted them.",
        rec_oath_died = "The oath with %s is broken. One of the two sworn is dead.",
        rec_feast = "%s spends %d influence hosting a feast and gains influence at court.",
        rec_recall = "%s pays %d influence to call the governors of %s home. The provinces answer to the king.",
        rec_pledge = "%s swears on the anvil to %s for %d influence.",
        rec_audience = "%s spends %d influence holding court in the great hall. Every rival party's loyalty rises.",
        plot_murder = "the Slayer Oath for %s",
        oath_sworn = "%s is sworn before the Ancestors: they cannot break with you for another %d turn%s.",
        refuse_unique = "He is too well known to take the Slayer Oath.",
        refuse_far = "They do not border you and the Book of Grudges does not name them. "
            .. "The court votes only on wars with its neighbours and its old wrongs.",
        -- THE ACTION BAR'S TWO MOVES, keyed by button. Their full names do not
        -- fit it; gen_ic_ui.py check 20g2 measures these too.
        ic_act_provoke = "Insult",
        ic_act_purge = "Cast Out",
    },
}

ICUI.BTN_SIZE = 44          -- must match OPENER_W/H in tools/gen_ic_ui.py
ICUI.BTN_GAP  = 4
ICUI.BTN_TRIES = 12

-- THE HUB (tools/sync_derpy_hub.py). With a second Derpy opener on
-- the HUD, one hub button takes the strip slot and shows this button in a row on
-- hover. While the hub manages it, the hub owns its place and visibility; this
-- file still makes it, writes its tooltip, greys it and pulses it.
ICUI.HUB_KEY = "ic"

function ICUI.hubbed()
    return DERPY_HUB ~= nil and DERPY_HUB.manages ~= nil
        and DERPY_HUB.manages(ICUI.HUB_KEY) == true
end

-- Row origin and pitch, panel-relative. tools/gen_ic_ui.py declares the same two
-- numbers as ROWS_X / ROWS_Y / ROW_PITCH and import_iron_court.py refuses to pack
-- if they drift apart.
ICUI.ROWS_X = 18
-- Shared by every view that draws a list, and not pushed down to clear the pie:
-- the COURT view, the only one with a pie, draws no list.
ICUI.ROWS_Y = 192
ICUI.ROW_PITCH = 64
-- THE ROW COMPONENT'S OWN SIZE. layout() gives every component its size as
-- well as its place, because the box scales with the screen. ROW_W / ROW_H
-- in tools/gen_ic_ui.py.
ICUI.ROW_W = 1866
ICUI.ROW_H = 61
-- The header strip rides above whichever row is first, so it moves when the
-- list does. Both positions are named because the dispatcher picks one.
-- 30: the sort arrow sits BESIDE its label, so the strip needs no second row.
ICUI.HDR_GAP = 30
-- A LITERAL, AND NOT ROWS_Y - HDR_GAP. The generator derives it that way and
-- this file cannot: import_iron_court.py reads these constants out of the Lua
-- by regex to compare them against gen_ic_ui.py, and an expression is not a
-- number it can read. The comparison is what makes the duplication safe: widen
-- HDR_GAP and forget this line, and it refuses to pack.
ICUI.HDR_Y = 162
-- THE PIE. A FILLED half disc, centred on (DIAL_CX, DIAL_CY) - which is the
-- BASELINE, the flat side, not the middle of the box - sweeping from due west
-- round to due east. A party's share of the sweep is its share of the court.
--
-- IT IS SIXTY PICTURES, one per slice: the only smooth option. A component is
-- an axis-aligned rectangle and the engine has no rotation, so a pie built from
-- components is a staircase whose step is the component's height. A PICTURE can
-- hold a curve, so the geometry is in the art.
--
-- DIAL_SLICES is therefore two things at once: the angular quantum a party's
-- share is rounded to - three degrees, and the smallest seated party is
-- guaranteed one of them - and the number of components. gen_ic_ui.py carries
-- the same numbers, rasterises a wedge per slice per party colour, and
-- import_iron_court.py refuses to pack when the two disagree: the generator
-- BUILDS the pictures and this file only ever says which one to show.
ICUI.DIAL_SLICES = 60
-- gen_ic_ui.py derives the radius from the left column's width and the centre
-- from COL_BODY_Y; import_iron_court.py refuses to pack when the two disagree.
ICUI.DIAL_R = 431
ICUI.DIAL_CX = 481           -- the middle of the left column
-- The baseline: the flat side, not the middle of the dial's box.
ICUI.DIAL_CY = 593
ICUI.CREST_R = 309           -- the crest ring, inside the fill
-- EACH PARTY'S SHARE IN FIGURES, on the same ray as its crest and inside it.
-- The colour says who is biggest and the crest says who they are; neither says
-- whether a rival is on 31 or 38.
ICUI.SHARE_R = 247
ICUI.SHARE_W = 72
ICUI.SHARE_H = 24
-- HOW WIDE THE NUMBER ACTUALLY DRAWS, which is not how wide its cell is: the
-- cell is 72 so that a centred figure has slack on both sides, and the ink is
-- about 40 at the widest ("100%").
ICUI.SHARE_INK = 40

-- HOW NARROW A RUN MAY BE AND STILL CARRY ITS MARK, derived from the ring the
-- mark sits on rather than typed. One slice is pi / DIAL_SLICES of arc, so a
-- run of n slices has n * radius * pi / DIAL_SLICES pixels to draw in. Typed,
-- they go stale when the dial is resized, and a party with room for its crest
-- goes unmarked.
function ICUI.min_slices(radius, width)
    return math.ceil(width / (radius * math.pi / ICUI.DIAL_SLICES))
end
ICUI.SHARE_MIN_SLICES = ICUI.min_slices(ICUI.SHARE_R, ICUI.SHARE_INK)
-- One row component per house. The court view therefore never scrolls; the
-- governors view does, because an empire holds more provinces than there are
-- houses. MAX_ROWS is the SIZE OF THE POOL, not the length of the list.
ICUI.MAX_ROWS = 12
-- THE GOVERNORS VIEW'S COLUMN ROW: one pool for the column's three pages.
-- Declared HERE, not in the map file, so the scale pass - which copies its
-- tables when this file loads - scales them. Must match GM_ROW_* in
-- tools/gen_ic_ui.py (import_iron_court compares GM_ROW_CHILD_XY).
ICUI.GM_ROW = "ic_gm_row"
ICUI.PATH_GM_ROW = "ui/campaign ui/derpy_ic_gm_row"
ICUI.GM_ROWS = 7
ICUI.GM_ROW_X, ICUI.GM_ROW_Y, ICUI.GM_ROW_W, ICUI.GM_ROW_H, ICUI.GM_ROW_PITCH = 16, 330, 392, 76, 80
ICUI.GM_ROW_CHILD_XY = {
    ic_gr_face  = {10, 9, 104, 57},
    ic_gr_crest = {10, 20, 36, 36},
    ic_gr_badge = {90, 46, 24, 24},
    ic_gr_l1    = {124, 12, 254, 20},
    ic_gr_l2    = {124, 31, 254, 16},
    ic_gr_icon  = {124, 47, 16, 16},
    ic_gr_l3    = {144, 47, 234, 16},
}
-- THE COLUMN SCROLLS: CA's list (listview > list_clip > list_box, vslider >
-- handle), the cards made into list_clip over empty rows in list_box. Must
-- match GM_LIST_* and GM_SLIDER_* in tools/gen_ic_ui.py.
ICUI.GM_LIST = "listview"
ICUI.PATH_GM_LIST = "ui/campaign ui/derpy_ic_gm_list"
ICUI.GM_SP = "ic_gm_sp"
ICUI.PATH_GM_SP = "ui/campaign ui/derpy_ic_gm_sp"
ICUI.GM_SLIDER_W, ICUI.GM_SLIDER_GAP, ICUI.GM_HANDLE_H = 16, 4, 40
-- SEPARATE FROM MAX_ROWS: the standing bar has one segment per HOUSE and the
-- row pool is a different number. A loop written against MAX_ROWS skips the
-- extra segments, which are then never hidden either, because a component is
-- visible from the moment it is created.
-- DERIVED, not a literal: a literal count lays out one number of segments and
-- draws another as soon as a house is added.
-- THE NINE INTERESTS PLUS EVERY FACTION THAT COULD BE ABSORBED. The model
-- does the arithmetic; this is a component count, and a court that seats more
-- parties than there are segments draws the overflow nowhere at all.
ICUI.MAX_HOUSES = IC.MAX_SEATS
-- A WHOLE PAGE per click, not three rows. The buttons say PREVIOUS and NEXT and
-- the caption counts pages, so a step of anything other than a page would put the
-- caption and the movement out of step with each other.
ICUI.SCROLL_STEP = nil
-- The row's picture cell is DUAL-USE and its two sources disagree: porthole art
-- is 300x164 (landscape) and a house crest is 24x24 (square). SetImagePath gives
-- the incoming image the CELL's size rather than fitting it inside, so one fixed
-- box has to distort one of them. The cell is resized per image instead.
-- One per line: check_lua_undeclared does not resolve TABLE.FIELD, and it reads a
-- MULTIPLE assignment's later targets as undeclared globals. ICUI.TRACK_W below
-- is single-assigned and passes, so these match it rather than arguing with it.
ICUI.PORT_W = 104
ICUI.PORT_H = 57
-- WHICH IMAGE LAYER IS WHICH, on the two cells that draw a face. Layers draw
-- in order, so 0 is behind 1:
--
--   0  the house plate - a flat PNG in that house's colour
--   1  the porthole    - a CUT-OUT, 27% to 54% fully transparent, measured
--                        across the shipped art
--
-- which is why the plate reaches the screen at all: the face does not cover it.
-- That is also the only way a house colour can get onto a portrait. There is no
-- runtime colour call on a uicomponent - SetColour, SetColor,
-- SetCurrentStateColour, SetImageColour and SetImageTint are every spelling
-- tried and all five are NOT DOCUMENTED in CA's reference - so the colour has to
-- arrive as a picture, and SetImagePath is the call that delivers one.
--
-- Must match PLATE_INDEX / FACE_INDEX in tools/gen_ic_ui.py; the packing gate
-- compares them. A face written to layer 0 would paint over the plate instead of
-- onto it, and nothing would look broken, just colourless.
ICUI.PLATE_INDEX = 0
ICUI.FACE_INDEX = 1
-- 2 is CA's OWN HERALDRY MASK, over the face.
--
-- CA does not tint a portrait. Beside each generic porthole they ship
-- <porthole>_mask1.png, same size, ~82% transparent, whose opaque region is the
-- cloth on the hat and under the beard - painted neutral light grey in the base
-- art so a colour reads true on it. The mask is pure white where it marks, and a
-- layer colour MULTIPLIES, so white times the faction colour is the colour.
--
-- THE COLOUR IS NOT SET FROM HERE. There is no colour or tint setter on a
-- uicomponent in the whole of CA's reference. The cell carries a
-- ContextColourSetter declared in the .twui.xml, bound to
-- CcoCampaignFaction.PrimaryColour with colour_index0 = 2, and set_plate hands
-- it the house's faction with SetContextObject. That callback is the only way a
-- colour varies per row.
ICUI.MASK_INDEX = 2
ICUI.CREST_W = 36
ICUI.CREST_H = 36


-- How far the CONTENT is pushed in from the panel's own origin. Zero at the
-- design resolution, which is the common case: a 1920x1080 panel centred on a
-- 1920x1080 screen is already at 0,0. On a bigger screen the panel is stretched
-- so its background reaches the edges, and the content is pushed back to the
-- middle of it - without this, layout() would pin the whole court to the
-- top-left corner of a 2560-wide black rectangle.
-- One per line: check_lua_undeclared reads a multiple assignment's later targets
-- as undeclared globals.
ICUI.OX = 0
ICUI.OY = 0

-- EVERY CHILD OFFSET, panel-relative. The .twui.xml offsets do NOT position a
-- runtime-created component - layout() below places every one of them by hand,
-- and a name missing from these tables is a cell that draws at the screen origin
-- over the campaign map. Mirrors PANEL_LAYOUT / ROW_LAYOUT / CARD_LAYOUT in
-- tools/gen_ic_ui.py; the packing gate compares them.
ICUI.PANEL_XY = {
    -- FAR LEFT. The panel's own name belongs where a reader starts, and the
    -- middle of the top strip is the pie's column.
    ic_title         = {18, 4, 600, 56},
    -- TOP RIGHT, and 48px rather than 22. A close button at the top LEFT at
    -- half CA size is one nobody finds and nobody can hit.
    ic_close         = {1854, 12, 48, 48},
    -- THE HELP BUTTON, BESIDE THE TITLE. This is its place when the plate fills
    -- its box; refresh() moves it to the plate's real end, keeping the same
    -- gap, because the plate is sized to its words.
    ic_help          = {626, 8, 48, 48},
    -- THE HELP PAGE: one card under all of it, the topics down its
    -- left like tabs, a rule, then the chosen topic's heading and its lines at
    -- 34px - not the list's 64px rows. gen_ic_ui.help_layout() deals these.
    ic_help_box      = {18, 124, 1884, 592},
    ic_help_rule     = {352, 144, 2, 552},
    ic_help_head     = {372, 140, 900, 44},
    ic_help_topic_1  = {36, 144, 300, 32},
    ic_help_topic_2  = {36, 184, 300, 32},
    ic_help_topic_3  = {36, 224, 300, 32},
    ic_help_topic_4  = {36, 264, 300, 32},
    ic_help_topic_5  = {36, 304, 300, 32},
    ic_help_topic_6  = {36, 344, 300, 32},
    ic_help_topic_7  = {36, 384, 300, 32},
    ic_help_topic_8  = {36, 424, 300, 32},
    ic_help_topic_9  = {36, 464, 300, 32},
    ic_help_topic_10 = {36, 504, 300, 32},
    ic_help_topic_11 = {36, 544, 300, 32},
    ic_help_topic_12 = {36, 584, 300, 32},
    ic_help_topic_13 = {36, 624, 300, 32},
    ic_help_topic_14 = {36, 664, 300, 32},
    ic_help_line_1   = {384, 196, 1500, 28},
    ic_help_line_2   = {384, 230, 1500, 28},
    ic_help_line_3   = {384, 264, 1500, 28},
    ic_help_line_4   = {384, 298, 1500, 28},
    ic_help_line_5   = {384, 332, 1500, 28},
    ic_help_line_6   = {384, 366, 1500, 28},
    ic_help_line_7   = {384, 400, 1500, 28},
    ic_help_line_8   = {384, 434, 1500, 28},
    ic_help_line_9   = {384, 468, 1500, 28},
    ic_help_line_10  = {384, 502, 1500, 28},
    ic_help_line_11  = {384, 536, 1500, 28},
    ic_help_line_12  = {384, 570, 1500, 28},
    ic_help_line_13  = {384, 604, 1500, 28},
    ic_help_line_14  = {384, 638, 1500, 28},
    -- Moved left so it ends at 1840 and stops short of the close button.
    ic_influence     = {1540, 20, 300, 26},
    -- THE GOVERNORS VIEW'S PINS' HOLDER, the panel's first child.
    -- zzz_derpy_iron_court_ui_map.lua moves it to the screen's corner and sizes
    -- it to the screen at every draw. Must match tools/gen_ic_ui.py.
    ic_gm_pins       = {0, 0, 1920, 1080},
    -- THE GOVERNORS VIEW'S PLATES AND COLUMN: every line the view keeps sits on
    -- one of the three plates. Must match tools/gen_ic_ui.py (check_gm_plates).
    ic_gm_top        = {0, 0, 1920, 128},
    ic_gm_foot       = {0, 1014, 1920, 66},
    ic_gm_col        = {0, 0, 503, 1080},
    ic_gm_head       = {10, 128, 425, 90},
    ic_gm_tog_1      = {76, 214, 56, 56},
    ic_gm_tog_2      = {312, 214, 56, 56},
    ic_gm_tog_lbl_1  = {44, 270, 120, 30},
    ic_gm_tog_lbl_2  = {280, 270, 120, 30},
    ic_gm_hint       = {16, 302, 412, 26},
    ic_gm_sort_1     = {16, 302, 132, 26},
    ic_gm_sort_2     = {156, 302, 132, 26},
    ic_gm_sort_3     = {296, 302, 132, 26},
    ic_gm_btns       = {0, 922, 444, 90},
    ic_gm_ok         = {150, 939, 56, 56},
    ic_gm_no         = {238, 939, 56, 56},
    ic_tab_court     = {18, 62, 240, 32},
    ic_tab_offices   = {262, 62, 240, 32},
    ic_tab_govs      = {506, 62, 240, 32},
    ic_tab_intrigue  = {750, 62, 240, 32},
    -- THE RECORD LAST: the one tab with nothing to act on.
    ic_tab_petitions = {994, 62, 240, 32},
    ic_tab_log       = {1238, 62, 240, 32},
    ic_mark_court     = {224, 64, 28, 28},
    ic_mark_offices   = {468, 64, 28, 28},
    ic_mark_govs      = {712, 64, 28, 28},
    ic_mark_petitions = {1200, 64, 28, 28},
    -- ITS HOME ON THE OTHER FOUR TABS. On the court it moves into the
    -- Crown's box, to ICUI.COURT_SECTION_XY below: one component, five views,
    -- and only one of them wants it here.
    ic_lbl_section   = {18, 98, 1884, 22},
    -- THE TWO COLUMN HEADERS AND THE RULE BETWEEN THEM. The court tab is a
    -- dial and a grid of cards side by side; these three are what say so,
    -- and they are court-only - the dispatcher hides them everywhere else.
    ic_col_left      = {18, 102, 926, 44},
    ic_col_right     = {976, 102, 926, 44},
    ic_divider       = {958, 102, 4, 908},
    -- THE CROWN'S BOX, under the dial, in two halves.
    -- LEFT: what holding the court is worth - the share, the band it lands in,
    -- then the band's effects one to a line. RIGHT: who sits on the throne -
    -- the name and the party at the half's full width, then the portrait with
    -- his trait and the party's two beside it. 30px in from the column edge:
    -- they sit inside ic_crown_box's frame band. tools/gen_ic_ui.py derives
    -- every one of these and the gate compares the two tables entry by entry.
    ic_crown_box     = {18, 635, 926, 300},
    ic_control       = {48, 697, 322, 26},
    ic_control_band  = {48, 725, 322, 26},
    ic_control_fx    = {48, 759, 322, 26},
    ic_control_fx2   = {48, 785, 322, 26},
    ic_control_fx3   = {48, 811, 322, 26},
    ic_control_fx4   = {48, 837, 322, 26},
    ic_leader_lbl    = {394, 665, 520, 26},
    ic_crown_rule_l  = {48, 693, 322, 2},
    ic_crown_rule_r  = {394, 693, 520, 2},
    ic_crown_rule_v  = {381, 665, 2, 198},
    -- THE GOVERNMENT, one row under both halves.
    ic_gov           = {48, 875, 622, 26},
    ic_gov_btn       = {694, 871, 220, 34},
    ic_gov_glow      = {39, 864, 48, 48},
    -- THE BOOK OF GRUDGES: a Dwarf court's line, under the Crown's box.
    -- tools/gen_ic_ui.py derives it.
    ic_book          = {48, 943, 866, 26},
    ic_leader_name   = {394, 697, 520, 28},
    ic_leader_party  = {394, 729, 520, 26},
    ic_leader_port   = {394, 763, 183, 100},
    ic_leader_trait  = {591, 767, 323, 26},
    ic_leader_t1     = {591, 805, 323, 26},
    ic_leader_t2     = {591, 831, 323, 26},
    -- THE PIE'S OWN BORDER, in the pie's box. A picture, not a nine-slice:
    -- CA's frame is four straight rails and none of them bends round an arc.
    -- TEN PIXELS OUT AND TEN UP from the pie box: the fire burns outward, so
    -- the picture is larger on the arc's three sides and keeps its baseline.
    -- See RIM_BOX in tools/gen_ic_ui.py, which the packing gate compares.
    -- THE PLATE THE WHOLE DIAL SITS ON - Rome 2's Government Overview box. It
    -- is declared FIRST among the dial's parts on the generator's side, because
    -- children draw in declaration order and the panel propagates one priority
    -- over the whole tree: nothing but its position can put it underneath.
    ic_dial_box      = {18, 146, 926, 473},
    ic_dial_rim      = {34, 146, 894, 463},
    -- THE Y IS ICUI.HDR_Y: the layout pass reads it from there, not from here.
    -- import_iron_court.py still compares this table to the generator's cell
    -- for cell, so it must match.
    ic_hdr_a         = {146, 162, 502, 24},
    -- 35px LEFT for check 20k: the Rank heading's arrow is MoveTo'd past its
    -- caption and would run into the Influence heading beside it.
    ic_hdr_b         = {708, 162, 360, 24},
    ic_hdr_c         = {1088, 162, 45, 24},
    ic_hdr_d         = {1188, 162, 490, 24},
    ic_hdr_e         = {1698, 162, 170, 24},
    -- ONE BESIDE EACH HEADER, sharing its column's x. 17x18 is the native size
    -- of CA's parchment_sort_arrow art; see tools/gen_ic_ui.py. The x here is
    -- the COLUMN's, not the arrow's: ICUI.refresh adds the header's measured
    -- text width to it, because the caption differs per view.
    ic_hsort_a       = {146, 165, 17, 18},
    ic_hsort_b       = {708, 165, 17, 18},
    ic_hsort_c       = {1088, 165, 17, 18},
    ic_hsort_d       = {1188, 165, 17, 18},
    ic_hsort_e       = {1698, 165, 17, 18},
    ic_page_prev     = {1454, 978, 136, 34},
    ic_page_lbl      = {1600, 982, 164, 26},
    ic_page_next     = {1774, 978, 136, 34},
    -- THE PARTY ACTION BAR, in the pager's row, CENTRED under the grid. Court
    -- only. ACT_BUTTONS in tools/gen_ic_ui.py derives the five.
    ic_act_provoke   = {1031, 978, 132, 34},
    ic_act_gift      = {1169, 978, 164, 34},
    ic_act_secure    = {1339, 978, 216, 34},
    ic_act_purge     = {1561, 978, 120, 34},
    ic_act_secret    = {1687, 978, 160, 34},
    ic_act_hint      = {976, 982, 926, 26},
    -- THE FILL BUTTON, the offices tab's alone, in the same row: that tab never
    -- pages. FILL_W in tools/gen_ic_ui.py.
    ic_fill          = {850, 978, 220, 34},
    -- THE ZIGGURAT THE OFFICES TAB'S CARDS STAND ON (ZIG_PAD in gen_ic_ui.py).
    ic_zig_bg        = {0, 124, 1920, 853},
    ic_alert         = {18, 1018, 1884, 44},
    -- THE LAWS TAB (gen_ic_ui LAW_* / law_*_cells).
    ic_law_head_1 = {18, 133, 306, 44},
    ic_law_head_2 = {336, 133, 306, 44},
    ic_law_head_3 = {654, 133, 306, 44},
    ic_law_head_4 = {972, 133, 306, 44},
    ic_law_p_btn = {1479, 896, 240, 34},
    ic_law_p_con = {1320, 526, 558, 26},
    ic_law_p_conh = {1320, 500, 558, 26},
    ic_law_p_for = {1320, 466, 558, 26},
    ic_law_p_forh = {1320, 440, 558, 26},
    ic_law_p_fx1 = {1320, 272, 558, 26},
    ic_law_p_fx2 = {1320, 298, 558, 26},
    ic_law_p_fx3 = {1320, 324, 558, 26},
    ic_law_p_fxh = {1320, 244, 558, 26},
    ic_law_p_icon = {1320, 156, 72, 72},
    ic_law_p_line1 = {1320, 642, 558, 26},
    ic_law_p_line2 = {1320, 672, 558, 26},
    ic_law_p_line3 = {1320, 702, 558, 26},
    ic_law_p_line4 = {1320, 732, 558, 26},
    ic_law_p_line5 = {1320, 762, 558, 26},
    ic_law_p_name = {1424, 160, 456, 30},
    ic_law_p_now = {1320, 588, 558, 26},
    ic_law_p_nowh = {1320, 562, 558, 26},
    ic_law_p_price = {1320, 852, 558, 26},
    ic_law_p_sub = {1424, 198, 456, 26},
    ic_law_pane = {1296, 132, 606, 836},
    ic_lv_abs = {760, 236, 400, 26},
    ic_lv_abstain = {18, 870, 1884, 26},
    ic_lv_aye = {18, 236, 600, 26},
    ic_lv_back = {1682, 162, 210, 34},
    ic_lv_bar = {18, 266, 1884, 34},
    ic_lv_by = {1140, 148, 530, 26},
    ic_lv_fx = {128, 182, 1000, 26},
    ic_lv_hand = {18, 906, 1884, 96},
    ic_lv_icon = {36, 141, 76, 76},
    ic_lv_lvl_1 = {210, 958, 372, 34},
    ic_lv_lvl_2 = {590, 958, 372, 34},
    ic_lv_lvl_3 = {970, 958, 372, 34},
    ic_lv_name = {128, 144, 900, 30},
    ic_lv_nay = {1296, 236, 600, 26},
    ic_lv_over_1 = {1436, 914, 220, 34},
    ic_lv_over_2 = {1664, 914, 220, 34},
    ic_lv_over_3 = {1436, 958, 220, 34},
    ic_lv_over_4 = {1664, 958, 220, 34},
    ic_lv_overh = {1266, 918, 164, 26},
    ic_lv_screst_1 = {888, 324, 44, 44},
    ic_lv_screst_2 = {1838, 324, 44, 44},
    ic_lv_seg_1 = {18, 266, 34, 34},
    ic_lv_seg_10 = {18, 266, 34, 34},
    ic_lv_seg_11 = {18, 266, 34, 34},
    ic_lv_seg_12 = {18, 266, 34, 34},
    ic_lv_seg_2 = {18, 266, 34, 34},
    ic_lv_seg_3 = {18, 266, 34, 34},
    ic_lv_seg_4 = {18, 266, 34, 34},
    ic_lv_seg_5 = {18, 266, 34, 34},
    ic_lv_seg_6 = {18, 266, 34, 34},
    ic_lv_seg_7 = {18, 266, 34, 34},
    ic_lv_seg_8 = {18, 266, 34, 34},
    ic_lv_seg_9 = {18, 266, 34, 34},
    ic_lv_segc_1 = {18, 268, 30, 30},
    ic_lv_segc_10 = {18, 268, 30, 30},
    ic_lv_segc_11 = {18, 268, 30, 30},
    ic_lv_segc_12 = {18, 268, 30, 30},
    ic_lv_segc_2 = {18, 268, 30, 30},
    ic_lv_segc_3 = {18, 268, 30, 30},
    ic_lv_segc_4 = {18, 268, 30, 30},
    ic_lv_segc_5 = {18, 268, 30, 30},
    ic_lv_segc_6 = {18, 268, 30, 30},
    ic_lv_segc_7 = {18, 268, 30, 30},
    ic_lv_segc_8 = {18, 268, 30, 30},
    ic_lv_segc_9 = {18, 268, 30, 30},
    ic_lv_shead_1 = {104, 332, 590, 30},
    ic_lv_shead_2 = {1054, 332, 590, 30},
    ic_lv_sicon_1 = {38, 326, 52, 52},
    ic_lv_sicon_2 = {988, 326, 52, 52},
    ic_lv_side_1 = {18, 312, 934, 548},
    ic_lv_side_2 = {968, 312, 934, 548},
    ic_lv_sideh = {36, 918, 164, 26},
    ic_lv_smore_1 = {38, 830, 880, 24},
    ic_lv_smore_2 = {988, 830, 880, 24},
    ic_lv_st_1 = {210, 914, 204, 34},
    ic_lv_st_2 = {420, 914, 204, 34},
    ic_lv_st_3 = {630, 914, 204, 34},
    ic_lv_stag_1 = {680, 336, 200, 20},
    ic_lv_stag_2 = {1630, 336, 200, 20},
    ic_lv_supph = {36, 962, 164, 26},
    ic_lv_top = {18, 132, 1884, 94},
    ic_lv_turns = {1140, 182, 530, 26},
    ic_law_p_fx4 = {1320, 350, 558, 26},
    ic_law_p_fx5 = {1320, 376, 558, 26},
    ic_law_p_fx6 = {1320, 402, 558, 26},
    ic_mark_laws = {1688, 64, 28, 28},
    ic_tab_laws = {1482, 62, 240, 32},
    ic_off_title = {703, 128, 514, 44},
    ic_gc_btn_1 = {116, 878, 240, 38},
    ic_gc_btn_2 = {478, 878, 240, 38},
    ic_gc_btn_3 = {840, 878, 240, 38},
    ic_gc_btn_4 = {1202, 878, 240, 38},
    ic_gc_btn_5 = {1564, 878, 240, 38},
    ic_gc_card_1 = {66, 334, 340, 600},
    ic_gc_card_2 = {428, 334, 340, 600},
    ic_gc_card_3 = {790, 334, 340, 600},
    ic_gc_card_4 = {1152, 334, 340, 600},
    ic_gc_card_5 = {1514, 334, 340, 600},
    ic_gc_fx_1 = {86, 720, 300, 26},
    ic_gc_fx_2 = {448, 720, 300, 26},
    ic_gc_fx_3 = {810, 720, 300, 26},
    ic_gc_fx_4 = {1172, 720, 300, 26},
    ic_gc_fx_5 = {1534, 720, 300, 26},
    ic_gc_fxh_1 = {86, 694, 300, 26},
    ic_gc_fxh_2 = {448, 694, 300, 26},
    ic_gc_fxh_3 = {810, 694, 300, 26},
    ic_gc_fxh_4 = {1172, 694, 300, 26},
    ic_gc_fxh_5 = {1534, 694, 300, 26},
    ic_gc_icon_1 = {180, 360, 112, 112},
    ic_gc_icon_2 = {542, 360, 112, 112},
    ic_gc_icon_3 = {904, 360, 112, 112},
    ic_gc_icon_4 = {1266, 360, 112, 112},
    ic_gc_icon_5 = {1628, 360, 112, 112},
    ic_gc_loy_1_1 = {86, 780, 300, 26},
    ic_gc_loy_1_2 = {86, 806, 300, 26},
    ic_gc_loy_1_3 = {86, 832, 300, 26},
    ic_gc_loy_2_1 = {448, 780, 300, 26},
    ic_gc_loy_2_2 = {448, 806, 300, 26},
    ic_gc_loy_2_3 = {448, 832, 300, 26},
    ic_gc_loy_3_1 = {810, 780, 300, 26},
    ic_gc_loy_3_2 = {810, 806, 300, 26},
    ic_gc_loy_3_3 = {810, 832, 300, 26},
    ic_gc_loy_4_1 = {1172, 780, 300, 26},
    ic_gc_loy_4_2 = {1172, 806, 300, 26},
    ic_gc_loy_4_3 = {1172, 832, 300, 26},
    ic_gc_loy_5_1 = {1534, 780, 300, 26},
    ic_gc_loy_5_2 = {1534, 806, 300, 26},
    ic_gc_loy_5_3 = {1534, 832, 300, 26},
    ic_gc_loyh_1 = {86, 754, 300, 26},
    ic_gc_loyh_2 = {448, 754, 300, 26},
    ic_gc_loyh_3 = {810, 754, 300, 26},
    ic_gc_loyh_4 = {1172, 754, 300, 26},
    ic_gc_loyh_5 = {1534, 754, 300, 26},
    ic_gc_name2_1 = {82, 518, 308, 30},
    ic_gc_name2_2 = {444, 518, 308, 30},
    ic_gc_name2_3 = {806, 518, 308, 30},
    ic_gc_name2_4 = {1168, 518, 308, 30},
    ic_gc_name2_5 = {1530, 518, 308, 30},
    ic_gc_name_1 = {82, 488, 308, 30},
    ic_gc_name_2 = {444, 488, 308, 30},
    ic_gc_name_3 = {806, 488, 308, 30},
    ic_gc_name_4 = {1168, 488, 308, 30},
    ic_gc_name_5 = {1530, 488, 308, 30},
    ic_gc_now = {360, 218, 1200, 44},
    ic_gc_nowrule = {160, 268, 1600, 26},
    ic_gc_rule_1_1 = {86, 584, 300, 26},
    ic_gc_rule_1_2 = {86, 610, 300, 26},
    ic_gc_rule_1_3 = {86, 636, 300, 26},
    ic_gc_rule_1_4 = {86, 662, 300, 26},
    ic_gc_rule_2_1 = {448, 584, 300, 26},
    ic_gc_rule_2_2 = {448, 610, 300, 26},
    ic_gc_rule_2_3 = {448, 636, 300, 26},
    ic_gc_rule_2_4 = {448, 662, 300, 26},
    ic_gc_rule_3_1 = {810, 584, 300, 26},
    ic_gc_rule_3_2 = {810, 610, 300, 26},
    ic_gc_rule_3_3 = {810, 636, 300, 26},
    ic_gc_rule_3_4 = {810, 662, 300, 26},
    ic_gc_rule_4_1 = {1172, 584, 300, 26},
    ic_gc_rule_4_2 = {1172, 610, 300, 26},
    ic_gc_rule_4_3 = {1172, 636, 300, 26},
    ic_gc_rule_4_4 = {1172, 662, 300, 26},
    ic_gc_rule_5_1 = {1534, 584, 300, 26},
    ic_gc_rule_5_2 = {1534, 610, 300, 26},
    ic_gc_rule_5_3 = {1534, 636, 300, 26},
    ic_gc_rule_5_4 = {1534, 662, 300, 26},
    ic_gc_ruleh_1 = {86, 558, 300, 26},
    ic_gc_ruleh_2 = {448, 558, 300, 26},
    ic_gc_ruleh_3 = {810, 558, 300, 26},
    ic_gc_ruleh_4 = {1172, 558, 300, 26},
    ic_gc_ruleh_5 = {1534, 558, 300, 26},
    ic_law_p_bar = {1320, 618, 558, 14},
    ic_law_p_baraye = {1320, 618, 558, 14},
    ic_law_p_barnay = {1320, 618, 558, 14},
    ic_law_p_barrim = {1320, 618, 558, 14},
    ic_lv_barrim = {18, 266, 1884, 34},
}
-- THE LAWS TAB'S STATIC CELLS, by prefix: the board's on the board, the vote's
-- on the vote, nothing of either on any other view.
ICUI.LAW_BOARD_KEYS, ICUI.LAW_VOTE_KEYS = {}, {}
for name in pairs(ICUI.PANEL_XY) do
    if string.sub(name, 1, 7) == "ic_law_" then
        ICUI.LAW_BOARD_KEYS[#ICUI.LAW_BOARD_KEYS + 1] = name
    elseif string.sub(name, 1, 6) == "ic_lv_" then
        ICUI.LAW_VOTE_KEYS[#ICUI.LAW_VOTE_KEYS + 1] = name
    end
end
table.sort(ICUI.LAW_BOARD_KEYS)
table.sort(ICUI.LAW_VOTE_KEYS)
-- THE GOVERNMENT CHOOSER'S CELLS: five cards, drawn while the doctrine picker
-- is up and hidden everywhere else.
ICUI.GOV_CARDS, ICUI.GC_RULE_LINES, ICUI.GC_LOY_LINES = 5, 4, 3
ICUI.GC_KEYS = {}
for name in pairs(ICUI.PANEL_XY) do
    if string.sub(name, 1, 6) == "ic_gc_" then ICUI.GC_KEYS[#ICUI.GC_KEYS + 1] = name end
end
table.sort(ICUI.GC_KEYS)
-- Segment width is derived from the house count in BOTH files: a literal width
-- runs the later segments past the panel edge.
ICUI.CREST_PX = 40
-- WHO HOLDS SLICE i. The runs are counted in slices, so this is a walk of the
-- seating order and not arithmetic - and a slice nobody holds cannot happen,
-- because the runs always tile the sweep exactly.
function ICUI.slice_owner(slots, i)
    for k = 1, #slots do
        if i < slots[k].from + slots[k].n then return slots[k].slug end
    end
    return nil
end

-- ONE SLICE OF THE PIE, in one party's colour. Must match wedge_path() in
-- tools/gen_ic_ui.py. A missing imagepath draws a blank square and logs
-- nothing, so the slice number is padded the same way on both sides.
function ICUI.wedge_path(i, slug)
    return string.format("ui/derpy_ic/wedge_%02d_%s.png", i, slug or "none")
end

-- ANYTHING PLACED ON THE PIE BY ANGLE rather than by rectangle: the crests,
-- which ride a ring inside the fill at the middle of their own wedge. Returns
-- the TOP-LEFT, because that is what MoveTo takes - a centre handed to MoveTo
-- puts every crest half its own width down and to the right, which is the kind
-- of wrong that looks deliberate. Screen y grows downward, so the sine is
-- subtracted and the ring rises above the baseline.
function ICUI.arc_xy(radius, f, size)
    return ICUI.arc_box(radius, f, size, size)
end

-- The same thing for a cell that is not square - a share label is wide and
-- short - because centring a 72x24 box with one "size" puts it 24px left of
-- where it belongs and nothing says so.
function ICUI.arc_box(radius, f, w, h)
    local a = math.pi * (1 - f)
    return math.floor(ICUI.DIAL_CX + radius * math.cos(a) - w / 2 + 0.5),
           math.floor(ICUI.DIAL_CY - radius * math.sin(a) - h / 2 + 0.5)
end

-- EVERY WEDGE IS THE WHOLE PIE BOX and every one of them is at the same place.
-- The picture carries the shape, so there is nothing per-slice to place.
for i = 0, ICUI.DIAL_SLICES - 1 do
    ICUI.PANEL_XY[string.format("ic_wedge_%02d", i)] =
        {ICUI.DIAL_CX - ICUI.DIAL_R, ICUI.DIAL_CY - ICUI.DIAL_R,
         ICUI.DIAL_R * 2, ICUI.DIAL_R}
end
-- ONE WALL PER PARTY, sharing the pie's box exactly as the wedges do - the
-- line is drawn from the centre and the PICTURE carries the angle, because the
-- engine cannot turn a component and sixty angles is sixty pictures. Which one
-- a wall wears is decided at every draw; this is only where they wait.
for i = 0, ICUI.MAX_HOUSES - 1 do
    ICUI.PANEL_XY[string.format("ic_div_%02d", i)] =
        {ICUI.DIAL_CX - ICUI.DIAL_R, ICUI.DIAL_CY - ICUI.DIAL_R,
         ICUI.DIAL_R * 2, ICUI.DIAL_R}
end
-- ONE CREST PER SEAT, not per cell: it rides the inner ring at the middle of
-- its own party's wedge. They are placed properly at every draw; this is only
-- where they wait.
for i = 0, IC.MAX_SEATS - 1 do
    local x, y = ICUI.arc_xy(ICUI.CREST_R, 0.5, ICUI.CREST_PX)
    ICUI.PANEL_XY[string.format("ic_barc_%02d", i)] =
        {x, y, ICUI.CREST_PX, ICUI.CREST_PX}
    -- ONE SHARE LABEL PER SEAT, on the same ring rule as the crest and inside
    -- it. Same reason there is one per seat and not one per party: a component
    -- cannot be created after the panel is.
    local sx, sy = ICUI.arc_box(ICUI.SHARE_R, 0.5, ICUI.SHARE_W, ICUI.SHARE_H)
    ICUI.PANEL_XY[string.format("ic_barp_%02d", i)] =
        {sx, sy, ICUI.SHARE_W, ICUI.SHARE_H}
end

-- The portrait keeps y=2 because it fills the row rather than sitting inside
-- it; every text cell is (ROW_H - its height) / 2 from the top. Text cells are
-- 26 tall because the panel draws in body_16.
ICUI.ROW_CHILD_XY = {
    ic_row_port      = {12, 2, 104, 57},
    ic_row_e         = {1680, 15, 170, 32},
    -- The house crest, beside the House column: the faction's own flag, which
    -- is the only thing on a row that carries its colours.
    ic_row_crest     = {638, 12, 36, 36},
    ic_row_a         = {128, 18, 502, 26},
    ic_row_b         = {690, 18, 360, 26},
    -- RANK IS NARROW: it holds one or two digits, and the party name beside it
    -- is up to 30 characters.
    ic_row_c         = {1070, 18, 45, 26},
    ic_row_d         = {1170, 18, 490, 26},
    -- THE SECOND BUTTON: REFUSE on the Petitions tab, hidden everywhere else.
    -- 156 so MAKE PEACE fits it at every box down to 1600 (check 20k).
    ic_row_f         = {1520, 15, 156, 32},
}

-- Every cell sits inside the card's 30px frame band: at margin 18 the frame is
-- sliced through its own corner ornament and the text sits on the rail.
-- The name and the effect run the card's full width; only the short cells
-- share the middle with the face. See CARD_LAYOUT in tools/gen_ic_ui.py.
ICUI.CARD_CHILD_XY = {
    ic_card_name     = {30, 30, 304, 20},
    ic_card_port     = {30, 54, 86, 47},
    ic_card_holder   = {124, 52, 210, 20},
    ic_card_crest    = {124, 74, 16, 16},
    ic_card_house    = {144, 74, 190, 16},
    ic_card_button   = {124, 90, 84, 22},
    ic_card_need     = {212, 90, 122, 22},
    ic_card_term     = {30, 114, 304, 18},
    ic_card_effect   = {30, 136, 304, 18},
}

-- THE ZIGGURAT. One card per office, in four centred bands of 2 / 3 / 4 / 5.
-- Every number below is also in tools/gen_ic_ui.py and the gate compares the
-- two grids position by position, because a pyramid built twice from the same
-- arithmetic is a pyramid built twice.
ICUI.CARDS_X = 18
ICUI.CARDS_Y = 192
ICUI.CARD_GAP_X = 16
ICUI.CARD_GAP_Y = 14
ICUI.CARD_W = 364
ICUI.CARD_H = 184
ICUI.CONTENT_W = 1884
ICUI.CARD_XY = {}
for row = 1, #IC.TIERS do
    local n = IC.TIER_SEATS[IC.TIERS[row]]
    local band = n * ICUI.CARD_W + (n - 1) * ICUI.CARD_GAP_X
    local x0 = ICUI.CARDS_X + math.floor((ICUI.CONTENT_W - band) / 2)
    for col = 0, n - 1 do
        ICUI.CARD_XY[#ICUI.CARD_XY + 1] = {
            x0 + col * (ICUI.CARD_W + ICUI.CARD_GAP_X),
            ICUI.CARDS_Y + (row - 1) * (ICUI.CARD_H + ICUI.CARD_GAP_Y),
        }
    end
end

-- THE LAW CARDS AND THE PARTY BLOCKS (gen_ic_ui LAW_* and LB_*). Card i is
-- category ceil(i/5), option (i-1)%5+1: the grid is column-major.
ICUI.LAW_W, ICUI.LAW_H = 306, 150
ICUI.LAWS_X, ICUI.LAWS_Y = 18, 186
ICUI.LAW_GAP_X, ICUI.LAW_GAP_Y = 12, 8
ICUI.LAW_CHILD_XY = {
    ic_law_foot = {14, 114, 238, 20},
    ic_law_fx1 = {14, 56, 290, 18},
    ic_law_fx2 = {14, 74, 290, 18},
    ic_law_fx3 = {14, 92, 290, 18},
    ic_law_icon = {12, 10, 44, 44},
    ic_law_mark = {266, 110, 28, 28},
    ic_law_name = {60, 8, 240, 22},
    ic_law_name2 = {60, 30, 240, 22},
}
ICUI.LAW_GLOW_INDEX, ICUI.LAW_SEL_INDEX = 2, 3
ICUI.LAW_GLOW = "ui/skins/default/dlc23_chd_hell_forge/button_square_extra_large_selected.png"
ICUI.LAW_XY = {}
for col = 0, 3 do
    for row = 0, 4 do
        ICUI.LAW_XY[#ICUI.LAW_XY + 1] = {ICUI.LAWS_X + col * (ICUI.LAW_W + ICUI.LAW_GAP_X),
                                         ICUI.LAWS_Y + row * (ICUI.LAW_H + ICUI.LAW_GAP_Y)}
    end
end
ICUI.LB_W, ICUI.LB_H = 880, 104
ICUI.LB_X, ICUI.LB_Y, ICUI.LB_SIDE_DX, ICUI.LB_GAP = 38, 396, 950, 4
ICUI.LB_PER_SIDE, ICUI.LB_MEN = 4, 3
ICUI.LB_CHILD_XY = {
    ic_lb_crest = {0, 0, 52, 52},
    ic_lb_face_1 = {64, 54, 70, 38},
    ic_lb_face_2 = {330, 54, 70, 38},
    ic_lb_face_3 = {596, 54, 70, 38},
    ic_lb_inf_1 = {138, 76, 186, 24},
    ic_lb_inf_2 = {404, 76, 186, 24},
    ic_lb_inf_3 = {670, 76, 186, 24},
    ic_lb_level = {64, 28, 640, 20},
    ic_lb_man_1 = {138, 54, 186, 18},
    ic_lb_man_2 = {404, 54, 186, 18},
    ic_lb_man_3 = {670, 54, 186, 18},
    ic_lb_more = {720, 28, 160, 20},
    ic_lb_name = {64, 2, 480, 22},
    ic_lb_pip_1 = {700, 8, 24, 14},
    ic_lb_pip_2 = {730, 8, 24, 14},
    ic_lb_pip_3 = {760, 8, 24, 14},
    ic_lb_total = {800, 4, 80, 22},
    ic_lb_win_1 = {138, 76, 186, 24},
    ic_lb_win_2 = {404, 76, 186, 24},
    ic_lb_win_3 = {670, 76, 186, 24},
}
ICUI.LB_XY = {}
for side = 0, 1 do
    for k = 0, ICUI.LB_PER_SIDE - 1 do
        ICUI.LB_XY[#ICUI.LB_XY + 1] = {ICUI.LB_X + side * ICUI.LB_SIDE_DX,
                                       ICUI.LB_Y + k * (ICUI.LB_H + ICUI.LB_GAP)}
    end
end
ICUI.LAW_SEGS, ICUI.LAW_LINES = 12, 5

-- THE INTRIGUE TAB: ONE COLUMN PER CATEGORY OF MOVE.
--
-- A column per category says which moves are alternatives to each other
-- ("these four do the same kind of thing to a man") without a word of
-- explanation.
--
-- THE DEEPEST CATEGORY SETS THE CARD HEIGHT, so moving a move between categories
-- reshapes the card - which is why the columns and their depths are read off
-- IC.PLOT_CATS and IC.PLOTS rather than typed here. gen_ic_ui.py derives the same
-- grid from the same two tables and import_iron_court.py compares them.
--
-- WHAT THE COLUMNS COST: the warning band. Four cards deep leaves no room for a
-- row strip above the grid, so the clocks and snubs ride ic_alert instead - one
-- line, with a count of the rest. See ICUI.draw_intrigue.
ICUI.PLOTS_X = ICUI.CARDS_X
ICUI.PLOTS_HDR_Y = ICUI.ROWS_Y - 20
ICUI.PLOTS_HDR_H = 44
ICUI.PLOTS_Y = ICUI.PLOTS_HDR_Y + ICUI.PLOTS_HDR_H + 10
ICUI.PLOT_COLS = #IC.PLOT_CATS
ICUI.PLOT_COUNTS = {}
ICUI.PLOT_DEPTH = 0
for i = 1, ICUI.PLOT_COLS do
    local n = #IC.plots_in(IC.PLOT_CATS[i].key)
    ICUI.PLOT_COUNTS[i] = n
    if n > ICUI.PLOT_DEPTH then ICUI.PLOT_DEPTH = n end
end
ICUI.PLOT_W = math.floor((ICUI.CONTENT_W
    - (ICUI.PLOT_COLS - 1) * ICUI.CARD_GAP_X) / ICUI.PLOT_COLS)
-- 978 IS ic_page_prev's y, which is where the pager sits and the lowest a card
-- may reach. It is the panel layout's number and gen_ic_ui.py reads it from
-- PANEL_LAYOUT; the gate compares the heights the two arrive at.
--
-- NO NUMBER ON THE LEFT OF AN OPERATOR IN THIS CHUNK. It holds over 255
-- constants, and past that the game's compiler loads a left-hand literal into a
-- register the right operand then lands on: `978 - 6 - ICUI.PLOTS_Y` ran as
-- 226 - 226, PLOT_H came out -11 and every move card in a column stacked 3px
-- below the last. Stock Lua gets it right, so only tools/check_lua_literal_left.py
-- sees it.
local plot_floor = 978 - 6
ICUI.PLOT_H = math.floor((plot_floor - ICUI.PLOTS_Y
    - (ICUI.PLOT_DEPTH - 1) * ICUI.CARD_GAP_Y) / ICUI.PLOT_DEPTH)

function ICUI.plot_col_x(col)          -- col is 0-based, as the grid builds it
    return ICUI.PLOTS_X + col * (ICUI.PLOT_W + ICUI.CARD_GAP_X)
end

-- Column by column, in IC.PLOT_CATS' order. ICUI.plot_at[i] is the move card i
-- draws, so a click needs no arithmetic to get back to it.
ICUI.PLOT_XY = {}
ICUI.plot_at = {}
for col = 1, ICUI.PLOT_COLS do
    local moves = IC.plots_in(IC.PLOT_CATS[col].key)
    for row = 1, #moves do
        ICUI.PLOT_XY[#ICUI.PLOT_XY + 1] = {
            ICUI.plot_col_x(col - 1),
            ICUI.PLOTS_Y + (row - 1) * (ICUI.PLOT_H + ICUI.CARD_GAP_Y),
        }
        ICUI.plot_at[#ICUI.PLOT_XY] = moves[row]
    end
end

-- ONE GRID PER RACE. A move with `race` is in its race's grid only, so the
-- Chaos Dwarf grid above stays sixteen cards and the Dwarf grid has Pay the
-- Weregild in the party column. Same card size for both:
-- gen_ic_ui.check_plot_depths holds every race's columns to PLOT_DEPTH.
-- ICUI.use_plot_grid picks one when the panel opens.
ICUI.PLOT_GRIDS = {}
for _, rk in ipairs(IC.RACE_ORDER) do
    local g = {xy = {}, at = {}, counts = {}}
    for col = 1, ICUI.PLOT_COLS do
        local moves = IC.plots_in(IC.PLOT_CATS[col].key, rk)
        g.counts[col] = #moves
        for row = 1, #moves do
            g.xy[#g.xy + 1] = {
                ICUI.plot_col_x(col - 1),
                ICUI.PLOTS_Y + (row - 1) * (ICUI.PLOT_H + ICUI.CARD_GAP_Y),
            }
            g.at[#g.xy] = moves[row]
        end
    end
    ICUI.PLOT_GRIDS[rk] = g
end

-- THE BLURB IS THREE CELLS, NOT ONE. twui text never wraps - the emitter writes
-- texthbehaviour="Never split" on every cell deliberately, because of the three
-- values the engine has, "Resize" breaks to one word per line and draws outside
-- the height the component declares. More lines means more components, and
-- ICUI.fit_lines measures the split with the engine's own metric.
ICUI.PLOT_BLURB_LINES = 4
ICUI.PLOT_PAD = 30
ICUI.PLOT_FOOT_PAD = 10
ICUI.PLOT_ICON_PX = 40
ICUI.PLOT_INNER_W = ICUI.PLOT_W - ICUI.PLOT_PAD * 2
ICUI.PLOT_CHILD_XY = {
    ic_plot_icon = {ICUI.PLOT_PAD, 26, ICUI.PLOT_ICON_PX, ICUI.PLOT_ICON_PX},
    ic_plot_name = {ICUI.PLOT_PAD + ICUI.PLOT_ICON_PX + 8, 30,
                    ICUI.PLOT_W - ICUI.PLOT_PAD * 2 - ICUI.PLOT_ICON_PX - 8, 20},
    ic_plot_cost = {ICUI.PLOT_PAD, ICUI.PLOT_H - ICUI.PLOT_FOOT_PAD - 22, 110, 22},
    ic_plot_go   = {ICUI.PLOT_W - ICUI.PLOT_PAD - 90,
                    ICUI.PLOT_H - ICUI.PLOT_FOOT_PAD - 22, 90, 22},
}
ICUI.PLOT_BLURB_KEYS = {}
for i = 1, ICUI.PLOT_BLURB_LINES do
    local key = "ic_plot_b" .. i
    ICUI.PLOT_BLURB_KEYS[i] = key
    ICUI.PLOT_CHILD_XY[key] = {ICUI.PLOT_PAD, (i - 1) * 18 + 68,
                               ICUI.PLOT_INNER_W, 18}
end

-- ONE HEADER PER CATEGORY COLUMN, appended to PANEL_XY rather than typed into
-- it: the columns are derived from IC.PLOT_CATS, so the cells that name them
-- have to be. gen_ic_ui.py adds the same names to PANEL_LAYOUT from the same
-- table, and a component NO layout table names cannot draw at all.
--
-- HERE AND NOT BESIDE THE REST OF PANEL_XY, because it reads PLOT_COLS and
-- plot_col_x, and both are declared in this block: up there the loop limit is
-- nil and the file does not load.
for _i = 1, ICUI.PLOT_COLS do
    ICUI.PANEL_XY["ic_plotcat_" .. _i] = {ICUI.plot_col_x(_i - 1),
                                          ICUI.PLOTS_HDR_Y,
                                          ICUI.PLOT_W, ICUI.PLOTS_HDR_H}
end

-- ONE CARD PER PARTY: TWO ACROSS, THREE DOWN, IN THE RIGHT COLUMN. The dial
-- is beside the grid, so the grid has half the width and all of the height:
-- two cards of 455 and a 371px name cell.
--
-- SIX SLOTS, NOT TEN. A court opens with the Crown and two to four rivals, so
-- five is the common case and it still fits one page; only confederates reach a
-- second, and the pager is what they reach it by.
ICUI.PARTY_COLS = 2
ICUI.PARTY_ROWS = 3
ICUI.PARTY_GAP_X = 16
ICUI.PARTY_GAP_Y = 14
ICUI.PARTY_W = 455
ICUI.PARTY_H = 266
-- THE TOP OF THE RIGHT COLUMN'S BODY, under its header: the dial is in the
-- other column, so the grid does not wait for it.
ICUI.PARTIES_X = 976
ICUI.PARTIES_Y = 146
ICUI.PARTY_SLOTS = ICUI.PARTY_COLS * ICUI.PARTY_ROWS
ICUI.PARTY_XY = {}
for row = 1, ICUI.PARTY_ROWS do
    for col = 0, ICUI.PARTY_COLS - 1 do
        ICUI.PARTY_XY[#ICUI.PARTY_XY + 1] = {
            ICUI.PARTIES_X + col * (ICUI.PARTY_W + ICUI.PARTY_GAP_X),
            ICUI.PARTIES_Y + (row - 1) * (ICUI.PARTY_H + ICUI.PARTY_GAP_Y),
        }
    end
end

-- WHERE ic_lbl_section GOES ON THE COURT TAB, which is inside the Crown's box
-- rather than across the top of the panel. The component is shared by all five
-- views, so it cannot simply be moved - refresh() puts it here when the court
-- is up and back at ICUI.PANEL_XY.ic_lbl_section otherwise.
ICUI.COURT_SECTION_XY = {48, 665, 322, 26}

-- THE COURT TAB'S OWN FURNITURE: the two column headers, the rule between
-- them and the plate the Crown's block sits on. Listed rather than named one by
-- one at each of the two call sites, because the fault when the two lists drift
-- is invisible on the court tab and only shows up on a different one.
-- AND THE CROWN'S THREE RULES: one under each half's heading and one between
-- the halves.
ICUI.COLUMN_KEYS = {"ic_col_left", "ic_col_right", "ic_divider", "ic_crown_box",
                    "ic_crown_rule_l", "ic_crown_rule_r", "ic_crown_rule_v"}

-- THE CROWN'S BLOCK, as one list. It is shown by draw_leader and hidden by the
-- dispatcher, and a name in one of those and not the other is a label that never
-- leaves the screen.
ICUI.LEADER_KEYS = {"ic_leader_lbl", "ic_leader_port", "ic_leader_name",
                    "ic_leader_party", "ic_leader_trait", "ic_leader_t1",
                    "ic_leader_t2"}

-- THE LEFT HALF OF THE CROWN'S BOX: the share, the band, and one line per
-- effect. Named rather than counted out of a loop: FX_KEYS in gen_ic_ui.py is
-- this list, and it refuses a band with more effects than there are lines.
ICUI.FX_KEYS = {"ic_control_fx", "ic_control_fx2", "ic_control_fx3",
                "ic_control_fx4"}
ICUI.CONTROL_KEYS = {"ic_control", "ic_control_band", "ic_control_fx",
                     "ic_control_fx2", "ic_control_fx3", "ic_control_fx4"}

-- WHAT EACH LINE OF THE CROWN'S BLOCK IS, as an icon before it. The share wears
-- the influence icon, the band the Tower of Zharr's tier icon, and each effect
-- the icon CA gives that effect in its own db effects table - keyed by the
-- short label the effect line starts with, which tools/import_iron_court.py
-- holds against the generator's EFFECT_SHORT.
ICUI.BAND_ICON = "ui/campaign ui/effect_bundles/chd_toz_tier.png"
ICUI.CHD_BAND_ICON = ICUI.BAND_ICON
ICUI.FX_ICONS = {
    ["Control"]         = "ui/campaign ui/effect_bundles/public_order.png",
    ["Building income"] = "ui/campaign ui/effect_bundles/income.png",
    ["Upkeep"]          = "ui/campaign ui/effect_bundles/military_spending.png",
    ["Conclave Influence"] = "ui/campaign ui/effect_bundles/chd_conclave_influence.png",
}

-- AN EFFECT LINE WITH ITS ICON, or bare if its label has none.
function ICUI.fx_line(line)
    line = line or ""
    local label = string.match(line, "^(.-)%s*[%+%-]%d")
    if not (label and ICUI.FX_ICONS[label]) then return line end
    return string.format("[[img:%s]][[/img]]%s", ICUI.FX_ICONS[label], line)
end

-- The party card's own children, panel-relative to the CARD. Must match
-- PARTY_LAYOUT in tools/gen_ic_ui.py; the gate compares them entry by entry.
-- NO BUTTON ON THE CARD: the card itself is the control (click to choose the
-- party, click again for its members), and ic_party_state carries the mood.
ICUI.PARTY_CHILD_XY = {
    ic_party_crest   = {30, 30, 24, 24},
    ic_party_name    = {60, 30, 365, 24},
    ic_party_name2   = {30, 58, 221, 24},
    ic_party_state   = {259, 58, 166, 24},
    ic_party_port    = {30, 88, 100, 55},
    ic_party_leader  = {138, 88, 287, 22},
    ic_party_ltrait  = {138, 112, 287, 22},
    ic_party_nums    = {138, 136, 287, 22},
    ic_party_t1      = {30, 162, 236, 22},
    ic_party_t2      = {30, 186, 236, 22},
    ic_party_trend   = {30, 210, 236, 22},
    ic_party_members = {270, 162, 155, 22},
    ic_party_offices = {270, 186, 155, 22},
    ic_party_govs    = {270, 210, 155, 22},
}
-- THE CHOSEN CARD'S FRAME, and the slot it goes in. The slot must match
-- PARTY_SEL_INDEX in tools/gen_ic_ui.py: slots 0 and 1 are the plate and the
-- border every card wears, so the frame is the third.
ICUI.PARTY_SEL_INDEX = 2
ICUI.PARTY_SELECTED =
    "ui/skins/default/dlc25_gunnery_school/frame_unit_card_selected.png"

-- THE SEAT'S RIM: CA's completed-district glow off the Tower of Zharr, redrawn
-- with SQUARE corners, since CA's own file is a rounded rectangle and leaves the
-- card's corners dark. Each kind of component carries one layer per look, all
-- shipping MASK_NONE; ICUI.set_rim writes the rim into one and clears the rest.
-- Must match RIM_ART and CARD_RIM / PARTY_RIM in tools/gen_ic_ui.py
-- (check_rim_slots).
ICUI.RIM_ART = "ui/derpy_ic/seat_rim.png"
-- A FAILED PLOT'S, in ash: the lit rim is CA's red, and a colour on the layer
-- can only darken a picture, so a tinted rim still reads as success.
ICUI.RIM_ART_FAIL = "ui/derpy_ic/seat_rim_fail.png"
ICUI.RIMS = {
    card = {lit = 2, dim = 3, held = 4},
    party = {lit = 3, fail = 4},
}

-- THE CLAIM BURST: CA's seat-claimed starburst (tools/gen_ic_ui.py BURST_FILE).
ICUI.BURST = "derpy_ic_burst"
ICUI.PATH_BURST = "ui/campaign ui/derpy_ic_burst.twui.xml"
ICUI.BURST_SECONDS = 1.3    -- 20 frames at 60 ms, and a little over
-- A SEAT FILLED is a ritual, not a message: CA's own ritual click.
ICUI.SOUND_SEAT = "UI_CLICK_Begin_Ritual"

ICUI.btn_at = nil
ICUI.view = "court"
-- THE CHOSEN PARTY, by slug and not by card: a card is rebuilt with its list,
-- and a choice that followed the card would land on whichever party the next
-- list put there. Nil until the player clicks one; cleared on close.
ICUI.sel = nil
-- THE PETITIONS AS THEY WERE LAST DRAWN, one entry per row - {kind = "offer",
-- slug = ...} or {kind = "demand"} - so a click answers the petition the
-- player saw rather than a list re-derived after it changed.
ICUI.petition_rows = {}
-- When set, the panel is choosing a character for something instead of showing a
-- view: {kind = "office", key = <office slug>} or {kind = "gov", key = <province>}.
-- It is its own mode rather than a fifth tab because it is modal - you are
-- answering a question, and the tabs are how you abandon it.
ICUI.pick = nil
-- The character cqi drawn on each row of the LAST picker draw, so a click on a
-- row resolves to a man without re-deriving the list and risking a different order.
ICUI.pick_rows = {}
-- A sentence explaining why the last click did nothing. Without it, an action the
-- rules refuse is indistinguishable from a dead button.
ICUI.notice = nil

local function log(text)
    -- `out` IS A TABLE, NOT A FUNCTION. CA builds it in all_scripted.lua as
    -- `local out = {}` with one entry per channel (out.ui, out.design, ...) and
    -- then makes it callable with a `__call` metamethod. So out("x") works while
    -- type(out) == "table", and a `type(out) == "function"` guard is never true
    -- and silently discards every line.
    --
    -- pcall, because a callable table is still not guaranteed callable.
    if out then pcall(function() out("XXX derpy_ic " .. tostring(text) .. " XXX") end) end
end

local function root()
    return core:get_ui_root()
end

-- find_uicomponent returns FALSE, not nil. is_uicomponent is a TYPE test and a
-- DESTROYED component still passes it, which is why nothing here is ever cached.
-- NOT BEFORE THE UI EXISTS. Clicks fire on the loading screen, and asking for
-- the root there writes three SCRIPT ERRORs a click - 24 in every launch's log.
local function comp(name, parent)
    if not parent and not core:is_ui_created() then return nil end
    local c = find_uicomponent(parent or root(), name)
    if is_uicomponent(c) then return c end
    return nil
end

-- core:get_screen_resolution() is literally ui_root:Dimensions(). It is
-- Dimensions() and NOT Bounds(): Bounds() is the extent INCLUDING children, so
-- while some HUD component is transiently oversized the root's bounds balloon
-- past the real display - and a guard asking that same inflated question passes a
-- button that is off screen.
local function screen()
    return root():Dimensions()
end

-- SetText writes EVERY state. SetStateText writes only the CURRENT one and takes
-- a stringtable KEY as its second argument, not a state name. Both mistakes
-- fail with no script error:
--   * a tab caption blanks the instant the cursor arrives, because the string
--     went to `standard` and `hover` never got it;
--   * a redraw while the cursor is over a tab writes `hover`, and `standard`
--     keeps the previous view's string, which reads as a view that failed to
--     switch.
local function set_text(c, text)
    if not c then return end
    pcall(function() c:SetText(tostring(text), "") end)
    if ICUI.grey_refused then ICUI.grey_refused(c, text) end
end

local function loc(key, fallback)
    local ok, text = pcall(common.get_localised_string, key)
    if ok and text and text ~= "" then return text end
    return fallback or key
end

-- THE OPENER, on the top resource strip, to the LEFT of the Great Guilds'
-- button, so the row reads Iron Court, Guilds, Exchange.
--
-- resources_bar IS THE ART. resources_bar_holder overhangs it by 133px left and
-- 94px right and describes nothing that is drawn, so a button placed from it
-- lands on open terrain. The strip is read as a RULER ONLY: this button is
-- created on the UI ROOT and never parented to anything, because a layout group
-- owns its children's positions and MoveTo never gets to have the fight (the
-- rites ring is one: button_rituals is a member of a RadialList of radius 95).
--
-- Positions are DERIVED FROM THE STRIP, never read off the neighbouring buttons.
-- A fallback read while the real anchor is still loading resolves to different
-- geometry (the Exchange's button jumped 133px). Two formulas over one anchor
-- cannot disagree; a read of a component that is still moving can.
function ICUI.neighbours()
    -- EX and GGUI are globals in this same Lua state from the moment those
    -- scripts load, long before any HUD placement, so they are stable install
    -- tests with no race - unlike asking whether their button components exist
    -- yet, which is false for the first few seconds of every campaign either way.
    return (EX ~= nil and EX.BUTTON ~= nil), (GGUI ~= nil and GGUI.BTN_SIZE ~= nil)
end

function ICUI.btn_anchor()
    local bar = comp("resources_bar")
    if not bar then return nil, nil, "no resources_bar" end
    local bx, by = bar:Position()
    local bw, bh = bar:Dimensions()     -- Dimensions, not Bounds: full of children

    -- REFUSE AN UNSETTLED STRIP. resources_bar is animated - it slides in at load
    -- and leaves the top of the screen for cutscenes and end turn, reporting a far
    -- negative y while away. Read mid-slide it answers by = -64 with bh = 60, and a
    -- button placed from that lands ON the strip at a position that is still on
    -- screen, so every guard downstream passes it. Settled, by is -4. An off-screen
    -- READ is not an off-screen RESULT, and here is the only place it is catchable.
    if by < -ICUI.BTN_SIZE then return nil, nil, "unsettled" end

    -- Logged so the next run says exactly what geometry it worked from, rather
    -- than leaving the position to be inferred from a screenshot.
    local _have_ex, _have_gg = ICUI.neighbours()
    log(string.format("strip at %d,%d %dx%d; exchange=%s guilds=%s",
                      bx, by, bw, bh, tostring(_have_ex), tostring(_have_gg)))
    local ex_size = (EX and EX.BUTTON_SIZE) or 48
    local ex_gap = (EX and EX.BUTTON_GAP) or 4
    local gg_size = (GGUI and GGUI.BTN_SIZE) or 44

    local slot_x = bx + bw + ex_gap                 -- the Exchange's slot
    local have_ex, have_gg = ICUI.neighbours()

    -- The left edge of the leftmost button already on the row.
    local left_edge = slot_x
    if have_ex and have_gg then
        left_edge = slot_x - gg_size - ex_gap       -- the Guilds sits left of it
    end

    -- Centred on the STRIP, not on a neighbour's box: the Exchange's button is
    -- 48px and ours is 44, and centring on its box would leave the row 2px out of
    -- line. All three centre on the same strip, which is what makes them read as
    -- one row.
    local row_y = by + math.floor((bh - ICUI.BTN_SIZE) / 2)

    if have_ex or have_gg then
        -- Left means OUR right edge stops one gap short of their left edge, so
        -- the offset is our own width, not theirs - taking theirs is the easy way
        -- to overlap.
        return left_edge - ICUI.BTN_SIZE - ex_gap, row_y,
               string.format("left of %s, bar %d,%d %dx%d",
                             have_gg and "the guilds button" or "the exchange button",
                             bx, by, bw, bh)
    end
    local _ = ex_size
    return slot_x, row_y,
           string.format("in the exchange slot, bar %d,%d %dx%d", bx, by, bw, bh)
end

-- THE STANDING PLATE, on CA's character details panel.
--
-- The banded trait already puts a man's standing in CA's own trait list. This is
-- the exact figure beside it, because a band answers "which tier" and a player
-- climbing towards one wants to know how far off he is.
--
-- CREATED ON THE UI ROOT, exactly like the opener and for the same reason: a
-- layout group owns its children's positions and MoveTo never gets to have the
-- fight. CA's panel is read as a RULER ONLY.
--
-- ONE ANCHOR, READ AT RUNTIME. dy_rank is CA's own rank readout on that panel -
-- every character has a rank, so it is always there when the panel is. Its
-- SETTLED position is asked for rather than any offset written down here, so
-- nothing in this file has to know what CA's panel looks like, and a CA layout
-- change moves the plate instead of orphaning it. No fallback anchor: two
-- formulas over one position cannot disagree, a second one can.
ICUI.STANDING       = "derpy_ic_standing"
ICUI.PATH_STANDING  = "ui/campaign ui/derpy_ic_standing"
ICUI.STANDING_PANEL = "character_details_panel"
ICUI.STANDING_ANCHOR = "dy_rank"
-- STANDING_W is the widest the plate ever gets, for the on-screen test; it is
-- sized to its words (ICUI.fit_words). 26 tall, the court panel's own
-- ic_influence height, on the same Hell-Forge plate: one figure, one look.
ICUI.STANDING_W = 190
ICUI.STANDING_H = 26
-- WHO THE PANEL SHOWS. Picking another man inside the open panel raises no event the
-- plate was listening for, so the panel is asked: its context parent carries
-- the man as a CcoCampaignCharacter id - a plain id read, not a parameterised
-- CCO call, and CA's own prologue script reads it the same way.
ICUI.STANDING_CONTEXT = "character_context_parent"
-- After a click in the open panel, when to look again: the panel swaps its
-- man a moment after the click, so once soon and once for a slow swap.
ICUI.STANDING_DELAYS = {0.1, 0.5}
-- Where the plate sits relative to the anchor's top-left. Nudge these two if it
-- lands somewhere CA is already drawing; nothing else needs to change.
ICUI.STANDING_DX = 0
ICUI.STANDING_DY = 26

-- Whose panel is open. CharacterSelected is the only thing that says so - the
-- panel itself carries a CCO context, and a parameterised CCO call null-derefs
-- the UI, so it is not asked.
ICUI.selected_cqi = nil

-- WHAT A SEAT COSTS, wearing the game's own loyalty icon.
--
-- [[img:<path>]][[/img]] is CA's inline image markup, not ours, and both
-- halves of what this line does are vanilla. Measured over every
-- .loc in the game's data folder: 5001 rows use it, naming 503 registry keys
-- and 156 full PATHS - ui/skins/default/icon_stat_armour.png in 61 rows by
-- itself - so naming a file needs no ui_text_replacements row of its own. And
-- CA builds the same markup into a string in Lua at runtime, in
-- script/campaign/wh3_dlc26_ogre_camps.lua, which is the half the loc rows
-- cannot speak to.
--
-- The picture goes INSIDE the string, so the card, the three picker titles,
-- both shortfalls and the hire line all carry it without a component between
-- them.
--
-- IN FRONT OF THE NUMBER, and nothing else about the line changes, so a
-- picture that fails to resolve still leaves a line that reads correctly.
--
-- gen_ic_ui.py check 23 holds this path against the same asset index every
-- imagepath in the panel is held against, and against its own copy of it,
-- which is what check 20c measures the cost cell with.
ICUI.COST_ICON = "ui/skins/default/icon_secure_loyalty.png"

-- AND WHAT A TRAIT DOES, MARKED AS AN EFFECT.
--
-- A party's two traits and its leader's one are effects on the court:
-- IC.loyalty_terms puts every one of them into the per-turn drift, scaled by
-- party_trait_scale. The mark says which lines on the card are doing anything.
--
-- THE PICTURE THIS MOD'S OWN EFFECT BUNDLES ALREADY WEAR.
-- gen_iron_court.BUNDLE_ICON is this same file, so every bundle the Iron Court
-- mints carries it in the Faction Effects panel - a trait marked with it reads
-- as the same system rather than introducing a second glyph for one idea.
--
-- 24x24 AT FULL BLEED, which is a line box exactly. The Tower of Zharr's
-- seat-effects glyph, the obvious pick, is 56x56 with its opaque content in a
-- 28x38 box and scales into a line box as a sliver (fill 0.29 against this
-- one's 1.00).
--
-- check 23 in gen_ic_ui.py holds this against the same asset index every
-- imagepath in the panel is held against, by the shape of the name rather than
-- one icon at a time - so declaring it here is the whole of what it needs.
ICUI.TRAIT_ICON = "ui/campaign ui/effect_bundles/chd_conclave_influence.png"
ICUI.CHD_TRAIT_ICON = ICUI.TRAIT_ICON


-- WHAT ONE TRAIT IS WORTH, AND WHEN, for the cell the player points at.
--
-- FOUR PARTS IN ONE ORDER: the name, what it is doing RIGHT NOW, the rule that
-- produced that number, and the flavour last. The number first because it is
-- the question; the flavour last because it is the answer to a different one.
--
-- `n` IS PASSED IN, not computed. It comes from IC.loyalty_terms - the same
-- list the drift applies and the loyalty tooltip prints - so a trait cannot be
-- worth one thing on its own cell and another in the breakdown above it.
-- nil means the trait is not currently a term at all, and then the line is
-- simply left out rather than guessed at.
function ICUI.trait_tip(trait, n)
    if not trait then return "" end
    local lines = {trait.name}
    if n then
        lines[#lines + 1] = string.format("%s loyalty per turn", ICUI.signed(n))
    end
    -- A FLAT RULE ("-1 a turn") ONLY REPEATS THE LIVE NUMBER ABOVE IT, so it is
    -- shown only when there is no live number. A rule with a condition stays:
    -- it says what moves the number. tonumber and not an anchored find, which
    -- returns nothing in WH3; no plain flag either, which corrupts the string
    -- library there (" a turn" has no magic characters).
    local rule = IC.trait_rule(trait)
    local at = rule and string.find(rule, " a turn")
    local flat = at and tonumber(string.sub(rule, 1, at - 1)) ~= nil
    if rule and not (n and flat) then
        lines[#lines + 1] = ""
        lines[#lines + 1] = rule
    end
    if trait.blurb and trait.blurb ~= "" then
        lines[#lines + 1] = ""
        lines[#lines + 1] = trait.blurb
    end
    return table.concat(lines, "\n")
end


-- EVERY TRAIT'S CURRENT VALUE, keyed by its own key. One walk of the breakdown
-- rather than one per cell: IC.loyalty_terms rebuilds the whole list on each
-- call and the card draws three trait cells.
function ICUI.trait_values(faction, slug)
    local by_key = {}
    local ok, terms = pcall(function()
        return IC.loyalty_terms(faction, slug)
    end)
    if not ok or not terms then return by_key end
    for i = 1, #terms do
        if terms[i].trait then by_key[terms[i].trait] = terms[i].n end
    end
    return by_key
end


-- ONE TRAIT LINE, decorated. Nil and "" both come back empty and NOT as a bare
-- icon: both trait cells are written on every draw because the card pool
-- recycles, so a party with one trait instead of two - or one whose leader has
-- just died - would otherwise carry a picture of nothing.
function ICUI.trait_line(name)
    if not name or name == "" then return "" end
    return string.format("[[img:%s]][[/img]]%s", ICUI.TRAIT_ICON, name)
end


function ICUI.cost(n)
    return string.format("[[img:%s]][[/img]]%d", ICUI.COST_ICON, n)
end

-- WHAT THE PLAYER CANNOT HAVE, IN RED. Written once because the colour NAME is
-- the fragile part: the engine drops an unknown one silently, leaving ordinary
-- ink and no error, and "red" is the one CA uses 1,649 times.
--
-- It wraps rather than replaces, so a string that already carries an [[img:]]
-- keeps it - the plot price is an icon and a number, and colouring it by
-- rebuilding it would have dropped the icon.
ICUI.RED = "red"

function ICUI.red(text)
    return string.format("[[col:%s]]%s[[/col]]", ICUI.RED, tostring(text))
end

-- GOLD IS A SECOND CURRENCY IN THIS PANEL: a plot spends a courtier's own
-- standing, a favour spends the treasury. Quoting 2500 gold under the standing
-- icon would be worse than quoting it bare, because the wrong unit reads as a
-- fact rather than as a missing one.
--
-- READ OUT OF CA'S ui2.pack, not guessed. A path the game does not ship draws a
-- blank white square and reports nothing at all.
ICUI.GOLD_ICON = "ui/skins/default/icon_treasury.png"

function ICUI.gold(n)
    return string.format("[[img:%s]][[/img]]%d", ICUI.GOLD_ICON, n)
end

-- AND LOYALTY AND TURNS: CA's loyalty effect picture, and the hourglass its turn
-- counters wear. The loyalty one lives under "campaign ui/", and a space in a
-- path is torn in two by fit_two / fit_lines / fit_cut, which split on spaces -
-- so it goes only where ICUI.units goes.
ICUI.LOYALTY_ICON = "ui/campaign ui/effect_bundles/loyalty.png"
ICUI.TURNS_ICON = "ui/skins/default/icon_hourglass.png"

-- A FIGURE WEARS ITS UNIT. "40 influence", "600 gold", "+8 loyalty", "3
-- turns": the picture goes in front of the number and the word stays, so a
-- picture that fails to resolve leaves the line as it read before.
-- ONCE: a figure already wearing one (ICUI.cost, ICUI.gold) has the markup's
-- "]]" right before its number and is left alone, so a second pass changes
-- nothing. A number followed by any other word - "level 5 and" - is not a
-- quantity and wears nothing.
--
-- ONLY WHERE TEXT IS WRITTEN AS IT IS: the Record, the notice, a petition's
-- row, a tooltip. Never into a card or picker cell - those are measured to the
-- pixel by gen_ic_ui.py, or fitted and cut on spaces.
ICUI.UNIT_ICONS = {
    influence = ICUI.COST_ICON,
    gold = ICUI.GOLD_ICON,
    loyalty = ICUI.LOYALTY_ICON,
    turn = ICUI.TURNS_ICON,
    turns = ICUI.TURNS_ICON,
}

function ICUI.units(text)
    -- A SPACE IN FRONT so a figure opening the text has something before it to
    -- test, taken off again at the end.
    local s = string.gsub(" " .. tostring(text or ""), "([^%]%d%%%.%+%-])([%+%-]?%d+) (%a+)",
        function(pre, n, unit)
            if not ICUI.UNIT_ICONS[unit] then return nil end
            return pre .. string.format("[[img:%s]][[/img]]", ICUI.UNIT_ICONS[unit]) .. n .. " " .. unit
        end)
    return string.sub(s, 2)
end


function ICUI.standing_text(faction_key, cqi)
    return ICUI.cost(IC.standing(faction_key, cqi)) .. " influence"
end

function ICUI.ambition_tip(faction_key, cqi)
    if not faction_key or not cqi then return "" end
    local character = IC.character_by_cqi(faction_key, cqi)
    if not character then return "" end
    local court = IC.court(faction_key)
    local slug = IC.ambition_slug(faction_key, cqi)
    local house = IC.house_of_character(character, faction_key)
    if not slug or not house or not court.houses[house] then return "" end

    local name = loc("character_trait_levels_onscreen_name_" .. IC.ambition_trait(slug, faction_key), "")
    if name == "" then return "" end
    local factor = IC.ambition_factor(faction_key, cqi) / 100
    local contribution = IC.standing(faction_key, cqi) * factor
        / IC.TUNE.ambition_standing_per_weight
    contribution = string.format("%.2f", contribution):gsub("%.?0+$", "")
    return string.format("%s\nInfluence: %d\nHis ambition: x%.2f\nWeight he adds to his party: %s",
                         name, IC.standing(faction_key, cqi), factor, contribution)
end

-- Returns the plate's screen position, or nil and why not.
function ICUI.standing_anchor()
    local panel = comp(ICUI.STANDING_PANEL)
    if not panel then return nil, nil, "the character panel is not open" end
    local shown = true
    pcall(function() shown = panel:Visible() end)
    if not shown then return nil, nil, "the character panel is hidden" end
    local anchor = comp(ICUI.STANDING_ANCHOR, panel)
    if not anchor then return nil, nil, "no " .. ICUI.STANDING_ANCHOR end
    local ax, ay = anchor:Position()
    return ax + ICUI.STANDING_DX, ay + ICUI.STANDING_DY
end

-- THE MAN ON THE PANEL, or the map's selection when the panel will not say.
function ICUI.standing_cqi()
    local panel = comp(ICUI.STANDING_PANEL)
    local context = panel and comp(ICUI.STANDING_CONTEXT, panel)
    if context then
        local ok, id = pcall(function()
            return context:GetContextObjectId("CcoCampaignCharacter")
        end)
        local cqi = ok and tonumber(id)
        if cqi then return cqi end
    end
    return ICUI.selected_cqi
end

-- A PLATE SIZED TO ITS WORDS, the edict note's rule and the standing plate's:
-- the words' drawn width plus WORDS_BORDER of it, half at each end, the words
-- left-aligned that far in. WidthOfTextLine, not TextDimensionsForText, which
-- ran ~15% wide on these faces (327 against 376 for the same words, measured
-- live) and left the plates' ends empty. Returns the width.
ICUI.WORDS_BORDER = 0.1
function ICUI.fit_words(c, text, h)
    set_text(c, text)
    local tw = c:WidthOfTextLine(text)
    local side = math.ceil(tw * ICUI.WORDS_BORDER / 2)
    c:SetTextHAlign("left")
    c:SetTextXOffset(side, side)
    ICUI.resize(c, tw + side * 2, h)
    return tw + side * 2
end

-- Draw it, move it, or put it away. Called on every event that could change any
-- of the three, and safe to call when none of them did.
-- `quiet` from a turn handler: no loc read there (a turn-1 CTD pcall cannot catch), so
-- the tooltip waits for the next draw.
function ICUI.show_standing(quiet)
    local plate = comp(ICUI.STANDING)

    local function hide()
        if plate then
            pcall(function() plate:SetTooltipText("", "", true) end)
            pcall(function() plate:SetInteractive(false) end)
            pcall(function() plate:SetVisible(false) end)
        end
        return false
    end

    -- SHUT MEANS SHUT. The panel is still found, and still reads
    -- visible, while it closes - and a click on its close button has queued
    -- redraws that land after the close. Until it opens again, every call here
    -- puts the plate away.
    if ICUI.standing_shut then return hide() end

    local cqi = ICUI.standing_cqi()
    local faction = ICUI.player()
    -- A CHAOS DWARF PLAYER'S, before anything asks for a court: IC.court builds
    -- one for whoever it is asked about.
    if not faction or not ICUI.court_player() then return hide() end
    -- ONLY A MAN OF OUR OWN COURT. This ONE test covers both "nobody is
    -- selected" and "the selected man is somebody else's": a nil cqi matches
    -- nothing in standing[] or character_by_cqi. Every listener in this file is
    -- global, so without it a Bretonnian lord's panel would show "0 standing".
    if not IC.court(faction).standing[cqi]
            and not IC.character_by_cqi(faction, cqi) then
        return hide()
    end

    local x, y, why = ICUI.standing_anchor()
    if not x then
        if why and why ~= ICUI.standing_why then
            ICUI.standing_why = why
            log("standing plate: " .. why)
        end
        return hide()
    end
    ICUI.standing_why = nil

    -- A position off screen is a bad read, not a bad panel: refuse it rather
    -- than parking the plate in a corner.
    local sw, sh = screen()
    if x < 0 or y < 0 or x + ICUI.STANDING_W > sw or y + ICUI.STANDING_H > sh then
        log(string.format("standing plate: anchor put it at %d,%d on %dx%d",
                          x, y, sw, sh))
        return hide()
    end

    if not plate then
        pcall(function()
            root():CreateComponent(ICUI.STANDING, ICUI.PATH_STANDING)
        end)
        plate = comp(ICUI.STANDING)
        if not plate then return hide() end
        ICUI.race_plate(plate)
    end
    plate:MoveTo(x, y)
    -- SetStateText and not SetText would write the current state only; this
    -- plate has one state, but set_text is what every other label here uses and
    -- a second idiom is a second thing to get wrong. fit_words calls it.
    pcall(ICUI.fit_words, plate, ICUI.standing_text(faction, cqi), ICUI.STANDING_H)
    if not quiet then
        local tip = ICUI.ambition_tip(faction, cqi)
        plate:SetTooltipText(tip, "", true)
        plate:SetInteractive(tip ~= "")
    end
    pcall(function() plate:SetVisible(true) end)
    -- Created on the ui root, the plate is a SIBLING of the panel rather than a
    -- child, and siblings draw in hierarchy order - so CA's panel would paint
    -- straight over it. Same lesson as the opener.
    pcall(function() plate:RegisterTopMost() end)
    return true
end

-- THE COURT AT A GLANCE, on the button: its state without opening the panel.
-- A line for something that is not happening is left out, not written as a
-- zero - except the empty seats, which are always worth a look.
-- THE COURT'S WAITING BUSINESS, once. The button's summary words it and the tab
-- markers light from it, so the two can never disagree about the same fact.
function ICUI.court_state(faction)
    local R = IC.R(faction)
    local court = IC.court(faction)
    local s = {empty = 0, back = {}, ending = {}, leaving = {}}
    -- ONE POST AT A TIME: a man seated elsewhere since is not free to take his
    -- old seat back, whatever his wait says.
    local posted = {}
    for _, cqi in pairs(court.offices) do posted[cqi] = true end
    for _, cqi in pairs(court.govs) do posted[cqi] = true end
    for i = 1, #R.OFFICES do
        local slug = R.OFFICES[i].slug
        if not court.offices[slug] then
            s.empty = s.empty + 1
            local last = court.last[slug]
            local man = last and not posted[last.cqi]
                        and IC.renew_wait(faction, slug, last.cqi) == 0
                        and IC.character_by_cqi(faction, last.cqi) or nil
            if man then
                s.back[#s.back + 1] = string.format("%s (%s)",
                    ICUI.character_name(man), ICUI.office_name(slug))
            end
        end
    end
    s.ending = IC.terms_ending(faction)
    -- SEATS SOMEBODY CAN TAKE NOW, not every empty seat (at the start every
    -- seat is empty, and the button would always pulse): the Fill button's own
    -- plan, one post per man, so the glow and the red Fill button
    -- can never disagree about whether there is anything to do.
    s.fillable = #IC.fill_plan(faction)
    local seated = IC.present_houses(faction)
    for i = 1, #seated do
        local house = court.houses[seated[i]]
        -- AT THE BREAKING POINT it leaves at the next turn start whatever its
        -- count says: tick_secession tests it first.
        if IC.at_breaking_point(faction, seated[i]) then
            s.leaving[#s.leaving + 1] = {slug = seated[i], clock = 1}
        elseif seated[i] ~= IC.CROWN and house and (house.clock or 0) > 0 then
            s.leaving[#s.leaving + 1] = {slug = seated[i], clock = house.clock}
        end
    end
    local a = IC.agenda(faction)
    s.petitions = a.demand ~= nil and 1 or 0
    for _ in pairs(a.offers or {}) do s.petitions = s.petitions + 1 end
    for _ in pairs(a.feuds or {}) do s.petitions = s.petitions + 1 end
    if IC.governments_on() and court.gov_ask then s.petitions = s.petitions + 1 end
    -- A PARTY'S WAR VOTE NOT YET ANSWERED, and every open claim: both are answered
    -- from Petitions.
    local war = IC.law_vote_of(faction, IC.COUNCIL)
    if war and war.proposer ~= IC.CROWN and not war.answered then s.petitions = s.petitions + 1 end
    if IC.claims_on() then s.petitions = s.petitions + #IC.claims_list(faction) end
    -- A PARTY'S LAW THE PLAYER HAS NOT ANSWERED.
    s.laws = 0
    for _, cat in ipairs(R.LAW_ORDER) do
        local v = IC.law_vote_of(faction, cat)
        if v and v.proposer ~= IC.CROWN and not v.answered then s.laws = s.laws + 1 end
    end
    -- NOT a governor away: a lord in the field is away most turns, and a marker
    -- that is nearly always lit tells the player nothing.
    s.unruled = 0
    for _, province in ipairs(IC.seats(faction)) do
        if not court.govs[province] then s.unruled = s.unruled + 1 end
    end
    return s
end

-- WHAT IS WAITING, per tab.
function ICUI.attention(faction)
    local s = ICUI.court_state(faction)
    local out = {
        offices = s.fillable > 0 or #s.ending > 0,
        court = #s.leaving > 0,
        petitions = s.petitions > 0,
        govs = s.unruled > 0,
        laws = s.laws > 0,
    }
    -- THE BUTTON PULSES FOR THE COURT'S BUSINESS, and not for an ungoverned
    -- province: once a realm holds more provinces than it has spare lords that
    -- is every turn, and a button that always pulses says nothing. The tab is
    -- still marked and the summary still says it.
    out.any = out.offices or out.court or out.petitions or out.laws
    return out
end

function ICUI.opener_tip(faction)
    local R = IC.R(faction)
    local court = IC.court(faction)
    local s = ICUI.court_state(faction)
    local back = s.back
    -- WHY IT PULSES, FIRST, AND WHERE TO GO. These are exactly
    -- ICUI.attention's `any`, off the same court_state, so the heading shows
    -- when and only when the button pulses.
    local waiting = {}
    if s.fillable > 0 then
        waiting[#waiting + 1] = string.format("Seats ready to fill: %d. See Offices.",
                                              s.fillable)
    end
    if #s.ending > 0 then
        local ending = {}
        for i = 1, #s.ending do ending[i] = ICUI.office_name(s.ending[i]) end
        waiting[#waiting + 1] = "Terms ending next turn: " .. table.concat(ending, ", ")
            .. ". See Offices."
    end
    for _, l in ipairs(s.leaving) do
        waiting[#waiting + 1] = string.format("%s leaves in %d turn%s. See Court.",
            ICUI.house_name(l.slug, faction), l.clock, l.clock == 1 and "" or "s")
    end
    if s.petitions > 0 then
        waiting[#waiting + 1] = string.format(
            "Unanswered petitions: %d. See Petitions.", s.petitions)
    end
    if s.laws > 0 then
        waiting[#waiting + 1] = string.format(
            "Party laws awaiting your answer: %d. See Laws.", s.laws)
    end
    local lines = {}
    if #waiting > 0 then
        lines[1] = "[[col:yellow]]Waiting for you:[[/col]]"
        for i = 1, #waiting do lines[#lines + 1] = waiting[i] end
        lines[#lines + 1] = ""
    end
    if court.houses[IC.CROWN] then
        lines[#lines + 1] = string.format("Your party holds %s%% of the court: %s.",
            ICUI.cost(IC.control(faction)), ICUI.band_name(IC.control_band(faction)))
    end
    -- EVERY EMPTY SEAT, fillable or not: the seats are always worth a look.
    lines[#lines + 1] = string.format("Empty seats: %d of %d.", s.empty, #R.OFFICES)
    -- MARKED ON ITS TAB BUT NOT A PULSE: most of a campaign has one.
    if s.unruled > 0 then
        lines[#lines + 1] = string.format("Provinces without governors: %d. See Governors.",
                                          s.unruled)
    end
    if #back > 0 then
        lines[#lines + 1] = "Ready to return to their old seat: "
            .. table.concat(back, ", ") .. "."
    end
    return "The Iron Court||" .. ICUI.units(table.concat(lines, "\n"))
end

function ICUI.update_opener_tip()
    if not ICUI.court_player() then return false end
    local button = comp(ICUI.BTN)
    if not button then return false end
    local ok, tip = pcall(ICUI.opener_tip, ICUI.player())
    if not ok then
        log("the court button's tooltip failed: " .. tostring(tip))
        return false
    end
    pcall(function() button:SetTooltipText(tip, "", true) end)
    -- AND IT PULSES WHILE ANYTHING WAITS, on his own turn. Between turns it is
    -- grey and still (ICUI.gate_opener).
    local ok2, a = pcall(ICUI.attention, ICUI.player())
    ICUI.gate_opener(ok2 and a.any == true)
    return true
end

-- IS IT THE PLAYER'S TURN? ASKED, NOT REMEMBERED: a flag set at turn end and
-- cleared at turn start is wrong after a load, which restores neither. The
-- Exchange's EX.player_turn, and like it IT FAILS OPEN - a query that throws
-- must never be what locks a player out of his own court.
function ICUI.player_turn()
    local ok, mine = pcall(function()
        return cm:model():world():is_factions_turn_by_key(ICUI.player())
    end)
    if not ok then return true end
    return mine ~= false
end

-- GREY BETWEEN TURNS, as the Exchange's opener is. `live` defaults to the
-- model's answer; FactionTurnEnd passes false, because the model still calls it
-- his turn while that event runs.
--
-- THE PULSE STOPS BEFORE THE GREY GOES ON: CA's pulse is a highlight on the
-- button's states, and stopping it after would be free to hand the colour back.
-- SetDisabled blocks the click; the click listener refuses it as well.
function ICUI.gate_opener(waiting, live)
    local button = comp(ICUI.BTN)
    if not button then return end
    if live == nil then live = ICUI.player_turn() end
    -- WHAT THE HUB READS (its live() probe): the state drawn, not re-derived.
    ICUI.opener_live = live and true or false
    if live then
        pcall(function() button:SetDisabled(false) end)
        pcall(ICUI.grey_look, button, false)
        ICUI.pulse_opener(waiting == true)
    else
        ICUI.pulse_opener(false)
        pcall(function() button:SetDisabled(true) end)
        pcall(ICUI.grey_look, button, true)
    end
end

-- CA'S OWN "LOOK AT ME" on a HUD button, the call ICUI.confirm already uses
-- (its pulse is seen in game). Started and stopped explicitly: a pulse nothing
-- stops runs until the button is destroyed.
function ICUI.pulse_opener(on)
    local button = comp(ICUI.BTN)
    if not button then return end
    ICUI.pulsing = on == true
    -- EACH STATE BY NAME: with none named CA's call touches only the CURRENT
    -- state, and a pulse started in hover would outlive the stop in standard.
    for _, state in ipairs({"standard", "hover"}) do
        pcall(function() pulse_uicomponent(button, on, ICUI.PULSE_STRENGTH, false, state) end)
    end
end

-- THE TAB MARKERS: a Hell-Forge heat glow on the right-hand skull of a tab
-- that has something waiting. Must match the ic_mark_* cells in
-- tools/gen_ic_ui.py.
ICUI.MARKS = {court = "ic_mark_court", offices = "ic_mark_offices",
              govs = "ic_mark_govs", petitions = "ic_mark_petitions",
              laws = "ic_mark_laws"}

function ICUI.draw_marks(panel, faction)
    local ok, a = pcall(ICUI.attention, faction)
    if not ok then a = {} end
    for view, name in pairs(ICUI.MARKS) do
        local m = comp(name, panel)
        if m then m:SetVisible(a[view] == true) end
    end
end

function ICUI.place_opener(attempt, quiet)
    attempt = attempt or 1
    if not ICUI.court_player() then return false end

    -- Every "not ready" branch routes through here so the chain cannot be given
    -- up on in one place and kept alive in another.
    local function retry(why)
        if ICUI.btn_at or attempt >= ICUI.BTN_TRIES then
            if not ICUI.btn_at then log("GAVE UP placing the opener: " .. tostring(why)) end
            return false
        end
        cm:callback(function() ICUI.place_opener(attempt + 1) end, 1)
        return true
    end

    -- The HUD is NOT laid out at first tick, so CREATION has to retry too, not
    -- just placement.
    local button = comp(ICUI.BTN)
    if not button then
        pcall(function() root():CreateComponent(ICUI.BTN, ICUI.PATH_OPENER) end)
        button = comp(ICUI.BTN)
        ICUI.skin_opener(button)
        if not button then return retry("could not create the button") end
    end

    -- THE HUB PLACES IT while it manages this button: one MoveTo owner, or the
    -- two fight at every turn start. Made above, so the hub has something to find.
    -- The tooltip is still written here, as on the placed path below: it is what
    -- gates the pulse, and the hub's own pulse reads that. Not when quiet, which
    -- is the turn-start call - no loc read from a turn handler.
    if ICUI.hubbed() then
        if not quiet then ICUI.update_opener_tip() end
        return true
    end

    local x, y, why = ICUI.btn_anchor()
    if not x then return retry(why) end

    local sw, sh = screen()
    -- A SMALL OVERSHOOT IS CLAMPED, A WILD ONE IS RETRIED. The strip is animated,
    -- yet some cultures settle at y = -5, so a flat "y < 0 is wrong" refusal is
    -- also wrong.
    local tol = 120
    if x < -tol or y < -tol or x + ICUI.BTN_SIZE > sw + tol
            or y + ICUI.BTN_SIZE > sh + tol then
        return retry(string.format("anchor put it at %d,%d on a %dx%d screen",
                                   x, y, sw, sh))
    end
    if x < 0 then x = 0 end
    if y < 0 then y = 0 end
    if x + ICUI.BTN_SIZE > sw then x = sw - ICUI.BTN_SIZE end
    if y + ICUI.BTN_SIZE > sh then y = sh - ICUI.BTN_SIZE end

    button:MoveTo(x, y)
    pcall(function() button:SetVisible(true) end)
    -- CA's doc entry, not the signature: "Registers this uicomponent to be drawn
    -- topmost. Topmost uicomponents are drawn outside of the normal hierarchy on
    -- the top of all other uicomponents."
    --
    -- BELT AND BRACES, NOT A FIX: a root-created button draws on the resources
    -- strip unaided (the Exchange's has no topmost or priority call). The call
    -- stays because the Great Guilds ships it on this same HUD with no ill
    -- effect, and it retires the draw-order question.
    --
    -- It does not fight our own panel: show_hud(false) hides every root child
    -- except the panel, and this button is one of them.
    pcall(function() button:RegisterTopMost() end)

    -- READ BACK. A layout group silently overriding MoveTo reports nothing at
    -- all, and this is the only thing in the engine that catches it.
    local gx, gy = button:Position()
    if gx ~= x or gy ~= y then
        log(string.format("layout override: asked for %d,%d and got %d,%d", x, y, gx, gy))
    end
    local moved = not (ICUI.btn_at and ICUI.btn_at[1] == gx and ICUI.btn_at[2] == gy)
    ICUI.btn_at = {gx, gy}
    -- READ BACK WHAT THE COMPONENT SAYS ABOUT ITSELF, not what we asked for. A
    -- button can report the right position and still not be on screen: drawn
    -- under the HUD, or sized to nothing. Logging its own visible flag, size and
    -- priority is the difference between knowing and inferring from a screenshot.
    local vis, bw2, bh2, prio = "?", "?", "?", "?"
    pcall(function() vis = tostring(button:Visible()) end)
    pcall(function()
        local a, b = button:Dimensions()
        bw2, bh2 = a, b
    end)
    pcall(function() prio = tostring(button:Priority()) end)
    -- ONLY WHEN IT MOVED. This runs again at every turn start, and a line a turn
    -- forever buries the one that matters.
    if moved then
        -- NOT FROM A TURN HANDLER: the tooltip reads the loc,
        -- and that took the Exchange down at turn 1. ic_opener_tip writes it one
        -- tick into the player's own turn.
        if not quiet then ICUI.update_opener_tip() end
        log(string.format("opener placed at %d,%d (%s) visible=%s %sx%s priority=%s",
                          gx, gy, tostring(why), vis, tostring(bw2), tostring(bh2),
                          tostring(prio)))
    end
    return true
end

-- A PARTY'S EMBLEM. The crown's is the player's own faction flag, which needs
-- the faction key - and the draw functions below do not carry one, so it is
-- resolved here rather than added to nine signatures for the sake of one branch.
function ICUI.crest(slug)
    if not slug then return nil end
    return IC.house_icon(slug, ICUI.player())
end

-- THIS MACHINE'S PLAYER, read the forced way: unforced, get_local_faction_name
-- throws in multiplayer. The first human is the fallback when the read fails,
-- and in single player that is the same faction.
function ICUI.player()
    local ok, me = pcall(function() return cm:get_local_faction_name(true) end)
    if ok and type(me) == "string" and me ~= "" then return me end
    local human = cm:get_human_factions()
    return human and human[1] or nil
end

-- THE PLAYER'S RACE: every table the panel draws is the race's, never IC.X.
function ICUI.race()
    return IC.R(ICUI.player())
end

-- THE COURT IS FOR A RACE THAT HOLDS ONE. In a mixed campaign this machine's
-- player may be anyone, and a player of another race given the panel got an
-- empty court that still hired officers into his faction. False only for a
-- player whose race holds no court (or has it switched off): with no player
-- read yet there is nothing to refuse.
function ICUI.court_player()
    local me = ICUI.player()
    if not me then return true end
    local ok, f = pcall(function() return cm:get_faction(me) end)
    if not ok or not f or f:is_null_interface() then return true end
    return IC.has_court(f)
end

-- PLACES EVERY COMPONENT, including the panel's own children, which the .twui.xml
-- offsets do not. MoveTo takes ABSOLUTE SCREEN COORDINATES even for a child:
-- being a child of the panel does NOT make it relative to the panel, so the
-- panel's own origin is added back on to every panel-relative offset here.
function ICUI.layout()
    local panel = comp(ICUI.PANEL)
    if not panel then return end
    local px, py = panel:Position()
    -- The content offset is added ONCE, here, so every child of every kind picks
    -- it up: the panel's own children, the cards and their children, and the rows
    -- and theirs all derive from px,py below.
    px = px + ICUI.OX
    py = py + ICUI.OY

    -- EVERY COMPONENT IS SIZED AS WELL AS PLACED. The box scales with the
    -- screen, and a component keeps the size its .twui.xml gave it until
    -- something resizes it - which below 1920 is a 1600 file in a 1760 box.
    for name, xy in pairs(ICUI.PANEL_XY) do
        local c = comp(name, panel)
        if c then
            c:MoveTo(px + xy[1], py + xy[2])
            ICUI.resize(c, xy[3], xy[4])
        end
    end

    -- A POOL: one component per point, each the pool's size, with its children
    -- placed from its own origin.
    local function pool(prefix, points, w, h, children)
        for i = 1, #points do
            local card = comp(prefix .. "_" .. i, panel)
            if card then
                card:MoveTo(px + points[i][1], py + points[i][2])
                ICUI.resize(card, w, h)
                local cx, cy = card:Position()
                for name, xy in pairs(children) do
                    local c = comp(name, card)
                    if c then
                        c:MoveTo(cx + xy[1], cy + xy[2])
                        ICUI.resize(c, xy[3], xy[4])
                    end
                end
            end
        end
    end
    pool(ICUI.CARD, ICUI.CARD_XY, ICUI.CARD_W, ICUI.CARD_H, ICUI.CARD_CHILD_XY)
    pool(ICUI.PLOT, ICUI.PLOT_XY, ICUI.PLOT_W, ICUI.PLOT_H, ICUI.PLOT_CHILD_XY)
    pool(ICUI.LAW, ICUI.LAW_XY, ICUI.LAW_W, ICUI.LAW_H, ICUI.LAW_CHILD_XY)
    pool(ICUI.LAWBLOCK, ICUI.LB_XY, ICUI.LB_W, ICUI.LB_H, ICUI.LB_CHILD_XY)
    -- THE PARTY CARDS AND THE ROWS ARE NOT HERE: their list makes and places them
    -- (ICUI.list_items), and a pass here would put a scrolled list back at its top.
end

-- Houses in a stable order. pairs() draws a different order every redraw and the
-- bar would shuffle under the player's cursor.
-- IN THE MODEL'S ORDER, and derived there: a second derivation of who is
-- seated could disagree with where each seat's crest lands and put one party's
-- crest on another party's colour.
function ICUI.court_slugs(faction_key)
    return IC.present_houses(faction_key)
end

-- THE CROWN CANNOT DO EITHER OF THE FIRST TWO. It never counts down -
-- tick_secession skips it and at_breaking_point refuses it by name - and no
-- plot in the system can be aimed at it, because can_plot answers "own party"
-- for a Crown victim. Its card says what can happen to it instead: IC.splinter.
--
-- THE SLUG IS PASSED IN rather than read off the house, because a house table
-- does not carry its own key and giving it one would be a second place for the
-- same fact to go wrong.
function ICUI.mood(house, slug)
    if slug == IC.CROWN then
        -- THE COUNT, WHEN THERE IS ONE, as a rival's "SECEDES 3" carries it.
        -- The count only exists once IC.splinter has started it, so the
        -- word is still the right answer on the turn the line is crossed and
        -- before the turn has run. NEITHER when the crown_split setting is off:
        -- there is no split to threaten, so it reads RESTLESS or LOYAL.
        if IC.TUNE.crown_split ~= false and IC.grace_left() == 0 then
            if (house.split or 0) > 0 then
                return string.format("SPLITS %d", house.split)
            end
            if house.loyalty <= IC.TUNE.splinter_loyalty then return "SPLINTERING" end
        end
    -- THE BREAKING POINT: gone at the next turn start, whatever the count says -
    -- tick_secession tests it first.
    elseif IC.secession_on() and house.loyalty <= IC.TUNE.secede_break then
        return "SECEDES 1"
    elseif (house.clock or 0) > 0 then
        return string.format("SECEDES %d", house.clock)
    -- AN ACT, so only where a party can act.
    elseif IC.TUNE.parties_act ~= false
            and house.loyalty <= math.min(25, IC.TUNE.party_intrigue_line) then
        return "PLOTTING"
    end
    -- THE LINE THE PARTIES ACT AT, which the difficulty sets.
    if house.loyalty <= IC.TUNE.party_intrigue_line then return "RESTLESS" end
    return "LOYAL"
end

-- THE MOOD AS A TOOLTIP SAYS IT: the card's capitals shout inside a sentence,
-- and "SECEDES 3" is a countdown, said as one.
function ICUI.mood_phrase(word)
    local verb, n = string.match(word, "^(%a+) (%d+)$")
    if verb then
        n = tonumber(n)
        return string.format("%s in %d turn%s", verb == "SPLITS" and "splits" or "leaves",
                             n, n == 1 and "" or "s")
    end
    return string.sub(word, 1, 1) .. string.lower(string.sub(word, 2))
end

-- A countdown outranks the agenda: SECEDES 3 is the number the player acts on.
-- Then the most urgent thing the party is doing: a move landing next turn, a
-- demand with a deadline, a feud, an offer.
function ICUI.card_mood(faction, house, slug)
    local word = ICUI.mood(house, slug)
    -- ANY SECEDES, including the breaking point's, which has no count: the
    -- agenda word (OFFERING) must not hide it.
    if slug == IC.CROWN or not IC.agenda or string.match(word, "^SECEDES") then
        return word
    end
    local a = IC.agenda(faction)
    if a.plot and a.plot.slug == slug then return "SCHEMING" end
    if a.demand and a.demand.slug == slug then return "DEMANDING" end
    if a.feuds[slug] then return "FEUDING" end
    if a.offers[slug] then return "OFFERING" end
    return word
end

local function turns_left(n)
    return string.format("%d turn%s left", n, n == 1 and "" or "s")
end

-- What a warned move will do, with the victim named.
function ICUI.plot_what(faction, p)
    local man = IC.character_by_cqi(faction, p.target)
    local who = man and ICUI.character_name(man) or "one of your men"
    if p.move == "unseat" then
        return string.format("%s struck from his seat as %s", who,
                             ICUI.office_name(p.key))
    elseif p.move == "recall" then
        return string.format("%s recalled from %s", who,
                             loc("provinces_onscreen_" .. tostring(p.key),
                                 tostring(p.key)))
    end
    return string.format(ICUI.said("plot_murder", "an accident at the forge for %s"), who)
end

-- What an offer gives, with the man, party or army named. `row` is the
-- Petitions tab's terse form, which has one 860px line; the tooltip says the rest.
function ICUI.offer_what(faction, slug, o, row)
    if o.kind == "gold" then
        return string.format("%d gold", o.n)
    elseif o.kind == "backing" then
        local man = IC.character_by_cqi(faction, tonumber(o.target))
        return string.format("%d influence for %s", o.n,
                             man and ICUI.character_name(man) or "one of your men")
    elseif o.kind == "calm" then
        -- WHAT IT NETS, not the gross figure: the calmed party is a rival too,
        -- and feels the envy every other one does.
        local net = o.n - IC.TUNE.party_offer_envy
        if row then
            return string.format("calm %s (+%d loyalty)",
                                 ICUI.house_name(o.target, faction), net)
        end
        return string.format("to calm %s. Their countdown stops and their "
            .. "loyalty rises by %d. If they are still angry, it starts again "
            .. "next turn", ICUI.house_name(o.target, faction), net)
    end
    local units = loc("land_units_onscreen_name_" .. IC.troop_key(slug, faction), "warriors")
    if row then return string.format("%d %s", o.n, units) end
    local lord = IC.character_by_cqi(faction, tonumber(o.target))
    return string.format("%d %s for %s's army", o.n, units,
        lord and ICUI.character_name(lord) or "one of your lords")
end

-- The event cards cannot name anyone; this tooltip is where names go. One
-- paragraph per thing the party is doing, most urgent first.
function ICUI.agenda_tip(faction, slug)
    if slug == IC.CROWN or not IC.agenda then return "" end
    local a = IC.agenda(faction)
    local now = cm:model():turn_number()
    local parts = {}
    local p = a.plot
    if p and p.slug == slug then
        local move = IC.party_move_by_key(p.move)
        local plotter = IC.character_by_cqi(faction, p.actor)
        parts[#parts + 1] = string.format("[[col:yellow]]Moving against you:[[/col]] %s, next turn.\n"
            .. "To stop it, raise their loyalty above %d.\nOr leave %s without the influence to pay.",
            ICUI.plot_what(faction, p), move and move.line or 0,
            plotter and ICUI.character_name(plotter) or "their plotter")
    end
    local d = a.demand
    if d and d.slug == slug then
        local man = IC.character_by_cqi(faction, d.cqi)
        local who = man and ICUI.character_name(man) or "their man"
        local what
        if d.kind == "office" then
            what = string.format("seat %s as %s", who, ICUI.office_name(d.key))
        else
            what = string.format("make %s governor of %s", who,
                loc("provinces_onscreen_" .. tostring(d.key), tostring(d.key)))
        end
        parts[#parts + 1] = string.format("[[col:yellow]]Demands:[[/col]] %s, %s.\nGranting it: "
            .. "+%d loyalty.\nRefusing it or letting it lapse: "
            .. "-%d loyalty.\nAnswer it on the Petitions tab.", what, turns_left(d.ends - now),
            IC.TUNE.party_demand_met, IC.TUNE.party_demand_refused)
    end
    local rec = a.feuds[slug]
    if rec then
        local enemy = rec.a == slug and rec.b or rec.a
        parts[#parts + 1] = string.format("[[col:yellow]]Feuding[[/col]] with %s %s, %s.\n"
            .. "They strike at each other and leave you alone until it ends.",
            ICUI.house_name(enemy, faction),
            rec.cause == "seat" and "over a stolen seat" or "as rivals of equal size",
            turns_left(math.max(0, rec.ends - now)))
    end
    local o = a.offers[slug]
    if o then
        parts[#parts + 1] = string.format("[[col:yellow]]Offers:[[/col]] %s. %s.\nAccepting costs "
            .. "%d loyalty with every other party.\nAnswer it on the Petitions tab.",
            ICUI.offer_what(faction, slug, o), turns_left(o.ends - now),
            IC.TUNE.party_offer_envy)
    end
    return ICUI.units(table.concat(parts, "\n\n"))
end

-- The warned move, for the Intrigue tab's one alert line.
function ICUI.plot_alert(faction)
    if not IC.agenda then return nil end
    local p = IC.agenda(faction).plot
    if not p then return nil end
    return string.format("%s moves against you next turn: %s.",
                         ICUI.house_name(p.slug, faction), ICUI.plot_what(faction, p))
end

-- Segment widths for the standing bar. Returned as a list so the arithmetic can
-- be checked without a running game: the parts must sum to exactly the total, or
-- bar visibly under- or over-fills.
function ICUI.bar_widths(faction_key, slugs, total_w)
    total_w = total_w or ICUI.DIAL_SLICES
    local n = #slugs
    local widths, order, used = {}, {}, 0
    for i = 1, n do
        local exact = total_w * IC.share(faction_key, slugs[i]) / 100
        local floor = math.floor(exact)
        -- A SEATED PARTY IS ALWAYS ON THE DIAL. A party rounded to nothing is
        -- one the player cannot see is there, and the smallest party in the
        -- court is usually the one about to matter.
        widths[i] = (floor < 1) and 1 or floor
        used = used + widths[i]
        order[i] = {i = i, rem = exact - floor}
    end
    -- LARGEST REMAINDER FIRST, and the index breaks the tie: table.sort is not
    -- stable, and a comparator that answers false both ways leaves the order to
    -- the sort - which would draw a different dial on two loads of one save.
    table.sort(order, function(a, b)
        if a.rem ~= b.rem then return a.rem > b.rem end
        return a.i < b.i
    end)
    local k = 1
    while used < total_w and n > 0 do
        widths[order[k].i] = widths[order[k].i] + 1
        used = used + 1
        k = k + 1
        if k > n then k = 1 end
    end
    -- AND IF THE FLOOR OF ONE OVERSPENT IT, take it back from the biggest run,
    -- which is the one that can least notice. The guard is for a court with
    -- more parties than the dial has pips: impossible while IC.MAX_SEATS is
    -- under DIAL_SLICES, and an infinite loop rather than a wrong dial if that
    -- ever stops being true.
    while used > total_w do
        local big, bw = nil, 1
        for i = 1, n do
            if widths[i] > bw then big, bw = i, widths[i] end
        end
        if not big then break end
        widths[big] = widths[big] - 1
        used = used - 1
    end
    return widths
end

-- THE WALL AT THE ANGLE SLICE i BEGINS ON. Slice zero has none: a run that
-- starts there starts at the left end of the baseline, where the rail already
-- is, so gen_ic_ui.py generates div_01 upward and nothing asks for div_00.
function ICUI.div_path(i)
    return string.format("ui/derpy_ic/div_%02d.png", i)
end

-- THE COURT AS A RUN OF PIPS, in seating order and with no gaps. A pip belongs
-- to nobody until it is handed a picture, so there is no per-party index to
-- keep and nothing a secession can recolour.
function ICUI.dial_slots(faction_key, court)
    local slugs = ICUI.court_slugs(faction_key)
    local counts = ICUI.bar_widths(faction_key, slugs, ICUI.DIAL_SLICES)
    local slots, used = {}, 0
    for i = 1, #slugs do
        slots[i] = {slug = slugs[i], from = used, n = counts[i]}
        used = used + counts[i]
    end
    return slots
end

-- Which tab selects which view. The click listener sets ICUI.view from this;
-- without it every tab redraws the court.
ICUI.TAB_VIEW = {
    ic_tab_court    = "court",
    ic_tab_offices  = "offices",
    ic_tab_govs     = "govs",
    ic_tab_intrigue = "intrigue",
    ic_tab_log      = "log",
    ic_tab_petitions = "petitions",
    ic_tab_laws      = "laws",
}

-- SORTING, on the two views that have something to sort.
--
-- THE CHARACTER PICKER FIRST, because that is the list with a real problem.
-- IC.candidates walks faction:character_list() and hands back whatever order the
-- engine gave it - not alphabetical, not by rank, not by anything a player can
-- predict - and that is the list he reads to fill fourteen seats and every
-- province. By the mid game it is twenty or thirty men deep and finding the one
-- he wants is hunting rather than choosing.
--
-- ONE ENTRY PER COLUMN, and `col` is the whole of the binding between a mode and
-- the arrow that chooses it. Offices is a fixed ziggurat whose SHAPE is the
-- information, governors is one row per province in map order, and the record is
-- chronological - reordering any of the three destroys what it says. The
-- intrigue grid is sixteen cards in four named columns that all fit on screen at
-- once, so it has nothing to hunt through either.
--
-- THE COURT IS NOT HERE: it draws party cards in court order, with no header
-- strip to hang an arrow under.
--
-- ENTRY ONE IS THE ORDER THE LIST ALREADY HAD and carries no `col`, so no arrow
-- selects it: it is what the third click on a column returns to. A sort whose
-- every setting is a sort gives the player no way back to the arrangement he
-- has learnt.
ICUI.SORTS = {
    -- "pick" is what ICUI.live_view answers for EVERY character list: the office
    -- picker, the governor picker, both plot lists and a house's roster. They
    -- share this view's headers, column widths and scroll offset, and they share
    -- its sort for the same reason - they are one list of men asked five
    -- different questions.
    pick = {
        {key = "default",  name = "ROSTER ORDER"},
        {key = "name",     name = "NAME",      col = 1},
        {key = "party",    name = "PARTY",     col = 2},
        {key = "rank",     name = "RANK",      col = 3},
        {key = "standing", name = "INFLUENCE", col = 4},
        {key = "ready",    name = "AVAILABLE", col = 5},
    },
    -- THE GOVERNORS LIST, which is one row per province in map order. Map order
    -- is worth keeping as entry one - it is the order the player's own eye
    -- learns off the campaign map - but a court of thirty provinces is a list he
    -- hunts through, and that is what the other three are for.
    --
    -- COLUMN 3 IS NOT HERE: the crest beside the governor's name already says
    -- his party.
    govs = {
        {key = "default",  name = "MAP ORDER"},
        {key = "province", name = "PROVINCE", col = 1},
        {key = "overseer", name = "GOVERNOR", col = 2},
        {key = "loyalty",  name = "LOYALTY",  col = 4},
    },
}

-- Which entry each view is on, and which way round. SESSION STATE, like
-- ICUI.view and ICUI.scroll: it is not packed and it is not saved. A sort order
-- is how the player is reading the panel right now, not a fact about his court,
-- and keeping it out of the save means no fifteenth field and no migration.
ICUI.sort = {pick = 1, govs = 1}
ICUI.sort_desc = {pick = false, govs = false}

-- THE TAB AND THE SORTS, across a save and a load. They outlive a close, being
-- plain fields of ICUI, but not a load. Written on close, read on the first open
-- after a load.
-- SINGLE PLAYER ONLY: a saved value one machine writes and the other does not
-- is a difference between the two saves.
ICUI.PREFS_KEY = "derpy_ic_ui_prefs"
ICUI.PREFS_SORTS = {"pick", "govs"}

function ICUI.save_prefs()
    if IC.is_mp() then return false end
    local parts = {ICUI.view or "court"}
    for _, view in ipairs(ICUI.PREFS_SORTS) do
        parts[#parts + 1] = tostring(ICUI.sort[view] or 1)
        parts[#parts + 1] = ICUI.sort_desc[view] and "1" or "0"
    end
    cm:set_saved_value(ICUI.PREFS_KEY, table.concat(parts, ";"))
    return true
end

-- A value that no longer means anything - a tab since removed, a sort past the
-- end of its list - leaves that setting on its default.
function ICUI.load_prefs()
    ICUI.prefs_loaded = true
    if IC.is_mp() then return false end
    local packed = cm:get_saved_value(ICUI.PREFS_KEY)
    if type(packed) ~= "string" or packed == "" then return false end
    local f = {}
    for field in string.gmatch(packed .. ";", "([^;]*);") do f[#f + 1] = field end
    for _, view in pairs(ICUI.TAB_VIEW) do
        if view == f[1] then ICUI.view = view end
    end
    for i, view in ipairs(ICUI.PREFS_SORTS) do
        local n = tonumber(f[2 * i])
        if n and ICUI.SORTS[view] and ICUI.SORTS[view][n] then
            ICUI.sort[view] = n
            ICUI.sort_desc[view] = f[2 * i + 1] == "1"
        end
    end
    return true
end

function ICUI.sort_mode(view)
    local list = ICUI.SORTS[view]
    if not list then return nil end
    return list[ICUI.sort[view] or 1] or list[1]
end

-- WHICH COLUMN THAT ARROW SORTS, or nil when this view does not sort that one.
function ICUI.sort_for_column(view, col)
    local list = ICUI.SORTS[view]
    if not list then return nil end
    for i = 1, #list do
        if list[i].col == col then return i, list[i] end
    end
    return nil
end

-- CLICKING A COLUMN'S ARROW. Three steps and not two, which is one more than
-- CA's own control has: a first click sorts the column the way the comparator
-- is written, a second reverses it, and a THIRD hands the list back in roster
-- order. CA's arrows have no way back because CA's lists have no meaningful
-- starting order; this one does - it is the order the faction's character list
-- came in, which is the order the player has been reading all campaign.
--
-- Returns false when the column does not sort on this view, so the caller can
-- leave the panel alone rather than redrawing it for nothing.
function ICUI.click_column(view, col)
    local index = ICUI.sort_for_column(view, col)
    if not index then return false end
    if ICUI.sort[view] ~= index then
        ICUI.sort[view] = index
        ICUI.sort_desc[view] = false
    elseif not ICUI.sort_desc[view] then
        ICUI.sort_desc[view] = true
    else
        -- BACK TO THE TOP OF THE LIST, entry one, which carries no column.
        ICUI.sort[view] = 1
        ICUI.sort_desc[view] = false
    end
    -- BACK TO THE TOP OF THE LIST TOO: after a re-sort the row under the bar is
    -- a different man, so a player scrolled down would be looking at a part of
    -- the list he never asked for.
    ICUI.list_rescroll(view)
    return true
end

-- table.sort IS NOT STABLE and a comparator that can answer "equal" both ways
-- will happily produce a different order for the same court on two draws of one
-- save. Every comparator below therefore ends on a total tiebreak - the slug or
-- the move key, which are unique by construction - exactly as IC.candidates and
-- ICUI.bar_widths already do.
local function by(cmp, tie)
    return function(a, b)
        local x, y = cmp(a), cmp(b)
        if x ~= y then return x < y end
        return tie(a) < tie(b)
    end
end


-- REORDER A CHARACTER PICKER, both halves of it together.
--
-- `lines` and `ICUI.pick_rows` are PARALLEL BY INDEX - on_pick_click reads
-- pick_rows[row + scroll] and nothing else connects a drawn row back to a man -
-- so the two are permuted by the same permutation or the panel offers one
-- candidate and appoints another. That is why this takes both tables and why it
-- sorts an index list rather than either of them.
--
-- `n` is how many of the rows are real candidates.
--
-- Each candidate line carries its own `sort` keys, written in the loop that
-- built it, because the two that matter cannot be recovered afterwards: `ready`
-- is whether the click will accept him, which lives in pick_rows, and `standing`
-- is a number the cell has already wrapped in words.
function ICUI.sort_rows(view, lines, rows, n)
    local mode = ICUI.sort_mode(view)
    if not mode or mode.key == "default" then return end
    local order = {}
    for i = 1, n do order[i] = i end
    local function k(i) return lines[i] and lines[i].sort or {} end
    -- ONE TIEBREAK FOR ALL OF THEM: the name, then the cqi. table.sort is not
    -- stable in Lua, and a picker that reshuffles between two refreshes of one
    -- unchanged court is a picker the player cannot learn.
    local function tie(i)
        return (k(i).name or "") .. "\1" .. string.format("%012d", k(i).cqi or 0)
    end
    local cmp
    if mode.key == "ready" then
        -- WHO YOU CAN ACTUALLY APPOINT, AND THE BEST OF THEM FIRST. The refused
        -- men stay on the list underneath - IC.candidates lists them on purpose,
        -- because "already Keeper of the Chains" is an answer and an omission is
        -- not - but they stop standing between the player and the men he can
        -- have. Standing is the secondary key because it is the bar every one of
        -- these lists is gated on.
        --
        -- WRITTEN OUT RATHER THAN FOLDED INTO ONE NUMBER. The obvious form is
        -- `(ready and 0 or 1) * BIG - standing`, and it is correct only while
        -- standing stays under BIG: standing accrues every turn and has no
        -- ceiling in the model, so a late campaign would silently start sorting
        -- a rich refused man above a poor available one.
        cmp = function(a, b)
            local ra, rb = k(a).ready and 1 or 0, k(b).ready and 1 or 0
            if ra ~= rb then return ra > rb end
            local sa, sb = k(a).standing or 0, k(b).standing or 0
            if sa ~= sb then return sa > sb end
            return tie(a) < tie(b)
        end
    elseif mode.key == "standing" then
        cmp = by(function(i) return -(k(i).standing or 0) end, tie)
    elseif mode.key == "rank" then
        cmp = by(function(i) return -(k(i).rank or 0) end, tie)
    elseif mode.key == "province" or mode.key == "overseer" then
        -- A TO Z, because a province list is something the player HUNTS
        -- through: he knows the name and wants the row, which is the one
        -- question an alphabetical order answers and no other order does.
        cmp = by(function(i) return k(i)[mode.key] or "" end, tie)
    elseif mode.key == "loyalty" then
        -- LOWEST FIRST: the province worth finding is the one about to turn,
        -- not the one that is content.
        cmp = by(function(i) return k(i).loyalty or 0 end, tie)
    elseif mode.key == "party" then
        -- GROUPED BY HOUSE, BEST MAN OF EACH FIRST. Grouping alone would
        -- put the houses in a readable order and leave the choice inside
        -- each one unmade; influence is the bar every one of these lists
        -- is gated on, so it is the same secondary key AVAILABLE uses and
        -- for the same reason.
        --
        -- THE UNALIGNED GO UNDER ALL OF THEM. "None" is an answer rather
        -- than a house, and almost every rolled party name begins "The",
        -- so a plain alphabetical order would float every man of no party
        -- to the TOP of the list - the opposite of where a grouping order
        -- wants him.
        cmp = function(a, b)
            local ua = k(a).unaligned and 1 or 0
            local ub = k(b).unaligned and 1 or 0
            if ua ~= ub then return ua < ub end
            local pa, pb = k(a).party or "", k(b).party or ""
            if pa ~= pb then return pa < pb end
            local sa, sb = k(a).standing or 0, k(b).standing or 0
            if sa ~= sb then return sa > sb end
            return tie(a) < tie(b)
        end
    elseif mode.key == "name" then
        cmp = by(function(i) return k(i).name or "" end, tie)
    else
        return
    end
    -- AND THE OTHER WAY ROUND ON THE SECOND CLICK. Swapping the arguments
    -- reverses the tiebreak along with the key, which is what keeps the reversed
    -- order as total as the forward one: two men equal on the key still cannot
    -- compare equal both ways.
    if ICUI.sort_desc[view] then
        local forward = cmp
        cmp = function(a, b) return forward(b, a) end
    end
    table.sort(order, cmp)
    -- REWRITTEN FROM COPIES. Writing straight back into `lines` would overwrite
    -- an entry the permutation has not read yet.
    local was_lines, was_rows = {}, {}
    for i = 1, n do was_lines[i], was_rows[i] = lines[i], rows[i] end
    for i = 1, n do
        lines[i] = was_lines[order[i]]
        rows[i] = was_rows[order[i]]
    end
end

-- THE ARROWS, AND WHICH COLUMN IS ACTUALLY SORTING.
--
-- CA's own panel draws an identical arrow under every column and says nothing
-- about which one is in force - see ui/campaign ui/labour_economy.twui.xml,
-- which is where this control comes from. That is a fault worth not copying: on
-- a list the player has just reordered, "by what?" is the only question.
--
-- SO THE HEADER SAYS IT, not the arrow. Every column keeps its arrow, because an
-- arrow is the affordance that says the column CAN be sorted; the active one is
-- named by tinting its label, which costs one SetText the strip already makes.
ICUI.SORT_LIT = "yellow"

-- INDEX 0 IS THE STANDARD STATE'S LAYER AND 1 THE HOVER STATE'S - the emitter
-- writes every standard layer into <componentimages> and then every hover layer,
-- and an arrow has one of each. Both are set, or an arrow flipped to "up" would
-- drop back to "down" under the cursor.
ICUI.SORT_ARROW = {
    down = "ui/skins/default/parchment_sort_arrow_down.png",
    up   = "ui/skins/default/parchment_sort_arrow_up.png",
}

-- 3 centres an 18px arrow in the 24px header strip, and 6 is the gap the
-- caption already has in front of it - LABEL_TX in tools/gen_ic_ui.py - so the
-- arrow sits as far past the text as the text sits past its own cell edge.
ICUI.HSORT_DY = 3
ICUI.HSORT_GAP = 6

-- HOW FAR ALONG ITS CELL A HEADER'S CAPTION REACHES.
--
-- A CELL THE ENGINE HAS NOT LAID OUT YET MEASURES ZERO, which would stack every
-- arrow on its column's left edge, on top of the first letter. The estimate
-- behind it is deliberately generous - an arrow a few pixels too far right reads
-- as a gap, one too far left reads as a fault.
function ICUI.hdr_text_w(c, text)
    text = tostring(text or "")
    if text == "" then return ICUI.HSORT_GAP end
    local got = nil
    if c then pcall(function() got = c:TextDimensionsForText(text) end) end
    if not got or got <= 0 then got = #text * 11 end
    return ICUI.HSORT_GAP + got + ICUI.HSORT_GAP
end

function ICUI.sort_arrow_path(view, col)
    local index = ICUI.sort_for_column(view, col)
    -- NOT THE ACTIVE COLUMN: it points down, which is what an unpressed arrow
    -- looks like in every CA panel that has one.
    if not index or ICUI.sort[view] ~= index then return ICUI.themed(ICUI.SORT_ARROW.down) end
    return ICUI.themed(ICUI.sort_desc[view] and ICUI.SORT_ARROW.up or ICUI.SORT_ARROW.down)
end

-- WHICH TAB YOU ARE ON: without a lit plate the panel reads as identical
-- buttons beside a list that changes for no visible reason.
--
-- CA's own selected plate, swapped into the layer the tab already has. A third
-- <state> would be the tidier answer and costs a third GUID slot in the emitter
-- plus every check that counts them; this is the same picture for one call.
--
-- INDEX 0 IS THE STANDARD STATE'S LAYER AND 1 THE HOVER STATE'S - the emitter
-- writes every standard layer into <componentimages> and then every hover
-- layer, and a tab has one of each. Both are set, or the lit tab would drop
-- back to the unlit plate under the cursor.
-- CA's skull-capped tab, the Hell-Forge's own; see TAB_ART in
-- tools/gen_ic_ui.py for how it is fitted to the tab.
ICUI.TAB_PLATE = {
    [0] = {on  = "ui/derpy_ic/chd_tab_selected.png",
           off = "ui/derpy_ic/chd_tab_active.png"},
    [1] = {on  = "ui/derpy_ic/chd_tab_selected_hover.png",
           off = "ui/derpy_ic/chd_tab_hover.png"},
}

-- THE TAB CAPTIONS, in one table: a lit Dwarf tab's word is inked dark on the gold
-- ribbon, so whatever lights the plate writes the word with it.
ICUI.TAB_WORD = {
    ic_tab_court = "Court", ic_tab_offices = "Offices", ic_tab_govs = "Governors",
    ic_tab_intrigue = "Intrigue", ic_tab_log = "Record", ic_tab_petitions = "Petitions",
    ic_tab_laws = "Laws",
}

-- THE PLATE A TAB-SHAPED BUTTON WEARS in slot `index` (0 standard, 1 hover). The
-- Chaos Dwarf court's is ICUI.TAB_PLATE; a race with art.tab has a ribbon baked to
-- each cell's 1920 size, named by that size (gen_ic_ui.py DWF_TAB).
function ICUI.tab_art(c, lit, index)
    local art = ICUI.ART or {}
    if not art.tab then
        local plate = ICUI.TAB_PLATE[index]
        return lit and plate.on or plate.off
    end
    local ok, id = pcall(function() return c:Id() end)
    local xy = ok and ICUI.BASE.PANEL_XY[id]
    if not xy then return nil end
    local state = "active"
    if lit then state = "selected" elseif index == 1 then state = "hover" end
    return string.format(art.tab, state, xy[3], xy[4])
end

-- THE WORD ON A LIT PLATE: dark ink where the race's lit plate is too bright for
-- cream (the gold ribbon, check_dwf_contrast). [[col:black]] is db/ui_colours_tables'
-- black, 000000.
function ICUI.lit_word(word, lit)
    local ink = (ICUI.ART or {}).lit_ink
    if lit and ink then return "[[col:" .. ink .. "]]" .. word .. "[[/col]]" end
    return word
end

-- LIGHT ONE TAB-SHAPED BUTTON: both image slots, and its word when given.
function ICUI.light_plate(c, lit, word)
    if not c then return end
    for index = 0, 1 do
        local path = ICUI.tab_art(c, lit, index)
        if path then pcall(function() c:SetImagePath(path, index) end) end
    end
    if word then set_text(c, ICUI.lit_word(word, lit)) end
end

-- ICUI.view, not ICUI.live_view(): the picker is modal, and the tab behind it
-- stays lit because that is where closing it puts you back.
function ICUI.light_tabs(panel)
    for name, view in pairs(ICUI.TAB_VIEW) do
        ICUI.light_plate(comp(name, panel), view == ICUI.view, ICUI.TAB_WORD[name])
    end
end

ICUI.SECTION = {
    court    = "Share of the court",
    offices  = nil,   -- built from the court itself; see ICUI.section_text
    govs     = "Your provinces on the map and who governs each",
    intrigue = "Who is moving against you and what you can spend to answer it",
    log      = "The court's record, newest first",
    laws     = "The laws of the realm and the court votes that change them",
    -- NO petitions ENTRY: its label quotes three numbers out of IC.TUNE, so
    -- ICUI.petitions_label builds it, the way section_text builds the offices'.
}

-- The label above the list. DERIVED for the offices tab, because the court's
-- shape is a thing the player can read off the screen and a sentence that
-- counts the seats in prose goes stale the moment a tier gains one.
function ICUI.section_text(view)
    local R = ICUI.race()
    if view == "petitions" then return ICUI.petitions_label() end
    if view == "help" then return ICUI.HELP_TITLE end
    if view ~= "offices" then return ICUI.SECTION[view] or "" end
    local widths = {}
    for i = 1, #R.TIERS do
        widths[#widths + 1] = tostring(R.TIER_SEATS[R.TIERS[i]])
    end
    return string.format(
        "%d seats in %d tiers (%s). Each requires the rank and influence shown and lasts %d turn%s.",
        #R.OFFICES, #R.TIERS, table.concat(widths, "/"), IC.tune(ICUI.player(), "term_turns"),
        IC.tune(ICUI.player(), "term_turns") == 1 and "" or "s")
end

-- Column headers per view, or nil for a view that draws cards instead of a list.
-- The five row columns are shared by every list view, so the headers have to be
-- rewritten on each switch rather than set once at open.
ICUI.HEADERS = {
    -- NIL, like the offices tab's: the court draws cards, and a header strip
    -- over a card grid labels nothing. The dispatcher hides the strip whenever
    -- this is nil.
    court    = nil,
    offices  = nil,
    -- NIL: the Governors tab is the map and its column, which head their own
    -- sorts (zzz_derpy_iron_court_ui_map.lua).
    govs     = nil,
    -- INTRIGUE IS nil LIKE THE COURT: it draws no row list at all. Its moves
    -- are a grid of cards with their own column headings (ic_plotcat_N), and a
    -- header strip would name columns that are not there.
    intrigue = nil,
    -- The Event text moves to column TWO on this view, because that is the
    -- column ICUI.COL_W widens. A header left in column three would sit over an
    -- empty cell.
    log      = {"Turn", "Event", "", "", ""},
    -- COLUMN FIVE HAS NO CAPTION because it is not one column: ACCEPT and
    -- REFUSE sit in it side by side, and each says what it does.
    petitions = {"From", "Petition", "", "", ""},
}

ICUI.HDR_KEYS = {"ic_hdr_a", "ic_hdr_b", "ic_hdr_c", "ic_hdr_d", "ic_hdr_e"}
-- PARALLEL BY INDEX TO HDR_KEYS, which is what makes arrow i column i. The
-- two are walked by one loop in ICUI.refresh for exactly that reason.
ICUI.HSORT_KEYS = {"ic_hsort_a", "ic_hsort_b", "ic_hsort_c", "ic_hsort_d",
                   "ic_hsort_e"}
ICUI.HSORT_INDEX = {}
for _i = 1, #ICUI.HSORT_KEYS do ICUI.HSORT_INDEX[ICUI.HSORT_KEYS[_i]] = _i end
ICUI.ROW_KEYS = {"ic_row_a", "ic_row_b", "ic_row_c", "ic_row_d", "ic_row_e",
                 "ic_row_f"}
-- THE TWO BUTTON CELLS, by column. A button with no label is still a plate,
-- so fill_rows hides each one on a line that leaves it empty - which is every
-- line but a petition's, for the sixth.
ICUI.ROW_BUTTONS = {[5] = true, [6] = true}
-- THE COLUMNS ARE SHARED BY EVERY LIST, and their widths are not. A Loyalty
-- value is two digits and an event is a sentence; one static set of widths has
-- to clip one or waste space on the other, and twui will not wrap.
--
-- Defaults MUST match the w of each entry in ROW_LAYOUT in tools/gen_ic_ui.py;
-- the packing gate compares them.
-- THE ROW, BALANCED BY MEASUREMENT. Character carries a position name in front
-- of the man; Rank is 45 (a two-digit number measures 26); Influence is 490
-- against a 475 worst case.
--
-- PARTY STAYS AT 360: its widest rolled name is 342, and narrower clips it.
ICUI.COL_WH = {{502, 26}, {360, 26}, {45, 26}, {490, 26}, {170, 32}, {156, 32}}
-- Per-view width overrides, by column index. Only the Event column moves: it
-- runs from column two's x to just short of the action button.
--
-- 970 is measured from column two's x: when that moves, this must move with
-- it, or the Event text runs under the action button on every row of the record.
ICUI.COL_W = {
    log      = {[2] = 970},
    -- NO intrigue ENTRY: that tab draws cards and no rows.
    -- THE PETITION RUNS TO REFUSE. Column two's x to 10px short of ic_row_f,
    -- over the two cells this view leaves empty.
    petitions = {[2] = 830},
    -- A SECRET'S USE AND ITS PRICE, to 20px short of Use, over the two cells the
    -- secret picker leaves empty, as the Record's line runs.
    secret   = {[2] = 970},
}
-- Set form, so a check can ask "is this cell one fill_rows writes?" without a
-- linear scan. The crest cell is deliberately NOT in here: it is set by
-- ICUI.set_row_icon, not by the text loop.
ICUI.ROW_KEYS_SET = {}
for _, k in ipairs(ICUI.ROW_KEYS) do ICUI.ROW_KEYS_SET[k] = true end

local function show(c, on)
    if c then c:SetVisible(on and true or false) end
end

-- get_forename/get_surname return LOC KEYS, not text. Printing one raw puts
-- "names_name_2147493104" on the card. Resolved at draw time, never in a turn
-- handler - a loc call from one of those is a turn-1 CTD that pcall misses.
function ICUI.character_name(character)
    if not character or character:is_null_interface() then return "" end
    local ok, fore = pcall(function() return loc(character:get_forename(), "") end)
    local ok2, sur = pcall(function() return loc(character:get_surname(), "") end)
    fore = (ok and fore) or ""
    sur = (ok2 and sur) or ""
    local name = fore
    if sur ~= "" then
        if name ~= "" then name = name .. " " .. sur else name = sur end
    end
    if name == "" then return "Unnamed" end
    return name
end

-- THE LISTS SCROLL. The row lists and the Court's party cards are CA's list
-- drawn whole, the shape the Governors column uses (docs/CUSTOM_UI.md, "Drawn
-- whole"): list_box holds one empty row per line of the list, which is what the
-- engine scrolls; the real items are made once each under a holder in
-- list_clip; and the poll puts the holder where list_box is, so one MoveTo
-- carries every item.
--
-- ONE LIST ON SCREEN, under a name of its own: the Exchange's list scrolls in game
-- under any name that carries the Listview callback, so the Governors column's
-- list is left as it is. Built from that column's list and empty-row files, which
-- are sized here at runtime.
--
-- REBUILT, NEVER REWOUND: nothing documented scrolls a list from script. A new
-- view, a new length or ICUI.list_rescroll makes the list again, at the top.
ICUI.LIST = "ic_list"
ICUI.LIST_HOLDER = "ic_list_rows"
ICUI.LIST_SP = "ic_list_sp"
ICUI.LIST_SLIDER_W = 16
ICUI.LIST_SLIDER_GAP = 2
ICUI.LIST_HANDLE_H = 40
ICUI.list_key = nil                  -- what the built list is, nil while none is
-- PER VIEW: a picker answered must not start the Court's cards again under a
-- flash that is still running on them.
ICUI.list_gens = {}
-- SET BY EVERY list_build; refresh drops a list no view drew this time.
ICUI.list_used = false

-- THE NEXT DRAW OF `view`'s LIST STARTS IT AGAIN, at the top: a new picker
-- (the default), a re-sort.
function ICUI.list_rescroll(view)
    view = view or "pick"
    ICUI.list_gens[view] = (ICUI.list_gens[view] or 0) + 1
end

-- WHAT EACH KIND OF LIST IS, read at the call so the box's scale is in it. A
-- line of the party list is a row of the card grid.
function ICUI.list_spec(kind)
    if kind == "party" then
        return {prefix = ICUI.PARTY, file = ICUI.PATH_PARTY, pool = "PARTY",
                x = ICUI.PARTIES_X, y = ICUI.PARTIES_Y, w = ICUI.PARTY_W,
                h = ICUI.PARTY_H, cols = ICUI.PARTY_COLS,
                step = ICUI.PARTY_W + ICUI.PARTY_GAP_X,
                pitch = ICUI.PARTY_H + ICUI.PARTY_GAP_Y, lines = ICUI.PARTY_ROWS,
                children = ICUI.PARTY_CHILD_XY}
    end
    return {prefix = ICUI.ROW, file = ICUI.PATH_ROW, x = ICUI.ROWS_X, y = ICUI.ROWS_Y,
            w = ICUI.ROW_W, h = ICUI.ROW_H, cols = 1, step = 0,
            pitch = ICUI.ROW_PITCH, lines = ICUI.MAX_ROWS, children = ICUI.ROW_CHILD_XY}
end

-- THE WINDOW: every column, and every line down to the last one's foot - not its
-- trailing gap, which would lie over whatever sits under the list.
function ICUI.list_window(s)
    return (s.cols - 1) * s.step + s.w, (s.lines - 1) * s.pitch + s.h
end

function ICUI.list_drop(panel)
    local list = panel and comp(ICUI.LIST, panel)
    if list then pcall(function() list:Destroy() end) end
    ICUI.list_key = nil
end

-- THE LIST FOR `n` ITEMS of `kind`, made or kept. Returns the list, or nil when
-- it could not be made - list_items then draws one window's worth unscrolled.
function ICUI.list_build(panel, kind, n)
    ICUI.list_used = true
    local view = ICUI.live_view()
    local key = table.concat({view, kind, n, ICUI.list_gens[view] or 0}, "|")
    local list = comp(ICUI.LIST, panel)
    if list and key == ICUI.list_key then
        -- KEPT, AND STILL SCROLLED: the holder belongs where the list has gone.
        ICUI.list_follow(panel)
        return list
    end
    ICUI.list_drop(panel)
    pcall(function() panel:CreateComponent(ICUI.LIST, ICUI.PATH_GM_LIST) end)
    list = comp(ICUI.LIST, panel)
    if not list then return nil end
    local s = ICUI.list_spec(kind)
    local px, py = panel:Position()
    local x, y = px + ICUI.OX + s.x, py + ICUI.OY + s.y
    local w, h = ICUI.list_window(s)
    local lines = math.ceil(n / s.cols)
    list:MoveTo(x, y)
    ICUI.resize(list, w + ICUI.LIST_SLIDER_GAP + ICUI.LIST_SLIDER_W, h)
    local clip, slider = comp("list_clip", list), comp("vslider", list)
    if clip then
        clip:MoveTo(x, y)
        ICUI.resize(clip, w, h)
    end
    if slider then
        slider:MoveTo(x + w + ICUI.LIST_SLIDER_GAP, y)
        ICUI.resize(slider, ICUI.LIST_SLIDER_W, h)
        -- THE TRAVEL IS A NUMBER, not a size: Resize never reaches it.
        pcall(function() slider:SetProperty("maxValue", h - ICUI.LIST_HANDLE_H) end)
        local handle = comp("handle", slider)
        if handle then
            pcall(function() handle:SetProperty("max_height", h - ICUI.LIST_HANDLE_H) end)
            ICUI.skin_handle(handle)
        end
        show(slider, lines > s.lines)
    end
    local box = comp("list_box", list)
    if box then
        for i = 1, lines do
            local name = ICUI.LIST_SP .. "_" .. i
            pcall(function() box:CreateComponent(name, ICUI.PATH_GM_SP) end)
            local sp = comp(name, box)
            if sp then ICUI.resize(sp, w, s.pitch) end
        end
        -- Without it the rows sit stacked at the box's origin.
        pcall(function() box:Layout() end)
    end
    -- THE HOLDER, made straight into the clip window, as the Governors column's:
    -- its items go when the list does, so there is nothing to hand back.
    if clip then
        pcall(function() clip:CreateComponent(ICUI.LIST_HOLDER, ICUI.PATH_GM_SP) end)
        local holder = comp(ICUI.LIST_HOLDER, clip)
        if holder then
            holder:MoveTo(x, y)
            ICUI.resize(holder, w, math.max(s.lines, lines) * s.pitch)
        end
    end
    ICUI.list_key = key
    return list
end

-- THE ITEMS FOLLOW THE LIST: two reads and at most one move, however long it is.
function ICUI.list_follow(panel)
    local list = comp(ICUI.LIST, panel)
    local clip = list and comp("list_clip", list)
    local box, holder = clip and comp("list_box", clip), clip and comp(ICUI.LIST_HOLDER, clip)
    if not (box and holder) then return end
    local hx, hy = holder:Position()
    local _bx, by = box:Position()
    if hy ~= by then holder:MoveTo(hx, by) end
end

-- THE POLL, on the Governors column's own timer (zzz_derpy_iron_court_ui_map.lua):
-- there is no scroll event. Returns at once with no list built.
function ICUI.list_scroll_poll()
    if not ICUI.list_key then return end
    local panel = comp(ICUI.PANEL)
    if panel then ICUI.list_follow(panel) end
end

-- EVERY ITEM, each made and placed once at its own index under the holder, whose
-- MoveTo carries it from then on. With no holder - the list could not be made -
-- one window's worth goes into the panel, unscrolled, placed every draw. Returns
-- how many items there are.
function ICUI.list_items(panel, kind, n)
    local s = ICUI.list_spec(kind)
    local list = comp(ICUI.LIST, panel)
    local holder = list and comp(ICUI.LIST_HOLDER, list)
    local host, count, x, y
    if holder then
        host, count = holder, n
        x, y = holder:Position()
    else
        local px, py = panel:Position()
        host, count = panel, math.min(n, s.lines * s.cols)
        x, y = px + ICUI.OX + s.x, py + ICUI.OY + s.y
    end
    for i = 1, count do
        local name = s.prefix .. "_" .. i
        local item = comp(name, host)
        local fresh = not item
        if fresh then
            pcall(function() host:CreateComponent(name, ICUI.path(s.file)) end)
            item = comp(name, host)
            if item then ICUI.skin_item(item, s.pool) end
        end
        if item and (fresh or host == panel) then
            local ix = x + ((i - 1) % s.cols) * s.step
            local iy = y + math.floor((i - 1) / s.cols) * s.pitch
            item:MoveTo(ix, iy)
            ICUI.resize(item, s.w, s.h)
            for cname, b in pairs(s.children) do
                local c = comp(cname, item)
                if c then
                    c:MoveTo(ix + b[1], iy + b[2])
                    ICUI.resize(c, b[3], b[4])
                end
            end
        end
    end
    return count
end

-- THE REAL PORTHOLE - the same image the lord recruitment panel draws.
--
-- CcoCampaignCharacter.PortraitPath is the property CA's own panels read;
-- cco/documentation.html describes it as "Returns portrait image path used on
-- portholes". Three traps:
--
--   1. Its Arguments column says Void, and that is what makes it SAFE to read
--      from script. A PARAMETERISED CCO call - AgentSubtypeCap(key) and friends -
--      hard-crashes the game with a null deref at Warhammer3.exe+0x1F368AC that
--      pcall cannot catch. Only bare property paths may go through here.
--   2. get_context_value returns ZERO VALUES, not nil, when the expression does
--      not resolve, so tostring() around it throws "value expected". Assigning
--      through a local first collapses that to a plain nil.
--   3. An absent context id reads back as "", which is TRUTHY in Lua, so the
--      empty-string test is load-bearing rather than tidy-up.
--
-- nil when it does not resolve, so the caller falls back to the house crest
-- instead of passing a wrong path - a bad imagepath draws a blank square and
-- logs nothing at all.
function ICUI.portrait_path(cqi)
    if not cqi then return nil end
    local ok, path = pcall(function()
        local v = common.get_context_value("CcoCampaignCharacter",
                                           tostring(cqi), "PortraitPath")
        return v
    end)
    if not ok then return nil end
    if type(path) ~= "string" or path == "" then return nil end
    return path
end

-- EVERY resize goes through here.
--
-- CA: "The uicomponent may be need to set to be resizeable before calling this -
-- this can be done with uicomponent:SetCanResizeHeight and
-- uicomponent:SetCanResizeWidth." Without both, a Resize fails SILENTLY: the
-- component keeps its authored size and nothing errors. The harness refuses a
-- Resize that skips the permissions.
function ICUI.resize(c, w, h)
    if not c then return end
    pcall(function()
        c:SetCanResizeWidth(true)
        c:SetCanResizeHeight(true)
        -- FALSE, NOT THE DEFAULT. CA's third argument is "also resize children"
        -- and defaults to true, which scales every child by the same factor on
        -- top of the size layout() is about to give each of them.
        c:Resize(w, h, false)
    end)
end

-- A PLATE HUGS ITS WORDS. layout() gives these cells the most room they may take; this
-- shrinks one to its text, measured by the engine, plus the plate's cap and
-- PLATE_GAP either side, and centres it in that room - or keeps its left end,
-- for the banner in the panel's corner. Runs after set_text, every refresh:
-- layout() runs once, at open, so nothing puts the full width back.
-- A CELL NOT LAID OUT YET MEASURES ZERO; the estimate behind it is generous, so
-- the words still land inside the plate. Must match fit_plate() in gen_ic_ui.py.
ICUI.TITLE_CAP = 111
ICUI.HEADING_CAP = 34
ICUI.PLATE_GAP = 14
ICUI.PLATE_EST = 14
function ICUI.fit_plate(c, key, text, cap, left, pics)
    local xy = ICUI.PANEL_XY[key]
    local panel = comp(ICUI.PANEL)
    if not c or not xy or not panel then return end
    text = tostring(text or "")
    local got, line_h = nil, nil
    pcall(function() got, line_h = c:TextDimensionsForText(text) end)
    if not got or got <= 0 then got = #text * ICUI.PLATE_EST end
    -- PICTURES IN FRONT OF THE WORDS, which are measured without them: an
    -- inline picture draws as a square of the line box (TextDimensionsForText's
    -- second return), so each one is charged its height.
    got = got + (pics or 0) * (line_h or ICUI.PLATE_EST * 2)
    local w = math.min(xy[3], math.ceil(got) + 2 * (cap + ICUI.PLATE_GAP))
    local x = left and xy[1] or xy[1] + math.floor((xy[3] - w) / 2)
    local px, py = panel:Position()
    c:MoveTo(px + ICUI.OX + x, py + ICUI.OY + xy[2])
    ICUI.resize(c, w, xy[4])
    return x, w
end

-- The plate behind a face. Must match plate_path() in tools/gen_ic_ui.py.
--
-- A HOUSE WITH NO PLATE FALLS BACK TO THE VACANT ONE rather than to no call at
-- all: rows are recycled, so a cell left alone keeps whatever house was drawn
-- there on the previous page, and a courtier of no house would inherit the
-- colours of whoever happened to be scrolled past.
function ICUI.plate_path(slug)
    -- `slug or "none"` is WRONG here: "" is truthy in Lua, so an empty house
    -- would build house_plate_.png - a path that resolves to nothing and draws a
    -- blank square, silently.
    if not slug or slug == "" then slug = "none" end
    return "ui/derpy_ic/house_plate_" .. slug .. ".png"
end

-- A fully transparent png, not "no call": rows are recycled, so a cell with no
-- mask has to have the last man's actively taken off it. Must match MASK_NONE in
-- tools/gen_ic_ui.py.
ICUI.MASK_NONE = "ui/derpy_ic/mask_none.png"

-- NOBODY. Drawn by gen_ic_ui.silhouette_pixels at the porthole's own 300x164,
-- with a transparent ground so the house plate behind it keeps the party's
-- colour - a silhouette with a background of its own would paint over the one
-- thing that still distinguishes one leaderless party from another.
--
-- CA SHIPS NOTHING FOR THIS. Its 0_placeholder_mission_issuer.png is a hot-pink
-- "missing image" developer icon and 0_placeholder_agent.png is 29x29.
ICUI.SILHOUETTE = "ui/derpy_ic/portrait_silhouette.png"

-- WHICH PORTRAITS REALLY HAVE A MASK, and nothing else may be guessed at.
--
-- A SetImagePath to a path that resolves to nothing draws a BLANK WHITE SQUARE,
-- silently - over a man's face, in this cell. So the panel never derives a mask
-- path unless the stem is in this set, and this set is not typed by hand: it is
-- generated from the installed packs by gen_ic_ui.py::masked_portraits(), and
-- import_iron_court.py refuses to pack when the two disagree.
--
-- 627 of CA's 1,524 portholes carry a mask and these are the Chaos Dwarf ones.
-- LEGENDARY LORDS HAVE NONE - not Astragoth, Drazhoath, Gorduz or Zhatan - and
-- neither do this mod's own portraits, so those cells stay uncoloured. That is
-- the honest outcome rather than a wrong one.
ICUI.MASKED = {
    ["chd_bull_centaur_taurruk_campaign_01_0"] = true,
    ["chd_bull_centaur_taurruk_campaign_02_0"] = true,
    ["chd_bull_centaur_taurruk_campaign_03_0"] = true,
    ["chd_bull_centaur_taurruk_campaign_04_0"] = true,
    ["chd_bull_centaur_taurruk_campaign_05_0"] = true,
    ["chd_daemonsmith_sorcerer_campaign_01_0"] = true,
    ["chd_daemonsmith_sorcerer_campaign_02_0"] = true,
    ["chd_daemonsmith_sorcerer_campaign_03_0"] = true,
    ["chd_daemonsmith_sorcerer_campaign_04_0"] = true,
    ["chd_daemonsmith_sorcerer_campaign_05_0"] = true,
    ["chd_infernal_castellan_campaign_01_0"] = true,
    ["chd_infernal_castellan_campaign_02_0"] = true,
    ["chd_infernal_castellan_campaign_03_0"] = true,
    ["chd_infernal_castellan_campaign_04_0"] = true,
    ["chd_infernal_castellan_campaign_05_0"] = true,
    ["chd_overseer_campaign_01_0"] = true,
    ["chd_overseer_campaign_02_0"] = true,
    ["chd_overseer_campaign_03_0"] = true,
    ["chd_overseer_campaign_04_0"] = true,
    ["chd_overseer_campaign_05_0"] = true,
    ["chd_sorcerer_prophet_campaign_01_0"] = true,
    ["chd_sorcerer_prophet_campaign_02_0"] = true,
    ["chd_sorcerer_prophet_campaign_03_0"] = true,
    ["chd_sorcerer_prophet_campaign_04_0"] = true,
    ["chd_sorcerer_prophet_campaign_05_0"] = true,
}

-- CA's mask for a portrait, or nil when there is not one.
function ICUI.mask_path(portrait)
    if type(portrait) ~= "string" then return nil end
    local stem = string.match(portrait, "([^/]+)%.png$")
    if not stem or not ICUI.MASKED[stem] then return nil end
    return string.sub(portrait, 1, -5) .. "_mask1.png"
end

-- Sets the plate on a named face cell. It does NOT touch visibility: the plate
-- and the face are two layers of one component, so the face's own setter decides
-- whether the cell is on screen, and a vacant seat hides both together.
--
-- `face` is the portrait path this cell is about to draw, or nil. It is not
-- always a portrait: set_row_icon falls back to the house crest when a character
-- has no porthole, and a crest has no heraldry mask to colour.
--
-- EVERY FAILURE LANDS ON THE TRANSPARENT MASK. Three things have to hold before
-- this cell may name a derived path - the line has a house, that house resolves
-- to a faction, and the portrait is one the build verified has a mask - and the
-- cco call has to survive. If any of that gives way the layer is set back to
-- MASK_NONE, because the alternative is a blank white square on a face.
function ICUI.set_plate(parent, name, slug, face)
    local ic = comp(name, parent)
    if not ic then return end
    pcall(function() ic:SetImagePath(ICUI.plate_path(slug), ICUI.PLATE_INDEX) end)

    -- THE MASK IS THE CROWN'S ALONE. It tints a portrait through
    -- CcoCampaignFaction, which needs a real faction - and a party is not one.
    -- The crown IS your faction, so its men wear your colour; a rival party has
    -- no faction colour to wear and gets the plate behind him instead, which
    -- carries the party colour anyway.
    local key = (slug == IC.CROWN) and ICUI.player() or nil
    local mask = key and ICUI.mask_path(face) or nil
    if mask then
        -- THE IMAGE FIRST, THE CONTEXT LAST. SetContextObject is what fires the
        -- ContextColourSetter, so it runs after the layer is holding the art it
        -- is meant to colour.
        local ok = pcall(function()
            ic:SetImagePath(mask, ICUI.MASK_INDEX)
            ic:SetContextObject(cco("CcoCampaignFaction", key))
        end)
        if ok then return end
    end
    pcall(function() ic:SetImagePath(ICUI.MASK_NONE, ICUI.MASK_INDEX) end)
end

-- A row's crest. The line carries an `icon` field (a house flag path) or nothing;
-- an absent icon HIDES the cell rather than leaving the previous row's crest
-- behind.
function ICUI.set_row_icon(row, path, kind)
    local ic = comp("ic_row_port", row)
    if not ic then return end
    if path and path ~= "" then
        -- Size the cell to what it is about to draw. CA: "The uicomponent may be
        -- need to set to be resizeable before calling this" - so the two
        -- permissions come first, and they are idempotent.
        local w, h = ICUI.CREST_W, ICUI.CREST_H
        if kind == "porthole" then w, h = ICUI.PORT_W, ICUI.PORT_H end
        ICUI.resize(ic, w, h)
        -- A CREST ON THE ROW'S MIDDLE, where ic_row_crest sits. The cell's y is
        -- the porthole's, which fills the row; a crest left there draws 11px
        -- above its own line (the Record and Petitions). The rows
        -- are made once, so this moves the cell each time the kind can change.
        local b = ICUI.ROW_CHILD_XY.ic_row_port
        local dy = kind == "porthole" and b[2] or ICUI.ROW_CHILD_XY.ic_row_crest[2]
        pcall(function()
            local rx, ry = row:Position()
            ic:MoveTo(rx + b[1], ry + dy)
        end)
        -- NO THIRD ARGUMENT, and that is the whole point. CA's own words for it:
        -- "Resize the image metric to the size of the image being specified. If
        -- this is not set, the incoming image will take the size of the old."
        -- So resize=true blows the CELL up to the porthole's native size, a face
        -- across half the panel. The default fits the image to the cell.
        pcall(function() ic:SetImagePath(path, ICUI.FACE_INDEX) end)
        ic:SetVisible(true)
    else
        ic:SetVisible(false)
    end
end

-- Every seat draws a portrait (a face or ICUI.SILHOUETTE), so no card cell moves:
-- ICUI.layout's pass over CARD_CHILD_XY is the only thing that places them.

-- Must match ic_card_crest in tools/gen_ic_ui.py.
ICUI.CARD_CREST = 16

-- A TRANSPARENT GROUND, and the mask taken off with it. Rows and cards are
-- both recycled, so a vacant seat has to actively clear what the last holder
-- left on the cell - "no call" leaves his colour behind.
function ICUI.set_vacant_plate(parent, name)
    local ic = comp(name, parent)
    if not ic then return end
    pcall(function()
        ic:SetImagePath(ICUI.MASK_NONE, ICUI.PLATE_INDEX)
        ic:SetImagePath(ICUI.MASK_NONE, ICUI.MASK_INDEX)
    end)
end

-- FEEDBACK FOR A CLICK THE PLAYER MADE: a sound and a pulse. The card's own
-- change is easy to miss: the seat's name does not move, the effect line does
-- not move, and the one cell that changes is a name in a ziggurat of fourteen.
--
-- NOT AN EVENT CARD. The feed is for things that happen TO the court; this is
-- the answer to a button the player just pressed, and an event card for your own
-- click is the feed shouting your own decisions back at you.
--
-- THE SOUND NAMES ARE VANILLA'S OWN, lifted from event_feed_message_events'
-- sound_event column rather than invented - they are real Wwise events the game
-- ships. This is the one thing here that cannot be proven offline: sound events
-- live in the .bnk banks, not in any table a check can read, so a name the
-- engine does not know fails as silence. It cannot fail as anything worse.
ICUI.SOUND_OK = "UI_CAM_POPUP_Message_Event_Positive"
ICUI.SOUND_BAD = "UI_CAM_POPUP_Message_Event_Negative"
-- A SOUND OF ITS OWN FOR EACH KIND OF ANSWER. Each name is a Wwise event listed in
-- data/audio_base_bnk.pack (docs/sessions/CA_CHD_UI_FX_20260928.md section 4),
-- chosen for what CA plays it on: a mission stamp for a demand, the diplomacy
-- answers for an offer, a unit removed for a sacking. Same limit as the two above.
-- A sound_settings.xml HOOK KEY is not an event, and some hooks map to nothing
-- and play silence (docs/SOUNDS.md section 2). Every name here is in
-- audio/wwise/event_data__core.dat, which gen_iron_court checks.
ICUI.SOUNDS = {
    appoint     = ICUI.SOUND_SEAT,
    gov         = "UI_CAM_Click_Kislev_Select_Available_Atamans",
    ungov       = "UI_CLICK_Recruitment_Cancel",
    dismiss     = "UI_CLICK_Custom_Battle_Remove_Unit",
    fill        = "UI_CAM_ANI_Quest_Complete_Stamp",
    plot        = "UI_CLICK_Intrigue_Improve",
    plot_failed = "UI_CAM_ANI_Quest_Failed_Stamp",
    favour      = "UI_CAM_HUD_Diplomacy_Response_Gift_Given",
    grant       = "UI_CAM_ANI_Mission_Complete_Stamp",
    refuse      = "UI_CAM_EVENT_Mission_Failed",
    accept      = "UI_CAM_HUD_Diplomacy_Response_Deal_Accepted",
    decline     = "UI_CAM_HUD_Diplomacy_Response_Deal_Declined",
    arbit       = "UI_CAM_HUD_Diplomacy_Response_Unilateral_Action",
    gov_accept  = "UI_CAM_HUD_Diplomacy_Response_Deal_Accepted",
    gov_hold    = "UI_CAM_HUD_Diplomacy_Response_Deal_Declined",
    doctrine    = "UI_CLICK_Begin_Ritual",
    law_propose = "UI_CLICK_Begin_Ritual",
    law_stance  = "UI_CAM_HUD_Diplomacy_Response_Deal_Declined",
    law_win     = "UI_CAM_HUD_Diplomacy_Response_Gift_Given",
    law_push    = "UI_CLICK_Intrigue_Improve",
    law_overrule = "UI_CAM_HUD_Diplomacy_Response_Unilateral_Action",
    war_calloff = "UI_CAM_HUD_Diplomacy_Response_Unilateral_Action",
    claim_grant = "UI_CAM_ANI_Mission_Complete_Stamp",
    claim_refuse = "UI_CAM_EVENT_Mission_Failed",
    secret_use  = "UI_CAM_HUD_Diplomacy_Response_Unilateral_Action",
    -- A CLICK THE COURT REFUSED, with the red line.
    refused     = "UI_CLICK_Cancel_Decline",
}

function ICUI.play(sound)
    pcall(function() common.trigger_soundevent(sound) end)
end
-- How long the card keeps pulsing. Long enough to catch the eye on a panel the
-- player is already looking at, short enough not to still be going when he
-- clicks the next seat.
ICUI.PULSE_SECONDS = 1.5
ICUI.PULSE_STRENGTH = 5

-- The office card for a seat, by slug. IC.OFFICES' order IS the card order -
-- draw_offices walks the two together - so the index is the whole lookup.
function ICUI.office_card(office_slug)
    local R = ICUI.race()
    local panel = comp(ICUI.PANEL)
    if not panel then return nil end
    for i = 1, #R.OFFICES do
        if R.OFFICES[i].slug == office_slug then
            return comp(ICUI.CARD .. "_" .. i, panel)
        end
    end
    return nil
end

-- Confirm a click on `c`. `good` picks the sound unless `sound` names one; nil
-- `c` still plays it, so a card that has scrolled away does not swallow it.
function ICUI.confirm(c, good, sound)
    ICUI.play(sound or (good and ICUI.SOUND_OK or ICUI.SOUND_BAD))
    if not c then return end
    -- PROPAGATE FALSE. CA's own warning: the effect stacks through children, and
    -- a card is nine cells deep - propagating would light every one of them
    -- separately and read as a fault rather than as a confirmation.
    pcall(function() pulse_uicomponent(c, true, ICUI.PULSE_STRENGTH, false) end)
    -- AND STOP. A pulse nothing turns off runs until the panel is destroyed, so
    -- every seat the player has ever touched would still be flashing.
    -- FOUND AGAIN BY ID, never the handle: the court can be shut
    -- or redrawn inside those seconds, and a destroyed component's handle is
    -- not an error a pcall can catch. A card gone with its panel stopped with it.
    local id = nil
    pcall(function() id = c:Id() end)
    cm:callback(function()
        local panel = id and comp(ICUI.PANEL)
        local again = panel and comp(id, panel)
        if again then
            pcall(function() pulse_uicomponent(again, false, 0, false) end)
        end
    end, ICUI.PULSE_SECONDS)
end

-- The card's house crest. Same contract as the row's: a path shows it, nothing
-- hides it. A vacant office has no house, so the cell goes dark with the rest.
function ICUI.set_card_crest(card, path)
    local ic = comp("ic_card_crest", card)
    if not ic then return end
    if path and path ~= "" then
        ICUI.resize(ic, ICUI.CARD_CREST, ICUI.CARD_CREST)
        pcall(function() ic:SetImagePath(path, 0) end)
        ic:SetVisible(true)
    else
        ic:SetVisible(false)
    end
end

-- The office card's portrait. Same contract as a row's.
function ICUI.set_card_icon(card, path)
    ICUI.set_face(card, "ic_card_port", path)
end

-- The house crest cell. Its own function rather than a second branch inside
-- set_row_icon, because the two cells answer different questions: that one draws
-- whatever the row is ABOUT (a face, or a flag on the Court tab), this one draws
-- whose house the man belongs to. A line that supplies no crest hides it, which
-- is what stops the Court tab - where the main icon is already this same flag -
-- from drawing it twice on one row.
function ICUI.set_row_crest(row, path)
    local ic = comp("ic_row_crest", row)
    if not ic then return end
    if path and path ~= "" then
        ICUI.resize(ic, ICUI.CREST_W, ICUI.CREST_H)
        -- No third argument: it fits the flag to the cell. resize=true would
        -- blow the cell up to mon_64.png's native 64px and shove the row about.
        pcall(function() ic:SetImagePath(path, 0) end)
        ic:SetVisible(true)
    else
        ic:SetVisible(false)
    end
end

-- A SIGNED NUMBER, because a breakdown of terms that can go either way is
-- unreadable when the plus signs are missing.
function ICUI.signed(n)
    return string.format("%+d", n or 0)
end

-- WHY A PARTY FEELS THE WAY IT DOES. Rome 2's whole readability is this one
-- tooltip: Bigot -7, Xenophobe -10, Promoted characters +2, Government Type
-- +15, netting to 0 - the player can see exactly which lever to pull.
--
-- RESOLVED HERE, AT DRAW TIME. The model's labels are plain English and its
-- office references are slugs, because IC.loyalty_terms is reachable from a
-- turn handler and a loc call in one of those is a turn-1 CTD that pcall does
-- not catch. This is the only place a name is resolved.
function ICUI.loyalty_tip(faction, court, slug)
    local house = court.houses[slug]
    if not house then return nil end
    local terms = IC.loyalty_terms(faction, slug)
    local net = IC.loyalty_net(terms)
    local out = {string.format("%s\n%d loyalty (%s)\nPer turn: %s",
                               ICUI.house_name(slug), house.loyalty or 0,
                               ICUI.mood_phrase(ICUI.mood(house, slug)), ICUI.signed(net)), ""}
    local notes = {}
    for i = 1, #terms do
        local label = terms[i].label
        -- The seat the term is ABOUT, where it is about one. A party insulted
        -- over two different offices gets two lines naming two seats.
        if terms[i].key then
            label = string.format("%s (%s)", label, ICUI.office_name(terms[i].key))
        end
        -- A TRAIT SAYS WHOSE IT IS. Two of the three belong to the party
        -- forever and the third to whoever currently speaks for it, and the
        -- difference is the whole point: the leader's is the one a knife can
        -- change.
        if terms[i].leader then
            label = label .. " (their leader)"
        end
        -- THE PICTURE THE CARD'S TRAIT CELLS WEAR.
        if terms[i].trait then label = ICUI.trait_line(label) end
        out[#out + 1] = string.format("%s: %s", label, ICUI.signed(terms[i].n))
        if terms[i].note then
            notes[#notes + 1] = string.format("%s: %s", terms[i].label,
                                              terms[i].note)
        end
    end
    -- THE BLURBS LAST, in a block of their own. Interleaved with the numbers
    -- they turn a breakdown into prose, and the numbers are what the player
    -- came for; underneath, they are what the numbers MEAN.
    if #notes > 0 then
        out[#out + 1] = ""
        for i = 1, #notes do out[#out + 1] = notes[i] end
    end
    return ICUI.units(table.concat(out, "\n"))
end

-- Fill the shared row pool from five-column lines and hide the tail. Every list
-- view goes through this, so no view can forget to hide the rows the previous
-- one left behind.
function ICUI.fill_rows(panel, lines, view)
    view = view or ICUI.view
    local total = #lines
    -- THE WHOLE LIST, made once (ICUI.list_build); refresh drops it when a view
    -- draws none.
    if total > 0 then
        ICUI.list_build(panel, "row", total)
        ICUI.list_items(panel, "row", total)
    end
    -- AT LEAST THE WINDOW IS WALKED: a list that could not be made draws its rows
    -- into the panel, and those keep whatever the last view wrote until hidden.
    for i = 1, math.max(total, ICUI.MAX_ROWS) do
        local row = comp(ICUI.ROW .. "_" .. i, panel)
        if row then
            local line = lines[i]
            if line then
                local over = ICUI.COL_W[view] or {}
                for j = 1, #ICUI.ROW_KEYS do
                    local c = comp(ICUI.ROW_KEYS[j], row)
                    if c then
                        -- SIZE BEFORE TEXT. A cell still carrying the previous
                        -- view's width clips the new view's line, which is the
                        -- bug this exists to stop.
                        local wh = ICUI.COL_WH[j]
                        if wh then
                            ICUI.resize(c, over[j] or wh[1], wh[2])
                        end
                        set_text(c, line[j] or "")
                        -- THE LAST TWO CELLS ARE BUTTONS, and a button with no
                        -- label is still a button - a bare plate on the right of
                        -- a row that has nothing to click. Set every pass rather
                        -- than only when empty, because the row pool recycles.
                        if ICUI.ROW_BUTTONS[j] then
                            c:SetVisible((line[j] or "") ~= "")
                        end
                        -- EVERY PASS, so a recycled row loses the last one.
                        if j == 5 or j == 6 then
                            local tip = j == 5 and line.tip or line.tip2
                            pcall(function()
                                c:SetTooltipText(ICUI.units(tip), "", true)
                            end)
                        end
                    end
                end
                -- AND THE FIRST CELL CUT TO FIT, last of all. It carries a
                -- position name, a man's name and his trade: 670px at most,
                -- in a 537px cell.
                --
                -- WHAT THE CUT MAY EAT IS THE TRADE. Check 20j holds the title
                -- and the NAME to the width, because a picker whose names end
                -- in an ellipsis is one the player cannot choose from.
                --
                -- AFTER THE LOOP, because the loop resizes each cell to this
                -- view's width before writing to it and fit_cut measures
                -- against Dimensions(). Cut inside the loop, it would measure
                -- the width the previous view left behind.
                ICUI.fit_cut(comp("ic_row_a", row), line[1] or "")
                ICUI.set_row_icon(row, line.icon, line.icon_kind)
                -- UNCONDITIONAL. Setting it only when the line names a house
                -- would leave the previous occupant's colours on a recycled row.
                -- THE ICON AS IT IS, crest or face: a crest path is
                -- ui/flags/<faction>/mon_64.png, whose stem is never in
                -- ICUI.MASKED, so mask_path refuses it.
                ICUI.set_plate(row, "ic_row_port", line.plate, line.icon)
                ICUI.set_row_crest(row, line.crest)
                row:SetVisible(true)
            else
                row:SetVisible(false)
            end
        end
    end
end

-- WHICH VIEW IS ON SCREEN. The picker is modal and owns the list whichever tab is
-- lit behind it, so "the current view" is not ICUI.view while it is up.
--
-- One function for every caller: a copy that skips the pick override reads
-- one list's state while another list is on screen.
function ICUI.live_view()
    -- THE HOUSE ROSTER IS A CHARACTER LIST, so it takes "pick" - the same
    -- headers, the same column widths and the same scroll offset. It is the one
    -- picker that chooses nothing; that is a property of its rows, not of its
    -- shape.
    if ICUI.pick then return "pick" end
    return ICUI.view
end

-- A CREST NEEDS A WEDGE TO SIT IN THE MIDDLE OF, and below that it would cover
-- its neighbours on both sides - so the smallest parties are named by the list
-- below the pie and not on it. Derived off the crest ring by ICUI.min_slices
-- for the reason given there: the number that is right for one radius is wrong
-- for the next one, silently.
ICUI.CREST_MIN_SLICES = ICUI.min_slices(ICUI.CREST_R, ICUI.CREST_PX)

-- THE CREST IS THE ONLY THING ON THE PIE A PLAYER CAN HOVER. A cell is one
-- rectangle of one strip and belongs to a party only for as long as this draw
-- lasts, so the tooltip lives here.
function ICUI.label_crest(crest, slot, faction, court, px, py)
    if not crest then return end
    local slug = slot.slug
    local house = court.houses[slug]
    local path = slug and ICUI.crest(slug) or nil
    if not path or path == "" or slot.n < ICUI.CREST_MIN_SLICES then
        crest:SetVisible(false)
        return
    end
    -- THE MIDDLE OF ITS OWN WEDGE, as a fraction of the sweep rather than as a
    -- slice: from + n/2 is the half-way angle whether the run is odd or even.
    local x, y = ICUI.arc_xy(ICUI.CREST_R,
                             (slot.from + slot.n / 2) / ICUI.DIAL_SLICES,
                             ICUI.CREST_PX)
    pcall(function() crest:SetImagePath(path, 0) end)
    crest:MoveTo(px + x, py + y)
    crest:SetVisible(true)

    -- THE THIRD ARGUMENT IS "set all states". Without it the tooltip is written
    -- to whichever state the component happens to be in, and disappears on the
    -- hover that was meant to show it: the same shape as SetText vs
    -- SetStateText.
    if house then
        local name = ICUI.house_name(slug)
        local share = IC.share(faction, slug)
        pcall(function()
            local renown = ICUI.renown_line(faction, slug)
            crest:SetTooltipText(ICUI.units(string.format("%s\n%d%% of the court\n%d loyalty (%s)",
                                               name, math.floor(share + 0.5),
                                               house.loyalty or 0,
                                               ICUI.mood_phrase(ICUI.mood(house, slug)))
                                 .. (renown ~= "" and ("\n\n" .. renown) or "")),
                                 "", true)
        end)
    end
end

-- THE PARTY'S SHARE, IN FIGURES, under its crest. Placed by the same ray as
-- the crest so the two read as one mark, and hidden on the same terms: a run
-- with no arc to write in would draw its number over its neighbour's.
function ICUI.label_share(cell, slot, faction, court, px, py)
    if not cell then return end
    local slug = slot.slug
    if not slug or slot.n < ICUI.SHARE_MIN_SLICES then
        cell:SetVisible(false)
        return
    end
    local x, y = ICUI.arc_box(ICUI.SHARE_R,
                              (slot.from + slot.n / 2) / ICUI.DIAL_SLICES,
                              ICUI.SHARE_W, ICUI.SHARE_H)
    -- THE SHARE THE MODEL HOLDS, not the slice count. The sweep is rounded to
    -- three-degree slices and a 2% party still gets one, so counting slices
    -- back into a percentage would print a number the court does not have.
    set_text(cell, string.format("%d%%",
                                 math.floor(IC.share(faction, slug) + 0.5)))
    cell:MoveTo(px + x, py + y)
    cell:SetVisible(true)
end

-- WHAT THE BAND IS CALLED, and what it is doing to you. Both are loc rows the
-- generator writes from the same table it builds the bundles from, so the
-- panel cannot name a band the faction is not actually wearing.
function ICUI.band_name(slug)
    return loc(IC.key("control_name", slug, ICUI.player()), slug)
end

function ICUI.band_effects(slug)
    return loc("derpy_ic_effects_" .. IC.control_bundle(slug, ICUI.player()), "")
end

-- HOW WIDE A CELL REALLY IS. Dimensions and NOT Bounds: Bounds is the component
-- plus its children. A text cell has none, but one rule everywhere is one
-- mistake fewer.
function ICUI.cell_w(c)
    if not c then return 0 end
    local w = 0
    pcall(function() w = c:Dimensions() end)
    return w or 0
end

-- ONE STRING ACROSS TWO CELLS, measured by the engine rather than counted.
--
-- twui text NEVER WRAPS. texthbehaviour has exactly three values in ui3.pack -
-- "Never split", "Resize" and "Slip by character" - none of them wraps, and
-- textvbehaviour does not exist at all, so a string too long for its cell is
-- silently cut mid-word. More lines means more components, which is why there
-- are two cells here.
--
-- AND THE SPLIT IS MEASURED, not counted. A character budget is a guess, and
-- this cell's content is unbounded in a way the rolled names are not: the Crown
-- and every confederated party wear a FACTION's display name, which is the
-- game's loc and not ours. TextDimensionsForText is the engine's own metric and
-- the only honest answer.
--
-- WORDS, NEVER CHARACTERS: a word cut in half is worse than a short line. The
-- first word stays on line one whatever it measures, because there is nowhere
-- else for it to go - and check 20g in tools/gen_ic_ui.py refuses the build if
-- the model can roll a word too wide for the cell.
function ICUI.fit_two(c1, c2, text)
    text = tostring(text or "")
    if not c1 then return end
    local words = {}
    for word in string.gmatch(text, "%S+") do words[#words + 1] = word end
    if not c2 or #words <= 1 then
        set_text(c1, text)
        if c2 then set_text(c2, "") end
        return
    end
    local w1 = ICUI.cell_w(c1)
    local split = #words + 1
    -- A CELL THE ENGINE HAS NOT LAID OUT YET MEASURES ZERO, and a zero-width
    -- test would send every word after the first to line two and leave the card
    -- reading "The" over "Covenant of the Ninth Stair".
    if w1 > 0 then
        for i = 2, #words do
            local got = nil
            pcall(function()
                got = c1:TextDimensionsForText(table.concat(words, " ", 1, i))
            end)
            if got and got > w1 then
                split = i
                break
            end
        end
    end
    set_text(c1, table.concat(words, " ", 1, split - 1))
    set_text(c2, (split > #words) and "" or table.concat(words, " ", split))
end

-- ONE CELL, CUT RATHER THAN SPILLED. The third of the family, and the only one
-- that loses text on purpose.
--
-- It exists for ICUI.CUT_CELLS - cells whose content is a CHARACTER's name and
-- which have a picture of him beside them, so the cell is 281px and there is no
-- second line to spill onto: the party card is packed to its own floor and the
-- three rows beside the face are the height of the face. The longest name the
-- model can roll measures 331px at the panel's content size. Cutting keeps the
-- panel at one content size, and a very long name ends in "..." the reader can
-- see.
--
-- MEASURED, AND BY WORDS. Same metric and same rule as fit_two: a character
-- budget is a guess and a word cut in half is worse than a short line. The
-- first word always stays, because there is nowhere else for it to go.
--
-- THE ELLIPSIS IS MEASURED TOO. It is appended before the test, not after, or
-- the three dots are exactly what overruns the cell.
function ICUI.cut_text(c, text, room)
    text = tostring(text or "")
    if not c then return text end
    -- ROOM, when the cell draws on less than its box: a pin's name sits on a
    -- plate whose caps take the ends.
    local w = room or ICUI.cell_w(c)
    -- WidthOfTextLine, what draws. TextDimensionsForText ran so wide at 1280x720 that
    -- office cards cut "Thorgrim Grudgebearer" to "Thorgrim..." in a cell with room for it.
    local function fits(s)
        local got = nil
        pcall(function() got = c:WidthOfTextLine(s) end)
        return not got or got <= w
    end
    -- A CELL THE ENGINE HAS NOT LAID OUT YET MEASURES ZERO. Same guard as
    -- fit_two's: a zero-width test would cut every name to its first word.
    if w <= 0 or fits(text) then
        return text
    end
    local words = {}
    for word in string.gmatch(text, "%S+") do words[#words + 1] = word end
    local kept = 0
    for i = 1, #words do
        if not fits(table.concat(words, " ", 1, i) .. "...") then break end
        kept = i
    end
    if kept > 0 then
        return table.concat(words, " ", 1, kept) .. "..."
    end
    -- CHARACTERS, BUT ONLY WHEN A WHOLE WORD WILL NOT GO. This is where
    -- fit_cut parts company with fit_two, and it has to: fit_two keeps a first
    -- word too wide for line one because there is a line two behind it, and
    -- this cell has nothing behind it. Keeping the word here would put the
    -- overrun back - the exact thing the cut exists to prevent - and 20g would
    -- be exempting a cell that still clips.
    --
    -- AT LEAST ONE CHARACTER, whatever the cell measures. A cell too narrow for
    -- "X..." is a layout fault to see rather than an empty cell to wonder at.
    -- IN GAME string.len AND string.sub COUNT UTF-8 CHARACTERS (CA's
    -- lib_lua_extensions replaces both), so this never splits one. Stock Lua counts bytes.
    local n = 1
    for i = 1, string.len(text) do
        if not fits(string.sub(text, 1, i) .. "...") then break end
        n = i
    end
    return string.sub(text, 1, n) .. "..."
end

-- THE STRING, RETURNED, for a cell that draws more than the cut line: a pin's
-- name is the first of its two lines. fit_cut is this, drawn.
function ICUI.fit_cut(c, text)
    if not c then return end
    set_text(c, ICUI.cut_text(c, text))
end

-- THE SAME SPLIT ACROSS ANY NUMBER OF CELLS. fit_two is this with n = 2 and is
-- left alone: it is called on a party name in three places and its two-cell shape
-- is pinned by checks of its own.
--
-- THE LAST CELL TAKES WHAT IS LEFT whether it fits or not. Running out of lines
-- is a layout fault to see, not one to hide: the alternative is dropping the end
-- of a sentence silently.
function ICUI.fit_lines(cells, text)
    text = tostring(text or "")
    local words = {}
    for word in string.gmatch(text, "%S+") do words[#words + 1] = word end
    local at = 1
    for i = 1, #cells do
        local c = cells[i]
        if not c then break end
        if at > #words then
            set_text(c, "")
        elseif i == #cells then
            set_text(c, table.concat(words, " ", at))
            at = #words + 1
        else
            local w = ICUI.cell_w(c)
            local last = at
            -- A CELL THE ENGINE HAS NOT LAID OUT YET MEASURES ZERO, and a
            -- zero-width test would put one word on every line. Same guard as
            -- fit_two's, and the same reason.
            if w > 0 then
                for k = at, #words do
                    local got = nil
                    pcall(function()
                        got = c:TextDimensionsForText(
                            table.concat(words, " ", at, k))
                    end)
                    if got and got > w then break end
                    last = k
                end
            else
                last = #words
            end
            set_text(c, table.concat(words, " ", at, last))
            at = last + 1
        end
    end
end

-- A FACE CELL BY NAME. Three cells draw a portrait (the office card's, the party
-- card's and the Crown's), and one setter keeps all three on ICUI.FACE_INDEX.
function ICUI.set_face(parent, name, path)
    local ic = comp(name, parent)
    if not ic then return end
    if path and path ~= "" then
        -- NO THIRD ARGUMENT. CA: "Resize the image metric to the size of the
        -- image being specified. If this is not set, the incoming image will
        -- take the size of the old." resize=true blows the CELL up to the
        -- porthole's native 300x164.
        pcall(function() ic:SetImagePath(path, ICUI.FACE_INDEX) end)
        ic:SetVisible(true)
    else
        ic:SetVisible(false)
    end
end

-- A CREST CELL BY NAME, the same way, and square: mon_64.png is 64x64 and a
-- flag drawn into a non-square cell is a stretched flag.
function ICUI.set_crest(parent, name, path, px)
    local ic = comp(name, parent)
    if not ic then return end
    if path and path ~= "" then
        ICUI.resize(ic, px, px)
        pcall(function() ic:SetImagePath(path, 0) end)
        ic:SetVisible(true)
    else
        ic:SetVisible(false)
    end
end

-- Must match ic_party_crest in tools/gen_ic_ui.py.
ICUI.PARTY_CREST = 24

-- THE CROWN, WITH A FACE ON IT.
--
-- HIS TRAIT IS THE CROWN'S LEADER TRAIT, which is the party's and therefore
-- already in the loyalty breakdown - so this is not a new number, it is the
-- existing one given the face it belongs to.
function ICUI.draw_leader(panel, faction, court)
    set_text(comp("ic_leader_lbl", panel), "The Crown")
    -- THE SAME CALL THE CROWN'S CARD MAKES, and the one IC.leader_trait uses:
    -- one source, so the block, the card and the trait under the name cannot
    -- name different men.
    local cqi = IC.party_leader(faction, IC.CROWN)
    local man = cqi and IC.character_by_cqi(faction, cqi) or nil
    local face = cqi and ICUI.portrait_path(cqi) or nil
    -- THE PLATE FIRST, THEN THE FACE. set_plate writes the house colour behind
    -- the portrait and the heraldry mask over it; the face itself is a third
    -- layer and set_face is what puts it there.
    ICUI.set_plate(panel, "ic_leader_port", IC.CROWN, face)
    -- THE SAME RULE FOR THE CROWN. Without a fallback set_face hides the cell
    -- outright and leaves the bare house plate, which reads as art that failed
    -- to load rather than as a man whose portrait the game has not got.
    ICUI.set_face(panel, "ic_leader_port", face or ICUI.SILHOUETTE)
    set_text(comp("ic_leader_name", panel),
             man and ICUI.character_name(man) or "The throne stands empty")
    -- THE CROWN'S CREST BEFORE ITS NAME, when it has one.
    local party = ICUI.house_name(IC.CROWN, faction)
    set_text(comp("ic_leader_party", panel), ICUI.crest(IC.CROWN) and string.format(
             "[[img:%s]][[/img]]%s", ICUI.crest(IC.CROWN), party) or party)
    -- HIS TRAIT AND THE PARTY'S TWO, beside the portrait, drawn exactly as
    -- the party card draws them - icon, name, and the tooltip with what each
    -- is worth this turn - because the Crown's card in the grid shows the same
    -- three and the two must not read differently.
    local lead = IC.leader_trait(faction, IC.CROWN)
    local traits = IC.party_traits(faction, IC.CROWN)
    local trait_n = ICUI.trait_values(faction, IC.CROWN)
    for _, row in ipairs({{"ic_leader_trait", lead}, {"ic_leader_t1", traits[1]},
                          {"ic_leader_t2", traits[2]}}) do
        local c, trait = comp(row[1], panel), row[2]
        set_text(c, ICUI.trait_line(trait and trait.name))
        if c then
            pcall(function()
                c:SetTooltipText(
                    trait and ICUI.trait_tip(trait, trait_n[trait.key]) or "",
                    "", true)
                c:SetInteractive(trait ~= nil)
            end)
        end
    end
    for _, name in ipairs(ICUI.LEADER_KEYS) do
        local c = comp(name, panel)
        if c and name ~= "ic_leader_port" then c:SetVisible(true) end
    end
end

-- ONE PARTY'S CARD. Everything the court row carried, plus the three things a
-- row had no cell for: who leads them, what he is, and what they are.
function ICUI.fill_party(card, faction, court, slug)
    local house = court.houses[slug]
    if not house then return end
    -- THE RIM, every draw: a recycled card must not carry one party's flash to
    -- the next party drawn in its slot.
    ICUI.set_rim(card, "party", ICUI.flashes[slug])
    ICUI.set_crest(card, "ic_party_crest", ICUI.crest(slug), ICUI.PARTY_CREST)
    ICUI.fit_two(comp("ic_party_name", card), comp("ic_party_name2", card),
                 ICUI.house_name(slug, faction))

    -- WHO SPEAKS FOR THEM, and his face. A party whose every member is dead or
    -- gone has none, and that is a sentence rather than an empty cell: the card
    -- is the same size either way and a blank half of it reads as a bug.
    local cqi = IC.party_leader(faction, slug)
    local man = cqi and IC.character_by_cqi(faction, cqi) or nil
    local face = cqi and ICUI.portrait_path(cqi) or nil
    ICUI.set_plate(card, "ic_party_port", slug, face)
    -- A SILHOUETTE WHEN THERE IS NO FACE, and NOT the crest. The crest is the
    -- ROW's fallback, where a flag beats a blank. This card already draws the
    -- crest beside the name, so falling back to it would put the same picture
    -- on the card twice.
    ICUI.set_face(card, "ic_party_port", face or ICUI.SILHOUETTE)
    ICUI.fit_cut(comp("ic_party_leader", card),
                 man and ICUI.character_name(man) or "No one speaks for them")

    -- HIS TRAIT, BESIDE HIM. Derived from his cqi and never stored, so killing
    -- him rerolls it - which is the whole reason it is drawn under his name
    -- instead of with the party's two.
    local lead = IC.leader_trait(faction, slug)
    -- ONE WALK FOR ALL THREE CELLS, and it has to happen before the first of
    -- them is written.
    local trait_n = ICUI.trait_values(faction, slug)
    local lt = comp("ic_party_ltrait", card)
    set_text(lt, ICUI.trait_line(lead and lead.name))
    if lt then
        pcall(function()
            lt:SetTooltipText(
                lead and ICUI.trait_tip(lead, trait_n[lead.key]) or "",
                "", true)
            lt:SetInteractive(lead ~= nil)
        end)
    end

    -- THE SHARE AND THE LOYALTY, and the breakdown that explains the second.
    local nums = comp("ic_party_nums", card)
    -- AND WHAT MOVED THEM THIS TURN: a number that moved is coloured, and the
    -- figure is on the hover. COLOUR, NOT A SECOND NUMBER: this cell is 281px,
    -- 233 on a small screen, and measured in the game's face no wording with
    -- two changes in it fits ("of the court" alone runs to 322px at 100% and
    -- 100 loyalty, so it says "share").
    local share = math.floor(IC.share(faction, slug) + 0.5)
    local loyalty = house.loyalty or 0
    local base = (ICUI.baseline[faction] or {})[slug]
    local d_share = base and share - base.share or 0
    local d_loyalty = base and loyalty - base.loyalty or 0
    set_text(nums, string.format("%s share, %s loyalty",
        ICUI.moved(share .. "%", d_share), ICUI.moved(tostring(loyalty), d_loyalty)))
    local since = ""
    if d_share ~= 0 or d_loyalty ~= 0 then
        since = string.format("\n\nSince your turn began:\nShare: %s\nLoyalty: %s",
            d_share == 0 and "unchanged" or ICUI.delta(d_share) .. "%",
            d_loyalty == 0 and "unchanged" or ICUI.delta(d_loyalty))
    end
    if nums then
        pcall(function()
            local renown = ICUI.renown_line(faction, slug)
            nums:SetTooltipText(ICUI.loyalty_tip(faction, court, slug) .. since
                .. (renown ~= "" and ("\n\n" .. renown) or ""), "", true)
            nums:SetInteractive(true)
        end)
    end

    -- THE PARTY'S OWN TWO. Written to both cells every draw, because the card
    -- pool recycles and a party with one trait would otherwise inherit the
    -- second of whoever was drawn in this slot before it.
    local traits = IC.party_traits(faction, slug)
    for i, name in ipairs({"ic_party_t1", "ic_party_t2"}) do
        local c = comp(name, card)
        local trait = traits[i]
        set_text(c, ICUI.trait_line(trait and trait.name))
        if c then
            pcall(function()
                c:SetTooltipText(
                    trait and ICUI.trait_tip(trait, trait_n[trait.key]) or "",
                    "", true)
                c:SetInteractive(trait ~= nil)
            end)
        end
    end

    -- THE MOOD, AS A WORD AND NOTHING ELSE: this cell only reads, and the card
    -- itself is the control. RED when the word is a threat.
    local word = ICUI.card_mood(faction, house, slug)
    local state = comp("ic_party_state", card)
    set_text(state, ICUI.MOOD_RED[string.match(word, "^%a+")] and ICUI.red(word)
                    or word)
    if state then
        pcall(function()
            -- The tooltip carries the party's agenda first, if it has one, then
            -- what the countdown is protecting.
            local agenda = ICUI.agenda_tip(faction, slug)
            local tip = ICUI.secession_tip(faction, court, slug)
            state:SetTooltipText(agenda ~= "" and (agenda .. "\n\n" .. tip) or tip,
                                 "", true)
            state:SetInteractive(true)
        end)
    end

    -- WHICH WAY IT IS GOING, and the breakdown that says why - the same one the
    -- figure above carries, because it is the same sum.
    local net = IC.loyalty_net(IC.loyalty_terms(faction, slug))
    local trend = comp("ic_party_trend", card)
    set_text(trend, net == 0 and "Loyalty steady"
                    or string.format("Loyalty %s a turn", ICUI.signed(net)))
    if trend then
        pcall(function()
            trend:SetTooltipText(ICUI.loyalty_tip(faction, court, slug), "", true)
            trend:SetInteractive(true)
        end)
    end

    -- THE THREE COUNTS, each naming what it counts in its tooltip. Members are
    -- every character of the faction the model files under this party -
    -- IC.party_lords' second answer, the number a rising takes with it.
    local _lords, members = IC.party_lords(faction, slug)
    local offices = IC.offices_of_house(faction, slug)
    local govs = IC.provinces_of_house(faction, slug)
    local function count(n, one, many, none)
        if n == 0 then return none end
        return string.format("%d %s", n, n == 1 and one or many)
    end
    local seats = {}
    for i = 1, #offices do seats[i] = ICUI.office_name(offices[i]) end
    local lands = {}
    for i = 1, #govs do
        lands[i] = loc("provinces_onscreen_" .. govs[i], govs[i])
    end
    ICUI.set_count(card, "ic_party_members",
        count(members or 0, "member", "members", "No members"),
        "The lords and heroes of your faction who belong to this party.")
    ICUI.set_count(card, "ic_party_offices",
        count(#offices, "office", "offices", "No office"),
        #seats > 0 and ("Seats they hold: " .. table.concat(seats, ", ") .. ".")
        or "They hold no seat at court.")
    ICUI.set_count(card, "ic_party_govs",
        count(#govs, "governor", "governors", "No governor"),
        #lands > 0 and ("Provinces their men govern: "
                        .. table.concat(lands, ", ") .. ".")
        or "None of their men governs a province.")

    -- AND THE FRAME, on the chosen card only. Written to every card on every
    -- draw, because the pool recycles and a frame left on a slot would follow
    -- the slot to whichever party the next page put in it.
    pcall(function()
        card:SetImagePath(ICUI.sel == slug and ICUI.PARTY_SELECTED
                          or ICUI.MASK_NONE, ICUI.PARTY_SEL_INDEX)
    end)
end

-- THE WORDS A PLAYER HAS TO ACT ON, which the card draws red. Keyed by the
-- word's first run of letters, because SECEDES and SPLITS carry a count.
ICUI.MOOD_RED = {SECEDES = true, SPLITS = true, SPLINTERING = true,
                 PLOTTING = true, SCHEMING = true}

-- ONE COUNT CELL: the figure, and what it counts on hover.
function ICUI.set_count(card, name, text, tip)
    local c = comp(name, card)
    set_text(c, text)
    if c then
        pcall(function()
            c:SetTooltipText(tip, "", true)
            c:SetInteractive(true)
        end)
    end
end

-- HOW MANY OF THE NAMES TO PRINT before falling back to a count. Six fills
-- about three lines at the tooltip's width; a court can lose more than that in
-- one secession and naming all of them is a wall of text nobody reads.
ICUI.TIP_PROVINCES = 6

-- WHAT WALKING OUT WOULD ACTUALLY COST, asked before it happens.
--
-- The province NAMES come from provinces_onscreen_<key>, not from
-- region:province_name(), which CA documents as returning a KEY. Resolved here, at draw
-- time, and never from a turn handler.
function ICUI.secession_tip(faction, court, slug)
    if slug == IC.CROWN then
        -- YOUR OWN HOUSE TAKES NO LAND. IC.splinter moves weight and men and
        -- never touches a province, so a province count here would be a threat
        -- the model does not make.
        -- NO SHARE FIGURE, only the loyalty that opens a split: the new party
        -- is drawn at random and its trade's men go with it, so the share it
        -- takes is not known until it rises (splinter_weight is a weight, not a
        -- percent).
        return string.format("Your own party cannot secede.\nAt %d loyalty or below, "
            .. "part of it can split off as a new rival party.\nIt takes the men of "
            .. "its trade and their share of the court.",
            IC.TUNE.splinter_loyalty)
    end
    local doomed = IC.defecting_provinces(faction, slug) or {}
    local seats = IC.seats(faction) or {}
    if #doomed == 0 then
        return "If this party walks out it takes no province with it."
    end
    local names = {}
    for i = 1, math.min(#doomed, ICUI.TIP_PROVINCES) do
        names[i] = loc("provinces_onscreen_" .. doomed[i], doomed[i])
    end
    local more = ""
    if #doomed > ICUI.TIP_PROVINCES then
        more = string.format("\nAnd %d more.", #doomed - ICUI.TIP_PROVINCES)
    end
    -- IN THE ORDER THEY WOULD ACTUALLY BE TAKEN. defecting_provinces sorts its
    -- answer - what the party governs, then what has soured, then worst-first -
    -- so the first names printed are the ones most certainly gone, and the cap
    -- drops the least certain rather than an arbitrary slice.
    return string.format(
        "If this party walks out it takes %d of your %d provinces:\n%s%s",
        #doomed, #seats, table.concat(names, "\n"), more)
end

-- THE PARTY ACTION BAR: choose a party on its card, then act on it here.
-- Provoke and Purge (moves) and Secure Loyalty and Send a Gift (favours) all
-- answer "what do I do about THIS party", so they sit under the cards that
-- ask it.
--
-- THE LABELS AND HINTS ARE MEASURED BY tools/gen_ic_ui.py (check 20g2), which
-- reads them out of these two tables, and a Dwarf court's own two out of
-- ICUI.RACE_WORDS - keep them one string per line. Use a Secret reads the same
-- on both races, so it has no race word.
ICUI.ACT_KEYS = {"ic_act_provoke", "ic_act_gift", "ic_act_secure", "ic_act_purge",
                 "ic_act_secret"}
ICUI.ACT_LABEL = {
    ic_act_provoke = "Provoke",
    ic_act_gift = "Send a Gift",
    ic_act_secure = "Secure Loyalty",
    ic_act_purge = "Purge",
    ic_act_secret = "Use a Secret",
}
ICUI.ACT_HINT = {
    "Click a party to act on it.",
    "Click your party again to see its men.",
}
-- WHAT EACH BUTTON DOES. The two plots are aimed at the man who speaks for the
-- party - the one its card shows - and securing loyalty is a favour, paid for
-- out of the treasury rather than out of a courtier's influence. A secret is
-- neither: it is spent from a picker of its uses (act_check only says whether
-- the party holds one).
ICUI.ACT_MOVE = {
    ic_act_provoke = {plot = "provoke"},
    ic_act_gift = {favour = "gift"},
    ic_act_secure = {favour = "secure"},
    ic_act_purge = {plot = "purge"},
    ic_act_secret = {secret = true},
}

-- CAN THIS BUTTON ACT ON THAT PARTY? Asked of the model, never re-derived, and
-- asked about the PARTY only: who carries a plot out is the picker's question,
-- which it answers per man exactly as it always has. Returns may, a sentence
-- when it may not, and the plot's target cqi.
function ICUI.act_check(faction, key, slug)
    local move = ICUI.ACT_MOVE[key]
    local name = ICUI.house_name(slug, faction)
    if move.secret then
        -- HELD OR NOT, and nothing else: the uses a held secret has are the
        -- picker's question (IC.secret_uses), as who carries a plot out is the
        -- plot picker's.
        if (IC.court(faction).secrets or {})[slug] then return true end
        return false, ICUI.reason_text("no_secret")
    end
    if move.favour then
        local may, why, spare = IC.can_favour(faction, move.favour, slug)
        if may then return true end
        -- THE FLOOR OUTRANKS THE OATH. The model asks "already sworn?" first,
        -- and at zero loyalty "sworn for another 3 turns" is the promise the
        -- turn will not keep - so the refusal names the floor instead.
        if why == "sworn" and IC.at_breaking_point(faction, slug) then
            why, spare = "breaking", nil
        end
        return false, ICUI.reason_text(why, spare)
    end
    local target = IC.party_leader(faction, slug)
    if not target then
        return false, string.format("%s has no leader for this move "
                                    .. "to target.", name)
    end
    local may, why, left = IC.may_target(faction, move.plot, target)
    if not may then return false, ICUI.reason_text(why, left) end
    return true, nil, target
end

-- WHAT IS ALREADY TRUE OF THE OATH, before what can be bought. Secure
-- Loyalty's tooltip is where a player goes when a party is about to leave, so
-- it says it here.
--
-- THE FLOOR FIRST, because it outranks the oath in the model and a line that
-- said otherwise would sell a guarantee the turn does not honour.
-- IC.at_breaking_point, not a loyalty test written again: the countdown reads
-- that function and this has to read the same one. Nil when nothing is true
-- yet.
function ICUI.oath_status(faction, slug)
    local name = ICUI.house_name(slug)
    if IC.at_breaking_point(faction, slug) then
        return string.format("%s breaks with you next "
            .. "turn. Raise their loyalty to stop them. An oath will not hold.",
            name)
    end
    local sworn = IC.protected_for(faction, slug)
    if sworn > 0 then
        return string.format(ICUI.said("oath_sworn", "%s is sworn on the anvil: they cannot break with you "
            .. "for another %d turn%s."), name, sworn, sworn == 1 and "" or "s")
    end
    local house = IC.court(faction).houses[slug]
    if house and (house.clock or 0) > 0 then
        return string.format("%s breaks with you in %d turn%s.",
            name, house.clock, house.clock == 1 and "" or "s")
    end
    return nil
end

-- A MOVE OR A FAVOUR IN THIS COURT'S WORDS: IC.plot_text / IC.favour_text over
-- the model's row, so a Dwarf court reads its own names and every number stays
-- IC.PLOTS'. Every panel site that names a move reads it through these.
function ICUI.plot_of(plot_key, faction)
    local plot = IC.plot_by_key(plot_key)
    if not plot then return nil end
    local name, blurb, effect, effect_ns, icon = IC.plot_text(plot_key, faction or ICUI.player())
    return setmetatable({name = name, blurb = blurb, effect = effect,
                         effect_no_secession = effect_ns, icon = icon}, {__index = plot})
end

function ICUI.favour_of(key, faction)
    local favour = IC.favour_by_key(key)
    if not favour then return nil end
    local name, blurb = IC.favour_text(key, faction or ICUI.player())
    return setmetatable({name = name, blurb = blurb}, {__index = favour})
end

-- WHAT THE BUTTON WILL DO, on hover: the move's own effect line and price out
-- of the model's tables, and the refusal under them when there is one.
function ICUI.act_tip(faction, key, slug)
    local move = ICUI.ACT_MOVE[key]
    local name = ICUI.house_name(slug, faction)
    local lines = {}
    if move.secret then
        lines[1] = string.format("%s: %s", ICUI.ACT_LABEL[key], name)
        lines[2] = "Spend the secret you hold on this party.\nA secret can be used once."
    elseif move.favour then
        local favour = ICUI.favour_of(move.favour, faction)
        lines[1] = string.format("%s: %s", favour.name, name)
        lines[2] = string.format("Cost: %s gold", IC.favour_cost(move.favour, faction))
        lines[3] = favour.blurb
        if move.favour == "gift" then
            -- WHAT IT BUYS, off the model's own number, and their loyalty
            -- now, so the player can see how far +2 goes before paying for it.
            -- NO MORE THAN FITS: loyalty stops at 100.
            local house = IC.court(faction).houses[slug]
            local now = house and house.loyalty or 0
            lines[#lines + 1] = string.format("+%d loyalty (now %d).",
                math.max(0, math.min(IC.TUNE.favour_gift_loyalty, 100 - now)), now)
        else
            -- THE PROMISE ONLY WHERE IT HOLDS. At the floor no oath keeps a
            -- party, and a party already sworn is not sworn twice, so in both
            -- cases the line says what is TRUE instead - see oath_status.
            local status = ICUI.oath_status(faction, slug)
            if not IC.at_breaking_point(faction, slug)
                    and IC.protected_for(faction, slug) == 0 then
                lines[#lines + 1] = string.format("Any countdown stops and they will not "
                    .. "break with you for %d turns.", IC.TUNE.favour_secure_turns)
            end
            if status then lines[#lines + 1] = status end
        end
    else
        local plot = ICUI.plot_of(move.plot, faction)
        local leader = IC.party_leader(faction, slug)
        local man = leader and IC.character_by_cqi(faction, leader) or nil
        lines[1] = string.format("%s: %s", plot.name, name)
        lines[2] = IC.TUNE.secession == false and plot.effect_no_secession
                   or ICUI.plot_effect(plot, faction)
        lines[3] = string.format("Cost: %d influence from the man you send",
            IC.plot_cost(move.plot, faction))
        lines[4] = string.format("Target: %s, who speaks for them",
            man and ICUI.character_name(man) or "their leader")
    end
    local may, why = ICUI.act_check(faction, key, slug)
    if not may then lines[#lines + 1] = "\n" .. ICUI.red(why) end
    return ICUI.units(table.concat(lines, "\n"))
end

-- THE BAR ITSELF. Five buttons for a chosen rival; one line of help for no
-- choice or for your own house, which none of the five can touch. A refused
-- action is drawn red and still answers a click - with the reason - because a
-- button that does nothing and says nothing reads as broken.
function ICUI.draw_actions(panel, faction, court, px, py)
    local slug = ICUI.sel
    -- A BOOLEAN, NEVER NIL. `slug and ...` is nil when nothing is chosen, and
    -- c:SetVisible(nil) broke the game's string library on the spot - every
    -- component lookup after it failed, CA's own included, and the panel could
    -- not be closed (proven live). `slug ~= nil` starts the chain
    -- with a boolean, so every value it can produce is one.
    local rival = slug ~= nil and slug ~= IC.CROWN and court.houses[slug] ~= nil
    -- CENTRED UNDER THE GRID, which scrolls rather than pages.
    local keys = {"ic_act_hint"}
    for _, key in ipairs(ICUI.ACT_KEYS) do keys[#keys + 1] = key end
    for _, key in ipairs(keys) do
        local c = comp(key, panel)
        local home = ICUI.PANEL_XY[key]
        if c and home then
            c:MoveTo(px + home[1], py + home[2])
            ICUI.resize(c, home[3], home[4])
        end
    end
    for _, key in ipairs(ICUI.ACT_KEYS) do
        local c = comp(key, panel)
        if c then
            if rival then
                local may = ICUI.act_check(faction, key, slug)
                local label = ICUI.said(key, ICUI.ACT_LABEL[key])
                set_text(c, may and label or ICUI.red(label))
                pcall(function()
                    c:SetTooltipText(ICUI.act_tip(faction, key, slug), "", true)
                end)
            end
            c:SetVisible(rival)
        end
    end
    local hint = comp("ic_act_hint", panel)
    set_text(hint, slug == IC.CROWN and ICUI.ACT_HINT[2] or ICUI.ACT_HINT[1])
    if hint then hint:SetVisible(not rival) end
end

-- THE FILL BUTTON: every empty seat that has a man for it, by IC.fill_plan -
-- the rule the AI fills its own court by. The tooltip is the plan itself, so
-- the click does exactly what the hover said. Red when there is nothing to do,
-- and a click then says why rather than nothing.
ICUI.FILL_LABEL = "Fill Empty Seats"

function ICUI.fill_tip(faction, plan)
    local lines = {"Fill each empty seat with the eligible man who has the most influence:"}
    for i = 1, #plan do
        local man = IC.character_by_cqi(faction, plan[i].cqi)
        local slug = man and IC.house_of_character(man, faction) or nil
        lines[#lines + 1] = string.format("%s: %s, %s", ICUI.office_name(plan[i].slug),
            man and ICUI.character_name(man) or "?",
            slug and ICUI.house_name(slug, faction) or "no party")
    end
    if #plan == 0 then lines[#lines + 1] = ICUI.red(ICUI.reason_text("no fill")) end
    lines[#lines + 1] = "\nA claimed seat goes to its party's own men while that "
        .. "party sits at court.\nFill a seat by hand to choose anyone."
    return table.concat(lines, "\n")
end

function ICUI.draw_fill(panel, faction)
    local button = comp("ic_fill", panel)
    if not button then return end
    local plan = IC.fill_plan(faction)
    set_text(button, #plan > 0 and ICUI.FILL_LABEL or ICUI.red(ICUI.FILL_LABEL))
    pcall(function() button:SetTooltipText(ICUI.fill_tip(faction, plan), "", true) end)
end

function ICUI.on_fill_click()
    local faction = ICUI.player()
    if not faction or ICUI.pick then return false end
    if #IC.fill_plan(faction) == 0 then
        ICUI.notice = ICUI.reason_text("no fill")
        ICUI.play(ICUI.SOUNDS.refused)
        ICUI.refresh()
        return false
    end
    -- SENT, NOT CALLED; the answer is ICUI.ANSWERS.fill.
    local sent = ICUI.send(faction, "fill", "")
    ICUI.refresh()
    return sent
end

-- THE GOVERNMENT, in words. Loc first, as the panel always reads it; never from
-- a turn handler.
function ICUI.gov_name(slug)
    return loc(IC.key("doctrine_name", tostring(slug), ICUI.player()), tostring(slug))
end
function ICUI.gov_rule(slug)
    return loc(IC.key("doctrine_rule", tostring(slug), ICUI.player()), "")
end

-- ITS RULE, ITS EFFECT, AND WHERE THE COURT IS HEADING.
function ICUI.gov_icon(slug)
    local R = ICUI.race()
    local g = R.GOVS[slug]
    return g and g.icon and ("ui/campaign ui/effect_bundles/" .. g.icon) or ICUI.BAND_ICON
end

function ICUI.gov_fx(slug)
    return loc("derpy_ic_effects_" .. IC.gov_bundle(slug, ICUI.player()), "")
end

-- A CARD'S EFFECTS LINE AS A TOOLTIP LISTS IT: one effect a line. The line is
-- comma-separated, the way ICUI.law_short reads it.
function ICUI.fx_tip(text)
    return (string.gsub(text or "", ",%s*", "\n"))
end

-- ONE SENTENCE A LINE, for a rule written as running text for a card.
function ICUI.sentences(text)
    return (string.gsub(text or "", "%. (%u)", ".\n%1"))
end

-- THE LAWS TAB. The board, or the vote on ICUI.law_cat. Loc read at draw time
-- only, never from a turn handler.
ICUI.LAW_LEVEL = {"slightly pushes", "strongly pushes", "fully pushes"}
ICUI.law_cat = nil      -- the category whose vote is on screen; nil is the board

function ICUI.law_at(i)
    local R = ICUI.race()
    local cat = R.LAW_ORDER[math.floor((i - 1) / 5) + 1]
    return cat, cat and R.LAWS[cat].order[(i - 1) % 5 + 1] or nil
end

-- THE SCREEN, and a vote that has ended since the screen opened goes back to
-- the board.
function ICUI.law_screen(faction)
    if ICUI.law_cat and not IC.law_vote_of(faction, ICUI.law_cat) then ICUI.law_cat = nil end
    return ICUI.law_cat and "vote" or "board"
end

ICUI.law_sel = nil      -- {category, option}: the card the pane shows
ICUI.law_btn = nil      -- what the pane's button does, set by its draw
-- WHAT A PARTY WILL DO, in as few words as say why: a pane line is the
-- party's crest and longest rolled name before this, in a 552px cell (20k).
-- Keyed "side|why" off IC.law_line; a stance the model gives implies its side.
ICUI.LAW_VERDICT = {
    ["aye|crown"] = "aye", ["nay|crown"] = "nay", ["abstain|crown"] = "abstains",
    ["aye|for"] = "for it", ["nay|against"] = "against it",
    ["aye|loyal"] = "aye, loyal", ["nay|loyal"] = "nay, loyal",
    ["aye|disloyal"] = "aye, disloyal", ["nay|disloyal"] = "nay, disloyal",
    ["abstain|torn"] = "undecided", ["abstain|no_stance"] = "abstains",
    -- A WAR VOTE'S PARTY ON ITS WAR LINE, keyed by the fact behind it (IC.war_facts).
    -- Drawn in its block on the vote screen and measured there (20k), never on the
    -- board's pane, which shows laws only.
    ["aye|trade"] = "for it: they trade with you", ["nay|trade"] = "against: they trade with you",
    ["aye|near"] = "for it: they border you", ["nay|near"] = "against: they border you",
    ["aye|weak"] = "for it: they have fewer armies", ["nay|weak"] = "against: they have fewer armies",
    ["aye|strong"] = "for it: they have more armies", ["nay|strong"] = "against: they have more armies",
    ["aye|kin"] = "for it: they are kin", ["nay|kin"] = "against: they are kin",
    ["aye|foe"] = "for it: an old foe", ["nay|foe"] = "against: an old foe",
    ["aye|book"] = "for it: in the Book of Grudges", ["nay|book"] = "against: in the Book of Grudges",
}
-- THE SEVEN FACTS, so a war block knows a fact's verdict from a loyalty one.
ICUI.WAR_FACTS = {trade = true, near = true, weak = true, strong = true, kin = true, foe = true, book = true}

-- ONE PICTURE INTO SLOT 0, at the size layout() already gave the cell.
local function law_pic(parent, name, path)
    local c = comp(name, parent)
    if not c then return end
    pcall(function() c:SetImagePath(path, 0) end)
    c:SetVisible(true)
end

function ICUI.law_cat_name(category)
    return loc(IC.key("law_cat", tostring(category), ICUI.player()), tostring(category))
end

-- THE PANEL'S PICTURES. A bundle's icon is CA's 24px effect-bundle art, right
-- for the Faction Effects panel and soft at the 36-88px the board draws; these
-- are CA's own 72px Chaos Dwarf technology paintings, one per law and per
-- category.
ICUI.LAW_ART_DIR = "ui/campaign ui/technologies/wh3_dlc23_tech_chd_"
ICUI.LAW_ART = {
    ["labour.measure"] = "industry_1",
    ["labour.lash"] = "industry_3", ["labour.kept"] = "industry_10",
    ["labour.quota"] = "industry_11", ["labour.ash"] = "military_5",
    ["tribute.tithe"] = "military_18",
    ["tribute.roads"] = "industry_16", ["tribute.tariff"] = "industry_4",
    ["tribute.mines"] = "industry_2", ["tribute.charter"] = "industry_24",
    ["worship.rites"] = "sorcery_6",
    ["worship.fires"] = "military_28", ["worship.seats"] = "industry_20",
    ["worship.lore"] = "sorcery_16", ["worship.licence"] = "sorcery_17",
    ["war.levy"] = "military_15",
    ["war.hellforge"] = "military_29", ["war.legions"] = "military_27",
    ["war.grudge"] = "military_23", ["war.gunnery"] = "military_4",
}

-- A GOVERNMENT'S CARD PICTURE, out of the same 72px folder: its faction
-- bundle's own icon is 24px and blurs at the card's 112.
ICUI.GOV_ART = {conclave = "sorcery_1", priest = "sorcery_15", forge = "industry_15",
                legion = "military_24", chain = "industry_19", convoy = "industry_13"}
-- SHIPPED UPSCALED: tools/gen_ic_ui.py writes each GOV_ART picture at 224px to
-- this file, since the engine's own scaling of a 72px texture to the card's 112
-- is soft. GOV_ART stays the source's name.
ICUI.GOV_ART_FILE = "ui/derpy_ic/gov_%s.png"
-- A RACE WITH art.gov_art has its own pictures, baked with its suffix.
function ICUI.gov_art(slug)
    local own = (ICUI.ART or {}).gov_art
    if (own or ICUI.GOV_ART)[tostring(slug)] then
        return string.format(ICUI.GOV_ART_FILE, tostring(slug) .. (own and ICUI.SUFFIX or ""))
    end
    return ICUI.gov_icon(slug)
end

function ICUI.law_icon(category, option)
    local R = ICUI.race()
    -- A RACE WITH art.law_art paints its own cards from its art.tech_dir.
    local own = (ICUI.ART or {}).law_art
    local art = (own or ICUI.LAW_ART)[tostring(category) .. "." .. tostring(option)]
    if art then return (own and ICUI.ART.tech_dir or ICUI.LAW_ART_DIR) .. art .. ".png" end
    local o = IC.law_opt(category, option, ICUI.player())
    return "ui/campaign ui/effect_bundles/" .. (o and o.icon or R.LAWS[category].icon)
end

-- THE CARD'S SHORT LINES, the bundle's own derpy_ic_effects_ line split at its
-- commas. A start law has none, and its card says so.
function ICUI.law_short(category, option)
    local out = {}
    local text = loc("derpy_ic_effects_" .. IC.law_bundle(category, option, ICUI.player()), "")
    for piece in string.gmatch(text, "([^,]+)") do
        out[#out + 1] = (string.gsub(piece, "^%s+", ""))
    end
    return out
end

function ICUI.pct(n, all)
    if not all or all <= 0 then return 0 end
    return math.floor(n * 100 / all + 0.5)
end

function ICUI.vote_pcts(aye, nay, all)
    local pa = ICUI.pct(aye, all)
    local pn = math.min(ICUI.pct(nay, all), 100 - pa)
    local pb = (all and all > 0) and math.max(0, 100 - pa - pn) or 0
    return pa, pn, pb
end

-- THE BOARD OPENS on the first law not in force in the first category with no
-- open vote, or on the first card.
function ICUI.law_default(faction)
    local R = IC.R(faction)
    for _, cat in ipairs(R.LAW_ORDER) do
        if not IC.law_vote_of(faction, cat) then
            for _, opt in ipairs(R.LAWS[cat].order) do
                if opt ~= IC.law_in_force(faction, cat) then return {cat, opt} end
            end
        end
    end
    return {R.LAW_ORDER[1], R.LAWS[R.LAW_ORDER[1]].order[1]}
end

function ICUI.law_refusal(why, n)
    if why == "law_purse" then return "Short " .. tostring(n or 0) end
    if why == "law_same" then return "In force" end
    if why == "law_open" then return "Vote open" end
    if why == "law_abstain" then return "Take a side" end
    if why == "laws_off" then return "Laws are off" end
    return "Not now"
end

function ICUI.law_foot(faction, cat, opt, vote)
    if IC.law_in_force(faction, cat) == opt then return "In force" end
    if vote and vote.option == opt then
        local left = math.max(0, vote.ends - cm:model():turn_number())
        return string.format("Vote open: %d turn%s", left, left == 1 and "" or "s")
    end
    local o = IC.law_opt(cat, opt, faction)
    if not o.pro then return "The old way" end
    return string.format("For [[img:%s]][[/img]]   Against [[img:%s]][[/img]]", ICUI.law_crest(faction, o.pro[1]), ICUI.law_crest(faction, o.con[1]))
end

-- A PARTY NOT AT COURT WEARS ITS GREY SIGIL: it has no vote here, and its
-- colours read as if it had. gen_ic_ui writes the pictures.
ICUI.ABSENT_SIGIL = "ui/derpy_ic/party_sigil_%s_absent.png"
function ICUI.law_crest(faction, slug)
    if IC.court(faction).houses[slug] then return ICUI.crest(slug) end
    return string.format(ICUI.ABSENT_SIGIL, slug)
end

function ICUI.law_parties(faction, slugs)
    local out = {}
    for _, slug in ipairs(slugs or {}) do
        local name = ICUI.house_name(slug, faction)
        if not IC.court(faction).houses[slug] then name = name .. " (absent)" end
        out[#out + 1] = string.format("[[img:%s]][[/img]]%s", ICUI.law_crest(faction, slug), name)
    end
    return #out > 0 and table.concat(out, "   ") or "Nobody"
end

-- ONE LINE PER PARTY at court: how it would vote on `vote` and why.
function ICUI.law_party_lines(faction, cat, vote)
    local out = {}
    for _, slug in ipairs(IC.present_houses(faction)) do
        local side, why = IC.law_line(faction, vote, cat, slug)
        local verdict = ICUI.LAW_VERDICT[(side or "abstain") .. "|" .. tostring(why)] or (side or "abstains")
        out[#out + 1] = string.format("[[img:%s]][[/img]]%s: %s", ICUI.crest(slug), ICUI.house_name(slug, faction), verdict)
    end
    if #out > ICUI.LAW_LINES then
        local extra = #out - ICUI.LAW_LINES + 1
        for k = #out, ICUI.LAW_LINES, -1 do out[k] = nil end
        out[ICUI.LAW_LINES] = string.format("and %d more parties", extra)
    end
    return out
end

-- THE PROJECTION AS A BAR, the vote bar's idiom: aye from the left, nay from
-- the right, each as wide as its share; the grey ground between is what would
-- abstain. A side with no share is hidden.
function ICUI.draw_law_pbar(panel, p, all)
    local bar = comp("ic_law_p_bar", panel)
    if not bar then return end
    local bx, by = bar:Position()
    local bw, bh = bar:Dimensions()
    for _, side in ipairs({"aye", "nay"}) do
        local seg = comp("ic_law_p_bar" .. side, panel)
        local w = all > 0 and math.floor(bw * p[side] / all) or 0
        show(seg, w > 0)
        if seg and w > 0 then
            seg:MoveTo(side == "aye" and bx or bx + bw - w, by)
            ICUI.resize(seg, w, bh)
        end
    end
end

function ICUI.draw_law_pane(panel, faction, cat, opt)
    law_pic(panel, "ic_law_p_icon", ICUI.law_icon(cat, opt))
    set_text(comp("ic_law_p_name", panel), ICUI.law_name(cat, opt))
    set_text(comp("ic_law_p_sub", panel), string.format("In force: %s.",
        ICUI.law_name(cat, IC.law_in_force(faction, cat))))
    set_text(comp("ic_law_p_fxh", panel), "Effects")
    -- TWO ROWS AN EFFECT: CA's own wording runs past the pane's width.
    for k = 1, 3 do
        local line = loc(IC.key("law_fx" .. k, cat .. "_" .. opt, faction), "")
        if k == 1 and line == "" then line = "None. This is the old way." end
        ICUI.fit_lines({comp("ic_law_p_fx" .. (2 * k - 1), panel), comp("ic_law_p_fx" .. (2 * k), panel)}, line)
    end
    local o = IC.law_opt(cat, opt, faction)
    set_text(comp("ic_law_p_forh", panel), "Favoured by")
    set_text(comp("ic_law_p_for", panel), ICUI.law_parties(faction, o.pro))
    set_text(comp("ic_law_p_conh", panel), "Opposed by")
    set_text(comp("ic_law_p_con", panel), ICUI.law_parties(faction, o.con))
    local p = IC.law_project(faction, cat, opt)
    local all = p.aye + p.nay + p.abstain
    set_text(comp("ic_law_p_nowh", panel), "If it went to the court now")
    set_text(comp("ic_law_p_now", panel), all > 0
        and string.format("Aye %d%%; Nay %d%%; %d%% would abstain",
            ICUI.vote_pcts(p.aye, p.nay, all))
        or "Nobody at court has influence to vote.")
    ICUI.draw_law_pbar(panel, p, all)
    local lines = ICUI.law_party_lines(faction, cat, {option = opt, stance = "aye", won = {}, push = {}})
    for k = 1, ICUI.LAW_LINES do set_text(comp("ic_law_p_line" .. k, panel), lines[k] or "") end
    local btn = comp("ic_law_p_btn", panel)
    local vote = IC.law_vote_of(faction, cat)
    if vote then
        set_text(comp("ic_law_p_price", panel), string.format("Vote open: %s.",
            ICUI.law_name(cat, vote.option)))
        set_text(btn, "Go to the vote")
        ICUI.law_btn = {kind = "vote", category = cat}
    else
        local ok, why, n = IC.law_can_propose(faction, cat, opt)
        set_text(comp("ic_law_p_price", panel), string.format("Proposing costs [[img:%s]][[/img]]%d of your men's influence.", ICUI.COST_ICON, IC.TUNE.law_propose_cost))
        set_text(btn, ok and "Propose" or ICUI.red(ICUI.law_refusal(why, n)))
        ICUI.law_btn = ok and {kind = "propose", category = cat, option = opt} or nil
    end
end

-- EVERY GOVERNMENT BUT THE ONE YOU HAVE, each with whether the court may take
-- it, why not, its effect, and who it pleases and angers in THIS court: the
-- current government's parties lose, the new one's gain, and a party not seated
-- is nobody to please.
function ICUI.gov_choices(faction)
    local R = IC.R(faction)
    local court, out = IC.court(faction), {}
    for _, g in ipairs(R.GOV_ORDER) do
        if g ~= court.gov then
            local may, why, n = IC.can_force_gov(faction, g)
            local hit = {}
            for _, p in ipairs(R.GOVS[court.gov] and R.GOVS[court.gov].parties or {}) do
                if court.houses[p] then hit[#hit + 1] = {p, IC.TUNE.gov_force_loss} end
            end
            for _, p in ipairs(R.GOVS[g].parties) do
                if court.houses[p] then hit[#hit + 1] = {p, IC.TUNE.gov_force_gain} end
            end
            out[#out + 1] = {slug = g, may = may, why = why, n = n, hit = hit, fx = ICUI.gov_fx(g)}
        end
    end
    return out
end

-- THE FIVE CARDS, in place of the picker's list.
ICUI.gc_slugs, ICUI.gc_may = {}, {}
function ICUI.draw_gov_cards(panel, faction)
    local court = IC.court(faction)
    local now = "NOW: " .. string.upper(ICUI.gov_name(court.gov))
    set_text(comp("ic_gc_now", panel), now)
    ICUI.fit_plate(comp("ic_gc_now", panel), "ic_gc_now", now, ICUI.HEADING_CAP, false)
    set_text(comp("ic_gc_nowrule", panel), ICUI.gov_rule(court.gov) .. "  " .. ICUI.gov_fx(court.gov))
    ICUI.gc_slugs, ICUI.gc_may = {}, {}
    local choices = ICUI.gov_choices(faction)
    for i = 1, ICUI.GOV_CARDS do
        local g = choices[i]
        local function cell(k) return comp(string.format("ic_gc_%s_%d", k, i), panel) end
        if g then
            ICUI.gc_slugs[i], ICUI.gc_may[i] = g.slug, g.may and true or false
            law_pic(panel, "ic_gc_icon_" .. i, ICUI.gov_art(g.slug))
            ICUI.fit_two(cell("name"), cell("name2"), ICUI.gov_name(g.slug))
            set_text(cell("ruleh"), "Its rule")
            local rule = {}
            for k = 1, ICUI.GC_RULE_LINES do
                rule[k] = comp(string.format("ic_gc_rule_%d_%d", i, k), panel)
            end
            ICUI.fit_lines(rule, ICUI.gov_rule(g.slug))
            set_text(cell("fxh"), "Effect")
            set_text(cell("fx"), g.fx ~= "" and g.fx or "None")
            set_text(cell("loyh"), "Loyalty")
            for k = 1, ICUI.GC_LOY_LINES do
                local h, c = g.hit[k], comp(string.format("ic_gc_loy_%d_%d", i, k), panel)
                if h then
                    -- THE NUMBER FIRST, THE NAME LAST AND CUT: a confederate party
                    -- wears a faction's name, the game's loc and any length, and the
                    -- longest rolled one runs off the card uncut (check 20k).
                    -- The crest is a line box square, so the room loses the height.
                    local name, head = ICUI.house_name(h[1], faction), string.format("%+d  ", h[2])
                    local room, lh = 0, 0
                    pcall(function() room, lh = c:Dimensions() end)
                    pcall(function() room = room - c:TextDimensionsForText(head) - lh end)
                    set_text(c, head .. string.format("[[img:%s]][[/img]]", ICUI.crest(h[1]))
                        .. ICUI.cut_text(c, name, room))
                    pcall(function() c:SetTooltipText(name, "", true) end)
                else
                    set_text(c, k == 1 and "Nobody at court" or "")
                end
            end
            local btn = cell("btn")
            if g.may then
                set_text(btn, string.format("Choose  [[img:%s]][[/img]]%d", ICUI.COST_ICON, IC.TUNE.gov_force_cost))
            else
                set_text(btn, ICUI.red(ICUI.mission_refusal(g.why, g.n)))
            end
            local tip = g.may and ICUI.fx_tip(g.fx)
                        or (ICUI.red(ICUI.reason_text(g.why, g.n)) .. "\n\n" .. ICUI.fx_tip(g.fx))
            pcall(function() btn:SetTooltipText(tip, "", true) end)
        end
    end
end

function ICUI.draw_law_board(panel, faction)
    local R = IC.R(faction)
    -- THE LISTS' ROWS ARE NOT THIS PAGE'S: hidden, and the pager with them.
    ICUI.fill_rows(panel, {}, "laws")
    local sel = ICUI.law_sel
    if not sel or not IC.law_opt(sel[1], sel[2], faction) then sel = ICUI.law_default(faction) end
    ICUI.law_sel = sel
    -- THE CATEGORY TITLES, on the heading plate and sized to their words.
    for i, cat in ipairs(R.LAW_ORDER) do
        local key, words = "ic_law_head_" .. i, string.upper(ICUI.law_cat_name(cat))
        set_text(comp(key, panel), words)
        ICUI.fit_plate(comp(key, panel), key, words, ICUI.HEADING_CAP, false)
    end
    for i = 1, #ICUI.LAW_XY do
        local card = comp(ICUI.LAW .. "_" .. i, panel)
        local cat, opt = ICUI.law_at(i)
        if card and cat then
            local vote = IC.law_vote_of(faction, cat)
            ICUI.fit_two(comp("ic_law_name", card), comp("ic_law_name2", card), ICUI.law_name(cat, opt))
            law_pic(card, "ic_law_icon", ICUI.law_icon(cat, opt))
            local fx = ICUI.law_short(cat, opt)
            if #fx == 0 then fx = {"No effects"} end
            for k = 1, 3 do set_text(comp("ic_law_fx" .. k, card), fx[k] or "") end
            set_text(comp("ic_law_foot", card), ICUI.law_foot(faction, cat, opt, vote))
            show(comp("ic_law_mark", card), vote ~= nil and vote.option == opt)
            -- THE RACE'S MARK: the law card file is shared, and built with the heat glow.
            if (ICUI.ART or {}).mark then
                pcall(function() comp("ic_law_mark", card):SetImagePath(ICUI.ART.mark, 0) end)
            end
            local chosen = sel[1] == cat and sel[2] == opt
            local force = IC.law_in_force(faction, cat) == opt
            pcall(function()
                card:SetImagePath(chosen and ICUI.law_glow() or ICUI.MASK_NONE, ICUI.LAW_GLOW_INDEX)
                card:SetImagePath(force and ICUI.PARTY_SELECTED or ICUI.MASK_NONE, ICUI.LAW_SEL_INDEX)
            end)
        end
    end
    ICUI.draw_law_pane(panel, faction, sel[1], sel[2])
    return ""
end

-- THE VOTE SCREEN.
ICUI.lb_men = {}        -- [block][k] = the cqi its Win button buys, set by its draw
ICUI.LAW_STANCES = {"aye", "nay", "abstain"}
ICUI.LAW_STANCE_BTN = {"Support", "Oppose", "Abstain"}
ICUI.LAW_LEVEL_BTN = {"Push a little", "Push hard", "Push fully"}

-- LIT LIKE A TAB, with the tab's own two plates (as draw_help lights a topic).
local function law_light(c, lit, text)
    ICUI.light_plate(c, lit, text)
end

-- EACH SIDE'S PARTIES as blocks, heaviest first. A party's won men are a group
-- of their own on the side they were won to.
function ICUI.law_groups(t)
    local by, out = {}, {aye = {}, nay = {}, abstain = {}}
    for _, m in ipairs(t.men) do
        local side = m.side or "abstain"
        local key = m.party .. "|" .. side .. "|" .. (m.why == "won" and "won" or "")
        local g = by[key]
        if not g then
            g = {party = m.party, side = side, w = 0, n = 0, won = m.why == "won", men = {},
                 level = m.level or 0, why = m.why}
            by[key] = g
            out[side][#out[side] + 1] = g
        end
        g.w, g.n = g.w + m.w, g.n + m.n
        g.men[#g.men + 1] = m
    end
    for _, list in pairs(out) do
        table.sort(list, function(a, b)
            if a.w ~= b.w then return a.w > b.w end
            if a.party ~= b.party then return a.party < b.party end
            return not a.won and b.won
        end)
        for _, g in ipairs(list) do
            table.sort(g.men, function(a, b)
                if a.n ~= b.n then return a.n > b.n end
                return a.cqi < b.cqi
            end)
        end
    end
    return out
end

local function mult_text(level)
    local m = IC.law_mult(level)
    if m % 100 == 0 then return string.format("x%d", m / 100) end
    return string.format("x%.1f", m / 100)
end

-- WHAT A BLOCK'S PARTY DOES, in words: for or against, and how hard. On a war
-- vote a party on its war line says the fact that put it there instead.
local function block_words(g, level, war)
    if g.won then return "Won over by you" end
    local fact = war and ICUI.WAR_FACTS[g.why or ""] and ICUI.LAW_VERDICT[g.side .. "|" .. g.why]
    if fact then
        fact = string.upper(string.sub(fact, 1, 1)) .. string.sub(fact, 2)
        return level > 0 and (fact .. "  " .. mult_text(level)) or fact
    end
    local what = g.side == "aye" and "enacting it" or "keeping the law in force"
    if war then what = g.side == "aye" and "declaring war" or "keeping the peace" end
    if level > 0 then
        local words = string.format("%s %s  %s", ICUI.LAW_LEVEL[level], what, mult_text(level))
        return string.upper(string.sub(words, 1, 1)) .. string.sub(words, 2)
    end
    return "Votes for " .. what
end

function ICUI.fill_law_block(block, faction, cat, vote, g, index)
    ICUI.lb_men[index] = {}
    ICUI.set_plate(block, "ic_lb_crest", g.party)
    ICUI.set_face(block, "ic_lb_crest", ICUI.crest(g.party))
    set_text(comp("ic_lb_name", block), ICUI.house_name(g.party, faction))
    -- THE PUSH IS WHAT HIS MEN WERE MULTIPLIED BY: a block of men whose culture
    -- votes against their party wears none, though the party pushed.
    local level = g.won and 0 or g.level
    set_text(comp("ic_lb_level", block), block_words(g, level, cat == IC.COUNCIL))
    -- THE PIPS WEAR THE PARTY'S OWN PLATE when lit, the grey one when not.
    for p = 1, 3 do
        local c = comp(string.format("ic_lb_pip_%d", p), block)
        if c then
            local path = ICUI.plate_path(p <= level and g.party or nil)
            pcall(function() c:SetImagePath(path, 0) end)
        end
    end
    set_text(comp("ic_lb_total", block), tostring(g.w))
    for k = 1, ICUI.LB_MEN do
        local m = g.men[k]
        show(comp("ic_lb_face_" .. k, block), m ~= nil)
        show(comp("ic_lb_man_" .. k, block), m ~= nil)
        local win, inf = comp("ic_lb_win_" .. k, block), comp("ic_lb_inf_" .. k, block)
        if m then
            local man = IC.character_by_cqi(faction, m.cqi)
            ICUI.set_plate(block, "ic_lb_face_" .. k, g.party)
            ICUI.set_face(block, "ic_lb_face_" .. k, ICUI.portrait_path(m.cqi))
            local name = man and ICUI.character_name(man) or ""
            name = string.match(name, "^(%S+)") or name
            set_text(comp("ic_lb_man_" .. k, block), name)
            -- HIS INFLUENCE, or the Win button that would buy it: one line.
            local price = IC.law_win_price(faction, cat, m.cqi)
            show(win, price ~= nil)
            show(inf, price == nil)
            set_text(inf, string.format("%d influence", m.n))
            if price then
                set_text(win, string.format("Win: [[img:%s]][[/img]]%d", ICUI.COST_ICON, price))
                ICUI.lb_men[index][k] = m.cqi
            end
        else
            show(win, false)
            show(inf, false)
        end
    end
    local more = #g.men - ICUI.LB_MEN
    set_text(comp("ic_lb_more", block), more > 0 and string.format("+%d more", more) or "")
end

-- THE SUPPORT BAR: aye parties from the left, nay from the right, each as wide
-- as its weighted vote; the grey ground between is the abstaining share.
ICUI.LV_LABEL_GAP = 24
function ICUI.draw_law_bar(panel, groups, t)
    local bar = comp("ic_lv_bar", panel)
    if not bar then return end
    local bx, by = bar:Position()
    local bw, bh = bar:Dimensions()
    local all = t.aye + t.nay + t.abstain
    local segs = {}
    for _, g in ipairs(groups.aye) do segs[#segs + 1] = {g.party, g.w, true} end
    for _, g in ipairs(groups.nay) do segs[#segs + 1] = {g.party, g.w, false} end
    local lx, rx = bx, bx + bw
    for i = 1, ICUI.LAW_SEGS do
        local seg, crest = comp("ic_lv_seg_" .. i, panel), comp("ic_lv_segc_" .. i, panel)
        local s = segs[i]
        local w = (s and all > 0) and math.floor(bw * s[2] / all) or 0
        show(seg, w > 0)
        show(crest, w > bh)
        if seg and w > 0 then
            local x = s[3] and lx or (rx - w)
            if s[3] then lx = lx + w else rx = rx - w end
            seg:MoveTo(x, by)
            ICUI.resize(seg, w, bh)
            pcall(function() seg:SetImagePath(ICUI.plate_path(s[1]), 0) end)
            if crest and w > bh then
                crest:MoveTo(x + math.floor((w - bh) / 2) + 2, by + 2)
                ICUI.set_crest(panel, "ic_lv_segc_" .. i, ICUI.crest(s[1]), bh - 4)
            end
        end
    end
    -- ABSTAINING OVER ITS OWN GAP, held clear of the aye label on the left and
    -- the nay label on the right, by the engine's measure.
    local pa, pn, pb = ICUI.vote_pcts(t.aye, t.nay, all)
    local said = {
        ic_lv_aye = string.format("Aye %d%%  (%d)", pa, t.aye),
        ic_lv_abs = string.format("Abstaining %d%%", pb),
        ic_lv_nay = string.format("Nay %d%%  (%d)", pn, t.nay),
    }
    for name, text in pairs(said) do set_text(comp(name, panel), text) end
    local abs = comp("ic_lv_abs", panel)
    if abs then
        local aw = abs:Dimensions()
        local function text_w(name)
            local c, got = comp(name, panel), 0
            if c then pcall(function() got = c:TextDimensionsForText(said[name]) end) end
            return got or 0
        end
        local tw = text_w("ic_lv_abs")
        local lo = bx + text_w("ic_lv_aye") + ICUI.LV_LABEL_GAP + math.floor(tw / 2)
        local hi = bx + bw - text_w("ic_lv_nay") - ICUI.LV_LABEL_GAP - math.ceil(tw / 2)
        local mid = math.max(lo, math.min(hi, math.floor((lx + rx) / 2)))
        local _, ay = abs:Position()
        abs:MoveTo(mid - math.floor(aw / 2), ay)
    end
end

-- A WAR VOTE (cat IC.COUNCIL) is drawn here too, its option the target faction:
-- it branches only at the lines that differ. It is opened from Petitions and
-- goes back there.
function ICUI.draw_law_vote(panel, faction, cat)
    ICUI.fill_rows(panel, {}, "laws")
    -- THE WAR VOTE'S TWO GOLD OVERRULES, over_3 and over_4, are put away first:
    -- the refresh shows every ic_lv_ cell on a vote screen, and a law vote, a
    -- draw error or the return below must not leave them up and blank.
    for i = 3, 4 do show(comp("ic_lv_over_" .. i, panel), false) end
    local vote = IC.law_vote_of(faction, cat)
    if not vote then return "" end
    local war = cat == IC.COUNCIL
    local t = IC.law_tally(faction, cat, vote)
    local groups = ICUI.law_groups(t)
    local left = math.max(0, vote.ends - cm:model():turn_number())
    local old = not war and IC.law_in_force(faction, cat) or nil
    local n = IC.TUNE.war_prep_turns
    law_pic(panel, "ic_lv_icon", war and ICUI.war_icon(vote.option) or ICUI.law_icon(cat, vote.option))
    set_text(comp("ic_lv_name", panel), war and ICUI.war_title(vote.option) or ICUI.law_name(cat, vote.option))
    set_text(comp("ic_lv_fx", panel), war and string.format("Declared %d turn%s after it passes", n, n == 1 and "" or "s")
        or table.concat(ICUI.law_short(cat, vote.option), ", "))
    set_text(comp("ic_lv_by", panel), "Proposed by "
        .. (vote.proposer == IC.CROWN and "you" or ICUI.house_name(vote.proposer, faction)))
    set_text(comp("ic_lv_turns", panel), string.format("%d turn%s left", left, left == 1 and "" or "s"))
    set_text(comp("ic_lv_back", panel), war and "Back to petitions" or "Back to the laws")
    ICUI.draw_law_bar(panel, groups, t)
    ICUI.lb_men = {}
    local heads = war and {"Declare war", "Keep the peace"}
        or {"Enact " .. ICUI.law_name(cat, vote.option), "Keep " .. ICUI.law_name(cat, old)}
    local icons = war and {ICUI.war_icon(vote.option), IC.house_icon(IC.CROWN, faction)}
        or {ICUI.law_icon(cat, vote.option), ICUI.law_icon(cat, old)}
    for s = 1, 2 do
        local side = s == 1 and "aye" or "nay"
        local mine = vote.stance == side
        law_pic(panel, "ic_lv_sicon_" .. s, icons[s])
        set_text(comp("ic_lv_shead_" .. s, panel), heads[s])
        set_text(comp("ic_lv_stag_" .. s, panel), mine and "The Crown's side" or "")
        show(comp("ic_lv_screst_" .. s, panel), mine)
        if mine then
            ICUI.set_plate(panel, "ic_lv_screst_" .. s, IC.CROWN)
            ICUI.set_face(panel, "ic_lv_screst_" .. s, ICUI.crest(IC.CROWN))
        end
        local list = groups[side]
        for k = 1, ICUI.LB_PER_SIDE do
            local index = (s - 1) * ICUI.LB_PER_SIDE + k
            local block = comp(ICUI.LAWBLOCK .. "_" .. index, panel)
            show(block, list[k] ~= nil)
            if block and list[k] then ICUI.fill_law_block(block, faction, cat, vote, list[k], index) end
        end
        local rest, w = 0, 0
        for k = ICUI.LB_PER_SIDE + 1, #list do rest, w = rest + 1, w + list[k].w end
        set_text(comp("ic_lv_smore_" .. s, panel),
            rest > 0 and string.format("and %d more %s, %d influence", rest,
                                       rest == 1 and "party" or "parties", w) or "")
    end
    -- NAMED UP TO TWO, COUNTED PAST THAT: the Crown abstaining takes every
    -- party with no stake with it, and seven rolled names overrun the line.
    local abst, held = {}, 0
    for _, g in ipairs(groups.abstain) do
        abst[#abst + 1] = string.format("%s (%d)", ICUI.house_name(g.party, faction), g.n)
        held = held + g.n
    end
    local who = #abst > 2 and string.format("%d parties, %d influence", #abst, held)
        or table.concat(abst, ", ")
    -- WHY THEY ABSTAIN: with the Crown abstaining, a party with no stake follows
    -- it at any loyalty (IC.law_line); otherwise only a torn one sits out.
    local why = vote.stance == "abstain"
        and ". A party with no stake follows your side. You have not taken one."
        or (". A party with no stake votes with you only from "
            .. IC.TUNE.law_loyal_line .. " loyalty.")
    set_text(comp("ic_lv_abstain", panel), #abst > 0 and ("Abstaining: " .. who .. why)
        or "Nobody abstains.")
    set_text(comp("ic_lv_sideh", panel), "Your side")
    set_text(comp("ic_lv_supph", panel), "Your support")
    set_text(comp("ic_lv_overh", panel), "Decide it now")
    for i = 1, 3 do
        local b = comp("ic_lv_st_" .. i, panel)
        law_light(b, vote.stance == ICUI.LAW_STANCES[i], ICUI.LAW_STANCE_BTN[i])
    end
    local cur = (vote.push or {})[IC.CROWN] or 0
    for l = 1, 3 do
        local b = comp("ic_lv_lvl_" .. l, panel)
        local label
        if l <= cur then
            label = ICUI.LAW_LEVEL_BTN[l] .. " (paid)"
        else
            local ok = IC.law_can_push(faction, cat, l)
            label = string.format("%s [[img:%s]][[/img]]%d", ICUI.LAW_LEVEL_BTN[l], ICUI.COST_ICON, IC.law_push_price(vote, IC.CROWN, l))
            if not ok then label = ICUI.red(label) end
        end
        law_light(b, l <= cur, label)
    end
    local can = IC.crown_purse(faction) >= IC.TUNE.law_overrule_cost
    local rich = IC.treasury(faction) >= IC.TUNE.war_overrule_gold
    for i, word in ipairs({"Pass now", "Fail now"}) do
        local label = string.format("%s [[img:%s]][[/img]]%d", word, ICUI.COST_ICON, IC.TUNE.law_overrule_cost)
        set_text(comp("ic_lv_over_" .. i, panel), can and label or ICUI.red(label))
        -- AND A WAR VOTE'S FOR GOLD, out of the treasury, under each: "Pass" and
        -- "Fail", since "Pass now" with the gold price is 168px on a 167px button
        -- at 1600 (20k).
        if war then
            local b = comp("ic_lv_over_" .. (i + 2), panel)
            label = string.format("%s %s", i == 1 and "Pass" or "Fail", ICUI.gold(IC.TUNE.war_overrule_gold))
            set_text(b, rich and label or ICUI.red(label))
            show(b, true)
        end
    end
    return ""
end

function ICUI.draw_laws(panel, faction)
    if ICUI.law_screen(faction) == "vote" then
        return ICUI.draw_law_vote(panel, faction, ICUI.law_cat)
    end
    return ICUI.draw_law_board(panel, faction)
end

function ICUI.law_name(category, option)
    return loc(IC.key("law_name", tostring(category) .. "_" .. tostring(option), ICUI.player()), tostring(option))
end

-- A WAR VOTE'S NAME, its key council.<faction>.
function ICUI.war_title(target)
    return "War on " .. ICUI.war_target(target)
end

-- A WAR VOTE'S PICTURE: the target's own flag, else CA's declare-war icon (ui.pack).
-- Never IC.house_icon's fallback, the court's Crown sigil, which is Keep the
-- peace's picture.
ICUI.WAR_ICON = "ui/campaign ui/diplomacy_icons/diplomatic_option_declare_war.png"
function ICUI.war_icon(target)
    local ok, p = pcall(function() return cm:get_faction(tostring(target)):flag_path() end)
    if not ok or type(p) ~= "string" or p == "" then return ICUI.WAR_ICON end
    return (string.gsub(p, "\\", "/")) .. "/mon_64.png"
end

function ICUI.law_title(key)
    local target = string.match(tostring(key), "^" .. IC.COUNCIL .. "%.(.+)$")
    if target then return ICUI.war_title(target) end
    local cat, opt = string.match(tostring(key), "^(%w+)%.(%w+)$")
    if not cat or not IC.law_opt(cat, opt, ICUI.player()) then return tostring(key) end
    return ICUI.law_name(cat, opt)
end

-- MOVING: pressure building toward the government the court still pulls to.
function ICUI.gov_moving(faction, court)
    local now = cm:model():turn_number()
    local want = IC.gov_pull(faction)
    return court.gov_toward ~= nil and (court.gov_pressure or 0) > 0 and not court.gov_ask
       and want == court.gov_toward and IC.gov_drift_on(faction)
       and now >= (court.gov_cool or 0)
end

-- WHAT MOVES THE COURT: each party here with its deed and renown, then the
-- absent ones waiting. house_name gives an absent party its generic name.
function ICUI.deeds_tip(faction, court)
    local R = IC.R(faction)
    if not IC.deeds_on(faction) then return nil end
    local here, away = {}, {}
    for _, p in ipairs(R.PARTIES) do
        local text, n = ICUI.deed_text(p, faction), IC.renown(faction, p)
        if text and court.houses[p] then
            here[#here + 1] = string.format("%s: %s (renown %d)",
                                            ICUI.house_name(p, faction), text, n)
        elseif text and n > 0 then
            local name = ICUI.house_name(p, faction)
            if not IC.deed_room(faction) then
                away[#away + 1] = string.format("%s waits: your court is full.", name)
            elseif n >= IC.TUNE.renown_join_line then
                away[#away + 1] = string.format("%s joins with the next lord you recruit.", name)
            else
                away[#away + 1] = string.format("%s would come at %d renown (now %d).",
                                                name, IC.TUNE.renown_join_line, n)
            end
        end
    end
    local out = {"What moves your court:"}
    for _, l in ipairs(here) do out[#out + 1] = l end
    for _, l in ipairs(away) do out[#out + 1] = l end
    return table.concat(out, "\n")
end

function ICUI.renown_line(faction, slug)
    local n = IC.renown(faction, slug)
    if n <= 0 then return "" end
    return string.format("Renown from your deeds: %d. It fades each turn.", n)
end

function ICUI.gov_tip(faction, court)
    local lines = {"Government: " .. ICUI.gov_name(court.gov),
                   ICUI.sentences(ICUI.gov_rule(court.gov)), ICUI.fx_tip(ICUI.gov_fx(court.gov))}
    -- A COUNT ONLY WHILE THE COURT IS MOVING, in turns, not points: the
    -- Conclave's pull adds a point every gov_balance_turns.
    local now = cm:model():turn_number()
    if ICUI.gov_moving(faction, court) then
        local _, top = IC.gov_pull(faction)
        local per = top and 1 or IC.TUNE.gov_balance_turns
        local wait = math.max(0, IC.TUNE.gov_pressure_line - court.gov_pressure) * per
        lines[#lines + 1] = string.format("\nThe court leans toward %s.\nIf nothing "
            .. "changes, it asks for it in %d turn%s.", ICUI.gov_name(court.gov_toward),
            wait, wait == 1 and "" or "s")
    end
    local deeds = ICUI.deeds_tip(faction, court)
    if deeds then lines[#lines + 1] = "\n" .. deeds end
    local left = (court.gov_cool or 0) - now
    if left > 0 then
        lines[#lines + 1] = string.format("\nYou can change it again in %d turn%s.", left,
                                          left == 1 and "" or "s")
    end
    return table.concat(lines, "\n")
end

-- THE BOOK OF GRUDGES, a Dwarf court only: the top names cut to the line, each
-- with its points in the tooltip. A read: it never fills IC._book (multiplayer,
-- see IC.book_list).
ICUI.BOOK_LABEL = "The Book names: "
ICUI.BOOK_EMPTY = "The Book names no enemy yet."
ICUI.BOOK_REMEMBERED = "Remembered: "

-- WHO A TREATY WRONGS: IC.in_book reads the SAVED bands, and victories drain
-- the live points, so a faction beaten down below book_named (or off the line)
-- is still a grudge to treat with. Say so, and name every one.
function ICUI.book_tip(faction)
    local b = IC.TUNE.book_bands
    local tip = string.format("Their regard for you falls at %d, %d and %d grudge points, once at each.\n"
        .. "Peace, trade or an alliance with a faction the Book has ever named at %d or more "
        .. "is a grudge to %s and %s.\nIt stays one even after its points fall.",
        b[1], b[2], b[3], IC.TUNE.book_named,
        ICUI.house_name("legion", faction), ICUI.house_name("temple", faction))
    local known = {}
    for key in pairs((IC.state[faction] or {}).book or {}) do
        if IC.in_book(faction, key) then
            known[#known + 1] = loc("factions_screen_name_" .. key, key)
        end
    end
    if #known == 0 then return tip end
    table.sort(known)
    return tip .. "\n" .. ICUI.BOOK_REMEMBERED .. table.concat(known, ", ")
end

function ICUI.draw_book(panel, faction)
    local line = comp("ic_book", panel)
    local on = IC.race_key(faction) == "dwf"
    show(line, on)
    if not on then return end
    local names, tip = {}, {}
    for i, e in ipairs(IC.book_names(faction, IC.TUNE.book_top)) do
        names[i] = loc("factions_screen_name_" .. e.key, e.key)
        tip[i] = string.format("%s: %d grudge points", names[i], e.weight)
    end
    ICUI.fit_cut(comp("ic_book", panel), #names > 0
                 and (ICUI.BOOK_LABEL .. table.concat(names, ", ")) or ICUI.BOOK_EMPTY)
    if #tip > 0 then tip[#tip + 1] = "" end
    tip[#tip + 1] = ICUI.book_tip(faction)
    pcall(function() line:SetTooltipText(table.concat(tip, "\n"), "", true) end)
end

function ICUI.draw_gov(panel, faction, court)
    local on = IC.governments_on() and court.gov ~= nil
    local line, btn = comp("ic_gov", panel), comp("ic_gov_btn", panel)
    show(line, on)
    show(btn, on)
    -- CA's Hell-Forge heat glow under its picture (tools/gen_ic_ui.py ic_gov_glow),
    -- only while the court is moving toward another government: a pulse is for news.
    show(comp("ic_gov_glow", panel), on and ICUI.gov_moving(faction, court) and true or false)
    if not on then return end
    local text = string.format("[[img:%s]][[/img]]Government: %s", ICUI.gov_icon(court.gov),
                               ICUI.gov_name(court.gov))
    -- WHERE IT IS GOING, only while it goes.
    if ICUI.gov_moving(faction, court) then
        text = text .. string.format(" [[img:%s]][[/img]]%d of %d", ICUI.gov_icon(court.gov_toward),
                                     court.gov_pressure, IC.TUNE.gov_pressure_line)
    end
    set_text(line, text)
    pcall(function() line:SetTooltipText(ICUI.gov_tip(faction, court), "", true) end)
    set_text(btn, "New Government")
    pcall(function() btn:SetTooltipText(ICUI.units(string.format("Choose another government.\n"
        .. "Cost: %d influence from the men of your own party", IC.TUNE.gov_force_cost)),
        "", true) end)
end

function ICUI.draw_court(panel, faction, court, px, py)
    local slugs = ICUI.court_slugs(faction)
    local slots = ICUI.dial_slots(faction, court)
    -- A CHOICE THAT OUTLIVED ITS PARTY IS DROPPED before a card is drawn: a
    -- purge that landed leaves the slug pointing at nobody, and the bar would
    -- offer three moves against a party that is gone.
    if ICUI.sel and not court.houses[ICUI.sel] then ICUI.sel = nil end

    -- THE WHOLE PIE: one picture per slice, and the only thing a draw decides
    -- is which. Every wedge is the same size at the same place, so there is
    -- nothing to move and nothing to resize - MoveTo is here because layout()
    -- runs when the panel is built and this is what keeps the pie with the
    -- panel if it is ever rebuilt somewhere else.
    --
    -- THE WEDGE'S OWN CELL, not DIAL_CX - DIAL_R: the two are scaled apart and
    -- can land a pixel from each other, and layout() sized the wedge by the cell.
    local wx, wy = ICUI.PANEL_XY.ic_wedge_00[1], ICUI.PANEL_XY.ic_wedge_00[2]
    for i = 0, ICUI.DIAL_SLICES - 1 do
        local wedge = comp(string.format("ic_wedge_%02d", i), panel)
        if wedge then
            wedge:MoveTo(px + wx, py + wy)
            pcall(function()
                wedge:SetImagePath(
                    ICUI.wedge_path(i, ICUI.slice_owner(slots, i)), 0)
            end)
            wedge:SetVisible(true)
        end
    end
    -- THE WALLS, one per party after the first. A boundary is where a run
    -- BEGINS, so the party in slot one never draws one - its run begins at
    -- slice zero, which is the baseline's left end and already framed.
    --
    -- A run of no slices has no boundary either: a party too small to be given
    -- a slice would otherwise put a wall exactly where the next party's is.
    for i = 1, ICUI.MAX_HOUSES do
        local wall = comp(string.format("ic_div_%02d", i - 1), panel)
        if wall then
            local slot = slots[i]
            if slot and slot.n > 0 and slot.from > 0 then
                wall:MoveTo(px + wx, py + wy)
                pcall(function()
                    wall:SetImagePath(ICUI.div_path(slot.from), 0)
                end)
                wall:SetVisible(true)
            else
                wall:SetVisible(false)
            end
        end
    end
    for i = 1, ICUI.MAX_HOUSES do
        local crest = comp(string.format("ic_barc_%02d", i - 1), panel)
        if crest then
            if slots[i] then
                ICUI.label_crest(crest, slots[i], faction, court, px, py)
            else
                crest:SetVisible(false)
            end
        end
        local share = comp(string.format("ic_barp_%02d", i - 1), panel)
        if share then
            if slots[i] then
                ICUI.label_share(share, slots[i], faction, court, px, py)
            else
                share:SetVisible(false)
            end
        end
    end

    -- AND WHAT IT ALL MEANS, in words, beside the dial: the band the faction is
    -- actually wearing and the effects that come with it. A player should not
    -- have to open Faction Effects to find out what holding the court is worth.
    --
    -- THE SHARE, THE BAND, THEN ONE EFFECT A LINE. The loc string is the
    -- effects joined with ", " and none of them holds one (gen_ic_ui.py check
    -- 20g), so a gmatch walk gets them back. Every line is written every draw:
    -- a band with fewer effects than the last one would otherwise keep its tail.
    local band = IC.control_band(faction)
    set_text(comp("ic_control", panel), string.format(
             "[[img:%s]][[/img]]%d%% of the court", ICUI.COST_ICON, IC.control(faction)))
    set_text(comp("ic_control_band", panel), string.format(
             "[[img:%s]][[/img]]%s", ICUI.BAND_ICON, ICUI.band_name(band)))
    local fx = {}
    for part in string.gmatch(ICUI.band_effects(band) .. ", ", "(.-), ") do
        if part ~= "" then fx[#fx + 1] = part end
    end
    for i, key in ipairs(ICUI.FX_KEYS) do
        set_text(comp(key, panel), ICUI.fx_line(fx[i]))
    end
    ICUI.draw_gov(panel, faction, court)
    ICUI.draw_book(panel, faction)

    -- AND THE CROWN, WITH A FACE, in the block the dial leaves beside it.
    for key, words in pairs({ic_col_left = "Control of the Court",
                             ic_col_right = "Parties of the Court"}) do
        set_text(comp(key, panel), words)
        ICUI.fit_plate(comp(key, panel), key, words, ICUI.HEADING_CAP, false)
    end
    ICUI.draw_leader(panel, faction, court)

    -- WHAT THE CARDS ACTUALLY ARE is recorded further down, once the sort has
    -- been applied - it has to be the list the cards were DRAWN from or a click
    -- acts on a different party.
    -- THE SOONEST countdown, as the Intrigue tab's does, not the last in court
    -- order.
    local warn, soonest = "", nil
    for i = 1, #slugs do
        local slug = slugs[i]
        local house = court.houses[slug]
        if (house.clock or 0) > 0 and (not soonest or house.clock < soonest) then
            soonest = house.clock
            warn = string.format("%s will break with you in %d turn%s.",
                                 ICUI.house_name(slug), house.clock,
                                 house.clock == 1 and "" or "s")
        end
    end
    -- THE GRACE PERIOD, which has no countdown to outrank.
    local grace = IC.grace_left()
    if IC.TUNE.secession ~= false and grace > 0 then
        warn = string.format("The court is protected: no party can break with you "
            .. "for %d more turn%s.", grace, grace == 1 and "" or "s")
    end
    -- Sufferance outranks a rival's countdown: it is the player's own position,
    -- and it is the one a player cannot read off the bar without doing the sum.
    local own_share = IC.sufferance(faction)
    if own_share then
        warn = string.format(
            "Your own party holds only %d%% of the court.", math.floor(own_share + 0.5))
        -- WHAT A LOW SHARE COSTS, when it costs anything: IC.tick_pressure's
        -- rule, with the switches and the number it reads.
        if IC.TUNE.pressure and IC.TUNE.secession ~= false then
            warn = warn .. string.format(" Below %d%%, the strongest rival may "
                .. "start a countdown to leave.", IC.TUNE.pressure_below)
        end
    end
    -- ONE CARD PER PARTY, every party, in the court's own order, in a list that
    -- scrolls (ICUI.list_build). court_keys is the list the cards were drawn
    -- from, and card i is party i: on_party_click and party_card read it back.
    ICUI.court_keys = slugs
    if #slugs > 0 then
        ICUI.list_build(panel, "party", #slugs)
        ICUI.list_items(panel, "party", #slugs)
    end
    for i = 1, math.max(#slugs, ICUI.PARTY_SLOTS) do
        local card = comp(ICUI.PARTY .. "_" .. i, panel)
        if card then
            local slug = slugs[i]
            if slug then
                ICUI.fill_party(card, faction, court, slug)
                card:SetVisible(true)
            else
                card:SetVisible(false)
            end
        end
    end
    ICUI.draw_actions(panel, faction, court, px, py)
    return warn
end

-- CAN ANYBODY TAKE THIS SEAT AT ALL? Asked through the model's own gate rather
-- than re-derived from the bars: IC.can_appoint knows the rank and influence
-- rules, and re-deriving them here is how a card ends up stricter than the
-- button it sits above. No one can be bought into a seat: a new man comes from
-- the recruitment panel.
function ICUI.seat_reachable(faction, office_slug)
    for _, cand in ipairs(IC.candidates(faction)) do
        if not cand.busy and IC.can_appoint(faction, office_slug, cand.cqi) then
            return true
        end
    end
    return false
end

-- EMBERS OVER A HELD SEAT. The commission's ember emitter, cloned into
-- derpy_ic_fire.twui.xml by gen_ic_ui.py. Created into the card the first time
-- it holds a man, then shown or hidden on every draw: cards are RECYCLED, and
-- embers left on a card that has gone vacant would mark a seat nobody holds.
--
-- MoveTo'd, not docked: a runtime component's .twui.xml offsets place nothing,
-- so the emitter goes to the card's bottom centre by hand, every draw - the
-- card itself was moved by layout() since the last one.
ICUI.FIRE = "derpy_ic_fire"
ICUI.PATH_FIRE = "ui/campaign ui/derpy_ic_fire.twui.xml"
ICUI.FIRE_LIFT = 10     -- how far above the card's bottom edge the embers start

function ICUI.card_fire(card, lit)
    local ok, err = pcall(function()
        local fire = find_uicomponent(card, ICUI.FIRE)
        if not fire then
            if not lit then return end
            card:CreateComponent(ICUI.FIRE, ICUI.PATH_FIRE)
            fire = find_uicomponent(card, ICUI.FIRE)
        end
        if not fire or not is_uicomponent(fire) then return end
        fire:SetVisible(lit)
        if not lit then return end
        local x, y = card:Position()
        local w, h = card:Dimensions()
        fire:MoveTo(x, y)
        local embers = find_uicomponent(fire, "embers")
        if embers and is_uicomponent(embers) then
            embers:SetVisible(true)
            embers:MoveTo(x + math.floor(w / 2), y + h - ICUI.FIRE_LIFT)
        end
    end)
    if not ok then IC.warn("IRON COURT: embers on a seat failed: " .. tostring(err)) end
end

-- ONE LOOK PER COMPONENT: the rim into the look's layer, MASK_NONE into every
-- other. Written on every draw, because cards and rows are recycled and a rim
-- left on is a seat that looks held.
function ICUI.set_rim(c, kind, look)
    if not c then return end
    for name, index in pairs(ICUI.RIMS[kind]) do
        local path = (name == look) and (name == "fail" and ICUI.RIM_ART_FAIL or ICUI.RIM_ART)
                     or ICUI.MASK_NONE
        pcall(function() c:SetImagePath(path, index) end)
    end
end

-- THE CLAIM BURST, created into the card and destroyed after it plays - a new
-- one per claim, so a finished sprite never has to replay. HOST BY NAME: the
-- callback re-finds everything under the panel, because the panel may be shut
-- before it fires, and a component kept from before is then a dead address.
-- THE NEWEST BURST'S TIMER TAKES IT AWAY, and only that one: an older timer
-- would find the new sprite by the same name and cut it short.
ICUI.burst_n = {}
function ICUI.burst(host_name)
    local n = (ICUI.burst_n[host_name] or 0) + 1
    ICUI.burst_n[host_name] = n
    local ok, err = pcall(function()
        local panel = comp(ICUI.PANEL)
        local host = panel and comp(host_name, panel)
        if not host then return end
        local old = find_uicomponent(host, ICUI.BURST)
        if old then old:Destroy() end
        host:CreateComponent(ICUI.BURST, ICUI.PATH_BURST)
        local b = find_uicomponent(host, ICUI.BURST)
        if not b or not is_uicomponent(b) then return end
        local x, y = host:Position()
        local w, h = host:Dimensions()
        local bw, bh = b:Dimensions()
        b:MoveTo(x + math.floor((w - bw) / 2), y + math.floor((h - bh) / 2))
        b:SetVisible(true)
    end)
    if not ok then IC.warn("IRON COURT: the claim burst failed: " .. tostring(err)) end
    cm:callback(function()
        if ICUI.burst_n[host_name] ~= n then return end
        pcall(function()
            local panel = comp(ICUI.PANEL)
            local host = panel and comp(host_name, panel)
            local b = host and find_uicomponent(host, ICUI.BURST)
            if b then b:Destroy() end
        end)
    end, ICUI.BURST_SECONDS)
end

-- WHY A SEAT IS STALLED, in a sentence, for its button's tooltip.
function ICUI.stall_reason(faction, stall)
    if stall.cause == "withhold" then
        return string.format("%s's men withhold their service. The seat's "
            .. "bonus is lost until they return or you use Secure Loyalty.",
            ICUI.house_name(stall.by, faction))
    end
    return string.format("Sabotaged by %s. Its bonus is lost until the "
        .. "damage is mended.", ICUI.house_name(stall.by, faction))
end

-- THE ZIGGURAT'S TITLE, on its shrine's heading plate.
ICUI.OFFICES_TITLE = "THE ZIGGURAT OF ZHARR"

function ICUI.draw_offices(panel, faction, court)
    local R = IC.R(faction)
    local hall = ICUI.offices_title()
    set_text(comp("ic_off_title", panel), hall)
    ICUI.fit_plate(comp("ic_off_title", panel), "ic_off_title", hall, ICUI.HEADING_CAP, false)
    ICUI.draw_throne(panel, faction)
    for i = 1, #ICUI.CARD_XY do
        local card = comp(ICUI.CARD .. "_" .. i, panel)
        local office = R.OFFICES[i]
        if card and office then
            local cqi = court.offices[office.slug]
            local holder = nil
            if cqi then holder = IC.character_by_cqi(faction, cqi) end
            ICUI.card_fire(card, cqi ~= nil)
            local bundle = IC.office_bundle(office.slug, faction)
            local slug = cqi and IC.house_of_cqi(faction, cqi) or nil
            set_text(comp("ic_card_name", card),
                     loc("effect_bundles_localised_title_"
                         .. IC.office_bundle(office.slug, faction), office.slug))
            -- WHAT THE SEAT ASKS. The tier's bar, on the card, because a
            -- ziggurat whose upper tiers grant more but ask nothing more is a
            -- shape and not a ladder - and the player cannot plan a climb
            -- against a number that only appears inside the picker.
            -- BOTH BARS. A gate the player only meets inside the picker is the
            -- dead-button fault wearing a different label: he picks the seat,
            -- opens the list and finds every man he has greyed out, with
            -- nothing on the card that said so.
            -- RED WHEN NOBODY CAN TAKE IT. The bars are the requirement; the
            -- colour is whether you meet it. An occupied seat is not out of
            -- reach - it is simply taken - so only a vacant one is asked.
            local need = string.format("%s rank %d",
                                       ICUI.cost(IC.office_influence(office.slug, faction)),
                                       IC.office_rank(office.slug, faction))
            if not cqi and not ICUI.seat_reachable(faction, office.slug) then
                need = ICUI.red(need)
            end
            set_text(comp("ic_card_need", card), need)
            -- HOW LONG HE HAS. A term is the thing that will empty this seat
            -- without the player doing anything, so it belongs where they can
            -- see it coming rather than as a surprise at turn start.
            local left = IC.term_left(faction, office.slug)
            -- An empty seat already says "Vacant" in the holder's cell, so
            -- this line labels what a holder would bring.
            local term_text = "If filled:"
            if cqi and left then
                if left <= 0 then
                    term_text = "Term ends this turn"
                elseif left == 1 then
                    term_text = string.format("%d influence, 1 turn left",
                                              IC.standing(faction, cqi))
                else
                    term_text = string.format("%d influence, %d turns left",
                                              IC.standing(faction, cqi), left)
                end
            elseif cqi then
                term_text = string.format("%d influence",
                                          IC.standing(faction, cqi))
            end
            -- THE MAN WHOSE TERM JUST ENDED, while he waits to take it back.
            -- The count fits the cell; a name would not, so his name rides the
            -- button's tooltip.
            local last = (not cqi) and court.last[office.slug] or nil
            local wait = last and IC.renew_wait(faction, office.slug, last.cqi) or 0
            local was = wait > 0 and IC.character_by_cqi(faction, last.cqi) or nil
            if wait > 0 then
                term_text = string.format("Last holder waits %d turn%s",
                                          wait, wait == 1 and "" or "s")
            end
            set_text(comp("ic_card_term", card), term_text)
            local stall = cqi and (court.stalled or {})[office.slug] or nil
            local stall_left = stall and IC.stalled_for(faction, office.slug) or 0
            -- A STALLED SEAT IS HELD AND GIVES NOTHING: its rim goes dim and still.
            local stalled = stall ~= nil and stall_left > 0
            -- HELD IS STILL; only a term ending this turn or next breathes.
            local look = stalled and "dim" or ((left and left <= 1) and "lit" or "held")
            ICUI.set_rim(card, "card", cqi and look or nil)
            local button = comp("ic_card_button", card)
            if button then
                local tip = ""
                if was then
                    tip = string.format("Last held by %s, whose term has ended.\nHe "
                        .. "may take this seat again in %d turn%s.\nAny other man "
                        .. "may take it now.", ICUI.character_name(was), wait,
                        wait == 1 and "" or "s")
                elseif stall and stall_left > 0 then
                    tip = ICUI.stall_reason(faction, stall)
                end
                pcall(function() button:SetTooltipText(tip, "", true) end)
            end
            -- An empty seat costs nothing, so its line shows what a holder
            -- would bring. A stalled one says so in red.
            local effect_text
            if stall and stall_left > 0 then
                effect_text = ICUI.red(string.format("Stalled: %d turn%s",
                    stall_left, stall_left == 1 and "" or "s"))
            elseif cqi then
                effect_text = loc("derpy_ic_effects_" .. bundle, "")
            else
                effect_text = loc("derpy_ic_effects_" .. bundle, "")
            end
            set_text(comp("ic_card_effect", card), effect_text)
            set_text(comp("ic_card_button", card), cqi and "Dismiss" or "Appoint")
            -- WHOSE MAN HE IS. The affinity rule is the whole squeeze and
            -- the card said nothing about which house held the seat.
            --
            -- IT SAYS WHAT THE MAN IS, and the crest beside it says whose party
            -- he belongs to. The holder line above is 190px and a titled name
            -- wants 233 to 295, so the title goes on this line; a party name
            -- here would be cut, and the crest carries it whole and in colour.
            --
            -- NOTHING WHEN THE SEAT IS EMPTY. Cards are RECYCLED: the component
            -- that drew the last officer draws the vacancy, and a title left
            -- behind on it names a man who is no longer there.
            --
            -- AND NOTHING WHEN THE ENGINE WILL NOT SAY. Same ruling as
            -- ICUI.titled's - a made-up word under a man's name tells the
            -- player something about his officer that is not true.
            --
            -- STILL CUT. A word cannot outrun 170px today, but the cut is what
            -- check 20h reads to know this cell may skip the fit measurement,
            -- and a renamed kind is exactly the edit that would test it.
            local kind = holder and IC.kind_of_character(holder) or nil
            ICUI.fit_cut(comp("ic_card_house", card),
                         (kind and ICUI.KIND_NAME[kind]) or "")
            -- A CHARACTER'S NAME IS NOT THIS BUILD'S EITHER. It comes off the
            -- campaign, so no list of candidates exists to measure at build
            -- time, and CA's own are long enough to need this: 190px holds
            -- about 20 characters and "Drazhoath the Ashen" is 19.
            --
            -- HIS NAME AND NOTHING ELSE: 190px against a titled name wanting
            -- 233 to 295, and fit_cut keeps whole words from the FRONT, so a
            -- title here would leave "Retainer..." (a kind and no man).
            ICUI.fit_cut(comp("ic_card_holder", card),
                         holder and ICUI.character_name(holder) or "Vacant")
            -- AND THE CREST, the ONLY thing on this card naming the man's party.
            ICUI.set_card_crest(card, slug and ICUI.crest(slug) or nil)
            -- The house's colours behind his face through the porthole's own
            -- transparency, and over it as a tint. RESOLVED ONCE: asking for the
            -- portrait twice could answer differently between the two calls and
            -- leave a tint on a cell with no face under it.
            local face = cqi and ICUI.portrait_path(cqi) or nil
            -- THE FACE FIRST. set_plate ends by setting this cell's context
            -- object, which is what fires the colour callback, so it has to be
            -- the last thing done to the cell.
            -- A VACANT SEAT WEARS NOBODY'S FACE AND NOBODY'S COLOUR: the
            -- silhouette, over a transparent plate rather than house_plate_none,
            -- which is an opaque brown box and would read as a party with no
            -- name.
            ICUI.set_card_icon(card, face or ICUI.SILHOUETTE)
            if cqi then
                ICUI.set_plate(card, "ic_card_port", slug, face)
            else
                ICUI.set_vacant_plate(card, "ic_card_port")
            end
        end
    end
    ICUI.fill_rows(panel, {}, "offices")
    return ""
end

function ICUI.race_words()
    return ICUI.RACE_WORDS[ICUI.race().key] or {}
end

-- A LINE IN THE COURT'S OWN WORDS: the player's race's from ICUI.RACE_WORDS,
-- else the Chaos Dwarf line the caller passes, kept as written.
function ICUI.said(key, chd)
    return ICUI.race_words()[key] or chd
end

-- THE FACTION'S NAME AS CA WRITES IT: factions_screen_name_<key>, through loc(),
-- which answers the key itself if CA has no row (get_localised_string gives "").
function ICUI.faction_words(faction_key)
    return loc("factions_screen_name_" .. tostring(faction_key), tostring(faction_key))
end

function ICUI.offices_title()
    return ICUI.race_words().hall or ICUI.OFFICES_TITLE
end

-- THE THRONE: the plate and its three lines, offices tab only.
ICUI.THRONE_KEYS = {"ic_throne", "ic_throne_of", "ic_throne_name", "ic_throne_leader"}
function ICUI.draw_throne(panel, faction_key)
    local words = ICUI.race_words()
    if not words.throne_of then return end
    set_text(comp("ic_throne_of", panel), words.throne_of)
    ICUI.fit_cut(comp("ic_throne_name", panel), ICUI.faction_words(faction_key))
    local king = words.no_leader
    local ok, leader = pcall(function() return cm:get_faction(faction_key):faction_leader() end)
    if ok and leader and not leader:is_null_interface() then
        king = ICUI.character_name(leader)
    end
    ICUI.fit_cut(comp("ic_throne_leader", panel), king)
end

-- The Overseer column. A name alone reads as a seat that is working, so an
-- overseer who is not standing in his province is marked in the column that is
-- read first, not only in the Effect column beside it.
function ICUI.gov_holder_text(faction, province_key, holder, cqi)
    if not holder then return "None assigned" end
    local name = ICUI.character_name(holder)
    if IC.governor_active(faction, province_key) then return name end
    return name .. " (away)"
end

-- WHAT HIS RANK ADDS, and NOTHING while he is away, since
-- apply_governor_bundles skips an absent governor entirely.
function ICUI.gov_rank_tip(faction, province_key, holder)
    local r = 0
    pcall(function() r = holder:rank() end)
    local o, inc = IC.gov_rank_bonus(r, faction)
    if not IC.governor_active(faction, province_key) then
        return string.format("He is away from this province and adds nothing until "
            .. "he returns.\nAt rank %d he would add:\nControl: +%d\nIncome: +%d%%", r, o, inc)
    end
    return string.format("At rank %d he adds to this province:\nControl: +%d\nIncome: +%d%%\n"
        .. "Both grow as he ranks up.", r, o, inc)
end


-- THE PARTY'S CARD, or nil when the court view is not drawing it. Card i is
-- court_keys[i], the list the cards were drawn from.
function ICUI.party_card(slug)
    local panel = comp(ICUI.PANEL)
    if not panel or ICUI.view ~= "court" then return nil end
    for i, s in ipairs(ICUI.court_keys or {}) do
        if s == slug then return comp(ICUI.PARTY .. "_" .. i, panel) end
    end
    return nil
end

-- A SHORT RIM ON A PARTY'S CARD: lit for a party an answer pleased, fail for
-- the target of a plot that failed. ONLY A CARD ON SCREEN: a petition is
-- answered on a tab that draws no party card, and a flash held for it went off
-- if the Court tab was opened inside its time. HELD IN ICUI.flashes, not only painted: in
-- single player the click redraws the whole panel straight after its answer,
-- and fill_party repaints every card's rim from this table - a flash painted
-- and not remembered would be wiped by that redraw before a frame of it drew.
ICUI.FLASH_SECONDS = 1.5
ICUI.flashes = {}
ICUI.flash_n = {}
function ICUI.flash(slug, look)
    local card = ICUI.party_card(slug)
    if not card then return end
    local n = (ICUI.flash_n[slug] or 0) + 1
    ICUI.flash_n[slug] = n
    ICUI.flashes[slug] = look
    ICUI.set_rim(card, "party", look)
    cm:callback(function()
        if ICUI.flash_n[slug] ~= n then return end
        ICUI.flashes[slug] = nil
        pcall(function() ICUI.set_rim(ICUI.party_card(slug), "party", nil) end)
    end, ICUI.FLASH_SECONDS)
end

-- WHAT MOVED THIS TURN. A snapshot of every party's share and loyalty taken as
-- the player's turn begins - BEFORE the model's own turn-start work, since this
-- file's listeners register first - so the numbers show the turn's changes and
-- the player's own. Kept on screen only: after a load there is no snapshot, and
-- no suffix, until the next turn.
ICUI.baseline = {}

function ICUI.take_baseline(faction)
    -- READ, NOT IC.court: that creates a court, and IC.state is the save.
    local court = IC.state[faction]
    if not court then return end
    local snap = {}
    for slug, house in pairs(court.houses) do
        snap[slug] = {share = math.floor(IC.share(faction, slug) + 0.5),
                      loyalty = house.loyalty or 0}
    end
    ICUI.baseline[faction] = snap
end

-- A CHANGE AS A SIGNED FIGURE, "+5" or "-10", and nothing for none.
function ICUI.delta(n)
    if not n or n == 0 then return "" end
    return string.format("%+d", n)
end

-- A FIGURE IN THE COLOUR OF ITS CHANGE: green up, red down, plain unmoved.
function ICUI.moved(text, n)
    if not n or n == 0 then return text end
    return string.format("[[col:%s]]%s[[/col]]", n > 0 and "green" or "red", text)
end

-- WHAT A PARTY IS CALLED.
--
-- THE CROWN IS YOUR FACTION and takes that faction's own screen name, which is
-- the one the rest of the game uses: a display name typed into the generator
-- can disagree with it (cr_chd_warfleet_of_uzkulak draws as "Labourfleet of
-- Uzkulak" on the diplomacy screen).
--
-- EVERY OTHER PARTY WAS ROLLED ONE and it lives in the save as two indices, so
-- there is no loc key to miss and nothing for a translation to go stale on. The
-- generated generic - "The Forge", "The Chain" - is the fallback, for a party
-- in a save made before the roll existed and for the turn before reconcile has
-- given it a name.
function ICUI.house_name(slug, faction_key)
    if not slug then return "A party" end
    faction_key = faction_key or ICUI.player()
    if slug == IC.CROWN then
        if faction_key then
            local name = loc("factions_screen_name_" .. faction_key, "")
            if name ~= "" then return name end
        end
    elseif faction_key then
        -- A CONFEDERATE PARTY IS A FACTION, and it keeps that faction's name.
        -- Rolling it one would seat "The Covenant of the Deep Furnace" where
        -- the player had just absorbed the Warhost of Zharr, and nothing on
        -- screen would connect the two.
        local came_from = IC.party_faction(faction_key, slug)
        if came_from then
            local name = loc("factions_screen_name_" .. came_from, "")
            if name ~= "" then return name end
            -- The faction's own name is a CA or lords-pack loc key and may not
            -- be there at all; the origin's display always is, and reads the
            -- same way.
            return loc(IC.key("origin_name", slug, faction_key), slug)
        end
        local rolled = IC.party_name(faction_key, slug)
        if rolled then return rolled end
    end
    return loc(IC.key("party_name", slug, faction_key), slug)
end

-- WHAT HE IS, out of the trait he carries. Nil for a man not yet stamped,
-- which is a man recruited since the last turn start and not an error.
function ICUI.bg_name(character)
    local bg, R = IC.bg_of_character(character)
    if not bg then return nil end
    return loc(IC.rkey("bg_name", bg, R), bg)
end

-- AND WHERE HE CAME FROM. Drawn on the office card, where there is room for it,
-- and not in a row cell, where it would be the third thing competing for one
-- line of text.
function ICUI.origin_name(character)
    local origin, R = IC.origin_of_character(character)
    if not origin then return nil end
    return loc(IC.rkey("origin_name", origin, R), origin)
end

-- His name and his trade. Two facts in one cell because the picker has five
-- columns and all five are spoken for.
function ICUI.man_line(character)
    local name = ICUI.character_name(character)
    local bg = ICUI.bg_name(character)
    if not bg then return name end
    return name .. ", " .. bg
end

-- WHAT A GOVERNOR'S CULTURE DOES IN A PROVINCE, in the generator's own words
-- (cult_gov, cult_gov_home, cult_gov_foreign): the culture, whether the province
-- is its home, and the figures. Nil for a man with no culture of this court. The
-- case is the model's (IC.culture_case), so the line cannot say home where the
-- bundle applied is not the home one.
ICUI.CULTURE_CASE_LOC = {away = "cult_gov", home = "cult_gov_home", foreign = "cult_gov_foreign"}
function ICUI.culture_line(faction, character, province_key)
    local culture, race = IC.culture_of_character(character)
    if not culture or race ~= IC.R(faction) then return nil end
    local case = IC.culture_case(faction, culture, province_key)
    local text = loc(IC.key(ICUI.CULTURE_CASE_LOC[case], culture, faction), "")
    return text ~= "" and text or nil
end

-- WHAT HE IS, READ AS A POSITION RATHER THAN AS A STATISTIC.
--
-- IN FRONT OF THE NAME, not in the Rank cell: a kind is not a measurement of a
-- man, it is what he is called, and "General Zaul Zhufbarden" is how anybody
-- would say it out loud.
ICUI.KIND_NAME = {general = "General", lord = "Lord",
                  retainer = "Retainer", hero = "Hero"}

-- A MAN'S POSITION IN FRONT OF HIS NAME.
--
-- NO TITLE RATHER THAN A WRONG ONE. kind_of_character answers nil when the
-- engine refuses the question, and a made-up word in front of a man's name
-- tells the player something about his officer that is not true.
function ICUI.titled(kind, name)
    name = name or ""
    local title = kind and ICUI.KIND_NAME[kind]
    if not title or name == "" then return name end
    return title .. " " .. name
end

function ICUI.office_name(key)
    if not key then return "an office" end
    return loc("effect_bundles_localised_title_" .. IC.office_bundle(key, ICUI.player()), key)
end

-- A SNUB IS EITHER, AND THE KEY SAYS WHICH. A house is insulted by its own seat
-- in another man's hands or by its own province under another man's overseer,
-- and both grievances travel as one field - in the court, in the save and in the
-- log. Which kind it is is DERIVED from the key rather than stored beside it:
-- an office slug is one of fourteen the model already knows, and anything else
-- is a province. Storing a second field would have meant a sixth column in the
-- packed court and a save format that older builds could not read.
function ICUI.snub_name(key)
    if not key then return "an office" end
    if IC.office_by_slug(key, ICUI.player()) then return ICUI.office_name(key) end
    return loc("provinces_onscreen_" .. tostring(key), key)
end

-- "held" is right for a seat and wrong for a province; "in another house's
-- hands" is right for both, which is what a shared field needs.
function ICUI.snub_line(name, key)
    return string.format("%s is insulted: %s is in another party's hands.",
                         name, ICUI.snub_name(key))
end

-- A PARTY AS IT WAS WHEN THE LINE WAS WRITTEN: IC.log keeps its rolled name's
-- numbers, or "c" for a confederate one (IC.who_was). A line with neither - the
-- Crown, or one from an older save - is named as the court stands now.
function ICUI.logged_name(slug, who)
    -- THE CROWN BY ITS PARTY NAME. Under the faction's own name ("Overlords of
    -- Zharrduk is given Howling District to govern") it reads as one more
    -- house. The cards and the Court tab keep the faction's.
    if slug == IC.CROWN then
        return loc(IC.key("party_name", IC.CROWN, ICUI.player()), "The Crown")
    end
    if who == "c" then
        local came_from = IC.faction_for_origin(slug)
        local name = came_from and loc("factions_screen_name_" .. came_from, "") or ""
        if name ~= "" then return name end
        return loc(IC.key("origin_name", tostring(slug), ICUI.player()), slug)
    end
    local head, tail = string.match(who or "", "(%d+)%.(%d+)")
    return IC.rolled_name(slug, tonumber(head), tonumber(tail), ICUI.player())
           or ICUI.house_name(slug)
end

-- WHAT EACH PARTY GROWS ON.
ICUI.DEED_TEXT = {
    legion = "your victories",
    forge  = "the Hell-Forge's rituals",
    temple = "the Tower's rites and temples of Hashut",
    chain  = "slaves taken and settlements razed",
    road   = "convoys",
    ledger = "convoys, when there is no Road",
    tower  = "research",
}

-- A RACE'S OWN DEEDS: only the parties its DEEDS name, so a Dwarf court is
-- never told a party grows on a Chaos Dwarf deed it has no way to do. A race
-- with none here reads ICUI.DEED_TEXT.
ICUI.RACE_DEED_TEXT = {
    dwf = {
        legion = "your victories and grudges settled",
        temple = "grudges settled",
        tower  = "research",
    },
}

function ICUI.deed_text(party, faction)
    local race = IC.race_key(faction or ICUI.player())
    return (ICUI.RACE_DEED_TEXT[race or ""] or ICUI.DEED_TEXT)[party or ""]
end

-- ONE ENTRY, RESOLVED AT DRAW TIME. The log stores slugs and keys and no names
-- at all: it is written from inside IC.turn, and resolving a localised string in
-- a turn handler is a turn-1 CTD that pcall cannot catch. Everything readable is
-- assembled here, where the panel is provably up.
--
-- An unknown kind returns nil and the row is skipped rather than drawn blank - a
-- log written by a newer build and read by an older one should lose the line it
-- cannot describe, not print an empty one.
function ICUI.intrigue_text(e)
    local house = ICUI.logged_name(e.slug, e.sw)
    -- A WAR VOTE'S LAW LINES, logged under council.<faction>, name the war.
    local war_on = string.sub(tostring(e.kind), 1, 4) == "law_"
        and string.match(tostring(e.key), "^" .. IC.COUNCIL .. "%.(.+)$")
    if war_on then return ICUI.war_law_text(e, house, ICUI.war_target(war_on)) end
    if e.kind == "appoint" then
        return string.format("A man of %s takes %s.", house, ICUI.office_name(e.key))
    elseif e.kind == "dismiss" then
        return string.format("A man of %s is dismissed from %s.", house,
                             ICUI.office_name(e.key))
    elseif e.kind == "gov_on" then
        return string.format("%s is appointed governor of %s.", house,
                             loc("provinces_onscreen_" .. tostring(e.key), e.key))
    elseif e.kind == "gov_off" then
        return string.format("%s loses the governorship of %s.", house,
                             loc("provinces_onscreen_" .. tostring(e.key), e.key))
    elseif e.kind == "snub_on" then
        return ICUI.snub_line(house, e.key)
    elseif e.kind == "snub_off" then
        return string.format("%s is placated.", house)
    elseif e.kind == "warn" then
        return string.format("%s prepares to break with you.", house)
    elseif e.kind == "secede" then
        return string.format("%s has broken with you and left the court.", house)
    elseif e.kind == "join" then
        return string.format("%s takes a seat in the court.", house)
    elseif e.kind == "splinter" then
        -- NEITHER A JOIN NOR A SECESSION. Nobody arrived from outside and
        -- nobody left the faction: the player's own house came apart, and the
        -- piece that broke off now sits in his court as an interest of its own.
        return string.format("%s breaks away from your own party.", house)
    elseif e.kind == "pressed" then
        -- NOT A SNUB. Nothing was done to them: the court has slipped far
        -- enough that the biggest bloc in it has stopped waiting for a reason.
        return string.format("%s moves against the weakened Crown.", house)
    elseif e.kind == "dissolve" then
        -- NOT A SECESSION. Nobody broke with you: the last man who served that
        -- faction is dead, and a bloc is the men in it.
        return string.format("%s has no one left to speak for it.", house)
    elseif e.kind == "term" then
        -- NOT A DISMISSAL. He served his full term and stepped down; a house
        -- reading "is put out of" in the record would think it had been
        -- slighted when nothing of the kind happened.
        return string.format("A man of %s completes a term as %s and stands down.",
                             house, ICUI.office_name(e.key))
    elseif e.kind == "hire" then
        -- The court BOUGHT this one. Worth a line of its own: an officer who
        -- appeared because you paid for him reads very differently from one who
        -- was promoted, and the appoint line beside it says nothing about money.
        return string.format("%s buys an officer into %s.", house,
                             ICUI.office_name(e.key))
    -- THE FAVOURS. e.slug is who it was done FOR - there is no actor, because
    -- the treasury pays rather than a courtier - and e.n is the gold.
    elseif e.kind == "gift" then
        return string.format("%s receives a gift worth %d gold.", house, e.n or 0)
    elseif e.kind == "secure" then
        return string.format(ICUI.said("rec_secure", "%s swears on the anvil for %d gold: "
            .. "they will not break with you for %d turns."), house, e.n or 0,
            IC.TUNE.favour_secure_turns)
    -- THE PLOTS. e.slug is who ACTED, e.key is who it was done to, and e.n is
    -- what it cost him - the one place in the record where standing goes down.
    elseif e.kind == "bribe" then
        return string.format("%s buys the goodwill of %s for %d influence.",
                             house, ICUI.logged_name(e.key, e.kw), e.n or 0)
    elseif e.kind == "discredit" then
        return string.format("%s spends %d influence tearing down a man of %s.",
                             house, e.n or 0, ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "rumour" then
        return string.format("%s spends %d influence spreading rumours about a man of %s.",
                             house, e.n or 0, ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "murder" then
        return string.format(ICUI.said("rec_murder", "%s pays %d influence for a man of %s to have an accident at "
                             .. "the forge."), house, e.n or 0,
                             ICUI.logged_name(e.key, e.kw))
    -- A PLOT THAT MISSED. Its own sentence, not a suffix on the four above: the
    -- standing went, the house worked out who tried, and nothing else happened.
    elseif e.kind == "plot_failed" then
        -- A MISSION'S LINE carries where it went.
        local mission, where = string.match(e.key or "", "^(%a+):(.+)$")
        local sent = mission and ICUI.plot_of(mission)
        if sent then
            return string.format("%s to %s comes to nothing for %s. %d influence spent.",
                sent.name, ICUI.mission_place(mission, where), house, e.n or 0)
        end
        -- AN ERRAND'S LINE carries the errand, and an older save's none.
        local errand = not e.key or ICUI.plot_of(e.key)
        if errand then
            return string.format("%s comes to nothing for %s. %d influence spent.",
                errand == true and "An errand" or errand.name, house, e.n or 0)
        end
        return string.format("%s moves against %s and is found out. %d "
                             .. "influence spent.",
                             house, ICUI.logged_name(e.key, e.kw), e.n or 0)
    -- THE FIVE NEW MOVES, one sentence each.
    elseif e.kind == "provoke" then
        return string.format("%s spends %d influence to provoke %s.", house, e.n or 0,
                             ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "purge" then
        return string.format("%s spends %d influence to purge %s from the "
                             .. "court.", house, e.n or 0,
                             ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "oath" then
        return string.format(ICUI.said("rec_oath", "%s and %s put two names on the hot iron for %d "
                             .. "influence."), house, ICUI.logged_name(e.key, e.kw),
                             e.n or 0)
    elseif e.kind == "oath_broken" then
        -- e.key IS THE CAUSE, not a house: an oath ends two ways and they read
        -- differently. "died" is the guide's own rule - it lasts while both
        -- live - and "provoked" is you ending it yourself.
        if e.key == "provoked" then
            return string.format(ICUI.said("rec_oath_provoked", "The oath with %s is ash. You provoked them."),
                                 house)
        end
        return string.format(ICUI.said("rec_oath_died", "The oath with %s is broken. One of the two names "
                             .. "on the iron is dead."), house)
    elseif e.kind == "embezzle" then
        return string.format("%s spends %d influence to embezzle %d gold. "
                             .. "The court knows.", house, e.n or 0,
                             IC.TUNE.plot_embezzle_gold)
    elseif e.kind == "feast" then
        return string.format(ICUI.said("rec_feast", "%s spends %d influence on a feast of ash and "
                             .. "gains influence at court."), house,
                             e.n or 0)
    elseif e.kind == "party_warn" then
        return string.format("%s is preparing to move against the Crown.", house)
    elseif e.kind == "party_dropped" then
        return string.format("%s's move against the Crown comes to nothing.", house)
    elseif e.kind == "party_unseat" then
        return string.format("%s spends %d influence to strip a Crown officer of "
                             .. "his seat.", house, e.n or 0)
    elseif e.kind == "party_recall" then
        return string.format("%s spends %d influence to get a Crown governor "
                             .. "called home.", house, e.n or 0)
    elseif e.kind == "feud" then
        return string.format("%s begins a feud with %s.", house,
                             ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "arbit_side" then
        return string.format("You back %s in its feud with %s.", house,
                             ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "arbit_peace" then
        return string.format("You pay to end the feud between %s and %s.", house,
                             ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "withhold" then
        return string.format("%s withholds its officers' service.", house)
    elseif e.kind == "sabotage" then
        return string.format("%s sabotages %s.", house, ICUI.office_name(e.key))
    elseif e.kind == "feud_end" then
        return string.format("The feud between %s and %s is over.", house,
                             ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "demand" then
        return string.format("%s demands a post for one of its men.", house)
    elseif e.kind == "demand_met" then
        return string.format("The Crown grants %s's demand.", house)
    elseif e.kind == "demand_refused" then
        return string.format("%s's demand goes unmet. It will remember.",
                             house)
    elseif e.kind == "demand_void" then
        if e.n == IC.VOID_REASONS.lost then
            return string.format("%s's demand lapses: the province is no longer yours.",
                                 house)
        elseif e.n == IC.VOID_REASONS.short then
            return string.format("%s's demand lapses: its man never had the "
                .. "influence or rank for that seat.", house)
        elseif e.n == IC.VOID_REASONS.secret then
            return string.format("%s drops its demand: you held a secret over it.", house)
        end
        return string.format("%s's demand lapses: the man or the party is gone.",
                             house)
    elseif e.kind == "offer" then
        return string.format("%s offers the Crown a favour.", house)
    elseif e.kind == "offer_taken" then
        return string.format("The Crown accepts %s's offer. The other "
                             .. "parties notice.", house)
    -- AND THE SEVEN THAT FILLED THE COLUMNS. The two errands name no second
    -- house because they are aimed at nobody - e.key is empty for both, and
    -- house_name would resolve it to nothing in the middle of a sentence.
    elseif e.kind == "unseat" then
        return string.format("%s spends %d influence to strip %s of every seat "
                             .. "it held.", house, e.n or 0,
                             ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "recall" then
        return string.format(ICUI.said("rec_recall", "%s pays %d influence to call the governors of "
                             .. "%s home. The provinces answer to the Tower."),
                             house, e.n or 0, ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "patron" then
        return string.format("%s spends %d influence to stand patron to a man "
                             .. "of %s.", house,
                             e.n or 0, ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "kinsman" then
        return string.format("%s pays %d influence to name a man of %s kinsman. "
                             .. "Some of that party's strength passes to yours.",
                             house, e.n or 0, ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "pledge" then
        return string.format(ICUI.said("rec_pledge", "%s pledges the forge to %s for %d influence."), house,
                             ICUI.logged_name(e.key, e.kw), e.n or 0)
    -- GRUDGES. e.key is the grudge's code.
    elseif e.kind == "weregild" then
        return string.format("%s pays %d gold in weregild to %s.", house, e.n or 0,
                             ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "grudge" then
        return string.format("%s writes a grudge in its book: %s.", house,
                             IC.GRUDGE_WORDS[e.key or ""] or tostring(e.key))
    elseif e.kind == "grudge_settled" then
        return string.format("%s strikes a grudge from its book: %s, %s.", house,
                             IC.GRUDGE_WORDS[e.key or ""] or tostring(e.key),
                             e.n == 1 and "for a seat it claims" or "for the weregild")
    elseif e.kind == "audience" then
        return string.format(ICUI.said("rec_audience", "%s spends %d influence holding the Ash Court. "
                             .. "Every rival party's loyalty rises."), house,
                             e.n or 0)
    elseif e.kind == "envoy" then
        local province, task = IC.envoy_split(e.key, ICUI.player())
        if not province or not task then
            return string.format("%s sends an envoy. %d influence spent.", house, e.n or 0)
        end
        return string.format("%s spends %d influence sending an envoy to %s: %s "
            .. "for %d turns.", house, e.n or 0,
            loc("provinces_onscreen_" .. province, province), IC.envoy_effect(task),
            IC.TUNE.mission_turns)
    elseif e.kind == "diplomats" then
        return string.format("%s spends %d influence sending diplomats to %s. "
            .. "Their regard for you rises.", house, e.n or 0,
            loc("factions_screen_name_" .. tostring(e.key), tostring(e.key)))
    elseif e.kind == "circuit" then
        return string.format("%s spends %d influence riding the circuit. "
                             .. "Every province's loyalty rises.",
                             house, e.n or 0)
    elseif e.kind == "fell" then
        -- NOT A DISMISSAL AND NOT A TERM. He no longer holds what the seat asks
        -- for, which is a third way out of an office and reads as neither.
        return string.format("A man of %s lacks the influence to keep %s and loses it.",
                             house, ICUI.office_name(e.key))
    elseif e.kind == "died" then
        -- n = 1 is a province; anything else is a seat.
        if e.n == 1 then
            return string.format("%s's governor of %s is dead. The province "
                .. "stands empty.", house,
                loc("provinces_onscreen_" .. tostring(e.key), e.key))
        end
        return string.format("%s's man in %s is dead. The seat stands empty.",
                             house, ICUI.office_name(e.key))
    elseif e.kind == "stall_end" then
        return string.format("%s is back at work in %s.", house,
                             ICUI.office_name(e.key))
    elseif e.kind == "doctrine" then
        return string.format("The court adopted %s as its government.", ICUI.gov_name(e.key))
    elseif e.kind == "doctrine_force" then
        return string.format("You changed the government to %s.", ICUI.gov_name(e.key))
    -- NO PARTY: the Conclave's pull on a court nobody leads.
    elseif e.kind == "doctrine_ask" then
        if not e.slug then
            return string.format("The court asks for %s.", ICUI.gov_name(e.key))
        end
        return string.format("%s asked for %s.", house, ICUI.gov_name(e.key))
    elseif e.kind == "doctrine_hold" then
        if not e.slug then
            return string.format("You kept your government for %d influence.", e.n or 0)
        end
        return string.format("You refused %s and kept your government for %d influence.",
                             house, e.n or 0)
    elseif e.kind == "doctrine_lapse" then
        if not e.slug then
            return string.format("The court no longer asks for %s.", ICUI.gov_name(e.key))
        end
        return string.format("%s no longer asks for %s.", house, ICUI.gov_name(e.key))
    elseif e.kind == "deed" then
        -- A PARTY WITH NO SEAT is building toward one, and says so: "The
        -- Legion gains" alone reads as a party of the court. IC.who_was logs
        -- nothing for it, because it has no seat when the deed is done.
        local out = e.slug ~= IC.CROWN and not e.sw
        return string.format("%s%s gains %d renown from %s.", house,
                             out and ", not yet at court," or "", e.n or 0,
                             ICUI.deed_text(e.slug) or "your deeds")
    elseif e.kind == "drawn" then
        return string.format("Your deeds drew %s into the court.", house)
    elseif e.kind == "law_propose" then
        if e.slug == IC.CROWN then
            return string.format("You put %s to the court.", ICUI.law_title(e.key))
        end
        return string.format("%s put %s to the court.", house, ICUI.law_title(e.key))
    elseif e.kind == "law_pass" then
        return string.format("The court passed %s.", ICUI.law_title(e.key))
    elseif e.kind == "law_fail" then
        return string.format("The court voted down %s.", ICUI.law_title(e.key))
    elseif e.kind == "law_win" then
        return string.format("You won a man of %s over on %s for %d influence.",
            house, ICUI.law_title(e.key), e.n or 0)
    elseif e.kind == "law_push" then
        local level = ICUI.LAW_LEVEL[e.n or 0] or "pushes"
        if e.slug == IC.CROWN then
            return string.format("The Crown %s its side on %s.", level, ICUI.law_title(e.key))
        end
        return string.format("%s %s its side on %s.", house, level, ICUI.law_title(e.key))
    elseif e.kind == "law_overrule" then
        return string.format("You overruled the court: %s %s.", ICUI.law_title(e.key),
            (e.n == 1) and "passed" or "failed")
    -- THE WAR COUNCIL. e.key is the target faction, e.slug who proposed. The
    -- player's own move is this one line: its law_propose draws nothing.
    elseif e.kind == "council" then
        return string.format("%s spends %d influence to ask the court for war on %s.",
            house, e.n or 0, ICUI.war_target(e.key))
    elseif e.kind == "war_planned" then
        return string.format("The court will declare war on %s on turn %d.",
            ICUI.war_target(e.key), e.n or 0)
    elseif e.kind == "war_begins" then
        return string.format("The court declared war on %s, as it voted.", ICUI.war_target(e.key))
    -- e.c: HOW MANY PARTIES THE CHARGE REACHED (IC.log). 0 says nobody paid; nil is
    -- a line saved before it was kept, which keeps the old words.
    elseif e.kind == "war_called" then
        -- n: 1 paid in gold, 0 in influence. The price is the tuning's, as it was paid.
        local price = (e.n == 1) and string.format("%d gold", IC.TUNE.war_overrule_gold)
            or string.format("%d influence", IC.TUNE.law_overrule_cost)
        if e.c == 0 then
            return string.format("You called off the war on %s for %s. No party wanted it.",
                ICUI.war_target(e.key), price)
        end
        return string.format("You called off the war on %s for %s. The parties that wanted it "
            .. "lost %d loyalty.", ICUI.war_target(e.key), price, -IC.TUNE.law_overrule_loyalty)
    elseif e.kind == "war_broken" then
        if e.c == 0 then
            return string.format("A treaty with %s stood in the way of the court's war.",
                ICUI.war_target(e.key))
        end
        return string.format("A treaty with %s stood in the way of the court's war. The "
            .. "parties that wanted it lost %d loyalty.", ICUI.war_target(e.key),
            -IC.TUNE.war_broken_loyalty)
    elseif e.kind == "war_void" then
        -- n: 0 a vote whose target is gone, 1 one a treaty ended, 2 a planned war's.
        if e.n == 2 then
            return string.format("The war on %s was dropped: they are gone.", ICUI.war_target(e.key))
        elseif e.n == 1 and e.c == 0 then
            return string.format("Your treaty with %s ended the vote on war "
                .. "with them.", ICUI.war_target(e.key))
        elseif e.n == 1 then
            return string.format("Your treaty with %s ended the vote on war "
                .. "with them. The parties that wanted it lost %d loyalty.", ICUI.war_target(e.key),
                -IC.TUNE.war_bypass_loyalty)
        end
        return string.format("The vote on war with %s ended: they are gone or already "
            .. "at war with you.", ICUI.war_target(e.key))
    -- AN UNASKED WAR AND A PEACE: n how many lost, c how many gained. Only a side
    -- that moved is named; a line with no c is from before, and names both.
    elseif e.kind == "war_unasked" then
        local tail = "The parties against it lost loyalty."
        if e.c and e.n == 0 then
            tail = "The parties for it gained loyalty."
        elseif e.c and e.c > 0 then
            tail = "The parties against it lost loyalty and those for it gained."
        end
        return string.format("You went to war with %s without asking the court. %s",
            ICUI.war_target(e.key), tail)
    elseif e.kind == "war_peace" then
        local tail = "The parties that wanted war lost loyalty and those against it gained."
        if e.c == 0 then
            tail = "The parties that wanted war lost loyalty."
        elseif e.c and e.n == 0 then
            tail = "The parties against war gained loyalty."
        end
        return string.format("You made peace with %s. %s", ICUI.war_target(e.key), tail)
    elseif e.kind == "war_bypass" then
        if e.c == 0 then
            return string.format("You went to war with %s while the court was still voting. "
                .. "No party was against it.", ICUI.war_target(e.key))
        end
        return string.format("You went to war with %s while the court was still voting. The "
            .. "parties against it lost %d loyalty.", ICUI.war_target(e.key), -IC.TUNE.war_bypass_loyalty)
    elseif e.kind == "war_early" then
        return string.format("You started the planned war on %s early.", ICUI.war_target(e.key))
    -- CLAIMS ON CONQUERED LAND. e.key is the province, e.slug the claiming party.
    elseif e.kind == "claim" then
        return string.format("%s claims the governorship of %s, newly taken.", house,
            loc("provinces_onscreen_" .. tostring(e.key), e.key))
    elseif e.kind == "claim_granted" then
        return string.format("You granted %s's claim to %s.", house,
            loc("provinces_onscreen_" .. tostring(e.key), e.key))
    elseif e.kind == "claim_refused" then
        return string.format("You refused %s's claim to %s.", house,
            loc("provinces_onscreen_" .. tostring(e.key), e.key))
    elseif e.kind == "claim_passed" then
        return string.format("%s's claim to %s was passed over.", house,
            loc("provinces_onscreen_" .. tostring(e.key), e.key))
    elseif e.kind == "claim_taken" then
        return string.format("No answer came. The court granted %s's claim to %s.", house,
            loc("provinces_onscreen_" .. tostring(e.key), e.key))
    -- SECRETS. dig: e.key the party dug into, logged only when the dig finds one;
    -- secret_used: e.slug the party, e.key the use ("vote.<category>" for a vote).
    -- Each use's price is the tuning's, as it was paid.
    elseif e.kind == "dig" then
        return string.format("%s spends %d influence digging into %s and finds a secret.", house,
            e.n or 0, ICUI.logged_name(e.key, e.kw))
    elseif e.kind == "secret_used" then
        local T = IC.TUNE
        if e.key == "expose" then
            -- UP TO: strength stops at 1, and the log keeps no amount.
            return string.format("You exposed %s's secret before the court. It lost up to %d "
                .. "strength and %d loyalty.", house, T.secret_expose_weight, -T.secret_expose_loyalty)
        end
        local rec = (ICUI.SECRET_USE[e.key or ""] or {}).rec
        if rec then return string.format(rec, house, -T.secret_use_loyalty) end
        local cat = string.match(tostring(e.key), "^vote%.(.+)$")
        if not cat then return string.format("You used a secret on %s.", house) end
        return string.format("You used a secret on %s: its men voted your way on %s. It lost %d "
            .. "loyalty.", house, cat == IC.COUNCIL and "the war vote"
            or ("the " .. ICUI.law_cat_name(cat) .. " vote"), -T.secret_use_loyalty)
    end
    return nil
end

-- A WAR'S TARGET, by CA's own name for the faction.
function ICUI.war_target(key)
    return loc("factions_screen_name_" .. tostring(key), tostring(key))
end

-- A WAR VOTE'S LINES IN THE RECORD, `target` its faction's name. The player's
-- own proposal draws nothing: the council move's line already names the war,
-- and one move is one line.
function ICUI.war_law_text(e, house, target)
    if e.kind == "law_propose" then
        if e.slug == IC.CROWN then return nil end
        return string.format("%s proposed war on %s. The court will vote on it.", house, target)
    elseif e.kind == "law_pass" then
        return string.format("The vote on war with %s passed.", target)
    elseif e.kind == "law_fail" then
        return string.format("The vote on war with %s failed.", target)
    elseif e.kind == "law_win" then
        return string.format("You won a man of %s over on war with %s for %d influence.",
            house, target, e.n or 0)
    elseif e.kind == "law_push" then
        local level = ICUI.LAW_LEVEL[e.n or 0] or "pushes"
        if e.slug == IC.CROWN then
            return string.format("The Crown %s its side on war with %s.", level, target)
        end
        return string.format("%s %s its side on war with %s.", house, level, target)
    elseif e.kind == "law_overrule" then
        return string.format("You overruled the court on war with %s: it %s.", target,
            (e.n == 1) and "passed" or "failed")
    end
    return nil
end

-- The name of a move, and who it is aimed at once somebody has been named.
function ICUI.plot_label(plot_key, target)
    local plot = ICUI.plot_of(plot_key)
    if not plot then return tostring(plot_key) end
    if not target then return plot.name end
    if plot.target then
        return string.format("%s: %s", plot.name, ICUI.mission_place(plot_key, target))
    end
    local victim = IC.character_by_cqi(ICUI.player(), tonumber(target))
    return string.format("%s: %s", plot.name,
                         victim and ICUI.character_name(victim) or "?")
end

-- A MOVE'S EFFECT LINE AT THIS COURT'S PRICE. IC.PLOTS states the base number,
-- built once at load (and read by the preview); a government that changes the
-- loyalty an embezzlement costs (the Convoy Concern) is reworded here.
function ICUI.plot_effect(plot, faction)
    -- THE INSULT'S COUNT IS THE COURT'S RACE'S.
    if plot.key == "provoke" then
        return (string.gsub(plot.effect, "to %d+ turns",
            "to " .. IC.tune(faction, "plot_provoke_clock") .. " turns", 1))
    end
    -- THE WAIT IS A SETTING, frozen after this text was built at load.
    if plot.key == "council" then
        local n = IC.TUNE.war_prep_turns
        return (string.gsub(plot.effect, "declared %d+ turns? later",
            string.format("declared %d turn%s later", n, n == 1 and "" or "s"), 1))
    end
    if plot.key ~= "embezzle" then return plot.effect end
    return (string.gsub(plot.effect, "%-%d+ loyalty",
        "-" .. IC.tune(faction, "plot_embezzle_loyalty") .. " loyalty", 1))
end

-- WHAT IS MOVING AGAINST YOU, AND WHAT YOU CAN DO ABOUT IT. Live state only,
-- things a player can still do something about; the record is its own tab, so
-- history cannot push the one actionable line off the screen.
--
-- The warnings come FIRST and always: a plot list that pushed "House of Baal
-- breaks with you in 2 turns" off the top of the screen would be a tab that
-- stopped doing its job.
--
-- THE OFFERED PLOTS ARE BUILT FROM IC.PLOTS, never listed here, so a plot added
-- to the model appears on this tab with no second edit - and one that is removed
-- cannot leave a dead row behind.
function ICUI.draw_intrigue(panel, faction, court)
    ICUI.plot_keys = {}
    local slugs = ICUI.court_slugs(faction)

    -- THE WARNINGS RIDE ic_alert NOW, not a band of rows above the grid. Four
    -- cards deep leaves no room for a strip, and a clock counting down to a
    -- secession is not a move: it has no price and nothing to click.
    --
    -- THE MOST URGENT ONE, AND A COUNT OF THE REST. One line cannot hold four
    -- houses, and saying only the first would hide the other three - so the
    -- shortest clock speaks and the count says how much else is moving.
    local urgent, soonest, speaker, clocked = nil, nil, nil, {}
    for i = 1, #slugs do
        local house = court.houses[slugs[i]]
        local name = ICUI.house_name(slugs[i])
        if (house.clock or 0) > 0 then
            clocked[#clocked + 1] = slugs[i]
            if not soonest or house.clock < soonest then
                soonest, speaker = house.clock, slugs[i]
                urgent = string.format(
                    "%s breaks with you in %d turn%s.",
                    name, house.clock, house.clock == 1 and "" or "s")
            end
        elseif house.snubbed then
            -- A snub is the pressure BEFORE a clock starts. It never outranks a
            -- clock, so it only speaks when nothing is counting down, and it is
            -- not counted as moving.
            if not urgent then
                urgent = ICUI.snub_line(name, house.snub_key)
            end
        end
    end

    -- THE COLUMN HEADINGS, from the model's own category list.
    for col = 1, ICUI.PLOT_COLS do
        local key = "ic_plotcat_" .. col
        local words = string.upper(IC.PLOT_CATS[col].name)
        set_text(comp(key, panel), words)
        ICUI.fit_plate(comp(key, panel), key, words, ICUI.HEADING_CAP, false)
    end

    -- THE BEST MAN YOU HAVE, once rather than per card. A move's price is paid in
    -- one courtier's standing, so the question every card is silently asking is
    -- whether anybody the player may SEND could pay it.
    local richest, richest_civil = 0, 0
    for _, cand in ipairs(IC.candidates(faction)) do
        -- THE SAME MEN THE MODEL WILL ACCEPT, asked through the model. A rival
        -- house's man cannot carry out a move, so his standing is not money this
        -- tab may price against: counting it would draw a move in black that
        -- every man in the picker is then refused for.
      if IC.may_plot_as(faction, cand.cqi) then
        local has = IC.standing(faction, cand.cqi) or 0
        if has > richest then richest = has end
        -- AND THE BEST MAN WHO IS NOT COMMANDING AN ARMY, separately. A civil
        -- mission is refused to a general outright, so a court whose only rich
        -- courtier is in the field can pay for a knife and not for an errand -
        -- and one number could not say both.
        local ch = cand.character
        local general = false
        pcall(function() general = ch:has_military_force() == true end)
        if not general and has > richest_civil then richest_civil = has end
      end
    end

    for i = 1, #ICUI.PLOT_XY do
        local card = comp(ICUI.PLOT .. "_" .. i, panel)
        local plot = ICUI.plot_at[i] and ICUI.plot_of(ICUI.plot_at[i].key, faction)
        if card and plot then
            -- A GOLD MOVE (the weregild) is priced in the treasury, not in a
            -- courtier's influence.
            local cost = IC.plot_cost(plot.key, faction)
            local price = plot.gold and ICUI.gold(cost) or ICUI.cost(cost)
            local purse = plot.gold and IC.treasury(faction)
                          or IC.is_civil_mission(plot.key) and richest_civil
                          or richest
            local afford = purse >= cost
            -- CA'S OWN ART, at the path the move carries, INTO LAYER 0. This
            -- cell carries ONE layer, so set_face (which writes ICUI.FACE_INDEX,
            -- 1) writes nowhere: the pcall swallows it and the .twui.xml's
            -- default 1x1_blank_white stays, a white square on every card.
            -- set_crest is the one-layer square-icon helper. Check 21b pairs
            -- each helper's layer against each cell's layer count.
            ICUI.set_crest(card, "ic_plot_icon", plot.icon, ICUI.PLOT_ICON_PX)
            set_text(comp("ic_plot_name", card), plot.name)
            -- THE BLURB ACROSS ITS THREE CELLS, measured. twui never wraps.
            local cells = {}
            for k = 1, ICUI.PLOT_BLURB_LINES do
                cells[k] = comp(ICUI.PLOT_BLURB_KEYS[k], card)
            end
            -- WHAT IT DOES, THEN WHAT IT IS. The effect line is what the player
            -- decides on, so it goes FIRST: anything lost off the bottom of the
            -- card is the atmosphere and not the numbers. Check 20d measures
            -- the pair together for that reason.
            ICUI.fit_lines(cells, ICUI.plot_effect(plot, faction) .. " " .. plot.blurb)
            -- RED WHEN NOBODY YOU MAY SEND CAN PAY IT. Wrapped rather than
            -- rebuilt, so the standing icon inside the price survives the colour.
            set_text(comp("ic_plot_cost", card),
                     afford and price or ICUI.red(price))
            set_text(comp("ic_plot_go", card),
                     afford and "Plot" or ICUI.red("Plot"))
            -- Indexed by CARD, so a click needs no scroll offset and there is no
            -- way for a paged list to open the wrong move.
            ICUI.plot_keys[i] = {plot = plot.key}
        end
    end

    -- A WARNED MOVE LANDS NEXT TURN, sooner than any clock can run out, so it
    -- speaks first and the clocks join the count.
    local plot_line = ICUI.plot_alert(faction)
    if plot_line then
        urgent = plot_line
        speaker = IC.agenda(faction).plot.slug
    end
    -- PARTIES, NOT LINES: every other party with a clock running. The one
    -- speaking is not "more", whether it speaks with its clock or its plot.
    local others = 0
    for _, slug in ipairs(clocked) do
        if slug ~= speaker then others = others + 1 end
    end

    ICUI.fill_rows(panel, {}, "intrigue")
    if urgent and others > 0 then
        return string.format("%s (%d more %s moving.)", urgent, others,
                             others == 1 and "party is" or "parties are")
    end
    return urgent or ""
end


-- A CONFEDERATE PARTY HAS NO ROLLED NAME: IC.news stores its origin key
-- ("azgorh"), so it is named by its hall here.
local function news_party(v, fallback)
    if not v or v == "-" then return fallback end
    local hall = IC.faction_for_origin(v)
    if hall then return loc("factions_screen_name_" .. hall, v) end
    return v
end

-- A LINE OF NEWS from another court, named at draw time: a loc call from the
-- turn handler that recorded it would be a turn-1 crash.
function ICUI.news_text(n)
    local who = loc("factions_screen_name_" .. tostring(n.faction), tostring(n.faction))
    local a = news_party(n.a, "a party")
    local b = news_party(n.b, "another party")
    if n.kind == "secede" then
        return string.format("%s: %s broke away in rebellion.", who, a)
    elseif n.kind == "dissolve" then
        return string.format("%s: %s dissolved and left the court.", who, a)
    elseif n.kind == "splinter" then
        return string.format("%s: %s split from the ruler's own party.", who, a)
    elseif n.kind == "feud" then
        return string.format("%s: %s began a feud with %s.", who, a, b)
    elseif n.kind == "murder" then
        return string.format("%s: a man of %s died at the hands of %s.", who, a, b)
    elseif n.kind == "demand_met" then
        return string.format("%s: the ruler granted %s's demand.", who, a)
    elseif n.kind == "demand_refused" then
        return string.format("%s: the ruler refused %s's demand.", who, a)
    elseif n.kind == "war" then
        -- `b` IS THE TARGET'S FACTION KEY, not a party.
        return string.format("%s: the court voted for war on %s.", who,
                             loc("factions_screen_name_" .. tostring(n.b), tostring(n.b)))
    end
    return nil
end

-- THE RECORD, on its own tab. A different question from Intrigue: not what is
-- happening, but what has happened.
function ICUI.draw_log(panel, faction, court)
    local all = {}
    local log = court.log or {}
    for i = 1, #log do
        local text = ICUI.intrigue_text(log[i])
        if text then
            all[#all + 1] = {turn = log[i].turn or 0, own = 1, at = i, text = text,
                             slug = log[i].slug, icon = ICUI.crest(log[i].slug)}
        end
    end
    -- AND NEWS FROM THE COURTS THIS FACTION HAS MET.
    local news = court.news or {}
    for i = 1, #news do
        local text = ICUI.news_text(news[i])
        if text then
            -- THAT COURT'S FLAG: the Crown's emblem read for its own faction.
            all[#all + 1] = {turn = news[i].turn or 0, own = 0, at = i, text = text,
                             icon = news[i].faction
                                    and IC.house_icon(IC.CROWN, news[i].faction) or nil}
        end
    end
    -- NEWEST FIRST. Oldest-first puts the thing that just happened at the bottom
    -- of a full page, where the player has to go looking for it. On one turn
    -- the court's own record comes before the news.
    table.sort(all, function(x, y)
        if x.turn ~= y.turn then return x.turn > y.turn end
        if x.own ~= y.own then return x.own > y.own end
        return x.at > y.at
    end)
    local lines = {}
    -- WHOSE LINE IT IS, AT A GLANCE: the party's crest on its colour, as the
    -- Petitions tab draws its rows.
    for i = 1, #all do
        local a = all[i]
        lines[i] = {tostring(a.turn), ICUI.units(a.text), "", "", "",
                    icon = a.icon, icon_kind = a.icon and "crest" or nil, plate = a.slug}
    end
    if #lines == 0 then
        lines[1] = {"-", "Nothing is recorded yet. Fill an office and "
                    .. "the parties will take notice.", "", "", ""}
    end
    ICUI.fill_rows(panel, lines, "log")
    return ""
end

-- THE HELP PAGE: a topic list and a page. Twui text never wraps, so a line is
-- a cell.
-- A {name} in a line is a number read from the model when the page draws:
-- IC.TUNE's own entry, or one of the few counts help_vars adds. The harness
-- fails a name the model does not have, and tools/gen_ic_ui.py measures every
-- line at its widest against the row.
ICUI.HELP_TITLE = "How the court works"
-- A {@name} IN A LINE IS A PICTURE, filled when the page draws the way a {name} is a
-- number: one of these, or a move's own card picture by its key (IC.PLOTS), so
-- no move's path is copied here. A point starts with one - its marker, the
-- picture of what the point is about, and CA's own Chaos Dwarf bullet (the
-- faction-select screen's) when it is about nothing in particular; a line
-- indented with spaces carries on the point above and has none. A name no
-- picture answers stays on screen as written, and the harness fails it.
ICUI.HELP_ICONS = {
    bullet   = "ui/frontend ui/faction_bullets/bullet_chd_tower_of_zharr.png",
    court    = ICUI.TRAIT_ICON,
    trait    = ICUI.TRAIT_ICON,
    party    = "ui/skins/default/icon_politician.png",
    influence = ICUI.COST_ICON,
    loyalty  = ICUI.LOYALTY_ICON,
    secure   = ICUI.LOYALTY_ICON,
    gold     = ICUI.GOLD_ICON,
    gift     = ICUI.GOLD_ICON,
    turns    = ICUI.TURNS_ICON,
    crown    = ICUI.BAND_ICON,
    offices  = "ui/skins/default/icon_offices.png",
    governor = "ui/skins/default/icon_governor.png",
    province = "ui/campaign ui/effect_bundles/settlement.png",
    confed   = "ui/campaign ui/effect_bundles/confederation.png",
    petition = "ui/campaign ui/effect_bundles/diplomacy.png",
    rebel    = "ui/campaign ui/effect_bundles/cotw_force_rebellion.png",
    death    = "ui/skins/default/icon_killed_small.png",
    battle   = "ui/skins/default/icon_stat_attack.png",
    level    = "ui/skins/default/icon_level_up.png",
    settings = "ui/skins/default/icon_options.png",
}

function ICUI.help_icon(name)
    local move = ICUI.plot_of(name)
    return ICUI.HELP_ICONS[name] or (move and move.icon) or nil
end
ICUI.HELP = {
    {title = "The court", icon = "court", lines = {
        "{@party}Every lord and hero belongs to a party. Yours is the Crown and the others are rivals.",
        "{@crown}Your faction leader and every legendary lord or hero always sit with the Crown.",
        "{@trait}Other men sit with the party of their former trade. A man whose party is not at court sits with the Crown.",
        "{@trait}Rival parties are chosen at random on turn one. Each has a name, two party traits and a leader with his own trait.",
        "{@trait}Every man also has a culture, from the place he grew up. It shapes how he governs and how he votes on some laws.",
        "{@bullet}A party's strength comes from the seats it holds, the provinces it governs and the influence of its men.",
        "{@crown}A party's share is its strength as a part of the whole court. The Crown's share is your control of the court.",
        "{@bullet}Each party card shows its share and loyalty. Choose a rival's card and use the action bar below.",
        "{@confed}A confederated Chaos Dwarf house joins as its own party with roughly its former loyalty. Its men sit with it.",
        "{@court}Court: the parties and the Crown. {@offices}Offices: the seats. {@governor}Governors: your provinces. {@rumour}Intrigue: moves you can pay for.",
        "{@bullet}Record: events, newest first. {@petition}Petitions: the parties' demands and offers. {@crown}Laws: the realm's laws and votes.",
        "{@bullet}A marked tab needs your attention. The Iron Court button glows while anything needs an answer.",
    }},
    {title = "Influence", icon = "influence", lines = {
        "{@influence}Each man has his own influence. He needs it to hold office and spends it on Intrigue moves.",
        "{@turns}Every man earns {@influence}{influence_trickle} a turn while he is not leading an army. A lord leading an army earns {@influence}{influence_trickle_general}.",
        "{@offices}A seat pays its tier's wage every turn. A governor earns {@influence}{governor_income} a turn.",
        "{@battle}Winning a battle pays the victor, more for a better victory. Taking a settlement pays {@influence}{settlement_influence} and each rank gained pays {@influence}{rank_influence}.",
        "{@level}A lord or hero recruited during the campaign starts with influence based on his rank:",
        "    {@influence}{low_influence} up to rank {low_rank}, rising with each rank to {@influence}{top_influence} at rank {top_rank}.",
        "{@bullet}Recruit lords and heroes through the usual recruitment panel. The court has no separate recruits.",
        "{@bullet}Influence never falls below zero. Failed moves still cost influence.",
    }},
    {title = "Loyalty", icon = "loyalty", lines = {
        "{@loyalty}Party loyalty runs from 0 to 100 and starts at {loyalty_start}.",
        "{@offices}Each seat or province it holds: +{loyalty_gain_office} a turn. No seat at court: {loyalty_drift_none} a turn.",
        "{@offices}An outsider in a seat the party claims: {loyalty_affinity_snub} a turn and {loyalty_snubbed} at once when you seat him.",
        "{@trait}Its two party traits and its leader's trait affect loyalty each turn. Hover a trait to see the current change.",
        "{@offices}Seating one of its men: +{loyalty_appointed} once. Dismissing one of its officers: {loyalty_dismissed}. A term ending costs nothing.",
        "{@death}One of its men dying: {loyalty_member_died}. {@battle}One of its men winning a battle: +{loyalty_battle_won}.",
        "{@loyalty}Hover a party's loyalty on its card to see this turn's change, line by line.",
        "{@loyalty}You are warned at {loyalty_warn} loyalty or below. Each card shows the party's mood or what it is doing now.",
    }},
    {title = "Offices", icon = "offices", lines = {
        "{@offices}The court has {seats} seats in {tiers} tiers. Higher tiers pay more.",
        "{@level}To take a seat, a man needs the rank and influence shown on its card:",
        "    The lowest tier asks rank {low_rank} and {@influence}{low_influence} influence. The highest asks rank {top_rank} and {@influence}{top_influence}.",
        "{@turns}A term lasts {term_turns} turns. The man then steps down at no cost and must wait {renew_wait} turns to return to that seat.",
        "{@party}Every seat has a party claim. Its own man pleases that party. An outsider angers it every turn.",
        "{@bullet}An empty seat has no cost and gives no bonus.",
        "{@bullet}Fill Empty Seats chooses eligible men with the most influence. It reserves claimed seats for their party's men.",
        "{@bullet}Fill a seat by hand to choose anyone you like.",
        "{@influence}A man who falls below his seat's influence loses the seat: at once if he spent it, next turn if a rival took it.",
        "{@unseat}A sabotaged seat keeps its holder but loses its effect for a few turns.",
    }},
    {title = "Governors", icon = "governor", lines = {
        "{@governor}Any man without a post can govern a province, regardless of rank or influence. A man can hold only one post.",
        "{@province}The Governors tab opens onto the map. Click a province's pin, or its check in the list, to choose its governor.",
        "{@level}A governor adds control based on his rank. From rank {gov_rank_income_per}, he also adds income.",
        "{@party}His culture has benefits and a drawback. On the Old World map they grow at home and another culture's home loses Control.",
        "{@governor}A lord leading an army must be in his province to give governor bonuses. Other governors can serve from anywhere.",
        "{@province}Appoint a governor to issue edicts. Until then, the province's edict buttons are greyed out.",
        "{@loyalty}Every province has a loyalty, starting at {prov_loyalty_start}. Governed by a content party: +{prov_gain_governed} a turn. No governor: {prov_drift_none}.",
        "{@rebel}Governed by a party that is counting down to leave you: {prov_drift_angry} a turn.",
        "{@rebel}A party that leaves takes every province its men govern and any at {prov_defect_floor} loyalty or below.",
        "{@crown}Your capital's province never leaves. {@circuit}Use Ride the Circuit on Intrigue to raise every province's loyalty at once.",
        "{@bullet}A governorship adds to his party's strength: one per {levels_per_weight} settlement levels you hold in his province, never less than one.",
        "{@bullet}A new governor starts at zero strength and gains {gov_weight_per_turn} a turn until he reaches that amount.",
    }},
    {title = "The Crown", icon = "crown", lines = {
        "{@crown}The Crown's share measures your control. The box below the dial shows your share, control band and its effects.",
        "{@crown}There are five bands, from An Iron Grip on the Court down to The Court Is Not Yours.",
        "    The high bands add control and income and cut upkeep. The low ones take control away and raise upkeep.",
        "{@bullet}Your share rises as Crown men gain seats, provinces and influence.",
        "{@bullet}It falls as rivals gain strength or as Crown men lose seats, provinces or influence.",
        "{@rebel}While the Crown's share is below {pressure_below}%, the strongest rival may start a countdown to leave each turn, whatever its loyalty.",
        "{@secure}Secure Loyalty protects a party from this pressure.",
        "{@rebel}At {splinter_loyalty} Crown loyalty or below, your party begins to split. After a warning, some of its men form a new rival party.",
    }},
    {title = "Governments", icon = "crown", lines = {
        "{@crown}Your government appears in the Crown's box. Each government bends the court's rules and gives a faction effect.",
        "{@party}Most parties have a government. A rival leading with {gov_drift_share}% of the court or more draws the court toward its own.",
        "{@turns}After {gov_pressure_line} turns of that, the party asks on the Petitions tab. Unanswered, it is accepted. Hold costs {@influence}{gov_hold_cost} and more each time.",
        "{@loyalty}Accepting pleases the new government's party and angers the old one's. Holding angers the party that asked.",
        "{@bullet}Below {gov_drift_share}%, a leader draws the court toward the Conclave. A leader with no government, such as the Crown, stops it.",
        "{@influence}New Government lets you choose a government for {@influence}{gov_force_cost}. You must then wait {gov_force_cooldown} turns to change again.",
        "{@party}Your deeds raise party renown. Victories raise the Legion and Hell-Forge rituals raise the Forge.",
        "{@bullet}Tower rites and temples raise the Priesthood. Slaves and razed settlements raise the Chain.",
        "{@bullet}Convoys raise the Road. Research raises the Tower.",
        "{@turns}This renown counts toward a party's share and fades each turn.",
        "{@bullet}At {renown_join_line} renown, a party outside your court can join with your next recruited lord.",
        "{@bullet}Government payments leave each man enough influence to keep his seat.",
    }},
    {title = "Intrigue", icon = "rumour", lines = {
        "{@influence}The man making a move pays its influence cost whether it works or fails.",
        "{@bullet}Each card shows the move's cost and effect. Choose a man to carry it out. His button shows his chance of success.",
        "{@bullet}More influence than his target improves a man's chance. He is shown in red if paying would cost him his seat.",
        "{@bullet}Success chances range from {plot_chance_min}% to {plot_chance_max}%.",
        "{@bullet}Moves on a man: {@bribe}bribe him, {@discredit}discredit him, {@rumour}spread rumours, or {@murder}arrange an accident at the forge.",
        "{@bullet}Moves on a party: {@provoke}provoke it or {@purge}purge it. Moves on its posts: {@unseat}strike its seats or {@recall}recall its governors.",
        "{@bullet}Bonds: {@oath}swear a blood-oath, {@patron}stand as a man's patron, {@kinsman}name him kinsman, or {@pledge}pledge the forge to his party.",
        "{@bullet}Errands: {@embezzle}embezzle from the vaults, {@feast}hold a feast, {@audience}hold court, or {@circuit}ride the circuit of your provinces.",
        "{@bullet}Missions: {@envoy}send an envoy to work in one of your provinces for a few turns or {@diplomats}send diplomats to a faction you have met.",
        "{@loyalty}A failed move costs {plot_fail_loyalty} loyalty with the target party. They know what you tried.",
        "{@crown}Only Crown men can act. A man sent on an errand or a mission must not be leading an army.",
        "{@bullet}On the Court tab, a chosen rival's bar offers {@provoke}Provoke, {@gift}Send a Gift, {@secure}Secure Loyalty, {@purge}Purge and {@dig}Use a Secret.",
        "{@dig}Dig for Secrets tries to find a secret on a man's party, for {@influence}{plot_dig_cost}. You hold one per party until you spend it.",
        "{@bullet}Use a Secret wins their votes, ends a demand or scheme or stops a countdown for {favour_secure_turns} turns: {secret_use_loyalty} loyalty. Expose hurts more.",
    }},
    {title = "Petitions", icon = "petition", lines = {
        "{@petition}The parties ask things of you. Answer them on the Petitions tab.",
        "{@offices}A demand asks for a named post for one of the party's men. Grant it: +{party_demand_met} loyalty. Refuse it: {party_demand_refused} less.",
        "{@turns}You have {party_demand_turns} turns to answer a demand. It lapses at no cost once it can no longer be granted.",
        "{@gold}A party at {party_offer_line} loyalty or more may offer gold, influence, calm in the court or troops.",
        "    Accepting costs {party_offer_envy} loyalty with every other rival party. Declining costs nothing.",
        "{@turns}An offer lapses after {party_offer_turns} turns.",
        "{@battle}A claimed seat or equal shares can start a feud. For {party_feud_turns} turns, the two parties strike at each other.",
        "{@bullet}Back one side: +{arbit_side_loyalty} to it and as much off the other. Make Peace: gold for +{arbit_peace_loyalty} to both. Either ends the feud.",
        "{@bullet}A card warns you a turn before a rival strikes at your men's lives, seats or governors. Rumours and discredit come unwarned.",
        "{@province}A province new to your court draws up to {claim_max} claims on its governorship, one per rival party.",
        "{@party}The claimants: the party whose man took it, the party whose people live there, then the largest parties.",
        "{@turns}Grant: +{claim_granted} loyalty, {claim_passed} to the other claimants. Refuse: {claim_refused}. Unanswered for {claim_turns} turns, the largest wins.",
    }},
    {title = "Leaving the court", icon = "rebel", lines = {
        "{@rebel}A party with {secede_share}% of the court or more and {secede_loyalty} loyalty or less begins a countdown of {secede_turns} turns.",
        "{@turns}Its card shows the turns left. Raise its loyalty or cut its share to stop it.",
        "{@turns}No party can leave your court in the campaign's first {grace_turns} turns.",
        "{@rebel}A countdown you provoked or one the Crown's low share started runs at any loyalty.",
        "{@death}A party whose loyalty reaches {secede_break} leaves at the next turn start, with no countdown.",
        "{@province}It takes provinces its men govern, any at {prov_defect_floor} loyalty or below, and more with a larger share. Your capital is safe.",
        "{@battle}Up to {rebel_lords_max} of its lords rise with armies of {rebel_units} units and up to {rebel_heroes_max} of its heroes follow them.",
        "{@rebel}The rebels declare war at once and march against you. Every Chaos Dwarf court distrusts them.",
        "{@bullet}A bribe, Secure Loyalty, the Pledge of the Forge or a party's offer of calm stops a countdown. A purge that works ends the party.",
        "{@bullet}A party with no men and nothing to take dissolves.",
        "{@battle}Armies led by a rival party's lords lose {army_restless_lead} leadership while it has {secede_loyalty} loyalty or less and {army_wavering_lead} while it counts down.",
    }},
    {title = "Settings", icon = "settings", lines = {
        "{@settings}The court's numbers are set once per campaign from the mod's settings: Gentle, Default, Harsh, Political Chaos or Custom.",
        "{@settings}These pages show the numbers used by your current campaign.",
        "{@settings}In single player you can turn most Systems switches on or off at any time.",
    }},
    {title = "Laws", icon = "crown", lines = {
        "{@crown}The realm has four kinds of law, with one of each in force. Changing a law requires a court vote.",
        "{@bullet}Choose a law on the Laws tab to read it. Propose it for {@influence}{law_propose_cost}.",
        "{@party}Each man's influence counts toward his party's vote. Parties vote for, against or by loyalty.",
        "{@party}A man whose culture has a view on a law votes that view whatever his party does.",
        "{@loyalty}A party with no stake votes with you from {law_loyal_line} loyalty and against you below {law_disloyal_line}.",
        "{@turns}A vote runs {law_vote_turns} turns. Parties put their own laws to the court. The tab is marked until you answer.",
        "{@influence}Push your side slightly, strongly or fully, for {@influence}{law_push_1}, {law_push_2} or {law_push_3}.",
        "{@bullet}A push makes a party's men who vote its way count for more. Parties with a stake push too when they are losing.",
        "{@influence}Win a man over for about half his influence. A cautious man costs more and a man against you double.",
        "{@bullet}A man you win over keeps his new side for the whole vote.",
        "{@influence}Pass now or Fail now decides the vote for {@influence}{law_overrule_cost}. The losing parties resent it.",
        "{@bullet}Your party's men pay every cost. Spending their influence reduces their votes.",
    }},
    {title = "The War Council", icon = "crown", lines = {
        "{@crown}The war council is a court vote on war with a faction that borders you. One war vote runs at a time.",
        "{@party}A party with {war_party_share}% of the court or more may propose a war. {@council}You propose one with Call the War Council on Intrigue.",
        "{@turns}A vote runs {law_vote_turns} turns. Men vote with their influence as on a law. You can push your side or win men over.",
        "{@battle}A passed vote plans the war. The court declares it {war_prep_turns} turns later. One war is planned at a time.",
        "{@influence}Pass now or Fail now decides the vote for {@influence}{law_overrule_cost} or {@gold}{war_overrule_gold}.",
        "{@petition}A planned war waits on the Petitions tab. Call it off there for the same two prices or declare it early for free.",
        "{@loyalty}Overruling a vote or calling off a war: {law_overrule_loyalty} loyalty to every party on the losing side.",
        "{@rebel}A war you declare without the court: {war_bypass_loyalty} loyalty to the parties against it, +{war_bypass_gain} to those for it.",
        "{@rebel}Declaring war on the target of an open vote ends the vote: {war_bypass_loyalty} loyalty to the parties against it, nothing to those for it.",
        "{@bullet}Peace you make: -{war_peace_loyalty} loyalty to the parties for war, +{war_peace_loyalty} to those against it.",
        "{@bullet}A treaty with the target ends its vote or its planned war. The parties that wanted the war lose loyalty.",
        "{@turns}No war vote opens in the court's first {grace_turns} turns or while a truce from the campaign's start holds.",
        "{@bullet}Rival courts hold war councils too and declare the wars they pass. They never vote for war on a player or on their own kind.",
        "{@party}Each party's side comes from facts: trade or a border with you, fewer or more armies than yours, kin, or an old foe.",
    }},
}
-- THE SHARED TEXT, kept: ICUI.use_race builds each race's page from it through
-- the race's HELP_SWAP, and its marker from art.bullet.
ICUI.HELP_BASE = ICUI.HELP
ICUI.HELP_BULLET = ICUI.HELP_ICONS.bullet

function ICUI.help_for(r)
    local swap = r.HELP_SWAP
    if not swap then return ICUI.HELP_BASE end
    local out = {}
    for i, topic in ipairs(ICUI.HELP_BASE) do
        local lines = {}
        for _, line in ipairs(topic.lines) do
            local s = swap[line]
            if s == nil then lines[#lines + 1] = line
            elseif s then lines[#lines + 1] = s end
        end
        out[i] = {title = topic.title, icon = topic.icon, lines = lines}
    end
    return out
end

-- The numbers a help line may name: every number in IC.TUNE, and the court's
-- counts and the ends of the seat ladder.
function ICUI.help_vars(faction)
    local R = IC.R(faction)
    local vars = {}
    -- THROUGH IC.tune: a government changes some of these numbers, and the
    -- Settings topic promises every figure here is this campaign's.
    for k, v in pairs(IC.TUNE) do
        if type(v) == "number" then vars[k] = IC.tune(faction, k) end
    end
    -- THE WEIGHT RULE IN THE PLAYER'S TERMS: levels per point of weight.
    vars.levels_per_weight = IC.TUNE.gov_levels_per_weight
    vars.seats = #R.OFFICES
    vars.tiers = #R.TIERS
    -- THE THREE SUPPORT LEVELS, by name.
    for i = 1, #IC.TUNE.law_push_cost do vars["law_push_" .. i] = IC.TUNE.law_push_cost[i] end
    local low, high = nil, nil
    for _, t in ipairs(R.TIERS) do
        if not low or IC.tier_rank(t) < IC.tier_rank(low) then low = t end
        if not high or IC.tier_rank(t) > IC.tier_rank(high) then high = t end
    end
    if low then
        vars.low_rank, vars.low_influence = IC.tier_rank(low), IC.tier_influence(low)
        vars.top_rank, vars.top_influence = IC.tier_rank(high), IC.tier_influence(high)
    end
    return vars
end

-- A NAME THE MODEL DOES NOT HAVE IS LEFT AS WRITTEN, braces and all, so it
-- shows on screen rather than as a silent blank - and the harness fails it.
-- A NUMBER THE MODEL FILLS IS PICKED OUT in the colour the sorted column's
-- heading wears: the figures are what a player comes to the page for.
function ICUI.help_fill(line, vars)
    line = string.gsub(line or "", "{@([%w_]+)}", function(name)
        return ICUI.help_icon(name) and string.format("[[img:%s]][[/img]]", ICUI.help_icon(name)) or nil
    end)
    line = string.gsub(line, "{(%w[%w_]*)} turns", function(key)
        local v = vars[key]
        if type(v) ~= "number" then return nil end
        return string.format("[[col:%s]]%s[[/col]] turn%s", ICUI.SORT_LIT, tostring(v), v == 1 and "" or "s")
    end)
    return (string.gsub(line, "{(%w[%w_]*)}", function(key)
        local v = vars[key]
        if type(v) ~= "number" then return nil end
        return string.format("[[col:%s]]%s[[/col]]", ICUI.SORT_LIT, tostring(v))
    end))
end

-- THE PAGE'S CELLS. As many topic buttons and lines as the generator lays out;
-- a topic or a line past them is a harness failure, not a silent cut.
ICUI.HELP_SLOTS = 14
-- ONE PER LINE: check_lua_undeclared reads a multiple assignment's later
-- targets as undeclared globals.
ICUI.HELP_TOPIC_KEYS = {}
ICUI.HELP_LINE_KEYS = {}
ICUI.HELP_TOPIC_INDEX = {}
ICUI.HELP_CELLS = {"ic_help_box", "ic_help_rule", "ic_help_head"}
for _i = 1, ICUI.HELP_SLOTS do
    ICUI.HELP_TOPIC_KEYS[_i] = "ic_help_topic_" .. _i
    ICUI.HELP_LINE_KEYS[_i] = "ic_help_line_" .. _i
    ICUI.HELP_TOPIC_INDEX["ic_help_topic_" .. _i] = _i
    ICUI.HELP_CELLS[#ICUI.HELP_CELLS + 1] = "ic_help_topic_" .. _i
    ICUI.HELP_CELLS[#ICUI.HELP_CELLS + 1] = "ic_help_line_" .. _i
end
-- THE TOPIC ON SCREEN. Kept across closes: a player reading Offices who shuts
-- the panel to look at the map comes back to Offices.
ICUI.help_page = 1

function ICUI.draw_help(panel, faction)
    -- THE LISTS' ROWS ARE NOT THIS PAGE'S: hidden, and the pager with them.
    ICUI.fill_rows(panel, {}, "help")
    local page = ICUI.help_page
    if not ICUI.HELP[page] then page = 1 end
    ICUI.help_page = page
    for i, key in ipairs(ICUI.HELP_TOPIC_KEYS) do
        local c = comp(key, panel)
        local topic = ICUI.HELP[i]
        if c then
            show(c, topic ~= nil)
            -- LIT LIKE A TAB, with the tab's own two plates and ink.
            ICUI.light_plate(c, i == page, topic and (ICUI.help_fill("{@" .. tostring(topic.icon)
                .. "}", {}) .. topic.title) or "")
        end
    end
    local head = comp("ic_help_head", panel)
    set_text(head, ICUI.help_fill("{@" .. tostring(ICUI.HELP[page].icon) .. "}", {})
                   .. ICUI.HELP[page].title)
    ICUI.fit_plate(head, "ic_help_head", ICUI.HELP[page].title, ICUI.HEADING_CAP, true, 1)
    local vars = ICUI.help_vars(faction)
    local lines = ICUI.HELP[page].lines
    for i, key in ipairs(ICUI.HELP_LINE_KEYS) do
        local c = comp(key, panel)
        if c then
            set_text(c, lines[i] and ICUI.help_fill(lines[i], vars) or "")
            show(c, lines[i] ~= nil)
        end
    end
    return ""
end

-- NO GOVERNOR, NO EDICT: a province with no governor has its edict buttons
-- greyed, the way the engine draws an incomplete province.
--
-- NO SCRIPT CALL LOCKS AN EDICT. They are provincial_initiative_records, which
-- cm:toggle_initiative_script_locked does not reach (it takes an initiative
-- SET, and no set holds an edict), and CA documents no other call. So this is
-- the player's own buttons only: CA's edict stack in the campaign HUD, one
-- child per edict slot, each with active / inactive / selected /
-- selected_inactive states - the inactive pair is how the engine draws an
-- incomplete province. Nothing in the model changes, which is also why this is
-- safe in multiplayer: each machine greys its own HUD.
--
-- THE TOOLTIP IS NOT TOUCHED. A HUD button's tooltip cannot be read back
-- (GetTooltipText hard-crashes on one), so a reason written into it could never
-- be taken off again. The reason is a note beside the stack (ICUI.edict_note)
-- and the help page's Governors topic.
-- BL_parent, CAPITALISED: the name the running HUD answers to (walked through
-- the bridge). hud_campaign.twui.xml spells it bl_parent, which finds nothing.
ICUI.EDICT_STACK = {"hud_campaign", "BL_parent", "stack_incentives"}
ICUI.EDICT_GREY = {active = "inactive", hover = "inactive", down = "inactive",
                   selected = "selected_inactive", down_off = "selected_inactive"}
ICUI.EDICT_LIVE = {inactive = "active", selected_inactive = "selected"}
-- WHEN AFTER THE SELECTION. The engine fills the stack for the settlement it
-- has just selected; CA re-applies its own commandment override 0.1s after the
-- panel opens, for the same reason. The second pass catches a slower fill.
ICUI.EDICT_DELAYS = {0.1, 0.5}
ICUI.edicts_greyed = false
-- THE REASON, beside the grey buttons. The buttons' tooltip is CA's edict
-- layout and ignores SetTooltipText - tried live - so it is a note of its own,
-- a child of the stack so it goes when the stack does. Measured live at
-- 1920x1080: the stack is 71x62 at 245,1020 and nothing is drawn right of it.
--
-- ITS OWN FILE, on the Hell-Forge's bronze plate with CA's governor icon: the
-- standing plate's underlay draws nothing there, leaving bare letters on the
-- HUD's trim.
--
-- SIZED OFF WidthOfTextLine, NOT TextDimensionsForText. Measured live on this
-- plate: 327 against 376 for the words, 356 against 409 with the icon, and the
-- drawn text measures ~326, so TextDimensionsForText leaves 50px of nothing.
-- EDICT_NOTE_BORDER is the fraction of the words' width added as border, half
-- at each end, and the words are left-aligned that far in so the engine's
-- centring cannot shift them.
-- EDICT_NOTE_GAP -2: button_edicts_frame.png's art ends at x 69 of its 71.
ICUI.EDICT_NOTE = "derpy_ic_edict_note"
ICUI.PATH_EDICT_NOTE = "ui/campaign ui/derpy_ic_edict_note"
ICUI.EDICT_NOTE_TEXT = "[[img:ui/skins/default/icon_governor.png]][[/img]]"
    .. "Appoint a governor to issue edicts"
ICUI.EDICT_NOTE_H = 30
ICUI.EDICT_NOTE_GAP = -2

-- EVERY EDICT BUTTON ON SCREEN, or none. They are not the stack's children: the
-- running edict's button is, and every choice sits two levels down in
-- clip_parent > stack_background, beside furniture (stack_arrow, icon_pending).
-- So the whole stack is walked and a button is anything named button_<key>.
-- string.sub AND NOT string.find(id, "^button_"): WH3's find returns no values
-- at all for an anchored pattern (check_lua_api flags it).
function ICUI.edict_buttons()
    local out = {}
    local ok, stack = pcall(function()
        return find_uicomponent(core:get_ui_root(), unpack(ICUI.EDICT_STACK))
    end)
    if not ok or not stack then return out end
    local function walk(c)
        for i = 0, c:ChildCount() - 1 do
            local k = UIComponent(c:Find(i))
            if k then
                if string.sub(tostring(k:Id()), 1, 7) == "button_" then
                    out[#out + 1] = k
                else
                    walk(k)
                end
            end
        end
    end
    pcall(walk, stack)
    return out
end

-- WHAT THIS PROVINCE'S EDICTS SHOULD BE, for this machine's player:
-- "grey" with no governor, "live" governed and wholly his, and nil where the
-- court has no say - somebody else's settlement, no court, or a province he
-- does not wholly hold, whose lock is the engine's own and not ours to lift.
function ICUI.edict_verdict(region)
    local me = ICUI.player()
    if not me or not region or not ICUI.court_player() then return nil end
    -- READ, NEVER CREATE: IC.court makes a court for any key it is handed.
    local court = IC.state[me]
    if not court or not IC.court_rolled(me, true) then return nil end
    local ok, verdict = pcall(function()
        if region:is_null_interface() then return nil end
        if region:owning_faction():name() ~= me then return nil end
        local province = region:province_name()
        if not province or province == "" then return nil end
        if not court.govs[province] then return "grey" end
        local list = region:province():regions()
        for i = 0, list:num_items() - 1 do
            if list:item_at(i):owning_faction():name() ~= me then return nil end
        end
        return "live"
    end)
    if not ok then return nil end
    return verdict
end

-- THE GREY THAT HOLDS. A state set on these buttons does not last: the engine
-- drives their states itself (hover and its own refreshes), and they go back to
-- "active" a moment later, disabled still. A shader set on ALL states,
-- text included, is the look whatever state the engine picks. The Exchange's
-- EX.set_off uses the same documented technique and values. The court's own
-- opener greys through here too, between turns.
function ICUI.grey_look(c, grey)
    if grey then
        c:ShaderTechniqueSet("set_greyscale_t0", true, true)
        c:ShaderVarsSet(1, 0.6, 0, 0, true, true)
    else
        c:ShaderTechniqueSet("normal_t0", true, true)
    end
end

-- SHOW OR HIDE THE NOTE. Found again every time rather than held: the engine
-- owns the stack and may rebuild its children between selections.
function ICUI.edict_note(show)
    local ok, stack = pcall(function()
        return find_uicomponent(core:get_ui_root(), unpack(ICUI.EDICT_STACK))
    end)
    if not ok or not stack then return nil end
    local note = comp(ICUI.EDICT_NOTE, stack)
    if not show then
        if note then pcall(function() note:SetVisible(false) end) end
        return note
    end
    if not note then
        pcall(function() stack:CreateComponent(ICUI.EDICT_NOTE, ICUI.PATH_EDICT_NOTE) end)
        note = comp(ICUI.EDICT_NOTE, stack)
        if not note then return nil end
        ICUI.race_plate(note)
    end
    pcall(function()
        local x, y = stack:Position()
        local w, h = stack:Dimensions()
        ICUI.fit_words(note, ICUI.EDICT_NOTE_TEXT, ICUI.EDICT_NOTE_H)
        note:MoveTo(x + w + ICUI.EDICT_NOTE_GAP, y + math.floor((h - ICUI.EDICT_NOTE_H) / 2))
        note:SetVisible(true)
    end)
    return note
end

function ICUI.apply_edict_lock(region)
    local verdict = ICUI.edict_verdict(region)
    ICUI.edict_note(verdict == "grey")
    if verdict == "grey" then
        -- BY ID, and only a button that was live: one the engine
        -- had already made inactive is its own lock, so the court neither
        -- touches it nor counts it as its own to give back. Ids add up across
        -- passes - the 0.5s pass finds the 0.1s pass's buttons already grey.
        local mine = ICUI.edicts_greyed or {}
        for _, c in ipairs(ICUI.edict_buttons()) do
            pcall(function()
                local id = c:Id()
                local to = ICUI.EDICT_GREY[c:CurrentState()]
                if not to and not mine[id] then return end
                if to then c:SetState(to) end
                c:SetDisabled(true)
                ICUI.grey_look(c, true)
                mine[id] = true
            end)
        end
        ICUI.edicts_greyed = next(mine) and mine or false
    elseif verdict == "live" and ICUI.edicts_greyed then
        -- ONLY WHAT THIS GREYED is given back, and only in a province the
        -- player wholly holds: anywhere else an inactive button is the
        -- engine's, and lighting it would offer an edict it will refuse.
        local mine = ICUI.edicts_greyed
        for _, c in ipairs(ICUI.edict_buttons()) do
            pcall(function()
                if not mine[c:Id()] then return end
                local to = ICUI.EDICT_LIVE[c:CurrentState()]
                if to then c:SetState(to) end
                c:SetDisabled(false)
                ICUI.grey_look(c, false)
            end)
        end
        ICUI.edicts_greyed = false
    end
    return verdict
end

-- THE SETTLEMENT SELECTED NOW, for a redraw that no selection triggered: the
-- court panel closing onto the map after a governor was named or recalled.
-- CA's campaign_ui_manager hands back the region KEY, whatever its doc says.
function ICUI.refresh_edicts()
    pcall(function()
        local key = cm:get_campaign_ui_manager():get_selected_settlement_region()
        if key and key ~= "" then ICUI.apply_edict_lock(cm:get_region(key)) end
    end)
end

-- IN AND OUT OF THE HELP PAGE. Out goes back to the tab it was opened from.
-- It closes the picker the way a tab does: a modal left up behind the help
-- page would come back over whatever the player returns to.
function ICUI.toggle_help()
    ICUI.pick = nil
    ICUI.list_rescroll()
    ICUI.notice = nil
    if ICUI.view == "help" then
        ICUI.view = ICUI.help_back or "court"
    else
        ICUI.help_back = ICUI.view
        ICUI.view = "help"
    end
end

-- Which component a click landed on, as a name and a row index.
--
-- UIComponent TWICE, and that is not a typo: :Parent() hands back a component
-- ADDRESS, not a uicomponent, so calling :Id() straight off it throws. Inside a
-- pcall it throws SILENTLY, leaving the index nil and every button in the panel
-- dead while the click itself registers perfectly. The Great Guilds and the Zharr
-- Exchange both pay for this same two-step walk; see GGUI.on_buy_click.
function ICUI.clicked_index(context)
    if not context or not context.component then return nil end
    local ok, parent_name = pcall(function()
        return UIComponent(UIComponent(context.component):Parent()):Id()
    end)
    if not ok or not parent_name then return nil end
    -- AND THE PARENT'S NAME BESIDE THE INDEX. Two pools are instances of one
    -- .twui.xml, so an office card and a plot card have the SAME child names and
    -- a click on either reports ic_card_button. The index alone cannot tell them
    -- apart; the parent is derpy_ic_card_N or derpy_ic_plot_N and can.
    -- Every existing caller takes one value and is untouched by the second.
    return tonumber(string.match(parent_name, "_(%d+)$")), parent_name
end

-- The victim list's refusals, keyed by IC.may_target's codes. PLAIN WORDS, and
-- short: the button is 170px and the game draws this font about 1.4x a desktop
-- proxy's width, so none is over "No Governor". The whole sentence is the
-- button's tooltip.
ICUI.TARGET_REFUSAL = {
    unique = "Too Famous", ["own party"] = "Your Party",
    cold = "Low Loyalty", ["kin cold"] = "Low Loyalty",
    oathed = "Oath Taken", ["no seats"] = "No Offices",
    ["no provinces"] = "No Governor", spent = "Too Small",
    ["crown spent"] = "No Strength", ["no house"] = "No Party",
    ["no grudge"] = "No Grudge", held = "Secret Held", sworn = "Sworn",
    grace = "Not Yet",
}
-- "PARTY": every man this picker lists is one of the player's own lords or
-- heroes (IC.candidates walks ONE faction's character list), so the column
-- names an interest inside the faction. "House" alone, showing "The Legion of
-- Azgorh" beside the Legion's own flag, reads as another faction's lord.
-- COLUMN FIVE IS NAMED because it sorts (AVAILABLE is "who will the click
-- actually accept"), and an arrow under an empty caption is a control pointing
-- at nothing.
ICUI.PICK_HEADERS = {"Character", "Party", "Rank", "Influence / Holds",
                     "Available"}

-- THE MISSION PICKERS' OWN HEADERS: a place or a faction per row, not a man,
-- and no sort - so no arrows and no lit column either.
ICUI.MISSION_PICKS = {
    envoy_province    = {"Province", "Governor", "Control", "Under way", ""},
    envoy_task        = {"Task", "What it does", "", "", ""},
    diplomats_faction = {"Faction", "At war", "Regard", "", ""},
    -- NOT A MISSION, but the same shape: a use per row, not a man, and no sort.
    secret            = {"Use", "What it does", "", "", ""},
}
-- THE WAR COUNCIL'S FACTION PICKER is the diplomats' list, its fourth column the
-- court's vote on a candidate today, the Crown for it (IC.law_project).
ICUI.COUNCIL_PICK = {"Faction", "At war", "Regard", "Vote today, with you for it", ""}

-- A REFUSED ROW'S BUTTON, from the model's own refusal.
ICUI.MISSION_REFUSAL = {
    rebel = "Rebel", player = "Player", human = "Player", kin = "Kin", unmet = "Not Met", dead = "Gone",
    self = "Yours", at_war = "At War", treaty = "Treaty", far = "Too Far",
    council_open = "Vote Open", council_war = "War Planned", council_off = "Off",
    grace = "Not Yet", truce = "Truce", no_secret = "No Secret", secret_break = "Would Break",
}

-- A SECRET'S USES, by IC.secret_uses' codes: the row's name, what it does with its
-- price (secret_use_loyalty, or Expose's strength and loyalty), the notice once it
-- is spent, and its Record line (a vote's and Expose's are built there). A demand's
-- and a scheme's line name the act and its price only: the model writes the outcome
-- on a line of its own (demand_void, party_dropped).
-- tools/gen_ic_ui.py check 20k measures every effect in the picker's column two
-- (ICUI.COL_W.secret); keep each string on its own line.
-- A VOTE USE'S NAME IS SHORT so the law's title fits after it: "Their men vote
-- your way on" left "The..." of the longest at 1920, and "Win their votes on" clips
-- two titles at 1600. 20k measures it with every title.
ICUI.SECRET_USE = {
    vote = {name = "Their votes on %s",
        effect = "Every man of theirs in the vote takes your side, free. They lose %d loyalty.",
        done = "Secret used. The men of %s now vote your way."},
    demand = {name = "Drop their demand",
        effect = "Their demand ends with no grant and no refusal. They lose %d loyalty.",
        done = "Secret used. %s drops its demand.",
        rec = "You used a secret on %s against its demand. It lost %d loyalty."},
    scheme = {name = "Call off their scheme",
        effect = "Their move against the Crown is dropped. They lose %d loyalty.",
        done = "Secret used. %s calls off its scheme.",
        rec = "You used a secret on %s against its scheme. It lost %d loyalty."},
    count = {name = "Stop their countdown",
        effect = "Their countdown to leave stops and cannot start for %d turns. They lose %d loyalty.",
        done = "Secret used. %s stops its countdown.",
        rec = "You used a secret on %s: its countdown stopped. It lost %d loyalty."},
    -- UP TO: strength stops at 1 (IC.use_secret).
    expose = {name = "Expose them",
        effect = "They lose up to %d strength and %d loyalty%s.",
        done = "Secret used. %s is exposed before the court."},
}
-- THE TOOLTIP ON AN EXPOSE THAT TAKES THEM TO 0 (IC.secret_uses' `breaks`).
ICUI.SECRET_BREAKS = "This takes their loyalty to 0. They will break with you next turn."

-- A USE'S ROW, its name and its effect. A vote use names a law by ICUI.law_title
-- and the war council's as "the war": one war vote runs at a time, and its
-- target's name does not fit (CA's longest left "the war on..." at 1920).
-- A Dwarf court's Expose also writes an insult grudge (IC.use_secret).
function ICUI.secret_row(faction, u)
    local use, T = ICUI.SECRET_USE[u.code], IC.TUNE
    if not use then return tostring(u.code), "" end
    local name = use.name
    if u.code == "vote" then
        local option = tostring((IC.law_vote_of(faction, u.key) or {}).option)
        name = string.format(use.name, u.key == IC.COUNCIL and "the war"
            or ICUI.law_title(tostring(u.key) .. "." .. option))
    end
    if u.code == "expose" then
        return name, string.format(use.effect, T.secret_expose_weight, -T.secret_expose_loyalty,
            IC.race_key(faction) == "dwf" and " and write a grudge against you" or "")
    end
    -- THE COUNT STAYS STOPPED as long as Secure Loyalty's protection (IC.use_secret).
    if u.code == "count" then
        return name, string.format(use.effect, T.favour_secure_turns, -T.secret_use_loyalty)
    end
    return name, string.format(use.effect, -T.secret_use_loyalty)
end
function ICUI.mission_refusal(why, turns)
    if why == "running" then return string.format("Running %d", turns or 0) end
    if why == "resting" then return string.format("Rest %d", turns or 0) end
    if why == "gov_cool" then return string.format("Wait %d", turns or 0) end
    if why == "gov_purse" then return "Short " .. ICUI.cost(turns or 0) end
    return ICUI.MISSION_REFUSAL[why or ""] or "No"
end

-- WHERE A MISSION GOES, in words: "Gash Kadrak, Armaments", or a faction's name.
function ICUI.mission_place(plot_key, target)
    if plot_key == "envoy" then
        local province, task = IC.envoy_split(target, ICUI.player())
        if not province then return tostring(target) end
        local name = loc("provinces_onscreen_" .. province, province)
        return task and (name .. ", " .. task.name) or name
    end
    return loc("factions_screen_name_" .. tostring(target), tostring(target))
end

-- THE ROWS OF THE OPEN MISSION PICKER, and the key each row sends (nil when
-- refused). Every refusal is the model's: IC.may_target is asked with the
-- exact target the click would send.
function ICUI.mission_rows(faction)
    local kind, plot = ICUI.pick.kind, ICUI.pick.plot
    local lines, keys = {}, {}
    local function add(cells, target)
        local may, why, turns = true, nil, nil
        if target then may, why, turns = IC.may_target(faction, plot, target) end
        cells[5] = may and "Choose" or ICUI.red(ICUI.mission_refusal(why, turns))
        cells.tip = (not may) and ICUI.reason_text(why, turns) or nil
        lines[#lines + 1] = cells
        keys[#lines] = may and (cells.key or target) or nil
    end
    if kind == "envoy_province" then
        local court = IC.court(faction)
        for _, province in ipairs(IC.seats(faction)) do
            local cqi = court.govs[province]
            local holder = cqi and IC.character_by_cqi(faction, cqi) or nil
            local region = IC.held_region(faction, province)
            local order = 0
            if region then pcall(function() order = region:public_order() end) end
            local running = {}
            for _, task in ipairs(IC.envoy_tasks(faction)) do
                local left = IC.envoy_running(faction, province, task.bundle)
                if left then running[#running + 1] = task.name .. " " .. left end
            end
            -- A PROVINCE IS NOT REFUSED: its tasks are, one list on.
            add({loc("provinces_onscreen_" .. province, province),
                 ICUI.gov_holder_text(faction, province, holder, cqi),
                 tostring(order),
                 #running > 0 and table.concat(running, ", ") or "None",
                 key = province}, nil)
        end
    elseif kind == "envoy_task" then
        for _, task in ipairs(IC.envoy_tasks(faction)) do
            add({task.name, IC.envoy_effect(task) .. string.format(" for %d turns",
                 IC.TUNE.mission_turns), "", "",
                 icon = "ui/campaign ui/effect_bundles/" .. task.icon, icon_kind = "crest"},
                ICUI.pick.province .. ":" .. task.code)
        end
    elseif kind == "diplomats_faction" then
        local me = cm:get_faction(faction)
        local met = {}
        pcall(function()
            local list = me:factions_met()
            for i = 0, list:num_items() - 1 do
                local them = cm:get_faction(list:item_at(i):name())
                -- THE DEAD ARE LEFT OFF.
                if them and not them:is_null_interface() and not them:is_dead() then
                    met[#met + 1] = {key = them:name(), faction = them,
                                     name = loc("factions_screen_name_" .. them:name(), them:name())}
                end
            end
        end)
        table.sort(met, function(a, b)
            if a.name ~= b.name then return a.name < b.name end
            return a.key < b.key
        end)
        for _, m in ipairs(met) do
            local war, regard = false, 0
            pcall(function() war = me:at_war_with(m.faction) end)
            pcall(function() regard = m.faction:diplomatic_attitude_towards(faction) end)
            add({m.name, war and "At war" or "At peace",
                 string.format("%d", math.floor((regard or 0) + 0.5)), ""}, m.key)
            -- A WAR COUNCIL CANDIDATE: how the court would vote today, off its tally.
            if plot == "council" and keys[#lines] then
                local p = IC.law_project(faction, IC.COUNCIL, m.key)
                local all = p.aye + p.nay + p.abstain
                lines[#lines][4] = all > 0
                    and string.format("Aye %d%%; Nay %d%%; %d%% would abstain",
                        ICUI.vote_pcts(p.aye, p.nay, all))
                    or "Nobody at court has influence to vote."
            end
        end
    elseif kind == "secret" then
        -- THE MODEL'S OWN LIST (IC.secret_uses), in its order: each row sends its
        -- code|key, and a row it refuses sends nothing and says why.
        local slug = ICUI.pick.slug
        -- EXPOSE THAT BREAKS THEM is allowed, and its button says what it does.
        for _, u in ipairs(IC.secret_uses(faction, slug)) do
            local name, effect = ICUI.secret_row(faction, u)
            lines[#lines + 1] = {name, ICUI.units(effect), "", "",
                u.may and (u.breaks and "Break Them" or "Use") or ICUI.red(ICUI.mission_refusal(u.why)),
                tip = (not u.may) and ICUI.reason_text(u.why)
                    or (u.breaks and ICUI.SECRET_BREAKS) or nil,
                icon = ICUI.crest(slug), icon_kind = "crest", plate = slug}
            keys[#lines] = u.may and (u.code .. "|" .. (u.key or "")) or nil
        end
    end
    return lines, keys
end

-- The refusal codes IC.can_appoint and IC.assign_governor return, as sentences.
-- An unmapped code still says something rather than vanishing.
function ICUI.reason_text(why, spare)
    if why == "gold" then
        return string.format("The treasury is %d gold short of that.", spare or 0)
    elseif why == "no grudge" then
        return "Their book holds no grudge to settle."
    elseif why == "content" then
        return "Their loyalty is already at its highest."
    elseif why == "given" then
        return "They have received a gift this turn. Wait until next turn to send another."
    elseif why == "sworn" then
        return string.format(
            "They are already sworn for another %d turn%s.", spare or 0,
            spare == 1 and "" or "s")
    elseif why == "breaking" then
        return "No oath holds a party at 0 loyalty. Raise its loyalty or let "
            .. "it go."
    elseif why == "secret_break" then
        return "Their loyalty is too low. This would take it to 0 and they would "
            .. "break with you next turn. Raise their loyalty first."
    elseif why == "your own house" then
        return "You do not buy the goodwill of your own party."
    elseif why == "no such house" then
        return "That party holds no seat in your court."
    elseif why == "standing" then
        return string.format(
            -- SHARED BY THE SEAT AND THE PLOT LISTS, so it names neither.
            "He is %d influence short.",
            spare or 0)
    elseif why == "rank" then
        -- THE SHORTFALL, not the bar. can_appoint returns how many levels short
        -- he is, and the bar itself is already on the row he just clicked.
        return string.format("That character is %d rank%s short of that seat.",
                             spare or 0, (spare == 1) and "" or "s")
    elseif why == "term" then
        return string.format(
            "That seat is held for another %d turns. Dismiss him or wait.",
            spare or 0)
    elseif why == "no fill" then
        return "No man is eligible for an empty seat."
    elseif why == "renew" then
        return string.format(
            "His term in that seat has just ended. He may take it again in %d "
            .. "turn%s. Another man may take it now.",
            spare or 0, (spare == 1) and "" or "s")
    elseif why == "commands" then
        return "He commands a force. Generals do not run errands."
    elseif why == "grace" then
        local left = IC.grace_left()
        return string.format("The court is protected for %d more turn%s. No countdown "
            .. "or war vote can begin yet.", left, left == 1 and "" or "s")
    elseif why == "cold" then
        return string.format(
            "They will not swear to you below %d loyalty. Raise their loyalty first.",
            IC.TUNE.plot_oath_min_loyalty)
    elseif why == "oathed" then
        return "You are already bound to that party by oath."
    elseif why == "no seats" then
        return "They hold no office to strike."
    elseif why == "no provinces" then
        return "They have no governors to recall."
    elseif why == "kin cold" then
        -- ITS OWN SENTENCE AND ITS OWN NUMBER. The oath's `cold` reads off
        -- plot_oath_min_loyalty, and a shared code would print that threshold
        -- under a move gated on a different one.
        return string.format(
            "They will not give up one of their own below %d loyalty.",
            IC.TUNE.plot_kinsman_min_loyalty)
    elseif why == "spent" then
        return "That party is too small to give up a man."
    elseif why == "crown spent" then
        return "You have pledged away as much of the court as you hold."
    elseif why == "no house" then
        return "He speaks for no party your court would miss."
    elseif why == "own party" then
        return "That is your own party. Choose a rival."
    elseif why == "his own house" then
        return "A man will not move against his own party. Send someone else."
    elseif why == "your own house" then
        return "That is your own party. Choose a rival."
    elseif why == "himself" then
        return "He will not plot against himself."
    elseif why == "not yours" then
        return "He belongs to another party. Only your own party's men act for you."
    elseif why == "unique" then
        return ICUI.said("refuse_unique", "He is too well known to have an accident.")
    elseif why == "no such plot" then
        return "No such move."
    elseif why == "no such target" then
        return "That character is no longer available."
    elseif why == "no such character" then
        return "That character is no longer available."
    elseif why == "no such office" then
        return "No such office."
    elseif why == "no offer" then
        return "That offer is no longer open."
    elseif why == "lapsed" then
        return "That offer has lapsed."
    elseif why == "room" then
        return "That army has no room for more troops."
    elseif why == "gone" then
        return "The man or party that offer named is gone."
    elseif why == "busy" then
        -- A DEMANDED MAN WHO HAS SINCE TAKEN ANOTHER POST. One post per man is
        -- the pickers' rule, and granting the demand would break it.
        return "He already holds a post. A man can hold only one."
    elseif why == "no feud" then
        return "That feud is already over."
    elseif why == "no demand" then
        return "That demand is no longer open."
    elseif why == "taken" then
        return "Someone else holds that post now. Free it for their man this turn or they count it as refused."
    elseif why == "running" then
        return string.format("That work is already under way there for another "
            .. "%d turn%s.", spare or 0, spare == 1 and "" or "s")
    elseif why == "resting" then
        return string.format("Your diplomats were there too recently. Send again "
            .. "in %d turn%s.", spare or 0, spare == 1 and "" or "s")
    elseif why == "lost" then
        return "That province or faction is no longer available."
    elseif why == "unmet" then
        return "You have not met that faction yet."
    elseif why == "rebel" then
        -- TWO MODEL CALLS RETURN IT, IC.may_send_diplomats and IC.war_candidate,
        -- so the war council's picker has a sentence of its own.
        if ICUI.pick and ICUI.pick.plot == "council" then
            return "No war vote can name rebels."
        end
        return "Rebels keep no court to send diplomats to."
    elseif why == "player" then
        return "That is another player. Talk to them yourself."
    elseif why == "no such task" then
        return "No such task."
    elseif why == "gov_same" then
        return "That is your government already."
    elseif why == "gov_cool" then
        return string.format("You changed your government too recently. Change it "
            .. "again in %d turn%s.", spare or 0, spare == 1 and "" or "s")
    elseif why == "gov_purse" then
        return string.format("The men of your party are %d influence short. Influence "
            .. "a man needs to keep his seat is never spent.", spare or 0)
    elseif why == "gov_off" then
        return "Governments are switched off."
    elseif why == "no choice" then
        return "The court is not asking for a new government."
    elseif why == "laws_off" then
        return "Laws are switched off in the settings."
    elseif why == "law_open" then
        return "A vote on this kind of law is already open."
    elseif why == "law_same" then
        return "That law is already in force."
    elseif why == "law_purse" then
        return string.format("Your own party's men are %d influence short of that.", spare or 0)
    elseif why == "law_none" then
        return "That vote is over."
    elseif why == "law_abstain" then
        return "Take a side first. The Crown cannot push or buy votes while it abstains."
    elseif why == "law_no_man" then
        return "He no longer has a vote."
    elseif why == "law_crown_man" then
        return "He is your own man and already votes with you."
    elseif why == "law_won" then
        return "He is already won over."
    elseif why == "law_with_you" then
        return "He already votes with you."
    elseif why == "law_pushed" then
        return "You already push that hard."
    elseif why == "no_secret" then
        -- THE MODEL'S CODE (IC.secret_uses, IC.use_secret). Dig for Secrets is
        -- named as the Intrigue tab names it, on both races.
        return "You hold no secret on this party. Dig for Secrets on the Intrigue tab first."
    elseif why == "held" then
        return "You already hold a secret on that party. Use it on the Court tab before you dig again."
    elseif why == "none_to_win" then
        return "Every man of theirs already votes your way on it."
    elseif why == "no_use" then
        return "That use no longer applies. Choose another."
    -- THE WAR COUNCIL'S (IC.council_can_open, IC.war_candidate, IC.war_locked,
    -- IC.law_overrule, IC.war_calloff) AND THE CLAIMS' (IC.claim_grant, IC.claim_refuse).
    elseif why == "council_off" then
        return "The war council is switched off in the settings."
    elseif why == "council_open" then
        return "The court is already voting on a war. One vote at a time."
    elseif why == "council_war" then
        return "The court has a war planned already. Call it off on the Petitions tab or wait for it."
    elseif why == "truce" then
        return "The truce at the start of the campaign still holds. No war vote can begin until it ends."
    elseif why == "dead" then
        return "That faction is gone."
    elseif why == "self" then
        return "That is your own faction."
    elseif why == "human" then
        return "That is another player. Declare war on them yourself."
    elseif why == "kin" then
        return "A rival court will not go to war with its own kind."
    elseif why == "at_war" then
        return "You are already at war with them."
    elseif why == "treaty" then
        return "You have an alliance, a vassal or a non-aggression pact with them. End it first."
    elseif why == "far" then
        return ICUI.said("refuse_far", "They do not border you. The court votes only on wars with its neighbours.")
    elseif why == "war_none" then
        return "There is no war planned to call off."
    elseif why == "law_gold" then
        return "Only a vote on war can be decided for gold."
    elseif why == "claims_off" then
        return "Claims on conquest are switched off in the settings."
    elseif why == "no_claim" then
        return "That claim is no longer open."
    elseif why == "claim_void" then
        return "That claim has lapsed: the province is no longer yours or the party has no free man for it."
    end
    return "That cannot be done right now."
end

-- WHAT THE OPEN PICKER ASKS OF A MAN. Not a price - nothing is deducted - but
-- the standing he has to hold, which for an office depends on which office. One
-- place, so the picker's label, its per-row test and the model cannot disagree
-- about the number on screen.
-- OFFICES AND PROVINCES ONLY. Both plot lists ask the model directly - what a
-- move costs is IC.can_plot's business and what it says on the title line is
-- IC.plot_cost's - so a third copy of the price here would be a number with
-- nothing reading it.
function ICUI.pick_cost(kind, key)
    if kind == "office" then return IC.office_influence(key, ICUI.player()) end
    -- ZERO, AND THAT IS THE TRUTH RATHER THAN A CONVENIENCE - the same reason
    -- the two plot lists carry a zero. A province asks nothing of a man;
    -- IC.assign_governor has no standing test to disagree with.
    return 0
end

function ICUI.pick_title()
    if not ICUI.pick then return "" end
    if ICUI.pick.kind == "office" then
        local term = IC.tune(ICUI.player(), "term_turns")
        return string.format("Choose who takes %s: rank %d and %s influence, term of %d turn%s",
            loc("effect_bundles_localised_title_" .. IC.office_bundle(ICUI.pick.key, ICUI.player()),
                ICUI.pick.key), IC.office_rank(ICUI.pick.key, ICUI.player()),
            ICUI.cost(IC.office_influence(ICUI.pick.key, ICUI.player())),
            term, term == 1 and "" or "s")
    end
    if ICUI.pick.kind == "house" then
        -- NOT A QUESTION. Every other picker title asks one, because every other
        -- picker is a choice; this one is a roster and its rows do nothing when
        -- clicked, so a title phrased as a question would be the dead button
        -- again in words.
        -- ANY PARTY'S: clicking a chosen card again opens its
        -- members, and a rival's men are as much the question as your own.
        if ICUI.pick.slug == IC.CROWN then
            return string.format("%s: your own men and what each "
                                 .. "has earned", ICUI.house_name(ICUI.pick.slug))
        end
        return string.format("%s: its members and what each has earned",
                             ICUI.house_name(ICUI.pick.slug))
    end
    if ICUI.pick.kind == "doctrine" then
        return string.format("Choose your court's government: costs %s influence "
            .. "from your own party", ICUI.cost(IC.TUNE.gov_force_cost))
    end
    if ICUI.pick.kind == "secret" then
        return string.format("Use your secret on %s: one use spends it",
                             ICUI.house_name(ICUI.pick.slug))
    end
    local plot = ICUI.pick.plot and ICUI.plot_of(ICUI.pick.plot)
    if ICUI.pick.kind == "envoy_province" then
        return string.format("%s: choose a province", plot.name)
    elseif ICUI.pick.kind == "envoy_task" then
        return string.format("%s: choose his task in %s", plot.name,
            loc("provinces_onscreen_" .. ICUI.pick.province, ICUI.pick.province))
    elseif ICUI.pick.kind == "diplomats_faction" then
        return string.format("%s: choose a faction", plot.name)
    end
    if ICUI.pick.kind == "plot_target" then
        return string.format("%s: choose a target",
            ICUI.plot_label(ICUI.pick.plot))
    end
    if ICUI.pick.kind == "plot" then
        local plot = IC.plot_by_key(ICUI.pick.plot)
        if plot and plot.gold then
            return string.format("Choose who carries out %s: pays %s gold from the treasury",
                ICUI.plot_label(ICUI.pick.plot, ICUI.pick.key),
                ICUI.gold(IC.plot_cost(ICUI.pick.plot, ICUI.player())))
        end
        -- SPENDS, not needs. Every other line in this panel is about a bar a man
        -- has to clear and keep; this is the one thing that takes it off him,
        -- and the word has to say so before he clicks.
        return string.format("Choose who carries out %s: spends %s influence",
            ICUI.plot_label(ICUI.pick.plot, ICUI.pick.key),
            ICUI.cost(IC.plot_cost(ICUI.pick.plot, ICUI.player())))
    end
    -- NO PRICE ON THE LINE, because there is none to quote. Every other picker
    -- title names the bar it asks; this one asks none, and a "needs 0
    -- influence" would be the shape of a rule with the rule taken out.
    return string.format("Choose who governs %s",
        loc("provinces_onscreen_" .. ICUI.pick.key, ICUI.pick.key))
end

-- WHAT THE PARTIES ASK OF YOU, on a tab of its own: one row per petition,
-- ACCEPT and REFUSE on it, so a demand is not answered by finding the seat and
-- filling it by hand inside the turn limit.
--
-- A DEMAND IS ALWAYS A SEAT, so accepting one seats the man it names in the post
-- it names - IC.grant_demand, through the same calls the Offices and Governors
-- tabs make, so no rule of theirs is skipped.
--
-- WHAT EACH ANSWER COSTS is in the section label rather than on every row: the
-- terms are the same for every demand and every offer, and a row that carried
-- them could not also carry the longest man's name and the longest seat.
--
-- MEASURED BY tools/gen_ic_ui.py (check 20e2): it has the whole panel width and
-- at 1600 it needs most of it, which is why it does not open by restating the
-- tab's name.
function ICUI.petitions_label()
    return string.format("Grant a demand: +%d loyalty. Refuse "
        .. "it: lose %d. Accept an offer: lose %d with every other party.",
        IC.TUNE.party_demand_met, IC.TUNE.party_demand_refused,
        IC.TUNE.party_offer_envy)
end

local function turns(n)
    return string.format("%d turn%s", n, n == 1 and "" or "s")
end

-- THE PETITION BUTTONS' LABELS. tools/gen_ic_ui.py check 20k measures each
-- against the button PETITION_BTN_CELL puts it on.
-- Call Off is priced by its picture alone: "Call Off 2500" with the gold icon is
-- 169px on a 140px button. The figures are on the war's row and in its tooltips.
ICUI.PETITION_BTN = {accept = "Accept", refuse = "Refuse", hold = "Hold", back = "Back Them",
                     peace = "Make Peace", vote = "Vote", calloff = "Call Off", grant = "Grant"}

-- WHY A MAN CLAIMS A PROVINCE (IC.claimants), in his claim's tooltip.
ICUI.CLAIM_WHY = {
    conquest = "His party's army took it.",
    home = "It is the home of the people his party speaks for.",
    weight = "His party has the largest share at court of those not yet claiming.",
}

-- A CLAIM'S TWO TOOLTIPS, Grant's and Refuse's: why he claims it and what each
-- answer costs. A Dwarf court also writes a refused claim in its grudges.
function ICUI.claim_tips(faction, c, now)
    local T = IC.TUNE
    local refuse = string.format("Refuse:\nHis party loses %d loyalty%s.", -T.claim_refused,
        IC.race_key(faction) == "dwf" and " and writes a grudge against you" or "")
    local why = ICUI.CLAIM_WHY[c.why or ""]
    local grant = string.format("%sGrant:\nHe governs it and his party gains %d loyalty.\n"
        .. "Every other party claiming it loses %d loyalty.\n\n%s\n\nUnanswered for %s, "
        .. "it goes to the claimant with the largest share.",
        why and (why .. "\n\n") or "", T.claim_granted, -T.claim_passed, refuse,
        turns(math.max(0, c.ends - now)))
    return grant, refuse
end

-- THE CHOICE'S TWO TOOLTIPS, the row's and Hold's. The Conclave's pull has no
-- party asking (a court nobody leads), so Hold angers nobody and says so. Left
-- unanswered, the choice is accepted when the row's turns run out (IC.gov_expire).
function ICUI.gov_ask_tips(faction, ask)
    local price = IC.gov_hold_price(faction)
    local hold = string.format("Hold:\n%d influence from the men of your own party", price)
    if ask.party then
        hold = hold .. string.format("\n%d loyalty for the party asking", IC.TUNE.gov_hold_loyalty)
    end
    hold = hold .. string.format("\n\nUnanswered, it is accepted in %s.",
        turns(math.max(0, ask.ends - cm:model():turn_number())))
    return string.format("Accept:\n+%d loyalty for the new government's party\n%d loyalty for "
        .. "the party of the one you have now\n\n%s", IC.TUNE.gov_accept_gain,
        IC.TUNE.gov_accept_loss, hold), hold
end

function ICUI.draw_petitions(panel, faction, court)
    local B = ICUI.PETITION_BTN
    local lines = {}
    ICUI.petition_rows = {}
    local a = IC.agenda(faction)
    local now = cm:model():turn_number()

    -- THE GOVERNMENT A PARTY ASKS FOR, before anything else: it is settled at
    -- its end whether you answer or not.
    local ask = IC.governments_on() and court.gov_ask or nil
    if ask then
        local price = IC.gov_hold_price(faction)
        local can_hold = IC.crown_purse(faction) >= price
        lines[#lines + 1] = {
            ask.party and ICUI.house_name(ask.party, faction) or "The court",
            string.format("Asks for %s: %s", ICUI.gov_name(ask.gov),
                          turns(math.max(0, ask.ends - now))),
            "", "", B.accept, can_hold and B.hold or ICUI.red(B.hold),
            tip = ICUI.gov_ask_tips(faction, ask),
            tip2 = select(2, ICUI.gov_ask_tips(faction, ask)),
            icon = ask.party and ICUI.crest(ask.party) or nil, icon_kind = "crest",
            plate = ask.party,
        }
        ICUI.petition_rows[#lines] = {kind = "gov", slug = ask.party}
    end

    -- THE WAR COUNCIL'S VOTE: Vote opens its screen, where it is answered.
    local war_vote = IC.law_vote_of(faction, IC.COUNCIL)
    if war_vote then
        lines[#lines + 1] = {
            ICUI.house_name(war_vote.proposer, faction),
            string.format("Proposes war on %s: %s", ICUI.war_target(war_vote.option),
                          turns(math.max(0, war_vote.ends - now))),
            "", "", B.vote, "",
            tip = "Opens the vote, where you take a side, push it or decide it now.",
            icon = ICUI.crest(war_vote.proposer), icon_kind = "crest", plate = war_vote.proposer,
        }
        ICUI.petition_rows[#lines] = {kind = "council", slug = war_vote.proposer}
    end
    -- THE WAR IT PLANNED, until it is declared: Call Off for gold or for influence.
    -- BOTH PRICES ARE ON THE ROW, not only in the tooltips, and so the war's name
    -- is in the first column: "War on <the longest CA faction name> in 3 turns"
    -- with both prices is 1138px in an 824px column at 1920. The proposing
    -- party is the row's crest and plate. gen_ic_ui.py 20k measures column two.
    -- GOLD FIRST IN THE WORDS: gold is lines[6] and draws left of influence
    -- (ic_row_f left of ic_row_e, which gen_ic_ui.py 20k holds).
    local war = IC.council_on() and court.war or nil
    if war then
        local T = IC.TUNE
        local cost, gold = T.law_overrule_cost, T.war_overrule_gold
        local inf = string.format("%s [[img:%s]][[/img]]", B.calloff, ICUI.COST_ICON)
        local paid = string.format("%s [[img:%s]][[/img]]", B.calloff, ICUI.GOLD_ICON)
        local loyal = string.format("Every party that wanted the war loses %d loyalty.", -T.law_overrule_loyalty)
        lines[#lines + 1] = {
            ICUI.war_title(war.target),
            string.format("Declared in %s. Call it off for %d gold or %d influence.",
                          turns(math.max(0, war.at - now)), gold, cost),
            "", "",
            IC.crown_purse(faction) >= cost and inf or ICUI.red(inf),
            IC.treasury(faction) >= gold and paid or ICUI.red(paid),
            tip = string.format("Call Off for %d influence from the men of your own party. %s", cost, loyal),
            tip2 = string.format("Call Off for %d gold from the treasury. %s", gold, loyal),
            icon = war.proposer and ICUI.crest(war.proposer) or nil, icon_kind = "crest",
            plate = war.proposer,
        }
        ICUI.petition_rows[#lines] = {kind = "war"}
    end
    -- THE CLAIMS ON CONQUERED LAND, one row a claimant: the man the claim names
    -- now, who after a void may be a man re-picked from the same party.
    for _, c in ipairs(IC.claims_on() and IC.claims_list(faction) or {}) do
        local man = c.cqi and IC.character_by_cqi(faction, c.cqi)
        local face = man and ICUI.portrait_path(c.cqi)
        local grant, refuse = ICUI.claim_tips(faction, c, now)
        lines[#lines + 1] = {
            man and ICUI.character_name(man) or ICUI.house_name(c.slug, faction),
            string.format("Claims %s: %s", loc("provinces_onscreen_" .. c.province, c.province),
                          turns(math.max(0, c.ends - now))),
            "", "", B.grant, B.refuse,
            tip = grant, tip2 = refuse,
            icon = face or ICUI.crest(c.slug),
            icon_kind = face and "porthole" or "crest",
            crest = face and ICUI.crest(c.slug) or nil,
            plate = c.slug,
        }
        ICUI.petition_rows[#lines] = {kind = "claim", slug = c.slug, province = c.province}
    end

    -- THE DEMAND NEXT: there is only ever one, and it is the one with a
    -- penalty for doing nothing.
    local d = a.demand
    if d and court.houses[d.slug] then
        local man = IC.character_by_cqi(faction, d.cqi)
        -- THE MAN IN THE FIRST COLUMN, not his party. "Make <the longest CA
        -- name> overseer of Southlands World's Edge Mountains - 5 turns" is
        -- 1007px in an 860px column; with the name moved out it is 712. The
        -- party is still on the row twice - the plate behind his face and the
        -- crest beside his name - and its card on the Court tab says DEMANDING.
        local who = man and ICUI.character_name(man) or ICUI.house_name(d.slug, faction)
        local ask
        if d.kind == "office" then
            ask = string.format("Demands the seat of %s", ICUI.office_name(d.key))
        else
            ask = string.format("Demands to govern %s",
                loc("provinces_onscreen_" .. tostring(d.key), tostring(d.key)))
        end
        -- RED ON EXACTLY THE ROWS THE CLICK WOULD REFUSE, off the model's own
        -- question rather than a second copy of its rules.
        local may, why, spare = IC.can_grant_demand(faction)
        local face = ICUI.portrait_path(d.cqi)
        lines[#lines + 1] = {
            who,
            string.format("%s: %s", ask, turns(math.max(0, d.ends - now))),
            "", "", may and B.accept or ICUI.red(B.accept), B.refuse,
            tip = not may and ICUI.reason_text(why, spare) or nil,
            icon = face or ICUI.crest(d.slug),
            icon_kind = face and "porthole" or "crest",
            crest = face and ICUI.crest(d.slug) or nil,
            plate = d.slug,
        }
        ICUI.petition_rows[#lines] = {kind = "demand", slug = d.slug}
    end

    -- THE OFFERS, in the court's own order, so the list does not reshuffle
    -- between two draws of the same court.
    for _, slug in ipairs(ICUI.court_slugs(faction)) do
        local o = a.offers[slug]
        if o then
            local may = IC.can_accept_offer(faction, slug)
            lines[#lines + 1] = {
                ICUI.house_name(slug, faction),
                string.format("Offers %s: %s", ICUI.offer_what(faction, slug, o, true),
                              turns(math.max(0, o.ends - now))),
                "", "", may and B.accept or ICUI.red(B.accept), B.refuse,
                icon = ICUI.crest(slug), icon_kind = "crest", plate = slug,
            }
            ICUI.petition_rows[#lines] = {kind = "offer", slug = slug}
        end
    end
    -- THE FEUDS, one row per side: BACK THEM on the row of the side you pick,
    -- MAKE PEACE on either.
    for _, slug in ipairs(ICUI.court_slugs(faction)) do
        local rec = a.feuds[slug]
        if rec then
            local other = rec.a == slug and rec.b or rec.a
            local over = (rec.cause == "seat" and rec.key)
                and ("the seat of " .. ICUI.office_name(rec.key))
                or "which of them leads at court"
            local can_peace = IC.can_arbitrate(faction, slug, "peace")
            lines[#lines + 1] = {
                ICUI.house_name(slug, faction),
                string.format("Feuding with %s over %s",
                              ICUI.house_name(other, faction), over),
                "", "", B.back,
                can_peace and B.peace or ICUI.red(B.peace),
                icon = ICUI.crest(slug), icon_kind = "crest", plate = slug,
                -- THE SECOND BUTTON'S OWN TOOLTIP.
                tip2 = string.format("Make Peace: %d gold, +%d loyalty for both.",
                    IC.favour_cost("gift", faction), IC.TUNE.arbit_peace_loyalty),
                tip = string.format("Back Them: +%d loyalty for them, -%d for %s.\n"
                    .. "Make Peace: %d gold, +%d loyalty for both.",
                    IC.TUNE.arbit_side_loyalty, IC.TUNE.arbit_side_loyalty,
                    ICUI.house_name(other, faction), IC.favour_cost("gift", faction),
                    IC.TUNE.arbit_peace_loyalty),
            }
            ICUI.petition_rows[#lines] = {kind = "feud", slug = slug}
        end
    end
    if #lines == 0 then
        lines[1] = {"", "No party is asking anything of you.", "", "", ""}
    end
    -- THE FIGURES IN EACH PETITION'S WORDS wear their units: gold, influence,
    -- turns. The second column is written as it is, never cut.
    for i = 1, #lines do lines[i][2] = ICUI.units(lines[i][2]) end
    ICUI.fill_rows(panel, lines, "petitions")
    return ""
end

-- ANSWERING ONE. `yes` is ACCEPT, otherwise REFUSE.
function ICUI.on_petition_click(context, yes)
    local faction = ICUI.player()
    if not faction then return end
    local row = ICUI.clicked_index(context)
    if not row then return end
    local p = ICUI.petition_rows[row]
    if not p then return end
    -- A WAR VOTE IS ANSWERED ON ITS OWN SCREEN, the Laws tab's vote screen.
    if p.kind == "council" then
        ICUI.view, ICUI.law_cat, ICUI.notice = "laws", IC.COUNCIL, nil
        ICUI.refresh()
        return
    end
    -- SENT, NOT CALLED: see IC.mp_send. The answer is ICUI.ANSWERS'.
    local op, arg
    if p.kind == "war" then
        op, arg = "war_calloff", yes and "0" or "1"
    elseif p.kind == "claim" then
        op, arg = (yes and "claim_grant" or "claim_refuse"), p.province .. "|" .. p.slug
    elseif p.kind == "demand" then
        -- THE PARTY TRAVELS WITH IT, for the answer to name: the model's
        -- grant and refuse take no argument and ignore this one.
        op, arg = (yes and "grant" or "refuse"), (p.slug or "")
    elseif p.kind == "feud" then
        op, arg = "arbit", p.slug .. "|" .. (yes and "back" or "peace")
    elseif p.kind == "gov" then
        op, arg = (yes and "gov_accept" or "gov_hold"), ""
    else
        op, arg = (yes and "accept" or "decline"), p.slug
    end
    ICUI.send(faction, op, arg)
    ICUI.refresh()
end

function ICUI.draw_picker(panel, faction, court)
    -- THE GOVERNMENT CHOOSER IS CARDS, not rows.
    if ICUI.pick.kind == "doctrine" then
        ICUI.fill_rows(panel, {}, "pick")
        ICUI.draw_gov_cards(panel, faction)
        return ""
    end
    -- THE MISSION PICKERS draw places and factions, not men.
    if ICUI.MISSION_PICKS[ICUI.pick.kind] then
        local rows, keys = ICUI.mission_rows(faction)
        ICUI.pick_rows = keys
        if #rows == 0 then
            rows[1] = {ICUI.MISSION_EMPTY[ICUI.pick.kind] or "Nowhere to send.", "", "", "", ""}
        end
        -- THE SECRET'S EFFECTS NEED THE ROW: ICUI.COL_W.secret widens column two.
        ICUI.fill_rows(panel, rows, ICUI.pick.kind == "secret" and "secret" or "pick")
        return ""
    end
    -- A GOVERNOR CHOSEN ON THE MAP is chosen from the Governors column, which
    -- lists the same men (ICUI.picker_lines); a row list here would lie over the map.
    if ICUI.view == "govs" and ICUI.pick.kind == "gov" then return "" end
    local lines = ICUI.picker_lines(faction, court)
    if #lines == 0 then
        lines[1] = {ICUI.pick.kind == "house" and "This party has no members yet."
                    or "You have no lords or heroes. Recruit one first.", "", "", "", ""}
    end
    ICUI.fill_rows(panel, lines, "pick")
    return ""
end

-- WHY A MISSION PICKER IS EMPTY: every target it could list is listed, refused or not.
ICUI.MISSION_EMPTY = {
    envoy_province = "You hold no province to send an envoy to.",
    envoy_task = "No task is open to an envoy.",
    diplomats_faction = "You have met no other faction yet.",
    secret = "That party has left the court and taken its secret with it.",
}

-- THE MEN A CHARACTER PICKER LISTS, one line each, with ICUI.pick_rows filled
-- beside them. The full-screen picker draws these and so does the Governors
-- column, so who may be chosen is decided once.
function ICUI.picker_lines(faction, court)
    local lines = {}
    ICUI.pick_rows = {}
    -- NEITHER PLOT LIST IS PRICED HERE. Choosing a victim costs nothing - he is
    -- not the one paying - and the man who IS paying is priced by IC.can_plot,
    -- which is also the thing that will refuse him. `cost` below is the office
    -- and province bar, and both plot branches step over it.
    local targeting = (ICUI.pick.kind == "plot_target")
    local plotting = (ICUI.pick.kind == "plot")
    -- THE ONE PICKER THAT PICKS NOTHING. Opened from your own party's card, it
    -- lists that house's men and their standing and posts; no row is wired to
    -- anything, and the action cell is left EMPTY so fill_rows hides the button
    -- rather than drawing a plate with no label on it.
    local roster = (ICUI.pick.kind == "house")
    -- ZERO FOR BOTH PLOT LISTS, and that is the truthful value rather than a
    -- convenience: `cost` means "the standing bar this list asks of a man", and
    -- a plot list asks none - the model decides, per man, and hands back the
    -- shortfall itself. Letting the office bar leak in here prices a victim
    -- with a number from another question entirely.
    local cost = 0
    if not (targeting or plotting or roster) then
        cost = ICUI.pick_cost(ICUI.pick.kind, ICUI.pick.key)
    end
    -- THE SEAT'S BAR, and 0 for anything that is not a seat.
    --
    -- The rank bar is an OFFICE rule: IC.can_appoint enforces it and
    -- IC.assign_governor does not. Applying it to both would make the picker
    -- stricter than the model, which reads as a bug in the rules rather than in
    -- the panel - the player is refused a man the game would have allowed.
    -- A governor picker's key is a province and a plot picker's is a cqi, and
    -- IC.office_rank answers 0 for both, so no separate flag is needed.
    --
    -- PER SEAT, NOT ONE NUMBER FOR ALL FOURTEEN: the apex asks 30 and the
    -- base 5.
    local rank_bar = IC.office_rank(ICUI.pick.key, faction)
    for _, cand in ipairs(IC.candidates(faction)) do
      -- THE ROSTER IS ONE HOUSE'S, so everyone else is skipped before a row is
      -- built rather than drawn and greyed: a man of another party is not a
      -- refused choice here, he is simply not in this house.
      if not roster or cand.slug == ICUI.pick.slug then
        -- An idle candidate holds nothing; say so rather than leaving the cell
        -- empty, which reads as a column that failed.
        local holds = "None"
        if cand.busy then
            if cand.busy.kind == "office" then
                holds = loc("effect_bundles_localised_title_"
                            .. IC.office_bundle(cand.busy.key, faction), cand.busy.key)
            else
                holds = loc("provinces_onscreen_" .. cand.busy.key, cand.busy.key)
            end
        end
        -- HIS OWN STANDING, not the court's: every row is priced separately,
        -- because the question is "which of these men has earned it".
        local has = IC.standing(faction, cand.cqi)
        local affordable = has >= cost
        -- A MAN WHOSE TERM IN THIS SEAT JUST ENDED, and 0 for every other list.
        local wait = (ICUI.pick.kind == "office")
                     and IC.renew_wait(faction, ICUI.pick.key, cand.cqi) or 0
        local action = "Choose"
        -- BOTH PLOT LISTS ASK THE MODEL, not a second copy of its rules. Who may
        -- be moved against and who may do the moving are decided by IC.may_target
        -- and IC.can_plot, and the click is about to ask the same two functions -
        -- so a rule written there cannot go missing here, and no row can be drawn
        -- that the click would then refuse.
        --
        -- That matters most for the victim and his kin, who are on the actor
        -- list beside him and are refused ("himself" and "his own house").
        local may, why_not, short_by
        -- WHY A ROW IS REFUSED, in a sentence, on its button's tooltip.
        local tip = nil
        if targeting then
            may, why_not, short_by = IC.may_target(faction, ICUI.pick.plot, cand.cqi)
            -- THE REFUSAL IT WAS GIVEN, in one word. "Your Party" is the Crown's
            -- own men and nothing else; an unmapped code says No, not a wrong
            -- reason.
            if not may then
                action = ICUI.TARGET_REFUSAL[why_not] or "No"
                tip = ICUI.reason_text(why_not, short_by)
            end
        elseif plotting then
            may, why_not, short_by =
                IC.can_plot(faction, ICUI.pick.plot, cand.cqi, ICUI.pick.key)
            if not may then
                tip = ICUI.reason_text(why_not, short_by)
                if why_not == "standing" then
                    action = string.format("Short %s",
                                           ICUI.cost(short_by or 0))
                elseif why_not == "gold" then
                    action = string.format("Short %s", ICUI.gold(short_by or 0))
                elseif why_not == "himself" then
                    action = "The Target"
                elseif why_not == "his own house" then
                    action = "Target's Kin"
                elseif why_not == "not yours" then
                    -- NOT "YOUR PARTY": the victim list spends that on the
                    -- opposite meaning - a man of your own party you may not aim
                    -- at.
                    action = "Other Party"
                else
                    -- A VICTIM REFUSED SINCE HE WAS CHOSEN (a secret found on his
                    -- party, say): the victim list's own word for it.
                    action = ICUI.TARGET_REFUSAL[why_not] or "No"
                end
            end
        end
        -- NO HOUSE TEST. A province asks exactly what an office asks, and every
        -- man on this list is already one of the player's own lords or heroes -
        -- his house says who he speaks for at court, not who he serves.
        if roster then
            -- FIND, for a man on the map; nothing for one who is not, since an
            -- empty last cell is what fill_rows reads to hide the button - a
            -- row that says nothing, not a plate that promises something.
            action = ICUI.map_spot(cand.character) and "Find" or ""
        elseif targeting or plotting then
            -- Decided above, out of the model's own answer.
        elseif cand.rank < rank_bar then
            action = string.format("Rank %d", rank_bar)
        elseif wait > 0 then
            action = string.format("Wait %d", wait)
        elseif cand.busy then
            -- A SEAT DOES NOT STOP HIM PLOTTING - that is why the plot branch
            -- above never reaches this one. BUSY is about taking a second post,
            -- and an officer is exactly who a player would send; greying him out
            -- would make the best men in the court the ones who can do nothing.
            action = "Busy"
        elseif not affordable then
            -- Say the shortfall BEFORE the click. Drawing CHOOSE on a row the
            -- model is going to refuse is the dead-button bug wearing a label.
            action = string.format("Short %s", ICUI.cost(cost - has))
        end
        -- THE ODDS, ON THE BUTTON. A plot is a hero action: the chance is
        -- shown at the moment of committing, not in a tooltip and not
        -- afterwards. IC.plot_chance is the same call IC.plot rolls against,
        -- so what is drawn here cannot drift from what is rolled.
        if plotting and may then
            local odds = IC.plot_chance(faction, ICUI.pick.plot, cand.cqi,
                                        ICUI.pick.key)
            if odds then action = string.format("Choose %d%%", odds) end
        end
        -- AND WHAT IT COSTS HIM: paying can put him under his own seat's bar,
        -- and he loses it the moment he pays.
        local loses = plotting and may
                      and IC.plot_costs_seat(faction, ICUI.pick.plot, cand.cqi)
        if loses then
            tip = string.format("Paying leaves him short of the influence the %s "
                .. "requires. He loses that seat the moment he pays.",
                loc("effect_bundles_localised_title_" .. IC.office_bundle(loses, faction), loses))
        end
        local face = ICUI.portrait_path(cand.cqi)
        local man = ICUI.man_line(cand.character)
        -- RESOLVED ONCE, because the cell draws it and the sort orders
        -- on it. Two calls could not disagree today, but the cell is what
        -- the player reads and the sort is the order he reads it in, and
        -- a list sorted on a name it is not showing is the worst of both.
        local party_name = cand.slug and ICUI.house_name(cand.slug, faction)
                           or "None"
        lines[#lines + 1] = {
            -- HIS TRADE TRAVELS WITH HIS NAME. It is the reason he sits
            -- where he sits - his background names his party - so a player
            -- reading a row can see why rather than only what.
            -- HIS POSITION, HIS NAME, HIS TRADE. The cell is CUT rather
            -- than clipped - see ICUI.fit_cut below and CUT_CELLS in
            -- tools/gen_ic_ui.py: even at 537px this cell cannot hold the
            -- longest thing it can be handed.
            ICUI.titled(cand.kind, man),
            -- `faction`, NOT `faction_key`: there is no such local here, and an
            -- undeclared global is nil, which house_name silently replaces with
            -- ICUI.player().
            party_name,
            -- THE NUMBER, AND ONLY THE NUMBER: the kind is in front of his name.
            tostring(cand.rank),
            loses and ICUI.red(string.format("%d influence: %s", has, holds))
                  or string.format("%d influence: %s", has, holds),
            action,
            tip = tip,
            -- The character's own porthole, the same image the lord recruitment
            -- panel draws, falling back to the house crest when it does not
            -- resolve. CHARACTER_SCRIPT_INTERFACE has no portrait member at all -
            -- all 114 of them checked - so this goes through the CCO instead.
            icon = face or (cand.slug and ICUI.crest(cand.slug)) or nil,
            icon_kind = face and "porthole" or "crest",
            -- Only when the main cell is a FACE. When it has already fallen
            -- back to the crest, this would be the same flag twice.
            crest = face and cand.slug and ICUI.crest(cand.slug) or nil,
            plate = cand.slug,
            -- WHAT HIS CULTURE DOES IN THIS PROVINCE, for the Governors column's
            -- tooltip. Only a governor pick has a province to ask about.
            culture = ICUI.pick.kind == "gov"
                      and ICUI.culture_line(faction, cand.character, ICUI.pick.key) or nil,
            -- WHAT ICUI.sort_picker ORDERS ON, recorded here because two of the
            -- four cannot be recovered from the finished row: `ready` is
            -- decided a few lines below, in pick_rows, and `standing` has
            -- already been folded into a sentence by the time the cell is
            -- written. fill_rows reads the numbered cells and four named fields
            -- and ignores everything else, so this rides along untouched.
            sort = {name = man, standing = has, rank = cand.rank,
                    cqi = cand.cqi, party = party_name,
                    unaligned = cand.slug == nil},
        }
        -- Parallel to `lines`, so row N of the drawn window maps back to a man.
        if roster then
            -- ONLY A MAN THE CAMERA CAN GO TO. Every other roster row reports
            -- rather than offers, and on_pick_click reads this table.
            ICUI.pick_rows[#lines] = ICUI.map_spot(cand.character)
                                     and cand.cqi or nil
        elseif targeting or plotting then
            ICUI.pick_rows[#lines] = may and cand.cqi or nil
        else
            ICUI.pick_rows[#lines] =
                (cand.rank >= rank_bar and wait == 0 and not cand.busy
                 and affordable)
                and cand.cqi or nil
        end
        -- AND RED ON EXACTLY THE ROWS THE CLICK WOULD REFUSE. Read off
        -- pick_rows rather than re-testing the rules, because pick_rows is what
        -- the click itself reads - a second copy of the condition here could
        -- colour a row the button would accept, or worse, the other way round.
        --
        -- NOT ON THE ROSTER. Red means "you asked for this and cannot have it";
        -- every roster row is unwired by design, and reddening all of them would
        -- say the whole list was refused.
        -- AND THE SAME ANSWER THE SORT USES. Read off pick_rows for the same
        -- reason the red below is: pick_rows is what the CLICK reads, so an
        -- AVAILABLE sort built from a second copy of the rules could lift a man
        -- to the top of the list that the button would then refuse.
        lines[#lines].sort.ready = ICUI.pick_rows[#lines] ~= nil
        -- THE REFUSAL IN WORDS, before it is reddened, and what he holds: the
        -- Governors column's tooltip opens with both.
        lines[#lines].why = (not ICUI.pick_rows[#lines]) and action or nil
        lines[#lines].holds = holds
        if not roster and not ICUI.pick_rows[#lines] then
            lines[#lines][5] = ICUI.red(lines[#lines][5])
        end
      end
    end
    -- THE ORDER THE PLAYER ASKED FOR, applied to the men and to the click keys
    -- together, after every candidate is on the list.
    ICUI.sort_rows("pick", lines, ICUI.pick_rows, #lines)
    return lines
end

-- WHERE A MAN STANDS ON THE MAP, or nil when he is not on it: wounded, or at
-- 0, 0, which is what a character with no place on the map answers.
function ICUI.map_spot(character)
    if not character then return nil end
    local ok, x, y = pcall(function()
        return character:display_position_x(), character:display_position_y()
    end)
    if not ok or not x or not y or (x == 0 and y == 0) then return nil end
    local hurt_ok, hurt = pcall(function() return character:is_wounded() end)
    if hurt_ok and hurt then return nil end
    return x, y
end

-- FIND HIM: close the court, which covers the map, and move the camera to him.
-- The same five numbers CA's own scripts use to look at a character; true hands
-- the camera back to the player where it lands.
function ICUI.find(faction, cqi)
    local x, y = ICUI.map_spot(IC.character_by_cqi(faction, cqi))
    if not x then return false end
    ICUI.close()
    cm:scroll_camera_from_current(true, 1, {x, y, 14.7, 0, 12})
    return true
end

function ICUI.on_pick_click(context, faction)
    local row = ICUI.clicked_index(context)
    if not row then return false end
    local chosen = ICUI.pick_rows[row]
    if not chosen then return false end     -- unranked, already busy, or refused
    -- SENT, NOT CALLED: see IC.mp_send. The answer (the picker closed, the
    -- notice, the sound) is ICUI.ANSWERS'. In single player it has already run
    -- when mp_send returns; in multiplayer it runs when the trigger comes back.
    if ICUI.pick.kind == "office" then
        ICUI.send(faction, "appoint", ICUI.pick.key .. "|" .. tostring(chosen))
    elseif ICUI.pick.kind == "plot_target" then
        -- NOT A REFUSAL AND NOT A DONE MOVE: the first of two questions. The
        -- second picker opens on the same panel with the victim now named.
        ICUI.pick = {kind = "plot", plot = ICUI.pick.plot,
                     key = tostring(chosen)}
        ICUI.list_rescroll()
        ICUI.notice = nil
        return true
    elseif ICUI.pick.kind == "plot" then
        ICUI.send(faction, "plot", ICUI.pick.plot .. "|" .. tostring(chosen) .. "|"
                   .. (ICUI.pick.key or ""))
    elseif ICUI.pick.kind == "house" then
        -- NOT SENT: a camera is one player's own, and nothing in the model moves.
        return ICUI.find(faction, chosen)
    elseif ICUI.pick.kind == "envoy_province" then
        -- THE FIRST OF THREE QUESTIONS: `chosen` is the province key.
        ICUI.pick = {kind = "envoy_task", plot = ICUI.pick.plot, province = chosen}
        ICUI.list_rescroll()
        ICUI.notice = nil
        return true
    elseif ICUI.pick.kind == "doctrine" then
        ICUI.send(faction, "doctrine", tostring(chosen))
    elseif ICUI.pick.kind == "envoy_task" or ICUI.pick.kind == "diplomats_faction" then
        -- `chosen` IS THE TARGET the model splits: "province:code", or a faction.
        ICUI.pick = {kind = "plot", plot = ICUI.pick.plot, key = chosen}
        ICUI.list_rescroll()
        ICUI.notice = nil
        return true
    elseif ICUI.pick.kind == "secret" then
        -- `chosen` IS code|key; the party is the picker's. The answer closes it.
        ICUI.send(faction, "secret_use", ICUI.pick.slug .. "|" .. chosen)
    else
        ICUI.send(faction, "gov", ICUI.pick.key .. "|" .. tostring(chosen))
    end
    return true
end

function ICUI.refresh()
    local panel = comp(ICUI.PANEL)
    if not panel then return end
    local faction = ICUI.player()
    if not faction then return end
    local court = IC.court(faction)
    -- THE BOX'S ORIGIN, not the panel's: the content offset, added once here as
    -- layout() adds it, because everything below that moves a component - the
    -- pie, the header strip, the arrows - is placed from these two. Without
    -- it they draw at the screen's corner on any screen the box does not fill.
    local px, py = panel:Position()
    px = px + ICUI.OX
    py = py + ICUI.OY
    -- The picker is modal: while it is up it owns the list, the headers and the
    -- section label, whichever tab is lit behind it.
    local view = ICUI.live_view()

    local words = ICUI.race_words()
    local title = words.title and string.format(words.title, ICUI.faction_words(faction))
                  or loc("derpy_ic_title", "Hashut's Court")
    set_text(comp("ic_title", panel), title)
    local tx, tw = ICUI.fit_plate(comp("ic_title", panel), "ic_title", title,
                                  ICUI.TITLE_CAP, true)
    -- THE HELP BUTTON AT THE PLATE'S END, the layout's own gap after it.
    local help = comp("ic_help", panel)
    if help and tx then
        local t, h = ICUI.PANEL_XY.ic_title, ICUI.PANEL_XY.ic_help
        help:MoveTo(px + tx + tw + h[1] - (t[1] + t[3]), py + h[2])
    end
    set_text(comp("ic_influence", panel),
             string.format("%d of %d seats filled",
                           IC.filled_offices(faction), #IC.R(faction).OFFICES))
    -- TITLE CASE ON EVERY BUTTON, not capitals: the engine's brand_header face
    -- draws capitals 12-20% wider than the width check's stand-in font, which
    -- runs GOVERNORS and PETITIONS over their plates.
    ICUI.light_tabs(panel)
    ICUI.draw_marks(panel, faction)
    if ICUI.pick then
        set_text(comp("ic_lbl_section", panel), ICUI.pick_title())
    else
        set_text(comp("ic_lbl_section", panel), ICUI.section_text(view))
    end
    -- AND IT SITS IN TWO DIFFERENT PLACES. On the court it is the first line
    -- inside the Crown's box; on every other view it is the full-width line
    -- under the tabs. One component, so it is MOVED rather than duplicated -
    -- and moved on every refresh, because a label left in the Crown's box after
    -- a tab change is a sentence floating in the middle of a list.
    --
    -- NOT WHILE THE PICKER IS UP. The picker is modal and owns the whole width
    -- for its question, whichever tab is lit behind it.
    local sec = comp("ic_lbl_section", panel)
    if sec then
        local home = ICUI.PANEL_XY.ic_lbl_section
        if view == "court" and not ICUI.pick then
            home = ICUI.COURT_SECTION_XY
        end
        sec:MoveTo(px + home[1], py + home[2])
        -- AND SIZED FOR IT: the Crown's box on the court, the full content
        -- width everywhere else. gen_ic_ui.py checks the court home at its own
        -- width, so a label left at the other one is not the label it checked.
        ICUI.resize(sec, home[3], home[4])
    end

    local headers = ICUI.HEADERS[view]
    -- PICK_HEADERS IS THE CHARACTER LIST'S; a mission picker has its own.
    local mission = ICUI.pick and ICUI.MISSION_PICKS[ICUI.pick.kind]
    if mission and ICUI.pick.plot == "council" then mission = ICUI.COUNCIL_PICK end
    if ICUI.pick then headers = mission or ICUI.HEADERS[view] or ICUI.PICK_HEADERS end
    if ICUI.pick and ICUI.pick.kind == "doctrine" then headers = nil end
    -- ONE HOME FOR THE STRIP: the court has no list, so it needs no second,
    -- lower home below the pie.
    local hdr_y = ICUI.HDR_Y
    for i = 1, #ICUI.HDR_KEYS do
        local c = comp(ICUI.HDR_KEYS[i], panel)
        -- THE ACTIVE COLUMN NAMES ITSELF. The arrows are identical to each
        -- other by design - see ICUI.SORT_LIT - so without this the player can
        -- see that the list is sorted and not by what.
        local active = not mission and ICUI.sort_for_column(view, i)
                       and ICUI.sort[view] == ICUI.sort_for_column(view, i)
        if c then
            local xy = ICUI.PANEL_XY[ICUI.HDR_KEYS[i]]
            if xy then c:MoveTo(px + xy[1], py + hdr_y) end
            if headers then
                local text = headers[i] or ""
                if active and text ~= "" then
                    text = string.format("[[col:%s]]%s[[/col]]",
                                         ICUI.SORT_LIT, text)
                end
                set_text(c, text)
            end
            show(c, headers ~= nil)
        end
        -- AND ITS ARROW UNDER IT. Shown only where this view has a mode for
        -- that column AND the column has a caption: an arrow under a blank
        -- header is a control pointing at nothing, and an arrow on a view that
        -- cannot sort is the dead-button fault.
        local a = comp(ICUI.HSORT_KEYS[i], panel)
        if a then
            local sortable = not mission and headers ~= nil
                             and (headers[i] or "") ~= ""
                             and ICUI.sort_for_column(view, i) ~= nil
            if sortable then
                local ax = ICUI.PANEL_XY[ICUI.HSORT_KEYS[i]]
                -- BESIDE THE CAPTION, WHEREVER THE CAPTION ENDS. Measured with
                -- the engine's own call on the header cell, the same one
                -- ICUI.fit_cut uses - and measured on the PLAIN text, before
                -- the active column's colour markup goes on, because a tag is
                -- not glyphs and would push the arrow out by its own length.
                if ax then
                    a:MoveTo(px + ax[1] + ICUI.hdr_text_w(c, headers[i]),
                             py + hdr_y + ICUI.HSORT_DY)
                end
                local path = ICUI.sort_arrow_path(view, i)
                for index = 0, 1 do
                    pcall(function() a:SetImagePath(path, index) end)
                end
            end
            show(a, sortable)
        end
    end

    -- Cards belong to the offices view, the standing bar to the court view.
    -- Anything a view does not use is hidden HERE, by the dispatcher: a component
    -- left over from the previous view draws on top of the new one.
    for i = 1, #ICUI.CARD_XY do
        -- `view` is already "pick" while the picker is up, so testing ICUI.pick
        -- again here would be dead code.
        show(comp(ICUI.CARD .. "_" .. i, panel), view == "offices")
    end
    -- AND THE ZIGGURAT THEY STAND ON, with them, and its title.
    show(comp("ic_zig_bg", panel), view == "offices")
    show(comp("ic_off_title", panel), view == "offices")
    -- AND THE THRONE, with the hall: a Dwarf court's only; the Chaos Dwarf panel
    -- declares none of the four, so comp() finds nothing there.
    for _, key in ipairs(ICUI.THRONE_KEYS) do
        local c = comp(key, panel)
        if c then show(c, view == "offices") end
    end
    -- The move cards belong to the intrigue view and to nothing else. Same rule,
    -- same reason: CreateComponent makes a VISIBLE component, so one this loop
    -- does not reach has never been hidden since the panel was built.
    for i = 1, #ICUI.PLOT_XY do
        show(comp(ICUI.PLOT .. "_" .. i, panel), view == "intrigue")
    end
    -- THE LAWS TAB: the board, or a vote.
    -- The blocks start hidden; the vote's draw shows the ones it fills.
    local laws_view = view == "laws"
    local on_vote = laws_view and ICUI.law_screen(faction) == "vote"
    for i = 1, #ICUI.LAW_XY do
        show(comp(ICUI.LAW .. "_" .. i, panel), laws_view and not on_vote)
    end
    for _, name in ipairs(ICUI.LAW_BOARD_KEYS) do show(comp(name, panel), laws_view and not on_vote) end
    local gov_pick = ICUI.pick ~= nil and ICUI.pick.kind == "doctrine"
    for _, name in ipairs(ICUI.GC_KEYS) do show(comp(name, panel), gov_pick) end
    for i = 1, #ICUI.LB_XY do show(comp(ICUI.LAWBLOCK .. "_" .. i, panel), false) end
    for _, name in ipairs(ICUI.LAW_VOTE_KEYS) do show(comp(name, panel), on_vote) end
    -- AND THE COLUMN HEADERS WITH THEM. They are panel children, so the loop
    -- above does not reach them and nothing else would ever hide them.
    for i = 1, ICUI.PLOT_COLS do
        show(comp("ic_plotcat_" .. i, panel), view == "intrigue")
    end
    -- EVERY pip and EVERY crest, not MAX_ROWS of them. One this loop does not
    -- reach has never been hidden since the panel was built, because
    -- CreateComponent makes a VISIBLE component and nothing else touches it.
    if view ~= "court" then
        for i = 0, ICUI.DIAL_SLICES - 1 do
            show(comp(string.format("ic_wedge_%02d", i), panel), false)
        end
        -- The crest is a SEPARATE component from the cells it sits among, so
        -- hiding them does not hide it. One left behind is a crest floating
        -- over another tab's list.
        for i = 1, ICUI.MAX_HOUSES do
            show(comp(string.format("ic_barc_%02d", i - 1), panel), false)
            show(comp(string.format("ic_barp_%02d", i - 1), panel), false)
            -- A WALL IS ITS OWN COMPONENT too, and the wedge loop above does
            -- not reach it. One left behind is a bronze spoke across whatever
            -- the next tab draws, pointing at nothing.
            show(comp(string.format("ic_div_%02d", i - 1), panel), false)
        end
        for _, name in ipairs(ICUI.CONTROL_KEYS) do
            show(comp(name, panel), false)
        end
        -- THE GOVERNMENT'S ROW: shown only by draw_gov, so it is not on
        -- CONTROL_KEYS, which the court view switches on whatever is drawn.
        show(comp("ic_gov", panel), false)
        show(comp("ic_gov_btn", panel), false)
        show(comp("ic_gov_glow", panel), false)
        -- THE BOOK'S LINE: shown only by draw_book, hidden by name like the
        -- government's row.
        show(comp("ic_book", panel), false)
        -- THE PARTY GRID AND THE CROWN'S BLOCK. Nothing else hides these: the
        -- row pool is hidden by fill_rows, which the court view does not
        -- call, and a card left behind draws over the list of whatever tab
        -- the player just opened. Hidden HERE and shown by draw_court, so a
        -- draw that throws leaves an empty tab rather than a stale one.
        for i = 1, ICUI.PARTY_SLOTS do
            show(comp(ICUI.PARTY .. "_" .. i, panel), false)
        end
        for _, name in ipairs(ICUI.LEADER_KEYS) do
            show(comp(name, panel), false)
        end
        -- THE BORDER IS A SEPARATE COMPONENT from the wedges it frames, so the
        -- loop above does not reach it. Left behind it is a gold arc across the
        -- top of whatever the next tab draws.
        show(comp("ic_dial_rim", panel), false)
        -- AND THE PLATE UNDER IT. It is the largest single thing on the tab, so
        -- one left behind is an opaque black box over the whole of whatever the
        -- next tab draws - not a stray label, the entire list.
        show(comp("ic_dial_box", panel), false)
        -- THE COLUMN FURNITURE. The court is the only two-column tab; the other
        -- four use the full width, so a header, a rule and an opaque plate left
        -- behind would all draw straight across their lists.
        for _, name in ipairs(ICUI.COLUMN_KEYS) do
            show(comp(name, panel), false)
        end
        -- AND THE ACTION BAR, which draw_actions shows. It sits in the pager's
        -- row, so one left behind is five buttons beside another list's pager.
        for _, name in ipairs(ICUI.ACT_KEYS) do
            show(comp(name, panel), false)
        end
        show(comp("ic_act_hint", panel), false)
    else
        for _, name in ipairs(ICUI.CONTROL_KEYS) do
            show(comp(name, panel), true)
        end
        show(comp("ic_dial_rim", panel), true)
        show(comp("ic_dial_box", panel), true)
        for _, name in ipairs(ICUI.COLUMN_KEYS) do
            show(comp(name, panel), true)
        end
        -- AND THE ROW POOL IS NOT THE COURT'S. Every other list view
        -- fills it and fill_rows hides the tail; the court draws cards, so
        -- without this the rows the last tab left behind stay on screen
        -- underneath them.
        for i = 1, ICUI.MAX_ROWS do
            show(comp(ICUI.ROW .. "_" .. i, panel), false)
        end
    end
    -- THE FILL BUTTON IS THE OFFICES TAB'S, and under a picker it is nobody's.
    -- A boolean, never nil: see draw_actions.
    show(comp("ic_fill", panel), ICUI.pick == nil and ICUI.view == "offices")
    -- THE PAGER IS GONE: every list scrolls (ICUI.list_build). Its three cells are
    -- still the panel file's bottom row, which the layout is measured from.
    for _, name in ipairs({"ic_page_prev", "ic_page_lbl", "ic_page_next"}) do
        show(comp(name, panel), false)
    end

    -- EVERY DRAW IS WRAPPED. Unwrapped, a draw that throws aborts refresh()
    -- halfway: the headers are rewritten, the rows keep the PREVIOUS view's
    -- lines, and the error dies inside the click listener without reaching the
    -- log. Wrapped, the panel reports its own failure on screen.
    -- THE HELP PAGE'S CELLS, on its own view and nowhere else: its card is as
    -- wide as the panel and would lie over every list. draw_help then hides
    -- the spare topics and lines.
    for _, name in ipairs(ICUI.HELP_CELLS) do
        show(comp(name, panel), view == "help" and not ICUI.pick)
    end
    local warn = ""
    ICUI.list_used = false
    local ok, err = pcall(function()
        if ICUI.pick then
            warn = ICUI.draw_picker(panel, faction, court)
        elseif view == "offices" then
            warn = ICUI.draw_offices(panel, faction, court)
            ICUI.draw_fill(panel, faction)
        elseif view == "govs" then
            -- THE LIVE MAP, drawn by zzz_derpy_iron_court_ui_map.lua once this
            -- has run (ICUI.gm_sync).
            warn = ""
        elseif view == "intrigue" then
            warn = ICUI.draw_intrigue(panel, faction, court)
        elseif view == "log" then
            warn = ICUI.draw_log(panel, faction, court)
        elseif view == "petitions" then
            warn = ICUI.draw_petitions(panel, faction, court)
        elseif view == "laws" then
            warn = ICUI.draw_laws(panel, faction)
        elseif view == "help" then
            warn = ICUI.draw_help(panel, faction)
        else
            warn = ICUI.draw_court(panel, faction, court, px, py)
        end
    end)
    if not ok then
        warn = "Panel error in " .. tostring(view) .. ": " .. tostring(err)
        -- And clear the stale list, so what is on screen is never the last
        -- view's data wearing this view's headers.
        --
        -- NOT ON THE COURT. That view hides the whole row pool before it draws,
        -- so there is no stale list to clear - and putting a line into the pool
        -- would draw it straight through the dial's plate and the card grid,
        -- which are what is actually on screen. The error still reaches the
        -- player: it is in `warn`, and ic_alert is the one strip nothing covers.
        if view ~= "court" then
            pcall(function()
                ICUI.fill_rows(panel,
                               {{"(this list failed to draw)", "", "", "", ""}},
                               view)
            end)
        end
    end
    -- A LIST NO VIEW DREW THIS TIME GOES: it is the last view's, and its rows
    -- would lie over this one's.
    if not ICUI.list_used then ICUI.list_drop(panel) end

    -- A notice about the player's last click outranks the standing secession
    -- warning: they just did something and are owed an answer about it.
    local alert = comp("ic_alert", panel)
    local text = ICUI.notice or warn or ""
    if alert then
        set_text(alert, ICUI.units(text))
        alert:SetVisible(text ~= "")
    end
end

-- The campaign HUD is NOT one component. hud_campaign is the big one, but the
-- button cluster at the top left and the icons at the top right are its SIBLINGS
-- at the ui root - hiding hud_campaign alone left both on screen over the court.
--
-- So every child of the root is hidden except our own panel. That beats naming
-- them: a hardcoded list of CA component names is a list that rots at the next
-- patch, silently, into a HUD that half reappears.
--
-- BY ID, NOT BY HANDLE. A destroyed uicomponent still passes is_uicomponent, so a
-- cached handle is a trap; what is recorded is the set of ids actually hidden,
-- and the restore walks the root again and matches on Id(). Anything already
-- hidden when we arrived is not recorded, so it is not switched on afterwards.
local function each_root_child(fn)
    local r = root()
    if not r then return end
    local n = 0
    if not pcall(function() n = r:ChildCount() end) then return end
    for i = 0, n - 1 do
        local child
        -- CA's own idiom: Find(index) returns an ADDRESS and UIComponent casts
        -- it. See lib_battle_ui.lua, which walks children exactly this way.
        if pcall(function() child = UIComponent(r:Find(i)) end)
                and is_uicomponent(child) then
            pcall(function() fn(child) end)
        end
    end
end

-- Which ids we switched off, or nil when the screen is not ours.
ICUI.hidden = nil

function ICUI.show_hud(on)
    if not on then
        local hidden = {}
        each_root_child(function(c)
            local id = c:Id()
            if id and id ~= ICUI.PANEL then
                local vis = true
                pcall(function() vis = c:Visible() end)
                if vis then
                    c:SetVisible(false)
                    hidden[id] = true
                end
            end
        end)
        ICUI.hidden = hidden
        return
    end
    local hidden = ICUI.hidden
    ICUI.hidden = nil
    if not hidden then return end
    each_root_child(function(c)
        if hidden[c:Id()] then c:SetVisible(true) end
    end)
end

-- ESCAPE CLOSES THE COURT, the way it closes every CA panel: unheld, Escape
-- opens the game's menu over a court that has hidden the HUD. The Great Guilds'
-- GGUI.hold_esc, and its reasons: stealing a name already held is a
-- script_error, releasing one not held can let go of a key another script
-- stole, and CA removes a fired entry itself - so the callback clears the mark
-- before close() looks at it.
ICUI.ESC = "derpy_ic_court_esc"
ICUI.esc_held = false

function ICUI.hold_esc()
    if ICUI.esc_held then return end
    -- HELD ONLY IF THE STEAL WORKED: a mark set ahead of a steal that failed
    -- would refuse every later one and leave Escape to the game's menu.
    ICUI.esc_held = pcall(function()
        cm:steal_escape_key_with_callback(ICUI.ESC, function()
            -- AND GIVE THE KEY BACK: CA pops a fired entry but only a release calls
            -- steal_escape_key(false), so without this Escape closed the court and
            -- then did nothing until the court was reopened and closed with its X
            -- (players' reports, 2026-11-11/12). CA's movie player does the same.
            pcall(function() cm:release_escape_key_with_callback(ICUI.ESC) end)
            ICUI.esc_held = false
            ICUI.close()
        end)
    end)
end

function ICUI.drop_esc()
    if not ICUI.esc_held then return end
    ICUI.esc_held = false
    pcall(function() cm:release_escape_key_with_callback(ICUI.ESC) end)
end

function ICUI.open()
    if not ICUI.court_player() then return end
    if not ICUI.prefs_loaded then ICUI.load_prefs() end
    if comp(ICUI.PANEL) then ICUI.refresh() return end
    local ok, err = pcall(function()
        local r = root()
        -- THE BOX FIRST, because it decides which file the panel is built
        -- from. Dimensions(), never Bounds(): Bounds() includes children, and a
        -- panel centred against an inflated screen opens at the side.
        local sw, sh = r:Dimensions()
        local bw, bh = ICUI.box_for(sw, sh)
        -- A SCALE THAT FAILS OPENS THE PANEL AT THE BASE, and says why. A court
        -- that will not open at all is worse than a 1920 court clipped on a
        -- small screen.
        -- THE RACE BEFORE THE SCALE: use_race writes the race's 1920 cells and
        -- grid into ICUI.BASE, which apply_scale then scales, and picks the
        -- panel file ICUI.path names below.
        ICUI.use_race(ICUI.race())
        -- THE PLAYER'S OWN MOVES, before anything is scaled or built.
        ICUI.use_plot_grid(IC.race_key(ICUI.player()) or "chd")
        local scaled, why = pcall(ICUI.apply_scale, bw)
        if not scaled then
            log("scaling to a " .. tostring(bw) .. " box failed, opening at 1920: "
                .. tostring(why))
            bw, bh = 1920, 1080
            ICUI.apply_scale(bw)
        end
        r:CreateComponent(ICUI.PANEL, ICUI.path(ICUI.PATH_PANEL))
        local panel = comp(ICUI.PANEL)
        if not panel then return end

        -- COVER THE SCREEN. The panel is the screen or the box, whichever is
        -- bigger, so its ground reaches the edges of a screen that is not
        -- 16:9 - otherwise the campaign map shows around a letterbox with the
        -- HUD hidden, which is worse than either. The content offset puts the
        -- box in the middle of it.
        local pw, ph = math.max(sw, bw), math.max(sh, bh)
        ICUI.resize(panel, pw, ph)
        ICUI.OX = math.floor((pw - bw) / 2)
        ICUI.OY = math.floor((ph - bh) / 2)
        -- Zero, except on a screen under 1600x900: that one is smaller than the
        -- box and still centres, both offsets negative.
        panel:MoveTo(math.floor((sw - pw) / 2), math.floor((sh - ph) / 2))
        panel:PropagatePriority(60)

        -- AND IT EATS THE MOUSE WHILE IT IS UP. Without this the panel is
        -- scenery: the cursor reaches the campaign map straight through 1600x900
        -- of background, so hovering raises the region and army tooltips of
        -- whatever is behind it and a click lands on the map as well as on us. An
        -- interactive CONTAINER is CA's norm and no risk to its children.
        --
        -- A LITERAL true IS SAFE HERE ONLY BECAUSE ICUI.close DESTROYS THE PANEL.
        -- If close() is ever changed to hide instead, this flag must be written
        -- from the same variable as the visibility - interactive-while-hidden is a
        -- dead zone in the middle of the map that nothing on screen explains.
        panel:SetInteractive(true)

        for i = 1, #ICUI.CARD_XY do
            panel:CreateComponent(ICUI.CARD .. "_" .. i, ICUI.path(ICUI.PATH_CARD))
        end
        for i = 1, #ICUI.PLOT_XY do
            panel:CreateComponent(ICUI.PLOT .. "_" .. i, ICUI.path(ICUI.PATH_PLOT))
        end
        for i = 1, #ICUI.LAW_XY do
            panel:CreateComponent(ICUI.LAW .. "_" .. i, ICUI.path(ICUI.PATH_LAW))
        end
        for i = 1, #ICUI.LB_XY do
            panel:CreateComponent(ICUI.LAWBLOCK .. "_" .. i, ICUI.path(ICUI.PATH_LAWBLOCK))
        end
        -- Creation only above. layout() places and sizes every component,
        -- including the panel's own children, which the .twui.xml offsets do not.
        ICUI.skin(panel)
        ICUI.layout()
        -- WHAT THIS SCREEN GOT, read back off a card rather than off the
        -- tables: the one line in a player's log that says which box and which
        -- files their panel was built at.
        local cw, ch = 0, 0
        local card = comp(ICUI.CARD .. "_1", panel)
        if card then cw, ch = card:Dimensions() end
        log(string.format("layout box=%dx%d k=%.3f compact=%s card_1=%dx%d",
                          bw, bh, bw / 1920, tostring(ICUI.COMPACT), cw, ch))
    end)
    if ok and comp(ICUI.PANEL) then
        -- AFTER creation, never before: a failed CreateComponent must not be able
        -- to leave the player with a hidden HUD and no panel to close.
        ICUI.show_hud(false)
        -- AND THE FEED WAITS, under the same guard and for the same reason. This
        -- panel is priority 60 and covers the screen while CA's events layout is
        -- 50, so a card raised from a click inside it opens underneath it and is
        -- never seen. A hold set on a panel that failed to open would be a hold
        -- nothing ever releases.
        IC.hold_feed(true)
        ICUI.hold_esc()
        ICUI.refresh()
    else
        ICUI.show_hud(true)
        log("the panel failed to open: " .. tostring(err or "CreateComponent made no panel"))
    end
end

function ICUI.close(quiet)
    -- FIRST, and unconditionally. Everything below can be a no-op - the panel may
    -- already be gone - but a campaign HUD left hidden is an unplayable screen
    -- with nothing on it to explain itself, so the restore never sits behind a
    -- condition that could skip it.
    ICUI.show_hud(true)
    -- AND THE CARDS THIS PANEL HELD BACK, for the same reason and in the same
    -- place: a feed left held is a card the player never sees at all, which is
    -- worse than the covered card the hold exists to prevent. Released before
    -- the panel is destroyed, so nothing below can skip it either.
    IC.hold_feed(false)
    -- AND THE ESCAPE KEY, or the player's next Escape does nothing at all.
    ICUI.drop_esc()
    -- Drop the modal state with the panel. Otherwise the next open lands straight
    -- back in a picker for an office the player has long since forgotten asking
    -- about, sitting over whichever tab is lit.
    ICUI.pick = nil
    -- AND THE LIST, which goes with the panel: the poll has nothing to follow.
    ICUI.list_key = nil
    -- THE HELP PAGE IS NOT A TAB, so it is not the one the panel reopens on.
    if ICUI.view == "help" then ICUI.view = ICUI.help_back or "court" end
    ICUI.notice = nil
    -- AND THE CHOSEN PARTY, for the same reason: the next open starts on the
    -- court with nothing chosen, not on a bar aimed at last week's rival.
    ICUI.sel = nil
    -- AND AN ACTION STILL IN FLIGHT: see ICUI.send.
    ICUI.waiting = nil
    local panel = comp(ICUI.PANEL)
    if panel then pcall(function() panel:DestroyChildren() panel:Destroy() end) end
    ICUI.save_prefs()
    -- WHAT THE PLAYER JUST CHANGED, on the button he closes the panel onto -
    -- except from a turn handler (see place_opener).
    if not quiet then ICUI.update_opener_tip() end
    -- AND ON THE EDICT BUTTONS UNDER IT: a governor named or recalled here
    -- changes what the selected settlement may issue.
    ICUI.refresh_edicts()
end

-- A MOVE, PICKED OFF ITS CARD. The index is the card's own position in the
-- pool, with no scroll offset, because a grid does not scroll. The listener
-- routes by id: the move's button is ic_plot_go, the office card's
-- ic_card_button.
function ICUI.on_plot_click(context)
    local faction = ICUI.player()
    if not faction then return end
    if ICUI.pick then return end
    local slot = ICUI.clicked_index(context)
    if not slot then return end
    local move = (ICUI.plot_keys or {})[slot]
    if not move then return end
    -- THE VICTIM FIRST, then who carries it out. on_pick_click chains the
    -- second picker off the first.
    --
    -- UNLESS THERE IS NO VICTIM. A civil mission aims at nobody, so asking
    -- who it is aimed at would be a list of men none of whom is the answer.
    -- It opens the second picker directly, with a nil key - which
    -- may_target, can_plot, plot_chance and pick_title all already take.
    -- A MISSION ASKS FOR ITS PLACE FIRST: a province, then a task; or a
    -- faction. Then the man, as every move.
    local plot = IC.plot_by_key(move.plot)
    if plot and plot.target == "province" then
        ICUI.pick = {kind = "envoy_province", plot = move.plot}
    elseif plot and plot.target == "faction" then
        ICUI.pick = {kind = "diplomats_faction", plot = move.plot}
    elseif IC.plot_is_aimed(move.plot) then
        ICUI.pick = {kind = "plot_target", plot = move.plot}
    else
        ICUI.pick = {kind = "plot", plot = move.plot, key = nil}
    end
    ICUI.list_rescroll()
    ICUI.notice = nil
    ICUI.refresh()
end

-- The office card's one button, which is two verbs: a filled office dismisses,
-- an empty one opens the picker.
function ICUI.on_office_click(context)
    local faction = ICUI.player()
    if not faction then return end
    local slot = ICUI.clicked_index(context)
    if not slot then return end
    local office = IC.R(faction).OFFICES[slot]
    if not office then return end
    local court = IC.court(faction)
    if court.offices[office.slug] then
        -- SENT, NOT CALLED; the bad sound is ICUI.ANSWERS.dismiss.
        ICUI.send(faction, "dismiss", office.slug)
    else
        -- NO LOCK TO TEST. The seat is empty, which is the only way this
        -- branch is reached: a term keeps a man in his seat, it does not keep
        -- an empty seat shut.
        ICUI.pick = {kind = "office", key = office.slug}
        ICUI.list_rescroll()
        ICUI.notice = nil
    end
    ICUI.refresh()
end

-- The last column of a row, which means something different on every list: it is
-- CHOOSE in the picker, ACCEPT on petitions, and nothing at all on the court and
-- intrigue lists. Governors are chosen on the map (zzz_derpy_iron_court_ui_map.lua).
function ICUI.on_row_action(context)
    local faction = ICUI.player()
    if not faction then return end
    if ICUI.pick then
        if ICUI.on_pick_click(context, faction) then ICUI.refresh() end
        return
    end
    -- NOTHING FOR INTRIGUE HERE: its moves are cards, clicked through
    -- ICUI.on_plot_click, and plot_keys is indexed by card, not by drawn row.
    -- ACCEPT, on the Petitions tab.
    if ICUI.view == "petitions" then
        ICUI.on_petition_click(context, true)
        return
    end
end

-- A CLICK ON A PARTY CARD, anywhere on it. The first click chooses the party -
-- the action bar under the cards acts on the chosen one - and a click on the
-- party already chosen opens its members.
--
-- ANYWHERE ON IT: the card is the control, and the cells that carry a tooltip
-- are interactive and report their own id, so the listener routes both here.
-- The card's own id names its slot; a cell's slot is its parent's.
function ICUI.party_slot(context)
    local slot = tonumber(string.match(context and context.string or "",
                                       "^" .. ICUI.PARTY .. "_(%d+)$"))
    if slot then return slot end
    return ICUI.clicked_index(context)
end

function ICUI.on_party_click(context)
    local faction = ICUI.player()
    if not faction or ICUI.pick then return end
    if ICUI.live_view() ~= "court" then return end
    local slot = ICUI.party_slot(context)
    if not slot then return end
    -- THE KEYS THE LAST DRAW USED. Re-deriving the party list here would act
    -- on a different court if it changed between draw and click.
    local slug = (ICUI.court_keys or {})[slot]
    if not slug then return end
    ICUI.notice = nil
    if ICUI.sel == slug then
        -- THE SECOND CLICK: who is in it. The roster is the one picker that
        -- chooses nothing: its rows report rather than offer.
        ICUI.pick = {kind = "house", slug = slug}
        ICUI.list_rescroll()
    else
        ICUI.sel = slug
    end
    ICUI.refresh()
end

-- ONE OF THE FIVE ACTIONS, against the chosen party. A refused one answers
-- with its reason instead of doing nothing - see draw_actions.
function ICUI.on_act_click(key)
    local faction = ICUI.player()
    if not faction or ICUI.pick then return end
    local slug = ICUI.sel
    local court = IC.court(faction)
    if not slug or slug == IC.CROWN or not court.houses[slug] then return end
    local may, why, target = ICUI.act_check(faction, key, slug)
    if not may then
        ICUI.notice = why
        ICUI.refresh()
        return
    end
    local move = ICUI.ACT_MOVE[key]
    if move.secret then
        -- A SECRET HELD ON THE PARTY: nothing sent yet. The picker of its uses
        -- opens, and a use chosen there is what sends.
        ICUI.pick = {kind = "secret", slug = slug}
        ICUI.list_rescroll()
        ICUI.notice = nil
    elseif move.plot then
        -- STRAIGHT TO THE SECOND QUESTION. The party is chosen and the man it
        -- is aimed at is the one who speaks for it, so the only thing left to
        -- ask is who carries it out - the same picker, odds and refusals the
        -- Intrigue tab's moves open.
        ICUI.pick = {kind = "plot", plot = move.plot, key = tostring(target)}
        ICUI.list_rescroll()
        ICUI.notice = nil
    else
        -- SENT, NOT CALLED; the answer is ICUI.ANSWERS.favour.
        ICUI.send(faction, "favour", move.favour .. "|" .. slug)
    end
    ICUI.refresh()
end

-- THE MODEL'S ANSWER TO A PANEL ACTION (IC.after_op). In single player
-- IC.mp_send runs the action at once, so this fires inside the click and the
-- click's own refresh follows it. In multiplayer it fires when the UITrigger
-- comes back, on every machine: only this machine's player draws anything, and
-- it refreshes for itself because no click is waiting to.
ICUI.ANSWERS = {}

-- THE PARTY AN ANSWER NAMES, off the wire. favour sends favour|party; every
-- other op sends party first.
function ICUI.answer_party(op, arg)
    -- A LAW'S ARGUMENT STARTS WITH A CATEGORY, not a party: no card to light.
    if string.sub(op or "", 1, 4) == "law_" or op == "war_calloff" then return nil, {} end
    local f = {}
    for x in string.gmatch((arg or "") .. "|", "([^|]*)|") do f[#f + 1] = x end
    -- A CLAIM'S ARGUMENT IS province|party.
    local slug = (op == "favour" or op == "claim_grant" or op == "claim_refuse") and f[2] or f[1]
    if slug == "" then return nil end
    return slug, f
end

-- WHAT A YES DID, in a sentence, so a successful click says more than a chime.
-- Amounts are the model's own tuning, never retyped - and a grant names none,
-- because it also seats the man and his own loyalty lands on top of the
-- demand's.
function ICUI.answer_text(op, arg, faction, spare)
    local slug, f = ICUI.answer_party(op, arg)
    local name = slug and ICUI.house_name(slug, faction) or "The party"
    local T = IC.TUNE
    if op == "grant" then
        return string.format("Demand granted. %s is pleased.", name)
    elseif op == "accept" then
        return string.format("Offer accepted. %s keeps its word.", name)
    elseif op == "arbit" and f[2] == "back" then
        return string.format("You backed %s (+%d loyalty). Its rival will not forget it.",
            name, T.arbit_side_loyalty or 0)
    elseif op == "arbit" then
        return string.format("Settled. %s and its rival stand down (+%d loyalty each).",
            name, T.arbit_peace_loyalty or 0)
    elseif op == "favour" and f[1] == "gift" then
        -- WHAT IT GAVE, as the model counted it, not what a gift is worth.
        return string.format("Sent. %s is pleased (+%d loyalty).",
            name, spare or T.favour_gift_loyalty or 0)
    elseif op == "favour" then
        return string.format("Secured. %s is bound by oath for %d turns.",
            name, T.favour_secure_turns or 0)
    elseif op == "gov_accept" then
        return string.format("Government accepted. The court adopts %s.",
            ICUI.gov_name(IC.court(faction).gov))
    elseif op == "gov_hold" then
        -- SPARE IS THE PARTY THAT ASKED (IC.gov_hold): none for the Conclave's pull.
        return spare and "Government kept. The party that asked is angered."
            or "Government kept."
    elseif op == "law_propose" then
        return "Law proposed. The court will vote on it."
    elseif op == "law_stance" then
        return "You have taken a side."
    elseif op == "law_win" then
        -- "VOTE", NOT "LAW": a war vote is won over on the same call.
        return "He is won over and votes with you."
    elseif op == "law_push" then
        return "Your party pushes harder."
    -- SPARE IS HOW MANY PARTIES PAID (IC.law_overrule, IC.war_calloff).
    elseif op == "law_overrule" then
        return spare == 0 and "Vote overruled. No party was on the losing side."
            or "Vote overruled. The losing parties resent it."
    elseif op == "war_calloff" then
        return spare == 0 and "War called off. No party wanted it."
            or "War called off. The parties that wanted it resent it."
    elseif op == "claim_grant" then
        return string.format("Claim granted. A man of %s now governs %s.", name,
            loc("provinces_onscreen_" .. tostring(f[1]), tostring(f[1])))
    elseif op == "secret_use" then
        -- party|code|key: the use's own notice.
        local use = ICUI.SECRET_USE[f[2] or ""]
        return use and string.format(use.done, name) or nil
    end
    return nil
end

-- A yes or a no that confirms with a sound, and a refusal that says why. A yes
-- also says what it did, and lights the rim of the party it pleased.
local function confirmed(yes, demand, op)
    return function(arg, done, why, spare)
        -- A DEMAND THE TURN HAD ALREADY DECIDED, and reason_text's "gone" is
        -- worded for an offer.
        if demand and why == "gone" then why = "no demand" end
        if done then
            ICUI.notice = yes and ICUI.answer_text(op, arg, ICUI.player(), spare) or nil
            ICUI.confirm(nil, yes, ICUI.SOUNDS[op])
            local slug = yes and ICUI.answer_party(op, arg) or nil
            if slug then ICUI.flash(slug, "lit") end
        else
            ICUI.notice = ICUI.reason_text(why, spare)
            ICUI.play(ICUI.SOUNDS.refused)
        end
    end
end
ICUI.ANSWERS.grant = confirmed(true, true, "grant")
ICUI.ANSWERS.refuse = confirmed(false, true, "refuse")
ICUI.ANSWERS.accept = confirmed(true, false, "accept")
ICUI.ANSWERS.decline = confirmed(false, false, "decline")
ICUI.ANSWERS.favour = confirmed(true, false, "favour")
ICUI.ANSWERS.arbit = confirmed(true, false, "arbit")
-- RELEASING A GOVERNOR: a sound, and a refusal that says why.
ICUI.ANSWERS.ungov = confirmed(false, false, "ungov")
-- THE GOVERNMENT'S CHOICE: both are a yes the court obeys.
ICUI.ANSWERS.gov_accept = confirmed(true, false, "gov_accept")
ICUI.ANSWERS.gov_hold = confirmed(true, false, "gov_hold")
-- THE LAWS. A proposal opens its vote screen.
local law_proposed = confirmed(true, false, "law_propose")
ICUI.ANSWERS.law_propose = function(arg, done, why, spare)
    law_proposed(arg, done, why, spare)
    if done then ICUI.law_cat = string.match(arg or "", "^(%w+)|") end
end
ICUI.ANSWERS.law_stance = confirmed(true, false, "law_stance")
ICUI.ANSWERS.law_win = confirmed(true, false, "law_win")
ICUI.ANSWERS.law_push = confirmed(true, false, "law_push")
local law_overruled = confirmed(true, false, "law_overrule")
ICUI.ANSWERS.law_overrule = function(arg, done, why, spare)
    law_overruled(arg, done, why, spare)
    -- A WAR DECIDED goes back to Petitions, where its vote was opened from.
    if done and string.match(arg or "", "^([%w_]+)|") == IC.COUNCIL then
        ICUI.view, ICUI.law_cat = "petitions", nil
    end
end
-- THE WAR COUNCIL'S CALL-OFF AND THE CLAIMS.
ICUI.ANSWERS.war_calloff = confirmed(true, false, "war_calloff")
ICUI.ANSWERS.claim_grant = confirmed(true, false, "claim_grant")
ICUI.ANSWERS.claim_refuse = confirmed(false, false, "claim_refuse")
-- A SECRET SPENT closes its picker onto the Court tab and says what it did; a use
-- refused keeps the picker up with the reason, as the plot pickers do. No rim is
-- lit: the party is not pleased.
ICUI.ANSWERS.secret_use = function(arg, done, why, spare)
    if not done then
        ICUI.notice = ICUI.reason_text(why, spare)
        ICUI.play(ICUI.SOUNDS.refused)
        return
    end
    ICUI.pick = nil
    ICUI.list_rescroll()
    ICUI.notice = ICUI.answer_text("secret_use", arg, ICUI.player())
    ICUI.confirm(nil, true, ICUI.SOUNDS.secret_use)
end

-- A PLOT'S TARGET PARTY, off the wire: the third field is the target MAN's cqi
-- (on_pick_click), and the card is his party's. An errand has none.
local function plot_party(arg)
    local target = tonumber(string.match(arg or "", "^[^|]*|[^|]*|(.*)$"))
    local slug = target and IC.house_of_cqi(ICUI.player(), target)
    -- NO PLOT AIMS AT A CROWN MAN, so the Crown here is a party a purge just
    -- ended, and a burst there would light the player's own card.
    if slug == IC.CROWN then return nil end
    return slug
end

local function picked(op)
    return function(arg, done, why, spare)
        -- The picker stays OPEN on a refusal. Closing it would drop the player
        -- back on a list with no idea why nothing changed.
        if not done then
            ICUI.notice = ICUI.reason_text(why, spare)
            ICUI.play(ICUI.SOUNDS.refused)
            return
        end
        -- THE SEAT THIS FILLED, off the wire: in multiplayer the picker that
        -- sent this may have closed by now.
        local filled = nil
        if op == "appoint" then filled = string.match(arg or "", "^([^|]*)") end
        ICUI.pick = nil
        ICUI.list_rescroll()
        -- A PLOT THAT RESOLVED IS STILL OWED AN ANSWER. `done` means the move
        -- happened, not that it worked: IC.plot hands back "landed" or "failed"
        -- in the slot a refusal uses for its reason.
        if why == "failed" then
            ICUI.notice = "The move failed. The influence is spent and they "
                          .. "know who tried."
            -- AN ERRAND HAS NOBODY TO FIND OUT.
            if op == "plot" and not IC.plot_is_aimed(string.match(arg or "", "^([^|]*)")) then
                ICUI.notice = "The move failed. The influence is spent."
            end
            ICUI.confirm(nil, false, ICUI.SOUNDS.plot_failed)
            -- AND THE TARGET'S CARD FLASHES RED: without it a failure looks
            -- exactly like a success, bar the sound.
            if op == "plot" then
                local slug = plot_party(arg)
                if slug then ICUI.flash(slug, "fail") end
            end
        else
            ICUI.notice = nil
            -- THE CARD THAT JUST CHANGED, when a seat is what changed: CA's
            -- claim burst, and the sound of what was done.
            local card = filled and ICUI.office_card(filled) or nil
            -- A PLOT THAT LANDED bursts over its target's card, found after a
            -- redraw: the move changes the shares the cards are ordered by.
            -- Only on the Court tab, the one that draws party cards.
            local target = nil
            if op == "plot" and ICUI.view == "court" then
                local slug = plot_party(arg)
                if slug then
                    ICUI.refresh()
                    target = ICUI.party_card(slug)
                end
            end
            -- A GOVERNMENT CHOSEN is answered where the government is named:
            -- the picker closes onto the Court tab, and CA's starburst goes off
            -- over the glow that marks it in force.
            local glow = nil
            if op == "doctrine" and ICUI.view == "court" then
                ICUI.refresh()
                local panel = comp(ICUI.PANEL)
                glow = panel and comp("ic_gov_glow", panel)
            end
            if card then
                ICUI.play(ICUI.SOUNDS[op])
                ICUI.burst(card:Id())
            elseif target then
                ICUI.play(ICUI.SOUNDS[op])
                ICUI.burst(target:Id())
            elseif glow then
                -- SOUND AND BURST, NEVER CA'S PULSE: lib_campaign_ui says a
                -- highlight "inadvertently clears active shaders", and the
                -- glow's breathing is one (docs/UI_SHADERS.md, Traps).
                ICUI.confirm(nil, true, ICUI.SOUNDS[op])
                -- The glow is shown only while the court drifts, so it is lit
                -- here for the burst; the next redraw puts it back.
                show(glow, true)
                ICUI.burst("ic_gov_glow")
            else
                ICUI.confirm(nil, true, ICUI.SOUNDS[op])
            end
        end
    end
end
for _, op in ipairs({"appoint", "plot", "gov", "doctrine"}) do ICUI.ANSWERS[op] = picked(op) end

-- THE FILL: how many, with the good sound; or why none.
ICUI.ANSWERS.fill = function(_arg, done, why, spare)
    if done then
        ICUI.notice = string.format("%d seat%s filled.", spare or 0,
                                    spare == 1 and "" or "s")
        ICUI.confirm(nil, true, ICUI.SOUNDS.fill)
    else
        ICUI.notice = ICUI.reason_text(why, spare)
        ICUI.play(ICUI.SOUNDS.refused)
    end
end

-- THE BAD SOUND, deliberately. Sacking a man is not a win: it empties a seat
-- you were getting something from and insults the party he came from.
ICUI.ANSWERS.dismiss = function(arg)
    local R = ICUI.race()
    for slot, office in ipairs(R.OFFICES) do
        if office.slug == arg then
            ICUI.confirm(comp(ICUI.CARD .. "_" .. slot, comp(ICUI.PANEL)), false,
                         ICUI.SOUNDS.dismiss)
        end
    end
    ICUI.notice = nil
end

-- ONE ACTION IN FLIGHT. In multiplayer the answer comes back with the trigger,
-- and until it does the picker is still open and every button still live: a
-- second click would send the action again, and both copies land on every
-- machine.
-- The answer ends the wait, and so does closing the panel, so a trigger that
-- never comes back cannot leave the court dead.
function ICUI.send(faction, op, arg)
    if ICUI.waiting then return false end
    -- SET BEFORE SENDING, so an answer that arrives inside the send still finds
    -- it to clear. Nil in single player, where the answer has already run when
    -- mp_send returns.
    ICUI.waiting = IC.is_mp() or nil
    local sent = IC.mp_send(faction, op, arg)
    if not sent then ICUI.waiting = nil end
    return sent
end

function ICUI.after_op(faction_key, op, arg, done, why, spare)
    local mp = IC.is_mp()
    if mp and faction_key ~= ICUI.player() then return end
    ICUI.waiting = nil
    -- THE COURT SHUT BEFORE THE ANSWER CAME: its notice is dropped rather than
    -- shown at the next open, perhaps a turn later.
    if mp and not comp(ICUI.PANEL) then return end
    local answer = ICUI.ANSWERS[op]
    if answer then answer(arg, done, why, spare) end
    if mp then ICUI.refresh() end
end
IC.after_op = ICUI.after_op

function ICUI.toggle()
    if comp(ICUI.PANEL) then ICUI.close() else ICUI.open() end
end

-- OUT OF CORE'S QUEUE ALTOGETHER (Great Guilds player report, 2026-10-09: "click
-- sound, nothing opens", and again after the first fix). Since 9.0 lib_core calls
-- listeners unprotected, and core:event_callback tests EVERY listener's condition
-- before it calls any callback (lib_core.lua 1978-1990): one mod's condition that
-- throws drops the whole click, so index 1 of core.event_listeners was not first
-- enough. ICUI.click_first lifts all four, in this order, into
-- events.ComponentLClickUp - the engine's own list that core's dispatcher is one
-- entry of; CA's wh2_campaign_traits.lua writes to events.* the same way. Each goes
-- in there BEFORE it leaves core's, so a missing events table leaves it where core
-- put it, and its wrapper never throws into the engine.
ICUI.CLICKS = {"ic_click", "ic_map_click", "ic_char_switch", "ic_pool_price_click"}

function ICUI.click_first()
    pcall(function()
        local list = core.event_listeners.ComponentLClickUp
        for k = #ICUI.CLICKS, 1, -1 do
            for i = #list, 1, -1 do
                local l = list[i]
                if l.name == ICUI.CLICKS[k] then
                    table.insert(events.ComponentLClickUp, 1, function(context)
                        pcall(function()
                            if l.condition == true or l.condition(context) then
                                l.callback(context)
                            end
                        end)
                    end)
                    table.remove(list, i)
                    break
                end
            end
        end
    end)
end

-- Named, so the harness can make a failed click throw again instead of vanishing.
function ICUI.click_failed(id, err)
    IC.warn("IRON COURT: a click on " .. tostring(id) .. " failed: " .. tostring(err))
end

function ICUI.register()
    ICUI.on_click = function(context)
        local id = context.string
        if id == ICUI.BTN then
            -- NOT OPENED BETWEEN TURNS, but an open court can still be shut.
            if comp(ICUI.PANEL) or ICUI.player_turn() then ICUI.toggle() end
        elseif id == "ic_close" then
            ICUI.close()
        elseif id == "ic_help" and comp(ICUI.PANEL) then
            ICUI.toggle_help()
            ICUI.refresh()
        elseif ICUI.HELP_TOPIC_INDEX[id] and comp(ICUI.PANEL) then
            ICUI.help_page = ICUI.HELP_TOPIC_INDEX[id]
            ICUI.refresh()
        elseif ICUI.TAB_VIEW[id] and comp(ICUI.PANEL) then
            -- A tab is also how you abandon the picker: it is modal, and a modal
            -- with no way out is worse than no modal.
            ICUI.pick = nil
            ICUI.list_rescroll()
            ICUI.notice = nil
            ICUI.law_cat = nil
            -- THE LAWS TAB OPENS ON THE VOTE ITS MARKER MEANS: a
            -- party's proposal still waiting for your answer, else the board.
            if ICUI.TAB_VIEW[id] == "laws" then
                local me = ICUI.player()
                for _, cat in ipairs(IC.R(me).LAW_ORDER) do
                    local v = me and IC.law_vote_of(me, cat)
                    if v and v.proposer ~= IC.CROWN and not v.answered then
                        ICUI.law_cat = cat
                        break
                    end
                end
            end
            ICUI.view = ICUI.TAB_VIEW[id]
            ICUI.refresh()
        -- A COLUMN'S ARROW. The arrows are hidden on the views and columns
        -- that do not sort, but a hidden component still reports a click if
        -- something else ever shows it - so the guard is in click_column, which
        -- answers false for a column this view has no mode for, rather than in
        -- whether the branch was reached.
        elseif ICUI.HSORT_INDEX[id] and comp(ICUI.PANEL) then
            if ICUI.click_column(ICUI.live_view(), ICUI.HSORT_INDEX[id]) then
                ICUI.refresh()
            end
        elseif id == "ic_card_button" and comp(ICUI.PANEL) then
            ICUI.on_office_click(context)
        -- THE MOVE CARD'S OWN BUTTON: the plot card has its own file and child
        -- names, so it needs its own branch. Unrouted, the click arrives at
        -- root > derpy_ic_panel > derpy_ic_plot_N > ic_plot_go with no error
        -- and nothing listening.
        elseif id == "ic_plot_go" and comp(ICUI.PANEL) then
            ICUI.on_plot_click(context)
        -- THE PARTY CARD, WHOLE: its own id, or any cell on it that is
        -- interactive for a tooltip and so reports itself instead.
        elseif (ICUI.PARTY_CHILD_XY[id]
                or string.match(id or "", "^" .. ICUI.PARTY .. "_%d+$"))
                and comp(ICUI.PANEL) then
            ICUI.on_party_click(context)
        elseif ICUI.ACT_MOVE[id] and comp(ICUI.PANEL) then
            ICUI.on_act_click(id)
        elseif id == "ic_fill" and comp(ICUI.PANEL) then
            ICUI.on_fill_click()
        elseif id == "ic_gov_btn" and comp(ICUI.PANEL) then
            ICUI.pick = {kind = "doctrine"}
            ICUI.list_rescroll()
            ICUI.notice = nil
            ICUI.refresh()
        -- THE LAWS TAB: a whole law card chooses it, and the pane's button
        -- proposes it or opens its vote.
        elseif string.match(id or "", "^" .. ICUI.LAW .. "_%d+$") and comp(ICUI.PANEL) then
            local cat, opt = ICUI.law_at(tonumber(string.match(id, "_(%d+)$")) or 0)
            if cat then
                ICUI.law_sel, ICUI.notice = {cat, opt}, nil
                ICUI.refresh()
            end
        elseif id == "ic_law_p_btn" and comp(ICUI.PANEL) then
            local b = ICUI.law_btn
            if b and b.kind == "vote" then
                ICUI.law_cat = b.category
            elseif b then
                ICUI.send(ICUI.player(), "law_propose", b.category .. "|" .. b.option)
            end
            ICUI.refresh()
        -- THE VOTE SCREEN: the hand, the way back, and a block's Win button,
        -- whose block is its parent.
        elseif id == "ic_lv_back" and comp(ICUI.PANEL) then
            -- A WAR VOTE GOES BACK TO PETITIONS, where it was opened from.
            if ICUI.law_cat == IC.COUNCIL then ICUI.view = "petitions" end
            ICUI.law_cat, ICUI.notice = nil, nil
            ICUI.refresh()
        elseif string.match(id or "", "^ic_lv_st_%d$") and comp(ICUI.PANEL) and ICUI.law_cat then
            local i = tonumber(string.match(id, "(%d)$"))
            ICUI.send(ICUI.player(), "law_stance", ICUI.law_cat .. "|" .. ICUI.LAW_STANCES[i])
            ICUI.refresh()
        elseif string.match(id or "", "^ic_lv_lvl_%d$") and comp(ICUI.PANEL) and ICUI.law_cat then
            ICUI.send(ICUI.player(), "law_push", ICUI.law_cat .. "|" .. string.match(id, "(%d)$"))
            ICUI.refresh()
        -- PASS NOW AND FAIL NOW ONLY. The war vote's gold overrules, over_3
        -- and over_4, have their own branch below and must not fall into this
        -- one: it reads the last digit as "pass" or "fail".
        elseif string.match(id or "", "^ic_lv_over_[12]$") and comp(ICUI.PANEL) and ICUI.law_cat then
            local pass = string.match(id, "(%d)$") == "1"
            ICUI.send(ICUI.player(), "law_overrule", ICUI.law_cat .. "|" .. (pass and "1" or "0"))
            ICUI.refresh()
        -- THE SAME FOR GOLD, a war vote's only: over_3 passes, over_4 fails.
        elseif string.match(id or "", "^ic_lv_over_[34]$") and comp(ICUI.PANEL) and ICUI.law_cat == IC.COUNCIL then
            local pass = id == "ic_lv_over_3"
            ICUI.send(ICUI.player(), "law_overrule", IC.COUNCIL .. "|" .. (pass and "1" or "0") .. "|1")
            ICUI.refresh()
        elseif string.match(id or "", "^ic_lb_win_%d$") and comp(ICUI.PANEL) and ICUI.law_cat then
            local block = ICUI.clicked_index(context)
            local k = tonumber(string.match(id, "(%d)$"))
            local cqi = block and ICUI.lb_men[block] and ICUI.lb_men[block][k]
            if cqi then ICUI.send(ICUI.player(), "law_win", ICUI.law_cat .. "|" .. tostring(cqi)) end
            ICUI.refresh()
        elseif string.match(id or "", "^ic_gc_btn_%d$") and comp(ICUI.PANEL)
                and ICUI.pick and ICUI.pick.kind == "doctrine" then
            local i = tonumber(string.match(id, "(%d)$"))
            if ICUI.gc_may[i] and ICUI.gc_slugs[i] then
                ICUI.send(ICUI.player(), "doctrine", ICUI.gc_slugs[i])
            end
            ICUI.refresh()
        elseif id == "ic_row_e" and comp(ICUI.PANEL) then
            ICUI.on_row_action(context)
        -- THE SECOND BUTTON EXISTS ONLY ON THE PETITIONS TAB. fill_rows hides it
        -- everywhere else, and a hidden button cannot be clicked.
        elseif id == "ic_row_f" and comp(ICUI.PANEL) then
            if ICUI.live_view() == "petitions" then
                ICUI.on_petition_click(context, false)
            end
        end
    end
    core:add_listener("ic_click", "ComponentLClickUp", true, function(context)
        local ok, err = pcall(ICUI.on_click, context)
        if not ok then ICUI.click_failed(context.string, err) end
    end, true)
end

cm:add_first_tick_callback(function()
    ICUI.register()
    ICUI.click_first()
    ICUI.place_opener(1)
end)

-- A SECOND CHANCE, EVERY TURN. BTN_TRIES x the 1s delay is a 12 second window
-- after first tick, and a HUD still building then (intro cutscene, slow load)
-- would leave the campaign with no way into the court. The Great Guilds
-- re-enters its chain here for the same reason. place_opener is idempotent: it
-- reuses the existing component, recomputes the anchor, and logs only when the
-- button moves.
core:add_listener("ic_opener_place", "FactionTurnStart", true, function()
    ICUI.place_opener(1, true)
end, true)

-- AND WHEN CA'S INTRO ENDS. A new campaign's intro keeps the strip off screen for
-- longer than the first-tick window, and the next turn start is a whole turn away.
-- CA's own advice and tours start on this event.
core:add_listener("ic_opener_intro", "ScriptEventCampaignIntroComplete", true, function()
    ICUI.place_opener(1)
end, true)

-- THE HUB'S REGISTRATION. A plain table, so it works whether this file loads before or
-- after any hub copy. live/wants read what gate_opener and pulse_opener last drew.
DERPY_HUB_QUEUE = DERPY_HUB_QUEUE or {}
table.insert(DERPY_HUB_QUEUE, {
    key = ICUI.HUB_KEY, button = ICUI.BTN, order = 1,
    label = function() return "The Iron Court" end,
    live = function() return ICUI.opener_live ~= false end,
    wants = function() return ICUI.pulsing == true end,
})

-- THE BASELINE FOR THE CHANGE NUMBERS, synchronously: this file registers
-- before the model, so this runs before the turn's own changes land. The local
-- player only, and nothing here touches the model or the save.
core:add_listener("ic_baseline", "FactionTurnStart", true, function(context)
    local faction = context:faction()
    if not faction or faction:is_null_interface() then return end
    if faction:name() ~= ICUI.player() then return end
    pcall(ICUI.take_baseline, faction:name())
end, true)

-- HIS TURN ENDING: the court closes and its button greys for the round. The
-- event and not the end-turn button's click, because the keyboard shortcut
-- ends the turn too and raises no click - the Exchange's reasoning.
core:add_listener("ic_turn_end", "FactionTurnEnd", true, function(context)
    local faction = context:faction()
    if not faction or faction:is_null_interface() then return end
    if faction:name() ~= ICUI.player() then return end
    if comp(ICUI.PANEL) then pcall(ICUI.close, true) end
    ICUI.gate_opener(false, false)
end, true)

-- THE SUMMARY, on the player's own turn start and ONE TICK LATE: this file's
-- listeners are registered before the model's, so read now it would describe
-- the court before its turn - terms not yet ended, clocks not yet moved.
core:add_listener("ic_opener_tip", "FactionTurnStart", true, function(context)
    local faction = context:faction()
    if not faction or faction:is_null_interface() then return end
    if faction:name() ~= ICUI.player() then return end
    cm:callback(function() ICUI.update_opener_tip() end, 0)
end, true)

-- The standing plate's three triggers: WHO, then WHERE, then HOW MUCH. Each
-- can move without the other two doing anything, so each gets its own.

-- WHO. The only thing that says whose panel is about to open. It fires BEFORE
-- the panel exists, so this records the man and does not try to draw: the panel
-- event below is what draws.
core:add_listener("ic_char_selected", "CharacterSelected", true, function(context)
    local character = context:character()
    if not character or character:is_null_interface() then
        ICUI.selected_cqi = nil
        return
    end
    ICUI.selected_cqi = character:command_queue_index()
end, true)

-- A SETTLEMENT SELECTED: its edict buttons, once the engine has filled them.
-- THE KEY, NEVER THE REGION: a script interface dies with the event that handed
-- it over, and the callbacks run 0.1s and 0.5s later. Read then, it is freed
-- memory - a native crash no pcall catches, and only when the memory has been
-- reused, which a settlement just taken makes likely (Workshop, 2026-11-05).
core:add_listener("ic_edicts", "SettlementSelected", true, function(context)
    local ok, key = pcall(function() return context:garrison_residence():region():name() end)
    if not ok or not key then return end
    for _, delay in ipairs(ICUI.EDICT_DELAYS) do
        cm:callback(function() ICUI.apply_edict_lock(cm:get_region(key)) end, delay)
    end
end, true)

-- WHERE. PanelOpenedCampaign fires for EVERY panel, so the name test is not
-- optional - without it this runs on the settlement panel, the diplomacy screen
-- and everything else, looking for an anchor that is not there.
--
-- ONE TICK LATER. The panel exists when this fires but its children have not
-- settled, so dy_rank's position would be read mid-layout (the same fault that
-- can put the opener 133px off its slot). A callback of 0 puts the read after
-- the layout pass rather than inside it.
core:add_listener("ic_char_panel", "PanelOpenedCampaign", true, function(context)
    if context.string ~= ICUI.STANDING_PANEL then return end
    ICUI.standing_shut = nil
    cm:callback(function() ICUI.show_standing() end, 0)
end, true)

-- ANOTHER MAN PICKED IN THE OPEN PANEL: any click while it is up, looked at
-- again once the panel has swapped. show_standing reads the panel's man and is
-- safe to call when nothing changed.
core:add_listener("ic_char_switch", "ComponentLClickUp", true, function()
    if not comp(ICUI.STANDING_PANEL) then return end
    for _, delay in ipairs(ICUI.STANDING_DELAYS) do
        cm:callback(function() ICUI.show_standing() end, delay)
    end
end, true)

core:add_listener("ic_char_panel_shut", "PanelClosedCampaign", true, function(context)
    if context.string ~= ICUI.STANDING_PANEL then return end
    ICUI.selected_cqi = nil
    ICUI.standing_shut = true
    ICUI.show_standing()
end, true)

-- A STARTING LORD'S PRICE ON HIS RECRUIT LORD CARD.
--
-- The engine hires a lord already in character_list for nothing and HIDES the
-- cost on his card (read live: recruitment_cost_holder invisible, the text
-- "0"). IC.raise_hired charges IC.SEED_PRICE at his hire, so the card says so.
-- The engine builds the cards afresh at every open and leaves a written price
-- alone after that (measured: it held through a click on the card and 3s), so
-- this paints at the open and after any click while the panel is up, since a
-- tab rebuilds the list. A card's CcoCampaignCharacter is the cqi of a real man
-- and "character_details_N" for a minted candidate, which tonumber leaves nil.
ICUI.POOL_PANEL = "character_panel"
ICUI.POOL_LIST = {"character_panel", "general_selection_panel", "character_list_parent",
                  "character_list", "listview", "list_clip", "list_box"}

function ICUI.price_pool_cards()
    local fk = ICUI.player()
    if not fk or not core:is_ui_created() then return 0 end
    local list = find_uicomponent(core:get_ui_root(), unpack(ICUI.POOL_LIST))
    if not is_uicomponent(list) then return 0 end
    local seeded = IC.seeded_lords(fk)
    local painted = 0
    for i = 0, list:ChildCount() - 1 do
        local card = UIComponent(list:Find(i))
        local cqi = tonumber(card:GetContextObjectId("CcoCampaignCharacter"))
        local price = cqi and seeded[cqi] and IC.seed_price(fk, cqi)
        if price then
            local cost = find_uicomponent(card, "recruitment_cost")
            local holder = find_uicomponent(card, "recruitment_cost_holder")
            if is_uicomponent(cost) and is_uicomponent(holder) then
                cost:SetText(tostring(price), "")
                holder:SetVisible(true)
                painted = painted + 1
            end
        end
    end
    return painted
end

function ICUI.price_pool_later()
    for _, delay in ipairs(ICUI.STANDING_DELAYS) do
        cm:callback(function() pcall(ICUI.price_pool_cards) end, delay)
    end
end

core:add_listener("ic_pool_price", "PanelOpenedCampaign", true, function(context)
    if context.string ~= ICUI.POOL_PANEL then return end
    ICUI.price_pool_later()
end, true)

core:add_listener("ic_pool_price_click", "ComponentLClickUp", true, function()
    if not comp(ICUI.POOL_PANEL) then return end
    ICUI.price_pool_later()
end, true)

-- HOW MUCH. A man's standing moves at every turn start - income, and whatever he
-- won in the field - so a plate left up across one would keep showing last
-- turn's figure.
core:add_listener("ic_standing_refresh", "FactionTurnStart", true, function()
    ICUI.show_standing(true)
end, true)

-- THE SCREEN'S SHARE OF THE LAYOUT.
--
-- Every layout number in this file is typed for a 1920x1080 box. ICUI.open fits
-- the box to the screen - the widest 16:9 rectangle it holds, 1600 to 2560 -
-- and apply_scale rebuilds every scaled value from BASE for that box, so a
-- second open at another size never scales an already scaled number. Below
-- 1920 the panel is also built from the compact copies of its five files, one
-- font size down, because text shrinks by a font step while boxes shrink by
-- the box.
--
-- THE RULE IS sc() AND sc_box() IN tools/gen_ic_ui.py, in integers, and the
-- packing gate runs this apply_scale against the generator's at_box() at three
-- widths. Game Lua is float32; every product here is under 2^24, so each one
-- is exact and the floor lands where Python's // does. A cell scales by its
-- EDGES rather than its size, so two cells that touch at 1920 still touch at
-- every width. See docs/superpowers/specs/2026-09-24-iron-court-ui-scale-design.md.
ICUI.BW = 1920
ICUI.COMPACT = false

function ICUI.sc(v)
    return math.floor((v * ICUI.BW + 960) / 1920)
end

-- THE BOX FOR A SCREEN. CA floors the screen a script sees at 1600x900, so the
-- bottom clamp is theirs; the top one is ours - past 2560 the rows would only
-- get taller, and the ground either side is the better use of the width.
function ICUI.box_for(sw, sh)
    local bw = math.floor(math.min(sw or 0, (sh or 0) * 16 / 9))
    if bw < 1600 then bw = 1600 elseif bw > 2560 then bw = 2560 end
    return bw, math.floor(bw * 9 / 16)
end

-- AN OVERRIDE'S SHARE at the current box: all of it at 1600, none from 1920.
function ICUI.fade(d)
    if ICUI.BW >= 1920 then return 0 end
    return math.floor((d * (1920 - ICUI.BW) + 160) / 320)
end

-- ONE CELL, BY ITS EDGES, plus its faded override. A square cell stays square:
-- a flag drawn into a 14x13 cell is a squashed flag.
function ICUI.sc_box(b, over)
    local x, y = ICUI.sc(b[1]), ICUI.sc(b[2])
    local w = ICUI.sc(b[1] + b[3]) - x
    local h = ICUI.sc(b[2] + b[4]) - y
    if b[3] == b[4] then
        w = math.min(w, h)
        h = w
    end
    if over then
        x = x + ICUI.fade(over[1])
        y = y + ICUI.fade(over[2])
        w = w + ICUI.fade(over[3])
        h = h + ICUI.fade(over[4])
    end
    return {x, y, w, h}
end

-- WHAT apply_scale REBUILDS, and what it leaves alone on purpose. A layout
-- number in none of these lists keeps its 1920 size on a 1600 screen with
-- every check green, which is why the harness refuses one.
ICUI.SCALED = {
    "ROWS_X", "ROWS_Y", "ROW_PITCH", "ROW_W", "ROW_H", "HDR_GAP", "HDR_Y",
    "DIAL_R", "DIAL_CX", "DIAL_CY", "CREST_R", "CREST_PX", "SHARE_R", "SHARE_W",
    "SHARE_H", "PORT_W", "PORT_H", "CREST_W", "CREST_H",
    "CARDS_X", "CARDS_Y", "CARD_GAP_X", "CARD_GAP_Y", "CARD_W", "CARD_H", "CONTENT_W",
    "PLOTS_X", "PLOTS_HDR_Y", "PLOTS_HDR_H", "PLOTS_Y", "PLOT_W", "PLOT_H",
    "PLOT_PAD", "PLOT_FOOT_PAD", "PLOT_ICON_PX", "PLOT_INNER_W", "FIRE_LIFT",
    "PARTY_GAP_X", "PARTY_GAP_Y", "PARTY_W", "PARTY_H", "PARTIES_X", "PARTIES_Y",
    "GM_ROW_X", "GM_ROW_Y", "GM_ROW_W", "GM_ROW_H", "GM_ROW_PITCH",
    "GM_SLIDER_W", "GM_SLIDER_GAP", "GM_HANDLE_H",
    "LIST_SLIDER_W", "LIST_SLIDER_GAP", "LIST_HANDLE_H",
    "LAW_W", "LAW_H", "LAWS_X", "LAWS_Y", "LAW_GAP_X", "LAW_GAP_Y",
    "LB_W", "LB_H", "LB_X", "LB_Y", "LB_SIDE_DX", "LB_GAP",
}
-- A cell by name is {x, y, w, h} and scales by its edges. A grid point is
-- {x, y} and scales per coordinate: a card width rounded down once and
-- multiplied by five runs a tier past its column at some widths.
ICUI.SCALED_TABLES = {
    "PANEL_XY", "ROW_CHILD_XY", "CARD_CHILD_XY", "PARTY_CHILD_XY", "PLOT_CHILD_XY",
    "CARD_XY", "PARTY_XY", "PLOT_XY", "COURT_SECTION_XY",
    "GM_ROW_CHILD_XY",
    "LAW_CHILD_XY", "LB_CHILD_XY", "LAW_XY", "LB_XY",
}
-- Rebuilt from the scaled cells rather than scaled on their own, so they cannot
-- disagree with the cells they describe.
ICUI.DERIVED = {
    "COL_WH", "COL_W", "CARD_CREST", "PARTY_CREST", "HSORT_DY",
    "SHARE_MIN_SLICES", "CREST_MIN_SLICES",
}
-- Counts and indices, SORTS' column numbers among them; the opener and the
-- standing line, which are not in the box; this block's own state; SHARE_INK,
-- which is how wide a figure DRAWS - the font decides that, and no font grows
-- past 1920; and HSORT_GAP, which mirrors the twui text inset LABEL_TX, the
-- same at every size.
ICUI.NOT_SCALED = {
    "TITLE_CAP", "HEADING_CAP", "PLATE_GAP", "PLATE_EST",
    -- A race's 1920 cells and the Chaos Dwarf snapshot (use_race copies them into
    -- BASE, which apply_scale scales), an image slot and the opener's slots.
    "RACE_XY", "CHD_BASE", "CARD_FRAME_INDEX", "OPENER_ICON_SLOTS",
    -- Each race's 1920 move grid; use_plot_grid copies one into BASE.
    "PLOT_GRIDS",
    "BTN_SIZE", "BTN_GAP", "BTN_TRIES", "DIAL_SLICES", "MAX_ROWS", "MAX_HOUSES",
    "PLATE_INDEX", "FACE_INDEX", "MASK_INDEX", "OX", "OY", "PLOT_COLS",
    "PLOT_COUNTS", "PLOT_DEPTH", "PLOT_BLURB_LINES", "PARTY_COLS", "PARTY_ROWS",
    "PARTY_SLOTS", "STANDING_W", "STANDING_H", "STANDING_DX", "STANDING_DY",
    "SHARE_INK", "HSORT_GAP", "HSORT_INDEX", "PULSE_SECONDS", "PULSE_STRENGTH",
    "TIP_PROVINCES", "SORTS", "BW", "BASE", "COMPACT_OVERRIDES", "BURST_SECONDS", "RIMS", "FLASH_SECONDS",
    "PARTY_SEL_INDEX", "EDICT_DELAYS", "HELP_SLOTS", "HELP_TOPIC_INDEX",
    "EDICT_NOTE_GAP", "WORDS_BORDER", "EDICT_NOTE_H", "STANDING_DELAYS",
    "GM_ROWS",
    "LAW_GLOW_INDEX", "LAW_SEL_INDEX", "LB_PER_SIDE", "LB_MEN", "LAW_SEGS", "LAW_LINES",
    "GOV_CARDS", "GC_RULE_LINES", "GC_LOY_LINES", "LV_LABEL_GAP",
}

-- PER-CELL CORRECTIONS AT THE SMALL END, in pixels at a 1600 box, faded to
-- nothing at 1920. Must match COMPACT_OVERRIDES in tools/gen_ic_ui.py, which
-- names the string that forced each one; the packing gate compares them.
ICUI.COMPACT_OVERRIDES = {
    ic_title = {0, 1, 0, -1},
    ic_alert = {0, 1, 0, -1},
    ic_card_name = {-1, 0, 2, 0},
    ic_card_need = {0, 0, 2, 0},
    ic_party_govs = {-2, 0, 2, 0},
    ic_plot_icon = {-5, 0, 0, 0},
    ic_plot_name = {-5, 0, 10, 0},
    ic_plot_b1   = {-5, 0, 10, 0},
    ic_plot_b2   = {-5, 0, 10, 0},
    ic_plot_b3   = {-5, 0, 10, 0},
    ic_plot_b4   = {-5, 0, 10, 0},
    ic_plot_cost = {-5, 0, 0, 0},
    ic_plot_go   = {5, 0, 0, 0},
    ic_row_a     = {0, 0, 6, 0},
    ic_row_d     = {-4, 0, 24, 0},
    ic_hdr_d     = {-4, 0, 0, 0},
    ic_hsort_d   = {-4, 0, 0, 0},
    ic_row_e     = {7, 0, 2, 0},
    ic_hdr_e     = {7, 0, 0, 0},
    ic_hsort_e   = {7, 0, 0, 0},
}

-- THE FILES THAT HAVE A COMPACT COPY: the five in the box.
ICUI.HAS_COMPACT = {
    [ICUI.PATH_PANEL] = true, [ICUI.PATH_ROW] = true, [ICUI.PATH_CARD] = true,
    [ICUI.PATH_PARTY] = true, [ICUI.PATH_PLOT] = true,
    [ICUI.PATH_GM_ROW] = true,
    [ICUI.PATH_LAW] = true, [ICUI.PATH_LAWBLOCK] = true,
}
function ICUI.path(p)
    local base = p
    if p == ICUI.PATH_PANEL then p = p .. (ICUI.SUFFIX or "") end
    if ICUI.COMPACT and ICUI.HAS_COMPACT[base] then return p .. "_compact" end
    return p
end

-- THE 1920 LAYOUT, as typed, taken once at load. Everything apply_scale writes
-- is computed from here and never from its own last answer.
local function copy_table(t)
    local out = {}
    for k, v in pairs(t) do
        if type(v) == "table" then out[k] = copy_table(v) else out[k] = v end
    end
    return out
end
ICUI.BASE = {}
for _, list in ipairs({ICUI.SCALED, ICUI.SCALED_TABLES, ICUI.DERIVED}) do
    for _, n in ipairs(list) do
        local v = ICUI[n]
        if type(v) == "table" then v = copy_table(v) end
        ICUI.BASE[n] = v
    end
end

-- THE PLAYER'S RACE'S MOVE GRID, as the 1920 layout apply_scale scales from,
-- and as the cells themselves until it does. Written in place, so nothing
-- holding ICUI.PLOT_XY holds a stale one, and trimmed, so a Chaos Dwarf grid
-- after a Dwarf one keeps no seventeenth cell.
function ICUI.use_plot_grid(race_key)
    local g = ICUI.PLOT_GRIDS[race_key or ""] or ICUI.PLOT_GRIDS.chd
    local xy = {}
    for i, p in ipairs(g.xy) do xy[i] = {p[1], p[2]} end
    ICUI.BASE.PLOT_XY = xy
    for k in pairs(ICUI.PLOT_XY) do
        if not xy[k] then ICUI.PLOT_XY[k] = nil end
    end
    for i, p in ipairs(xy) do ICUI.PLOT_XY[i] = {p[1], p[2]} end
    ICUI.plot_at, ICUI.PLOT_COUNTS = g.at, g.counts
end

function ICUI.apply_scale(bw)
    ICUI.BW = bw
    ICUI.COMPACT = bw < 1920
    local over = ICUI.COMPACT_OVERRIDES
    for _, n in ipairs(ICUI.SCALED) do
        local d = over[n]
        ICUI[n] = ICUI.sc(ICUI.BASE[n]) + (type(d) == "number" and ICUI.fade(d) or 0)
    end
    for _, n in ipairs(ICUI.SCALED_TABLES) do
        local base = ICUI.BASE[n]
        if type(base[1]) == "number" then
            ICUI[n] = ICUI.sc_box(base, nil)
        else
            -- IN PLACE, so nothing holding the table holds a stale one.
            local t = ICUI[n]
            for k, b in pairs(base) do
                if #b == 4 then
                    t[k] = ICUI.sc_box(b, over[k])
                else
                    t[k] = {ICUI.sc(b[1]), ICUI.sc(b[2])}
                end
            end
        end
    end
    -- THE DERIVED ONES. A column's default size is its cell's; a per-view width
    -- ends where it ended at 1920, scaled by the same edge rule as a cell.
    for j, key in ipairs(ICUI.ROW_KEYS) do
        local cell = ICUI.ROW_CHILD_XY[key]
        ICUI.COL_WH[j] = {cell[3], cell[4]}
    end
    for view, widths in pairs(ICUI.BASE.COL_W) do
        for j, w in pairs(widths) do
            local x = ICUI.BASE.ROW_CHILD_XY[ICUI.ROW_KEYS[j]][1]
            ICUI.COL_W[view][j] = ICUI.sc(x + w) - ICUI.sc(x)
        end
    end
    ICUI.CARD_CREST = ICUI.CARD_CHILD_XY.ic_card_crest[3]
    ICUI.PARTY_CREST = ICUI.PARTY_CHILD_XY.ic_party_crest[3]
    ICUI.HSORT_DY = ICUI.PANEL_XY.ic_hsort_a[2] - ICUI.PANEL_XY.ic_hdr_a[2]
    ICUI.SHARE_MIN_SLICES = ICUI.min_slices(ICUI.SHARE_R, ICUI.SHARE_INK)
    ICUI.CREST_MIN_SLICES = ICUI.min_slices(ICUI.CREST_R, ICUI.CREST_PX)
end

-- THE CHAOS DWARF 1920 VALUES a race may override, taken once at load from BASE.
ICUI.CHD_BASE = {CARD_XY = copy_table(ICUI.BASE.CARD_XY), PANEL_XY = {},
                 TITLE_CAP = ICUI.TITLE_CAP, HEADING_CAP = ICUI.HEADING_CAP}
for _, cells in pairs(ICUI.RACE_XY) do
    for k in pairs(cells) do
        if ICUI.BASE.PANEL_XY[k] then
            ICUI.CHD_BASE.PANEL_XY[k] = copy_table(ICUI.BASE.PANEL_XY[k])
        end
    end
end

-- A GRID RACE'S CARDS: one per office in IC.OFFICES order, at the cell
-- the race table names, at 1920. Must match gen_ic_ui.card_grid; the packing gate
-- runs this function and compares.
function ICUI.grid_xy(grid)
    local B = ICUI.BASE
    local band = grid.cols * B.CARD_W + (grid.cols - 1) * B.CARD_GAP_X
    local x0 = B.CARDS_X + math.floor((B.CONTENT_W - band) / 2)
    local out = {}
    for i, cr in ipairs(grid.cells) do
        out[i] = {x0 + cr[1] * (B.CARD_W + B.CARD_GAP_X),
                  B.CARDS_Y + cr[2] * (B.CARD_H + B.CARD_GAP_Y)}
    end
    return out
end

-- THE RACE INTO THE BASE, before apply_scale (contract). Every value it can change
-- is written for every race, the Chaos Dwarf one from CHD_BASE, so a court opened
-- after another race's is its own. A race-only cell is removed from the live table
-- too: apply_scale only writes the keys BASE holds and would leave it standing.
function ICUI.use_race(r)
    local B, C = ICUI.BASE, ICUI.CHD_BASE
    local mine = ICUI.RACE_XY[r.key] or {}
    for _, cells in pairs(ICUI.RACE_XY) do
        for k in pairs(cells) do
            local want = mine[k] or C.PANEL_XY[k]
            if want then
                B.PANEL_XY[k] = copy_table(want)
            else
                B.PANEL_XY[k] = nil
                ICUI.PANEL_XY[k] = nil
            end
        end
    end
    if r.layout == "grid" and r.grid then
        B.CARD_XY = ICUI.grid_xy(r.grid)
    else
        B.CARD_XY = copy_table(C.CARD_XY)
    end
    ICUI.ART = r.art or {}
    ICUI.SUFFIX = ICUI.ART.suffix or ""
    ICUI.TITLE_CAP = ICUI.ART.title_cap or C.TITLE_CAP
    ICUI.HEADING_CAP = ICUI.ART.heading_cap or C.HEADING_CAP
    ICUI.HELP = ICUI.help_for(r)
    ICUI.HELP_ICONS.bullet = ICUI.ART.bullet or ICUI.HELP_BULLET
    ICUI.TRAIT_ICON = ICUI.ART.trait_icon or ICUI.CHD_TRAIT_ICON
    ICUI.BAND_ICON = ICUI.ART.band_icon or ICUI.CHD_BAND_ICON
    ICUI.HELP_ICONS.court, ICUI.HELP_ICONS.trait = ICUI.TRAIT_ICON, ICUI.TRAIT_ICON
    ICUI.HELP_ICONS.crown = ICUI.BAND_ICON
end

-- THE POOLED CARDS' FRAME: CARD_LAYERS[1] in gen_ic_ui.py, the 9-sliced frame over
-- the tiled body, in the card, party, move and law files alike.
ICUI.CARD_FRAME_INDEX = 1
ICUI.SKIN_POOLS = {
    {"CARD", "CARD_XY", "CARD_W", "CARD_H"},
    {"PARTY", "PARTY_XY", "PARTY_W", "PARTY_H"},
    {"PLOT", "PLOT_XY", "PLOT_W", "PLOT_H"},
    {"LAW", "LAW_XY", "LAW_W", "LAW_H"},
}

-- THE RACE'S ART ON WHAT ITS PANEL FILE CANNOT CARRY (contract): the pooled files
-- are shared by every race, so their frame is re-pointed after CreateComponent, at
-- each pool's 1920 size - the size it was baked at, and the geometry the twui's
-- margin was set for. A race with no art.frame is left exactly as created.
function ICUI.skin(panel)
    if not panel then return end
    for _, p in ipairs(ICUI.SKIN_POOLS) do
        for i = 1, #ICUI[p[2]] do
            ICUI.skin_item(comp(ICUI[p[1]] .. "_" .. i, panel), p[1])
        end
    end
    for i = 1, #ICUI.LB_XY do
        ICUI.skin_buttons(comp(ICUI.LAWBLOCK .. "_" .. i, panel))
    end
end

-- THE BUTTONS IN THE FILES BOTH RACES SHARE, in the race's colour theme: image
-- 0 the plate, 1 its hover, as gen_ic_ui.py builds BTN_LAYERS / BTN_HOVER. The
-- same file names in another theme folder, so the plate keeps the twui's
-- geometry. A race with no art.theme keeps CA's red.
ICUI.BTN_FILES = {[0] = "button_square_medium_text_active.png",
                  [1] = "button_square_medium_text_hover.png"}
function ICUI.skin_buttons(c)
    local theme = (ICUI.ART or {}).theme
    if not (c and theme) then return end
    local names = {"ic_card_button", "ic_plot_go", "ic_row_e", "ic_row_f"}
    for k = 1, ICUI.LB_MEN or 0 do names[#names + 1] = "ic_lb_win_" .. k end
    for _, name in ipairs(names) do
        local b = comp(name, c)
        if b then
            for index, file in pairs(ICUI.BTN_FILES) do
                pcall(function() b:SetImagePath(theme .. file, index) end)
            end
        end
    end
end

-- A REFUSED BUTTON: every refusal is a label wrapped whole in ICUI.red, and CA's
-- red measures 2.4:1 at best on the blue plate and 1.4:1 at p95 on the red one, so
-- the plate turns to CA's grey disabled art and the label to cream. Run from
-- set_text, which every label goes through, so no refusal site can miss it. The
-- tab-shaped ribbons are not plates and keep their art.
ICUI.PLATE_BUTTONS = {ic_card_button = true, ic_plot_go = true, ic_row_e = true,
                      ic_row_f = true, ic_lv_over_1 = true, ic_lv_over_2 = true,
                      ic_lv_over_3 = true, ic_lv_over_4 = true,
                      ic_lv_back = true, ic_law_p_btn = true, ic_fill = true, ic_gov_btn = true}
function ICUI.plate_button(id)
    id = tostring(id)
    -- string.match, not find: WH3's find returns nothing at all for a ^ pattern.
    return ICUI.PLATE_BUTTONS[id] or string.match(id, "^ic_lb_win_%d+$") ~= nil
        or string.match(id, "^ic_gc_btn_%d+$") ~= nil
        or (string.match(id, "^ic_act_%a+$") ~= nil and id ~= "ic_act_hint")
end

function ICUI.grey_refused(c, text)
    -- A race with no theme greys in CA's default skin, which ships the same files.
    local theme = (ICUI.ART or {}).theme or ICUI.DEFAULT_SKIN
    local ok, id = pcall(function() return c:Id() end)
    if not (ok and ICUI.plate_button(id)) then return end
    local refused = string.sub(tostring(text), 1, 6 + #ICUI.RED) == "[[col:" .. ICUI.RED
    local files = refused and {[0] = "button_square_medium_text_inactive.png",
                               [1] = "button_square_medium_text_inactive.png"}
                          or ICUI.BTN_FILES
    for index, file in pairs(files) do
        pcall(function() c:SetImagePath(theme .. file, index) end)
    end
    -- Cream on the grey face, p5/p50/p95: blue theme 14.9/10.2/5.2:1, default
    -- skin 18.7/14.9/4.8:1. The grey itself says the button is refused.
    if refused then
        local inner = string.match(tostring(text), "^%[%[col:%w+%]%](.*)%[%[/col%]%]$")
        if inner then pcall(function() c:SetText(inner, "") end) end
    end
end

-- CA'S DEFAULT-SKIN ART IN THE RACE'S COLOUR THEME: the same file under the
-- theme's folder, where CA ships one (the plates, the round buttons, the sort
-- arrows and the Hell-Forge plates all have a blue twin). A race with no theme,
-- or a path outside the default skin, comes back as it went in.
ICUI.DEFAULT_SKIN = "ui/skins/default/"
function ICUI.themed(path)
    local theme = (ICUI.ART or {}).theme
    local base = ICUI.DEFAULT_SKIN
    if not (theme and path) or string.sub(path, 1, #base) ~= base then return path end
    return theme .. string.sub(path, #base + 1)
end

-- THE RACE'S PLATE under a readout we place beside CA's own panels (the
-- influence plate, the governor note). Read off the player's race, not ICUI.ART:
-- these show before the court panel has ever been opened. Their files are
-- shared and built on the Hell-Forge plate; a race with no note keeps it.
function ICUI.race_plate(c)
    local note = ((ICUI.race() or {}).art or {}).note
    if c and note then pcall(function() c:SetImagePath(note, 0) end) end
end

-- A SCROLLBAR HANDLE IN THE RACE'S THEME: the list file is shared and built with
-- CA's red handle (underlay at 0, handle at 1, as gen_ic_ui emits them). A race
-- with no theme keeps the file's own.
ICUI.SLIDER_HANDLE = {[0] = "ui/skins/default/slider_vertical_handle_underlay.png",
                      [1] = "ui/skins/default/slider_vertical_handle.png"}
function ICUI.skin_handle(handle)
    if not (handle and (ICUI.ART or {}).theme) then return end
    for i, p in pairs(ICUI.SLIDER_HANDLE) do
        pcall(function() handle:SetImagePath(ICUI.themed(p), i) end)
    end
end

-- THE CHOSEN LAW'S GLOW: the Hell-Forge plate, or its recolour in the race's theme.
function ICUI.law_glow()
    return ICUI.themed(ICUI.LAW_GLOW)
end

-- ONE CARD OF POOL `name` ("PARTY", ...): the party cards are made by their list,
-- after the panel, so they are skinned as they are made.
function ICUI.skin_item(c, name)
    ICUI.skin_buttons(c)
    local frame = (ICUI.ART or {}).frame
    if not (c and frame) then return end
    for _, p in ipairs(ICUI.SKIN_POOLS) do
        if p[1] == name then
            local path = string.format(frame, ICUI.BASE[p[3]], ICUI.BASE[p[4]])
            pcall(function() c:SetImagePath(path, ICUI.CARD_FRAME_INDEX) end)
        end
    end
end

-- THE OPENER'S GLYPH: slots 2 and 5 of derpy_ic_opener.twui.xml (standard and hover).
ICUI.OPENER_ICON_SLOTS = {2, 5}
function ICUI.skin_opener(button)
    local icon = (ICUI.race().art or {}).opener_icon
    if not (button and icon) then return end
    for _, i in ipairs(ICUI.OPENER_ICON_SLOTS) do
        pcall(function() button:SetImagePath(icon, i) end)
    end
end

-- FOR zzz_derpy_iron_court_ui_map.lua, which loads after this file:
-- script/campaign/mod loads in name order, and "_ui." sorts before "_ui_map".
ICUI.comp, ICUI.set_text, ICUI.loc, ICUI.show, ICUI.root = comp, set_text, loc, show, root
