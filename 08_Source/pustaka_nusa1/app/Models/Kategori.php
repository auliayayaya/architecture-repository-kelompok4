<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

class Kategori extends BaseModel
{
    protected $table = 'kategori';
    protected $primaryKey = 'id_kategori';
    protected $fillable = ['kode_kategori', 'nama_kategori', 'kode_klasifikasi', 'keterangan'];

    public function buku(): HasMany
    {
        return $this->hasMany(Buku::class, 'id_kategori', 'id_kategori');
    }
}
