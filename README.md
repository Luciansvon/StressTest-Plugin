# StressTest Plugin

StressTest Plugin adalah proyek ekstensi SketchUp Desktop untuk melihat bagaimana komponen merespons beban. Tujuannya membantu perancang mengetahui bagian mana yang menerima tegangan tinggi, seberapa jauh benda melendut, dan bagaimana retak berkembang sampai komponen patah.

**Status proyek.** Fondasi repositori dan penetapan target versi SketchUp Desktop (`2025` sebagai versi minimum, `2027` untuk uji awal) sudah tersedia. Tahap aktif saat ini adalah uji kompatibilitas paket ekstensi di SketchUp 2025, pembangunan panel samping modern, penetapan skenario papan acuan `1381 × 994 × 20 mm`, dan pembedahan (REA) fitur analisis tegangan Autodesk Inventor. [Roadmap pengembangan](docs/ROADMAP.md)

## Contoh penggunaan

Papan yang menjorok dari dinding bisa dimodelkan sebagai satu balok dengan ujung yang dijepit. Saat gaya diberikan pada ujung bebas, balok melendut. Contoh ini dipakai untuk mengecek apakah lendutan yang dihitung sesuai dengan nilai acuan.

```text
Tumpuan jepit
          ║────────────────────────●
                                   ↓ Gaya di ujung bebas
```

## Alur yang direncanakan

1. **Pilih komponen dan material.** Tentukan benda yang ingin dianalisis di model SketchUp, lalu pilih material untuk kasus tersebut.
2. **Atur tumpuan dan beban.** Tentukan bagian yang ditahan serta lokasi, arah, dan besar gaya dalam newton (N).
3. **Baca hasil analisis.** Peta warna menunjukkan distribusi tegangan dalam megapascal (MPa). Lendutan menunjukkan jarak pergeseran dari bentuk awal dalam milimeter (mm).
4. **Putar hasil.** Lihat perubahan tegangan dan lendutan saat beban dinaikkan. Setelah perhitungan retak tervalidasi, pemutaran juga menunjukkan awal retak, jalur rambatnya, dan bagian yang terpisah jika benda patah.

## Cara memeriksa hasil

Pada uji papan acuan pertama (`1381 × 994 × 20 mm`), bandingkan lendutan dan tegangan dari pengaya SketchUp terhadap nilai acuan rumus tangan serta hasil uji pembanding di Autodesk Inventor. Catat material, satuan, dan toleransi sebelum uji, lalu simpan angka hasilnya. Untuk tahap retak, bandingkan beban saat retak mulai dan jalur rambatnya dengan data uji. Retak yang digambar untuk prototipe diberi label **Ilustrasi retak**. [Panduan pengujian](tests/README.md)

## Mulai berkontribusi

```bash
git clone https://github.com/Luciansvon/StressTest-Plugin.git
cd StressTest-Plugin
```

| Folder | Isi |
| --- | --- |
| [`src/`](src/) | Tempat kode ekstensi dan aset yang dimuat di SketchUp. |
| [`docs/`](docs/) | Roadmap, [panduan alur kerja tim](docs/alur-kerja-tim.md), [indeks REA Inventor](docs/rea-inventor/README.md), dan [blueprint struktur](docs/Project_Folders_Structure_Blueprint.md). |
| [`tests/`](tests/) | Tempat model uji, data masukan, nilai pembanding, dan panduan bukti. |

Untuk kerja berdua, satu kontributor (`@Luciansvon`) mengerjakan ekstensi dan tampilan panel di SketchUp (`src/`), sementara rekannya (`@akmalyaafi2006-web`) mengerjakan REA fitur analisis tegangan Autodesk Inventor (`docs/rea-inventor/`) serta uji kompatibilitas SketchUp 2025. Gunakan pull request kecil untuk meninjau perubahan dan bukti hasil bersama sesuai [panduan alur kerja tim](docs/alur-kerja-tim.md).

Audit repositori dan format bukti mengacu pada infrastruktur bersama B.I.M.A-DEV-INFRA. Konfigurasi, kasus uji, dan acuan analisis ada di repo plugin. [B.I.M.A-DEV-INFRA](https://github.com/Luciansvon/B.I.M.A-DEV-INFRA)
