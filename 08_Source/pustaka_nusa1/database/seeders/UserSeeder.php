<?php

namespace Database\Seeders;

use App\Models\Peran;
use App\Models\User;
use Illuminate\Database\Seeder;

class UserSeeder extends Seeder
{
    public const PASSWORD_DEMO = 'Simpus123!';

    public function run(): void
    {
        $peran = Peran::pluck('id_peran', 'kode_peran');

        $akun = [
            ['KEPALA', 'Kepala Perpustakaan', 'kepala@perpus.test', '081234567800'],
            ['ADMIN', 'Admin Perpustakaan', 'admin@perpus.test', '081234567801'],
            ['ADMIN', 'Nadia Puspitasari', 'nadia.puspitasari@perpus.test', '081234567802'],
            ['ADMIN', 'Rizal Firmansyah', 'rizal.firmansyah@perpus.test', '081234567803'],
        ];

        foreach ($akun as [$kode, $nama, $email, $hp]) {
            User::updateOrCreate(['email' => $email], [
                'id_peran' => $peran[$kode],
                'name' => $nama,
                'no_hp' => $hp,
                'password' => self::PASSWORD_DEMO, // di-hash otomatis oleh cast 'hashed'
                'aktif' => true,
            ]);
        }
    }
}
