# Boutons Minimap : taille, espacement et mise en page

Clic gauche : carte. Clic droit : paramètres ElvUI. Clic du milieu : Guide. Le bouton de la minicarte n’a pas de menu contextuel. Les outils existants sont accessibles par des boutons dans Outils et raccourcis des paramètres de l’addon.

MOUVEMENT ET POSITION
Sur /mcr buttons, sélectionnez Déplacer les boutons.  Faites glisser l'ancre des boutons Carbonite en mode déplacement ElvUI, puis utilisez le bouton de verrouillage natif. Le lanceur C et le plateau se déplacent ensemble; la position est sauvegardée dans le profil ElvUI. La position du bouton de réinitialisation restaure seulement la position en haut à droite; la mise en page du bouton de réinitialisation restaure les tailles/gaps/shape. Le déménagement est désactivé au combat.  Près des bords gauche et inférieur, le plateau se développe vers l'intérieur de l'écran.

MINIMAP BUTTONS DÉFINITIONS
/mcr buttons ouvre directement les boutons ElvUI Carbonite Revisité / Minimap.  Vous pouvez également sélectionner cette page sous /mcr.  Contrôles de taille d'icônes collectés boutons: 16–48 unités UI, par défaut 28. L'écart entre les icônes est l'espace entre les bords des boutons : 0–20, par défaut 0. Gap en dessous de Carbonite est l'espace sous le bouton principal: 0–32, par défaut 0. La taille du bouton Carbonite est de 28–64, par défaut 44.  Aucune marge de conteneur cachée n'est ajoutée.  Exemple de colonne compacte : Icon taille 28, les deux contrôles Gap 0, Carbonite taille 44.

C'est bon.
La mise en page du lanceur est par défaut Vertical (down), suivant le bouton C vers le bas. Horizontal (gauche) s'étend à gauche; Grid utilise des colonnes de grille de lanceur, de 1 à 6, par défaut 4. Le sélecteur de colonne est actif uniquement pour Grid. Les mises en page s'enroulent dans une nouvelle colonne à gauche ou dans une nouvelle rangée ci-dessous aux bords de l'écran. Les boutons visibles conservent leur ordre relatif; les entrées cachées ou supprimées ne laissent pas de fentes vides. Pins de cartes, POI, nœuds et marqueurs de quête ne sont pas des lanceurs addon.

APPLIQUE ET RESET
Les changements apparaissent immédiatement en dehors du combat sans recharger.  Pendant le combat, seule la valeur de profil enregistrée change ; la géométrie du cadre est mise à jour par la suite. Les tailles et la disposition sont enregistrées par profil ElvUI.  Réinitialiser la mise en page du bouton restaure les tailles, les lacunes et la disposition verticale tout en conservant l'ordre des icônes, l'état élargi et les préférences de visibilité. Les données dockSide/column/spacing sont conservées; les contrôles de cette page régissent le nouveau plateau.

EXPAND ET VISIBILITÉ
Le bouton + s'étend et - s'effondre le plateau. Le clic-gauche sur Carbonite fait de même. Le plateau commence élargi et se souvient de votre choix. Le bouton principal, les bacs à bascule et les bacs n'ont pas de fond de panneau noir. Cacher le plateau du lanceur cache le plateau et bascule; Afficher le bouton Minimap Carbonite contrôle séparément le lanceur principal.  Désactivation de la gestion restaure les parents, les ancres, les échelles et les couches d'origine. /mcr status rapporte également les tailles et les lacunes configurées.

ORDRE DU LANCEMENT AUTOMATIQUE
Le grand bouton Carbonite reste séparé. L'horloge reste immédiatement au-dessous, avec un texte de profil normal et ses propres dimensions; elle est à l'extérieur du petit plateau d'icônes et reste visible lorsqu'elle s'effondre si l'horloge native est activée. L'ordre des bacs est Calendrier, Carte, Indicateur de courrier, Indicateur Dungeon Finder, propres addons Mortoize, puis d'autres lanceurs. Hidden Mail/Dungeon Finder ou d'autres boutons ne consomment aucun espace et retrouvent leur priorité lorsqu'ils sont montrés à nouveau.

Les propres addons sont identifiés par les noms réels du lanceur/broker et la famille Mortoize, pas tous les plugins ElvUI. Par exemple, GRM, GearLens, GuildDKP, Auctions, Raid Cooldowns, Raid Fails et DeathRollMate lorsque leurs lanceurs sont visibles et collectables.  Aucune icône supplémentaire n'est créée pour un addon sans lanceur.

L'ordre de sauvegarde existant est conservé au sein de chaque groupe. Le chargement tardif de ses propres icônes précède également les lanceurs tiers ; le réscannage et les changements de profil restent stables. Les priorités s'appliquent à chaque présentation et profil.  Vertical pousse vers le bas, tandis que Horizontal/Grid préservent le même ordre logique avec l'enveloppement de bord d'écran existant. La taille, les lacunes, la position et le style transparent de l'hôte sont préservés. Combat reporte l'arrangement; les actions de clic et les états des indicateurs d'origine restent inchangés.
