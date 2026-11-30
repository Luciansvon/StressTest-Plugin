# Struktur proyek StressTest Plugin

## Struktur awal dan pengembangan

```text
StressTest-Plugin/
|-- .gitignore
|-- README.md
|-- src/
|   |-- luciansvon_stress_test.rb
|   `-- luciansvon_stress_test/
|       `-- main.rb
|-- docs/
|   |-- Project_Folders_Structure_Blueprint.md
|   |-- ROADMAP.md
|   |-- alur-kerja-tim.md
|   |-- target-sketchup.md
|   `-- rea-inventor/
|       `-- README.md
`-- tests/
    `-- README.md
```

`src/` mengikuti susunan folder ekstensi yang direkomendasikan SketchUp. [Panduan lingkungan pengembangan SketchUp](https://developer.sketchup.com/article-basic-development-article)

## Susunan paket saat kode mulai ditambahkan

```text
src/
|-- luciansvon_stress_test.rb
`-- luciansvon_stress_test/
    `-- main.rb
```

`luciansvon_stress_test.rb` berisi metadata dan pendaftaran ekstensi. `main.rb` menjadi titik masuk kode ekstensi. Awalan nama berasal dari pemilik repo, dengan modul Ruby `Luciansvon::StressTest` untuk menghindari benturan nama dengan ekstensi lain.

Saat `.rbz` pertama dibuat, periksa isi arsipnya. Tingkat teratas berisi berkas `.rb` pendaftaran dan folder pendamping yang namanya sama. [Persyaratan ekstensi SketchUp](https://ruby.sketchup.com/file.extension_requirements.html)

## Tempat menyimpan perubahan

- Letakkan kode dan aset yang dipakai ekstensi di folder pendamping dalam `src/`.
- Catat arsitektur, batasan SketchUp, konfigurasi khusus, dan panduan kerja tim di `docs/`.
- Simpan catatan pembedahan (**REA**) fitur analisis tegangan Autodesk Inventor di `docs/rea-inventor/`.
- Simpan model `.skp` acuan, input kasus, serta tabel pembanding Inventor di `tests/` sesuai [panduan pengujian](../tests/README.md).

Keluaran paket lokal masuk `dist/`. Bukti mentah dari pengujian lokal bisa disimpan di `artifacts/`. Keduanya diabaikan oleh Git.

Gunakan workflow pengujian, benchmark, dan pengemasan dari B.I.M.A-DEV-INFRA bila tersedia. Simpan input serta konfigurasi khusus di repo ini dan tautkan bukti dari proses yang dijalankan. Laporkan kendala yang berasal dari workflow atau runner bersama ke DEV-INFRA.

Diperbarui 30 November 2026. Perbarui panduan ini saat struktur repo berubah.
