# Roadmap StressTest Plugin

**Status 30 November 2026.**
- Fondasi repositori (`#0`) dan penetapan versi target SketchUp Desktop (`#2`, minimal **SketchUp 2025**, uji awal **SketchUp 2027**) sudah selesai di `main`. [Target SketchUp](target-sketchup.md)
- Pendaftaran ekstensi (`#5` / PR `#7`) dan tombol **Cek Dimensi** (`#8` / PR `#9`) sudah teruji di SketchUp 2027 dan menunggu uji kompatibilitas SketchUp 2025 oleh rekan.
- Panel samping modern (`#10`) sedang dikerjakan pada jalur SketchUp, bersamaan dengan penyambutan kolaborator `@akmalyaafi2006-web` yang memimpin jalur pembedahan (**REA**) fitur analisis tegangan **Autodesk Inventor**.

Target awalnya satu kasus papan acuan yang bisa diuji ulang di SketchUp Desktop dan dicocokkan hasilnya dengan rumus tangan maupun kunci jawaban dari Autodesk Inventor. Pengguna memilih tumpuan dan beban, melihat nilai tegangan serta lendutan, lalu memutar simulasi perubahan bentuk dan proses retak saat model kegagalan material tersedia.

## Tahap pengembangan

Alur dibagi ke **6 Tonggak Tahap** agar jalur pengaya SketchUp dan jalur REA Autodesk Inventor berjalan bersamaan tanpa saling menunggu.

| Tahap | Jalur & Nomor Isu | Bukti selesai |
| --- | --- | --- |
| **Tahap 0: Persiapan & Penyambutan Rekan** | `#2` (selesai), `#5` (PR `#7`), `#8` (PR `#9`), `#11` | Paket `.rbz` terpasang dan tombol **Cek Dimensi** lolos uji pada SketchUp 2025 serta 2027; panduan kerja berdua dan peta jalan REA tersedia di `main`. |
| **Tahap 1: Panel Awal, Papan Acuan & REA Inventor** *(Paralel)* | Jalur SketchUp: `#10`, `#1`, `#3` · Jalur REA Inventor: `#12`, `#13`, `#14`, `#15` · Titik temu: `#4` | Panel samping menampilkan **Objek & Ukuran** nyata; papan acuan `1381 × 994 × 20 mm` dan skenario bebannya ditetapkan; laporan REA Inventor Tahap 1–4 selesai; rumus tangan dan hasil pembanding Inventor dicocokkan dengan toleransi resmi. |
| **Tahap 2: Keputusan Mesin Hitung & Kontrak Data** | Bersama: `#16` | Hasil riset kandidat mesin hitung (minimal 50 sumber bila jalur integrasi belum jelas) terdokumentasi di `docs/`, lengkap dengan arsitektur pilihan dan kontrak data panel ↔ mesin hitung ↔ layar 3D. |
| **Tahap 3: Analisis Elastis Nyata & Peta Warna 3D** *(Paralel)* | `#17`, `#33`, `#18`, `#19`, `#20` | Menu bahan, tumpuan, dan beban aktif; penamaan grup dan duplikat berbasis ukuran (`#33`) rapi di panel; geometri SketchUp tersambung ke mesin hitung; peta warna tegangan (MPa) dan lendutan (mm) tampil di layar 3D; hasil uji 3 arah (SketchUp vs rumus tangan vs Inventor) masuk batas toleransi di SketchUp 2025 dan 2027. |
| **Tahap 4: Pemutaran Simulasi Kenaikan Beban** | `#21`, `#26` | Rekaman layar 3D menunjukkan perubahan peta warna tegangan dan lendutan secara mulus saat pemutaran mengikuti kenaikan beban, serta pengguna dapat mengatur sudut kamera dan mengekspor animasi simulasi ke video **MP4** (`#26`). Jika prototipe awal memakai gambaran retak sebelum hitungan retak siap, wajib tampilkan label **Ilustrasi retak**. |
| **Tahap 5: Pertumbuhan Retak & Kesiapan Rilis** | `#22`, `#23`, `#39` | Studi kelayakan dan data pembanding pertumbuhan retak/patah selesai; pemeriksaan repositori dan dry run kemas rilis `.rbz` berjalan melalui `B.I.M.A-DEV-INFRA`; serta fitur cek pembaruan otomatis pengaya (`#39`) tersedia. |

**Kasus pertama yang disepakati.** Model papan acuan memakai berkas papan uji yang sudah ada (`papan-test.skp`) berukuran **1381 × 994 × 20 mm** sebagai satu `Group` utuh, satu ujung dijepit penuh dan sisi bebas diberi gaya beban terukur (`#1`, `#3`). Hasilnya diuji tiga arah: rumus tangan (`#4`), kunci jawaban Autodesk Inventor (`#15`), dan StressTest Plugin (`#20`). Catat model, material, satuan, konfigurasi, dan hasil di [panduan pengujian](../tests/README.md).

**Keputusan integrasi.** Setelah REA Inventor (`#12`–`#14`) dan nilai acuan (`#4`) selesai, teliti cara perhitungan dan integrasinya ke SketchUp (`#16`). Jika ada beberapa pendekatan yang masuk akal atau kelayakan integrasinya belum jelas, kumpulkan minimal 50 sumber relevan sebelum memilih arsitektur. Bandingkan kompatibilitas, lisensi, kebutuhan instalasi, dan bukti kemampuan menghitung kasus acuan serta pertumbuhan retak. Simpan hasil keputusan di `docs/`.

## Pembagian kerja berdua

- **Jalur SketchUp & Tampilan (`@Luciansvon`):** Menyiapkan panel samping (`#10`), alat pilih bidang/sisi di ruang 3D (`#17`), fitur penamaan grup & duplikat (`#33`), jembatan data dan peta warna 3D (`#18`, `#19`), serta pemutaran simulasi, pengaturan sudut kamera, dan ekspor video MP4 (`#21`, `#26`).
- **Jalur REA Autodesk Inventor & Validasi 2025 (`@akmalyaafi2006-web`):** Menguji paket `.rbz` PR `#7` & `#9` di SketchUp 2025, membedah alur kerja, masukan, jaring hitung, dan visual Autodesk Inventor (`#12`–`#14`), serta menjalankan uji papan acuan di Inventor sebagai kunci jawaban pembanding (`#15`).
- **Bersama:** Menyepakati model dan skenario beban (`#1`, `#3`), batas toleransi (`#4`), pemilihan mesin hitung (`#16`), validasi 3 arah (`#20`), dan saling memeriksa lewat pull request kecil dengan bukti yang jelas. Lihat aturan lengkap di [panduan alur kerja tim](alur-kerja-tim.md) dan [indeks REA Inventor](rea-inventor/README.md).

## Pemakaian B.I.M.A-DEV-INFRA

Struktur di bawah diperiksa pada commit `07ab308`. [Pohon repo DEV-INFRA](https://github.com/Luciansvon/B.I.M.A-DEV-INFRA/tree/07ab3086e79a8daff13f225fd587d4cd5fea75ba)

| Kebutuhan | Yang tersedia dan cara memakainya |
| --- | --- |
| Audit repo | `repository-audit` berstatus beta. Saat memasang CI, gunakan caller tipis dengan SHA DEV-INFRA yang ditinjau. Kirim daftar berkas wajib melalui `.bima/audit.json` dan simpan `result.json` serta `report.md` dari eksekusi. [Kontrak audit repo](https://github.com/Luciansvon/B.I.M.A-DEV-INFRA/blob/07ab3086e79a8daff13f225fd587d4cd5fea75ba/docs/standards/REPOSITORY-AUDIT.md) |
| Struktur dan bukti | `templates/project/` memberi contoh konfigurasi. `automation/` dan `schemas/` menyediakan alat serta kontrak bukti. Kasus uji, data material, metrik lendutan, dan pembanding tetap milik plugin. [Template proyek](https://github.com/Luciansvon/B.I.M.A-DEV-INFRA/blob/07ab3086e79a8daff13f225fd587d4cd5fea75ba/docs/standards/PROJECT-TEMPLATE.md) · [Kontrak benchmark](https://github.com/Luciansvon/B.I.M.A-DEV-INFRA/blob/07ab3086e79a8daff13f225fd587d4cd5fea75ba/docs/standards/BENCHMARK-FRAMEWORK.md) |
| Keamanan workflow dan rilis | Katalog mencantumkan template keamanan dan publikasi rilis berstatus eksperimental. Build dan uji `.rbz` dijalankan dari proyek plugin. Rencanakan dry run publikasi setelah paket dan bukti siap. [Katalog workflow](https://github.com/Luciansvon/B.I.M.A-DEV-INFRA/blob/07ab3086e79a8daff13f225fd587d4cd5fea75ba/catalog/workflows.json) · [Kontrak rilis](https://github.com/Luciansvon/B.I.M.A-DEV-INFRA/blob/07ab3086e79a8daff13f225fd587d4cd5fea75ba/docs/standards/RELEASE.md) |

Catat kendala SketchUp, model, dan solver di repo plugin. Laporkan kegagalan yang berasal dari workflow atau runner bersama ke DEV-INFRA. Jika penyebab yang sama terverifikasi pada dua proyek atau lebih, tautkan kasusnya ke catatan global.
