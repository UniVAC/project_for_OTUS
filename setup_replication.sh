#!/bin/bash
# Аварийное восстановление MySQL master/slave из бэкапа
# Бэкап уже лежит на master и slave в /tmp/mysql_backup/

set -e

MASTER="192.168.50.13"
SLAVE="192.168.50.14"

echo "=== АВАРИЙНОЕ ВОССТАНОВЛЕНИЕ ==="

# 1. Распаковать и восстановить на master
echo "Восстановление на master..."
ssh user@$MASTER "
    cd /tmp/mysql_backup && 
    BACKUP=\$(ls backup_*.tar.gz | head -1) &&
    tar -xzf \$BACKUP && 
    FOLDER=\$(ls -d *202* | head -1) &&
    sudo mysql -e 'CREATE DATABASE IF NOT EXISTS webapp;' && 
    gunzip -c \$FOLDER/*.sql.gz | sudo mysql webapp
"

# 2. Распаковать и восстановить на slave
echo "Восстановление на slave..."
ssh user@$SLAVE "
    cd /tmp/mysql_backup && 
    BACKUP=\$(ls backup_*.tar.gz | head -1) &&
    tar -xzf \$BACKUP && 
    FOLDER=\$(ls -d *202* | head -1) &&
    sudo mysql -e 'CREATE DATABASE IF NOT EXISTS webapp;' && 
    gunzip -c \$FOLDER/*.sql.gz | sudo mysql webapp
"

# 3. Получить актуальную позицию с master
echo "Получение актуальной позиции с master..."
MASTER_STATUS=$(ssh user@$MASTER "sudo mysql -e 'SHOW MASTER STATUS\G'")
LOG_FILE=$(echo "$MASTER_STATUS" | grep "File:" | awk '{print $2}')
LOG_POS=$(echo "$MASTER_STATUS" | grep "Position:" | awk '{print $2}')

echo "   Master log file: $LOG_FILE"
echo "   Master log pos: $LOG_POS"

# 4. Настроить репликацию
echo "Настройка репликации..."
ssh user@$SLAVE "sudo mysql -e '
STOP SLAVE;
CHANGE MASTER TO
    MASTER_HOST = \"$MASTER\",
    MASTER_USER = \"replicator\",
    MASTER_PASSWORD = \"ReplPass123!\",
    MASTER_LOG_FILE = \"$LOG_FILE\",
    MASTER_LOG_POS = $LOG_POS,
    GET_MASTER_PUBLIC_KEY = 1;
START SLAVE;
'"

# 5. Проверка
echo ""
echo "=== СТАТУС РЕПЛИКАЦИИ ==="
ssh user@$SLAVE "sudo mysql -e 'SHOW SLAVE STATUS\G'" | grep -E "Slave_IO_Running|Slave_SQL_Running"

echo ""
echo "=== ДАННЫЕ НА SLAVE ==="
ssh user@$SLAVE "sudo mysql -e 'SELECT * FROM webapp.demo_data;'"

echo ""
echo "ВОССТАНОВЛЕНИЕ ЗАВЕРШЕНО"
