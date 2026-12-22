# 2. Construire le lab GNS3

Objectif : avoir les routeurs, les switchs et les postes connectés comme sur le schéma du README, avec les configurations chargées.

## 2.1 Topologie à construire

| Nœud | Type | Image | Rôle |
|---|---|---|---|
| Site1-R1 | Routeur | c2691 | routage inter-VLAN, OSPF |
| Site2-R2 | Routeur | c2691 | routage inter-VLAN, OSPF |
| Site1-SW1 | Switch | iosvL2 | VLAN, trunk vers R1 |
| Site2-SW2 | Switch | iosvL2 | VLAN, trunk vers R2 |
| PC1 à PC4 (Site 1), PC5 à PC8 (Site 2) | VPCS | — | postes de test (DHCP) |

Les machines Ubuntu (zabbix-srv, zabbix-proxy, linux-srv) ne sont **pas** dans GNS3 : elles tournent dans VMware. Pour les relier au lab, il faut un pont :

1. Dans VMware, créez un réseau **VMnet** dédié au lab (type custom ou host-only, sans DHCP) pour chaque liaison VM ↔ switch.
2. Dans GNS3, ajoutez un nœud **Cloud** et choisissez l'interface hôte correspondant à ce VMnet.
3. Reliez le Cloud au port du switch :
   - zabbix-srv (`ens37`) → Site1-SW1 port **Gi1/0**
   - linux-srv (`ens33`) → Site1-SW1 port **Gi1/2**
   - zabbix-proxy (`ens37`) → Site2-SW2 port **Gi1/0**

Le détail des VM et de leurs cartes réseau est dans [`03-vmware.md`](03-vmware.md).

## 2.2 Câblage

Le câblage exact dépend de l'image. Pour éviter les erreurs :

1. Activez les étiquettes d'interface dans GNS3 (*bouton « Show/Hide interface labels »*).
2. Sur chaque switch, vérifiez le port utilisé avec `show interfaces status`.
3. Le trunk entre un routeur et son switch utilise le port `FastEthernet0/0` du routeur et `GigabitEthernet0/0` du switch (voir `gns3/r1.cfg` et `gns3/sw1.cfg`).

La correspondance complète des ports est dans [`adressage.md`](adressage.md), section 5. Si un port ne correspond pas, corrigez le câblage plutôt que la configuration.

## 2.3 Charger les configurations

Pour chaque routeur et switch :

1. Ouvrez la console du nœud (clic droit → *Console*).
2. Entrez en mode configuration et collez le contenu du fichier correspondant :

```
enable
configure terminal
```

Puis collez le contenu de `gns3/r1.cfg` (ou r2, sw1, sw2), ligne par ligne si la console tronque.

3. Sauvegardez :

```
end
write memory
```

4. Vérifiez :

```
show running-config
show startup-config
```

Les deux doivent contenir la même configuration.

> Les fichiers contiennent des placeholders `<SNMP_COMMUNITY>`, `<CONTACT>` et `<LOCATION>`. Remplacez-les **avant** de coller :
> - `<SNMP_COMMUNITY>` : votre communauté SNMP lecture seule (par exemple une valeur que vous choisissez, sans `public` en production).
> - `<CONTACT>` et `<LOCATION>` : votre nom et votre ville.

## 2.4 Vérifications

- [ ] Depuis Site1-R1, `ping 10.2.50.1` répond (passage par OSPF et le lien série).
- [ ] Depuis Site1-SW1, `show interfaces status` montre les ports connectés.
- [ ] Un poste VPCS sur VLAN 20 reçoit une adresse DHCP (voir le plan d'adressage).

## 2.5 Persistance

Le piège classique : un iosvL2 perd sa configuration à l'arrêt. Testez avant la démo :

```
write memory
```

Arrêtez le nœud dans GNS3, relancez-le, puis `show running-config`. Si la configuration est revenue, la persistance fonctionne sinon une copie des configs est à garder sous la main.

Passez ensuite à [`03-vmware.md`](03-vmware.md).
