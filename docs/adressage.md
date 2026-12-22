# Plan d'adressage

Ce plan reprend les configurations réelles du dossier `gns3/` et `vmware/`. Il correspond au tableau 5 et 6 du mémoire, corrigé pour les VLAN et les passerelles.

## 1. Segmentation VLAN

| VLAN | Nom | Site 1 | Site 2 |
|---|---|---|---|
| 10 | Stagiaire | — | 10.2.10.0/24 |
| 20 | Employé | 10.1.20.0/24 | — |
| 30 | Direction | 10.1.30.0/24 | 10.2.30.0/24 |
| 40 | Informatique | 10.1.40.0/24 | 10.2.40.0/24 |
| 50 | Server | 10.1.50.0/24 | 10.2.50.0/24 |

Les pools DHCP sont définis dans les configs des routeurs, y compris pour le VLAN 50 (10.1.50.0/24 et 10.2.50.0/24). Les adresses 1 à 10 de chaque sous-réseau sont exclues du pool. Les serveurs ont une adresse fixe (10.1.50.20 notamment, située dans la plage du pool) : aucun client DHCP n'est branché sur le VLAN 50, donc il n'y a pas de conflit dans le lab. En production, retirez ce pool sur le VLAN serveurs.

## 2. Routeurs (router-on-a-stick)

| Équipement | Interface | VLAN | Adresse | Rôle |
|---|---|---|---|---|
| Site1-R1 | S1/0 | — | 10.0.12.1/30 | lien WAN vers Site2-R2 |
| Site1-R1 | F0/0.20 | 20 | 10.1.20.1/24 | passerelle Employé |
| Site1-R1 | F0/0.30 | 30 | 10.1.30.1/24 | passerelle Direction |
| Site1-R1 | F0/0.40 | 40 | 10.1.40.1/24 | passerelle Informatique |
| Site1-R1 | F0/0.50 | 50 | 10.1.50.1/24 | passerelle Server |
| Site2-R2 | S1/0 | — | 10.0.12.2/30 | lien WAN vers Site1-R1 |
| Site2-R2 | F0/0.10 | 10 | 10.2.10.1/24 | passerelle Stagiaire |
| Site2-R2 | F0/0.30 | 30 | 10.2.30.1/24 | passerelle Direction |
| Site2-R2 | F0/0.40 | 40 | 10.2.40.1/24 | passerelle Informatique |
| Site2-R2 | F0/0.50 | 50 | 10.2.50.1/24 | passerelle Server |

Le routage entre les deux sites utilise OSPF, une seule zone (area 0).

## 3. Switchs

| Équipement | Interface | VLAN | Adresse | Rôle |
|---|---|---|---|---|
| Site1-SW1 | Vlan50 (management) | 50 | 10.1.50.2/24 | gestion, passerelle par défaut 10.1.50.1 |
| Site1-SW1 | Gi0/0 | trunk | — | vers Site1-R1, VLAN 20, 30, 40, 50 |
| Site2-SW2 | Vlan50 (management) | 50 | 10.2.50.2/24 | gestion, passerelle par défaut 10.2.50.1 |
| Site2-SW2 | Gi0/0 | trunk | — | vers Site2-R2, VLAN 10, 30, 40, 50 |

## 4. Serveurs et postes

| Équipement | Site | Interface | VLAN | Adresse |
|---|---|---|---|---|
| zabbix-srv | 1 | ens37 | 50 | 10.1.50.10/24 |
| zabbix-srv | 1 | ens33 (NAT) | — | DHCP (Internet, Telegram) |
| zabbix-srv | 1 | ens38 (lien direct) | — | 192.168.99.1/24 |
| linux-srv | 1 | ens33 | 50 | 10.1.50.20/24 |
| zabbix-proxy | 2 | ens37 | 50 | 10.2.50.10/24 |
| zabbix-proxy | 2 | ens38 (lien direct) | — | 192.168.99.2/24 |
| PC1 | 1 | Gi0/3 de SW1 | 40 | DHCP |
| PC2, PC3 | 1 | Gi0/2, Gi0/1 de SW1 | 20 | DHCP |
| PC4 | 1 | Gi1/1 de SW1 | 30 | DHCP |
| PC5, PC6 | 2 | Gi0/2, Gi0/1 de SW2 | 10 | DHCP |
| PC7 | 2 | Gi0/3 de SW2 | 40 | DHCP |
| PC8 | 2 | Gi1/1 de SW2 | 30 | DHCP |

Les postes ne sont pas supervisés (VPCS, pas de SNMP).

## 5. Ports des switchs (correspondance)

Site1-SW1 :
- Gi0/0 : trunk vers Site1-R1
- Gi0/1 : PC3 (VLAN 20)
- Gi0/2 : PC2 (VLAN 20)
- Gi0/3 : PC1 (VLAN 40)
- Gi1/0 : zabbix-srv (VLAN 50)
- Gi1/1 : PC4 (VLAN 30)
- Gi1/2 : linux-srv (VLAN 50)

Site2-SW2 :
- Gi0/0 : trunk vers Site2-R2
- Gi0/1 : PC6 (VLAN 10)
- Gi0/2 : PC5 (VLAN 10)
- Gi0/3 : PC7 (VLAN 40)
- Gi1/0 : zabbix-proxy (VLAN 50)
- Gi1/1 : PC8 (VLAN 30)

## 6. Lien direct de secours

Réseau host-only VMware, 192.168.99.0/24, sans DHCP :

- zabbix-srv `192.168.99.1` ↔ zabbix-proxy `192.168.99.2`.
- Sur le proxy : `10.1.50.10/32 via 192.168.99.1` (dans `vmware/zabbix-proxy/netplan.yaml`).
- Sur le serveur : `10.2.50.10/32 via 192.168.99.2` (dans `vmware/zabbix-srv/netplan.yaml`).
