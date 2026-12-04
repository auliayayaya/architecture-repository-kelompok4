<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Eksemplar extends BaseModel
{
    public const KONDISI = ['Baik', 'Rusak Ringan', 'Rusak Berat', 'Hilang'];
    public const STATUS = ['Tersedia', 'Dipinjam', 'Dalam Perbaikan', 'Hilang'];

    protected $table = 'eksemplar';
    protected $primaryKey = 'id_eksemplar';
    protected $fillable = ['id_buku', 'kode_barcode', 'kondisi', 'status', 'rak'];

    public function buku(): BelongsTo
    {
        return $this->belongsTo(Buku::class, 'id_buku', 'id_buku');
    }

    public function detailPeminjaman(): HasMany
    {
        return $this->hasMany(DetailPeminjaman::class, 'id_eksemplar', 'id_eksemplar');
    }

    /** Kode barcode berikutnya untuk sebuah buku, misal B000012-03. */
    public static function barcodeBerikutnya(int $idBuku): string
    {
        $urut = static::where('id_buku', $idBuku)->count() + 1;
        do {
            $kode = sprintf('B%06d-%02d', $idBuku, $urut++);
        } while (static::where('kode_barcode', $kode)->exists());

        return $kode;
    }
}
