# lsblk_plus

An enhanced, interactive, and multilingual terminal wrapper for `lsblk` on Linux. Designed for clearer block-device inspection with visual row/column highlighting, group spacing, and quick clipboard actions.

*(Türkçe açıklama aşağıdadır / Turkish description is below)*

---

## ✨ Features

- **Interactive Navigation:** Move smoothly across devices and columns with full-row selection and active cursor-column highlighting.
- **Enhanced Readability:** Built-in group row spacing in standard view and customizable empty-column toggling.
- **Quick Clipboard Actions:** Copy the active cell/column (`c`) or the entire selected row (`C`) directly to the clipboard.
- **Color Customization:** Toggle color modes on the fly (`r`).
- **Standard Flag Support:** Supports familiar flags including `-h`, `--help`, `-J` (JSON output), and grid view (`-g`), with clear error reporting for missing block devices.
- **Multilingual Interface:** Native support for English (`en`), Turkish (`tr`), Chinese (`cn`), Japanese (`jp`), and Korean (`ko`).

## 🚀 Installation

Clone the repository and run the installer script:

```bash
git clone https://github.com/CyberMan571/lsblk_plus.git
cd lsblk_plus
chmod +x install.sh lsblk_plus
sudo ./install.sh
```



# 🇹🇷 Tükrçe (Turkish)

# lsblk_plus

`lsblk_plus`, Linux sistemlerde blok aygıtlarını (diskler, bölümler, bağlama noktaları) çok daha okunaklı, etkileşimli ve görsel olarak zenginleştirilmiş bir arayüzle incelemenizi sağlayan gelişmiş bir `lsblk` kabuğudur (wrapper).

---

## ✨ Öne Çıkan Özellikler

- **Etkileşimli Gezinme:** Satır bazlı tam vurgulama ve imlecin bulunduğu aktif sütunu koyu tonla öne çıkarma özelliği.
- **Gelişmiş Okunabilirlik:** Normal görünümde disk grupları arası otomatik boşluklandırma ve boş sütunları tek tuşla gizleme/gösterme.
- **Hızlı Pano Kopyalama:** İmlecin üzerindeki hücre/sütun değerini (`c`) veya seçili satırın tamamını (`C`) doğrudan sistem panosuna kopyalama.
- **Renk Özelleştirme:** Çalışma anında renk modlarını anlık olarak açıp kapatma (`r`).
- **Standart Parametre ve Hata Desteği:** `-h`, `--help`, `-J` (JSON çıktısı) ve tablo (`-g`) görünümü gibi standart parametreleri destekler; mevcut olmayan aygıt sorgularında boş ekran yerine anlaşılır hata mesajı (`No such block device`) üretir.
- **Çoklu Dil Desteği:** Türkçe (`tr`), İngilizce (`en`), Çince (`cn`), Japonca (`jp`) ve Korece (`ko`) dil dosyaları dahildir ve CLI üzerinden dil seçimi yapılabilir.

---

## 🚀 Kurulum

Depoyu bilgisayarınıza klonlayın ve kurulum betiğini çalıştırın:

```bash
git clone https://github.com/CyberMan571/lsblk_plus.git
cd lsblk_plus
chmod +x install.sh lsblk_plus
sudo ./install.sh
```
