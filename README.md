# Экзаменационные скрипты (ALT Linux 10)

## Структура
- `scripts/isp.sh` — провайдер (NAT, ip_forward)
- `scripts/hq-rtr.sh` — HQ роутер (GRE, OVS, DHCP, FRR)
- `scripts/br-rtr.sh` — BR роутер (GRE, FRR)
- `scripts/hq-srv.sh` — HQ сервер (SSH, BIND)
- `scripts/br-srv.sh` — BR сервер (SSH)
- `scripts/hq-cli.sh` — HQ рабочая станция
- `scripts/run.sh` — авто-ланчер по hostname

## Использование на стенде (root)
1. Скопируйте папку `scripts/` на целевую машину (или `scp`, USB, wget).
2. Сделайте исполняемыми:
   ```bash
   chmod +x /root/scripts/*.sh
   ```
3. Запустите авто-ланчер:
   ```bash
   bash /root/scripts/run.sh
   ```
   Авто-ланчер выберет нужный скрипт по `hostname`.

## Как скачать/скопировать на целевую машину

Вариант A: git clone из репозитория (`https://github.com/Kweekov/exam`)
```bash
mkdir -p /root && cd /root
git clone https://github.com/Kweekov/exam.git examm
cp -r examm/scripts /root/scripts
```

Вариант B: скачать ZIP из GitHub
```bash
mkdir -p /root && cd /root
wget -O repo.zip https://github.com/Kweekov/exam/archive/refs/heads/main.zip
unzip repo.zip
# распакуется в каталог exam-main
cp -r exam-main/scripts /root/scripts
```

Вариант C: копировать по SSH с вашей рабочей машины (scp)
```bash
scp -r /Users/kirill/Documents/examm/scripts root@<TARGET_IP>:/root/scripts
```

После копирования установите права и запустите:
```bash
chmod +x /root/scripts/*.sh
bash /root/scripts/run.sh
```

Примечания:
- Скрипты рассчитаны на ALT Linux 10 (Server/Workstation).
- Устанавливают пакеты через `apt-get install -y`, включают сервисы и в конце делают `reboot`.
- Пользователи по умолчанию: `net_admin`, `sshuser` с паролем `P@ssw0rd`. Отредактируйте при необходимости.
- Проверьте правила/политики вашей среды перед использованием.

## Деплой в git
Инициализация нового репозитория и публикация на GitHub:
```bash
cd /Users/kirill/Documents/examm
git init
git add .
git commit -m "Split bash scripts into files and add README"
# Если репозиторий уже создан на GitHub:
# замените <YOUR_REMOTE_URL> на URL вашего репозитория
git remote add origin <YOUR_REMOTE_URL>
# первая публикация (основная ветка main):
git branch -M main
git push -u origin main
```

Обновления:
```bash
git add -A
git commit -m "Update scripts"
git push
```

Лицензирование/авторство добавьте при необходимости (`LICENSE`).
