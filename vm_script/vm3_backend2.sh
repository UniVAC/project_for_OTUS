#!/bin/bash
# Настройка Backend 2 (web1)

set -e

echo "Настройка Backend 2"

sudo apt update
sudo apt install -y apache2 prometheus-node-exporter

# Создание папки для сайта
sudo mkdir -p /var/www/backend2

# Копирование конфига Apache
mkdir -p ~/project/configs/apache/
sudo cp ~/project/configs/backend2.conf /etc/apache2/sites-available/

# Отключение дефодтного сайта
sudo a2dissite 000-default.conf 2>/dev/null || true
sudo a2ensite backend2.conf

sudo systemctl reload apache2

# Создание HTML-страницы
echo "<h1>Hello from Backend 2</h1>" | sudo tee /var/www/backend2/index.html

# Запуск node exporter
sudo systemctl enable prometheus-node-exporter
sudo systemctl restart prometheus-node-exporter

echo "Backend 2 настроен"
