# SwiftData Schema — POS App

## Entity Relationship Diagram

```mermaid
erDiagram
    Category {
        UUID id PK
        String name
    }

    Product {
        UUID id PK
        String name
        String unit
        Int price
        Int stock
        Date createdAt
    }

    Transaction {
        UUID id PK
        Int transactionNumber
        Date createdAt
        Int total
    }

    TransactionItem {
        UUID id PK
        String productName
        String productUnit
        Int pricePerUnit
        Int quantity
        Int subtotal
    }

    Transaction ||--|{ TransactionItem : "berisi"
    Category ||--o{ Product : "memiliki"
```

## Catatan desain

- `TransactionItem` menyimpan **snapshot harga** saat checkout — bukan relasi langsung ke `Product`. Ini memastikan history transaksi tidak berubah walau harga produk diupdate.
- `Transaction.transactionNumber` digunakan untuk nomor urut transaksi (misalnya "Transaction #1", "Transaction #2").
- `Transaction.createdAt` mencatat tanggal dan waktu transaksi dibuat.
- `Transaction.total` adalah computed property (sum dari semua `TransactionItem.subtotal`).
- `Product` tidak punya relasi langsung ke `TransactionItem` — sengaja diputus agar riwayat transaksi independen dari perubahan data produk.
- Relasi antara `Category` dan `Product` bersifat opsional (`Category?` pada `Product`). Jika suatu kategori dihapus, produk yang terkait akan dipertahankan dengan kategori bernilai `nil`, yang pada level UI akan ditampilkan/dikelompokkan di bawah kategori default seperti "Other" atau "Tanpa Kategori".

