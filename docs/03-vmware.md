# 3. Créer les machines Ubuntu (VMware)

Vous allez créer **une** VM Ubuntu modèle, puis la cloner trois fois : zabbix-srv, zabbix-proxy et linux-srv.

## 3.1 Créer le modèle

1. *Create a New Virtual Machine* → Ubuntu Server 24.04 LTS.
2. Ressources conseillées : **2 vCPU, 2 Go de RAM, 20 Go de disque**.
3. Installez Ubuntu. Créez un utilisateur (par exemple `admin`) et notez le mot de passe.
4. Une fois installé, mettez à jour :

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y open-vm-tools openssh-server net-tools
```

5. Arrêtez la VM : `sudo poweroff`.

Ce modèle sert de base pour les trois serveurs.

## 3.2 Cloner

Pour chaque serveur : clic droit sur le modèle → *Manage → Clone* → *Create a full clone*. Donnez-lui un nom (zabbix-srv, zabbix-proxy, linux-srv).

## 3.3 Cartes réseau

Ajoutez des cartes selon le rôle :

| Machine      | Cartes (dans l'ordre)                                                                                                                 |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------- |
| zabbix-srv   | NAT (VMnet8) → `ens33` ; VMnet du site 1 (lab) → `ens37` ; host-only lien direct → `ens38` NAT pour remonter les alertes sur Telegram |
| zabbix-proxy | NAT → `ens33` ; lien vers SW2 (VMnet du Cloud GNS3) → `ens37` ; host-only lien direct → `ens38` ; NAT → `ens39`                       |
| linux-srv    | lien vers SW1 → `ens33` ; NAT → `ens39` un deuxième NAT mais absolument pas nécessaire                                                |

> Les noms `ensXX` peuvent changer. Après avoir ajouté une carte, vérifiez avec `ip a` et adaptez les fichiers netplan.

Pour chaque carte : *VM settings → Network Adapter* → cochez **Connected**. Une carte non connectée n'apparaît pas à l'OS, ou reste `NO-CARRIER`.

## 3.4 Adressage

Appliquez les adresses de [`docs/adressage.md`](adressage.md) avec les fichiers netplan du dossier `vmware/`.

Procédure sur chaque VM :

```bash
sudo nano /etc/netplan/50-cloud-init.yaml     # coller le fichier netplan correspondant
sudo netplan try                             # teste, revient en arrière après 120 s sans confirmation
sudo netplan apply                           # applique définitivement
ip a
```

> Utilisez `netplan try` d'abord : si la configuration coupe votre accès SSH, elle revient seule.

## 3.5 Vérifications

- [ ] `ip a` affiche les adresses prévues sur chaque interface.
- [ ] `ping 1.1.1.1` répond (Internet via NAT).
- [ ] Depuis zabbix-srv, `ping 192.168.99.2` répond (lien direct, une fois le proxy configuré).

Passez à [`04-zabbix-serveur.md`](04-zabbix-serveur.md).
