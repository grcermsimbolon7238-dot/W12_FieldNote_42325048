# FieldNote

Aplikasi Flutter untuk melaporkan masalah fasilitas kampus: foto (kamera atau galeri) + rekaman suara, disimpan lokal dengan arsitektur BLoC.

Gracella R.M Simbolon · 42325048 · D3 Teknologi Informasi

## Refleksi

**Refleksi 0. "Declared ≠ granted".** Mendeklarasikan izin di AndroidManifest.xml atau Info.plist hanya memberi tahu sistem bahwa aplikasi memerlukannya. Izin berbahaya seperti mikrofon baru berlaku setelah pengguna menyetujuinya saat runtime, dan pengguna boleh menolak. Kasus ditolak ditangani di `startRecording()` pada repository (`hasPermission()` bernilai false sehingga mengembalikan false) dan di `_onRecordToggled` pada Bloc, yang mengirim state failure berisi pesan untuk ditampilkan sebagai SnackBar.

**Refleksi 0.3.** Tidak ada pemanggilan ImagePicker, record, atau just_audio di `notes_page.dart`. Widget hanya menambah event dan membaca state, sehingga UI mudah diganti, logika dapat diuji tanpa perangkat dengan repository tiruan, dan plugin dapat diganti tanpa menyentuh widget.

**Refleksi 1.1.** `picked.path` menunjuk ke folder sementara (cache) yang dapat dibersihkan sistem kapan saja. Folder documents berada di sandbox aplikasi dan bersifat permanen selama aplikasi tidak dihapus.

**Refleksi 1.2.** Path absolut dapat berubah setelah aplikasi diperbarui atau dipasang ulang, terutama di iOS. Path relatif tetap valid. NotesPage menyusun path penuh saat runtime dengan `p.join(state.rootPath, note.photo)`.

**Refleksi 2.1.** Future dari `play()` baru selesai ketika pemutaran dijeda atau dihentikan. Jika di-await, repository tertahan sampai audio selesai, sehingga Bloc tidak bisa segera mengirim state `playingNoteId` dan UI tidak ter-update.

**Refleksi 2.2.** Jika pengguna keluar dari halaman saat audio masih berputar, Bloc sudah ditutup tetapi callback `onCompleted` tetap memanggil `add()`. Ini melempar StateError karena event ditambahkan ke Bloc yang sudah ditutup.

**Refleksi 3.1.** `dispose()` repository tidak pernah dipanggil, sehingga AudioPlayer, AudioRecorder, dan langganan stream tidak dibuang. Gejalanya kebocoran sumber daya: mikrofon atau perekam tetap aktif dan callback stream masih berjalan setelah halaman ditutup.

**Refleksi 3.2.** Keduanya harus konsisten. Jika hanya berkas yang dihapus, `notes.json` menunjuk ke berkas yang tidak ada (gambar rusak). Jika hanya indeks yang diperbarui, berkas menjadi yatim dan tetap memenuhi penyimpanan.
