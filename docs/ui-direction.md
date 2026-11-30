# Arah Tampilan Panel StressTest Plugin

Ditetapkan pada **30 November 2026** sebagai acuan desain antarmuka panel samping **StressTest Plugin** di SketchUp Desktop (kompatibel mulai SketchUp 2025 hingga 2027).

![Acuan arah tampilan panel StressTest](assets/ui-direction-preview.jpg)

## Karakteristik Visual Utama

- **Gaya:** Kaca buram tembus pandang dan efek kaca cair modern (*glassmorphism / liquid glass*), dengan sudut membulat halus, bayangan lembut, serta tepi kaca tipis berkilau.
- **Tata letak:** Panel samping vertikal mengambang (lebar sekitar `340–380 px`) dengan jarak antar-bagian yang lega dan susunan kartu rapi.
- **Tema warna:** Mode terang sebagai tampilan bawaan (latar terang mutiara dengan aksen biru cerah untuk tombol aksi utama dan indikator hijau untuk status aman), dilengkapi tombol sakelar mode terang/gelap di pojok kanan atas.
- **Tipografi:** Huruf tanpa kait yang bersih dan modern; angka ukuran serta hasil analisis dibuat besar dan tegas agar mudah dipindai mata saat bekerja di SketchUp.

## Struktur 4 Bagian Panel

1. **Objek & Ukuran**
   - Lencana jenis dan nama benda terpilih (contoh: `Grup • papan-test`) beserta tombol **Cek Ulang**.
   - Tiga kartu ukuran sejajar untuk **Panjang**, **Lebar**, dan **Tebal** dalam satuan `mm`.
2. **Bahan & Beban**
   - Pemilih bahan (contoh: `Multipleks 20 mm`).
   - Pemilih jenis tumpuan (contoh: `Jepit Satu Ujung`).
   - Kolom masukan gaya beban dalam satuan newton (`N`).
3. **Hasil Analisis**
   - Dua kartu angka sejajar untuk **Tegangan Maksimum** (`MPa`) dan **Lendutan Ujung** (`mm`), masing-masing disertai lencana status (contoh: `AMAN`).
4. **Putar Simulasi & Aksi**
   - Bilah penggeser simulasi beserta tombol putar dan jeda.
   - Tombol aksi utama berwarna biru cerah bertuliskan **Jalankan Analisis**.

## Catatan Implementasi di SketchUp 2025–2027

- Panel dibangun menggunakan `UI::HtmlDialog` (mesin peramban Chromium bawaan SketchUp 2025/2027).
- Karena bingkai jendela `UI::HtmlDialog` pada Windows memiliki latar jendela tersendiri yang tidak langsung menembus kanvas 3D SketchUp di belakangnya, efek kaca cair diwujudkan melalui latar gradasi lembut di dalam panel agar kartu-kartu kaca buram di atasnya tetap terasa berlapis, bercahaya, dan modern.
- Pembangunan antarmuka mengikuti tahapan pada [roadmap pengembangan](ROADMAP.md): tahap awal berfokus pada pembacaan data nyata **Objek & Ukuran** serta sakelar tema tanpa menampilkan angka analisis palsu sebelum mesin hitung siap.
