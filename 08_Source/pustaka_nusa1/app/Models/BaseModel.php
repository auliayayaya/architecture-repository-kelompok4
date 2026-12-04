<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Induk semua model tabel aplikasi (kecuali users).
 * Kolom timestamp memakai nama Indonesia: dibuat_pada / diubah_pada.
 */
abstract class BaseModel extends Model
{
    const CREATED_AT = 'dibuat_pada';
    const UPDATED_AT = 'diubah_pada';
}
