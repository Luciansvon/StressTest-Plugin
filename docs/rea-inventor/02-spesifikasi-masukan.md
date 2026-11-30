# REA Tahap 2 — Spesifikasi Masukan: Bahan, Tumpuan, dan Beban Autodesk Inventor

> **Isu GitHub:** `#13` · **Cabang PR target:** `rea/inventor-masukan-analisis`  
> **Status:** Draf kerangka awal (menunggu verifikasi langsung dialog *Material*, *Constraint*, dan *Load* di Autodesk Inventor Professional 2025 beserta tangkapan layar pada PR).  
> **Rujukan kasus uji:** [Skenario beban papan acuan (`KASUS-01-PAPAN-KANTILEVER`)](../../tests/balok-acuan/kasus-uji.md) · [Indeks REA Inventor](README.md) · `01-peta-modul-dan-alur.md` (`#12`)

---

## 1. Identitas Lingkungan

- **Perangkat lunak:** Autodesk Inventor Professional 2025 (`2025.5 Update`, build `29.50.49800.0000`, Bahasa Inggris).
- **Lingkungan simulasi:** *Stress Analysis — Static Analysis* bawaan edisi Professional (`autodesk.simulationstressanalysis.inventor.addin`).
- **Sistem operasi:** Windows 11 Home Single Language 64-bit (build `26200`).
- **Tujuan dokumen:** Mengidentifikasi masukan wajib pada Inventor (sifat bahan, jenis tumpuan, dan jenis beban) beserta satuan bakunya untuk mengunci spesifikasi panel **Bahan & Beban** di SketchUp (`#17`) dan kontrak data mesin hitung (`#16`). Strukturnya juga selaras dengan pemisahan templat laporan bawaan Inventor (`Design Data\Simulation\Report\`): `Material`, `Constraint`, `Load`, `Contact`, `Shell`, dan `ReactionForces` — mengonfirmasi bagian utama skema kontrak data `#16`.

---

## 2. Temuan Inti: Masukan Wajib Analisis Statis Linear

### 2.1 Sifat Bahan Wajib (*Material Properties*)

Pada studi *Static Analysis* linear elastis di Autodesk Inventor, setiap komponen padat harus memiliki definisi material yang lengkap. Apabila nilai bawaan pustaka Inventor tidak cocok (misalnya untuk material khusus seperti multipleks/kayu rekayasa), pengguna memakai *Override Material* atau membuat *Custom Material* dengan parameter wajib berikut:

| Parameter di Inventor | Simbol | Satuan Tampilan Umum di Inventor | Satuan Baku Dokumen StressTest | Fungsi dalam Perhitungan FEA | Nilai Acuan `Multipleks 20 mm` (`#3`) |
| --- | --- | --- | --- | --- | --- |
| **Young's Modulus** *(Modulus Elastis)* | $E$ | `MPa` atau `GPa` | `MPa` (`N/mm²`) | Menentukan kekakuan aksial/lentur ($[K]$) dan besar lendutan ($\delta$) | `9858 MPa` |
| **Poisson's Ratio** *(Rasio Poisson)* | $\nu$ | *(tanpa satuan / ul)* | *(tanpa satuan)* | Menentukan kontraksi lateral dan menurunkan modulus geser $G = \frac{E}{2(1+\nu)}$ | `0.35` *(menghasilkan $G \approx 3651.11\text{ MPa}$)* |
| **Shear Modulus** *(Modulus Geser — opsional/turunan)* | $G$ | `MPa` | `MPa` (`N/mm²`) | Kekakuan geser; pada material isotropik dihitung otomatis dari $E$ dan $\nu$ | `3651.11 MPa` *(turunan)* |
| **Yield Strength / Ultimate Tensile Strength** | $\sigma_y$ / $f_{m,k}$ | `MPa` | `MPa` (`N/mm²`) | Menjadi pembagi untuk menghitung **Safety Factor** dan menentukan status aman | `35 MPa` *(batas kuat lentur acuan EN 636)* |
| **Density** *(Massa Jenis)* | $\rho$ | `g/cm³` atau `kg/m³` | `kg/m³` (`1 kg/m³ = 10⁻⁹ kg/mm³` atau `10⁻⁶ g/mm³`) | Wajib hanya bila beban **Gravity** atau analisis modal aktif | `680 kg/m³` (`0.68 g/cm³`) |

> **Catatan kesesuaian satuan:** Inventor dapat menampilkan tegangan dalam `MPa` atau `psi` dan massa jenis dalam `g/cm³` tergantung templat dokumen (`Standard(mm).ipt` vs `Standard(in).ipt`). Untuk mencegah kesalahan skala faktor `1000×` atau `25.4×`, kontrak data **StressTest Plugin** mewajibkan konversi ke satu set satuan internal baku: **`mm`**, **`N`**, **`MPa` (`N/mm²`)**, dan **`kg/m³`**.

### 2.2 Jenis Tumpuan Utama (*Constraints*)

Tumpuan mendefinisikan permukaan, tepi, atau titik yang ditahan agar benda tidak mengalami gerak benda kaku (*rigid body motion*) saat solver menyusun persamaan kesetimbangan.

| Jenis Tumpuan di Inventor | Target Geometri | Derajat Kebebasan yang Ditahan | Perilaku Fisik & Contoh Penggunaan |
| --- | --- | --- | --- |
| **Fixed Constraint** *(Jepit Penuh)* | Face, Edge, atau Vertex | Seluruh translasi ($u_x = u_y = u_z = 0$) pada simpul target; pada bidang 3D otomatis menahan rotasi penampang | Pangkal papan kantilever yang dijepit/ditanam ke dinding (`X = 0 mm` pada `KASUS-01-PAPAN-KANTILEVER`). |
| **Pin Constraint** *(Engsel / Pin)* | Cylindrical Face (permukaan silinder lubang/poros) | Arah radial ditahan ($u_r = 0$); arah aksial & tangensial dapat dipilih bebas atau ditahan | Sambungan baut, engsel pintu kabinet, atau dudukan poros berputar. |
| **Frictionless Constraint** *(Geser Tanpa Gesekan)* | Planar atau Cylindrical Face | Hanya komponen normal permukaan ($u_n = 0$); bebas bergeser di sepanjang bidang/bidang singgung | Bidang simetri model, atau benda yang bersandar di atas permukaan rata tanpa gesekan. |

> **Catatan untuk model papan acuan:** Pada uji pembanding `#15`, tumpuan yang dipakai adalah **`Fixed Constraint`** pada seluruh permukaan sisi pendek pangkal papan (`X = 0 mm`, ukuran `994 × 20 mm`).

### 2.3 Jenis Beban Utama (*Loads*)

| Jenis Beban di Inventor | Target Geometri | Satuan Umum | Definisi Arah & Opsi Penting |
| --- | --- | --- | --- |
| **Force** *(Gaya Terpusat/Merata)* | Face, Edge, atau Vertex | `N` (Newton) | Dapat diatur normal terhadap bidang atau menggunakan komponen vektor $(F_x, F_y, F_z)$ dalam koordinat global. Pada `KASUS-01`: `150 N` arah `-Z`. |
| **Pressure** *(Tekanan Merata)* | Face | `MPa` (`N/mm²`) atau `kPa` | Selalu bekerja tegak lurus (normal) terhadap luas permukaan terpilih; total gaya bergantung pada luas bidang ($F = P \times A$). |
| **Moment** *(Momen Puntir / Lentur)* | Face | `N·mm` atau `N·m` | Menerapkan torsi atau momen lentur pada permukaan terpilih berdasarkan sumbu arah. |
| **Gravity** *(Berat Sendiri / Gravitasi)* | Seluruh model | `mm/s²` atau `m/s²` (`9.81 m/s²`) | Mengalikan massa jenis material ($\rho$) dengan percepatan gravitasi pada arah sumbu tertentu (`-Z`). Dinonaktifkan pada uji dasar Tahap 1. |
| **Bearing Load / Remote Force** *(Lanjutan)* | Cylindrical Face / Face + koordinat luar | `N` | Distribusi beban setengah-silinder pada lubang poros (*Bearing*) atau gaya dari titik eksentrik di luar geometri (*Remote Force*). |

---

## 3. Implikasi untuk StressTest SketchUp: Pemilahan Ruang Lingkup

Untuk menjaga **Versi 1** StressTest Plugin tetap fokus, mudah dipakai di SketchUp, dan tervalidasi penuh terhadap `KASUS-01-PAPAN-KANTILEVER` (`#4`, `#15`, `#20`), masukan dipilah sebagai berikut:

| Kategori | Fitur / Parameter | Ruang Lingkup | Alasan & Keterangan Teknis |
| --- | --- | --- | --- |
| **Material** | Model elastis linear isotropik ($E$, $\nu$, batas kuat, $\rho$) | **Wajib Versi 1** | Cukup untuk memodelkan papan acuan & validasi 3 arah (`#4`, `#15`, `#20`). |
| **Material** | Katalog bahan siap pakai (`Multipleks 20 mm`, kayu umum, MDF) | **Wajib Versi 1** | Pengguna SketchUp tidak harus hafal nilai $E$ dan $\nu$ secara manual. |
| **Material** | Input kustom $E$, $\nu$, batas kuat oleh pengguna | **Tahap Berikutnya** | Ditambahkan setelah katalog bawaan dan validasi satuan stabil. |
| **Material** | Model material ortotropik (serat kayu $E_L \neq E_T$) & non-linear/retak | **Tahap Berikutnya** | Memerlukan penentuan orientasi sumbu serat tiap grup dan studi kelayakan `#22`. |
| **Tumpuan** | Jepit Penuh (`Fixed Constraint`) pada **Bidang (*Face*)** | **Wajib Versi 1** | Menahan seluruh perpindahan di bidang pangkal; langsung cocok dengan alat pilih 3D `#17`. |
| **Tumpuan** | Engsel (`Pin`), Geser (`Frictionless`), dan Tumpuan Garis/Titik | **Tahap Berikutnya** | Membutuhkan klasifikasi geometri silinder/simetri dan aturan DOF tambahan di solver. |
| **Beban** | Gaya (`Force` dalam `N`) arah vertikal `-Z` atau normal bidang pada **Tepi/Bidang** | **Wajib Versi 1** | Menutup skenario `KASUS-01` (`150 N` arah `-Z`) dan kasus beban meja/rak sederhana. |
| **Beban** | Gaya vektor bebas 3 sumbu $(F_x, F_y, F_z)$ & Tekanan (`Pressure` dalam `MPa`) | **Tahap Berikutnya** | Bermanfaat untuk beban miring/permukaan luas setelah alur dasar stabil. |
| **Beban** | Momen (`Moment`), Gravitasi (*toggle* aktif/nonaktif), *Bearing*, *Remote Force* | **Tahap Berikutnya** | Gravitasi tetap **nonaktif** secara bawaan pada uji dasar Tahap 1 agar seragam dengan `#3` & `#4`. |
| **Kontak** | Analisis multi-komponen terikat (*Bonded Contact* / sambungan furnitur) | **Tahap Berikutnya** | Versi 1 memproses **1 Group / Component** utuh terlebih dahulu sesuai `#8` & `#17`. |

---

## 4. Daftar Periksa Bukti (Untuk Lampiran PR `#13`)

Sebelum mengajukan PR ke cabang `rea/inventor-masukan-analisis`, lengkapi tangkapan layar dari Autodesk Inventor Professional 2025:

- [ ] Tangkapan layar dialog **`Material` / `Assign Materials`** dan tab sifat mekanik (*Young's Modulus*, *Poisson's Ratio*, *Yield Strength*, *Density*) beserta satuannya.
- [ ] Tangkapan layar dialog **`Fixed Constraint`**, **`Pin Constraint`**, dan **`Frictionless Constraint`**.
- [ ] Tangkapan layar dialog **`Force`**, **`Pressure`**, **`Moment`**, dan **`Gravity`** (menunjukkan opsi arah vektor dan satuan input).
- [ ] Tangkapan layar contoh penandaan tumpuan + beban pada model uji di viewport Inventor 2025.

### Kepatuhan Batas Aman REA

Dokumen ini hanya mendokumentasikan definisi parameter teknik, satuan baku, dan perilaku fungsional masukan di Inventor sebagai spesifikasi desain StressTest Plugin. Tidak ada materi berhak cipta, pustaka material biner, maupun kode sumber milik Autodesk yang disalin ke repositori.
