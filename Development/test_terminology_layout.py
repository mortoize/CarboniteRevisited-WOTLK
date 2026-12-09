"""Reviewed HU terminology and bounded, addon-owned button captions (Lua 5.1)."""
import unittest
from test_localization import runtime

CASES = [('/mcr farm <itemID> [nearest|schools]', '/mcr farm <itemID> [nearest|schools]'), ('; loaded quests: ', '; betöltött questek: '), ('Attacker warning cooldown (seconds)', 'Támadójelzés CD-je (másodperc)'), ('Disable the original Carbonite, enable ElvUI, then reload the UI.', 'Kapcsold ki az eredeti Carbonite-ot, engedélyezd az ElvUI-t, majd töltsd újra a UI-t.'), ('Nearest available range bracket first, then name (ABC), then first detection time. Unknown distances are last. Class resolves from observed GUIDs without clicks or inspection. Layout changes apply outside combat without reload.', 'Sorrend: legközelebbi ismert távolságsáv, név (ABC), első észlelés ideje. Az ismeretlen távolságok kerülnek a végére. A class a megfigyelt GUID alapján azonosul, kattintás és inspect nélkül. Az elrendezés harcon kívül, reload nélkül frissül.'), ('No permission to view Officer Note.', 'Nincs jogod az Officer Note olvasásához.'), ('Opposing players observed through target, mouseover and combat log. Sanctuary areas (including Dalaran) are excluded by default; enable the sanctuary toggle to test there. Friendly cities such as Stormwind are not excluded. Dungeon and raid instances, battlegrounds, arenas and combat PvP zones are always disabled. Detection resumes after leaving according to your settings; party or raid membership in the open world does not disable it. Pins are approximate detection locations. No inspect or GS/GLS requests. No hidden-player radar or exact distance scan. Visible rows, width and row height apply outside combat without reload.', 'Ellenséges játékosok észlelése target, mouseover és combat log alapján. A sanctuary területek, köztük Dalaran, alapból ki vannak zárva; ottani próbához kapcsold be a sanctuary opciót. Baráti város, például Stormwind nincs kizárva. Dungeon, raid instance, battleground, arena és aktív PvP-zóna mindig tiltott. Kilépés után az észlelés a beállítások szerint folytatódik; nyílt világban a party- vagy raidtagság nem tiltja. A térképpontok közelítő észlelési helyek. Nincs inspect- vagy GS/GLS-lekérés, rejtettjátékos-radar vagy pontos távolságmérés. A sorok, a szélesség és a sormagasság harcon kívül, reload nélkül frissül.'), ('Party / convert to Raid to edit groups', 'Party / a csoportok szerkesztéséhez alakítsd raiddé'), ('Select a raid member. Drag onto an empty slot to move; onto another member to swap.', 'Válassz raidtagot. Üres helyre húzva áthelyezed; másik tagra húzva felcseréled őket.'), ('Usage: /mcr farm <itemID> [nearest|schools]', 'Használat: /mcr farm <itemID> [nearest|schools]'), ('Class', 'Class'), ('Alt left click toggle Watch List', 'Alt + bal kattintás: Questtracker váltása'), ('Show friend and guild positions in city', 'Barátok és guildtagok helyzete a városban'), ('Alt left click map', 'Alt + bal kattintás a térképen'), ('Alt right click map', 'Alt + jobb kattintás a térképen'), (' To guild', ' Guildnek'), ('Share quest data', 'Questadatok megosztása'), ('Show quest list and details side by side', 'Questlista és részletek egymás mellett'), ('Show quest id in list', 'Quest ID megjelenítése a listában'), ('Open Carbonite quest window using Alt-L', 'Carbonite Quest log megnyitása Alt+L-lel'), ('Show quest info in tooltips', 'Questadatok megjelenítése a tooltipekben'), ('Number of quest levels below player level to keep in memory', 'A játékos szintjénél legfeljebb ennyivel alacsonyabb szintű questek megőrzése'), ('Share quest status with party and show theirs', 'Questállapot megosztása a partyval és a tagok állapotának megjelenítése'), ('Auto turn in quests when talking to NPC (shift+ctrl inverts)', 'Questek automatikus leadása NPC-nél (Shift+Ctrl: fordított működés)'), ('Broadcast quest change messages to party', 'Questváltozások megosztása a partyval'), ('Show level and part number in quest links', 'Szint és rész sorszáma a questlinkekben'), ('Update completed quest history on login (gets from server)', 'Teljesített questek előzményeinek lekérése a szerverről belépéskor'), ('Always show watched quest areas on map', 'Követett questek területe mindig látszódjon a térképen'), ('Use one color per quest', 'Questen belül egységes szín'), ('Auto watch changed quests', 'Változó questek automatikus követése'), ('Auto remove watched quests when completed', 'Teljesített questek automatikus eltávolítása a trackerből'), ('Show distance to quest', 'Quest távolságának megjelenítése'), ('Quest complete color', 'Teljesített quest színe'), ('Quest incomplete color', 'Befejezetlen quest színe'), ('Put objective counts before objective names', 'Feladatszámlálók a feladatnevek előtt'), ('Hide when in a raid group', 'Elrejtés raidben'), ('Reset global and quest options', 'Általános és questbeállítások visszaállítása'), ('Quest line spacing', 'Questlista sorköze'), ('Quest size', 'Quest betűmérete'), ('Quest watch line spacing', 'Questtracker sorköze'), ('Quest watch size', 'Questtracker betűmérete'), ('Quests and tracker', 'Questek és tracker')]
ALIASES = []
HAS_BUTTON_LAYOUT = True

def client():
    v=runtime('huHU')
    if v.globals().L is None:v.globals().L=v.globals().A.Locale
    return v

class TerminologyLayoutTests(unittest.TestCase):
    def test_game_terms_ignore_obsolete_inline_hungarian(self):
        v=client()
        for i,term in enumerate(('Guild','Main','Alt','Class','Spec','Spell','Talent','Glyph','Quest','Loot','Cooldown','Premade','Healer','Tank','Strength','Armor Penetration')):
            with self.subTest(case=i):
                v.globals().term=term
                self.assertEqual(v.eval('L:Text(term,"Elavult magyarítás")'),term)

    def test_reviewed_hungarian_reaches_legacy_and_catalog_paths(self):
        v=client();g=v.globals()
        for i,(english,expected) in enumerate(CASES):
            with self.subTest(case=i):
                g.english=english;g.expected=expected
                self.assertEqual(v.eval('L:Text(english,"obsolete translation")'),expected)
                self.assertEqual(v.eval('L:TextID(L.englishIndex[english])'),expected)
                self.assertEqual(v.eval('L:Source(english)'),expected)

    def test_unreviewed_manual_text_and_non_hungarian_locale_keep_their_contract(self):
        v=client();g=v.globals()
        self.assertEqual(v.eval('L:Text("Uncatalogued local caption","Egyedi felirat")'),'Egyedi felirat')
        for i,(english,_) in enumerate(CASES):
            with self.subTest(case=i):
                g.english=english
                for code in ('enUS','deDE','frFR','ruRU','zhCN'):
                    g.code=code
                    self.assertEqual(v.eval('L:Text(english,"obsolete translation",code)'),v.eval('L:TextID(L.englishIndex[english],code)'))
        self.assertEqual(v.eval('GetLocale()'),'huHU')

    def layout(self):
        v=client()
        self.assertIsNotNone(v.globals().L.FitButton,'Caption layout API must exist')
        v.execute('''
        function widget(width)
         local b={width=width,scripts={}}
         local f={points={},text="Very long Hungarian caption",font="profile font",size=15,wrap=true}
         function f:ClearAllPoints()self.points={}end
         function f:SetPoint(point,parent,relative,x,y)self.points[point]={parent=parent,x=x,y=y}end
         function f:SetWordWrap(value)self.wrap=value end
         function f:SetNonSpaceWrap(value)self.nonspace=value end
         function f:SetJustifyV(value)self.vertical=value end
         function f:GetText()return self.text end
         function f:GetStringWidth()return #self.text*8 end
         function f:GetWidth()
          local left=self.points.LEFT;local right=self.points.RIGHT
          if left and right then return right.parent.width+right.x-left.x end
          return #self.text*8
         end
         function b:GetFontString()return f end
         function b:GetScript(event)return self.scripts[event]end
         function b:SetScript(event,handler)self.scripts[event]=handler end
         function b:IsProtected()return self.protected end
         b.label=f;return b
        end
        GameTooltip={visible=false}
        function GameTooltip:SetOwner(owner)self.owner=owner end
        function GameTooltip:GetOwner()return self.owner end
        function GameTooltip:SetText(text)self.text=text end
        function GameTooltip:Show()self.visible=true end
        function GameTooltip:Hide()self.visible=false end
        ''')
        return v

    def test_caption_bounds_follow_resize_without_changing_text_or_profile_font(self):
        v=self.layout();v.execute('b=widget(100);L:FitButton(b)')
        self.assertEqual(v.eval('b.label:GetWidth()'),92)
        v.execute('b.width=52')
        self.assertEqual(v.eval('b.label:GetWidth()'),44)
        self.assertEqual(v.eval('b.label.text'),'Very long Hungarian caption')
        self.assertEqual(v.eval('b.label.font'),'profile font')
        self.assertEqual(v.eval('b.label.size'),15)
        self.assertFalse(v.eval('b.label.wrap'));self.assertFalse(v.eval('b.label.nonspace'))
        v.execute('b.width=400')
        self.assertEqual(v.eval('b.label:GetWidth()'),392)

    def test_clipped_caption_tooltip_preserves_existing_handlers_and_owner(self):
        v=self.layout();v.execute('b=widget(80);L:FitButton(b);b.scripts.OnEnter(b)')
        self.assertTrue(v.eval('GameTooltip.visible'))
        self.assertEqual(v.eval('GameTooltip.text'),'Very long Hungarian caption')
        v.execute('other={};GameTooltip.owner=other;b.scripts.OnLeave(b)')
        self.assertTrue(v.eval('GameTooltip.visible'))
        v.execute('GameTooltip.owner=b;b.scripts.OnLeave(b)')
        self.assertFalse(v.eval('GameTooltip.visible'))
        v.execute('b.width=400;b.scripts.OnEnter(b)')
        self.assertFalse(v.eval('GameTooltip.visible'))
        v.execute('''
        b.scripts.OnEnter=nil;b.scripts.OnLeave=nil
        L:FitButton(b);enter=b.scripts.OnEnter;leave=b.scripts.OnLeave
        L:FitButton(b)
        assert(b.scripts.OnEnter==enter and b.scripts.OnLeave==leave)
        c=widget(80);handler=function()end;c.scripts.OnEnter=handler
        L:FitButton(c);assert(c.scripts.OnEnter==handler and c.scripts.OnLeave==nil)
        ''')

    def test_protected_and_label_free_buttons_are_untouched(self):
        v=self.layout();v.execute('''
        b=widget(80);b.protected=true;L:FitButton(b)
        assert(next(b.label.points)==nil and next(b.scripts)==nil and b.label.wrap)
        c={GetFontString=function()end};L:FitButton(c);L:FitButton(nil)
        ''')

if __name__=='__main__':unittest.main()
