# Paramètres

BirdNET Live réutilise un même écran Paramètres dans plusieurs modes. Le bouton :app-tuneRounded: ouvre les sections pertinentes pour l'écran d'où vous venez.

Le bouton :app-helpOutline: à côté d'un paramètre ouvre une courte explication. Les assistants de configuration Point Count, Survey, ARU et Analyse de fichiers utilisent le même bouton et les mêmes icônes pour les commandes qu'ils partagent avec les Paramètres ou entre eux.

## Fonctionnement de la portée des paramètres

- Ouvrir les Paramètres depuis l'Accueil affiche l'écran complet.
- Ouvrir les Paramètres depuis Live, Survey, Point Count ou l'analyse de fichiers restreint l'écran aux sections pertinentes.

## Trouver un paramètre

Les paramètres sont regroupés en sections telles que **Général**, **Inférence** et **Confidentialité**. L'écran s'ouvre avec toutes les sections repliées : il se présente donc d'abord comme une courte liste de noms de sections, chacun accompagné d'une brève description. Appuyez sur l'en-tête d'une section pour la déplier, et de nouveau pour la replier ; plusieurs sections peuvent être ouvertes en même temps. Pendant que vous faites défiler une section ouverte, son titre reste en haut de l'écran : vous pouvez ainsi replier une longue section sans remonter.

Pour trouver un paramètre par son nom, appuyez sur le bouton :app-searchRounded: dans la barre d'application et saisissez une partie du nom. Les résultats affichent chaque paramètre correspondant avec sa section ; appuyer sur l'un d'eux ouvre cette section et fait défiler l'écran jusqu'au paramètre. Un paramètre qui n'apparaît qu'une fois un autre interrupteur activé (comme la voix des annonces tant que les annonces sont désactivées) n'est listé qu'une fois cet interrupteur activé. Les paramètres dont le nom lui-même correspond sont listés en premier ; saisir le nom d'une section liste aussi tous ses paramètres. Les options situées dans une sous-page ou un panneau, comme les différents formats d'export ou les cases à cocher d'Ignorer des espèces, se trouvent par leur entrée (**Formats**, **Contenu**, **Ignorer des espèces**).

## Général

### Langue de l'application

Définit la langue de l'interface.

### Noms des espèces

Contrôle la langue utilisée pour les noms d'espèces. **Système** utilise la langue préférée du téléphone lorsque ce nom est disponible, même si l'interface bascule en anglais. **Comme l'application** utilise plutôt la langue de l'interface.

### Afficher les noms scientifiques

Affiche les noms scientifiques sous les noms communs dans toute l'application.

### Afficher toutes les espèces détectées

Live Mode et Point Count uniquement. Désactivé par défaut, ces écrans continuent donc de n'afficher que les espèces détectées lors du dernier cycle d'inférence : en pratique, celles qui vocalisent à l'instant. Activez-le pour que chaque espèce détectée pendant la Session en cours reste visible dans la liste, même après qu'elle s'est tue ou est passée sous le seuil de confiance.

Lorsque cette option est activée, **Tri de la liste des espèces** apparaît. **Plus récentes d'abord** place en tête les espèces qui vocalisent à l'instant, triées par leur confiance du moment, puis les espèces conservées selon leur détection la plus récente. **Confiance** trie selon la confiance la plus élevée atteinte par chaque espèce pendant la Session, **Alphabétique** selon le nom commun localisé, et **Occurrences** selon le nombre de détections. Dans tous les modes de tri, le pourcentage et la barre de confiance n'apparaissent que tant que l'espèce vocalise (les lignes conservées d'espèces devenues silencieuses sont estompées), et les détections répétées affichent un compteur en fin de ligne du nom commun. Dès qu'une espèce cesse de vocaliser, une seconde pastille, placée après, indique la confiance la plus élevée qu'elle a atteinte pendant la Session, dans la couleur de confiance.

### Nom de l'observateur

La configuration de Survey, Point Count et ARU mémorise le dernier nom d'observateur non vide saisi dans l'un de ces modes et le préremplit la fois suivante où vous préparez une Session de terrain. L'usage répété sur un téléphone de terrain personnel reste ainsi rapide, tout en vous laissant modifier ou effacer l'observateur avant de démarrer une Session.

### ID ARU / station

La configuration ARU mémorise le dernier ID ARU / station non vide et le préremplit pour le déploiement suivant. Lorsqu'il est renseigné, l'ID figure dans le nom de la Session ARU et dans les noms de fichiers d'export, de sorte que les déploiements répétés sur des sites fixes restent identifiables en dehors de l'application.

### Affichage de l'horodatage

Contrôle la façon dont les heures de chaque détection apparaissent dans le Résumé de la Session.

- **Relatif** affiche le décalage depuis le début de l'enregistrement, par exemple `00:12:34`. Idéal pour parcourir une seule Session et se caler sur la tête de lecture du spectrogramme.
- **Absolu** affiche l'heure locale à laquelle la détection a été captée, par exemple `08:42:17`. Idéal pour recouper avec des notes de terrain, des relevés météo ou des enregistrements simultanés.

Si une détection tombe un jour calendaire différent du début de la Session (par exemple lors d'un relevé nocturne), l'heure absolue reçoit le suffixe `+1d`, afin qu'on ne prenne pas le chœur de l'aube de demain pour celui d'aujourd'hui.

Lorsque **Absolu** est sélectionné, un interrupteur supplémentaire **Afficher les secondes dans les horodatages** apparaît. Désactivez-le si vous préférez le plus compact `08:42` à `08:42:17` — pratique pour parcourir de longues listes de détections. Les décalages relatifs affichent toujours les secondes, car il faut une précision inférieure à la minute pour s'aligner sur la tête de lecture du spectrogramme.

Le stockage et les exports utilisent toujours des instants en UTC, quel que soit ce paramètre : le choix n'affecte donc jamais les données, seulement leur affichage.

## Apparence

### Thème

Choisissez **Sombre**, **Clair** ou **Système**.

Si **Couleurs dynamiques** est activé, BirdNET Live tente également de reprendre la palette système de votre appareil Android. Cela n'a d'effet que sur les appareils Android compatibles ; sur iPhone et iPad, l'application conserve le thème BirdNET Live standard, activer l'interrupteur n'y change donc rien.

Activez **Thème à contraste élevé** pour utiliser une palette d'interface claire ou sombre en noir et blanc, avec un texte plus épais et des surfaces bordées plutôt que des cartes teintées. Il suit le choix **Sombre**, **Clair** ou **Système**, prend le pas sur les couleurs dynamiques tant qu'il est actif, et conserve les couleurs de danger, d'avertissement, de validation, de mode, de score et du spectrogramme.

## Audio et enregistrement

Ces commandes apparaissent dans les modes en direct fondés sur l'audio.

### Source audio

Un panneau avec deux commandes indépendantes : **Microphone** — depuis quelle entrée enregistrer — et **Traitement** — dans quelle mesure le téléphone peut modifier le signal en entrée. Elles se combinent librement, donc un micro USB enregistré *sans traitement* est une configuration tout à fait valable. Votre choix est conservé d'un lancement à l'autre, et le même sélecteur apparaît sur les écrans de configuration Survey, Point Count et ARU. Les changements prennent effet immédiatement : même en cours d'enregistrement, l'application change de micro sous la Session en cours plutôt que d'attendre la suivante.

**Microphone** liste par leur nom toutes les entrées exposées par le téléphone : micros USB, filaires et Bluetooth, et sur de nombreux téléphones les micros intégrés pris séparément (par exemple *bas* et *arrière*). Les kits micro sans fil comme le Rode Wireless GO ou le DJI Mic se connectent via un récepteur USB-C : ils apparaissent donc ici comme de simples périphériques audio USB, en pleine qualité.

**Traitement** est la partie la plus importante, et elle concerne **uniquement Android**. Les téléphones appliquent par défaut à l'audio du micro un DSP calibré pour la parole — réduction de bruit, mise en forme spectrale et gain automatique — parce que le micro sert avant tout aux appels. Ce traitement considère le chant des oiseaux comme un bruit à supprimer, et aucun réglage ordinaire ne le désactive. La seule échappatoire consiste à demander à Android une *source audio* différente :

| Option | Effet |
|---|---|
| **Par défaut (téléphone)** | Ce que fait normalement votre téléphone, traitement de la voix compris. Le comportement d'origine, et toujours celui par défaut, pour que rien ne change pour les utilisateurs existants. |
| **Non traitée** | Le signal brut du micro : ni réduction de bruit, ni gain automatique. Généralement le meilleur choix pour les oiseaux. |
| **Reconnaissance vocale** | Désactive elle aussi la réduction de bruit et le gain automatique, et fonctionne sur presque tous les téléphones. |

**Essayez-les et comparez.** Laquelle l'emporte dépend réellement de l'appareil. *Non traitée* est l'idéal, mais Android ne l'honore que sur les téléphones dont le fabricant déclare la prise en charge — sur les autres, il retombe silencieusement sur le comportement par défaut et sonne comme *Par défaut (téléphone)*. C'est à cela que sert *Reconnaissance vocale* : les règles de compatibilité d'Android **exigent** que le gain automatique et la suppression de bruit soient désactivés pour ce mode, qui fournit donc un audio non traité de façon fiable, même sur les téléphones qui ignorent *Non traitée*. Si passer à *Non traitée* ne change rien, passez à *Reconnaissance vocale*.

Attendez-vous à ce que les options sans traitement sonnent **plus bas** : c'est l'absence de gain automatique, pas un défaut. Augmentez le **Gain** pour compenser si l'indicateur de niveau paraît faible.

**Sous iOS**, la commande Traitement est masquée et le panneau se réduit à une liste de micros. iOS livre déjà à l'application un audio pour l'essentiel non traité : il n'y a donc rien d'équivalent à choisir.

### Gain

Amplificateur linéaire appliqué à l'audio entrant avant qu'il n'atteigne le spectrogramme et le classificateur. Laissez-le à **1,0×** sauf si votre entrée est systématiquement trop faible — par exemple un micro-cravate à haute impédance sur un téléphone, ou une interface USB dont le préampli est réglé trop bas. Pousser le gain au-delà de 1,0 ne fera pas apparaître par magie des cris que le micro n'a jamais captés ; cela ne fait que remettre à l'échelle ce que le micro a fourni, si bien que les sons forts et proches peuvent saturer. En dessous de 1,0, c'est utile dans le cas rare où une entrée trop chaude sature le spectrogramme.

### Filtre passe-haut (Hz)

Coupe les basses fréquences avant l'inférence à l'aide d'un filtre de Butterworth à 24 dB/octave — la valeur du curseur est la fréquence de coupure à −3 dB. **0 Hz le désactive.** Une coupure de 100–200 Hz élimine le vent, le grondement de la circulation et les bruits de manipulation sans toucher à la plupart des espèces ; en allant vers 500–1000 Hz, on commence à supprimer les hululements graves, les chouettes, les tétraonidés et le beuglement du butor : ne montez donc si haut que si vous ignorez délibérément ces espèces en échange d'un spectrogramme bien plus propre en milieu urbain bruyant. La coupure que vous choisissez devrait apparaître comme une ligne horizontale nette sur le spectrogramme en direct.

### Mode d'enregistrement

Ce paramètre concerne Live Mode. Point Count propose son propre choix d’enregistrement à l’étape des paramètres d’analyse ; les nouveaux comptages utilisent **Complet** par défaut. Survey dispose également d’un choix indépendant dans sa configuration.

- **Complet** — enregistrer toute la Session
- **Détections uniquement** — enregistrer des extraits autour des détections
- **Désactivé** — pas d'enregistrement audio

### Contexte de l'extrait

Lorsque **Détections uniquement** est actif, l'application affiche un unique curseur **Contexte de l'extrait** (0–5 s) qui fixe la quantité d'audio conservée **de part et d'autre** de chaque détection. Point Count utilise cette même valeur lorsque **Extraits** est sélectionné dans sa configuration et permet de la modifier à cet endroit. Chaque extrait dure `fenêtre d'analyse + 2 × contexte de l'extrait` : avec une fenêtre d'analyse de 3 s et le contexte par défaut de 1 s, l'extrait enregistré fait donc 5 s. Un contexte de 2 s donne un extrait de 7 s (2 s avant + 3 s d'audio analysé + 2 s après). Des valeurs plus élevées vous laissent plus de marge pour l'inspection visuelle ou des outils d'analyse externes, au prix d'espace disque ; 0 n'enregistre que la fenêtre analysée elle-même.

### Format d'enregistrement

Choisissez **WAV** ou **FLAC**. WAV est plus volumineux mais largement compatible et rapide à inspecter. FLAC conserve la même qualité audio sans perte tout en occupant moins d'espace, ce qui vaut généralement mieux pour les longues Sessions.

Ce paramètre s'applique à l'audio enregistré par BirdNET Live. L'**Analyse de fichiers** conserve une copie gérée par l'application du fichier importé dans son format d'origine : les fichiers MP3, AAC, WAV et FLAC restent donc consultables sans étape de conversion supplémentaire.

### Enregistrer les Sessions automatiquement (Live et Point Count)

Une fois activé (valeur par défaut), une Session Live ou Point Count terminée est ajoutée automatiquement à votre bibliothèque dès qu'elle prend fin. Une fois désactivé, une Session terminée s'ouvre dans le Résumé avec la mention **non enregistrée** : l'icône d'enregistrement est mise en évidence et vous devez appuyer dessus pour conserver la Session. Quitter le Résumé sans enregistrer supprime la Session et ses enregistrements. Cela convient aux écoutes rapides où vous ne souhaitez conserver qu'un résultat notable de temps en temps plutôt que d'accumuler chaque court enregistrement. Les Sessions Survey et les déploiements ARU sont toujours enregistrés automatiquement — une longue Session sans surveillance est trop précieuse pour être perdue faute d'avoir appuyé sur Enregistrer — ce commutateur ne s'y applique donc pas.

Quel que soit ce paramètre, Live Mode et Point Count enregistrent une Session partielle au démarrage, toutes les 30 secondes et lorsque l'application quitte le premier plan, et écrivent la Session terminée sur le disque avant de libérer le microphone. Cela limite la perte de données après un plantage, une coupure de courant ou l'arrêt de l'application par le système pendant qu'elle tournait en arrière-plan : une telle Session apparaît dans la bibliothèque, marquée comme interrompue si l'application s'est arrêtée en cours de Session, et vous pouvez l'y supprimer si vous ne souhaitiez pas la conserver. Lorsque l'enregistrement automatique est désactivé, une Session terminée que vous atteignez dans le Résumé s'ouvre toujours comme non enregistrée et est supprimée si vous quittez sans enregistrer. Survey et ARU enregistrent leurs sauvegardes intermédiaires indépendamment de ce paramètre.

### Démarrer l'enregistrement automatiquement (Live Mode uniquement)

Une fois activé, Live Mode commence à enregistrer dès l'ouverture de l'écran et la fin du chargement du modèle — sans avoir à appuyer sur le bouton du micro. Utile pour des installations de type borne, une utilisation mains libres (appareil monté sur le terrain, par exemple) ou toute situation où ouvrir Live Mode signifie déjà « on démarre maintenant ». Désactivé par défaut, afin qu'un appui accidentel sur la tuile Live depuis l'écran d'accueil ne lance pas silencieusement une Session. Le démarrage automatique ne se produit qu'une fois par visite de l'écran : arrêter une Session puis réappuyer sur le micro fonctionne donc toujours comme un redémarrage manuel.

Ce paramètre concerne l'ouverture de Live Mode depuis l'application. [Écoute rapide](live-mode.md) — le widget Android ou, sur iOS, le raccourci, la phrase Siri et l'action de l'icône — commence à écouter dès qu'il est déclenché, quel que soit ce paramètre, et ne le modifie pas. Si une Session Point Count, Survey, d'analyse de fichiers ou ARU est déjà en cours ou en cours de démarrage, cette Session est préservée et il vous est demandé de l'arrêter d'abord.

### Continuer avec l’écran éteint

**Live Mode** suspend la capture et l’identification lorsque vous verrouillez l’écran ou quittez l’application, puis reprend la même Session à votre retour. La poursuite en arrière-plan est désactivée par défaut. Après le premier retour, une boîte de dialogue explique son activation ; le commutateur est aussi dans les paramètres de Live Mode. Choisissez une **Durée maximale en arrière-plan** de 15, 30, 60 ou 120 minutes (30 par défaut). Le minuteur commence au passage en arrière-plan, s’annule au retour avant expiration et redémarre à chaque nouveau départ. La limite termine la Session et ouvre le Résumé avec le motif d’arrêt. L’enregistrement automatique détermine toujours si elle est conservée immédiatement ou indiquée comme non enregistrée.

**Point Count** continue par défaut au verrouillage ou au passage vers une autre application avec l’écran allumé, puis s’arrête après la durée choisie. Son commutateur **Continuer avec l’écran éteint** n’apparaît qu’à la première étape de configuration. Désactivez-le pour terminer plus tôt dans ces cas. Le point d’interrogation explique ce comportement. Une pause suivie d’une reprise créerait une interruption du protocole chronométré. L’écran « Prêt » récapitule le choix et le Résumé de la Session indique le motif d’un arrêt anticipé.

Android affiche une notification persistante avec Ouvrir et Arrêter pendant le fonctionnement en arrière-plan. Pendant un Point Count, l’écran peut s’éteindre normalement ; Live Mode le garde allumé jusqu’à ce que vous verrouilliez le téléphone ou quittiez l’application. Si ce fonctionnement ne peut démarrer, gardez l’application ouverte : en arrière-plan, Live Mode se met en pause et Point Count s’arrête. Quitter pendant le démarrage d’un Point Count l’annule avec un message ; configurez-le à nouveau. Sous Windows, réduire la fenêtre ne suspend jamais Live Mode et ne termine jamais Point Count, quels que soient ces paramètres.

## Inférence

### Durée de la fenêtre

Contrôle la longueur de la fenêtre d'analyse. Les paliers disponibles sont **1**, **3**, **5**, **7**, **10** et **15** secondes.

### Seuil de confiance

Définit le degré de prudence des détections. La valeur par défaut est **35 %**, ce qui garde la liste en direct centrée sur les correspondances les plus solides tout en laissant de la place aux cris lointains ou partiellement masqués. Abaissez-le si vous recensez des espèces rares ou discrètes et prévoyez de passer en revue davantage de candidats ensuite ; relevez-le lorsque le bruit de fond ou des faux positifs fréquents encombrent la Session.

### Sensibilité

Un décalage sur l'axe des x appliqué aux scores de probabilité bruts du modèle avant l'agrégation des scores, le filtrage géographique et le seuil de confiance. Le modèle audio de BirdNET comporte déjà une activation sigmoïde : BirdNET Live reconvertit donc d'abord chaque probabilité dans l'espace des logits, ajoute le biais de sensibilité, puis la reconvertit en probabilité. Des valeurs plus élevées rendent le détecteur plus permissif — des cris plus faibles ou plus ambigus franchissent le seuil, au prix de davantage de faux positifs. Des valeurs plus basses sont plus strictes et ne laissent passer que les détections sûres. La valeur par défaut de **1,0** n'applique aucun décalage et correspond à la référence BirdNET. Essayez **1,25** si vous soupçonnez le modèle de manquer des cris lointains ; descendez à **0,75** si vous êtes submergé de détections de faible qualité d'espèces communes. La sensibilité s'applique à chaud : la modifier en cours de Session prend effet à la fenêtre d'inférence suivante.

### Fréquence d'inférence

Contrôle la fréquence à laquelle BirdNET exécute l'inférence. Le curseur
utilise les mêmes paliers de **0,10–1,00 Hz** que la configuration Survey et
ARU. Les fenêtres sont ancrées aux échantillons audio capturés et non à
l'expiration d'un minuteur : enregistrer un extrait ou un appel au modèle
temporairement lent ne décale donc pas les fenêtres suivantes. À paramètres
d'inférence identiques, Live Mode, Point Count et Survey analysent les
mêmes fenêtres et signalent les mêmes détections. Les fréquences plus basses
réduisent le travail du modèle et la consommation de batterie, mais laissent
des écarts plus larges entre les fenêtres : les vocalisations très brèves sont
donc plus faciles à manquer. Les nouvelles configurations Survey utilisent
**0,70 Hz** par défaut comme compromis ; **0,30 Hz** reste l'option explicite
pour une autonomie maximale. L'analyse de fichiers n'a pas de fréquence
d'inférence — elle utilise un paramètre de
[chevauchement](file-analysis.md) à la place.

Si un appareil ne parvient pas à suivre la fréquence choisie — l'inférence
prend un pas complet de retard sur la capture pendant plusieurs fenêtres
d'affilée —, la Session abaisse la fréquence de 0,30 Hz, et de nouveau tant
que l'appareil continue de prendre du retard, jusqu'à 0,10 Hz au minimum. La
fréquence abaissée devient alors la valeur de tous les modes : Live, Point
Count, Survey et ARU, et donc de leurs assistants de configuration, afin que
la Session suivante, quel que soit le mode, démarre à une fréquence que cet
appareil peut tenir. Les Paramètres et les assistants affichent sous le
curseur une note indiquant que l'appareil est connu pour être trop lent
au-delà de cette fréquence. La note n'est pas définitive : chaque Session
mesure la durée de son inférence et, lorsque la marge est suffisante, la
limite remonte, et les fréquences qu'elle avait abaissées remontent avec elle,
au plus jusqu'à leur valeur précédente. Dès que l'appareil tient 1,00 Hz, la
note disparaît. Une fréquence que vous avez réglée vous-même n'est jamais
augmentée, et les curseurs restent librement réglables. Sans cela, un appareil
lent accumule un retard qui finit par écraser l'audio dont sont tirés les
extraits de détection, et les détections restent sans audio.

### Ignorer des espèces

Ouvre un panneau de filtres binaires d’inférence. Cochez **Oiseaux**, **Mammifères**, **Amphibiens** ou **Insectes** pour supprimer toute cette classe taxonomique. Les quatre cases sont décochées par défaut.

Le curseur **Ignorer les espèces communes au-dessus de** va de **80–100 %** et supprime les espèces dont le score actuel du géo-modèle dépasse strictement le seuil choisi. À **100 %**, valeur par défaut, aucune espèce n’est ignorée pour sa fréquence ; abaisser le seuil en ignore davantage. Le panneau exécute une fois le géo-modèle pour le lieu actuel et affiche le total des espèces ignorées. Les modifications réutilisent cette prédiction en cache sans nouvelle inférence. La règle de fréquence nécessite une localisation ; le filtre taxonomique fonctionne sans.

Le filtre met exactement à zéro les probabilités ignorées du géo-modèle et du modèle audio juste après l’activation sigmoïde, avant l’agrégation temporelle. Elles ne peuvent contribuer aux résultats ultérieurs ni devenir des détections affichées, enregistrées, annoncées ou exportées. Les changements pendant une Session active de Live Mode, Point Count, Survey ou ARU s’appliquent à la fenêtre suivante ; l’analyse de fichiers utilise les valeurs choisies au démarrage.

### Sons non animaux

Désactivé par défaut. Outre la faune, le modèle reconnaît 16 classes de sons non animaux : avion, bateau, tronçonneuse, moteur, explosion, feu, feu d’artifice, arme à feu, marteau, véhicule à moteur, musique, outil électrique, scie, sirène, train et klaxon. Activez l’interrupteur pour qu’elles soient signalées comme toute autre détection dans tous les modes, avec une image, une description et un nom dans la langue des noms d’espèces.

Une sirène n’a pas d’aire de répartition : les filtres géographiques ne retirent donc jamais les classes de sons et Explorer ne les répertorie pas. Elles sont également exclues du décompte d’**Ignorer des espèces**. Une modification s’applique à la fenêtre d’inférence suivante d’une Session en cours de Live Mode, Point Count, Survey ou ARU ; l’analyse de fichiers utilise la valeur choisie au démarrage de l’analyse. Les classes de sons signalées figurent parmi les détections de la Session et sont comptées dans son nombre d’espèces.

L’interrupteur est désactivé par défaut, car BirdNET Live identifie la faune sauvage et une voiture qui passe n’a pas sa place dans la plupart des listes d’espèces. Activez-le lorsque les sons eux-mêmes vous intéressent, par exemple pour documenter des tronçonneuses, des coups de feu ou la circulation sur un site de suivi.

BirdNET Live lisse en interne les scores sur les fenêtres d'inférence récentes
afin de réduire les faux positifs isolés. Cette agrégation n'est pas
exposée comme paramètre utilisateur ; par défaut, une agrégation adaptative
Log-Mean-Exp est utilisée, avec cinq fenêtres récentes et une limite
d'ancienneté de 10 secondes en temps réel. Les détections acceptées affichent
la plus forte confiance récente étayée par le modèle, de sorte que des
vocalisations évidentes peuvent toujours afficher une confiance élevée au lieu
d'être aplaties par le lissage. Tous les modes transforment désormais ce
résultat de la même façon en détections : une détection commence à sa première
fenêtre de soutien, porte le score étayé le plus fort et se termine à la fin de
la dernière fenêtre de soutien.

## Spectrogramme

### Taille du spectrogramme

Définit la place qu'occupe le spectrogramme en direct à l'écran en Live Mode, Point Count, Survey et ARU. **Pleine** est la hauteur habituelle. **Moyenne** et **Petite** la réduisent à 75 % et 50 % et cèdent la différence à la liste des détections : le bon choix quand, sur un téléphone en portrait, vous suivez surtout la liste. **Désactivé** retire complètement le spectrogramme ; en Survey et ARU, l'onglet du spectrogramme disparaît aussi. En mode paysage, **Moyenne** et **Petite** raccourcissent le spectrogramme dans sa moitié d'écran (l'espace en dessous reste vide pour l'instant), et **Désactivé** laisse tout l'écran à la liste des détections. Les spectrogrammes des Sessions enregistrées et de la lecture des extraits ne sont pas concernés.

### Taille FFT

Contrôle la résolution fréquentielle du spectrogramme.

### Palette de couleurs

Choisissez **Viridis**, **Magma**, **Plasma**, **Cividis**, **Jet**, **Turbo**, **Niveaux de gris** ou **BirdNET**. **Turbo** est l'option arc-en-ciel moderne, proche de Jet.

### Durée (vitesse de défilement)

Contrôle la quantité de temps visible dans la fenêtre du spectrogramme.

### Plage de fréquences

Définit la fréquence maximale affichée.

### Amplitude logarithmique

Applique une échelle logarithmique au spectrogramme pour en faciliter la lecture.

### Qualité du spectrogramme

Contrôle la finesse de mise à l'échelle de l'image du spectrogramme. **Moyenne** est le compromis par défaut. Choisissez **Basse** sur les téléphones anciens lorsque le défilement saccade ou que l'appareil chauffe ; choisissez **Haute** si vous préférez un rendu plus fluide et que votre appareil dispose de marge GPU. L'intuition : cela ne change que le coût de rendu, pas l'analyse audio ni les résultats de détection.

## Lecture et annonces

Lorsque les Paramètres sont ouverts depuis l'analyse de fichiers, cette section s'appelle **Lecture** et ne contient que les paramètres de lecture.

### Lecteur superposé dans le Résumé

Une fois activé (valeur par défaut), écouter un extrait audio dans le Résumé d'une Session composée uniquement d'extraits (où aucun enregistrement complet ni spectrogramme n'est disponible) ouvre un lecteur modal dédié, avec commandes de lecture et aperçu du spectrogramme, au lieu de lire l'extrait en arrière-plan. Si une Session dispose de l'audio complet, ce paramètre est sans effet et le lecteur superposé n'apparaît jamais.

### Lecture automatique des mémos vocaux

Désactivé par défaut. Une fois activé, un mémo vocal joint à une annotation horodatée est lu automatiquement dans le Résumé de la Session, au moment où la tête de lecture atteint sa position. Le mémo est mixé par-dessus l'enregistrement plutôt que de le mettre en pause, vous entendez donc votre commentaire en contexte, avec l'audio d'origine. Laissez-le désactivé si vous préférez déclencher les mémos manuellement en appuyant sur leur étiquette d'annotation.

### Atténuation pendant les mémos vocaux

Affiché uniquement lorsque **Lecture automatique des mémos vocaux** est activé. Détermine de combien l'enregistrement principal est atténué pendant la lecture d'un mémo vocal automatique. Des valeurs plus élevées rendent les mémos plus faciles à comprendre ; des valeurs plus basses laissent entendre davantage de l'enregistrement d'origine sous le mémo.

### Annonces

Ces paramètres déterminent si BirdNET Live doit **annoncer les détections à voix haute dans vos écouteurs ou par le haut-parleur du téléphone** pendant l'enregistrement d'une Session. La fonction entière est **désactivée par défaut**, car elle modifie l'environnement acoustique autour du micro : l'activer est un compromis assumé. Il n'y a pas d'assistant de configuration : les sélecteurs de niveau de détail × fréquence ci-dessous *constituent* toute la configuration, vous pouvez donc appuyer sur un autre préréglage à tout moment et entendre la différence immédiatement. L'intuition : lors de longs relevés, vous ne pouvez pas garder les yeux sur l'écran ; une voix discrète à l'oreille vous permet de rester concentré sur l'habitat tout en sachant ce qui vient d'être entendu.

### Annoncer les détections à voix haute

Désactivé par défaut. Une fois activé, l'application annonce chaque détection acceptée à l'aide de la synthèse vocale intégrée de votre appareil. **Les écouteurs sont vivement recommandés** : avec le haut-parleur du téléphone, l'annonce risque d'être captée par le micro et détectée à nouveau ; l'application coupe donc brièvement l'enregistrement autour de chaque annonce pour éviter cette boucle (voir *Couper le micro pendant les annonces* plus bas).

### Niveau de détail

Ce que l'application dit de chaque détection. **Minimal** énonce uniquement le nom de l'espèce (idéal pour les relevés très longs où vous ne voulez que le signal). **Équilibré** est la valeur par défaut : des formules courtes et variées comme *« Rougegorge »*, *« On entend un rougegorge »*, *« Encore un rougegorge »*. **Bavard** ajoute un peu plus de contexte et se rapproche d'un commentaire à vos côtés. **Personnalisé** apparaît automatiquement si vous ajustez à la main les valeurs numériques d'Avancé. L'intuition : les mêmes paramètres de limitation peuvent sembler trop discrets ou trop bavards selon la formulation — le niveau de détail vous permet de conserver la cadence et de ne régler que le nombre de mots.

### Fréquence

À quelle fréquence l'application est autorisée à parler. Cinq paliers, du plus discret au plus bavard. **Très rare** et **Rare** attendent longtemps entre les annonces et en limitent le rythme : bien adaptés aux relevés de plusieurs heures où vous voulez percevoir l'activité sans commentaire continu. **Normal** est la cadence conversationnelle par défaut. **Fréquent** raccourcit les intervalles et relève le plafond ; adapté aux courtes Sessions Live ou lorsque vous voulez un retour plus proche du temps réel. **Constant** supprime totalement le délai initial et laisse l'application parler à presque chaque cycle de détection : utile pour les démonstrations, l'accessibilité, ou lorsque l'attente avant la première annonce en mode *Fréquent* vous paraît trop longue. **Personnalisé** apparaît lorsque vous modifiez les champs de temporisation dans Avancé. L'intuition : c'est le seul paramètre qui décide si l'application reste en arrière-plan ou devient une présence — appuyez sur un autre préréglage et vous entendrez la nouvelle cadence dès le cycle de détection suivant, sans bouton d'enregistrement.

### Voix

Appuyez sur la ligne de la voix pour choisir parmi les voix de synthèse installées pour la langue des annonces, ou laissez **Voix par défaut** pour laisser l'appareil décider. La disponibilité et la qualité des voix dépendent du système d'exploitation et des paquets vocaux installés ; des voix supplémentaires peuvent être installées depuis les réglages de synthèse vocale de l'appareil.

**Vitesse** s'étend de 0,5× à 1,5× ; la valeur par défaut de 1,0× correspond au débit « normal » de la plateforme. **Hauteur** s'étend de 0,7× à 1,3×. Une légère baisse de hauteur et un ralentissement modéré peuvent rendre les annonces plus faciles à comprendre en extérieur, avec du vent ou de l'eau courante en fond. *Écouter un exemple* permet de prévisualiser la voix choisie, le style de formulation actuel, la vitesse et la hauteur sans quitter les Paramètres. Les modifications s'appliquent à l'annonce suivante.

### Avancé

Un volet dépliant qui expose quelques interrupteurs de routage audio ainsi que le sélecteur de mode de déclenchement. En général, vous n'avez pas besoin de l'ouvrir : les préréglages de niveau de détail et de fréquence ci-dessus sont les seuls paramètres qui comptent au quotidien. Les valeurs numériques de limitation (délai de démarrage, intervalle minimal, maximum par minute, silence en série, réinitialisation de récence) sont regroupées dans le curseur **Fréquence**, de sorte qu'il n'existe qu'un seul endroit évident pour accélérer ou ralentir la cadence.

- **Autoriser le haut-parleur du téléphone** — Lorsque c'est désactivé, les annonces sont silencieusement ignorées si aucun écouteur ni haut-parleur externe n'est connecté. Lorsque c'est activé, le haut-parleur du téléphone sert de solution de repli. Activez-le pour une écoute décontractée à la maison ; laissez-le désactivé sur le terrain pour exclure tout retour acoustique vers le micro.
- **Couper le micro pendant les annonces** — Remplace l'audio entrant par du silence pendant que l'application parle, afin que la sortie du haut-parleur ne puisse pas être captée par le micro et détectée à nouveau. Vivement recommandé (et activé par défaut). Ne le désactivez que si votre micro est isolé acoustiquement du haut-parleur du téléphone — par exemple un micro-cravate sur un autre câble ou un casque Bluetooth.
- **Atténuer les autres sons** — Réduit brièvement le volume de la musique ou des podcasts d'autres applications pendant l'annonce, puis le rétablit. Activé par défaut. Désactivé, la lecture se poursuit à plein volume.
- **Signal sonore avant l'annonce** — Joue un signal bref et discret avant chaque annonce, pour laisser à votre oreille le temps de passer de l'écoute passive à l'attention portée à la voix. Activé par défaut. Particulièrement utile lorsque les annonces sont rares ou qu'une musique joue en fond.
- **Ce qu'il faut annoncer** — Détermine quelles détections sont éligibles à une annonce. *Chaque détection* (par défaut) laisse la limitation décider. *Première fois par Session* n'annonce une espèce que lors de sa première apparition dans la Session en cours. *Liste de suivi uniquement* limite les annonces aux espèces de votre liste de suivi (utile pour un travail de relevé ciblé, où vous ne voulez entendre parler que de vos taxons prioritaires).

## Localisation et filtre d'espèces

### Utiliser le GPS

Utiliser le GPS de l'appareil plutôt que des coordonnées saisies manuellement.
Sous Android, les positions proviennent du fournisseur de localisation de la
plateforme et non des services Google Play : l'application ne déclenche donc
pas la boîte de dialogue Google sur la précision de la localisation. Lorsque
cette option est désactivée, l'application ne lit jamais le GPS d'elle-même et
ne demande pas d'autorisation de localisation : les assistants de configuration
Survey, Point Count et ARU s'ouvrent sur la saisie manuelle avec vos
coordonnées enregistrées, le suivi GPS du relevé ne s'exécute pas, et la
préparation des cartes hors ligne se centre elle aussi sur ces coordonnées.

### Coordonnées manuelles

Les coordonnées utilisées lorsque **Utiliser le GPS** est désactivé. La latitude et la longitude sont toutes deux des champs de texte modifiables : vous pouvez donc **saisir** une valeur exacte ou **coller** une valeur copiée depuis une autre application — bien plus précis que faire glisser un curseur sur un écran tactile. Saisissez des degrés décimaux (par exemple `52.5200` et `13.4050`). Vous pouvez aussi coller une chaîne combinée `latitude, longitude` (séparée par une virgule, un point-virgule ou une espace) dans *l'un ou l'autre* des champs : les deux se remplissent d'un coup, ce qui correspond à ce que la plupart des cartes et sites web placent dans le presse-papiers. Les valeurs hors plage ou non numériques sont signalées sur place et ne sont pas enregistrées ; les valeurs valides sont conservées au fil de la saisie. L'intuition : la raison la plus fréquente de définir une position manuelle est d'identifier un son enregistré ailleurs que là où vous êtes, et cette position arrive généralement sous forme de texte depuis une autre source — saisir et coller en font une seule étape précise. Si vous préférez pointer un endroit plutôt que saisir des chiffres, **Choisir sur la carte** ouvre le même sélecteur de carte plein écran que les écrans de configuration, initialisé sur les coordonnées actuelles, et remplit les deux champs avec le lieu sur lequel vous appuyez.

### Actualiser le GPS maintenant

Force une nouvelle localisation au lieu de réutiliser la dernière valeur mise en cache par l'application. L'intuition : les relevés GPS sont mis en cache écran par écran pour qu'un écran de configuration n'ait pas à attendre un point satellite à chaque ouverture, mais ce cache peut être périmé de plusieurs kilomètres si vous avez roulé jusqu'à un nouveau site depuis la Session précédente. Appuyez dessus lorsque vous vous êtes déplacé et que vous voulez que le filtre géographique utilise *ici*, et non l'endroit où votre matinée a commencé. Les coordonnées actuellement en cache sont indiquées dans le sous-titre, afin que vous puissiez vérifier où l'application vous situe. Si le GPS n'obtient pas de point en une dizaine de secondes, l'application se rabat sur la dernière position connue fournie par le système et vous avertit par un message à l'écran pour que vous sachiez que la valeur est périmée.

### Téléchargements de cartes hors ligne

Les téléchargements de cartes hors ligne sont masqués pour l'instant, tant que BirdNET Live utilise le service public de tuiles OpenStreetMap. OpenStreetMap autorise la navigation cartographique interactive normale avec attribution, un agent utilisateur clair et une mise en cache locale, mais n'autorise ni le préchargement en masse ni les fonctions de téléchargement de cartes hors ligne depuis `tile.openstreetmap.org`. L'implémentation du téléchargeur est conservée pour une future source de tuiles qui autoriserait explicitement les paquets hors ligne.

### Filtre d'espèces

- **Désactivé** — pas de filtrage géographique
- **Filtre géographique** — exclure les espèces sous le seuil géographique
- **Filtre géographique adaptatif** — exiger d'autant plus de confiance que l'espèce est peu commune ici
- **Pondération géographique** — utiliser le géo-modèle comme signal de pondération supplémentaire

### Seuil du filtre géographique

Apparaît lorsque **Filtre géographique** ou **Pondération géographique** est actif. Le filtre adaptatif détermine lui-même son seuil à partir de la composition locale en espèces : il n'a donc pas de curseur.

### Comment le filtre adaptatif décide

Il module l'exigence selon la fréquence de l'espèce à votre position, en s'appuyant sur les mêmes niveaux d'abondance que l'écran **Explorer**. Les espèces du niveau *Abondante* ne sont jamais filtrées ; en dessous, le score de détection requis augmente régulièrement, et les espèces absentes de la liste locale demandent environ 0,92 ou plus. Tout ce qui atteint 0,99 est conservé, quoi qu'en dise le géo-modèle. Les espèces auxquelles le géo-modèle attribue 0,9 ou plus ne sont jamais filtrées non plus. Ce filtre est le réglage par défaut.

| Niveau à votre position | Score de détection requis |
|---|---|
| Abondante | quelconque |
| Commune | ≤ 0,70 |
| Fréquente | ~0,55–0,82 |
| Peu commune | ~0,78–0,89 |
| Sporadique / Rare | ~0,83–0,92 |
| Absente de la liste locale | ~0,92–0,97 |

Comme les niveaux reposent sur un rang, cela se comporte de la même façon dans une forêt tropicale très riche que dans l'Arctique. Les détections conservées gardent leur score d'origine : le géo-modèle ne fait que décider de leur affichage. L'objectif est de réduire les faux positifs sur les espèces peu communes sans perdre un enregistrement vraiment net de l'une d'elles.

## Export et synchronisation

La section présente trois entrées, chacune résumant ses choix : **Formats**, **Contenu** et **Destinations d'envoi**. Les deux premières ouvrent une page avec les cases décrites ci-dessous.

### Formats

Cochez n'importe quelle combinaison de formats d'export : chaque enregistrement ou partage regroupera tous les formats sélectionnés dans une seule archive ZIP. Si vous choisissez un format unique, sans extraits audio ni rapport HTML, vous obtiendrez un fichier brut (par exemple `session.csv`) au lieu d'un ZIP, par compatibilité ascendante :

- Raven Selection Table — pour une utilisation dans Cornell Raven Pro.
- CSV — s'ouvre dans n'importe quel tableur.
- JSON — le plus commode pour un traitement automatisé ; contient l'ensemble des métadonnées de la Session.
- GPX — trace et points de passage pour les outils cartographiques (n'a de sens que si le GPS était activé).

L'intuition : de nombreux flux de travail ont besoin de plusieurs formats à la fois — un CSV pour le tableur, une Raven Selection Table pour la vérification sur ordinateur et un JSON pour le script d'analyse. Démêler cela avec un sélecteur de format unique revenait auparavant à exporter trois fois la même Session. Désormais, vous cochez les trois d'un coup et ils voyagent ensemble dans le ZIP.

### Inclure les fichiers audio

Inclure l'audio enregistré à côté des tableaux ou métadonnées exportés lorsque l'export le permet. Le partage d'une seule détection suit aussi ce paramètre : un enregistrement complet de Session est coupé aux horodatages exacts de début et de fin de cette détection, tandis qu'une Session composée uniquement de détections utilise son extrait conservé.

### Toujours partager l'audio en WAV

Affiché uniquement lorsque **Inclure les fichiers audio** est activé. Une fois activé, les enregistrements FLAC sont convertis en WAV avant partage ou export. WAV est universellement compatible mais nettement plus volumineux que FLAC : laissez donc cette option désactivée, sauf si l'outil destinataire ne sait pas lire le FLAC — certains logiciels d'analyse de bureau anciens et quelques formulaires d'envoi ne le savent toujours pas.

### Inclure les métadonnées de l'application

Une fois activé, l'archive ZIP d'export contient un fichier annexe `*.metadata.json` décrivant comment la Session a été produite : version de BirdNET Live, identité du modèle, relevé météo capturé au début de la Session et tout avertissement d'intégrité audio détecté pendant l'enregistrement. L'intuition : c'est cette traçabilité qui vous permet (ou permet à un relecteur) de reproduire ou de vérifier une Session des mois plus tard. Désactivez-la lorsque vous voulez partager proprement uniquement l'audio et les formats choisis — par exemple déposer un seul fichier WAV sur iNaturalist ou eBird sans fichiers propres à l'application.

### Inclure le rapport HTML

Une fois activé, chaque archive ZIP d'export contient également un fichier `<session>_report.html` à côté du tableau, des extraits audio et du GPX. Ouvrez-le dans n'importe quel navigateur et vous obtenez un résumé de Session prêt à imprimer : une carte d'en-tête avec la date, le lieu, l'observateur et les totaux ; une carte interactive de la trace GPS et des marqueurs de détection ; une fiche par détection avec la vignette de la taxonomie Cornell, les noms, la pastille de score, votre confirmation, la note éventuelle que vous avez saisie et l'extrait audio d'origine dans un lecteur intégré ; ainsi que les paramètres d'analyse utilisés. L'intuition : un CSV est parfait pour les chaînes d'analyse mais inutile pour partager avec un collaborateur non technique ou imprimer un bref récapitulatif de terrain — le rapport HTML comble ce manque en un appui. Les vignettes d'espèces et les tuiles cartographiques nécessitent une connexion à la première ouverture du fichier (elles sont chargées en direct depuis l'API de taxonomie BirdNET et depuis OpenStreetMap), mais tout le reste — texte, mise en page, lecture audio, liens — fonctionne entièrement hors ligne. Désactivez-le si vous n'avez besoin que des données brutes et voulez un ZIP plus léger de quelques Ko.

### Partage de l'audio seul

Décochez tous les formats **ainsi que** le rapport HTML **et** la case des métadonnées de l'application, en ne laissant que **Inclure les fichiers audio** : Partager remettra alors à la feuille de partage du système l'enregistrement brut (par exemple `BirdNET_Live_…flac`) au lieu d'un ZIP. C'est la voie la plus directe pour envoyer une Session vers iNaturalist, eBird ou toute autre application attendant un fichier audio non empaqueté. Les Sessions avec plusieurs extraits de détection produisent toujours un ZIP ; le partage d'une seule détection transmet cet extrait brut unique.

### Destinations d'envoi

Liste les emplacements WebDAV vers lesquels une Session terminée peut être envoyée, par exemple le File Drop Nextcloud d'un responsable de projet ou le serveur de référence de `tools/webdav_drop_server`. Ajoutez-en un en collant le lien d'accès ou le lien de partage reçu, ou en scannant le code QR du projet avec l'appareil photo ; une simple adresse WebDAV avec nom d'utilisateur et mot de passe fonctionne via les champs avancés. Rien n'est enregistré tant qu'un test de connexion n'a pas réussi. L'écran de la destination propose aussi **Afficher le code d'accès**, qui montre le même lien sous forme de code QR (plus Copier le lien) pour qu'un second téléphone rejoigne sans rien saisir. Le test crée le fichier d'enregistrement de l'appareil sur le serveur, dans un dossier caché `.birdnet-live`, et avertit lorsque l'identifiant peut aussi lister le dossier (un partage en écriture seule est plus sûr pour tous), et en plus lorsqu'un tel partage listable n'a pas de mot de passe. Chaque destination a son propre nom, un interrupteur « Envoyer uniquement en Wi-Fi » et un interrupteur « Envoyer les Sessions ARU automatiquement » ; ce dernier met en file chaque Session ARU terminée pour cette destination sans confirmation. Pour envoyer, touchez Partager sur une Session ou une sélection de la bibliothèque de Sessions et cochez la destination dans l'onglet **Envoyer vers** de la boîte de dialogue (un badge sur l'onglet compte les coches et la liste défile, la boîte de dialogue garde donc une hauteur fixe quel que soit le nombre de destinations) ; la feuille de partage peut y être décochée pour envoyer sans partager, et les destinations cochées la dernière fois sont précochées. Les envois en file s'exécutent tant que l'application est ouverte (et, sur Android, aussi en arrière-plan dès qu'un réseau adapté est disponible), se relancent avec des délais croissants, attendent le Wi-Fi si demandé et affichent leur état en première ligne sous le titre de la Session dans la bibliothèque et sous forme d'icône nuage dans le Résumé de la Session (touchez l'un ou l'autre pour les détails par destination, Réessayer et Retirer) ; la ligne disparaît dès qu'aucune de ses destinations n'existe plus dans les Paramètres. Chaque envoi est un seul fichier ZIP, nommé comme l'export de Partager et contenant l'enregistrement JSON de la Session plus tout ce que Partager inclurait, placé dans un dossier portant le code à huit caractères de cet appareil (affiché comme **Votre identifiant d'envoi** lors de l'adhésion et en haut de la liste des destinations). Un identifiant de participant facultatif, comme un nom, un e-mail ou un numéro de participant, peut y être saisi ; il voyage dans les métadonnées de l'envoi et l'enregistrement de l'appareil, jamais dans un chemin. Renvoyer une Session remplace ce fichier ; un File Drop Nextcloud n'écrase jamais et conserve l'ancienne copie sous un nom numéroté. Les envois se font dans un seul sens : rien n'est téléchargé et supprimer une Session sur l'appareil ne la retire jamais du serveur. Les identifiants sont conservés dans le trousseau de l'appareil, jamais dans les données exportées. L'ensemble du processus, de la création du partage au suivi d'un envoi, est décrit dans [Envois](uploads.md). Raison : les projets de terrain collectent des données depuis de nombreux téléphones, et un seul lien collé avec un test vérifié élimine presque toutes les erreurs de configuration. Voir le ticket #284.


### Sauvegarde de l'appareil

Lorsque cette option est activée, la sauvegarde Android (par exemple sur votre compte Google) et le transfert vers un nouveau téléphone incluent vos réglages. Les Sessions, les enregistrements et les destinations d'envoi ne sont pas inclus. Désactivez-la pour tout exclure de la sauvegarde.

## Confidentialité

Cette section détermine **quels services tiers BirdNET Live peut contacter en votre nom**. L'inférence elle-même s'exécute entièrement sur votre appareil : ces interrupteurs ne régissent que des fonctions réseau facultatives qui enrichissent l'expérience. Les trois interrupteurs sont **désactivés par défaut** sur une installation neuve ; rien ne sort tant que vous ne l'avez pas autorisé. L'intuition : chaque interrupteur se limite à un service concret et à un bénéfice concret, vous pouvez donc activer exactement ce qui est utile à votre travail, et rien d'autre.

### Autoriser les tuiles cartographiques

Nécessaire pour toute carte interactive de l'application (le sélecteur de position, la carte en direct de Survey et la carte de la Session). Une fois activé, les composants cartographiques récupèrent des tuiles raster depuis les serveurs publics d'**OpenStreetMap** ; les requêtes de coordonnées de tuiles révèlent quelle zone du monde vous consultez. Les tuiles sont mises en cache localement jusqu'à six mois, avec un plafond de 6000 tuiles pour que la consultation répétée des cartes reste efficace sans croître indéfiniment. Activer cette option active aussi **Autoriser la recherche du nom du lieu**, car la plupart des personnes qui chargent des cartes s'attendent également à voir des noms de lieux lisibles sur leurs Sessions. Vous pouvez ensuite désactiver séparément la recherche de noms de lieux. Lorsque les tuiles cartographiques sont désactivées, chaque écran cartographique bascule sur une carte de substitution, si bien que le reste de l'application continue de fonctionner sans fuite réseau.

### Autoriser la recherche du nom du lieu

Une fois activé, l'application envoie vos coordonnées enregistrées au service **Nominatim d'OpenStreetMap** afin d'obtenir un nom de lieu court (par exemple *« Berlin, Allemagne »*), affiché à côté de la Session dans la Bibliothèque de Sessions et le Résumé de la Session. L'intuition : des coordonnées numériques sont précises mais difficiles à parcourir du regard dans une longue liste de Sessions — un nom de lieu rend la liste lisible d'un coup d'œil. Une fois désactivé, les Sessions n'affichent que la latitude et la longitude brutes, et Nominatim n'est jamais contacté.

### Autoriser la recherche météo

Une fois activé, chaque Session enregistrée capture via **Open-Meteo** un relevé ponctuel des conditions locales (température, précipitations, vent, nébulosité) aux coordonnées d'enregistrement et à l'heure de fin. Le relevé apparaît dans le Résumé de la Session sous la ligne de position et est repris dans l'export JSON, le bloc de métadonnées de la Session et le rapport HTML. L'intuition : la météo est l'un des meilleurs prédicteurs de l'activité des oiseaux, et la capturer automatiquement — sans devoir penser à consulter une autre application — fait de chaque Session un enregistrement plus complet. Open-Meteo est un service gratuit qui ne nécessite ni compte ni clé d'API. Une fois désactivé, aucune donnée météo n'est récupérée ni conservée. La configuration Point Count et Survey affiche également une carte météo compacte près des commandes de position : elle ne demande ce consentement que lorsque c'est nécessaire, présente le résultat sous forme d'icône + température + vent une fois activée, et réutilise le même relevé en cache lors de l'enregistrement de la Session.

## À propos

La ligne **À propos** ouvre l'écran d'informations dans l'application.

## Zone de danger

### Réinitialiser l'introduction

Réaffiche la séquence d'introduction au prochain lancement de l'application.

### Réinitialiser tous les paramètres

Rétablit chaque préférence de cet écran à sa valeur par défaut. Les Sessions, enregistrements, mémos vocaux, exports et tuiles cartographiques en cache restent intacts : seules les préférences enregistrées (curseurs, interrupteurs, choix des sélecteurs) sont effacées. L'application se ferme après confirmation, afin que les nouvelles valeurs par défaut prennent effet au prochain lancement.

Utile lorsque vous ne savez plus quel curseur vous avez déplacé et qui a cassé quelque chose, ou lorsque vous confiez l'appareil à quelqu'un d'autre et voulez une configuration propre sans perdre les données collectées.

### Supprimer toutes les données

Supprime définitivement les Sessions, détections, enregistrements, mémos vocaux, listes d'espèces personnalisées, préférences enregistrées, ainsi que les données en cache de cartes, noms de lieux, météo, lecture, résumé et partage. La boîte de dialogue de confirmation exige de saisir `DELETE`, puis ferme l'application afin que le prochain lancement reparte d'un état local vierge.

Utilisez-la avant de confier un appareil à un autre observateur, de retirer du service un téléphone de terrain ou de supprimer de l'application l'historique lié aux positions. Exportez d'abord tout ce dont vous avez besoin ; cette action est irréversible.

## Paramètres propres à un mode, hors Paramètres

Certains paramètres se configurent dans leurs propres écrans de configuration plutôt que dans l'écran Paramètres partagé.

- [Mode Point Count](point-count-mode.md) dispose de sa propre configuration de durée et de position. Choisissez 3, 5, 10, 15, 20, 25 ou 30 minutes selon votre protocole ; le dernier choix est mémorisé, avec 5 minutes par défaut.
- [Mode Survey](survey-mode.md) dispose de sa propre étape de paramètres.
- [Analyse de fichiers](file-analysis.md) dispose de sa propre étape de paramètres d'analyse.
