<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Peminjaman extends BaseModel
{
    protected $table = 'peminjaman';
    protected $primaryKey = 'id_peminjaman';
    protected $fillable = ['kode_peminjaman', 'id_keanggotaan', 'id_user', 'tanggal_pinjam', 'catatan'];

    protected function casts(): array
    {
        return ['tanggal_pinjam' => 'date'];
    }

    public function keanggotaan(): BelongsTo
    {
        return $this->belongsTo(Keanggotaan::class, 'id_keanggotaan', 'id_keanggotaan');
    }

    public function petugas(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_user', 'id');
    }

    public function detail(): HasMany
    {
        return $this->hasMany(DetailPeminjaman::class, 'id_peminjaman', 'id_peminjaman');
    }
}
