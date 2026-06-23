# 6. Mobile Back-End

> Her grup üyesi kendine atanan REST API – frontend bağlantısını burada gösterir.
> **Önemli:** Mobil uygulamadan REST API'ye isteğin gittiği ve işlemin gerçekleştiği videoda net görünmeli (örn. Xcode konsolunda istek logu, ya da uygulamadaki sonucun backend'den geldiğinin görünmesi). Aksi halde puan verilmiyor.

---

## [Üye Adı 1] — [GitHub kullanıcı adı]

| Bağlantı / Gereksinim | Dosya | Kanıt Videosu |
|---|---|---|
| Oda CRUD → `/api/rooms` | `APIService.swift` (fetchRooms/createRoom/updateRoom/deleteRoom) | [video linki] |

## [Üye Adı 2] — [GitHub kullanıcı adı]

| Bağlantı / Gereksinim | Dosya | Kanıt Videosu |
|---|---|---|
| Müşteri CRUD → `/api/customers` | `APIService.swift` (fetchCustomers/createCustomer/updateCustomer/deleteCustomer) | [video linki] |

## [Üye Adı 3] — [GitHub kullanıcı adı]

| Bağlantı / Gereksinim | Dosya | Kanıt Videosu |
|---|---|---|
| Rezervasyon CRUD → `/api/reservations` | `APIService.swift` (fetchReservations/createReservation/...) | [video linki] |

---

**Video'da göstermeniz önerilen sıra:**
1. Backend'in Docker ile çalıştığını gösterin (`docker compose up`, `curl http://localhost:3000/health`)
2. Simülatörde ilgili ekranı açın, bir işlem yapın (ör. oda ekleyin)
3. Xcode konsolunda / backend terminalinde isteğin geldiğini gösterin
4. Sonucun mobil ekranda göründüğünü gösterin
