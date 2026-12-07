# Saved attackers and Raid Warning

A hostile-player combat event directed at your own character can create a saved attacker record by GUID. Relevant events include melee/ranged/spell damage, periodic damage, misses, drains/leeches, interrupts and debuffs. Healing, NPC activity and two other players fighting each other do not create your personal attacker record. Pet or guardian owners are not guessed from missing information.

A saved attacker observed locally again can trigger a strong Raid Warning and sound. This is local to your screen; it does not send raid chat. The default per-attacker cooldown is 60 seconds, with a separate global minimum of five seconds between warnings. Raid Warning for saved attackers controls the warning and the cooldown can be adjusted from 30 to 300 seconds.

Saved attackers lists the history. Forget selected attacker removes one record. History defaults to 200 records and is configurable up to 500, separately from the smaller active detection list. Records are isolated by character and realm and survive restarts. Entering a battleground or arena does not delete history, but recording and warnings stop there.
