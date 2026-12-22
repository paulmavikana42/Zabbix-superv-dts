# 6. Préparer linux-srv (services supervisés)

Machine : **linux-srv**, Ubuntu Server 24.04, adresse `10.1.50.20`.

Cette machine **n'a pas de Zabbix**. Elle sert de cible : Zabbix vérifie que trois services répondent (nginx, vsftpd, MariaDB) et interroge son SNMP.

> Ne confondez pas : Apache sert l'interface Zabbix sur zabbix-srv. nginx, vsftpd et MariaDB sur linux-srv ne sont que des services à surveiller.

## 6.1 SNMP (supervision de la machine)

```bash
sudo apt update
sudo apt install -y snmpd
sudo nano /etc/snmp/snmpd.conf
```

Remplacez le contenu par le fichier `vmware/linux-srv/snmpd.conf`, en remplaçant les placeholders :

- `<SNMP_COMMUNITY>` : la même communauté que celle utilisée dans Zabbix.
- `<LOCATION>`, `<CONTACT>` : vos valeurs.

Redémarrez :

```bash
sudo systemctl restart snmpd
sudo systemctl enable snmpd
```

Test depuis zabbix-srv (installez d'abord le client : `sudo apt install -y snmp`) :

```bash
snmpwalk -v2c -c <SNMP_COMMUNITY> 10.1.50.20 sysName
```

## 6.2 nginx (service web)

```bash
sudo apt install -y nginx
sudo systemctl enable --now nginx
```

Vérifiez : `curl -I http://127.0.0.1` doit répondre `200 OK`.

## 6.3 vsftpd (service FTP)

```bash
sudo apt install -y vsftpd
sudo nano /etc/vsftpd.conf
```

Dans le fichier, assurez-vous que :

```
listen=YES
listen_ipv6=NO
```

> Ne jamais avoir `listen=YES` et `listen_ipv6=YES` en même temps : dans ce lab, cette combinaison a empêché vsftpd de démarrer. Avec `listen_ipv6=NO`, vsftpd écoute en IPv4.

```bash
sudo systemctl restart vsftpd
sudo systemctl enable vsftpd
sudo ss -tlnp | grep :21
```

Le port 21 doit apparaître en écoute sur `0.0.0.0`.

## 6.4 MariaDB (base de données)

```bash
sudo apt install -y mariadb-server
sudo nano /etc/mysql/mariadb.conf.d/50-server.cnf
```

Modifiez la ligne :

```
bind-address = 0.0.0.0
```

```bash
sudo systemctl restart mariadb
sudo systemctl enable mariadb
sudo ss -tlnp | grep 3306
```

> Cette base sert uniquement à être surveillée : elle ne contient pas de données utiles. Créez un compte de test si vous voulez vérifier la connexion, mais ce n'est pas obligatoire pour la supervision.

## 6.5 Vérifications

- [ ] `curl -I http://127.0.0.1` répond `200 OK`.
- [ ] `ss -tlnp` montre les ports 21 et 3306 en écoute.
- [ ] Depuis zabbix-srv, `snmpwalk` répond (voir 6.1).

Passez à [`07-telegram.md`](07-telegram.md).
