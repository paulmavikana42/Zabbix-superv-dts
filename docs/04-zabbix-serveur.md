# 4. Installer Zabbix serveur (zabbix-srv)

Machine : **zabbix-srv**, Ubuntu Server 24.04. Version : **Zabbix 7.0**, installée avec le dépôt officiel.

> Procédure officielle : https://www.zabbix.com/download (choisissez Zabbix 7.0 LTS, Ubuntu 24.04, Server + Frontend + Agent, MySQL/MariaDB). Les commandes ci-dessous suivent cette procédure.

## 4.1 Ajouter le dépôt Zabbix

```bash
wget https://repo.zabbix.com/zabbix/7.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_latest_7.0+ubuntu24.04_all.deb
sudo dpkg -i zabbix-release_latest_7.0+ubuntu24.04_all.deb
sudo apt update
```

## 4.2 Installer les composants

```bash
sudo apt install -y zabbix-server-mysql zabbix-frontend-php zabbix-apache-conf zabbix-sql-scripts zabbix-agent mariadb-server
```

## 4.3 Créer la base de données

```bash
sudo mysql
```

Dans l'invite MariaDB (remplacez `<DB_PASSWORD>` par votre mot de passe, et notez-le) :

```sql
CREATE DATABASE zabbix CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;
CREATE USER 'zabbix'@'localhost' IDENTIFIED BY '<DB_PASSWORD>';
GRANT ALL PRIVILEGES ON zabbix.* TO 'zabbix'@'localhost';
SET GLOBAL log_bin_trust_function_creators = 1;
QUIT;
```

## 4.4 Importer le schéma initial

```bash
zcat /usr/share/zabbix-sql-scripts/mysql/server.sql.gz | sudo mysql --default-character-set=utf8mb4 -uzabbix -p zabbix
```

Entrez `<DB_PASSWORD>` quand il est demandé. Puis désactivez le paramètre temporaire :

```bash
sudo mysql -e "SET GLOBAL log_bin_trust_function_creators = 0;"
```

## 4.5 Configurer le serveur

Éditez `/etc/zabbix/zabbix_server.conf` et renseignez :

```
DBPassword=<DB_PASSWORD>
```

Le fichier complet de référence est `vmware/zabbix-srv/zabbix_server.conf` de ce dépôt.

## 4.6 Fuseau horaire de l'interface

Éditez `/etc/zabbix/apache.conf` et remplacez le fuseau par le vôtre (exemple : Africa/Libreville) :

```
php_value date.timezone Africa/Libreville
```

## 4.7 Démarrer les services

```bash
sudo systemctl restart zabbix-server zabbix-agent apache2
sudo systemctl enable zabbix-server zabbix-agent apache2
sudo systemctl status zabbix-server
```

Le statut doit être `active (running)`.

## 4.8 Assistant web

Ouvrez `http://<IP-de-zabbix-srv>/zabbix` depuis votre navigateur (pour le lab : `http://10.1.50.10/zabbix` depuis une machine du réseau, ou `http://127.0.0.1/zabbix` depuis la VM).

- Suivez l'assistant : base MySQL, hôte `localhost`, port par défaut, utilisateur `zabbix`, mot de passe `<DB_PASSWORD>`.
- Nom du serveur : `zabbix-srv` (optionnel).
- Connexion : utilisateur **Admin**, mot de passe par défaut **zabbix**.

**Changez immédiatement le mot de passe Admin** : *User settings → Change password*.

## 4.9 Vérifications

- [ ] `systemctl status zabbix-server` : `active (running)`.
- [ ] La page de connexion s'affiche.
- [ ] Après connexion, *Administration → General* ne signale aucune erreur.

Passez à [`05-zabbix-proxy.md`](05-zabbix-proxy.md).
