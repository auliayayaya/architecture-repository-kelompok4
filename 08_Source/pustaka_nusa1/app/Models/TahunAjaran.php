<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

class TahunAjaran extends BaseModel
{
    protected $table = 'tahun_ajaran';
    protected $primaryKey = 'id_tahun_ajaran';
    protected $fillable = ['kode_tahun_ajaran', 'tanggal_mulai', 'tanggal_selesai', 'aktif'];

    protected function casts(): array
    {
        return ['tanggal_mulai' => 'date', 'tanggal_selesai' => 'date', 'aktif' => 'boolean'];
    }

    public static function aktif(): ?self
    {
        return static::where('aktif', true)->orderByDesc('tanggal_mulai')->first();
    }

    public function kelas(): HasMany
    {
        return $this->hasMany(Kelas::class, 'id_tahun_ajaran', 'id_tahun_ajaran');
    }

    public function keanggotaan(): HasMany
    {
        return $this->hasMany(Keanggotaan::class, 'id_tahun_ajaran', 'id_tahun_ajaran');
    }
}
