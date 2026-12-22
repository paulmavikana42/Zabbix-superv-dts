# 8. Ajouter les hôtes et les services dans Zabbix

## 8.1 Équipements réseau (routeurs et switchs)

Pour chaque équipement (Site1-R1, Site1-SW1, Site2-R2, Site2-SW2) : *Data collection → Hosts → Create host*.

- Nom : celui du tableau du mémoire (Site1-R1, etc.).
- Groupe : `Network devices` (ou un groupe de votre choix).
- Interface : **SNMP**, IP de l'équipement, port **161**.
- Version : **SNMPv2**, community : votre `<SNMP_COMMUNITY>`.
- Template : **Presentation_SNMP** (ICMP, perte, latence, disponibilité SNMP).
- **Monitored by** : *Server* pour Site1-R1, Site1-SW1 et Site2-R2 ; *Proxy zabbix-proxy* pour Site2-SW2.

> Site2-R2 est supervisé par le serveur, car le routeur reste joignable même si le switch du Site 2 tombe. Site2-SW2 est supervisé par le proxy, pour que le Site 2 soit collecté localement.

Le template `Presentation_SNMP` est dans `zabbix/templates/zbx_export_templates.yaml`. Importez-le avec [`10-import-template.md`](10-import-template.md). Il ne contient que ce template : les services de linux-srv (8.2) et l'action Telegram ([`07-telegram.md`](07-telegram.md)) ne sont pas inclus.

> Sévérité : le template exporté règle « Unavailable by ICMP ping » sur **High**. Le mémoire annonce **Désastre**. Si vous voulez Désastre, changez la sévérité de ce déclencheur. L'action Telegram (≥ High) couvre les deux cas.

## 8.2 linux-srv

- Nom : `linux-srv`.
- Interface : **SNMP**, IP `10.1.50.20`, port 161, SNMPv2, même community.
- Template : **Linux by SNMP** (charge CPU, RAM, disponibilité).
- Monitored by : *Server*.

### Services à surveiller (simple checks)

Ajoutez trois éléments sur l'hôte linux-srv (*Items → Create item*), type **Simple check** :

| Nom | Clé | Intervalle |
|---|---|---|
| Service HTTP | `net.tcp.service[http,10.1.50.20,80]` | 1m |
| Service FTP | `net.tcp.service[ftp,10.1.50.20,21]` | 1m |
| Service MariaDB | `net.tcp.service[tcp,10.1.50.20,3306]` | 1m |

Valeur : **1** = service joignable, **0** = service ne répond pas.

Puis un déclencheur par service, sévérité **High**, expression :

```
last(/linux-srv/net.tcp.service[http,10.1.50.20,80])=0
last(/linux-srv/net.tcp.service[ftp,10.1.50.20,21])=0
last(/linux-srv/net.tcp.service[tcp,10.1.50.20,3306])=0
```

> Important : la clé de l'élément et l'expression du déclencheur doivent être **identiques**. Une différence provoque l'erreur « Clé d'élément incorrecte ».

## 8.3 zabbix-proxy (déclencheur de proxy)

Sur l'hôte **Zabbix server**, ajoutez un élément interne `zabbix[proxy,zabbix-proxy,lastaccess]` et un déclencheur :

```
now()-last(/Zabbix server/zabbix[proxy,zabbix-proxy,lastaccess])>120
```

Nom : *Proxy zabbix-proxy injoignable*, sévérité **High**.

## 8.4 Vérification

Dans *Monitoring → Hosts* : chaque hôte doit être disponible. Dans *Monitoring → Problems* : aucun problème ne doit être ouvert au repos.

Passez à [`09-tests.md`](09-tests.md).
