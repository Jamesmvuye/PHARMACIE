# PharmaGest : guide d'utilisation

PharmaGest gère votre pharmacie sur un téléphone Android ou un ordinateur Windows : ventes, achats, stock, dates de péremption, caisse. **Il fonctionne sans internet.** Internet sert seulement à la sauvegarde en ligne et à l'activation de la licence (une seule fois).

---

## 1. Installation

### Sur un téléphone ou une tablette Android

1. Copiez le fichier `.apk` sur le téléphone (câble USB, WhatsApp, carte SD…).
   Si vous recevez plusieurs fichiers, prenez `app-arm64-v8a-release.apk` : il convient à presque tous les téléphones récents.
2. Ouvrez le fichier. Si Android le demande, autorisez « Installer des applications inconnues » pour cette source.
3. Touchez **Installer**, puis **Ouvrir**.

### Sur un ordinateur Windows (10 ou 11)

1. Lancez `PharmaGest-Installation-x.y.z.exe`.
2. Suivez l'assistant : cochez « Créer un raccourci sur le bureau ». Les droits administrateur ne sont pas nécessaires.
3. Ouvrez PharmaGest depuis le bureau ou le menu Démarrer.

> Vos données sont dans le dossier **Documents** (`pharmagest.sqlite`). La désinstallation ne les efface pas.

### Premier lancement

1. Écran **Bienvenue dans PharmaGest** : saisissez le nom de la pharmacie, votre nom et un **code PIN** (4 à 6 chiffres). Vous êtes le **propriétaire**.
2. Touchez **Créer mon compte**.
3. Allez dans **Paramètres** :
   - **Pharmacie** : adresse et téléphone, imprimés en haut des reçus ;
   - **Imprimante de reçus** : choisissez l'imprimante Bluetooth ou USB, puis faites un essai ;
   - **Employés** : créez un compte (nom et PIN) pour chaque vendeur ou caissier.

> Déjà client ? Sur l'écran de bienvenue, choisissez **Restaurer une sauvegarde** pour retrouver vos données sur un nouvel appareil.

---

## 2. Première vente

1. Sur l'accueil, touchez le grand bouton **Nouvelle vente**.
2. Le premier jour, PharmaGest demande le **taux du jour** (1 $ = … FC). Saisissez-le une fois : il sert toute la journée.
3. Dans le champ de recherche, tapez le début du nom du médicament (ou scannez le code-barres), puis **Entrée**.
4. Touchez le produit pour l'ajouter au panier. Choisissez **boîte**, **plaquette** ou **détail**, et la quantité.
   - Les lots qui expirent le plus tôt sont vendus en premier, automatiquement.
   - Un lot périmé ne peut pas être vendu.
5. Touchez **Encaisser**. Le total s'affiche en dollars et en francs.
6. Choisissez le mode de paiement : **Espèces**, **M-Pesa**, **Orange Money**, **Airtel Money** ou **Crédit**.
   - Espèces : saisissez le montant reçu pour voir la monnaie à rendre.
   - Mobile Money : recopiez la référence du SMS de confirmation.
   - Crédit : choisissez le client. Sa dette apparaît dans **Dettes**.
7. Touchez **Valider la vente**. Imprimez le reçu si besoin, puis **Nouvelle vente**.

> **Version gratuite** : 30 ventes par mois. Le compteur s'affiche sur l'accueil et dans la caisse. Pour vendre sans limite, le propriétaire va dans **Paramètres › Licence**, saisit la clé reçue à l'achat (`PHG-XXXX-XXXX-XXXX`) et touche **Activer la licence**. Il faut internet une seule fois.

---

## 3. Enregistrer un achat (réception de marchandise)

1. Menu **Achats** › **Nouvel achat**.
2. Choisissez le **fournisseur** (ou créez-le).
3. Pour chaque produit reçu, touchez **Ajouter une ligne** :
   - le produit (tapez son nom ; s'il n'existe pas, PharmaGest propose de le créer) ;
   - le nombre de boîtes ou d'unités ;
   - le **numéro de lot** et la **date d'expiration** (sur la boîte) ;
   - le prix d'achat.
4. Vérifiez le total, ajoutez si vous voulez le numéro de facture en commentaire.
5. Touchez **Valider l'achat**. Le stock augmente aussitôt. Chaque ligne devient un lot suivi pour la péremption.

> Les produits qui expirent bientôt et ceux en stock bas apparaissent dans **Alertes** et sur l'accueil. Les seuils se règlent dans **Paramètres › Seuils d'alerte**.

---

## 4. Clôture de caisse (fin de journée ou fin de service)

1. Dans **Ventes**, touchez **Clôture de caisse**.
2. PharmaGest affiche ce que la caisse **doit** contenir depuis la dernière clôture, en dollars et en francs (espèces seulement ; le Mobile Money et le crédit sont détaillés à part).
3. Comptez l'argent du tiroir et saisissez l'**argent compté** en USD et en CDF.
4. L'**écart** s'affiche : 0 si tout est juste, en **rouge** s'il manque de l'argent, en **orange** s'il y en a trop.
5. Touchez **Clôturer la caisse**, puis confirmez. **La clôture est définitive.** Imprimez le ticket et rangez-le avec l'argent.

---

## 5. Sauvegarder (très important)

- **En ligne** (si votre version le permet) : **Paramètres › Synchronisation et sauvegarde**. Une fois le compte créé, tout est envoyé automatiquement dès qu'internet revient.
- **Manuelle** (propriétaire) : **Paramètres › Sauvegarde manuelle › Créer une sauvegarde**. Enregistrez le fichier `.pgsauv` sur une clé USB ou envoyez-le-vous. **Faites-le au moins une fois par semaine.**
- Pour restaurer : **Restaurer une sauvegarde**, choisissez le fichier, confirmez, puis **fermez et rouvrez PharmaGest**. Les ventes faites après la sauvegarde sont perdues, sauf si elles étaient déjà sur le serveur en ligne.

---

## En cas de problème

| Problème | Solution |
|---|---|
| PIN oublié (employé) | Le propriétaire ou le gérant le change dans **Paramètres › Employés**. |
| « Stock insuffisant » | Vérifiez le stock dans **Produits**. Un achat non enregistré ? Faites-le d'abord. |
| « Licence requise » | Les 30 ventes gratuites du mois sont faites : activez la licence. |
| Le reçu ne s'imprime pas | **Paramètres › Imprimante de reçus** : Bluetooth activé ? Imprimante allumée ? Faites un essai. |
| Le taux du jour est faux | **Paramètres › Taux du jour** : corrigez-le. Les ventes déjà faites gardent l'ancien taux. |
