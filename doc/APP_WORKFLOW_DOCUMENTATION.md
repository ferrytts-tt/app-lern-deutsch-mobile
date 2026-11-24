# 📘 Documentation & Workflow Complet : Hoppla! (Allemand B1 / A2)

Cette documentation décrit de manière exhaustive le **parcours utilisateur complet (User Journey / Workflow)** d'un candidat ou apprenant au sein de l'application mobile **Hoppla!**, depuis sa toute première ouverture jusqu'à l'obtention de sa certification B1.

---

## 🗺️ 1. Vue d'Ensemble du Parcours Utilisateur (Macro-Workflow)

```mermaid
flowchart TD
    Start(["🚀 1. Lancement de l'App (Splash)"]) --> CheckOnboarding{"Déjà configuré ?"}
    
    CheckOnboarding -- Non --> Onboarding["🎯 2. Onboarding & Définition des Objectifs"]
    Onboarding --> HomeRoute
    CheckOnboarding -- Oui --> HomeRoute["🏠 3. Écran d'Accueil (Chemin Sinueux Duolingo)"]
    
    HomeRoute --> SelectLot["📦 4. Sélection d'un Lot (10 phrases)"]
    
    SelectLot --> ModeChoice{"Choix du mode d'apprentissage"}
    ModeChoice -- Mode Entraînement --> Session["📖 5. Séance Active (SRS + Audio + Écriture)"]
    ModeChoice -- Mode Express --> MasterXP["⚡ 6. Défi Master XP (Chrono & Bonus)"]
    ModeChoice -- Mode Écoute --> AudioMode["🎧 7. Mode Écoute Passive / Shadowing"]
    
    Session --> SessionEnd["🏆 8. Résumé de Séance & Gains (XP, 💎, 🔥)"]
    MasterXP --> SessionEnd
    
    SessionEnd --> UnlockCheck{"Lot terminé & suivant accessible ?"}
    UnlockCheck -- Lot Suivant --> HomeRoute
    UnlockCheck -- 3 Lots terminés (30 Q) --> ExamPalier["🎓 9. Grand Examen de Palier Officiel (30 Q)"]
    
    ExamPalier -- Score >= 20/30 --> PalierSuccess["🎉 Déblocage du Palier Suivant & Badge B1"]
    ExamPalier -- Score < 20/30 --> PalierRetry["🔄 Révision ciblée avec Joker Seconde Chance"]
    PalierSuccess --> HomeRoute
    PalierRetry --> HomeRoute
    
    HomeRoute -. Accès libre .-> Library["📚 Bibliothèque & Vocabulaire Thématique"]
    HomeRoute -. Accès libre .-> Raetsel["🧩 Hoppla Rätsel (Mots croisés & Indices)"]
    HomeRoute -. Accès libre .-> Shop["💎 Boutique Hoppla (Bonus & Protections)"]
    HomeRoute -. Accès libre .-> Auth["☁️ Espace Candidat & Synchronisation"]
    HomeRoute -. Accès libre .-> Settings["⚙️ Réglages & Voix Katja/Conrad"]
```

---

## 🚶‍♂️ 2. Parcours Détaillé Étape par Étape

### Étape 1 : Le Lancement & Splash Screen (`/`)
1. **Initialisation** : Chargement de la base SQLite locale (`AppDatabase`), des préférences (`SharedPreferences`) et initialisation du moteur TTS et du synthétiseur vocal.
2. **Contrôle d'aiguillage** :
   - Si `has_seen_onboarding == false` : Redirection immédiate vers `/onboarding`.
   - Si `has_seen_onboarding == true` : Redirection fluide vers `/home`.

---

### Étape 2 : L'Onboarding Pédagogique (`/onboarding`)
*Objectif : Rassurer le candidat sur la simplicité de la méthode et calibrer son rythme de travail.*
1. **Promesse forte** : Maîtriser les 1000+ phrases indispensables pour décrocher son certificat **Goethe-Zertifikat B1 / telc Deutsch B1**.
2. **Choix du rythme quotidien** :
   - *Touriste* : 5 phrases / jour (5 min)
   - *Régulier (Recommandé)* : 8 phrases / jour (10 min)
   - *Intensif* : 15 phrases / jour (20 min)
3. **Mascotte Hoppla** : Présentation de l'écureuil compagnon qui motive l'apprenant à maintenir sa série quotidienne de révisions.

---

### Étape 3 : L'Écran d'Accueil & Le Chemin Sinueux 3D (`/home`)
*Inspiré de l'ergonomie visuelle de Duolingo et Candy Crush.*

#### 1. Barre Supérieure de Statut (Header)
- **Sélecteur de Niveau** : Badge interactif `A1 Débutant ▾`, `A2 Intermédiaire`, `B1 Examen`.
- **Flamme de Série (Streak 🔥)** : Indique le nombre de jours consécutifs d'étude. Maintenir la flamme donne des bonus de diamants hebdomadaires.
- **Solde de Diamants (💎)** : Monnaie gagnée lors des succès. Un clic ouvre directement la **Boutique Hoppla**.
- **Profil & Synchronisation** : Indique si le candidat est en mode invité local ou connecté à son compte cloud.

#### 2. Le Chemin Sinueux (Winding Path)
- **Les Paliers** : Le programme est structuré en **Paliers de 30 phrases** (soit 3 lots de 10 phrases par palier).
- **Les Nœuds de Lots** :
  - **Nœud Actuel (Pulsant)** : Mis en valeur avec couronne de lauriers et animation de rebond.
  - **Nœuds Débloqués (Étoilés)** : Disponibles pour révision instantanée.
  - **Nœuds Verrouillés (Cadenas)** : Se débloquent automatiquement au fur et à mesure de la progression.
- **La Mascotte 3D Interactive** :
  - Flotte le long du chemin à côté du défi en cours.
  - Réagit au tap avec physique élastique (*Squash & Stretch*), balayage lumineux brillant (*Candy Crush Specular Shimmer*), fontaine de confettis/étoiles à 360° et bulles vocales d'encouragement en allemand (*« Wunderbar! ✨ »*, *« Los geht's! 🚀 »*).

---

### Étape 4 : L'Ouverture d'un Lot (Feuille Modale 3D)
Au clic sur un lot débloqué, une feuille modale 3D présente les 10 phrases ciblées :
- **Titre thématique** (ex: *« Les salutations et formules de politesse »*).
- **Barre de maîtrise** (ex: *« 7 / 10 phrases maîtrisées »*).
- **3 Modes d'Action** :
  1. **« Démarrer la séance »** (10 min) : Entraînement complet guidé.
  2. **« Écoute auto »** (Casque 🎧) : Mode mains-libres avec boucle audio et répétition espacée.
  3. **« Master XP »** (Éclair ⚡) : Défi express chronométré pour maximiser ses points.

---

### Étape 5 : La Séance d'Apprentissage Interactive (`/session`)
*Chaque séance applique la répétition espacée (SRS Spirale) et mobilise les 4 compétences clés : Écoute, Compréhension, Prononciation, Orthographe.*

```mermaid
sequenceDiagram
    autonumber
    actor C as Candidat
    participant S as Écran de Séance (/session)
    participant TTS as Moteur Vocal (Katja/Conrad)
    participant SRS as Algorithme SRS (Spirale)
    participant DB as Base de Données

    C->>S: Lance la séance (10 phrases)
    Note over S: Phase 1 : Découverte Audio
    S->>TTS: Lecture audio native de la phrase allemande
    TTS-->>C: Écoute haute fidélité
    S-->>C: Affiche traduction (FR / AR) et mots-clés
    
    Note over S: Phase 2 : Exercices Interactifs
    S-->>C: Puzzle de mots (Word Scramble 3D)
    C->>S: Reconstitue la phrase allemande
    alt Bonne réponse
        S-->>C: FeedbackSheet Vert (« Super ! 🚀 ») + Son de succès
        S->>SRS: Augmente l'intervalle de rétention (+1 palier)
    else Erreur
        S-->>C: FeedbackSheet Orange bienveillant + Explication
        S->>SRS: Réinitialise l'intervalle (révision immédiate)
    end

    Note over S: Phase 3 : Shadowing & Répétition
    C->>S: Enregistrement micro & répétition orale
    S-->>C: Comparaison et validation de la prononciation

    Note over S: Clôture de la séance
    S->>DB: Sauvegarde de l'historique et des scores
    S-->>C: Écran de Résumé (SessionSummaryCard) : +35 XP, +5 💎
```

---

### Étape 6 : Le Grand Examen de Palier (`/palier-exam`)
*Déclenché automatiquement tous les 3 lots (30 phrases maîtrisées).*

- **Format Officiel B1** : 30 questions chronométrées simulant les examens du Goethe-Institut et de telc.
- **Règles d'Examen** :
  - **Seuil d'Admission** : Minimum **20 / 30 bonnes réponses** (66%).
  - **Système de Jokers « Seconde Chance »** : Permet d'annuler jusqu'à 2 fautes si le candidat a acheté des jokers dans la boutique.
- **Résultats** :
  - **Succès (≥ 20/30)** : Explosion de confettis, déblocage immédiat du Palier suivant, attribution de **+100 XP** et **+25 Diamants**.
  - **Échec (< 20/30)** : Rapport des erreurs spécifiques avec recommandation des lots à réviser avant de retenter l'examen.

---

## 🧰 3. Les Espaces Périphériques Dédiés

### A. La Bibliothèque & Vocabulaire Thématique (`/library`)
1. **Thèmes B1 Complets** : Travail & Entretiens, Logement & Démarches, Santé & Urgences, Voyages & Transports, Vie Quotidienne, Culture & Médias.
2. **Recherche Multilingue Instantanée** : Filtre en direct par mot allemand, français ou arabe.
3. **Filtres SRS** :
   - *À apprendre* (Nouvelles phrases)
   - *En cours* (Répétition active)
   - *Maîtrisées* (Ancrées dans la mémoire à long terme)
4. **Studio de Shadowing (`/library/phrase/:id`)** : Écoute ralentie, enregistrement micro avec écoute comparative, décomposition grammaticale de chaque mot.
5. **Chansons & Dialogues (`/chansons-dialogues`)** : Lecteur karaoké avec surlignage synchronisé des paroles en allemand.

---

### B. Hoppla Rätsel : Les Mots Croisés Immersifs (`/raetsel`)
- Débloque des grilles de mots croisés à base des phrases étudiées.
- Mascotte en tenue d'enquêteur.
- Indices progressifs contre quelques diamants pour stimuler la mémorisation orthographique.

---

### C. La Boutique Hoppla 3D (`ShopModal`)
*Permet de dépenser les diamants gagnés par l'effort d'apprentissage :*

| Article | Coût (💎) | Description & Avantage |
| :--- | :---: | :--- |
| **Gel de Série (Streak Freeze)** | `50 💎` | Protège la flamme quotidienne si l'apprenant rate un jour. |
| **Joker Seconde Chance (Examen)** | `40 💎` | Annule 2 fautes lors du Grand Examen de Palier (30 Q). |
| **Potion Double XP (15 min)** | `30 💎` | Double les points d'XP gagnés pendant 15 minutes. |
| **Quitte ou Double (Pari 7 Jours)** | `20 💎` | Mise 20 💎 : étudie 7 jours d'affilée pour en remporter 40 ! |
| **Pack Audio Secret « Argot Berlinois »** | `100 💎` | 10 formules allemandes ultra-authentiques avec audio natif. |
| **Chapeau Bavarois Traditionnel** | `60 💎` | Accessoire cosmétique pour habiller la mascotte Hoppla. |

---

### D. L'Espace Candidat & Synchronisation Cloud (`/auth`)
- **Mode Invité / Hors-ligne** : Permet d'étudier sans connexion et sans créer de compte.
- **Connexion Cloud Supabase** :
  - Connexion 1-clic avec **Google**.
  - Ou par **Email & Mot de passe**.
  - Synchronisation instantanée : séries, points XP, diamants, notes d'examen et phrases enregistrées sont sauvegardés sur le cloud et accessibles sur tout nouvel appareil.

---

### E. L'Espace Administrateur (`/admin`)
- Accessible de manière sécurisée par l'administrateur via les Paramètres.
- **Gestion des 411+ phrases** : Modification des textes allemands, traductions, audios et explications.
- **Gestion des Catégories & Médias** : Ajout de nouveaux dialogues et chansons.

---

## 🎯 4. Règles de Déblocage Continu (Sans Refresh)

1. **Fin de séance** : Dès que les 10 phrases d'un lot sont validées, le lot suivant passe à l'état déverrouillé dans la base de données réactive (Riverpod). L'écran d'accueil met immédiatement à jour le chemin sans nécessiter de rafraîchissement manuel.
2. **Accès gratuit vs Abonnement** :
   - Les **Lots 1 à 3 (Palier 1 complet)** sont 100% gratuits et ouverts à tous les candidats.
   - Les Paliers suivants sont accessibles via l'abonnement candidat ou débloqués à vie pour les profils administrateurs.
