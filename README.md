# mcos-xfce-fresh

Konfigurasi desktop XFCE bergaya macOS dengan panel frosted glass, menu membulat, dan Plank dock yang dimulai otomatis saat login.

## Struktur

```text
mcos-xfce-fresh/
├── install.sh
├── config/
│   ├── gtk.css
│   └── plank-autostart.desktop
└── README.md
```

## Instalasi

Clone repositori, lalu jalankan installer sebagai pengguna biasa (jangan gunakan `sudo` untuk menjalankan skrip):

```bash
git clone https://github.com/x3no0/mcos-xfce-fresh.git
cd mcos-xfce-fresh
chmod +x install.sh
./install.sh
```

Installer menyalin stylesheet ke `~/.config/gtk-3.0/gtk.css` dan entri autostart Plank ke `~/.config/autostart/`. Jika file tujuan sudah ada, salinan cadangan bertanda waktu dibuat terlebih dahulu. Jika Plank belum tersedia, installer menanyakan persetujuan sebelum memasangnya melalui package manager yang didukung (`apt-get`, `dnf`, `pacman`, atau `zypper`).

Setelah selesai, logout lalu login kembali. Pastikan **XFCE** aktif; dukungan CSS bergantung pada theme GTK dan mungkin berbeda antar-aplikasi. Penampilan serta transparansi panel juga bergantung pada versi XFCE, plugin panel, compositor, dan theme yang digunakan.

## Catatan

- Installer tidak mengubah tema atau pengaturan sistem secara langsung.
- Installer dapat dijalankan kembali; file yang berbeda akan dicadangkan sebelum ditimpa.
- Untuk membatalkan autostart Plank, hapus `~/.config/autostart/plank-autostart.desktop`.
- Stylesheet dapat diubah pada `config/gtk.css`.
