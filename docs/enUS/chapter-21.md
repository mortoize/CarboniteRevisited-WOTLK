# Guild: Rank and Zone, MotD and note editing

OPENING AND ROSTER
Use /mcr guild or /mcr social and select Guild. Name, Class, Level, Rank, Zone and Status are visible together. Click column headings to sort; search matches name, class and rank. Prev / Next changes pages; the size button cycles 10/25/50/100. Filter uses the actual columns across the full roster; Apply applies it and Clear filters removes it. Status also cycles ascending, descending and original order. Offline shows the available offline data. Its zone is marked last known rather than live.

GUILD MOTD
Guild MotD appears above the roster. Edit the field directly. OK or Enter saves; Cancel or Escape discards. The native limit is 128 characters. Editing requires CanEditMOTD; permissions are not inferred from rank names.

GUILD INFO
Guild Info opens an attached sidekick beside Social. All guild members can read it; CanEditGuildInfo permits direct editing, up to 500 characters. Enter inserts a newline; OK saves, Cancel or Escape discards. X closes this panel only; the roster remains visible and the member editor draft is retained. Closing retains a draft for this session. Refresh requests current data. Saving is disabled while data is unavailable; confirmed empty text has its own status. Member details, Guild Info, Guild Log and Filter replace one another in the sidekick slot; switching never submits a draft. Closing Social also hides the sidekick.

GUILD LOG
Guild Log requests the game server's guild events: invite, join, promote, demote, remove and quit. Newer entries appear first. Prev/Next changes pages using the shared 10/25/50/100 page size; text also scrolls. Refresh requests an update. Loading, no response and an empty log have separate states. The log is read only.

PUBLIC AND OFFICER NOTES
Select a member or click Member details to open the attached member sidekick with details, Whisper/Invite and notes. Guild Note (Public Note) and Officer Note are directly editable independent fields with no Edit button. OK or Enter saves; Cancel or Escape discards the draft. Both native limits are 31 characters. Officer Note visibility requires CanViewOfficerNote and editing requires CanEditOfficerNote; public notes use CanEditPublicNote. Private content is hidden without view permission. Original English class, spec, spell and item names are retained.

DRAFTS AND SAVING
Drafts belong to the actual guild and member. Sorting or selecting someone else never redirects a draft to a different person. Cancel or Escape discards that draft; typing alone never writes to the guild. OK/Enter rechecks permission, membership, current native index and original text. Concurrent changes are not silently overwritten. Saving waits for server confirmation. A timeout requires refresh; there is no automatic resubmission. Drafts are memory-only and do not survive reload.

EXAMPLE
Select a member, type directly into Public Note and use OK or Enter. Wait for Saved. Officer Note is a separate field; these are independent saves.
