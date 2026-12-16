# Rapport d’audit de sécurité – VulnerableBank

**Projet :** Audit de sécurité d’un Smart Contract Ethereum  
**Contrat audité :** `VulnerableBank.sol`  
**Version de Solidity :** `^0.8.20`  
**Outils utilisés :** Slither, Hardhat, Ethers.js et Chai  
**Type d’audit :** Analyse statique et tests dynamiques  
**Statut :** Version vulnérable – avant correction

---

## 1. Résumé exécutif

L’objectif de cet audit est d’identifier, d’analyser et de démontrer les vulnérabilités présentes dans le smart contract `VulnerableBank`.

Le contrat a volontairement été développé avec plusieurs failles de sécurité afin de permettre l’étude de différents scénarios d’attaque sur la blockchain Ethereum.

L’audit repose sur deux approches complémentaires :

- **Analyse statique :** utilisation de Slither pour examiner le code source et détecter les problèmes de sécurité potentiels.
- **Analyse dynamique :** utilisation de Hardhat pour exécuter des tests et simuler des attaques contre le contrat.

Huit vulnérabilités ont été identifiées et exploitées avec succès dans un environnement de test.

Les résultats montrent que certaines failles peuvent entraîner le vol de fonds, la prise de contrôle du contrat, le blocage de certaines fonctionnalités ou un comportement financier incorrect.

**Résultat global : 8 attaques réussies sur 8 tests exécutés.**

Les niveaux de criticité présentés dans ce rapport sont des estimations pédagogiques pour ce projet et ne constituent pas une classification issue d'un audit professionnel certifié.

---

## 2. Périmètre de l'audit

### 2.1 Objectifs

Les principaux objectifs de cet audit sont :

- Identifier les vulnérabilités dans le smart contract.
- Comprendre les causes techniques de chaque vulnérabilité.
- Développer des contrats d'attaque permettant de reproduire les exploitations.
- Vérifier les résultats à l'aide de tests automatisés.
- Utiliser des outils d'analyse statique pour compléter l'examen manuel.
- Proposer des solutions permettant de corriger les vulnérabilités.

### 2.2 Éléments analysés

Le périmètre comprend :

- Le contrat principal `VulnerableBank.sol`.
- Les contrats auxiliaires utilisés pour les attaques.
- Les fichiers de tests situés dans le dossier `test/`.
- Les résultats de l'analyse statique effectuée avec Slither.

### 2.3 Environnement technique

| Composant | Technologie |
|---|---|
| Smart contracts | Solidity |
| Environnement de développement | Hardhat |
| Tests automatisés | Chai |
| Interaction avec les contrats | Ethers.js |
| Analyse statique | Slither |
| Blockchain de test | Réseau local Hardhat |
| Système d'exploitation | Windows 11 |

---

## 3. Méthodologie d'audit

L'audit a été réalisé en plusieurs étapes.

### Étape 1 : Analyse du code source

Examen du contrat `VulnerableBank` afin d'identifier les fonctions sensibles, notamment :

- `withdraw()`
- `emergencyWithdrawAll()`
- `setOwner()`
- `distributeBonus()`
- `relayPayout()`
- `buyTickets()`
- `playLottery()`
- `closeBank()`

### Étape 2 : Analyse statique avec Slither

Slither a été utilisé pour analyser le code source et identifier les problèmes potentiels liés à la sécurité.

L'outil a notamment détecté des appels externes non sécurisés, des problèmes de réentrance, l'utilisation de `tx.origin` et des appels externes dans des boucles.

### Étape 3 : Tests dynamiques avec Hardhat

Des tests automatisés ont été développés pour simuler les attaques.

Chaque test vérifie le comportement du contrat vulnérable et confirme si l'exploitation est possible.

### Étape 4 : Évaluation des risques

Chaque vulnérabilité a été évaluée selon son impact potentiel sur :

- La confidentialité, lorsqu'elle est concernée.
- L'intégrité des données et des opérations.
- La disponibilité du smart contract.
- La sécurité des fonds des utilisateurs.

---

# 4. Vulnérabilités identifiées

## 4.1 Vulnérabilité 1 – Réentrance (Reentrancy)

**Niveau de criticité estimé : CRITIQUE**

### Description

La vulnérabilité de réentrance se produit lorsqu'un smart contract effectue un transfert externe avant de mettre à jour son état interne.

Dans la fonction `withdraw()`, le contrat envoie d'abord les ETH à l'utilisateur, puis diminue son solde.

Un contrat malveillant peut exploiter cet ordre d'exécution en rappelant plusieurs fois la fonction `withdraw()` avant que le solde ne soit mis à jour.

### Code vulnérable

```solidity
function withdraw(uint256 amount) external {
    require(balances[msg.sender] >= amount, "Insufficient balance");

    (bool ok, ) = msg.sender.call{value: amount}("");
    require(ok, "Transfer failed");

    unchecked {
        balances[msg.sender] -= amount;
        totalDeposits -= amount;
    }
}
```

### Scénario d'attaque

1. L'attaquant déploie un contrat malveillant contenant une fonction `receive()`.
2. Il dépose des ETH dans le contrat `VulnerableBank`.
3. Il appelle la fonction `withdraw()`.
4. Lors de la réception des ETH, son contrat rappelle automatiquement `withdraw()`.
5. Cette opération se répète avant la mise à jour du solde.
6. L'attaquant retire davantage d'ETH que son dépôt initial.

### Résultat du test

Le test `reentrancy.test.js` a confirmé que l'attaque fonctionne.

- Dépôts initiaux dans la banque : 10 ETH.
- Dépôt de l'attaquant : 1 ETH.
- Solde final de la banque : 0 ETH.
- Solde obtenu par le contrat attaquant : 11 ETH.

**Conclusion :** la fonction permet à un attaquant de retirer les fonds appartenant aux autres utilisateurs.

### Recommandation

Appliquer le modèle Checks-Effects-Interactions : vérifier les conditions, mettre à jour l'état interne, puis effectuer le transfert externe.

Ajouter également une protection contre la réentrance, par exemple `ReentrancyGuard` d'OpenZeppelin.

---

## 4.2 Vulnérabilité 2 – Absence de contrôle d'accès (Missing Access Control)

**Niveau de criticité estimé : CRITIQUE**

### Description

La fonction `emergencyWithdrawAll()` permet de retirer la totalité des ETH présents dans le contrat.

Cependant, aucune vérification ne limite son utilisation au propriétaire du contrat.

N'importe quel utilisateur peut donc appeler cette fonction et transférer tous les fonds vers sa propre adresse.

### Code vulnérable

```solidity
function emergencyWithdrawAll() external {
    payable(msg.sender).transfer(address(this).balance);
}
```

### Scénario d'attaque

1. Un utilisateur malveillant se connecte au contrat.
2. Il appelle `emergencyWithdrawAll()`.
3. Le contrat lui transfère la totalité de son solde.
4. Les autres utilisateurs perdent leurs fonds.

### Résultat du test

Le test `access-control.test.js` a confirmé que l'attaque fonctionne.

- Solde initial de la banque : 10 ETH.
- Solde final de la banque : 0 ETH.
- L'attaquant récupère les 10 ETH.

**Conclusion :** l'absence de contrôle d'accès permet à n'importe quel utilisateur de vider le contrat.

### Recommandation

Ajouter une vérification d'autorisation :

```solidity
require(msg.sender == owner, "Not authorized");
```

Une alternative consiste à utiliser `Ownable` d'OpenZeppelin.

---

## 4.3 Vulnérabilité 3 – Utilisation de tx.origin

**Niveau de criticité estimé : ÉLEVÉE**

### Description

La variable globale `tx.origin` représente l'adresse qui a initié la transaction.

Son utilisation pour vérifier les autorisations est dangereuse, car un contrat malveillant peut servir d'intermédiaire entre le propriétaire et le contrat ciblé.

Dans ce cas, le propriétaire peut être trompé et déclencher une transaction qui permet indirectement à l'attaquant de modifier le propriétaire du contrat.

### Code vulnérable

```solidity
function setOwner(address newOwner) external {
    require(tx.origin == owner, "Not owner");
    owner = newOwner;
}
```

### Scénario d'attaque

1. L'attaquant déploie un contrat intermédiaire malveillant.
2. Le propriétaire interagit avec ce contrat.
3. Le contrat intermédiaire appelle `setOwner()` sur `VulnerableBank`.
4. La condition basée sur `tx.origin` est satisfaite, car l'origine de la transaction est le propriétaire.
5. Le propriétaire du contrat est remplacé par l'adresse de l'attaquant.

### Résultat du test

Le test `tx-origin.test.js` a confirmé que l'attaque fonctionne.

La propriété du contrat a été transférée de son propriétaire initial vers l'attaquant.

**Conclusion :** l'utilisation de `tx.origin` permet un contournement du contrôle d'accès dans ce scénario.

### Recommandation

Utiliser `msg.sender` pour vérifier l'identité de l'appelant direct :

```solidity
require(msg.sender == owner, "Not owner");
```

---

## 4.4 Vulnérabilité 4 – Déni de service (Denial of Service)

**Niveau de criticité estimé : ÉLEVÉE**

### Description

La fonction `distributeBonus()` utilise une boucle pour envoyer des ETH à tous les utilisateurs enregistrés dans le tableau `depositors`.

Deux problèmes sont présents :

- La boucle peut devenir très coûteuse en gas lorsque le nombre de déposants augmente.
- Si un seul destinataire refuse le transfert, la transaction entière échoue à cause de `require(ok)`.

Un utilisateur malveillant peut donc bloquer la distribution des bonus.

### Code vulnérable

```solidity
function distributeBonus() external payable {
    require(msg.sender == owner, "Not owner");

    uint256 share = msg.value / depositors.length;

    for (uint256 i = 0; i < depositors.length; i++) {
        (bool ok, ) = depositors[i].call{value: share}("");
        require(ok, "Payment failed");
    }
}
```

### Scénario d'attaque

1. Un attaquant déploie un contrat qui refuse de recevoir des ETH.
2. Il effectue un dépôt afin d'être ajouté au tableau `depositors`.
3. Le propriétaire appelle `distributeBonus()`.
4. La boucle atteint l'adresse malveillante.
5. Le transfert échoue.
6. La condition `require(ok)` provoque l'annulation de toute la transaction.

### Résultat du test

Le test `dos.test.js` a confirmé que la distribution peut être bloquée par un destinataire malveillant.

**Conclusion :** un seul utilisateur peut empêcher l'exécution complète de la distribution des bonus.

### Recommandation

Éviter les transferts automatiques vers tous les utilisateurs dans une seule transaction.

Mettre en place un mécanisme de retrait individuel (*Pull Payment*) : chaque utilisateur réclame son bonus indépendamment.

Il est également recommandé de limiter le traitement par lots pour éviter les boucles non bornées.

---

## 4.5 Vulnérabilité 5 – Gas Griefing et absence de vérification du résultat d'un appel

**Niveau de criticité estimé : ÉLEVÉE**

### Description

La fonction `relayPayout()` effectue un transfert vers une adresse externe après avoir remis son paiement en attente à zéro.

Cependant, elle ne vérifie pas le résultat de l'appel externe.

Si le destinataire consomme trop de gas ou si le transfert échoue, le paiement est perdu dans l'état du contrat alors que les ETH restent dans la banque.

### Code vulnérable

```solidity
function relayPayout(address to) external {
    uint256 amount = pendingPayouts[to];

    require(amount > 0, "Nothing to pay");

    pendingPayouts[to] = 0;

    to.call{value: amount}("");
}
```

### Scénario d'attaque

1. Le propriétaire programme un paiement pour une adresse.
2. Un destinataire malveillant utilise un contrat dont la fonction `receive()` consomme beaucoup de gas.
3. L'utilisateur appelle `relayPayout()`.
4. L'appel externe échoue en raison de la limite de gas.
5. Le résultat de l'appel n'étant pas vérifié, la fonction continue.
6. Le paiement en attente reste à zéro, alors que les ETH n'ont pas été transférés.

### Résultat du test

Le test `gas-griefing.test.js` a confirmé le problème.

- Paiement programmé : 1 ETH.
- L'appel externe échoue.
- Le montant de `pendingPayouts` est remis à zéro.
- Les ETH restent dans le contrat.

**Conclusion :** un paiement peut être perdu à la suite d'un appel externe échoué.

### Recommandation

Vérifier systématiquement le résultat des appels externes.

Il faut également concevoir le mécanisme de paiement de manière à ce qu'un échec ne fasse pas perdre le montant dû à l'utilisateur.

---

## 4.6 Vulnérabilité 6 – Débordement arithmétique (Integer Overflow)

**Niveau de criticité estimé : ÉLEVÉE**

### Description

La fonction `buyTickets()` calcule le prix total des tickets en multipliant le nombre de tickets par leur prix unitaire.

Cette multiplication est effectuée dans un bloc `unchecked`.

En Solidity, les opérations arithmétiques effectuées dans un bloc `unchecked` ne déclenchent pas automatiquement une exception en cas de débordement.

Une valeur très élevée de `count` peut donc provoquer un retour de la multiplication modulo \(2^{256}\).

L'attaquant peut ainsi acheter un nombre très important de tickets en payant un montant inférieur au prix mathématiquement attendu.

### Code vulnérable

```solidity
function buyTickets(uint256 count) external payable {
    uint256 total;

    unchecked {
        total = count * TICKET_PRICE;
    }

    require(msg.value >= total, "Not enough ETH");

    tickets[msg.sender] += count;
}
```

### Scénario d'attaque

1. L'attaquant calcule une valeur de `count` provoquant un débordement.
2. La multiplication retourne une valeur beaucoup plus faible que le résultat mathématique attendu.
3. L'attaquant envoie uniquement le montant correspondant au résultat débordé.
4. Le contrat accepte la transaction.
5. L'attaquant reçoit un nombre de tickets disproportionné par rapport au paiement.

### Résultat du test

Le test `overflow.test.js` a confirmé que l'attaque fonctionne.

Le montant calculé après débordement est :

**0,415992086870360064 ETH**

Cette valeur est nettement inférieure au prix mathématique correspondant au nombre de tickets demandé.

**Conclusion :** l'utilisation de `unchecked` permet de contourner le calcul normal du prix.

### Recommandation

Supprimer le bloc `unchecked` afin de bénéficier des vérifications arithmétiques intégrées à Solidity 0.8 et versions ultérieures.

Ajouter également des limites raisonnables sur le nombre de tickets achetés.

---

## 4.7 Vulnérabilité 7 – Génération aléatoire non sécurisée (Weak Randomness)

**Niveau de criticité estimé : ÉLEVÉE**

### Description

La fonction `playLottery()` utilise des variables de bloc pour générer un nombre supposé aléatoire :

- `block.timestamp`
- `block.prevrandao`
- `msg.sender`

Ces valeurs ne constituent pas une source de hasard cryptographiquement sûre pour une loterie.

Un attaquant capable d'anticiper ou d'exploiter les conditions du tirage peut rechercher une transaction qui lui permet de gagner.

Il ne faut toutefois pas considérer que chaque utilisateur peut contrôler librement `block.prevrandao` : le risque dépend du modèle de menace et des propriétés du réseau.

### Code vulnérable

```solidity
function playLottery() external payable {
    require(msg.value == 0.1 ether, "Entry is 0.1 ETH");

    uint256 rand = uint256(
        keccak256(
            abi.encodePacked(
                block.timestamp,
                block.prevrandao,
                msg.sender
            )
        )
    ) % 10;

    if (rand == 0) {
        payable(msg.sender).transfer(address(this).balance / 2);
    }
}
```

### Scénario d'attaque

1. L'attaquant déploie un contrat d'attaque.
2. Il calcule la même valeur de hachage que celle utilisée par la loterie.
3. Il vérifie si le résultat est égal à zéro.
4. Si le résultat n'est pas gagnant, il annule la transaction.
5. Il recommence jusqu'à obtenir une condition gagnante dans l'environnement de test.

### Résultat du test

Le test `weak-randomness.test.js` a confirmé que le scénario d'attaque fonctionne dans l'environnement Hardhat.

L'attaquant a réussi à obtenir un résultat gagnant en exploitant le mécanisme prévisible utilisé par le contrat.

**Conclusion :** les variables de bloc ne doivent pas être utilisées seules comme source de hasard pour une loterie impliquant des fonds.

### Recommandation

Utiliser une solution de génération aléatoire vérifiable et adaptée au réseau, par exemple Chainlink VRF.

---

## 4.8 Vulnérabilité 8 – Injection forcée d'ETH (Force-Feeding ETH)

**Niveau de criticité estimé : MOYENNE**

### Description

La fonction `closeBank()` vérifie que le solde réel du contrat est strictement égal à la variable `totalDeposits`.

Cependant, il est possible d'envoyer des ETH à un contrat sans passer par sa fonction `deposit()`.

Le mécanisme `selfdestruct` peut notamment être utilisé dans un scénario de force-feeding pour transférer des ETH vers une autre adresse.

Le solde réel du contrat augmente alors que la variable `totalDeposits` ne change pas.

La condition de fermeture devient donc fausse.

### Code vulnérable

```solidity
function closeBank() external {
    require(msg.sender == owner, "Not owner");

    require(
        address(this).balance == totalDeposits,
        "Unexpected funds"
    );

    closed = true;
}
```

### Scénario d'attaque

1. Un utilisateur déploie un contrat `ForceFeedAttacker` avec une petite quantité d'ETH.
2. Il appelle sa fonction `attack()`.
3. Le contrat utilise `selfdestruct` pour envoyer ses ETH à `VulnerableBank`.
4. Le solde réel de la banque augmente.
5. La variable `totalDeposits` reste inchangée.
6. Le propriétaire tente d'appeler `closeBank()`.
7. La vérification d'égalité échoue.

### Résultat du test

Le test `force-feed.test.js` a confirmé le problème.

- Dépôt initial : 5 ETH.
- ETH injecté de force : 1 wei.
- Solde réel : 5 ETH + 1 wei.
- `totalDeposits` : 5 ETH.
- La fonction `closeBank()` échoue.

**Conclusion :** le contrat ne peut plus être fermé à cause d'une différence entre le solde réel et le total des dépôts enregistrés.

### Recommandation

Ne pas utiliser le solde réel du contrat comme seule source de vérité pour vérifier l'intégrité des dépôts.

La logique métier doit tolérer la présence d'ETH non comptabilisés.

Il est également important de noter que, depuis l'introduction d'EIP-6780, le comportement de `selfdestruct` concernant la suppression du code du contrat a changé, mais le transfert d'ETH vers la cible reste possible.

---

# 5. Résultats de l'analyse statique avec Slither

## 5.1 Présentation

Slither est un outil d'analyse statique destiné aux smart contracts Solidity.

Il examine le code source sans avoir besoin d'exécuter les contrats sur une blockchain.

L'analyse du projet a donné le résultat suivant :

**11 contrats analysés – 102 détecteurs utilisés – 29 résultats signalés.**

Ces résultats comprennent des vulnérabilités potentielles, des avertissements et des recommandations d'amélioration.

## 5.2 Principales détections

| Détecteur Slither | Fonction concernée | Interprétation |
|---|---|---|
| `reentrancy-eth` | `withdraw()` | Appel externe avant mise à jour de l'état |
| `tx-origin` | `setOwner()` | Utilisation dangereuse de `tx.origin` |
| `unchecked-lowlevel` | `relayPayout()` | Résultat d'un appel externe ignoré |
| `calls-loop` | `distributeBonus()` | Appels externes dans une boucle |
| `weak-prng` | `playLottery()` | Génération aléatoire non sécurisée |
| `timestamp` | `playLottery()` | Utilisation de l'horodatage du bloc |
| `arbitrary-send-eth` | `emergencyWithdrawAll()` | Transfert d'ETH vers une adresse contrôlée par l'appelant |
| `incorrect-equality` | `closeBank()` | Vérification stricte d'égalité sur les soldes |
| `low-level-calls` | Plusieurs fonctions | Utilisation d'appels de bas niveau |
| `solc-version` | Configuration Solidity | Avertissement relatif à la version du compilateur |

## 5.3 Interprétation des résultats

Les résultats de Slither doivent être interprétés en fonction du contexte.

Certains détecteurs signalent des comportements qui ne sont pas nécessairement des vulnérabilités.

Par exemple :

- `arbitrary-send-eth` peut signaler un transfert légitime lorsque le destinataire est volontairement l'appelant.
- `incorrect-equality` peut signaler une comparaison stricte qui est pourtant nécessaire dans certaines conditions métier.
- `low-level-calls` signale une construction qui nécessite une vérification attentive, mais qui n'est pas toujours vulnérable.
- `calls-loop` signale un risque lié aux appels externes dans une boucle, notamment lorsque le nombre d'éléments peut augmenter.
- `weak-prng` confirme un problème potentiel dans l'utilisation des variables de bloc comme source d'aléatoire.

Il est également important de noter que Slither n'a pas signalé toutes les vulnérabilités du projet.

L'absence d'une détection automatique ne signifie donc pas que le code est sécurisé. L'analyse manuelle et les tests dynamiques restent indispensables.

---

# 6. Résultats des tests dynamiques avec Hardhat

Les tests dynamiques ont permis de vérifier les vulnérabilités en exécutant réellement les scénarios d'attaque sur le réseau local Hardhat.

| N° | Vulnérabilité | Fichier de test | Résultat |
|---|---|---|---|
| 1 | Réentrance | `reentrancy.test.js` | PASS |
| 2 | Absence de contrôle d'accès | `access-control.test.js` | PASS |
| 3 | Utilisation de `tx.origin` | `tx-origin.test.js` | PASS |
| 4 | Déni de service | `dos.test.js` | PASS |
| 5 | Gas Griefing | `gas-griefing.test.js` | PASS |
| 6 | Débordement arithmétique | `overflow.test.js` | PASS |
| 7 | Génération aléatoire non sécurisée | `weak-randomness.test.js` | PASS |
| 8 | Injection forcée d'ETH | `force-feed.test.js` | PASS |

**Résultat : 8 tests réussis sur 8.**

Dans ce contexte, `PASS` signifie que le test a correctement démontré le comportement vulnérable attendu. Cela ne signifie pas que le contrat est sécurisé.

---

# 7. Évaluation globale des risques

| Vulnérabilité | Criticité estimée | Impact principal |
|---|---|---|
| Réentrance | Critique | Vol de fonds |
| Absence de contrôle d'accès | Critique | Retrait non autorisé de tous les fonds |
| Utilisation de `tx.origin` | Élevée | Prise de contrôle du contrat |
| Déni de service | Élevée | Blocage de la distribution |
| Gas Griefing | Élevée | Perte d'un paiement en attente |
| Débordement arithmétique | Élevée | Calcul incorrect du prix |
| Génération aléatoire non sécurisée | Élevée | Manipulation du mécanisme de loterie |
| Injection forcée d'ETH | Moyenne | Blocage de la fermeture du contrat |

## 7.1 Risques prioritaires

Les deux vulnérabilités les plus critiques sont :

1. **La réentrance :** elle permet de retirer des fonds qui appartiennent aux autres utilisateurs.
2. **L'absence de contrôle d'accès :** elle permet à n'importe quel utilisateur de vider le contrat.

Ces deux problèmes doivent être corrigés en priorité.

Les vulnérabilités liées aux paiements, aux calculs et à la génération aléatoire doivent également être corrigées avant tout déploiement réel.

---

# 8. Recommandations générales

Pour améliorer la sécurité du smart contract, les mesures suivantes sont recommandées :

1. Appliquer le modèle Checks-Effects-Interactions pour les opérations financières.
2. Utiliser `ReentrancyGuard` pour protéger les fonctions sensibles.
3. Mettre en place un contrôle d'accès strict pour les fonctions administratives.
4. Remplacer `tx.origin` par `msg.sender` pour les vérifications d'autorisation.
5. Éviter les paiements automatiques à plusieurs destinataires dans une seule transaction.
6. Vérifier le résultat de chaque appel externe.
7. Éviter les opérations arithmétiques non vérifiées lorsque cela n'est pas nécessaire.
8. Utiliser une solution de génération aléatoire vérifiable.
9. Ne pas supposer que le solde réel du contrat est toujours égal au total des dépôts comptabilisés.
10. Effectuer de nouveaux tests après chaque correction.

---

# 9. Conclusion

L'audit de sécurité du contrat `VulnerableBank` a permis d'identifier huit vulnérabilités présentant différents niveaux de risque.

L'utilisation combinée de Slither et Hardhat a permis d'adopter deux approches complémentaires : l'analyse statique du code et la démonstration pratique des attaques.

Les huit scénarios d'attaque ont été reproduits avec succès dans l'environnement de test.

Les résultats démontrent l'importance de respecter les bonnes pratiques de développement des smart contracts, particulièrement en matière de gestion des fonds, de contrôle d'accès, d'appels externes et de génération aléatoire.

La prochaine étape du projet consiste à corriger progressivement les vulnérabilités, puis à exécuter de nouveaux tests afin de vérifier que les attaques ne sont plus possibles.

**État final de cette première phase : audit de la version vulnérable terminé.**

---