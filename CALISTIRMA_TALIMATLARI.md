# 🚀 Uygulamayı Çalıştırma Talimatları

## 📋 Ön Hazırlık Kontrolü

### ✅ 1. SQL Database Hazır mı?
- SQL Server LocalDB çalışıyor olmalı
- `UserComments` tablosu oluşturulmuş olmalı

**Kontrol için:**
```sql
-- SSMS'te çalıştırın
SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_NAME = 'UserComments';
```

Eğer tablo yoksa, `ZoozyApi/Migrations/CreateUserDataTables.sql` dosyasını SSMS'te çalıştırın.

---

## 🔧 Adım 1: Backend API'yi Başlatma

### Terminal 1: Backend API

1. **ZoozyApi klasörüne gidin:**
   ```cmd
   cd ZoozyApi
   ```

2. **Backend'i başlatın:**
   ```cmd
   dotnet run
   ```

3. **✅ Başarılı olduğunda şunu görmelisiniz:**
   ```
   Now listening on: http://0.0.0.0:5001
   ```

4. **Backend'in çalıştığını kontrol edin:**
   - Tarayıcıda açın: `http://localhost:5001/swagger`
   - Swagger UI'da `/api/usercomments` endpoint'ini görmelisiniz

**⚠️ ÖNEMLİ:** Backend'i **kapatmayın**, açık kalmalı!

---

## 📱 Adım 2: IP Adresini Kontrol Etme

### Bilgisayarınızın IP Adresini Öğrenin:

**Windows'ta:**
```cmd
ipconfig
```

**"IPv4 Address"** değerini bulun (örn: `192.168.1.102`)

### API Config'i Güncelleyin:

`lib/config/api_config.dart` dosyasında IP adresinizi kontrol edin:

```dart
static const String devBaseUrl = 'http://192.168.1.102:5001'; // Kendi IP'nizi yazın
```

**Eğer IP farklıysa, değiştirin!**

---

## 📱 Adım 3: Flutter Uygulamasını Başlatma

### Terminal 2: Flutter Uygulaması

1. **Proje kök dizinine gidin:**
   ```cmd
   cd C:\Users\MONSTER\Desktop\ZoozyEnd-master
   ```

2. **Flutter paketlerini yükleyin (ilk sefer):**
   ```cmd
   flutter pub get
   ```

3. **Uygulamayı çalıştırın:**
   ```cmd
   flutter run
   ```

   Veya belirli bir cihaz için:
   ```cmd
   flutter run -d <device-id>
   ```

4. **✅ Uygulama açıldığında:**
   - Login ekranı görünmeli
   - Backend bağlantısı çalışmalı

---

## 🧪 Test: Caregiver Profile Yorumları

### Test Senaryosu:

1. **Uygulamada login yapın**
2. **Bir caregiver profiline gidin**
3. **"Yorum Ekle" butonuna tıklayın**
4. **Yorum yazın ve yıldız puanı verin**
5. **"Yorum Ekle" butonuna basın**

### ✅ Beklenen Sonuç:

- ✅ Yorum başarıyla eklenmeli
- ✅ Yorum listede görünmeli
- ✅ Ortalama puan güncellenmeli
- ✅ Backend'de `/api/usercomments` endpoint'ine POST request gitmeli

### 🔍 Backend'de Kontrol:

Swagger UI'da (`http://localhost:5001/swagger`):
- `GET /api/usercomments?cardId=caregiver_username` endpoint'ini test edin
- Yorumunuzu görmelisiniz

---

## ❌ Sorun Giderme

### Problem 1: Backend bağlantı hatası

**Hata:** `Failed to connect to backend`

**Çözüm:**
1. Backend'in çalıştığından emin olun (`http://localhost:5001/swagger`)
2. `lib/config/api_config.dart` dosyasındaki IP adresini kontrol edin
3. Flutter uygulaması ile backend aynı network'te olmalı

### Problem 2: SQL bağlantı hatası

**Hata:** `Cannot open database "ZoozyApi"`

**Çözüm:**
1. SQL Server LocalDB'nin çalıştığından emin olun
2. `ZoozyApi/Migrations/CreateUserDataTables.sql` dosyasını çalıştırın

### Problem 3: Yorumlar görünmüyor

**Çözüm:**
1. Backend loglarını kontrol edin
2. Swagger UI'da endpoint'i test edin
3. `cardId` formatının `"caregiver_username"` olduğundan emin olun

---

## 📝 Özet

1. ✅ **Backend'i başlat:** `cd ZoozyApi` → `dotnet run`
2. ✅ **IP adresini kontrol et:** `lib/config/api_config.dart`
3. ✅ **Flutter'ı başlat:** `flutter run`
4. ✅ **Test et:** Caregiver profile'da yorum ekle

**Her şey hazır! 🎉**

