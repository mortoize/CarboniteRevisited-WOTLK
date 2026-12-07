# Text inputs: focus border and caret

ACTIVE TEXT INPUTS
An editable field with actual pointer or keyboard focus has a persistent Mortoize-blue (76b8e7) border. WoW provides the native blinking insertion caret; where the client API supports it, the requested interval is 0.5 seconds. Hover alone does not activate an editor. Only the field with real focus is highlighted. Repeated layout/style updates do not restart its caret timing.

COVERAGE
Shared handling covers Guild search, MotD/Public/Officer/Guild Info, Favourites editors and search, Filter editors, inherited Guide/quest searches and Carbonite edit popups. A scrolling multiline editor highlights its visible viewport, keeping the background away from its text. EC single-line/multiline inputs, slider numeric editors, the Carbonite color picker R/G/B/HEX/alpha fields and Carbonite launcher mover grid/X/Y fields are included. Native Social fields receive the decoration only while owned by the Carbonite view.

FOCUS AND SAVING
Blur, disable, hide and pooled reuse restore the actual resting/profile border, including alpha. Changing focus or border color does not save data. Existing selection, copying, typing and each field's Enter/Escape/OK/Cancel behavior remain intact. Guild notes still require their existing explicit save action. No input-catching overlay or continuous cursor polling is added.

VALIDATION
Switch focus between adjacent fields, type and select text, then try Escape, close and reopen. Check long Guild Info and Favourites text while scrolling. Actual caret animation and pointer behavior require a live client check; offline widget tests verify Lua paths and requested C calls.
