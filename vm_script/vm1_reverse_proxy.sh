#!/bin/bash
# Настройка reverse-proxy (lb-mon)

set -e

echo "Развертывание Reverse-proxy + Prometheus"

sudo apt update
sudo apt install -y nginx prometheus prometheus-node-exporter

# Копирование конфига Nginx
sudo cp ~/project/configs/load_balancer.conf /etc/nginx/sites-available/
sudo ln -sf /etc/nginx/sites-available/load_balancer.conf /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl restart nginx


# Настройка Prometheus
sudo mkdir -p /etc/prometheus
sudo cp ~/project/configs/prometheus.yml /etc/prometheus/
sudo systemctl enable prometheus
sudo systemctl restart prometheus

#grafana
GRAFANA_DEB="/home/user/grafana/grafana_12.3.3_21957728731_linux_amd64-224190-c259b4.deb"

echo "Установка Grafana из локального .deb файла"
sudo apt install -y musl
sudo dpkg -i "$GRAFANA_DEB"
sudo apt-get install -f -y

echo "Запуск Grafana"
sudo systemctl daemon-reload
sudo systemctl enable grafana-server
sudo systemctl start grafana-server


echo "Reverse-proxy настроен"

# Установка Filebeat из .deb пакета
sudo dpkg -i /tmp/filebeat_8.17.1_amd64-224190-6bb8de.deb
sudo apt-get install -f -y

# Настройка Filebeat
sudo tee /etc/filebeat/filebeat.yml << 'EOF'
filebeat.inputs:
- type: filestream
  enabled: true
  paths:
    - /var/log/nginx/access.log
    - /var/log/nginx/error.log
  exclude_files: ['.gz$']

output.logstash:
  hosts: ["192.168.50.15:5400"]
EOF

sudo systemctl enable filebeat
sudo systemctl restart filebeat
