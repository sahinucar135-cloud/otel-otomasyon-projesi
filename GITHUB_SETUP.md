# GitHub'a Yükleme — Adım Adım

## A) Eğer bu proje için henüz GitHub repo'su yoksa

1. https://github.com/new adresine gidin (lider ya da bir üye)
2. Repo adı girin (örn. `hotel-reservation-final`), **Public** veya **Private** seçin (hoca erişebilsin diye Public ya da hocayı collaborator olarak ekleyin)
3. README/`.gitignore` eklemeden **Create repository** deyin (zaten bizde var)

## B) Zip'i indirip kendi makinenizde açın

```bash
unzip hotel-project.zip
cd hotel-project
```

## C) Git'i bağlayıp push edin

```bash
git init                       # zaten yapıldıysa atlayın
git add .
git commit -m "Initial commit: backend + mobile skeleton + proof video templates"
git branch -M main
git remote add origin https://github.com/<kullanici-adi>/<repo-adi>.git
git push -u origin main
```

> `<kullanici-adi>` ve `<repo-adi>` kısımlarını kendi GitHub bilgilerinizle değiştirin.
> Push sırasında şifre isterse: GitHub artık şifre kabul etmiyor, **Personal Access Token** gerekiyor (Settings → Developer settings → Personal access tokens → Generate new token, `repo` yetkisiyle). Token'ı şifre yerine yapıştırın.

## D) Her grup üyesi kendi commit'ini kendi hesabından yapmalı (önemli!)

Hoca "Commit görmediğim hesaplar puan alamayacak" diyor. Yani:

```bash
# Her üye kendi parçasını ekleyip kendi adıyla commit etmeli
git add mobile/HotelApp/Views/RoomListView.swift mobile/HotelApp/Views/RoomFormView.swift
git commit -m "Add Room frontend screens" --author="Üye Adı <uye@email.com>"
git push
```

Daha pratik yol: Her üye kendi branch'inde çalışıp **kendi GitHub hesabından** push etsin, sonra Pull Request ile `main`'e merge edilsin:

```bash
git checkout -b uye1-mobile-frontend
# ... değişiklikleri yap ...
git add .
git commit -m "Room frontend ekranları"
git push origin uye1-mobile-frontend
# GitHub'da Pull Request açıp main'e merge edin
```

Bu şekilde her üyenin commit'i kendi GitHub profilinde görünür ve hoca kontrol edebilir.

## E) Kanıt video linklerini ekleyin

`docs/05-Mobile-FrontEnd/README.md`, `docs/06-Mobile-BackEnd/README.md` ve `docs/07-Video-Sunum/README.md` dosyalarındaki `[video linki]` yerlerini kendi YouTube/Drive linklerinizle değiştirip commit'leyin (bkz. `PROOF_VIDEO_GUIDE.md`).

## F) Son kontrol

- [ ] Çalışan son hal `main` branch'te mi? (hoca bunu istiyor)
- [ ] Her üyenin en az bir commit'i `main`'de görünüyor mu?
- [ ] `docs/` altındaki 3 sayfa video linkleriyle dolduruldu mu?
- [ ] README'deki Docker komutları gerçekten çalışıyor mu? (`docker compose up --build`)
