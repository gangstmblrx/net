# DARKNET – Network Intelligence

Windows 10 / 11 için yerel olarak çalışan, gerçek sistem ve ağ verileri kullanan SOC tarzı **Network Monitoring & Analysis** masaüstü ve arka plan servis uygulaması.

> **Yalnızca Yetkili Yerel Ağlar İçindir:** DARKNET, yalnızca yönetmeye yetkili olduğunuz kendi özel yerel ağınızda (ev/ofis LAN) pasif paket üstbilgi analizi, cihaz keşfi ve yerel DNS günlüğü için tasarlanmıştır. HTTPS içeriğini çözmez, şifre/özel mesaj toplamaz ve sahte cihaz veya trafik verisi üretmez.

---

## Özellikler

- **Gerçek Zamanlı Trafik İzleme:** `psutil` ile 1 Hz canlı indirme/yükleme hızı, arayüz bazlı sayaçlar ve WebSocket akışı (`/ws/live`).
- **Çok Yöntemli Cihaz Keşfi & Dürüst Sınıflandırma (`discovery.py`, `oui.py`):**
  - 3 tekrarlı aralıklı Npcap ARP taraması + hedefli ICMP uyandırma + Windows komşu tablosu + aktif mDNS (UDP 5353) + NetBIOS (UDP 137).
  - 40.000+ kayıtlı çevrimdışı IEEE OUI üretici veritabanı (`backend/data/oui.csv`).
  - iPhone, Samsung, Xiaomi/Redmi, OPPO, Vivo, Huawei, diğer Android telefonlar, Windows/Mac/Linux bilgisayarlar, tablet ve router ayrımı.
  - Doğrulanamayan veya gizli/rastgele MAC kullanan cihazlara sahte marka atanmaz (`Bilinmiyor` / `Gizli/Rastgele MAC`).
  - Tekil aktif IP sahipliği, MAC bazlı kimlik koruma, çevrimdışı öncesi unicast ARP doğrulama ve hayalet kayıt temizleyici (`POST /api/devices/cleanup`).
- **MAC Tabanlı Web Activities & Cihaz Aktivitesi:**
  - Her cihazın canlı akışları, TLS SNI alan adları ve DNS sorguları MAC adresiyle eşleştirilir; IP değişimlerinde cihazlar birbirine karışmaz.
- **Yerel LAN DNS Proxy (`dns_server.py`):**
  - Pi-hole / AdGuard Home tarzı UDP + TCP port 53 yönlendirici, TTL önbellekleme, upstream failover (`8.8.8.8 → 1.1.1.1 → 9.9.9.9`) ve yerel ağ kapsamı doğrulaması.
- **Salt Okunur Router UPnP IGD Telemetrisi (`router_upnp.py`):**
  - Uyumlu modem/router cihazlarından toplam WAN trafiği ve model bilgisi okuma.
- **Güvenlik Panosu & SOC Terminali (`security.py`, `terminal.py`):**
  - Trafik anomalisi, bilinmeyen cihaz, şüpheli port, ARP değişimi uyarıları, Windows Güvenlik Duvarı / SMBv1 denetimi ve yerleşik tanı komutları (`status`, `scan`, `devices`, `conns`, `dns`, `ports`, `ping`, `tracert`, `nslookup`, `arp`, `route`).
- **7/24 Windows Arka Plan Servisi & Global CLI:**
  - `install_service.ps1` ile Windows açılışında otomatik başlayan `DARKNET-Background-Service` görevi ve herhangi bir CMD'den `darknet` / `darknet start|stop|restart` yönetimi.

---

## Mimari

```text
darknet/
├── backend/
│   ├── darknet/           # FastAPI sunucusu, keşif, sniffer, DNS proxy, güvenlik, SQLite
│   ├── data/oui.csv       # Çevrimdışı IEEE OUI üretici veritabanı
│   ├── requirements.txt   # Python bağımlılıkları
│   ├── desktop.py         # pywebview (Edge WebView2) masaüstü penceresi
│   ├── service.py         # Başlıksız (headless) 7/24 arka plan servisi
│   └── cli.py             # `darknet` CLI yöneticisi
├── frontend/              # React 19 + TypeScript + Vite (siyah / neon yeşil SOC arayüzü)
├── bin/darknet.cmd        # Global CMD giriş noktası
├── setup.ps1              # Tek komutla yeni sunucuya/PC'ye kurulum betiği
├── install_service.ps1    # 7/24 Windows Görev Zamanlayıcı + Güvenlik Duvarı kurulumu
├── uninstall_service.ps1  # Arka plan servisini kaldırma
├── build_exe.ps1          # Taşınabilir tek dosya DARKNET.exe (PyInstaller) derleyici
├── DARKNET.bat            # Standart başlatıcı
└── DARKNET-Admin.bat      # Yönetici yetkili başlatıcı
```

---

## Gereksinimler

- **İşletim Sistemi:** Windows 10 veya Windows 11 (x64)
- **Python:** 3.11+ (3.12 önerilir)
- **Node.js:** 20+ (frontend derlemesi için)
- **Npcap (Önerilen):** Paket bazlı analiz, canlı DNS yakalama ve ARP taraması için [Npcap](https://npcap.com/#download) kurun *(kurulu değilse uygulama bağlantı-tabanlı + komşu tablosu modunda yine çalışır)*.

---

## Hızlı Kurulum (Başka Bir Yerel Sunucu / PC İçin)

```powershell
git clone <REPO_URL> darknet
cd darknet
powershell -ExecutionPolicy Bypass -File .\setup.ps1
```

`setup.ps1` otomatik olarak `backend\.venv` oluşturur, Python bağımlılıklarını kurar, `frontend` production paketini (`frontend/dist`) derler ve `bin\` klasörünü kullanıcı `PATH` değişkenine ekler.

---

## Çalıştırma Modları

### 1. Masaüstü Uygulaması
- **Önerilen (Yönetici):** `DARKNET-Admin.bat`
- **Standart kullanıcı:** `DARKNET.bat`
- **CMD üzerinden:** `darknet`

### 2. 7/24 Arka Plan Servisi (Windows Açılışında Otomatik)
**Yönetici** PowerShell penceresinde:

```powershell
.\install_service.ps1
```

Kaldırmak için:

```powershell
.\uninstall_service.ps1
```

Servisi herhangi bir **Yönetici CMD** penceresinden yönetmek için:

```bat
darknet              :: Masaüstü arayüzünü açar
darknet start        :: Arka plan servisini başlatır
darknet stop         :: Arka plan servisini durdurur
darknet restart      :: Arka plan servisini yeniden başlatır
```

Web arayüzüne doğrudan tarayıcıdan da erişebilirsiniz: `http://127.0.0.1:8765`

### 3. Yerel Ağ DNS Proxy Kullanımı (Opsiyonel)
Tüm LAN cihazlarının (telefonlar, tabletler, diğer PC'ler) DNS sorgularını Web Activities altında görmek için:
1. DARKNET'in çalıştığı bilgisayara yerel ağınızda sabit (statik) bir IPv4 adresi verin.
2. Web Activities sekmesinden **DNS Proxy Başlat** butonuna basın (UDP + TCP 53, yalnızca `LocalSubnet`).
3. Modem / Router arayüzünde **LAN → DHCP** bölümüne gidip:
   - **Birincil DNS:** DARKNET bilgisayarınızın yerel IP adresi
   - **İkincil DNS:** Modem/Router IP adresiniz *(bilgisayar kapalıyken internet kesilmemesi için)*

### 4. Taşınabilir `.exe` Derleme (Opsiyonel)
```powershell
.\backend\.venv\Scripts\pip.exe install pyinstaller
powershell -ExecutionPolicy Bypass -File .\build_exe.ps1
```
Çıktı `release\DARKNET.exe` olarak oluşturulur.

---

## Ortam Değişkenleri

| Değişken | Varsayılan | Açıklama |
|---|---|---|
| `DARKNET_HOST` | `127.0.0.1` | FastAPI dinleme adresi |
| `DARKNET_PORT` | `8765` | HTTP / WebSocket portu |
| `DARKNET_DATA` | `backend/data` | SQLite veritabanı (`darknet.db`) ve `oui.csv` klasörü |

---

## Gizlilik ve Güvenlik Notu

- `.gitignore` dosyası `backend/data/*.db*`, `backend/.venv/`, `frontend/node_modules/`, `frontend/dist/`, `release/` ve `installers/*.exe` dosyalarını otomatik olarak hariç tutar; yerel ağ geçmişiniz ve veritabanınız GitHub'a yüklenmez.
- Lisans: [MIT](LICENSE)
