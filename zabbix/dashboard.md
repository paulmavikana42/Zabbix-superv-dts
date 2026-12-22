# Tableau de bord

Ici je vais aider ce qui veulent reproduire le dashboard adapté au projet cet à dire multisite avec les 2 routeurs et les 2 switchs, ainsi que la supervision du server applicatif et de ses services ainsi que des hotes problematiques en temps réel comme on peut le voir sur les captures si dessous

1ere ligne c'est notre équipement, premier nid c'est la disponibilité snmp (1.00 pour snmp disponible et 0 pour snmp indisponible),  deuxième nid perte ICMP, troisième nid latence de l'équipement
![Statistiques1](./assets/dashboard_stat1.png)

L'ordre d'affichage est le meme que pour stat site1. Un peu plus bas nous avons les métriques du server, l'horloge ainsi que l'etat du service FTP
![Statistiques2](./assets/dashboard_stat2.png)

Métriques des services HTTP et MariaDB et un tableau sur la disponibilité des hotes
![Dispo](./assets/dashboard_disponibilite.png)


Diagramme schématisant les stat qu'on avait plus haut 
![Diagram](./assets/dashboard_diagramme.png)

Les hotes qui ont un problème
![Problem](./assets/dashboard_hotes_problematiques.png)
# Widgets
Dans Zabbix va sur l'onglet tableau de bord ou dashboard si ton zabbix est en anglais.
Puis editer le tableau de bord.

Statistiques du site 1:
Intervalle de rafraichissement c'est à ta convenance, puis selectionne SW1 et R1 qui sont les équipements de notre site1, et comme élément supervisé on aura Disponibilité 

![Stat1conf](./assets/stat1.png)

La procédure est la meme pour le site2 mais avec les équipements SW2 et R2


Pour les métriques du server
![Server](./assets/server.png)


Pour les services ici l'exemple se base sur FTP mais la démarche est la meme pour HTTP et MariaDB
![ftp](./assets/ftp.png)


Pour les hotes problematiques en bas de page
![Statistiques](./assets/hote_problematique.png)

L'agencement des différentes est personnel et au choix