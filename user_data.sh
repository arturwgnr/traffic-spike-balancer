#!/bin/bash
# Atualiza o sistema e instala Python/Pip de forma silenciosa (-y)
yum update -y
yum install python3 python3-pip -y

# Instala o Flask e a biblioteca de requisições HTTP
pip3 install Flask requests

# Cria a pasta dedicada da aplicação
mkdir -p /opt/wizard_app
cd /opt/wizard_app

# Escreve o código da aplicação Flask que coleta os metadados da AWS
cat << 'EOF' > app.py
import requests
from flask import Flask

app = Flask(__name__)

def get_aws_metadata(path):
    try:
        # Etapa do Token do IMDSv2 (Obrigatório para segurança)
        token_url = "http://169.254.169"
        headers = {"X-aws-ec2-metadata-token-ttl-seconds": "21600"}
        token_response = requests.put(token_url, headers=headers, timeout=2)
        token = token_response.text

        # Etapa de coleta do dado usando o Token
        metadata_url = f"http://169.254.169{path}"
        metadata_headers = {"X-aws-ec2-metadata-token": token}
        data_response = requests.get(metadata_url, headers=metadata_headers, timeout=2)
        return data_response.text
    except Exception:
        return "Desconhecido"

@app.route('/')
def home():
    instance_id = get_aws_metadata("instance-id")
    az = get_aws_metadata("placement/availability-zone")
    return f"Wizard Server Ativo! | Instance ID: {instance_id} | Zona (AZ): {az}\n"

if __name__ == '__main__':
    # Roda na porta 80 aceitando conexões de qualquer origem
    app.run(host='0.0.0.0', port=80)
EOF

# Executa o Flask de forma assíncrona em segundo plano para não travar o boot da máquina
sudo nohup python3 app.py > /dev/null 2>&1 &