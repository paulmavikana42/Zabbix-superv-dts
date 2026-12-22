# Action : Alerte Telegram équipements

## Conditions
- Gravité du déclencheur **≥ Haut** (inclut Haut et Désastre)

## Opérations
- Durée par défaut d'une étape : **60 s**

| Étape | Destinataire | Média | Démarrage | Durée |
|---|---|---|---|---|
| 1 | Admin (Zabbix Administrator) | Telegram | Immédiatement | Défaut |
| 2 à 5 | Admin (Zabbix Administrator) | Telegram | 1 minute | Défaut |

Les étapes 2 à 5 sont des rappels, envoyés tant que la panne n'est pas prise en charge.

## Opérations de rétablissement
- Message de rétablissement vers Admin, Telegram.

## Messages
Les champs Sujet et Message des rappels sont laissés vides : le message descriptif par défaut de Zabbix est utilisé, car il indique l'hôte et la panne exacte.

## Média Telegram
- Token : `<TELEGRAM_BOT_TOKEN>` (dans `secrets.env`, jamais dans le dépôt)
- Chat ID : `<TELEGRAM_CHAT_ID>`

Procédure complète : [`docs/07-telegram.md`](../docs/07-telegram.md).
