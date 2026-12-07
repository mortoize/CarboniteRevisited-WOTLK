# Dépannage par symptôme

MODULE MISSANT / ANNÉE DE LA VERSION
 Vérifiez ElvUI et revisité dans la liste AddOns, le chemin d'installation client réel, la profondeur d'extraction ZIP et /mcr status version.  Mettre à jour un dossier WoW différent ne met pas à jour le client que vous lancez.

MINIMAP DUPLICATIF OU DIMISÉ
 Vérifiez le mode intégré et si un autre addon est également propriétaire de la minicarte native. Les changements de propriété peuvent nécessiter une réinitialisation/reload. La découverte du bouton peut être retardée après la connexion. Changez le comportement d'un addon à la fois. Si la carte ne vous suit pas, vérifiez le mode de suivi séparément; ce n'est pas un réglage de taille.

PAS DE PUNQUES / LISTE DISPONIBLE
 Vérifiez le commutateur maître, la fenêtre de détection Afficher, l'option sanctuaire et l'état du champ de bataille/arena d'abord.  Puis obtenir une nouvelle cible de faction opposée/mouseover observation. TTL et capacité réduisent intentionnellement la liste active. L'historique des attaquants sauvegardés ne signifie pas que le joueur est actuellement observable.

CLASSE OU RÉGIME DE MISSAGE
 Classe : le client n'a pas résolu le GUID ; l'addon ne l'invente pas. Gamme : un nom de log de combat seul n'est pas un jeton d'unité, et la bibliothèque de la gamme ne peut pas fournir de données pour chaque joueur. L'inspection de l'hostilité ne résout pas ces cas. La réorganisation peut attendre pendant le combat pour préserver la cohérence du nom affiché/target.

PAS DE RW OU DE SOIN
Est-ce que le joueur est dans les attaquants sauvés ? Y avait-il une nouvelle observation locale ? Est-ce que l'avertissement est activé, a-t-il été effectué à la fois sur le plan personnel et sur celui des cinq secondes, et la zone est-elle activée?  Vérifiez également les paramètres audio du client. La RW locale n'a pas besoin d'une autorisation de perquisition et n'envoie aucun message de fouille-chat.

RÔLES MISALIGNÉS / TAILLE NE CHANGE PAS
 Vérifier la version et attendre la fin du combat. Changez une valeur de taille en dehors du combat, puis vérifiez la première ligne par rapport à la zone de titre. Signaler une capture d'écran pleine fenêtre plus les dimensions et l'échelle. La réparation 0.3.7 ne réinitialise pas la position de la fenêtre enregistrée.

ERREUR DE LUA OU DE STUTTER
 Commencez par la première pile complète trace, temps, situation et version.  Dites si cela s'est produit lors de la connexion, de la transition de zone, au combat ou lors de l'ouverture des paramètres. Des centaines de répétitions seules n'identifient pas la cause.  Une pile SpecializedAbsorbs peut provenir de la bibliothèque intégrée d'un autre addon; conservez le chemin du fichier.
