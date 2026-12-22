# 9. Tests de validation

Chaque test suit le même protocole :

1. **Provoquer** la panne.
2. **Mesurer** le délai de détection dans Zabbix.
3. **Vérifier** la notification Telegram.
4. **Rétablir** le service.
5. **Vérifier** le message de rétablissement.

## 9.1 Tableau des tests

| Test | Panne provoquée | Méthode | Résultat attendu | Délai attendu |
|---|---|---|---|---|
| T1 | Arrêt du routeur Site1-R1 | Stop du nœud dans GNS3 | Alerte « Unavailable by ICMP ping » pour Site1-R1. Site2-R2 passe aussi en problème, car ses traps remontent par R1 | ~3 min |
| T2 | Coupure du switch Site2-SW2 | Stop du nœud, ou coupure du lien SW2 ↔ proxy | Alerte pour Site2-SW2. Le proxy reste **En ligne** via le lien direct | ~3 min |
| T3 | Arrêt de zabbix-proxy | `sudo systemctl stop zabbix-proxy` sur zabbix-proxy | Alerte « Proxy zabbix-proxy injoignable » et suspension des données de Site2-SW2 | ~2 min |
| T4 | Arrêt de nginx (service web) | `sudo systemctl stop nginx` sur linux-srv | Alerte Telegram « Service HTTP indisponible » | ~1 min |
| T5 | Arrêt de vsftpd (FTP) | `sudo systemctl stop vsftpd` sur linux-srv | Alerte Telegram « Service FTP indisponible » | ~1 min |
| T6 | Arrêt de MariaDB | `sudo systemctl stop mariadb` sur linux-srv | Alerte Telegram « Service MariaDB indisponible » | ~1 min |

Après chaque test, rétablissez la panne (`start` au lieu de `stop`, ou redémarrez le nœud). Le message de rétablissement doit arriver sur Telegram, avec le nom du problème et la durée de l'incident.

## 9.2 Lecture des résultats

- **Monitoring → Problems** : la panne apparaît pendant toute sa durée.
- **Monitoring → Latest data** : l'historique montre la chute puis le retour.
- **Telegram** : une alerte à la détection, des rappels chaque minute tant que le problème est ouvert, puis le message de résolution.

## 9.3 Pourquoi ces tests

- **T1 et T2** montrent la détection des équipements réseau.
- **T2 et T3** montrent le rôle du proxy et du lien direct de secours.
- **T4 à T6** montrent la supervision des services applicatifs, distincts du système.

## 9.4 Comportement normal qui peut prêter à confusion

Quand R1 tombe, R2 disparaît aussi de la supervision : c'est le comportement attendu, car R2 remonte ses traps à travers R1. Ce n'est pas une anomalie, c'est une dépendance de topologie.
