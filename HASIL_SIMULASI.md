# Hasil pengujian — VLSI Group E Vending Machine

Tanggal: 16 Desember 2026. Simulator: Questa Altera Starter FPGA Edition 2025.2, dengan lisensi yang valid pada mesin pengujian.

## Inti transaksi

Testbench: `fpga/tb_vending.v`. Uji menggunakan `CLOCK_HZ=20` untuk mempercepat waktu simulasi, bukan clock yang digunakan pada board.

Hasil yang dilaporkan simulator:

```text
PASS purchase, change, promo lock, refund, shortage, restock, overflow, timeout, invalid and sold out
```

Uji ini memeriksa beberapa skenario inti; bukan bukti formal bahwa seluruh kombinasi dan kondisi perbatasan telah diuji.

## Susunan teks LCD

Testbench: `fpga/tb_lcd_text.v`. Testbench memeriksa dua halaman LCD dan pergantian otomatis, termasuk perubahan pilihan, menggunakan parameter waktu yang dipercepat.

```text
PASS LCD alternating menu and price/stock pages
```

Uji ini **tidak** memverifikasi rangkaian sinyal LCD atau tampilan fisik pada board.

## Quartus dan board

Kompilasi terakhir berhasil untuk EP4CE115F29C7 dengan 0 error dan 57 warning. Waktu I/O eksternal belum sepenuhnya dibatasi. Pada 15:33 tanggal yang sama, Quartus Programmer melaporkan `Configuration succeeded` untuk satu perangkat melalui USB-Blaster pada mode JTAG. Konfigurasi JTAG hilang ketika daya dimatikan; pengamatan layar dan tombol board tetap diperlukan.

## Jalankan ulang di Questa (PowerShell)

Jalankan dari folder `fpga/` dengan lisensi simulator yang berlaku:

```powershell
vlib work
vlog ../src/vending_core.v de2_vending.v tb_vending.v tb_lcd_text.v
vsim -c tb_vending -do "run -all; quit -f"
vsim -c tb_lcd_text -do "run -all; quit -f"
```

Gunakan path lengkap ke `vlib`, `vlog`, dan `vsim` bila folder executable Questa belum ada di PATH. Periksa pesan `PASS` dan error simulator; kode keluar proses saja tidak selalu mencerminkan hasil seluruh assertion jika skrip simulator tidak dikonfigurasi untuk itu.

## Tiny Tapeout

RTL wrapper dapat dikompilasi dengan Questa, tetapi cocotb CI, GDS, precheck, gate-level, DRC/LVS, dan kecukupan tile belum diuji. Lihat `README.md` sebelum mengklaim kesiapan tapeout.
