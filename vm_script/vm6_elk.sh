#!/bin/bash
# Настройка ELK Stack (Elasticsearch, Logstash, Kibana, Filebeat)
# Запуск на ВМ elk (192.168.50.15)

set -e

echo "=== УСТАНОВКА ELK STACK ==="

# Установка Java
sudo apt update
sudo apt install -y openjdk-17-jre-headless prometheus-node-exporter

# Установка Elasticsearch
sudo dpkg -i /tmp/elasticsearch_8.17.1_amd64-224190-a8d54b.deb

# Настройка лимитов памяти для ES
echo "Настройка лимитов памяти для Elasticsearch..."
sudo tee /etc/elasticsearch/jvm.options.d/jvm.options << 'EOF'
-Xms1g
-Xmx1g
EOF

# Конфигурация elasticsearch.yml
sudo tee /etc/elasticsearch/elasticsearch.yml << 'EOF'
path.data: /var/lib/elasticsearch
path.logs: /var/log/elasticsearch

xpack.security.enabled: false
xpack.security.enrollment.enabled: false

xpack.security.http.ssl:
  enabled: false

xpack.security.transport.ssl:
  enabled: false

cluster.initial_master_nodes: ["elk"]

http.host: 0.0.0.0
EOF

# Запуск Elasticsearch
sudo systemctl daemon-reload
sudo systemctl enable elasticsearch
sudo systemctl start elasticsearch

# Установка Kibana
sudo dpkg -i /tmp/kibana_8.17.1_amd64-224190-9c79ef.deb

# Конфигурация Kibana
sudo tee /etc/kibana/kibana.yml << 'EOF'
server.port: 5601
server.host: "0.0.0.0"
elasticsearch.hosts: ["http://localhost:9200"]
EOF

sudo systemctl daemon-reload
sudo systemctl enable kibana
sudo systemctl start kibana

# Установка Logstash
sudo dpkg -i /tmp/logstash_8.17.1_amd64-224190-b63239.deb

# Конфигурация Logstash
sudo tee /etc/logstash/conf.d/logstash-nginx-es.conf << 'EOF'
input {
    beats {
        port => 5400
    }
}

filter {
  grok {
    match => [ "message" , "%{COMBINEDAPACHELOG}+%{GREEDYDATA:extra_fields}"]
    overwrite => [ "message" ]
  }
  mutate {
    convert => ["response", "integer"]
    convert => ["bytes", "integer"]
    convert => ["responsetime", "float"]
  }
  date {
    match => [ "timestamp" , "dd/MMM/YYYY:HH:mm:ss Z" ]
    remove_field => [ "timestamp" ]
  }
  useragent {
    source => "agent"
  }
}

output {
  elasticsearch {
    hosts => ["http://localhost:9200"]
    index => "weblogs-%{+YYYY.MM.dd}"
  }
  stdout { codec => rubydebug }
}
EOF

sudo systemctl enable logstash
sudo systemctl start logstash

# Установка Filebeat
sudo dpkg -i /tmp/filebeat_8.17.1_amd64-224190-6bb8de.deb

# Конфигурация Filebeat
sudo tee /etc/filebeat/filebeat.yml << 'EOF'
filebeat.inputs:
- type: filestream
  enabled: true
  paths:
    - /var/log/nginx/*.log
  exclude_files: ['.gz$']

output.logstash:
  hosts: ["localhost:5400"]
EOF

sudo systemctl daemon-reload
sudo systemctl enable filebeat
sudo systemctl start filebeat

# Запуск prometheus-node-exporter
sudo systemctl enable prometheus-node-exporter
sudo systemctl restart prometheus-node-exporter

# Проверка
echo "=== ПРОВЕРКА ==="
sleep 10

if curl -s http://localhost:9200 > /dev/null; then
    echo "Elasticsearch: OK"
else
    echo "Elasticsearch: ERROR"
    sudo journalctl -u elasticsearch -n 20 --no-pager
fi

if curl -s http://localhost:5601 > /dev/null 2>&1; then
    echo "Kibana: OK"
else
    echo "Kibana: ERROR"
fi

if curl -s http://localhost:9100/metrics > /dev/null 2>&1; then
    echo "Node Exporter: OK"
else
    echo "Node Exporter: ERROR"
fi

echo ""
echo "ELK Stack установлен"
echo "Kibana доступна по адресу: http://192.168.50.15:5601"
