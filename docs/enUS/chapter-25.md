# Social: per-tab sizes and sidekicks

SOCIAL: A SIZE FOR EACH TAB
Pals, Punks, Friends, Who, Guild, Chat and Raid have individual default sizes. The debug Com tab is supported too. Switching a bottom tab applies its default or the size you last set for that tab. Drag the corner or border to resize only the current tab. The title bar still moves the shared window. Per-tab dimensions are character-local; resizing one page does not overwrite another.

SCREEN SIZE AND RESET
Dimensions are bounded by the UI canvas. A smaller screen does not overwrite a preference saved for a larger display; it becomes available again when space returns. Combat defers native tab/geometry changes. Closing Social cancels pending opening and roster updates cannot reopen it. The ElvUI Social window / Reset window layout action also clears per-tab size preferences after confirmation. RUIS imports the active window position and dimensions while inactive per-tab preferences remain character-local.

GUILD MEMBER SIDEKICK
Click a Guild member row or Member details. An attached sidekick contains name/class/level, Rank, Zone, online/last-known state, Whisper, Invite, Guild Note and Officer Note. More space remains for the roster; only paging and counts stay below it. X closes the member panel only. Notes are directly editable; OK/Enter saves, Cancel/Escape discards. Native permissions and 31-character limits still apply.

ONE SIDEKICK SLOT, FOUR PANELS
Member details, Guild Info, Guild Log and Filter replace one another beside Social. Filter opens an attached sidekick; Apply and Clear filters affect the full corresponding list. Switching panels never submits or discards a draft. Clicking another member opens Member details; an unfinished Guild Info draft can be reopened later. Selecting a different member shows that member's notes; returning restores the original member's unsaved draft. Leaving the view or closing Social hides the sidekick, and passive roster updates cannot reopen it. Sidekicks follow window position, size, screen changes and profile fonts.
