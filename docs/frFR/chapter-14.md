# Données enregistrées, mises à jour et maintenance

PROCÉDURE DE MISE À JOUR 1. Quitter WoW. 2. Copier une copie personnelle WTF/SavedVariables les données si vous voulez un point de restauration. Interface/AddOns 4. Démarrez le client, vérifiez sa liste AddOns et vérifiez la version avec /mcr status. Évitez de nicher accidentellement AddOns/ElvUI_CarboniteRevisited/ElvUI_CarboniteRevisited.

QU'EST - CE QUI EST PRÉSERVÉ?
Les noms des variables enregistrées au niveau du compte sont MCRLEgacyData, MCRCombatOpts, MCRMapOpts et MCRgatherDB. Les noms de caractères sont MCRCharacterData et MCRPunkAttackers. Un fichier peut contenir plusieurs variables ; chaque nom de variable n'est pas un nom de fichier distinct. Les observations punk actives sont de courte durée; les agresseurs sauvés persistent. Les notes punk manuelles sont séparées de l'histoire des attaquants.  Oublier l'attaquant sélectionné n'est pas une réinitialisation des paramètres généraux.

Pourquoi le CLIENT ?
Le client enregistre son état in-memory lors de la sortie et peut écraser les modifications de SavedVariables manuelles effectuées pendant son exécution.  Mettre à jour les fichiers et restaurer les données personnelles avec le client fermé.  Faire des modifications de réglage ordinaires à travers l'interface.

RESET ET RESTORE
 Utilisez des outils et des actions de maintenance uniquement lorsque vous comprenez leur portée. Pour une fenêtre déplacée, vérifiez d'abord le verrouillage, la position, la taille et l'échelle.  Supprimer tout le répertoire WTF n'est pas une réparation normale. Réinstaller un ancien code ne restaure pas automatiquement les données personnelles plus anciennes ; utilisez votre sauvegarde pour cela. Ne combinez pas l'ancien cycle complet de Carbonite avec Revisité.

CHARACTER LAYOUTS ET ROLEUISYNC
 Dans Outils et maintenance, choisissez un realm.character dans le caractère Source, puis utilisez la disposition de fenêtre Importer. La confirmation recharge l'interface utilisateur. Window/list/toolbar les mises en page sont profondément copiées ; les antécédents de quête, de taxi, de nœud, de social et d'attaquant ne sont pas transférés. Le mouvement ultérieur ne modifie pas la mise en page du caractère source.

Pour un suiveur de RUIS, le prochain RUIS peut remplacer une importation manuelle de Carbonite. Capturez des modèles persistants sur le caractère et le talent de source commune configurés. Positions de carbonite et paramètres revisités en mode COMMON utilisent le modèle source commune. Les instantanés manquants sont maintenant répertoriés dans l'état plutôt que signalés comme une restauration complète. Drapeaux punk, limites, TTL, avertissements et dimensions HUD sont pris en charge; l'historique de l'agresseur réel et les données personnelles restent locaux.

Mortoize à Khamadore exemple de réservoir: sur Mortoize talent 1, déverrouiller le réservoir/DPS modèle dans la vue d'ensemble de RUIS. /ruis wa sauvegardez tous explicitement enregistre et publie la géométrie ALL WA tout en conservant les anciennes sélections de racine. Il s'agit d'une action maître, pas de capture automatique; un modèle verrouillé le bloque. /ruis capture sauve les modules restants, y compris le Carbonite. Rechargez ou déconnectez pour persister. Sur le réservoir Khamadore, /ruis apply, suivi d'un rechargement sur demande. Les déclencheurs WA, les scripts et les règles de chargement sont inchangés. /ruis wa restauration; la synchronisation automatique conserve une correspondance UID stricte.
