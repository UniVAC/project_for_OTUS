#!/bin/bash
# Настройка MySQL Slave (db-slave)

set -e

echo "Настройка MySQL Slave"

# Установка MySQL
sudo apt update
sudo apt install -y mysql-server prometheus-node-exporter

# Копирование конфига
sudo cp ~/project/configs/slave.cnf /etc/mysql/mysql.conf.d/

# Перезапуск MySQL
sudo systemctl restart mysql

# Создание папки для бэкапов
sudo mkdir -p /backup/mysql
sudo chown mysql:mysql /backup/mysql

echo "MySQL Slave готов"
echo "Репликация будет настроена после получения данных с master"

sudo systemctl enable prometheus-node-exporter
sudo systemctl restart prometheus-node-exporter
