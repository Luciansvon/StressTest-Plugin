# REA Data Material Autodesk Inventor

Pada papan acuan, Inventor membaca **material kustom isotropik yang tersimpan di part**. Nilai yang dilaporkan adalah `E = 9858 MPa`, `ν = 0,35`, `G = 3651,11 MPa`, dan `ρ = 680 kg/m³`. Kedua laporan Inventor juga memuat `35 MPa` untuk *Yield Strength* dan *Ultimate Tensile Strength*. Nilai `35 MPa` berasal dari kuat lentur yang ditetapkan untuk benchmark. [Skenario uji](../../tests/balok-acuan/kasus-uji.md#3-material-acuan-dan-sumber-data-elastis) · [Hasil Inventor](../../tests/balok-acuan/pembanding-inventor.md)

Pemeriksaan dilakukan pada **Inventor Professional 2025.5, build 498, Windows 11**. Data dibaca lewat API COM dari dua pustaka lokal dan salinan `artifacts/papan-test-1381x994x20.ipt`. Nilai studi diperiksa terhadap `artifacts/mesh1-report.html`, `artifacts/mesh2-report.html`, dan tangkapan layar `artifacts/screenshots/04-material-assign-dialog.png`.

## Dari pustaka ke simulasi

1. **Pustaka.** *Material Browser* menampilkan entri material dari pustaka proyek (`.adsklib`). Satu material merujuk ke `PhysicalPropertiesAsset` untuk data fisik dan ke `AppearanceAsset` untuk tampilan. Beberapa entri material bisa berbagi satu aset fisik. [Autodesk, pustaka material](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-Help/files/GUID-5953AE40-331A-43DC-9E9D-DE8775B4ED93.htm) · [Autodesk API, MaterialAsset](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-API/files/MaterialAsset.htm)
2. **Part.** `PartDocument.ActiveMaterial` memberi material yang ditetapkan pada part. Pada `.ipt` acuan, nama material aktif adalah `Multipleks 20 mm (Acuan Tahap 1)`, aset fisiknya bernama `Steel(1)`, dan *appearance*-nya `Plate`. Kategori `Metal`, subkelas `Steel`, dan field arah `structural_Young_modulus_X = 210000000 kPa` masih tercatat. Field Young isotropik `structural_Young_modulus` berisi `9858000 kPa`, sesuai angka yang dicetak pada kedua laporan. Ini menunjukkan pentingnya membaca `Behavior` dan field yang sesuai dengan model material. [Autodesk API, ActiveMaterial](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-API/files/PartDocument_ActiveMaterial.htm)
3. **Studi.** Pada bukti dialog *Assign Materials*, kolom *Override Material* memakai `(As Defined)` dan *Safety Factor* memakai `Yield Strength`. `(As Defined)` mengikuti material part. Penggantian di kolom *Override Material* berlaku per studi. Perintah *Promote Materials* menerapkan penggantian ke part. Gunakan laporan studi untuk mengecek material efektif, terutama jika ada *override*. [Autodesk, Assign materials for simulation](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-Help/files/GUID-BA67E8B9-6925-4079-A853-57B68EF6D342.htm)

## Field fisik yang terbaca

| Properti | Key pada `PhysicalPropertiesAsset` | Nilai COM papan acuan | Nilai di laporan |
| --- | --- | ---: | ---: |
| Perilaku | `structural_Behavior` | `structural_isotropic` | — |
| Young’s Modulus | `structural_Young_modulus` | `9858000 kPa` | `9,858 GPa` |
| Poisson’s Ratio | `structural_Poisson_ratio` | `0,35` | `0,35 ul` |
| Shear Modulus | `structural_Shear_modulus` | `3651110 kPa` | `3,65111 GPa` |
| Density | `structural_Density` | `680 kg/m³` | `0,68 g/cm³` |
| Yield Strength | `structural_Minimum_yield_stress` | `35000 kPa` | `35 MPa` |
| Ultimate Tensile Strength | `structural_Minimum_tensile_strength` | `35000 kPa` | `35 MPa` |

- **Kekakuan.** Untuk isotropik linear, `E` dan `ν` menentukan konstanta elastis. Rumus `G = E / (2(1 + ν))` menghasilkan `3651,111… MPa`, sesuai dengan `G` pada laporan. Inventor mendokumentasikan Stress Analysis bawaan untuk material isotropik. [Autodesk, About Stress Analysis](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-Help/files/GUID-61F01A5D-7E54-45A1-9698-7BB11F0AEE94.htm)
- **Massa.** API part memberi volume `27454,28 cm³` dan massa `18,6689104 kg`. Perkalian `0,02745428 m³ × 680 kg/m³` menghasilkan massa yang sama. Inventor mensyaratkan densitas positif pada material simulasi. Untuk benchmark statis, gravitasi dimatikan sehingga densitas dipakai untuk massa part dan gaya yang diterapkan tetap `150 N`. [Autodesk, syarat material simulasi](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-Help/files/GUID-BA67E8B9-6925-4079-A853-57B68EF6D342.htm) · [Kondisi benchmark](../../tests/balok-acuan/kasus-uji.md#5-gaya-beban-dan-asumsi-uji-dasar)
- **Faktor keamanan.** Pilihan `Yield Strength` memakai batas luluh sebagai pembilang dan von Mises sebagai penyebut. Untuk Mesh 2, `35 / 3,06890 ≈ 11,4047`, sama dengan laporan. Pilihan `Ultimate Tensile Strength` memakai tegangan utama sesuai kondisi tegangan, sehingga pilihan kriteria perlu disimpan bersama nilai batas. Benchmark memakai kuat lentur `35 MPa` sebagai batas pembanding pada jalur *Yield Strength*. [Autodesk, kriteria Safety Factor](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-Help/files/GUID-BA67E8B9-6925-4079-A853-57B68EF6D342.htm) · [Angka Mesh 2](../../tests/balok-acuan/pembanding-inventor.md#3-hasil-simulasi-2-tingkat-kerapatan-jaring-uji-konvergensi)

## Sampel pustaka lokal

Pada instalasi yang diperiksa, pustaka aktif **Inventor Material Library** berisi **74** entri material, dengan **5** entri kategori *Wood*. **Autodesk Material Library** memuat **351** entri material, dengan **31** entri *Wood*. Dari 31 entri itu, 29 bertipe ortotropik dan dua bertipe isotropik. Angka ini menghitung entri material per pustaka. Pustaka **Autodesk Appearance Library** yang diperiksa memiliki **0** entri material.

Angka di bawah berasal dari field fisik tanpa indeks arah dan sudah dikonversi ke satuan StressTest. Untuk baris ortotropik, komponen arah dan orientasi material harus diperiksa sebelum digunakan.

| Pustaka dan entri | Aset fisik | Perilaku | E (MPa) | ν | ρ (kg/m³) | Yield / UTS (MPa) |
| --- | --- | --- | ---: | ---: | ---: | ---: |
| Autodesk · `Plywood, Finish` dan `Plywood, Sheathing` | `Plywood` | Ortotropik | 7700 | 0,25 | 552 | 18 / 18 |
| Autodesk · `MDF Medium Density Fiberboard` dan `Particleboard` | `Particle Board` | Isotropik | 2400 | 0,25 | 800 | 7,72 / 7,72 |
| Autodesk · `Teak` | `Teak` | Ortotropik | 12100 | 0,0001 | 592 | 0,00001 / 0,00001 |
| Inventor · `Wood (Birch)` | `Wood - Birch` | Ortotropik | 10300 | 0,0001 | 550 | 56,3 / 6,3 |
| Inventor · `Steel` | `Steel` | Isotropik | 210000 | 0,30 | 7850 | 207 / 345 |

Kedua entri plywood memiliki nilai fisik identik dan nama tampilan aset `Plywood`. Masing-masing punya ID aset tersendiri. Data plywood memuat `G_X = 550 MPa` dan `G_Y = G_Z = 160 MPa`. MDF dan particleboard juga memiliki nilai fisik identik dengan ID aset tersendiri. Nilai `G` tersimpan adalah `0,01 kPa`. Dari `E` dan `ν` yang tersimpan, hubungan isotropik memberi **`960 MPa`**. Pada `Teak`, field kuat lentur kayu `structural_wood_Bending` bernilai sekitar `101,60 MPa` dan tercatat terpisah dari Yield/UTS. Periksa model, konsistensi angka, dan jenis kekuatan saat mengambil data pustaka untuk katalog.

Entri CAD `Generic` pada pustaka aktif memiliki Yield Strength dan UTS sebesar `0 MPa`. Inventor mensyaratkan Yield Strength positif untuk material simulasi. [Autodesk, validasi material](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-Help/files/GUID-BA67E8B9-6925-4079-A853-57B68EF6D342.htm)

## Pemetaan ke StressTest

Untuk benchmark papan, data COM dan laporan cocok dengan preset `multipleks_20` pada `MaterialCatalog`. Berikut objek `material` untuk kontrak v1. [Preset MaterialCatalog](https://github.com/Luciansvon/StressTest-Plugin/blob/65117c26a6a78107ec3697d94425122969c50c16/src/luciansvon_stress_test/material_catalog.rb) · [Usulan kontrak v1](https://github.com/Luciansvon/StressTest-Plugin/pull/44)

```json
{
  "id": "multipleks_20",
  "name": "Multipleks 20 mm",
  "model_type": "isotropic",
  "elastic_modulus_mpa": 9858.0,
  "poisson_ratio": 0.35,
  "bending_strength_mpa": 35.0,
  "density_kg_m3": 680.0
}
```

- Pada model isotropik linear, kirim `E` dan `ν` ke solver. Gunakan `G` sebagai cek silang. Validasi model material dan satuan sebelum menulis input solver.
- Simpan kuat lentur, batas luluh, dan kuat tarik ultimit sebagai besaran berbeda saat katalog diperluas. Untuk benchmark, proyek mengambil kuat lentur `35 MPa` lalu memasukkan angka yang sama pada dua kolom kekuatan Inventor. Preset Jati dan MDF di StressTest berstatus acuan umum proyek.
- Untuk setiap preset, cantumkan asal nilai, model material, dan kondisi penerapan. `DisplayName`, kategori, visual, atau nama aset hanya membantu identifikasi. Kasus `Steel(1)` pada part acuan menunjukkan bahwa isian fisik dan `Behavior` perlu diperiksa langsung.

## Cara memeriksa ulang

1. Di UI, buka *Material Browser* untuk pustaka dan detail fisik. Untuk material yang dipakai solver, buka **Stress Analysis → Assign Materials** lalu periksa kolom material asli, *override*, dan kriteria *Safety Factor*. Cocokkan angka dengan bagian *Material(s)* di laporan studi. [Autodesk, material dan appearance](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-Help/files/GUID-010715A3-2090-4482-85FE-142BBB239140.htm) · [Autodesk, material simulasi](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-Help/files/GUID-BA67E8B9-6925-4079-A853-57B68EF6D342.htm)
2. Lewat COM, katalog dapat dibaca dari `Application.AssetLibraries` dan `Application.ActiveMaterialLibrary` melalui `MaterialAssets`. Untuk part, baca `PartDocument.ActiveMaterial`. Akses `PhysicalPropertiesAsset.Item(key)` dengan key API dan catat `Value` serta `Units` untuk properti numerik. [Autodesk API, pustaka](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-API/files/AssetLibrary.htm) · [Autodesk API, FloatAssetValue.Units](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-API/files/FloatAssetValue_Units.htm)
3. Normalisasi `Kilopascal` ke MPa dengan membagi 1000. Nilai `KilogramPerCubicMeter` sudah dalam satuan kontrak. Saat memakai `UnitsOfMeasure.ConvertUnits`, simbol singkat `kPa`, `MPa` dan `kg/m^3` berhasil pada build ini. Dua label lengkap dari COM tersebut menghasilkan galat saat dipakai langsung. [Autodesk API, ConvertUnits](https://help.autodesk.com/cloudhelp/2025/ENU/Inventor-API/files/UnitsOfMeasure_ConvertUnits.htm)
4. Pada laporan, kalikan GPa dengan 1000 untuk MPa dan g/cm³ dengan 1000 untuk kg/m³. Bandingkan nilai efektif dengan laporan dan gunakan angka yang belum dibulatkan untuk pengecekan. [Nilai dan toleransi benchmark](../../tests/balok-acuan/nilai-acuan.md)
