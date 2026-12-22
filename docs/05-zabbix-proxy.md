# 5. Installer le proxy Zabbix (zabbix-proxy)

Machine : **zabbix-proxy**, Ubuntu Server 24.04. Le proxy collecte les données du Site 2 et les envoie au serveur. Il garde une base locale : si le lien avec le serveur tombe, il conserve les données.

## 5.1 Dépôt et paquets

```bash
wget https://repo.zabbix.com/zabbix/7.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_latest_7.0+ubuntu24.04_all.deb
sudo dpkg -i zabbix-release_latest_7.0+ubuntu24.04_all.deb
sudo apt update
sudo apt install -y zabbix-proxy-mysql zabbix-sql-scripts zabbix-agent mariadb-server
```

## 5.2 Base de données du proxy

```bash
sudo mysql
```

```sql
CREATE DATABASE zabbix_proxy CHARACTER SET utf8mb4 COLLATE utf8mb4_bin;
CREATE USER 'zabbix'@'localhost' IDENTIFIED BY '<DB_PASSWORD>';
GRANT ALL PRIVILEGES ON zabbix_proxy.* TO 'zabbix'@'localhost';
SET GLOBAL log_bin_trust_function_creators = 1;
QUIT;
```

```bash
zcat /usr/share/zabbix-sql-scripts/mysql/proxy.sql.gz | sudo mysql --default-character-set=utf8mb4 -uzabbix -p zabbix_proxy
sudo mysql -e "SET GLOBAL log_bin_trust_function_creators = 0;"
```

## 5.3 Configurer le proxy

Éditez `/etc/zabbix/zabbix_proxy.conf` :

```
Server=10.1.50.10
Hostname=zabbix-proxy
DBName=zabbix_proxy
DBUser=zabbix
DBPassword=<DB_PASSWORD>
ProxyMemoryBufferSize=16M
```

- `Server` : l'IP que zabbix-srv utilise pour joindre le proxy sur le lien de collecte.
- `Hostname` : **doit être identique** au nom du proxy déclaré dans Zabbix (étape 5.4).

Fichier de référence : `vmware/zabbix-proxy/zabbix_proxy.conf`.

## 5.4 Déclarer le proxy dans Zabbix

Sur l'interface de zabbix-srv : *Administration → Proxies → Create proxy*.

- Nom : `zabbix-proxy` (identique à `Hostname`).
- Mode : **Active**.
- En mode actif, le champ d'adresse n'est pas utilisé : c'est le proxy qui initie la connexion vers le serveur (port 10051). Aucune adresse à saisir ici.

Enregistrez.

## 5.5 Démarrer

```bash
sudo systemctl restart zabbix-proxy zabbix-agent
sudo systemctl enable zabbix-proxy zabbix-agent
sudo systemctl status zabbix-proxy
```

Retournez dans *Administration → Proxies* : l'état doit passer à **En ligne** (*Online*) en quelques secondes ou minutes.

## 5.6 Le lien direct (secours)

Le proxy doit joindre le serveur par le lien direct (192.168.99.0/24) en plus de sa route principale. Le fichier netplan `vmware/zabbix-proxy/netplan.yaml` ajoute une route vers `10.1.50.10/32` via `192.168.99.1`.

Vérifiez :

```bash
ip route get 10.1.50.10
ping -c 3 192.168.99.1
```

La route doit passer par `ens38` (lien direct) pour l'IP du serveur.

## 5.7 Vérifications

- [ ] `systemctl status zabbix-proxy` : `active (running)`.
- [ ] Le proxy est **En ligne** dans Zabbix.
- [ ] `ip route get 10.1.50.10` indique `dev ens38`.

Passez à [`06-linux-srv.md`](06-linux-srv.md).
