# Rice Linux Mint 22.3 (Cinnamon)

![Screenshot](Purple-Rice.png)

| Bagian         | Yang dipakai                                 |
| -------------- | -------------------------------------------- |
| Terminal       | Ghostty, Google Sans Code Nerd Font          |
| Shell / prompt | Bash + Starship                              |
| Fetch          | Fastfetch                                    |
| Widget         | Conky (Lua), Cava, playerctl                 |
| Dock           | Plank (Transparent)                          |
| Tema           | WhiteSur-Dark-solid-purple                   |
| Ikon / kursor  | WhiteSur-purple-dark / Bibata-Modern-Classic |
| Font           | Inter, Orbitron, Audiowide                   |
| Cinnamon       | Cinnamenu, Transparent Panels, BlurCinnamon  |

## Instalasi
Untuk Linux Mint 22.x. Baca dulu isi script sebelum menjalankannya.

```bash
git clone https://github.com/AzkalGit/Purple-Rice.git
cd Purple-Rice
./install.sh
```

`install.sh` akan menawarkan untuk menjalankan `dependencies.sh`, yang memasang:

| Paket | Sumber |
|---|---|
| conky-all, cava, playerctl, plank, Inter | apt |
| Ghostty | PPA komunitas `mkasberg/ghostty-ubuntu` |
| Fastfetch | PPA `zhangsongcui3371/fastfetch` |
| Starship | starship.rs |
| Tema dan ikon WhiteSur | GitHub vinceliuice |
| Kursor Bibata | GitHub ful1e5 |

Font Google Sans Code Nerd Font, Orbitron, dan Audiowide ada di folder `fonts/`.

**Manual:** pasang Cinnamenu (Applets), Transparent Panels dan BlurCinnamon (Extensions) lewat System Settings.

## Sesuaikan dengan perangkatmu

- `config/conky/settings.lua`: sesuaikan kota cuaca, nama perangkat, jenis RAM, dan warna.
- `config/conky/*.conf`: sesuaikan posisi widget (`gap_x`, `gap_y`) dengan resolusi layar.
- Pengaturan GPU di Conky saat ini ditujukan untuk NVIDIA.

## Catatan

- Font tambahan Google Sans Code Nerd Font, Orbitron, dan Audiowide belum disertakan dalam repository.
- Konfigurasi Ghostty, Fastfetch, dan Plank belum disertakan.
- Cinnamenu, Transparent Panels, dan BlurCinnamon perlu dipasang secara manual melalui pengaturan Cinnamon.
- Sebelum menjalankan installer, baca isi `install.sh` dan `dependencies.sh` terlebih dahulu.
