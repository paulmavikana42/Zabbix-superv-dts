# 7. Alertes Telegram

Objectif : recevoir sur Telegram un message quand un équipement ou un service tombe, des rappels tant que la panne n'est pas traitée, et un message de rétablissement.

## 7.1 Créer le bot avec BotFather

1. Ouvrez Telegram et recherchez **@BotFather** (compte officiel, avec une coche bleue).
2. Envoyez `/newbot`.
3. Donnez un **nom affiché** (exemple : `Zabbix-supervision`).
4. Donnez un **nom d'utilisateur** qui se termine par `bot` (exemple : `zabbix_supervision_bot`).
5. BotFather répond avec un **token** du type `123456789:ABCdef...`.

> **Le token est un mot de passe.** Ne le publiez jamais, ne le collez pas dans le README ou dans une capture partagée. Si vous l'avez exposé, envoyez `/revoke` à BotFather pour en générer un nouveau.

Notez-le dans votre `secrets.env` :

```
TELEGRAM_BOT_TOKEN=<votre token>
```

## 7.2 Créer un groupe et récupérer le chat_id

Pour recevoir les alertes dans un groupe (recommandé si plusieurs techniciens) :

1. Créez un groupe Telegram et ajoutez-y votre bot.
2. **Désactivez le mode privé du bot** : envoyez `/setprivacy` à @BotFather, choisissez votre bot, puis `Disable`. Sans cela, le bot ne voit que les commandes, et `getUpdates` n'affichera pas votre message.
3. Envoyez un message dans le groupe (par exemple « test »).
4. Ouvrez dans votre navigateur (remplacez le token) :

```
https://api.telegram.org/bot<TOKEN>/getUpdates
```

5. Repérez `"chat":{"id":-100...}`. Ce nombre négatif est le **chat_id** du groupe.

Pour un message privé, le chat_id est un nombre positif : envoyez un message au bot, puis utilisez `getUpdates` de la même façon.

Notez-le dans `secrets.env` :

```
TELEGRAM_CHAT_ID=<votre chat_id>
```

> Alternative : le bot `@myidbot` affiche le chat_id d'un groupe quand vous le lui demandez.

## 7.3 Configurer le média Telegram dans Zabbix

Dans l'interface Zabbix : *Alerts → Media types → Telegram*.

- Renseignez le **token** du bot.
- Cliquez sur *Test*, saisissez le **chat_id**, puis *Test*. Le message de test doit arriver dans le groupe.

## 7.4 Associer le média à l'utilisateur Admin

*Users → Admin → Media → Add* :

- Type : **Telegram**.
- Send to : le **chat_id**.
- Severity : cochez **High** et **Disaster**.
- When active : `1-7,00:00-24:00`.

## 7.5 Créer l'action d'alerte et d'escalade

*Alerts → Actions → Trigger actions → Create action* :

**Nom** : `Alerte Telegram équipements`

**Conditions** :
- `Trigger severity` **≥ High** (inclut High et Disaster).

**Opérations** :

| Étape | Destinataire | Média | Démarrage | Durée |
|---|---|---|---|---|
| 1 | Admin | Telegram | Immediately | Default |
| 2 à 5 | Admin | Telegram | 1 minute après | Default |

Le délai par défaut de l'étape est **60 secondes**. Les étapes 2 à 5 sont des rappels envoyés tant que la panne n'est pas prise en charge.

**Opérations de rétablissement** : ajoutez un message *Recovery* vers Admin, Telegram, pour recevoir la résolution.

> Laissez les champs *Subject* et *Message* des rappels **vides** : Zabbix utilise alors son message descriptif, qui indique précisément la panne. Un texte personnalisé trop générique (« un équipement est down ») masque le nom de l'hôte et le service concerné.

Détail complet de l'action : [`zabbix/actions-telegram.md`](../zabbix/actions-telegram.md).

## 7.6 Vérification

Arrêtez un service de test (par exemple `sudo systemctl stop nginx` sur linux-srv). Vous devez recevoir une alerte Telegram sous quelques minutes, puis un message de rétablissement après `sudo systemctl start nginx`.

Passez à [`08-hotes-et-services.md`](08-hotes-et-services.md).
