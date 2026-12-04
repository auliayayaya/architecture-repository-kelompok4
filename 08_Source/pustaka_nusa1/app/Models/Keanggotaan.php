<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Keanggotaan extends BaseModel
{
    protected $table = 'keanggotaan';
    protected $primaryKey = 'id_keanggotaan';
    protected $fillable = ['id_anggota', 'id_tahun_ajaran', 'id_kelas', 'nomor_kartu', 'status'];

    public function anggota(): BelongsTo
    {
        return $this->belongsTo(Anggota::class, 'id_anggota', 'id_anggota');
    }

    public function tahunAjaran(): BelongsTo
    {
        return $this->belongsTo(TahunAjaran::class, 'id_tahun_ajaran', 'id_tahun_ajaran');
    }

    public function kelas(): BelongsTo
    {
        return $this->belongsTo(Kelas::class, 'id_kelas', 'id_kelas');
    }

    public function peminjaman(): HasMany
    {
        return $this->hasMany(Peminjaman::class, 'id_keanggotaan', 'id_keanggotaan');
    }

    public static function nomorKartuBerikutnya(string $kodeTahun): string
    {
        $prefix = 'KRT-'.substr($kodeTahun, 0, 4).'-';
        $angka = static::where('nomor_kartu', 'like', $prefix.'%')->count() + 1;
        do {
            $nomor = $prefix.str_pad((string) $angka++, 4, '0', STR_PAD_LEFT);
        } while (static::where('nomor_kartu', $nomor)->exists());

        return $nomor;
    }
}
