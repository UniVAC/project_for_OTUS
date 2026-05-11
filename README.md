## Автоматизированное развертывание отказоустойчивого веб-стенда с репликацией БД, мониторингом и централизованным логированием (OTUS)

Ниже будет описана архитектура стенда и шаги для его развертывания.

**Таблица соответствия:**

| 🖥️ ВМ | 📍 IP адрес | ⚙️ Роль |
|-------|-------------|---------|
| **lb-mon** | `192.168.50.10` | Reverse-proxy + Prometheus + Grafana |
| **web1** | `192.168.50.11` | Backend 1 (Apache) |
| **web2** | `192.168.50.12` | Backend 2 (Apache) |
| **db-master** | `192.168.50.13` | MySQL Master |
| **db-slave** | `192.168.50.14` | MySQL Slave + бэкапы |
| **elk** | `192.168.50.15` | ELK Stack |


**Схема стенда:**
![Схема стенда](docs/Stand2.png)

Перед тем как запустить скрипт необходимо раскинуть ssh-key с машины lb-mon по всем остальным, так как с нее будут запускаться все скрипты.

**Копирование SSH-ключей с lb-mon на все ВМ:**

```bash
# На lb-mon выполнить:
ssh-copy-id user@192.168.50.11
ssh-copy-id user@192.168.50.12
ssh-copy-id user@192.168.50.13
ssh-copy-id user@192.168.50.14
ssh-copy-id user@192.168.50.15
```


Так же на каждой машине сделать для пользователя получения root без пароля: 


```bash
echo "user ALL=(ALL) NOPASSWD:ALL" | sudo tee /etc/sudoers.d/user-nopasswd
sudo chmod 440 /etc/sudoers.d/user-nopasswd
```

Так же необходимо проверить что бы на всех машинах был установлен пакет ssh:
```bash
sudo apt update
sudo apt install -y ssh
```

Пакеты **grafana** и **filebeat** необходимо заранее положить на db-mon в каталоги:
<br>~/grafana/
<br>/tmp/(filebeat)

На db-master и db-slave необходимо пложить бэкап БД:
<br>/tmp/mysql_backup$(бэкап)

На elk необходимо так же заранее положить пакеты elasticsearch, filebeat, kibana, logstash в каталог:
<br>/tmp/


После чего можно клонировать.

Настройки каждой машины храняться в отдельном скрипте, все скрипты объединенны в один **deploy.sh**

**Полная готовность к запуску:**
```bash
chmod +x deploy.sh setup_replication.sh
chmod +x vm_script/*.sh
```
Запуск:
```bash
./deploy.sh
```


## Проверка работы

| Сервис | URL |
|--------|-----|
| Веб-приложение | `http://192.168.50.10` |
| Prometheus | `http://192.168.50.10:9090` |
| Grafana | `http://192.168.50.10:3000` (логин: `admin` / пароль: `admin`) |
| Kibana | `http://192.168.50.15:5601` |