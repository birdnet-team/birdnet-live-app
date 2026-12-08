# Politique de Confidentialité de BirdNET Live

**Dernière mise à jour :** 7 décembre 2026

La présente Politique de Confidentialité s'applique à **BirdNET Live** (l'**application**). L'application est développée et proposée par **BirdNET-Team** (le **développeur**, **nous** ou **notre**).

## Identité de l'application et du développeur

| | |
|---|---|
| **Nom de l'application** | BirdNET Live |
| **Nom du développeur** | BirdNET-Team |
| **Contact confidentialité** | [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu) |
| **Responsable du traitement** | Technische Universität Chemnitz, Straße der Nationen 62, 09111 Chemnitz, Allemagne |
| **Délégué à la protection des données** | [datenschutzbeauftragter@tu-chemnitz.de](mailto:datenschutzbeauftragter@tu-chemnitz.de) · [tu-chemnitz.de/rektorat/dsb](https://www.tu-chemnitz.de/rektorat/dsb/) |

BirdNET-Team fournit cette politique en son propre nom. Elle explique comment BirdNET Live protège et traite les informations personnelles.

## Traitement sur l'Appareil

Toute l'analyse audio et l'identification des espèces d'oiseaux s'effectuent **intégralement sur votre appareil**. L'application utilise deux modèles de réseaux de neurones exécutés localement :

- **Classificateur audio BirdNET+** — analyse l'audio du microphone pour identifier les espèces d'oiseaux.
- **Géo-modèle BirdNET** — prédit quelles espèces sont probables à votre position et à cette période de l'année.

Aucune donnée audio n'est jamais transmise à des serveurs externes.

## Traitement des informations personnelles

BirdNET-Team n'exploite aucun serveur applicatif et ne reçoit par BirdNET Live ni vos enregistrements, ni votre position, ni vos données de Session, ni aucune autre information personnelle. L'application ne comporte aucun compte utilisateur, publicité, outil d'analyse, suivi ou télémétrie. Elle traite toutefois l'audio et la position sur votre appareil et, uniquement lorsque vous activez une fonction réseau facultative, envoie directement les informations décrites sous **Ressources Externes** au fournisseur tiers indiqué ou, uniquement lorsque vous en ajoutez une et choisissez d'envoyer, les données de Session décrites sous **Destinations d'envoi** directement au serveur d'un organisateur de projet.

### Données stockées localement sur votre appareil :

| Type de donnée | Objectif | Stockage |
|----------------|----------|----------|
| Enregistrements audio | Identification des oiseaux, lecture, export | Fichiers locaux |
| Résultats de détection | Espèces, confiance, horodatages | Fichiers JSON de session locaux |
| Coordonnées GPS | Géomarquage des détections, traces de Relevé, prédictions du géo-modèle | Fichiers JSON de session locaux |
| Métadonnées de session | Historique des sessions, révision, export | Fichiers JSON de session locaux |
| Instantané météo (optionnel) | Capture ponctuelle de température, précipitations, vent, nébulosité et code météo par session quand **Autoriser la recherche météo** est activé | Fichiers JSON de session locaux |
| Réglages de l'app | Préférences utilisateur | SharedPreferences |

Si vous activez la sauvegarde de l'appareil (par exemple la sauvegarde Android sur Google Drive ou la sauvegarde iCloud), le système d'exploitation peut inclure ces données locales dans la sauvegarde, sous votre compte auprès de ce fournisseur. Sous Android, la sauvegarde ne contient que le fichier de réglages de BirdNET Live (vos préférences et ce qui est enregistré avec elles : le dernier nom d'observateur, votre identifiant d'envoi et votre identifiant de participant, les espèces détectées jusqu'ici, ainsi que les noms de lieux et la météo mis en cache), pas les Sessions, les enregistrements ni les destinations d'envoi ; désactivez **Paramètres → Export et synchronisation → Sauvegarde de l'appareil** pour exclure aussi les réglages.

### Données hors-ligne intégrées

Les images, descriptions et données taxonomiques des espèces sont **intégrées à l'application** et chargées depuis des ressources locales. Aucune requête réseau n'est effectuée pour les informations sur les espèces.

## Ressources Externes

L'application peut accéder aux ressources externes ci-dessous. Chacune est contrôlée par un interrupteur indépendant sous **Paramètres → Confidentialité**, et **les trois sont désactivés par défaut** sur une nouvelle installation. Rien ne quitte votre appareil avant que vous l'autorisiez.

| Ressource | Objectif | Contrôlé par | Envoyé à chaque requête |
|-----------|----------|--------------|--------------------------|
| Tuiles de carte (OpenStreetMap Foundation) | Carte de base pour le sélecteur de position, la carte en direct du Survey et la carte de la Session | **Paramètres → Confidentialité → Autoriser les tuiles cartographiques** | Coordonnées de tuile `(z, x, y)`, votre adresse IP dans le cadre de la connexion réseau et le user-agent BirdNET Live |
| Géocodage inverse (Nominatim d'OpenStreetMap Foundation) | Résoudre les coordonnées GPS en un nom de lieu lisible (p. ex. « Paris, France ») pour l'affichage de la Session | **Paramètres → Confidentialité → Autoriser la recherche du nom du lieu** | Latitude/longitude de la Session, votre adresse IP dans le cadre de la connexion réseau et le user-agent BirdNET Live |
| Instantané météo (OpenMeteo GmbH) | Capture ponctuelle des conditions locales (température, précipitations, vent, nébulosité, code WMO) aux coordonnées d'enregistrement et à l'heure de fin | **Paramètres → Confidentialité → Autoriser la recherche météo** | Latitude/longitude et heure de fin de la Session, votre adresse IP dans le cadre de la connexion réseau et le user-agent BirdNET Live |

Les requêtes de tuiles de carte sont des requêtes HTTPS GET vers `tile.openstreetmap.org`. Les coordonnées identifient la zone de carte affichée. Comme toute requête Internet directe, elles exposent également votre adresse IP au fournisseur.

Les requêtes de géocodage inverse envoient la latitude et la longitude de la session à `nominatim.openstreetmap.org` par HTTPS, avec le user-agent BirdNET Live comme l'exige la [Politique d'usage Nominatim](https://operations.osmfoundation.org/policies/nominatim/). Le nom de lieu résolu est stocké localement avec la session, de sorte qu'une session n'est géocodée qu'une seule fois. Aucune requête n'est effectuée si la session n'a pas de coordonnées GPS ou si l'appareil est hors ligne.

Les requêtes météo envoient la latitude/longitude de la session et l'horodatage de fin à `api.open-meteo.com` par HTTPS, avec le user-agent BirdNET Live. [Open-Meteo](https://open-meteo.com/) est un service gratuit qui n'exige ni compte ni clé API. L'instantané météo renvoyé est stocké localement avec la session et également écrit dans l'export JSON, dans le bloc `metadata.json` de la session et dans le rapport HTML.

Les requêtes de nom de lieu et de météo envoient les coordonnées arrondies à deux décimales (environ 1 km) ; la position exacte reste sur votre appareil. Les requêtes de nom de lieu envoient aussi la langue de l'application, afin que le nom soit renvoyé dans cette langue. La météo des Session de plus de 90 jours provient de `archive-api.open-meteo.com`.

**Traitement et conservation par des tiers :** BirdNET-Team n'exploite pas ces services et ne reçoit pas les données de leurs requêtes. OpenStreetMap Foundation peut traiter les données d'accès réseau et les détails des requêtes conformément à sa [Politique de Confidentialité](https://osmfoundation.org/wiki/Privacy_Policy). Open-Meteo indique que les journaux de son API gratuite peuvent contenir des adresses IP et des coordonnées géographiques et sont supprimés après 90 jours ; consultez ses [Conditions et règles de confidentialité](https://open-meteo.com/en/terms). Ces fournisseurs peuvent traiter les données dans d'autres pays. Les valeurs renvoyées sont stockées localement dans la Session et n'entrent dans un export que lorsque vous le créez.

**Révocation :** vous pouvez désactiver l'un des trois services à tout moment sous **Paramètres → Confidentialité**. Les noms de lieu et instantanés météo déjà stockés localement restent attachés aux sessions où ils ont été capturés ; supprimez ces sessions depuis Session Library ou utilisez **Paramètres → Zone de danger → Supprimer toutes les données** pour retirer ces données historiques.

**Aucune autre requête réseau n'est effectuée.** L'application fonctionne entièrement hors ligne.

## Liens externes

BirdNET Live comporte des liens vers des sites tiers que vous pouvez choisir d'ouvrir — par exemple les pages **eBird**, **iNaturalist** et **Wikipédia** d'une espèce et le lien audio *«Écouter cette espèce sur eBird»* dans la vue d'espèce, ainsi que des liens vers le site du projet BirdNET, le code source, le guide d'utilisation et la page de don depuis l'écran **À propos**. Les liens qui quittent l'application sont marqués d'une icône de lien externe (↗) afin que vous les reconnaissiez avant de les toucher.

Tant qu'un lien est seulement affiché, rien n'est envoyé, et aucun lien externe ne s'ouvre automatiquement : un navigateur ne s'ouvre que lorsque vous le touchez. Le lien s'ouvre alors dans le navigateur par défaut de votre appareil et vous quittez BirdNET Live. La destination est exploitée par un tiers et régie par **sa propre** politique de confidentialité et ses conditions, non par la présente. Ces sites peuvent collecter de manière indépendante des informations sur votre visite — par exemple votre adresse IP, des détails sur votre appareil ou navigateur et votre façon d'interagir avec leurs pages — et déposer leurs propres cookies. Nous ne contrôlons pas et n'assumons aucune responsabilité quant au contenu ou aux pratiques de données des sites externes ; nous vous invitons à consulter la politique de confidentialité de chaque site.

## GPS et Localisation

L'application utilise la localisation GPS pour :

- **Filtrage des espèces** — prédire quelles espèces sont probables à votre position.
- **Mode Survey** — enregistrer des traces GPS et géomarquer les détections le long d'un transect.
- **Mode Point d'écoute** — marquer le lieu de l'observation.

Les données GPS sont stockées localement et incluses dans les exports uniquement lorsque vous partagez ou exportez explicitement une session. L'accès à la localisation nécessite votre autorisation et peut être révoqué à tout moment via les réglages du système.

Si vous autorisez l'accès à la localisation en permanence, l'application enregistre aussi votre position pendant un Survey lorsque l'écran est éteint ou que l'application est en arrière-plan. Ce tracé est stocké localement comme toutes les autres données de localisation.

## Export de Données

Vous pouvez exporter les données de session dans plusieurs formats (Raven Selection Tables, CSV, JSON, GPX) et cocher n'importe quelle combinaison de formats à la fois sous **Paramètres → Export et synchronisation → Formats** ; les formats sélectionnés sont regroupés dans un ZIP unique avec les clips audio et le rapport HTML autonome optionnel. Les exports sont générés localement et partagés via la feuille de partage du système. L'application ne téléverse aucune donnée d'export sur un serveur, sauf vers les destinations d'envoi que vous avez ajoutées vous-même (voir ci-dessous). Les exports et les envois indiquent aussi le modèle de l'appareil, la version du système d'exploitation et la version de l'application.

Un rapport HTML contenant une carte charge, à l'ouverture dans un navigateur, la bibliothèque cartographique (Leaflet, depuis `unpkg.com`) et les tuiles de carte (depuis `tile.openstreetmap.org`), ce qui révèle à ces services l'adresse IP de la personne qui l'ouvre. Sans connexion Internet, le rapport fonctionne sans la carte. Les images d'espèces du rapport sont chargées depuis `birdnet.cornell.edu`, le serveur de taxonomie de BirdNET, qui apprend ainsi lui aussi cette adresse IP et les espèces que le rapport affiche.

## Destinations d'envoi

Sous **Paramètres → Export et synchronisation → Destinations d'envoi**, vous pouvez ajouter le dossier WebDAV d'un projet, généralement un File Drop Nextcloud qu'un organisateur de projet a partagé avec vous sous forme de lien ou de code QR. Rien n'est envoyé tant que vous n'avez pas ajouté une destination puis coché celle-ci dans la boîte de dialogue Partager, ou activé les envois automatiques pour les Sessions ARU. Les envois vont directement de votre appareil au serveur de l'organisateur via HTTPS. BirdNET-Team n'exploite aucun serveur intermédiaire et ne reçoit rien.

Un envoi contient le même contenu qu'un Partager : l'enregistrement JSON de la Session (détections, heures, coordonnées, ainsi que les noms de l'observateur et du lieu s'ils sont définis), l'audio, les tables et le rapport que vous avez cochés, l'identifiant d'envoi de votre appareil et l'identifiant de participant que vous avez saisi, le cas échéant. L'identifiant de connexion de la destination est conservé dans le trousseau de l'appareil.

Les destinations sont exploitées par des organisateurs de projet, et non par BirdNET-Team, selon leurs propres règles de confidentialité et de sécurité. Demandez à l'organisateur qui peut lire les données et combien de temps elles sont conservées. Vous êtes responsable de ce que vous envoyez : n'envoyez pas de données que vous considérez comme privées ou confidentielles, ou que vous n'êtes pas autorisé à transmettre. L'application ne télécharge ni ne supprime jamais rien d'une destination, et supprimer une Session sur votre appareil ne retire pas les copies envoyées.

## Suppression de Données

Les sessions individuelles et leurs enregistrements peuvent être supprimés depuis Session Library. Pour effacer depuis l'application les sessions locales, enregistrements, mémos vocaux, listes d'espèces personnalisées, préférences et caches de BirdNET Live, utilisez **Paramètres → Zone de danger → Supprimer toutes les données**. Vous pouvez aussi effacer le stockage de l'application BirdNET Live dans les réglages de votre système d'exploitation ou désinstaller l'application.

## Base juridique et vos droits

BirdNET-Team ne reçoit aucune donnée personnelle par l'intermédiaire de l'application et ne détient donc rien à votre sujet qu'elle pourrait communiquer, rectifier ou effacer ; les données restent sur votre appareil, sous votre contrôle. Les consultations facultatives décrites sous **Ressources Externes** et les envois vers une destination d'envoi n'ont lieu qu'avec votre consentement (art. 6, paragraphe 1, point a) du RGPD). Vous pouvez le retirer à tout moment en désactivant la fonction ou en supprimant la destination ; cela n'affecte pas le traitement antérieur.

En vertu du RGPD, vous disposez d'un droit d'accès, de rectification, d'effacement, de limitation du traitement, de portabilité des données et d'opposition. Pour les données déjà envoyées à un service tiers ou à une destination d'envoi, adressez-vous à ce fournisseur ou à l'organisateur du projet. Vous pouvez aussi introduire une réclamation auprès d'une autorité de contrôle de la protection des données, par exemple la [Commissaire à la protection des données et à la transparence de Saxe](https://www.datenschutz.sachsen.de/).

## Contact

Pour toute question de confidentialité : [ccb-birdnet@cornell.edu](mailto:ccb-birdnet@cornell.edu)
