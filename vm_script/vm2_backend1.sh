#!/bin/bash
# Настройка Backend 1 (web1)

set -e

echo "Настройка Backend 1"

sudo apt update
sudo apt install -y apache2 prometheus-node-exporter

# Создание папки для сайта
sudo mkdir -p /var/www/backend1

# Копирование конфига Apache
mkdir -p ~/project/configs/
sudo cp ~/project/configs/backend1.conf /etc/apache2/sites-available/

# Отключение дефодтного сайта
sudo a2dissite 000-default.conf 2>/dev/null || true
sudo a2ensite backend1.conf

sudo systemctl restart apache2

# Создание HTML-страницы
echo "<h1>Hello from Backend 1</h1>" | sudo tee /var/www/backend1/index.html

# Запуск node exporter
sudo systemctl enable prometheus-node-exporter
sudo systemctl restart prometheus-node-exporter

echo "Backend 1 настроен"
