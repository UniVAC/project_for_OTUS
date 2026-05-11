#!/bin/bash
# Главный скрипт развертывания стенда

set -e
source ~/project/inventory.txt

echo "Начало установки"

# Запуск скриптов с каждой ВМ
# Настройка баланисировки и мониторинга
bash ~/project/vm_script/vm1_reverse_proxy.sh

# Настройка бэкенда 1
ssh $SSH_USER@$BACKEND1_IP "mkdir -p ~/project/configs/"
scp ~/project/configs/backend1.conf $SSH_USER@$BACKEND1_IP:~/project/configs/
ssh $SSH_USER@$BACKEND1_IP 'bash -s' < ~/project/vm_script/vm2_backend1.sh

# Настройка бэкенда 2
ssh $SSH_USER@$BACKEND2_IP "mkdir -p ~/project/configs/"
scp ~/project/configs/backend2.conf $SSH_USER@$BACKEND2_IP:~/project/configs/
ssh $SSH_USER@$BACKEND2_IP 'bash -s' < ~/project/vm_script/vm3_backend2.sh

# Настройка SQL master
ssh $SSH_USER@$MYSQL_MASTER_IP "mkdir -p ~/project/configs/"
scp ~/project/configs/master.cnf $SSH_USER@$MYSQL_MASTER_IP:~/project/configs/
ssh $SSH_USER@$MYSQL_MASTER_IP 'bash -s' < ~/project/vm_script/vm4_mysql_master.sh

# Настройка SQL slave
ssh $SSH_USER@$MYSQL_SLAVE_IP "mkdir -p ~/project/configs/"
scp ~/project/configs/slave.cnf $SSH_USER@$MYSQL_SLAVE_IP:~/project/configs/
ssh $SSH_USER@$MYSQL_SLAVE_IP 'bash -s' < ~/project/vm_script/vm5_mysql_slave.sh

#Настройка репликации
./setup_replication.sh

#Настройка ELK
ssh $SSH_USER@$ELK_IP 'bash -s' < ~/project/vm_script/vm6_elk.sh

echo "Установка завершена"
