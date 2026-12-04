<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

class JenisKoleksi extends BaseModel
{
    protected $table = 'jenis_koleksi';
    protected $primaryKey = 'id_jenis_koleksi';
    protected $fillable = ['nama_jenis', 'dapat_dipinjam'];

    protected function casts(): array
    {
        return ['dapat_dipinjam' => 'boolean'];
    }

    public function buku(): HasMany
    {
        return $this->hasMany(Buku::class, 'id_jenis_koleksi', 'id_jenis_koleksi');
    }
}
