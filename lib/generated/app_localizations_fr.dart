// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Ration Points';

  @override
  String get welcome => 'Bienvenue';

  @override
  String get login => 'Connexion';

  @override
  String get logout => 'Déconnexion';

  @override
  String get phone => 'Téléphone';

  @override
  String get phoneNumber => 'Numéro de téléphone';

  @override
  String get enterPhone => 'Entrez votre numéro';

  @override
  String get sendCode => 'Envoyer le code';

  @override
  String get verifyCode => 'Vérifier le code';

  @override
  String get enterCode => 'Entrez le code de vérification';

  @override
  String get verify => 'Vérifier';

  @override
  String get resendCode => 'Renvoyer le code';

  @override
  String get profile => 'Profil';

  @override
  String get fullName => 'Nom complet';

  @override
  String get city => 'Ville';

  @override
  String get address => 'Adresse';

  @override
  String get householdSize => 'Taille du ménage';

  @override
  String get save => 'Enregistrer';

  @override
  String get edit => 'Modifier';

  @override
  String get cancel => 'Annuler';

  @override
  String get catalog => 'Boutique';

  @override
  String get products => 'Produits';

  @override
  String get productDetails => 'Détails du produit';

  @override
  String get price => 'Prix';

  @override
  String get points => 'Points';

  @override
  String get pointsPerUnit => 'Points par unité';

  @override
  String get addToCart => 'Ajouter au panier';

  @override
  String get outOfStock => 'Rupture de stock';

  @override
  String get cart => 'Panier';

  @override
  String get emptyCart => 'Panier vide';

  @override
  String get quantity => 'Quantité';

  @override
  String get remove => 'Retirer';

  @override
  String get subtotal => 'Sous-total';

  @override
  String get discount => 'Réduction';

  @override
  String get total => 'Total';

  @override
  String get checkout => 'Passer la commande';

  @override
  String get placeOrder => 'Confirmer la commande';

  @override
  String get orders => 'Commandes';

  @override
  String get orderHistory => 'Historique des commandes';

  @override
  String get orderDetails => 'Détails de la commande';

  @override
  String get orderNumber => 'Numéro de commande';

  @override
  String get orderDate => 'Date de commande';

  @override
  String get orderStatus => 'Statut de la commande';

  @override
  String get pending => 'En attente';

  @override
  String get preparing => 'En préparation';

  @override
  String get outForDelivery => 'En livraison';

  @override
  String get completed => 'Complétée';

  @override
  String get cancelled => 'Annulée';

  @override
  String get wallet => 'Portefeuille';

  @override
  String get pointsBalance => 'Solde de points';

  @override
  String get currentBalance => 'Solde actuel';

  @override
  String get transactions => 'Transactions';

  @override
  String get transactionHistory => 'Historique des transactions';

  @override
  String get earned => 'Gagné';

  @override
  String get redeemed => 'Échangé';

  @override
  String get pointsEarned => 'Points gagnés';

  @override
  String get pointsRedeemed => 'Points échangés';

  @override
  String get redemption => 'Échange';

  @override
  String get redeemPoints => 'Échanger des points';

  @override
  String get minRedemption => 'Échange minimum';

  @override
  String get redeemAsDiscount => 'Échanger comme réduction';

  @override
  String get requestCashout => 'Demande de retrait';

  @override
  String get redemptionSuccess => 'Échange réussi';

  @override
  String get redemptionSuccessMessage =>
      'Votre échange a été effectué avec succès!';

  @override
  String get redemptionConfirmation => 'Confirmation d\'échange';

  @override
  String get redemptionInfo => 'Informations sur l\'échange';

  @override
  String get insufficientPoints => 'Points insuffisants';

  @override
  String get needMorePoints => 'Vous avez besoin de plus de points';

  @override
  String get morePoints => 'points supplémentaires';

  @override
  String get conversionRate => 'Taux de conversion';

  @override
  String get selectAmount => 'Sélectionner le montant';

  @override
  String get youWillReceive => 'Vous recevrez';

  @override
  String get confirmRedemption => 'Confirmer l\'échange';

  @override
  String get currencyReceived => 'Montant reçu';

  @override
  String get newBalance => 'Nouveau solde';

  @override
  String get backToWallet => 'Retour au portefeuille';

  @override
  String get balance => 'Solde';

  @override
  String get viewAll => 'Tout voir';

  @override
  String get noTransactions => 'Aucune transaction pour le moment';

  @override
  String get tapToViewOrder => 'Appuyez pour voir les détails de la commande';

  @override
  String get settings => 'Paramètres';

  @override
  String get language => 'Langue';

  @override
  String get arabic => 'Arabe';

  @override
  String get french => 'Français';

  @override
  String get english => 'Anglais';

  @override
  String get changeLanguage => 'Changer la langue';

  @override
  String get error => 'Erreur';

  @override
  String get success => 'Succès';

  @override
  String get loading => 'Chargement...';

  @override
  String get retry => 'Réessayer';

  @override
  String get ok => 'OK';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get confirm => 'Confirmer';

  @override
  String get deliveryAddress => 'Adresse de livraison';

  @override
  String get paymentMethod => 'Mode de paiement';

  @override
  String get cashOnDelivery => 'Paiement à la livraison';

  @override
  String get orderConfirmation => 'Confirmation de commande';

  @override
  String get orderPlacedSuccess => 'Commande passée avec succès';

  @override
  String pointsWillEarn(int points) {
    return 'Vous gagnerez $points points';
  }

  @override
  String currency(num amount) {
    return '$amount unités';
  }

  @override
  String pointsValue(int points) {
    return '$points points';
  }

  @override
  String get searchProducts => 'Rechercher des produits';

  @override
  String get noProductsFound => 'Aucun produit trouvé';

  @override
  String get viewDetails => 'Voir les détails';

  @override
  String get unit => 'unité';

  @override
  String youWillEarn(int points) {
    return 'Vous gagnerez $points points';
  }

  @override
  String get cartSummary => 'Résumé du panier';

  @override
  String itemsInCart(int count) {
    return '$count articles dans le panier';
  }

  @override
  String get proceedToCheckout => 'Passer à la caisse';

  @override
  String get continueShopping => 'Continuer les achats';

  @override
  String get removeFromCart => 'Retirer du panier';

  @override
  String get updateQuantity => 'Modifier la quantité';

  @override
  String minOrderValue(num amount, String currency) {
    return 'Commande minimum $amount $currency';
  }

  @override
  String maxItemsExceeded(int max) {
    return 'Maximum de $max articles dépassé';
  }

  @override
  String totalItems(int count) {
    return 'Total d\'articles: $count';
  }

  @override
  String get addedToCart => 'Ajouté au panier';

  @override
  String get removedFromCart => 'Retiré du panier';

  @override
  String get cartCleared => 'Panier vidé';

  @override
  String get clearCart => 'Vider le panier';

  @override
  String get confirmClearCart => 'Voulez-vous vider le panier?';

  @override
  String get home => 'Accueil';

  @override
  String get checkoutTitle => 'Finaliser la commande';

  @override
  String get orderSummary => 'Résumé de la commande';

  @override
  String get editAddress => 'Modifier l\'adresse';

  @override
  String get confirmOrder => 'Confirmer la commande';

  @override
  String get placingOrder => 'Commande en cours...';

  @override
  String get orderCreated => 'Commande créée avec succès';

  @override
  String get orderCreationFailed => 'Échec de création de commande';

  @override
  String get addressRequired => 'L\'adresse est requise';

  @override
  String get minOrderNotMet => 'Commande minimale non atteinte';

  @override
  String get maxQuantityExceeded => 'Quantité maximale dépassée';

  @override
  String itemsCount(int count) {
    return '$count articles';
  }

  @override
  String get orderConfirmed => 'Votre commande est confirmée';

  @override
  String get orderIdLabel => 'Numéro de commande';

  @override
  String get pointsWillBeAdded => 'Les points seront ajoutés prochainement';

  @override
  String get goToOrders => 'Voir les commandes';

  @override
  String get thankYouForOrder => 'Merci pour votre commande!';

  @override
  String get myOrders => 'Mes commandes';

  @override
  String get noOrders => 'Aucune commande';

  @override
  String get noOrdersDescription => 'Vous n\'avez pas encore de commandes';

  @override
  String get startShopping => 'Commencer les achats';

  @override
  String get orderCreatedAt => 'Date de création';

  @override
  String get orderTotal => 'Total de la commande';

  @override
  String get orderPoints => 'Points gagnés';

  @override
  String get itemsOrdered => 'Articles commandés';

  @override
  String get unitPrice => 'Prix unitaire';

  @override
  String get lineTotal => 'Total';

  @override
  String orderItemsCount(int count) {
    return '$count articles';
  }

  @override
  String get pointsProcessing => 'Traitement des points...';

  @override
  String get orderTotalPrice => 'Prix total';

  @override
  String get orderTotalPoints => 'Points totaux';

  @override
  String get adminDashboard => 'Tableau de bord administrateur';

  @override
  String get adminDashboardSubtitle =>
      'Gérer votre système de points de ration';

  @override
  String get welcomeAdmin => 'Bienvenue, Administrateur';

  @override
  String get adminFeatures => 'Fonctionnalités administrateur';

  @override
  String get admin => 'Administrateur';

  @override
  String get adminAccessRequired => 'Accès administrateur requis';

  @override
  String get accessDenied => 'Accès refusé';

  @override
  String get productManagement => 'Gestion des produits';

  @override
  String get manageProducts => 'Gérer les produits';

  @override
  String get addProduct => 'Ajouter un produit';

  @override
  String get editProduct => 'Modifier le produit';

  @override
  String get productName => 'Nom du produit';

  @override
  String get productAdded => 'Produit ajouté avec succès';

  @override
  String get productUpdated => 'Produit mis à jour avec succès';

  @override
  String get productDeleted => 'Produit supprimé avec succès';

  @override
  String get noProducts => 'Aucun produit disponible';

  @override
  String get addFirstProduct => 'Ajoutez votre premier produit';

  @override
  String get confirmDelete => 'Confirmer la suppression';

  @override
  String get deleteProductConfirm =>
      'Êtes-vous sûr de vouloir supprimer ce produit?';

  @override
  String get fillRequiredFields => 'Veuillez remplir tous les champs requis';

  @override
  String get showInactive => 'Afficher les inactifs';

  @override
  String get hideInactive => 'Masquer les inactifs';

  @override
  String get stock => 'Stock';

  @override
  String get imageUrl => 'URL de l\'image';

  @override
  String get description => 'Description';

  @override
  String get orderMonitoring => 'Surveillance des commandes';

  @override
  String get manageOrders => 'Gérer les commandes';

  @override
  String get allOrders => 'Toutes les commandes';

  @override
  String get totalOrders => 'Total des commandes';

  @override
  String get revenue => 'Revenu';

  @override
  String get customer => 'Client';

  @override
  String get startPreparing => 'Commencer la préparation';

  @override
  String get markCompleted => 'Marquer comme terminé';

  @override
  String get confirmCancel => 'Confirmer l\'annulation';

  @override
  String get cancelOrderConfirm =>
      'Êtes-vous sûr de vouloir annuler cette commande?';

  @override
  String get statusUpdated => 'Statut mis à jour avec succès';

  @override
  String get statusManagement => 'Gestion du statut';

  @override
  String get orderNotFound => 'Commande introuvable';

  @override
  String get orderInformation => 'Informations de commande';

  @override
  String get customerInformation => 'Informations client';

  @override
  String get items => 'Articles';

  @override
  String get totalEarned => 'Total gagné';

  @override
  String get userManagement => 'Gestion des utilisateurs';

  @override
  String get manageUsers => 'Gérer les utilisateurs';

  @override
  String get noUsers => 'Aucun utilisateur trouvé';

  @override
  String get members => 'Membres';

  @override
  String get totalSpent => 'Total dépensé';

  @override
  String get awardBonusPoints => 'Attribuer des points bonus';

  @override
  String get awardPoints => 'Attribuer des points';

  @override
  String get pointsToAward => 'Points à attribuer';

  @override
  String get enterPositiveNumber => 'Veuillez entrer un nombre positif';

  @override
  String get invalidPoints => 'Valeur de points invalide';

  @override
  String get reason => 'Raison';

  @override
  String get reasonRequired => 'La raison est requise';

  @override
  String get award => 'Attribuer';

  @override
  String get viewTransactions => 'Voir les transactions';

  @override
  String get userNotFound => 'Utilisateur introuvable';

  @override
  String get user => 'Utilisateur';

  @override
  String get manageConfig => 'Configuration';

  @override
  String get appConfiguration => 'Configuration de l\'application';

  @override
  String get comingSoon => 'Bientôt disponible';

  @override
  String get delete => 'Supprimer';

  @override
  String get analytics => 'Analytiques et Rapports';

  @override
  String get viewAnalytics => 'Voir les statistiques et rapports';

  @override
  String get ordersOverTime => 'Commandes au fil du temps';

  @override
  String get revenueByDay => 'Revenu par jour';

  @override
  String get pointsEarnedVsRedeemed => 'Points: Gagnés vs Échangés';

  @override
  String get topProducts => 'Produits les plus vendus';

  @override
  String get activeRecently => 'actif récemment';

  @override
  String get timeRange => 'Période';

  @override
  String get last7Days => '7 derniers jours';

  @override
  String get last30Days => '30 derniers jours';

  @override
  String get thisYear => 'Cette année';

  @override
  String get refresh => 'Actualiser';

  @override
  String get totalUsers => 'Utilisateurs totaux';

  @override
  String get activeUsers => 'Utilisateurs actifs';

  @override
  String get completedOrdersPercent => '% Commandes complétées';

  @override
  String get totalRevenue => 'Revenu total';

  @override
  String get totalPointsEarned => 'Points totaux gagnés';

  @override
  String get totalPointsRedeemed => 'Points totaux échangés';

  @override
  String get bonusPointsAwarded => 'Points bonus attribués avec succès';

  @override
  String get days => 'jours';

  @override
  String get ordersCount => 'Commandes';
}
