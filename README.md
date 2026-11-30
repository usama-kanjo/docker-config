# docker-config

## Short summary (English)

This repository contains a cleaned and readable Docker Compose setup. The root `docker-compose.yml` is only an index: it has `include:` entries and the shared `hs` network. The 28 services are split into 18 files under `services/`. Related services are grouped in the same file, for example `paperless.yml`, `firefly.yml`, `nextcloud.yml`, `gitea.yml`, `postgres.yml` and `n8n.yml`. Immich is kept as a standalone Compose project; the Turkish section explains how to start, update and stop it separately.

Secrets are stored in per-project `.env` files and are **not** committed (`.gitignore`). Long tokens, API keys and password values are not copied into this README; service names naturally appear because they document the setup. Do not merge all `.env` files into one file: several keys collide with different values (`NETWORK`, `POSTGRES_*`, `DB_PASSWORD`, `APP_KEY`, `CONTAINER_DIR`, ...). The repository is public: https://github.com/usama-kanjo/docker-config

Main checks:

```bash
docker compose config --quiet
docker compose config --services
```

The Turkish section below is the full operational guide.

---

# Türkçe kullanım kılavuzu

## 1. Bu repo’da ne yaptık?

- Tek parça, 627 satırlık `docker-compose.yml` dosyası bölündü.
- Ana `docker-compose.yml` artık sadece `include:` listesi ve `networks: hs` tanımı.
- 28 servis, `services/` altında 18 dosyaya dağıtıldı.
- İlişkili servisler aynı dosyada toplandı:
  - `paperless.yml`: paperless + db + redis + gotenberg + tika
  - `firefly.yml`: firefly + firefly-db
  - `nextcloud.yml`: nextcloud + nextcloud-db
  - `gitea.yml`: gitea + gitea-db
  - `postgres.yml`: postgres + pgadmin
  - `n8n.yml`: n8n + openwa + ollama
- Sabit şifre ve token’lar `.env` dosyalarına taşındı; YAML içinde `${DEGISKEN}` referansları kullanılıyor.
- Vaultwarden `ADMIN_TOKEN` değeri `.env` dosyasından okunuyor; `$argon2id...` kaynaklı Compose uyarısı kalktı.
- Gitea içindeki tekrar eden `GITEA__database__HOST` satırı kaldırıldı.
- Firefly servislerinde geniş `env_file: .env` yerine sadece gerekli değişkenler tanımlandı.
- Nextcloud’daki eski `links:` yerine `depends_on:` kullanıldı.
- npm servisinde sabit `TZ=Africa/Cairo` yerine `${TZ}` kullanıldı.
- Yedek dosyalar ve GitHub’dan gelen klasör `temp/` altına taşındı:
  - `temp/docker-compose.yml.original`
  - `temp/docker-compose.yml.save`
  - `temp/cloudflare/docker-compose.yml.bak`
  - `temp/proxy/github/squid-easy/`
- `.gitignore` dosyası eklendi: `.env`, `temp/` ve `.directory` git’e girmez.
- GitHub repo’su oluşturuldu: `usama-kanjo/docker-config`, branch `main`, görünürlük public.

## 2. Dizin yapısı

```text
docker-config/
├── docker-compose.yml          # sadece include listesi + hs network
├── .env                        # ana proje secret/ayarları (git’te yok)
├── .gitignore
├── README.md
├── services/                   # 18 dosya, 28 servis
│   ├── firefly.yml
│   ├── gitea.yml
│   ├── homarr.yml
│   ├── jellyfin.yml
│   ├── linkding.yml
│   ├── linkpage.yml
│   ├── mongodb.yml
│   ├── n8n.yml
│   ├── nextcloud.yml
│   ├── npm.yml
│   ├── ntfy.yml
│   ├── paperless.yml
│   ├── pihole.yml
│   ├── portainer.yml
│   ├── postgres.yml
│   ├── syncthing.yml
│   ├── uptime-kuma.yml
│   └── vaultwarden.yml
├── cloudflare/                 # ayrı Compose projesi
├── coolify/                    # ayrı Compose projesi
├── freshrss/                   # ayrı Compose projesi
├── guacamole/                  # ayrı Compose projesi
├── immich/                     # ayrı Compose projesi
├── proxy/                      # ayrı Compose projesi
├── tubearchivist/              # ayrı Compose projesi
├── yourls/                     # ayrı Compose projesi
└── temp/                       # yedekler, git’te yok
```

Alt projelerin kendilerine ait `.env` dosyaları vardır. Bu dosyalar git’e girmez.

## 3. Ön koşullar

```bash
docker compose version
git --version
```

- `include:` desteği için Docker Compose **2.20+** gerekir.
- Sunucuda ana proje dizini: `/mnt/srv/container/comp`
- Eski proje yedeği: `/mnt/srv/container/TMP/comp`
- Repo: `https://github.com/usama-kanjo/docker-config`
- Branch: `main`

## 4. Ana servisler (28 servis / 18 dosya)

| Dosya | Servisler | Portlar |
|---|---|---|
| `services/portainer.yml` | portainer | `9000`, `8000`, `9443` |
| `services/nextcloud.yml` | nextcloud, nextcloud-db | `8080:80` |
| `services/jellyfin.yml` | jellyfin | `8096`, `8920`, `7359/udp`, `1900/udp` |
| `services/syncthing.yml` | syncthing | `8384`, `22000/tcp`, `22000/udp`, `21027/udp` |
| `services/homarr.yml` | homarr | `7575` |
| `services/mongodb.yml` | mongodb | `27017` |
| `services/postgres.yml` | postgres, pgadmin | `5543:5432`, `7534:80` |
| `services/npm.yml` | npm | `network_mode: host` |
| `services/pihole.yml` | pihole | `53/tcp`, `53/udp`, `8053:80`, `4433:443` |
| `services/ntfy.yml` | ntfy | `2586:80` |
| `services/paperless.yml` | paperless, paperless-db, paperless-redis, paperless-gotenberg, paperless-tika | `28981:8000` |
| `services/linkding.yml` | linkding | `${LINKDING_PORT}:9090` |
| `services/gitea.yml` | gitea, gitea-db | `${GITEA_WEB_PORT}:3000`, `${GITEA_SSH_PORT}:2222` |
| `services/n8n.yml` | n8n, openwa, ollama | `5678`, `${OPENWA_PORT}:2785`, ollama sadece iç ağ |
| `services/firefly.yml` | firefly, firefly-db | `7388:8080` |
| `services/uptime-kuma.yml` | uptime-kuma | `3005:3001` |
| `services/linkpage.yml` | linkpage | `6081:8000` |
| `services/vaultwarden.yml` | vaultwarden | `3012:80` |

Servis sayısını doğrulamak için:

```bash
docker compose -f /mnt/srv/container/comp/docker-compose.yml config --services | wc -l
```

Beklenen değer: `28`.

## 5. Alt projeler

| Klasör | Servisler | Portlar |
|---|---|---|
| `cloudflare/` | cloudflared-1, cloudflared-2 | tunnel, port yok |
| `coolify/` | coolify, postgres, redis, soketi | `7777:80`, `5566:5432`, `6001`, `6002` |
| `freshrss/` | freshrss, postgres | `${FRESHRSS_PORT:-8088}:80` |
| `guacamole/` | guacamole, guacd, postgres | `${GUACAMOLE_PORT}:8080`, `127.0.0.1:5432`, `127.0.0.1:4822` |
| `immich/` | immich-server, immich-machine-learning, redis, database | `2283` |
| `proxy/` | webmin, squid-proxy | `10000`, `3128`, `8081` |
| `tubearchivist/` | tubearchivist, archivist-redis, archivist-es, archivist-postgres | `${TA_PORT}:8000`, `${REDIS_PORT}:6379`, `${ES_PORT}:9200`, `${POSTGRES_PORT}:5432` |
| `yourls/` | yourls, yourls-db | `8089:8080` |

### Immich’i ayrı çalıştırma

`immich/` ana `docker-compose.yml` include listesine dahil değildir; kendi `name: immich` projesi olarak ayrı çalışır. `immich/.env` dosyasını ve mevcut `immich_model-cache` volume’unu kullanır. Servisler `comp_hs` external network’üne bağlanır; bu network ana projedeki `hs` network’ünün `comp` proje adıyla oluşan halidir. Ana proje hiç başlatılmadıysa önce ana projeyi bir kez başlatın:

```bash
docker compose -f /mnt/srv/container/comp/docker-compose.yml up -d
```

Başlatma:

```bash
cd /mnt/srv/container/comp/immich
docker compose up -d
```

Klasöre girmeden:

```bash
docker compose -f /mnt/srv/container/comp/immich/docker-compose.yml up -d
```

Durum ve log:

```bash
docker compose -f /mnt/srv/container/comp/immich/docker-compose.yml ps
docker compose -f /mnt/srv/container/comp/immich/docker-compose.yml logs -f immich-server
docker ps --filter name=immich
```

Güncelleme / yeniden başlatma:

```bash
docker compose -f /mnt/srv/container/comp/immich/docker-compose.yml pull
docker compose -f /mnt/srv/container/comp/immich/docker-compose.yml up -d
```

Durdurma:

```bash
docker compose -f /mnt/srv/container/comp/immich/docker-compose.yml stop
docker compose -f /mnt/srv/container/comp/immich/docker-compose.yml down
```

`down` container’ları kaldırır, verileri silmez. `down -v` volume’ları sildiği için kullanılmamalıdır. Komutları `sudo` olmadan `usama` kullanıcısıyla çalıştırın. Immich arayüzü varsayılan olarak `2283` portundadır; UFW’de bu port yalnızca `192.168.1.0/24` ağına açıktır.

## 6. `.env` yönetimi

Git’e giren dosyalarda token, API key ve uzun şifre değerleri yoktur. Servis adları dokümantasyonun parçası olarak doğal şekilde geçer. Aşağıdaki `.env` dosyaları yerel/sunucudadır, git’te değildir:

```text
.env
cloudflare/.env
coolify/.env
freshrss/.env
guacamole/.env
immich/.env
proxy/.env
tubearchivist/.env
yourls/.env
```

Bu dosyaları tek bir dosyada birleştirmeyin. Çakışan anahtarlar var:

```text
NETWORK
CONTAINER_DIR
POSTGRES_DB / POSTGRES_USER / POSTGRES_PASSWORD / POSTGRES_HOST / POSTGRES_PORT
DB_PASSWORD / DB_USERNAME
MYSQL_PASSWORD / MYSQL_ROOT_PASSWORD
APP_KEY / APP_URL
REDIS_PASSWORD
```

Her Compose projesi, kendi klasöründeki `.env` dosyasını okur. `-f /mnt/srv/container/comp/proxy/docker-compose.yml` kullanıldığında proje dizini `proxy/` olur.

## 7. İlk kurulum (sunucu)

Sunucudaki `/mnt/srv/container` dizini root’a ait olduğu için önce `sudo` ile clone, sonra sahipliği kullanıcıya veriyoruz. Repo public olduğu için SSH anahtarı gerekmez; **HTTPS** kullanıyoruz.

```bash
sudo git clone https://github.com/usama-kanjo/docker-config.git /mnt/srv/container/comp
sudo chown -R usama:usama /mnt/srv/container/comp
```

Neden HTTPS?

- `sudo git clone git@github.com:...` root’un `/root/.ssh` anahtarını arar.
- Sunucuda root’un SSH anahtarı yok; bu yüzden clone bekler.
- Repo public olduğu için HTTPS ile authentication gerekmez.

## 8. `.env` dosyalarını yerel bilgisayardan sunucuya gönderme

Yerel bilgisayarda çalıştırılır. Kaynak yolu boşluk içerdiği için tırnak kullanın.

Önce dry-run:

```bash
rsync -avzn --progress \
  --exclude='.git/' --exclude='temp/' \
  --include='*/' --include='.env' --exclude='*' \
  "/home/usama/Project/Docker-config-duzeltme/" kanjo:/mnt/srv/container/comp/
```

Dry-run temiz görünürse `-n` kaldırın:

```bash
rsync -avz --progress \
  --exclude='.git/' --exclude='temp/' \
  --include='*/' --include='.env' --exclude='*' \
  "/home/usama/Project/Docker-config-duzeltme/" kanjo:/mnt/srv/container/comp/
```

Sunucuda kontrol:

```bash
find /mnt/srv/container/comp -name .env -type f | sort
```

Beklenen: 9 `.env` dosyası.

## 9. `temp/` klasörünü ayrı gönderme

`temp/` git’te yok. İsterseniz ayrı olarak kopyalanır:

```bash
rsync -avz --progress \
  "/home/usama/Project/Docker-config-duzeltme/temp/" \
  kanjo:/mnt/srv/container/comp/temp/
```

Kaynaktaki son `/`, klasörün **içini** hedefteki `temp/` içine kopyalar. Klasörün kendisini kopyalamak isterseniz son `/` kaldırılır.

## 10. Eski container’ları kapatma

Eski yapı `/mnt/srv/container/TMP/comp` altında. Volume’lar korunur; `-v` kullanılmaz.

Ana proje:

```bash
docker compose -f /mnt/srv/container/TMP/comp/docker-compose.yml down --remove-orphans
```

Alt projeler:

```bash
for d in cloudflare coolify freshrss guacamole immich proxy tubearchivist yourls; do
  docker compose -f /mnt/srv/container/TMP/comp/$d/docker-compose.yml down --remove-orphans
done
```

`--remove-orphans`, eski projede kalmış ama compose dosyasında tanımlı olmayan container’ları da temizler. `mailcow-dockerized` bu yapının dışındadır; onu kapatmak gerekirse ayrıca:

```bash
docker compose -f /mnt/srv/container/mailcow-dockerized/docker-compose.yml down
```

## 11. Yeni yapıyı başlatma

Önce doğrulama:

```bash
docker compose -f /mnt/srv/container/comp/docker-compose.yml config --quiet
docker compose -f /mnt/srv/container/comp/docker-compose.yml config --services | wc -l
```

Ana proje:

```bash
docker compose -f /mnt/srv/container/comp/docker-compose.yml up -d
```

Alt projeler:

```bash
for d in cloudflare coolify freshrss guacamole immich proxy tubearchivist yourls; do
  docker compose -f /mnt/srv/container/comp/$d/docker-compose.yml up -d
done
```

Doğrulama:

```bash
docker compose -f /mnt/srv/container/comp/docker-compose.yml ps
docker ps --format 'table {{.Names}}\t{{.Status}}'
```

## 12. Günlük komutlar

Ana proje için:

```bash
docker compose -f /mnt/srv/container/comp/docker-compose.yml ps
docker compose -f /mnt/srv/container/comp/docker-compose.yml logs -f gitea
docker compose -f /mnt/srv/container/comp/docker-compose.yml restart gitea
docker compose -f /mnt/srv/container/comp/docker-compose.yml pull
docker compose -f /mnt/srv/container/comp/docker-compose.yml up -d
docker compose -f /mnt/srv/container/comp/docker-compose.yml exec -it gitea sh
docker compose -f /mnt/srv/container/comp/docker-compose.yml down
```

Alt projeler için aynı komutlara ilgili `-f` yolu eklenir:

```bash
docker compose -f /mnt/srv/container/comp/immich/docker-compose.yml logs -f immich-server
docker compose -f /mnt/srv/container/comp/proxy/docker-compose.yml restart squid-proxy
```

`down` container’ları durdurur ve kaldırır; volume’ları silmez. Volume’ları silmek için kullanılan `down -v` komutu bu kılavuzda **önerilmez**.

## 13. Sunucuda güncelleme / fetch

`.env` dosyaları git’te olmadığı için `git pull` onlara dokunmaz. Normal güncelleme:

```bash
git -C /mnt/srv/container/comp pull --ff-only
docker compose -f /mnt/srv/container/comp/docker-compose.yml config --quiet
docker compose -f /mnt/srv/container/comp/docker-compose.yml up -d
```

Alt projeler de güncellenmişse:

```bash
for d in cloudflare coolify freshrss guacamole immich proxy tubearchivist yourls; do
  docker compose -f /mnt/srv/container/comp/$d/docker-compose.yml up -d
done
```

Eğer `pull --ff-only` yerel tracked değişiklikler yüzünden başarısız olursa:

```bash
git -C /mnt/srv/container/comp status --short
```

Çıktıyı inceleyin; zorla sıfırlama yapmadan önce neyin değiştiğini anlayın. `.env` dosyaları ignored olduğu için korunur.

## 14. Sorun giderme

**`could not create work tree dir ... Permission denied`**

`/mnt/srv/container` root’a aittir. `sudo` ile clone yapıp ardından `chown -R usama:usama /mnt/srv/container/comp` çalıştırın.

**`sudo git clone git@github.com:...` takılıyor**

Root’un GitHub SSH anahtarı yok. Repo public olduğu için HTTPS clone kullanın.

**`include` çalışmıyor**

Compose sürümünü kontrol edin:

```bash
docker compose version
```

2.20+ gerekir.

**Port çakışması**

```bash
ss -tulnp
```

Çakışan portu bulup ilgili `services/*.yml` veya alt proje compose dosyasını düzenleyin.

**Yanlış `.env` okunuyor**

Mutlak `-f` yolu kullanın. Compose, proje dizinini ilk compose dosyasının klasörü olarak alır.

**Tüm `.env` dosyalarını tek dosyaya birleştirmeyin**

Aynı anahtar isimleri farklı değerlerle kullanılıyor. Bu, bir projenin şifresinin başka projeye girmesine yol açabilir.

## 15. Git akışı

```bash
git status --short
git add README.md
git diff --cached --check
git commit -m "docs: add README with setup and usage guide"
git push origin main
```

Uzak repo:

```text
git@github.com:usama-kanjo/docker-config.git
https://github.com/usama-kanjo/docker-config
```
