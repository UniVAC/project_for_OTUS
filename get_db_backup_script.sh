#!/bin/bash
# Потабличный бэкап MySQL для webapp

DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="./mysql_backup"
DB_NAME="webapp"

MYSQL_CMD="mysql -u root"
MYSQLDUMP_CMD="mysqldump -u root"

# Создаём папку
mkdir -p $BACKUP_DIR/$DATE

# 1. Сохраняем позицию репликации
SLAVE_STATUS=$($MYSQL_CMD -e "SHOW SLAVE STATUS\G")
RELAY_MASTER_LOG_FILE=$(echo "$SLAVE_STATUS" | grep "Relay_Master_Log_File" | awk '{print $2}')
EXEC_MASTER_LOG_POS=$(echo "$SLAVE_STATUS" | grep "Exec_Master_Log_Pos" | awk '{print $2}')

echo "relay_master_log_file: $RELAY_MASTER_LOG_FILE" > $BACKUP_DIR/$DATE/replication_info.txt
echo "exec_master_log_pos: $EXEC_MASTER_LOG_POS" >> $BACKUP_DIR/$DATE/replication_info.txt

echo "Сохранена позиция репликации: $RELAY_MASTER_LOG_FILE : $EXEC_MASTER_LOG_POS"

# 2. Получаем список таблиц
TABLES=$($MYSQL_CMD -e "USE $DB_NAME; SHOW TABLES;" -s --skip-column-names)

if [ -z "$TABLES" ]; then
    echo "Нет таблиц в БД $DB_NAME"
    exit 1
fi

# 3. Бэкап каждой таблицы (с slave!)
for table in $TABLES; do
    $MYSQLDUMP_CMD \
        --add-drop-table \
        --add-locks \
        --create-options \
        --disable-keys \
        --extended-insert \
        --single-transaction \
        --quick \
        --set-charset \
        $DB_NAME $table \
    | gzip -1 > $BACKUP_DIR/$DATE/${table}.sql.gz
    
    echo "Бэкап таблицы: $table"
done

# 4. Создаём архив
cd $BACKUP_DIR
tar -czf backup_${DATE}.tar.gz $DATE/
rm -rf $DATE/

echo "Бэкап завершён: $BACKUP_DIR/backup_${DATE}.tar.gz"