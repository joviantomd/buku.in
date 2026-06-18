# Struktur Direktori & Arsitektur Views — Buku.in

Dokumen ini menjelaskan struktur folder dan pembagian file pada modul **Views** dan **Data** di dalam proyek Buku.in untuk kemudahan navigasi dan pemeliharaan kode (*maintainability*).

---

## Struktur Folder Proyek

```text
Buku.in/
├── Buku.in/
│   ├── Buku_inApp.swift            # Titik masuk utama aplikasi (App entry point)
│   ├── Assets.xcassets             # Aset gambar, warna, dan ikon aplikasi
│   │
│   ├── Data/                       # Modul Manajemen Data (SwiftData)
│   │   ├── Models/                 # Entitas Basis Data (Entity Models)
│   │   │   ├── Category.swift      # Model Kategori Produk
│   │   │   ├── Product.swift       # Model Produk (Nama, Harga, Stok, Satuan)
│   │   │   ├── Transaction.swift   # Model Transaksi (Penomoran, Tanggal, Total)
│   │   │   └── TransactionItem.swift # Snapshot Item Transaksi (Independen dari Produk)
│   │   │
│   │   ├── DataSeeder.swift        # Seeding data sampel otomatis saat pertama jalan
│   │   └── PreviewContainer.swift  # ModelContainer in-memory khusus untuk SwiftUI Previews
│   │
│   ├── Utilities/                  # Helper & Presentasi Utilitas Umum
│   │   └── Extensions.swift        # Format Rupiah & extension Int
│   │
│   └── Views/                      # Modul UI (SwiftUI Views)
│       ├── MainTabView.swift       # Container Navigasi Utama TabBar
│       │
│       ├── Sales/                  # Fitur Transaksi & Kasir
│       │   ├── SalesView.swift     # Layar utama kasir (Pencarian & daftar produk)
│       │   └── CheckoutView.swift  # Keranjang belanja, stepper kuantitas, & tombol simpan
│       │
│       ├── Summary/                # Fitur Laporan & Analitik
│       │   ├── SummaryView.swift   # Visualisasi grafik, statistik pendapatan, & produk terlaris
│       │   ├── HistoryView.swift   # Riwayat daftar transaksi lampau
│       │   └── TransactionDetailView.swift # Detail struk belanja digital per transaksi
│       │
│       └── Inventory/              # Fitur Manajemen Stok & Kategori
│           ├── ProductsView.swift  # Layar kelola barang & daftar kategori
│           ├── AddEditProductSheet.swift # Form modal input produk (Tambah/Edit)
│           └── AddEditCategorySheet.swift # Form modal input kategori (Tambah/Edit)
│
├── Buku.in.xcodeproj               # File Proyek Xcode
└── schema.md                       # Skema ERD & Catatan Desain Basis Data (Markdown)
```

---

## Penjelasan Komponen UI (Views)

### 1. Fitur Sales (Kasir)
* **`SalesView.swift`**: Mengurus logika pencarian produk, filter berdasarkan *category chips*, serta pemrosesan kuantitas yang dimasukkan ke dalam keranjang. Juga menampilkan floating bar di bawah jika keranjang tidak kosong.
* **`CheckoutView.swift`**: Layar untuk meninjau belanjaan, mengubah jumlah item kembali, dan menyimpan transaksi ke SwiftData. Menyimpan transaksi akan memicu pengurangan stok produk asli dan menampilkan popup sukses.

### 2. Fitur Summary (Analisis & Riwayat)
* **`SummaryView.swift`**: Menghitung metrik total omzet dan total penjualan. Memiliki diagram batang (*Swift Charts*) untuk melihat tren penjualan berdasarkan hari, minggu, atau bulan.
* **`HistoryView.swift`**: Mengambil daftar transaksi (`Transaction`) dari database dan mengelompokkannya secara kronologis.
* **`TransactionDetailView.swift`**: Tampilan struk belanja digital yang menampilkan detail barang yang dibeli berdasarkan harga snapshot saat transaksi terjadi.

### 3. Fitur Inventory (Manajemen Produk & Kategori)
* **`ProductsView.swift`**: Memungkinkan pengguna melihat stok produk dan daftar kategori dalam dua tab terpisah.
* **`AddEditProductSheet.swift`**: Form dinamis yang mendukung validasi input produk seperti nama, harga jual, stok awal, satuan (pcs/kg/butir), dan pemilihan kategori.
* **`AddEditCategorySheet.swift`**: Form sederhana untuk menambah atau mengganti nama kategori.

---

## Pola Desain & Aliran Data (Data Flow)

1. **SwiftData Context**: Context dideklarasikan di `Buku_inApp.swift` menggunakan `.modelContainer(for: [...])` dan otomatis dialirkan ke seluruh komponen menggunakan `@Environment(\.modelContext)`.
2. **Snapshot Transaksi**: Saat checkout, detail barang disimpan ke `TransactionItem` (menyalin nama produk, satuan, dan harga saat itu) alih-alih mengaitkan langsung ke model `Product`. Hal ini dilakukan agar riwayat laporan keuangan tidak rusak apabila di kemudian hari harga produk asli diubah atau produk tersebut dihapus.
3. **Pemberian Nilai Kosong (Nullify)**: Ketika suatu `Category` dihapus oleh pengguna, produk yang ada di dalamnya akan memiliki kategori `nil` (tidak ikut terhapus), yang pada antarmuka pengguna (UI) akan dikelompokkan di bawah label *"Tanpa Kategori"* secara dinamis.
