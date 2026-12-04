<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Denda extends BaseModel
{
    protected $table = 'denda';
    protected $primaryKey = 'id_denda';
    protected $fillable = [
        'id_pengembalian', 'id_user', 'jenis_denda', 'jumlah_denda', 'status_bayar', 'tanggal_bayar', 'keterangan',
    ];

    protected function casts(): array
    {
        return ['tanggal_bayar' => 'date'];
    }

    public function pengembalian(): BelongsTo
    {
        return $this->belongsTo(Pengembalian::class, 'id_pengembalian', 'id_pengembalian');
    }

    public function penerima(): BelongsTo
    {
        return $this->belongsTo(User::class, 'id_user', 'id');
    }

    public function sudahDibayar(): bool
    {
        return $this->status_bayar === 'Dibayar';
    }
}
