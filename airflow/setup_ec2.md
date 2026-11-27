# Setup do Airflow na AWS EC2 (Docker)

## Infraestrutura
- Instância: <tipo, ex.: t2.medium> — Ubuntu <versão>
- Volume EBS: aumentado para **20 GB** (o padrão de 8 GB não comporta as imagens Docker do Airflow)
- Security Group: porta **22** (SSH) e **8080** (interface web do Airflow), liberadas apenas para o meu IP

## 1. Instalar o Docker
```bash
sudo apt-get update
sudo apt-get install ca-certificates curl gnupg lsb-release
sudo mkdir -m 0755 -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

## 2. Subir o Airflow
```bash
curl -LfO 'https://airflow.apache.org/docs/apache-airflow/stable/docker-compose.yaml'
mkdir -p ./dags ./logs ./plugins
echo -e "AIRFLOW_UID=$(id -u)" > .env
sudo docker compose up airflow-init
sudo docker compose up -d
```

## 3. Desativar as DAGs de exemplo
No `docker-compose.yaml`, alterar `AIRFLOW__CORE__LOAD_EXAMPLES` para `'false'` e reiniciar:
```bash
sudo docker compose stop
sudo docker compose up -d
sudo docker ps   # conferir se todos os containers estão "healthy"
```

## 4. Acessar a interface
`http://<Public IPv4 DNS da instância>:8080`

## 5. Connections criadas no Airflow
| Conn ID | Tipo | Uso |
|---|---|---|
| `<id_postgres>` | Postgres | Banco de origem (vendas) |
| `<id_snowflake>` | Snowflake | Data Warehouse de destino |

> Credenciais configuradas pela interface do Airflow (Admin → Connections), não versionadas.

## Observações
- O `docker-compose.yaml` oficial usa usuário/senha padrão `airflow/airflow`, adequado apenas para estudo.
- Instância parada após a conclusão do projeto para evitar custos.