# Kanıt Videosu Çekme ve Yükleme — Hızlı Rehber

## 1. Ekran Kaydı Nasıl Alınır

### Mac'te (Simülatör + Backend terminali aynı anda)
1. **QuickTime Player** aç → `Dosya > Yeni Ekran Kaydı`
2. Kayıt başlamadan **mikrofonu seç** (sağdaki ok ▼'den) — sesin kayda girmesi şart.
3. Kayda başla, önce gereksinim adını söyle ("Şimdi oda ekleme (CREATE) işlemini göstereceğim"), sonra simülatörde işlemi yap.
4. Backend terminalini de ekranda tut (split screen) ki istek loglarını/RabbitMQ-Redis çıktısını aynı videoda gösterebilesin.

### Gerçek iPhone'da
- Kontrol Merkezi → Ekran Kaydı düğmesi (mikrofon ikonuna basılı tutup mikrofonu aç).

## 2. Hızlı Yükleme (en pratik 2 seçenek)

**YouTube (Unlisted/Liste Dışı) — önerilen:**
1. YouTube Studio → Video Yükle
2. Görünürlük: **Liste Dışı (Unlisted)** seç — herkese açık yapmaya gerek yok, link'i olan görür.
3. Yükleme bitince linki kopyala, ilgili tabloya yapıştır.

**Google Drive (alternatif):**
1. Videoyu Drive'a yükle
2. Sağ tık → Paylaş → "Bağlantıya sahip olan herkes" → Görüntüleyici
3. Linki kopyala

> ⚠️ Drive linklerinde bazen "izin isteği" ekranı çıkabiliyor, hocanın açabileceğinden eminseniz kullanın. YouTube Unlisted daha güvenli.

## 3. Hangi Videoyu Nereye Koyacaksın

| Video İçeriği | Repo Konumu |
|---|---|
| Mobil frontend ekranı (her üye kendi parçası) | `docs/05-Mobile-FrontEnd/README.md` |
| Mobil → REST API isteği + sonuç (her üye kendi parçası) | `docs/06-Mobile-BackEnd/README.md` |
| RabbitMQ kanıtı (bireysel) | `docs/07-Video-Sunum/README.md` |
| Redis kanıtı (bireysel) | `docs/07-Video-Sunum/README.md` |
| Docker + CI/CD kanıtı (bireysel) | `docs/07-Video-Sunum/README.md` |
| Genel final video sunum | `docs/07-Video-Sunum/README.md` (en alttaki tek link) |

## 4. RabbitMQ / Redis Kanıtı Nasıl Gösterilir (bu projede)

**Redis kanıtı:**
```bash
curl http://localhost:3000/api/rooms
# İlk istek "source": "db" döner
curl http://localhost:3000/api/rooms
# 30 sn içindeki ikinci istek "source": "cache" döner -> Redis'ten geldiğinin kanıtı
```
Videoda bu iki isteği art arda çalıştırıp `source` alanının değiştiğini gösterin.

**RabbitMQ kanıtı:**
```bash
# Terminal 1
cd backend && npm run consumer

# Terminal 2 (veya mobil uygulamadan rezervasyon oluştur)
curl -X POST http://localhost:3000/api/reservations \
  -H "Content-Type: application/json" \
  -d '{"room":"<roomId>","customer":"<customerId>","checkInDate":"2026-07-01","checkOutDate":"2026-07-03","status":"pending"}'
```
Terminal 1'de "Received reservation.created event" mesajının düştüğünü gösterin.

**Docker + CI/CD kanıtı:**
```bash
docker compose up --build
docker ps   # backend, mongo, redis, rabbitmq container'larının çalıştığını göster
```
Jenkinsfile'ı da açıp pipeline aşamalarını (build, test, docker build) anlatın; gerçek bir Jenkins job'unda çalıştırabiliyorsanız onu da gösterin.
