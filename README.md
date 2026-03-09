# VPN IaaS

![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)

## Что разворачивается

- GCE VM (e2-micro, Debian 12)
- Статический внешний IP
- Firewall rules (22, 80, 443, panel_port, vless_port)
- Docker + 3x-ui
- Self-signed TLS сертификат для панели
- UFW

---

## Предварительные требования

```bash
brew install terraform

brew install google-cloud-sdk
gcloud auth application-default login
gcloud config set project YOUR_PROJECT_ID

gcloud services enable compute.googleapis.com
```

---

## Запуск

```bash
# 1. Создание tfvars
cp terraform.tfvars.example terraform.tfvars
# В terraform.tfvars необходимо заполнить project_id, а также логин и пароль от веб-панели

# 2. Инициализация
terraform init

# 3. (опционально) Просмотр плана
terraform plan

# 4. Применение
terraform apply
```

После apply в выводе будет:

```text
panel_url      = "https://x.x.x.x:2053"
vm_external_ip = "x.x.x.x"
ssh_command    = "gcloud compute ssh vless-vpn --zone=europe-north1-a"
```

> Подожди ~3-4 минуты после apply — startup-script устанавливает Docker и настраивает 3x-ui.

---

## Проверка статуса

```bash
# SSH на сервер
gcloud compute ssh vless-vpn --zone=europe-north1-a

# Лог startup-script
sudo journalctl -u google-startup-scripts -f

# В конце должно быть: === VPN provisioning complete ===
```

---

## Настройка VLESS Reality в панели

1. Открой `https://<IP>:2053` → прими self-signed сертификат → войди с логином из tfvars
2. **Inbounds → + Add**
3. Настройки:
   - Protocol: `VLESS`
   - Port: `443`
   - Security: `Reality`
   - Dest (target): `www.google.com:443`
   - SNI: `www.google.com`
4. Нажми **Get New Cert** → сгенерируются ключи Reality
5. Сохрани → нажми иконку QR/ссылки у inbound

### Импорт в клиент

- **Android**: v2rayNG → импорт по QR или ссылке `vless://...`
- **iOS**: Streisand или FoXray
- **Windows**: v2rayN
- **macOS**: V2Box или FoXray

---

## Полезные команды на сервере

```bash
# SSH
gcloud compute ssh vless-vpn --zone=europe-north1-a

# Статус контейнера
docker ps
docker logs 3x-ui -f

# Перезапуск
docker restart 3x-ui

# Обновление 3x-ui
cd /opt/3xui
docker compose pull && docker compose up -d

# Сброс пароля панели
docker exec 3x-ui /app/x-ui setting -username admin -password newpass
docker restart 3x-ui
```

---

## Удаление всего

```bash
terraform destroy
```
