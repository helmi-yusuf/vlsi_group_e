# VLSI Group E Vending Machine

## Ringkasan

Rancangan ini adalah prototipe vending machine tiga produk berbasis FPGA yang memakai finite state machine (FSM). Program di board menggunakan tombol dan switch sebagai simulasi pembayaran; LED sebagai simulasi keluarnya produk; LCD 16×2 dan delapan digit seven-segment sebagai antarmuka. Tidak terdapat uang, pengembali koin, atau motor fisik.

| Produk | Normal | Happy Hour | Stok awal |
|---|---:|---:|---:|
| A — Biskuit | Rp3.000 | Rp2.000 | 5 |
| B — Teh | Rp4.000 | Rp3.000 | 5 |
| C — Cokelat | Rp5.000 | Rp4.000 | 5 |

## Kontrol DE2-115

| Kontrol | Fungsi |
|---|---|
| KEY0 | Reset; menghapus saldo dan mengembalikan stok ke 5 |
| KEY1 | Masukkan nominal yang dipilih SW3:SW2 |
| KEY2 | Beli; saat servis mengisi ulang stok |
| KEY3 | Batalkan dan tampilkan pengembalian saldo |
| SW1:SW0 | Pilih produk: 00=A, 01=B, 10=C, 11=tidak valid |
| SW3:SW2 | Pilih nominal: 00=Rp1.000, 01=Rp2.000, 10=Rp5.000, 11=tidak valid |
| SW4 | Happy Hour; status diskon terkunci saat uang pertama diterima |
| SW5 | Mode servis saat saldo nol; matikan untuk keluar |

Tekan lalu lepaskan tombol satu kali. Program memiliki debouncing. Reset untuk demonstrasi, bukan fungsi pengembalian saldo; gunakan KEY3 untuk membatalkan transaksi.

## Membaca tampilan

- HEX1–HEX0: saldo, dalam ribuan rupiah.
- HEX3–HEX2: harga produk atau jumlah pengembalian saat status RETURN.
- HEX5–HEX4: stok produk yang dipilih.
- HEX7–HEX6: kosong/tidak digunakan.
- LEDR0–2: stok habis untuk A–C; LEDR3: error.
- LEDG0–2: indikator produk A–C; LEDG3: promo; LEDG4: servis.
- Setelah produk dipilih dengan SW1:SW0, LCD berganti otomatis kira-kira setiap dua detik: `VLSI GROUP E` / `VENDING MACHINE`, lalu `MENU` / `A BISKUIT`, lalu `HARGA 3K` / `STOK 5`. Apabila promo aktif sebelum uang pertama, harga menjadi `2K`. Saldo terlihat pada HEX1–HEX0. LCD menampilkan pesan transaksi dan kesalahan saat diperlukan. Pembaruan karakter bersifat bertahap.

Urutan visual dari kiri ke kanan adalah **HEX7 HEX6 | HEX5 HEX4 | HEX3 HEX2 | HEX1 HEX0** atau **kosong | stok | harga/kembalian | saldo**. Contoh `-- | 05 | 03 | 00` berarti dua digit kiri kosong, stok 5, harga Rp3.000 dan saldo Rp0. Saat pengembalian, kelompok harga menampilkan jumlah kembalian dan saldo sudah menjadi 00. Pesan kesalahan ditampilkan di LCD dan LEDR3, bukan melalui angka status.

Status dan jenis kesalahan ditampilkan melalui LCD. LEDR3 menyala saat terjadi kesalahan; dua digit seven-segment paling kiri tidak digunakan.

## Contoh pengujian di board

1. Pastikan board menyala, tekan dan lepaskan KEY0.
2. Untuk teh tanpa diskon, atur SW1:SW0 menjadi **01**, SW3:SW2 menjadi **10** dan SW4=0.
3. Tekan KEY1 sekali: saldo bertambah menjadi 05 (Rp5.000).
4. Tekan KEY2 sekali: LEDG1 menandakan teh keluar, stok B berkurang, lalu HEX3–HEX2 menampilkan 01 sebagai kembalian Rp1.000.
5. Untuk uji pembatalan, masukkan saldo lalu tekan KEY3. Nilai pengembalian ditampilkan sementara pada HEX3–HEX2. Untuk timeout, tunggu tanpa aktivitas sekitar 30 detik.

Konfigurasi JTAG bersifat sementara dan hilang saat daya board mati. Untuk memuat ulang, buka proyek Quartus, kompilasi, lalu program file SOF melalui USB-Blaster pada mode JTAG dengan sakelar RUN/PROG di RUN. Pemrograman awal pada 16 Desember 2026 dilaporkan berhasil oleh Quartus, tetapi kondisi LCD dan seluruh fungsi fisik tetap harus diperiksa di board.

## Simulasi dan hasil

Kompilasi Quartus Lite 25.1 berhasil untuk EP4CE115F29C7 dengan 57 warning pada kompilasi terakhir; jalur I/O eksternal belum sepenuhnya diberi batas timing. Tes mandiri inti di Questa lulus untuk pembelian, kembalian, promo terkunci, cancel/refund, saldo kurang, restock, saldo maksimum, timeout, nominal invalid dan stok habis. Simulasi teks LCD juga lulus. Pengujian itu tidak menggantikan uji seluruh perangkat fisik.

## Menuju Tiny Tapeout

Inti transaksi yang sama digunakan oleh wrapper Tiny Tapeout dengan clock masukan 1 MHz dan antarmuka pin digital yang lebih terbatas; LCD dan seven-segment DE2-115 tidak langsung menjadi bagian chip. Detail pin dan instruksi ada di [README](./README.md) dan [dokumentasi Tiny Tapeout](./docs/info.md).

Statusnya **belum tapeout**: unggahan GitHub, workflow test dan GDS, precheck, gate-level, konfirmasi luas tile, pendaftaran shuttle, penerimaan, serta fabrikasi belum dibuktikan. Ukuran 2×2 pada metadata masih perkiraan. Lihat [Tiny Tapeout](https://tinytapeout.com/) untuk syarat dan jadwal terbaru; jangan menyatakan desain telah diproduksi hanya karena berhasil di-upload ke FPGA.
