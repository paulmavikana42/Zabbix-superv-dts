# 10. Importer le template Zabbix

Le template `Presentation_SNMP` est dans `zabbix/templates/zbx_export_templates.yaml`. Il sert à superviser les équipements réseau en ICMP et en SNMP.

## 10.1 Ce que le fichier contient (et ne contient pas)

**Contient :** le template `Presentation_SNMP`, ses éléments (ICMP, perte, latence, disponibilité SNMP, uptime, nom, contact, localisation), ses déclencheurs, ses macros de seuils, ses valuemaps.

**Ne contient pas :**
- les services de linux-srv (HTTP, FTP, MariaDB) : ils sont à créer sur l'hôte, voir [`08-hotes-et-services.md`](08-hotes-et-services.md) ;
- le template natif **Linux by SNMP** : il est déjà fourni par Zabbix, aucun import nécessaire ;
- l'action Telegram et le média : voir [`07-telegram.md`](07-telegram.md) ;
- le proxy, les hôtes, le tableau de bord.

## 10.2 Import depuis l'interface (méthode recommandée)

1. *Data collection → Templates → Import*.
2. Choisissez le fichier `zabbix/templates/zbx_export_templates.yaml`.
3. Dans les règles d'import, cochez :
   - **Template groups** : Create new ;
   - **Templates** : Create new et Update existing.
4. Cliquez sur *Import*. Un message de succès doit apparaître.
5. Vérifiez que le template **Presentation_SNMP** est dans la liste, dans le groupe *Templates/Network devices*.

## 10.3 Import par script (non testé)

Le script `scripts/import-template.sh` fait la même chose via l'API Zabbix. Il n'a pas encore été testé sur une instance propre : utilisez l'interface en premier.

Prérequis : `curl` et `jq` installés, `secrets.env` renseigné (identifiant et mot de passe Admin). Depuis zabbix-srv :

```bash
bash scripts/import-template.sh
```

Si la connexion échoue, le script affiche « Echec de connexion ». Vérifiez l'URL de l'API (`ZABBIX_API_URL`) et le mot de passe Admin.

## 10.4 Compatibilité

Le fichier est un export **Zabbix 7.0**. Ne l'importez pas dans une autre version : l'import peut échouer ou modifier des éléments.

# 10.5 Après l'import

Associez le template aux hôtes équipements (*Data collection → Hosts → hôte → Templates*), comme décrit dans [`08-hotes-et-services.md`](08-hotes-et-services.md).
