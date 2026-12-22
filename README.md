# Supervision réseau bi-sites avec Zabbix 7.0

Projet de fin d'études (thème 42, supervision réseau), INPTIC, Département Réseaux et Systèmes Numériques.

Ce dépôt permet de **reproduire** une infrastructure de supervision complète : deux sites réseau simulés sous GNS3, un serveur Zabbix, un proxy Zabbix sur le site distant, des services applicatifs supervisés, et des alertes Telegram avec escalade.

Il est écrit pour quelqu'un qui découvre le sujet : chaque étape explique **quoi faire**, **pourquoi**, et **comment vérifier**.

---

## 1. Ce que vous allez construire

```
  SITE 1 (VLAN 20, 30, 40, 50)                 SITE 2 (VLAN 10, 30, 40, 50)

  Site1-R1 ──── lien WAN (OSPF) ──── Site2-R2
     │                                  │
  Site1-SW1                          Site2-SW2
     ├── zabbix-srv   10.1.50.10          └── zabbix-proxy  10.2.50.10
     └── linux-srv    10.1.50.20

  Lien direct de secours (VMware host-only) : zabbix-srv 192.168.99.1 ↔ zabbix-proxy 192.168.99.2

  zabbix-srv ──► Telegram (alertes, rappels, rétablissement)
```

- **zabbix-srv** : serveur Zabbix 7.0 et interface web (Apache), base MariaDB.
- **zabbix-proxy** : proxy Zabbix du Site 2. Il collecte les données du Site 2 et les envoie au serveur. Il reste joignable si le réseau du Site 2 tombe, grâce au lien direct.
- **linux-srv** : serveur applicatif supervisé (nginx, vsftpd, MariaDB). Il n'a pas d'agent Zabbix : il est surveillé par SNMP et par des tests de service.
- **Routeurs et switchs Cisco** : supervisés en SNMP v2c.
- **Telegram** : reçoit les alertes, les rappels d'escalade et les messages de rétablissement.

---

## 2. Ce qu'il vous faut

| Élément | Détail |
|---|---|
| Machine | Estimation : 16 Go de RAM, virtualisation activée dans le BIOS. À confirmer sur votre machine. |
| GNS3 | version 2.2 ou plus |
| VMware Workstation (ou Player) | pour les machines Ubuntu |
| Images Cisco | **c2691** (routeurs) et **iosvL2** (switchs). Elles sont sous licence : vous devez les obtenir légalement, ce dépôt ne les fournit pas. |
| VPCS | inclus dans GNS3 (postes) |
| ISO Ubuntu Server 24.04 LTS | pour créer les machines virtuelles |
| Compte Telegram | pour créer le bot |

Détail complet : [`docs/01-prerequis.md`](docs/01-prerequis.md).

---

## 3. Ordre de déploiement

Suivez les étapes **dans cet ordre**. Chaque étape a une vérification : ne passez pas à la suivante tant qu'elle n'est pas validée.

| # | Étape | Guide |
|---|---|---|
| 1 | Préparer les prérequis | [`docs/01-prerequis.md`](docs/01-prerequis.md) |
| 2 | Construire le lab GNS3 (routeurs, switchs, postes) et charger les configs | [`docs/02-lab-gns3.md`](docs/02-lab-gns3.md) |
| 3 | Créer les machines virtuelles Ubuntu (templates VMware) | [`docs/03-vmware.md`](docs/03-vmware.md) |
| 4 | Installer Zabbix serveur sur zabbix-srv | [`docs/04-zabbix-serveur.md`](docs/04-zabbix-serveur.md) |
| 5 | Installer le proxy Zabbix sur zabbix-proxy | [`docs/05-zabbix-proxy.md`](docs/05-zabbix-proxy.md) |
| 6 | Préparer linux-srv (nginx, vsftpd, MariaDB, SNMP) | [`docs/06-linux-srv.md`](docs/06-linux-srv.md) |
| 7 | Créer le bot Telegram et configurer les alertes | [`docs/07-telegram.md`](docs/07-telegram.md) |
| 8 | Importer le template et ajouter les hôtes et services | [`docs/08-hotes-et-services.md`](docs/08-hotes-et-services.md) et [`docs/10-import-template.md`](docs/10-import-template.md) |
| 9 | Lancer les tests de validation | [`docs/09-tests.md`](docs/09-tests.md) |

Plan d'adressage complet : [`docs/adressage.md`](docs/adressage.md).

---

## 4. Organisation du dépôt

```
gns3/                       configs des routeurs et switchs (r1, r2, sw1, sw2)
vmware/
  zabbix-srv/               zabbix_server.conf, netplan
  zabbix-proxy/             zabbix_proxy.conf, netplan
  linux-srv/                netplan, snmpd.conf
zabbix/
  templates/                export YAML du template Presentation_SNMP
  actions-telegram.md       action d'alerte et escalade
  dashboard.md              tableau de bord (à compléter)
docs/                       guides pas à pas et plan d'adressage
scripts/
  import-template.sh        import du template via l'API (non testé)
secrets.example.env         modèle des valeurs sensibles
```

---

## 5. Règles de sécurité avant de reproduire

- **Ne jamais committer de mot de passe, de token ou de communauté SNMP réelle.** Les fichiers de ce dépôt contiennent des `<PLACEHOLDERS>` : remplacez-les par vos valeurs, localement, sans les publier.
- Copiez `secrets.example.env` en `secrets.env` et renseignez-le. Ce fichier est ignoré par Git.
- Dans le lab, la communauté SNMP `public` et le mot de passe `zabbix` par défaut sont des valeurs de test. Changez-les avant toute mise en production.

---

## 6. Vérifier que tout fonctionne

À la fin, vous devez voir dans Zabbix :

- les hôtes **Site1-R1**, **Site1-SW1**, **Site2-R2**, **Site2-SW2**, **zabbix-proxy**, **linux-srv** disponibles ;
- le proxy **zabbix-proxy** en état **En ligne** ;
- les trois éléments de service de linux-srv (HTTP, FTP, MariaDB) à la valeur **1**.

Puis lancez les six tests de [`docs/09-tests.md`](docs/09-tests.md). Chacun doit déclencher une alerte Telegram, puis un message de rétablissement.

---

## 7. Limites connues

- Les VPCS ne peuvent pas être supervisés : ils n'ont pas de service SNMP.
- SNMP v2c transmet la communauté en clair : c'est acceptable dans un lab isolé, pas en production. SNMP v3 est la bonne option pour un vrai réseau.
- Le lab est simulé : les délais de détection mesurés sont ceux de cet environnement.
- Le pool DHCP du VLAN 50 existe dans les configs, mais aucun client DHCP n'y est branché. En production, retirez-le.

---

## Auteur

MAVIKANA MAGANGA Paul Joktan Étudiant en DTS Réseaux et Télécommunications, INPTIC.
