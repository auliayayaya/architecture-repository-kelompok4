<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class AturanSirkulasi extends BaseModel
{
    protected $table = 'aturan_sirkulasi';
    protected $primaryKey = 'id_aturan_sirkulasi';
    protected $fillable = [
        'id_user', 'nama_aturan', 'masa_pinjam_hari', 'hari_toleransi', 'maks_buku_pinjam',
        'tarif_denda_per_hari', 'denda_maksimal', 'denda_rusak', 'denda_hilang', 'aktif',
    ];

    protected function casts(): array
    {
        return ['aktif' => 'boolean'];
    }

    /** Aturan yang berlaku saat ini (aktif paling baru). */
    public static function berlaku(): ?self
    {
        return static::where('aktif', true)->orderByDesc('id_aturan_sirkulasi')->first();
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_user', 'id');
    }

    public function detailPeminjaman(): HasMany
    {
        return $this->hasMany(DetailPeminjaman::class, 'id_aturan_sirkulasi', 'id_aturan_sirkulasi');
    }
}
