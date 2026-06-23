# Otel Rezervasyon Sistemi — Proje İskeleti

Final teslimi için: Mobil (SwiftUI) + REST API (Node/Express) + RabbitMQ + Redis + Docker + CI/CD (Jenkins).

## Yapı

```
hotel-project/
├── backend/              # Node.js + Express REST API
│   ├── src/
│   │   ├── models/        # Room, Customer, Reservation (Mongoose)
│   │   ├── controllers/   # CRUD mantığı
│   │   ├── routes/        # /api/rooms, /api/customers, /api/reservations
│   │   ├── config/        # Mongo, Redis, RabbitMQ bağlantıları
│   │   └── consumers/     # RabbitMQ tüketici (kanıt videosu için ayrı script)
│   ├── Dockerfile
│   └── package.json
├── mobile/                # SwiftUI iOS uygulaması
│   ├── project.yml         # XcodeGen tanımı (.xcodeproj üretmek için)
│   └── HotelApp/
│       ├── Models/         # Room, Customer, Reservation (Codable)
│       ├── Services/       # APIService.swift (URLSession ile REST API çağrıları)
│       └── Views/          # Liste + Form ekranları (CRUD UI)
├── docker-compose.yml      # backend + mongo + redis + rabbitmq
├── Jenkinsfile             # CI/CD pipeline
└── README.md
```

## Hızlı Başlangıç

### 1. Backend + altyapı (Docker)
```bash
cd hotel-project
docker compose up --build
```
Bu komut backend'i (port 3000), MongoDB'yi, Redis'i ve RabbitMQ'yu (yönetim paneli: http://localhost:15672, guest/guest) başlatır.

Sağlık kontrolü: `curl http://localhost:3000/health`

### 2. Mobil uygulamayı açma
XcodeGen kurulu değilse:
```bash
brew install xcodegen
```
Sonra:
```bash
cd hotel-project/mobile
xcodegen generate
open HotelApp.xcodeproj
```
Simülatörde çalıştırın — `APIService.swift` içindeki `baseURL` zaten `http://localhost:3000/api`'ye işaret ediyor (simülatör Mac'in localhost'una erişebilir).

> Gerçek cihazda test edecekseniz `baseURL`'i Mac'inizin yerel ağ IP adresiyle değiştirin (örn. `http://192.168.1.x:3000/api`).

## Gereksinim Eşleştirmesi (Yapılacaklar listesindeki maddeler)

| Madde | Karşılığı |
|---|---|
| 1. Mobil frontend görev dağılımı | `mobile/HotelApp/Views/*` — her ekran ayrı dosya, branch'lere bölünebilir |
| 2. Frontend kanıt videosu sayfası | Her View dosyası bağımsız çalışır, simülatörde gösterilebilir |
| 3. Mobil backend (REST API bağlantısı) | `mobile/HotelApp/Services/APIService.swift` — tüm CRUD istekleri burada |
| 4. Backend kanıt videosu | Form/List view'lardan API'ye gidip gelen istekler Xcode konsolunda / Network'te izlenebilir |
| 5. RabbitMQ / Redis / Docker+CI-CD | `backend/src/config/rabbitmq.js`, `redis.js`, `Dockerfile`, `Jenkinsfile` |
| 6. Video sunum | Şablona göre ayrıca hazırlanmalı |

## CRUD Gereksinimleri (Image 1'deki liste)

- **Oda (Room)**: CREATE/READ/UPDATE/DELETE → `backend/src/controllers/roomController.js`, mobilde `RoomListView` + `RoomFormView`
- **Müşteri (Customer)**: aynı şekilde → `customerController.js`, `CustomerListView` + `CustomerFormView`
- **Rezervasyon (Reservation)**: aynı şekilde → `reservationController.js`, `ReservationListView` + `ReservationFormView`

## RabbitMQ / Redis Kanıtı İçin Notlar

- **Redis**: Oda listesi (`GET /api/rooms`) cache-aside pattern ile 30 saniye cache'leniyor. Yanıttaki `source` alanı `"cache"` veya `"db"` olarak görünüyor — bunu Postman/tarayıcıda gösterip kanıt videosu çekebilirsiniz.
- **RabbitMQ**: Rezervasyon oluşturulunca (`POST /api/reservations`) `reservation_created` kuyruğuna event gönderiliyor. Ayrı bir consumer ile dinleyip kanıt verebilirsiniz:
  ```bash
  cd backend
  npm run consumer
  ```
  Sonra mobilden/Postman'den bir rezervasyon oluşturduğunuzda consumer terminalinde event'in geldiğini görürsünüz.

## CI/CD Notları

`Jenkinsfile` şu aşamaları içeriyor: checkout → install → test (placeholder) → docker build → smoke test → push (placeholder, registry bilgisi eklemeniz gerekiyor). Gerçek Jenkins'e bağlamak için bir pipeline job oluşturup bu repoyu gösterin.

## Sonraki Adımlar

- [ ] Gerçek registry bilgileriyle Jenkinsfile'daki push adımını doldurun
- [ ] Reservation tarih çakışma kontrolü (aynı oda için aynı tarihlerde başka rezervasyon var mı) eklenebilir
- [ ] Kimlik doğrulama (auth) gerekiyorsa JWT eklenmeli
- [ ] Mobilde hata/loading state'leri geliştirilebilir
