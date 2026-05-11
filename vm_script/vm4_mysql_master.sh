#!/bin/bash
# Настройка MySQL Master (db-master)

set -e

echo "астройка MySQL Master"

# Установка MySQL
sudo apt update
sudo apt install -y mysql-server-8.0 prometheus-node-exporter

# Копирование конфига
sudo cp ~/project/configs/master.cnf /etc/mysql/mysql.conf.d/

# Закоментировать bind-address
sudo sed -i 's/^bind-address/#bind-address/' /etc/mysql/mysql.conf.d/mysqld.cnf

# Перезапуск MySQL
sudo systemctl restart mysql

# Создание БД и пользователей
sudo mysql << 'SQL'

CREATE USER IF NOT EXISTS 'replicator'@'%' IDENTIFIED BY 'ReplPass123!';
GRANT REPLICATION SLAVE ON *.* TO 'replicator'@'%';

CREATE USER IF NOT EXISTS 'backup_user'@'%' IDENTIFIED BY 'BackupPass123!';
GRANT SELECT, LOCK TABLES, SHOW VIEW ON *.* TO 'backup_user'@'%';

FLUSH PRIVILEGES;
SQL

echo "MySQL Master настроен"

# Показать статус для настройки репликации
sudo mysql -e "SHOW MASTER STATUS\G" | grep -E "File|Position"

sudo systemctl enable prometheus-node-exporter
sudo systemctl restart prometheus-node-exporter
