<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Casts\Attribute;

class Kelas extends BaseModel
{
    protected $table = 'kelas';
    protected $primaryKey = 'id_kelas';
    protected $fillable = ['id_tahun_ajaran', 'tingkat', 'jurusan', 'nomor_rombel'];

    public function tahunAjaran(): BelongsTo
    {
        return $this->belongsTo(TahunAjaran::class, 'id_tahun_ajaran', 'id_tahun_ajaran');
    }

    public function keanggotaan(): HasMany
    {
        return $this->hasMany(Keanggotaan::class, 'id_kelas', 'id_kelas');
    }

    protected function namaKelas(): Attribute
    {
        return Attribute::get(fn () => "{$this->tingkat} {$this->jurusan} {$this->nomor_rombel}");
    }
}
