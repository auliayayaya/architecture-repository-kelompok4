<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\HasMany;

class Penerbit extends BaseModel
{
    protected $table = 'penerbit';
    protected $primaryKey = 'id_penerbit';
    protected $fillable = ['nama_penerbit', 'kota'];

    public function buku(): HasMany
    {
        return $this->hasMany(Buku::class, 'id_penerbit', 'id_penerbit');
    }
}
