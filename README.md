# 🌿 FoodShare Mali

## Présentation du projet

FoodShare Mali est une application mobile de lutte contre
le gaspillage alimentaire au Mali.

Elle permet aux commerçants de proposer leurs surplus
alimentaires sous forme de dons gratuits ou de ventes
à prix réduits.

Les clients peuvent consulter et réserver les aliments
disponibles directement depuis leur téléphone.

## Objectifs

- Réduire le gaspillage alimentaire.
- Faciliter l'accès aux aliments à prix réduits.
- Encourager la solidarité entre les citoyens.
- Faciliter les échanges entre clients et commerçants.

## Fonctionnalités

### Espace client

- Inscription et connexion.
- Consultation des aliments disponibles.
- Recherche et filtrage des aliments.
- Consultation des détails d'un aliment.
- Réservation des aliments.
- Suivi et annulation des réservations.
- Consultation du profil des commerçants.
- Contact par téléphone et WhatsApp.
- Signalement des publications.

### Espace commerçant

- Tableau de bord.
- Publication des aliments avec photos.
- Modification et suppression des publications.
- Activation et désactivation des publications.
- Gestion des quantités et des dates limites.
- Gestion des demandes de réservation.
- Confirmation et refus des réservations.
- Gestion du profil de la boutique.

## Technologies utilisées

- Flutter : développement de l'application mobile.
- Dart : langage de programmation mobile.
- Django : développement du serveur.
- Django REST Framework : création de l'API REST.
- SQLite : base de données.
- JWT : authentification des utilisateurs.
- Git et GitHub : gestion des versions du projet.

## Architecture du projet

L'application Flutter communique avec le serveur Django
à travers une API REST.

Les données sont enregistrées dans une base SQLite
gérée par Django.

Flutter → API REST Django → Base de données SQLite

## Structure du projet Flutter

    lib/
    ├── main.dart
    ├── screens/
    │   ├── connexion.dart
    │   ├── inscription.dart
    │   ├── espace_client.dart
    │   ├── espace_commercant.dart
    │   ├── detail_aliment.dart
    │   ├── reservation.dart
    │   └── profil_commercant.dart
    └── services/
        ├── api_service.dart
        └── storage_service.dart

## Installation et lancement

### Prérequis

- Flutter SDK
- Dart SDK
- Android SDK
- Python et Django
- Git
- Un émulateur Android ou un téléphone Android

### Cloner le dépôt

```bash
git clone https://github.com/oumoudembele928-star/foodshare-Mali.git
cd foodshare-Mali
```

### Installer les dépendances Flutter

```bash
flutter pub get
```

### Configuration de l'API

Le serveur Django doit être démarré avant le lancement
de l'application mobile.

L'adresse de l'API est configurée dans :

    lib/services/api_service.dart

Pour un téléphone physique connecté par USB,
la redirection ADB permet d'accéder au serveur local.

Exemple pour un serveur utilisant le port 8080 :

```bash
adb reverse tcp:8080 tcp:8080
```

L'adresse correspondante de l'API est :

    http://127.0.0.1:8080/api

Le port doit correspondre à celui du serveur Django.

### Lancer l'application

```bash
flutter run
```

## Sécurité

- Authentification par jetons JWT.
- Stockage sécurisé des jetons sur le téléphone.
- Séparation des espaces client et commerçant.
- Vérification des autorisations côté serveur.

## Utilisation de l'intelligence artificielle

ChatGPT a été utilisé comme outil d'assistance pour
la compréhension du code, le développement des
fonctionnalités, la correction des erreurs et
la rédaction de la documentation.

## Auteure

**Oumou Dembélé**

Étudiante en Informatique Réseau et Télécommunication
à ISC Business School, Mali.

## Version

Version 1.0.0

---

Ensemble, réduisons le gaspillage alimentaire au Mali !

## Backend Django

Le serveur Django et l'API REST sont disponibles
dans un dépôt GitHub indépendant :

https://github.com/oumoudembele928-star/foodshare-mali-backend

Les instructions d'installation et de configuration
du serveur sont disponibles dans son README.

## Installation de l'APK sur Android

1. Télécharger le fichier APK depuis la section Releases.
2. Installer l'application sur un téléphone Android.
3. Activer le débogage USB.
4. Connecter le téléphone à l'ordinateur par USB.
5. Démarrer le serveur Django sur le port 8080.
6. Exécuter la commande suivante :

```bash
adb reverse tcp:8080 tcp:8080
```

7. Ouvrir l'application FoodShare Mali.

Le serveur Django doit rester actif pendant
l'utilisation de l'application.
