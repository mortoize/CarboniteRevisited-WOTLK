# Glossary and operational limits

ACTIVE OBSERVATION: a temporary record of a recently observed player, subject to TTL and capacity.
SAVED ATTACKER: a persistent GUID-based record of a qualifying player attack against your character, not a copy of the active list.
MANUAL PUNK NOTE: a personal, manually maintained note, separate from automatic attacker history.
GUID: the client's player identifier; persistent attacker matching uses more than a matching name.
UNIT TOKEN: a queryable client unit such as target or mouseover. A name in chat or a combat log is not by itself a unit token.
TTL: lifetime since the most recent observation, refreshed by new data.
COOLDOWN: minimum interval between repeated warnings, not observation lifetime.
SANCTUARY: an area reported as sanctuary by the client, such as Dalaran; not every friendly city is one.
SECURE / COMBAT LOCKDOWN: client restrictions on protected targeting buttons during combat. Geometry and target binding changes are deferred.
RANGE BRACKET: an estimated interval, not guaranteed exact yards. Unknown does not mean zero distance.
PEER REPORT: an observation received from another Carbonite user. It does not prove your client currently sees the opponent there and does not replace local GUID-based attacker identification.

WHAT THE SYSTEM DOES NOT PROMISE
No unrestricted nearby-player scan, stealth reveal or live coordinates for every name. No hostile inspection, GS/GLS request or GearScoreLite dependency for punk features. A reference node is not a guaranteed spawn; a quest marker does not establish server completion. The help language switch translates help only. Offline tests verify code behavior and do not replace checking rendering, audio and combat behavior in your client.
