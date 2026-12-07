# Raid: subgroup movement and player swapping

OPENING
Use /mcr raid or the Social Raid tab. Eight groups hold at most five players each. Narrow windows use a scrollable two-column layout without shrinking names. L: raid leader, A: assistant, MT: Main Tank, MA: Main Assist. Class alone never implies healer/DPS role.

MOVE AND SWAP
Enable Edit groups. Drag a member onto an empty slot in another group to move, or onto another member to swap. The visual row within a subgroup is not a separate raid setting. Without dragging: select a player, choose Group and click Move. For a full group choose Swap with, then Swap. A subgroup never exceeds five members.

PERMISSION AND CONFIRMATION
Raid leaders and assistants can edit; members can view. Every operation rereads the roster and resolves current indices using actual member identity. It never relies on a stale raid1 index. Wait for RAID_ROSTER_UPDATE confirmation before another write. This Social editor edits outside combat; protected layout changes are also deferred.

NORMAL PARTY
A party has one five-player group. Its leader can Convert to Raid when native level/LFG requirements permit. Other members cannot convert. Ready check and Raid Info use native operations. Right click uses the selected member native raid menu.
