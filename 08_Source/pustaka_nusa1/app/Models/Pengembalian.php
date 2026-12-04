<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Pengembalian extends BaseModel
{
    protected $table = 'pengembalian';
    protected $primaryKey = 'id_pengembalian';
    protected $fillable = ['id_detail_peminjaman', 'id_user', 'tanggal_kembali', 'hari_terlambat', 'kondisi_kembali'];

    protected function casts(): array
    {
        return ['tanggal_kembali' => 'date'];
    }

    public function detail(): BelongsTo
    {
        return $this->belongsTo(DetailPeminjaman::class, 'id_detail_peminjaman', 'id_detail_peminjaman');
    }

    public function petugas(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_user', 'id');
    }

    public function denda(): HasMany
    {
        return $this->hasMany(Denda::class, 'id_pengembalian', 'id_pengembalian');
    }
}
