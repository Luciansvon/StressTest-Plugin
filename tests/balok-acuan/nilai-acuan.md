# Nilai Acuan Lendutan dan Tegangan Balok (`KASUS-01-PAPAN-KANTILEVER`)

> **Status dokumen:** Draf Tahap 1 — **Bagian Rumus Tangan selesai**. Kolom pembanding Autodesk Inventor (`#15`) dan penguncian batas toleransi resmi masih menunggu berkas `tests/balok-acuan/pembanding-inventor.md` sebelum Issue `#4` ditutup.

Dokumen ini mencatat perhitungan acuan analitik untuk skenario resmi pada [kasus-uji.md](kasus-uji.md) dengan model [papan-test.skp](papan-test.skp), mengikuti aturan pada [panduan pengujian](../README.md) dan [roadmap pengembangan](../../docs/ROADMAP.md).

---

## 1. Ringkasan Masukan (`KASUS-01-PAPAN-KANTILEVER`)

| Parameter | Nilai | Satuan |
| --- | --- | --- |
| Panjang bentang ($L$, sumbu X) | `1381` | `mm` |
| Lebar papan ($b$, sumbu Y) | `994` | `mm` |
| Tebal papan ($h$, sumbu Z) | `20` | `mm` |
| Modulus elastis ($E$) | `9858` | `MPa` (`N/mm²`) |
| Rasio Poisson ($\nu$) | `0.35` | *(tanpa satuan)* |
| Modulus geser turunan ($G$) | `3651.11` | `MPa` (`N/mm²`) |
| Batas kuat lentur acuan ($f_{m,k}$) | `35` | `MPa` (`N/mm²`) |
| Massa jenis ($\rho$) | `680` | `kg/m³` |
| Tumpuan | Jepit penuh di `X = 0 mm` | — |
| Gaya beban total ($F$) | `150` arah `-Z` di `X = 1381 mm` | `N` |
| Berat sendiri (gravitasi) | Dinonaktifkan pada uji dasar Tahap 1 | — |

---

## 2. Langkah Perhitungan Rumus Tangan

### 2.1 Sifat Penampang Persegi Panjang

- **Luas penampang ($A$):**
  $$A = b \cdot h = 994 \times 20 = 19{.}880{,}00\text{ mm}^2$$
- **Momen inersia terhadap sumbu lentur ($I$):**
  $$I = \frac{b \cdot h^3}{12} = \frac{994 \times 20^3}{12} = 662{.}666{,}67\text{ mm}^4$$
- **Jarak serat terluar ($c$):**
  $$c = \frac{h}{2} = \frac{20}{2} = 10\text{ mm}$$
- **Modulus penampang ($W$):**
  $$W = \frac{I}{c} = \frac{b \cdot h^2}{6} = \frac{994 \times 20^2}{6} = 66{.}266{,}67\text{ mm}^3$$
- **Rasio geometri papan:**
  - $L / b = 1381 / 994 \approx 1{,}39$ (pelat lebar)
  - $L / h = 1381 / 20 = 69{,}05$ (pelat tipis)

### 2.2 Momen Lentur dan Gaya Geser Maksimum di Pangkal Jepit (`X = 0 mm`)

- **Gaya geser maksimum ($V_{\max}$):**
  $$V_{\max} = F = 150\text{ N}$$
- **Momen lentur maksimum ($M_{\max}$):**
  $$M_{\max} = F \cdot L = 150 \times 1381 = 207{.}150{,}00\text{ N}\cdot\text{mm} = 207{,}15\text{ N}\cdot\text{m}$$

### 2.3 Lendutan Ujung Bebas (`X = 1381 mm`)

1. **Rumus balok ramping Euler–Bernoulli (batas atas analitik):**
   $$\delta_{\text{balok}} = \frac{F \cdot L^3}{3 \cdot E \cdot I} = \frac{150 \times 1381^3}{3 \times 9858 \times 662{.}666{,}67} = 20{,}1589\text{ mm} \approx \mathbf{20{,}16\text{ mm}}$$

2. **Batas bawah pelat lebar (efek kekakuan Poisson $1 - \nu^2$):**
   Karena jepitan penuh di pangkal menahan lengkungan melintang (*anticlastic curvature*) pada papan yang cukup lebar ($L/b = 1{,}39$), kekakuan lentur efektif meningkat sebesar faktor $\frac{1}{1 - \nu^2}$ dengan $1 - 0{,}35^2 = 0{,}8775$:
   $$\delta_{\text{pelat}} = \delta_{\text{balok}} \cdot (1 - \nu^2) = 20{,}1589 \times 0{,}8775 = 17{,}6894\text{ mm} \approx \mathbf{17{,}69\text{ mm}}$$

3. **Kontribusi deformasi geser melintang Timoshenko ($\kappa = 5/6$):**
   $$\delta_{\text{geser}} = \frac{F \cdot L}{\kappa \cdot G \cdot A} = \frac{150 \times 1381}{(5/6) \times 3651{,}11 \times 19{.}880} = 0{,}0034\text{ mm}$$
   Kontribusi geser hanya sekitar `0,02%` dari lendutan lentur sehingga dapat diabaikan pada papan setipis ini ($L/h = 69{,}05 \gg 10$).

> **Perkiraan posisi hasil elemen hingga 3D (`#15` & `#20`):** Pada simulasi 3D dengan pangkal terjepit penuh dan dua tepi panjang bebas, lendutan ujung rata-rata diperkirakan berada di rentang **`17,69 mm` hingga `20,16 mm`**.

### 2.4 Tegangan Maksimum dan Faktor Keamanan di Pangkal Jepit (`X = 0 mm`)

- **Tegangan lentur maksimum nominal ($\sigma_{\max}$):**
  $$\sigma_{\max} = \frac{M_{\max} \cdot c}{I} = \frac{6 \cdot F \cdot L}{b \cdot h^2} = \frac{207{.}150 \times 10}{662{.}666{,}67} = 3{,}1260\text{ MPa} \approx \mathbf{3{,}13\text{ MPa}}$$
- **Tegangan geser maksimum nominal pada sumbu netral ($\tau_{\max}$):**
  $$\tau_{\max} = \frac{3 \cdot V_{\max}}{2 \cdot A} = \frac{3 \times 150}{2 \times 19{.}880} = 0{,}0113\text{ MPa}$$
- **Faktor keamanan lentur terhadap batas acuan $f_{m,k} = 35\text{ MPa}$:**
  $$\text{SF} = \frac{f_{m,k}}{\sigma_{\max}} = \frac{35}{3{,}1260} \approx \mathbf{11{,}20\times}$$
  *(Status **AMAN**, masih berada sangat jauh di dalam rentang elastis linear.)*

> **Catatan perbandingan 3D (`#15`):** Pada model 3D berujung jepit kaku, tegangan *von Mises* lokal di sudut-sudut tepi jepitan (`X = 0, Y = 0` dan `X = 0, Y = 994`) lazim muncul lebih tinggi daripada tegangan nominal balok `3,13 MPa` akibat efek sudut jepit penuh dan rasio Poisson. Selisih antara tegangan nominal jauh-sudut dan tegangan puncak sudut akan dicatat jujur saat membandingkan hasil Autodesk Inventor (`#15`).

---

## 3. Tabel Perbandingan Tiga Arah

| Metrik Uji | Rumus Tangan (Balok / Pelat Lebar) | Autodesk Inventor (`#15`) | StressTest Plugin (`#20`) |
| --- | --- | --- | --- |
| **Lendutan ujung maksimum (mm)** | `20,16 mm` *(batas atas)* · `17,69 mm` *(batas bawah pelat)* | *Menunggu hasil `#15`* | *Menunggu hasil `#20`* |
| **Tegangan maksimum (MPa)** | `3,13 MPa` *(lentur nominal pangkal)* | *Menunggu hasil `#15`* | *Menunggu hasil `#20`* |
| **Faktor keamanan terhadap `35 MPa`** | `11,20×` *(AMAN)* | *Menunggu hasil `#15`* | *Menunggu hasil `#20`* |

---

## 4. Batas Toleransi Resmi

- **Status:** *Belum dikunci.*
- Batas toleransi resmi (persentase selisih lendutan ujung dan tegangan antara mesin hitung plugin terhadap Autodesk Inventor serta rumus tangan) akan ditetapkan bersama setelah hasil simulasi `tests/balok-acuan/pembanding-inventor.md` (`#15`) masuk dan dibandingkan pada tabel di atas.
