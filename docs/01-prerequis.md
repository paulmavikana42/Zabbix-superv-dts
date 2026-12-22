# 1. Prérequis

Lisez cette page en entier avant de commencer. La plupart des blocages viennent d'une image ou d'un réseau mal préparés.

## 1.1 Matériel

- Un ordinateur avec **16 Go de RAM** minimum. Le lab fait tourner 3 machines virtuelles Ubuntu et plusieurs routeurs.
- La **virtualisation** activée dans le BIOS/UEFI (Intel VT-x ou AMD-V). Sans elle, VMware et GNS3 seront très lents, ou refuseront de démarrer les VM.
- Espace libre : estimation d'environ 60 Go, à confirmer selon votre installation.

## 1.2 Logiciels

| Logiciel | Pourquoi |
|---|---|
| GNS3 (2.2 ou plus) | simule les routeurs, switchs et postes |
| VMware Workstation Pro ou Player | fait tourner les serveurs Ubuntu |
| ISO Ubuntu Server 24.04 LTS | système des serveurs |
| Un client SSH (PowerShell, PuTTY, ou le terminal) | se connecter aux VM sans passer par la fenêtre VMware |

## 1.3 Images Cisco (à obtenir vous-même)

Ce dépôt **ne fournit pas** les images Cisco. Vous devez les obtenir légalement :

- **c2691** : routeur. Image IOS de la gamme c2691 (par exemple `c2691-adventerprisek9-mz.124-x.bin`).
- **iosvL2** : switch de niveau 2. Image IOSvL2 pour GNS3.

Dans GNS3 : *Edit → Preferences → Dynamips → IOS routers* pour le c2691, et *Edit → Preferences → QEMU → QEMU VMs* pour l'iosvL2.

> Astuce : l'iosvL2 ne sauvegarde pas toujours sa configuration au redémarrage avec certaines images. Testez-le avant : configurez un switch, lancez `write memory`, arrêtez le nœud, relancez-le, puis vérifiez avec `show running-config`. Si la configuration disparaît, changez d'image mais le mieux reste de garder une copie des configs operationnelles pour les mettre au démarrage de l'équipement.

## 1.4 Réseau de VMware

Deux réseaux sont nécessaires :

1. **NAT (VMnet8)** : pour que les VM accèdent à Internet et à Telegram. C'est la carte `ens33` de zabbix-srv.
2. **Host-only personnalisé** : le **lien direct** entre zabbix-srv et zabbix-proxy, en 192.168.99.0/24, sans DHCP.

Créez le second réseau : *Edit → Virtual Network Editor → Add Network* → choisissez un VMnet libre (par exemple VMnet10), type **Host-only**, décochez **Use local DHCP service**, et définissez le sous-réseau `192.168.99.0`, masque `255.255.255.0`.

Vérifiez ensuite que chaque carte réseau de vos VM est bien **Connected** dans *VM settings → Network Adapter* (case cochée). **Une carte non cochée reste en `NO-CARRIER` et le lien direct ne fonctionne pas.**

## 1.5 Vérification avant de continuer

- [ ] GNS3 démarre et un routeur c2691 peut être ajouté.
- [ ] Un iosvL2 garde sa configuration après redémarrage.
- [ ] VMware crée une VM Ubuntu Server 24.04 et elle démarre.
- [ ] Le réseau host-only 192.168.99.0/24 existe, sans DHCP.

Passez à [`02-lab-gns3.md`](02-lab-gns3.md) une fois ces cases cochées.
