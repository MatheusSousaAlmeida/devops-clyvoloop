#!/bin/bash

RESOURCE_GROUP="rg-clyvoloop"
LOCATION="canadacentral"
VM_NAME="vm-clyvoloop"
VM_SIZE="Standard_D2s_v3"
ADMIN_USER="azureuser"
ADMIN_PASSWORD="ClyvoLoop@2026"
IMAGE="Canonical:ubuntu-24_04-lts:server:latest"

echo "Criando Resource Group e VM..."

az group create \
  --name "$RESOURCE_GROUP" \
  --location "$LOCATION" \

echo "Grupo de Recursos criado."

az vm create \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --size "$VM_SIZE" \
  --image "$IMAGE" \
  --admin-username "$ADMIN_USER" \
  --authentication-type password \
  --admin-password "$ADMIN_PASSWORD" \
  --public-ip-sku Standard \

echo "Máquina Virtual criada."

NSG_NAME="${VM_NAME}NSG"

echo "Abrindo portas da VM..."

az network nsg rule create \
  --resource-group "$RESOURCE_GROUP" \
  --nsg-name "$NSG_NAME" \
  --name "Allow-SSH" \
  --priority 100 \
  --protocol Tcp \
  --destination-port-range 22 \
  --access Allow \
  --direction Inbound \

az network nsg rule create \
  --resource-group "$RESOURCE_GROUP" \
  --nsg-name "$NSG_NAME" \
  --name "Allow-HTTP" \
  --priority 110 \
  --protocol Tcp \
  --destination-port-range 80 \
  --access Allow \
  --direction Inbound \

az network nsg rule create \
  --resource-group "$RESOURCE_GROUP" \
  --nsg-name "$NSG_NAME" \
  --name "Allow-API" \
  --priority 120 \
  --protocol Tcp \
  --destination-port-range 8080 \
  --access Allow \
  --direction Inbound \

az network nsg rule create \
  --resource-group "$RESOURCE_GROUP" \
  --nsg-name "$NSG_NAME" \
  --name "Allow-Oracle" \
  --priority 130 \
  --protocol Tcp \
  --destination-port-range 1521 \
  --access Allow \
  --direction Inbound \

echo "Portas abertas: 22,80,8080,1521."

echo "Instalando Docker na VM..."

az vm run-command invoke \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --command-id RunShellScript \
  --scripts '
    apt-get update -y
    apt-get install -y ca-certificates curl gnupg
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    chmod a+r /etc/apt/keyrings/docker.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
    apt-get update -y
    apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
    systemctl enable docker
    systemctl start docker
    usermod -aG docker azureuser
  ' \

echo "Docker Instalado com sucesso."

echo "Instalando Git e ferramentas auxiliares..."

az vm run-command invoke \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --command-id RunShellScript \
  --scripts '
    apt-get install -y git nano curl wget unzip htop
    mkdir -p /opt/clyvoloop
    chown azureuser:azureuser /opt/clyvoloop
  ' \

echo "Instalações realizadas com sucesso."


PUBLIC_IP=$(az vm show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$VM_NAME" \
  --show-details \
  --query publicIps \
  --output tsv)

echo ""
echo "VM criada com sucesso"
echo "IP da VM : $PUBLIC_IP"
echo "SSH      : ssh azureuser@$PUBLIC_IP"
echo "Senha    : $ADMIN_PASSWORD"