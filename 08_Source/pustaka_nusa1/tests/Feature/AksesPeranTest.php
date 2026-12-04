<?php

namespace Tests\Feature;

use App\Models\Peran;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AksesPeranTest extends TestCase
{
    use RefreshDatabase;

    private function akun(string $kode): User
    {
        $peran = Peran::firstOrCreate(['kode_peran' => $kode], ['nama_peran' => $kode]);

        return User::create([
            'id_peran' => $peran->id_peran,
            'name' => 'Uji '.$kode,
            'email' => strtolower($kode).'@uji.test',
            'password' => 'rahasia123',
            'aktif' => true,
        ]);
    }

    public function test_tamu_diarahkan_ke_halaman_masuk(): void
    {
        $this->get('/')->assertRedirect(route('login'));
    }

    public function test_admin_boleh_membuka_data_admin_dan_laporan(): void
    {
        $admin = $this->akun('ADMIN');

        $this->actingAs($admin)->get(route('users.index'))->assertOk();
        $this->actingAs($admin)->get(route('laporan.index'))->assertOk();
        $this->actingAs($admin)->get(route('audit.index'))->assertOk();
    }

    public function test_kepala_hanya_laporan_bukan_data_admin(): void
    {
        $kepala = $this->akun('KEPALA');
        $this->actingAs($kepala)->get(route('laporan.index'))->assertOk();
        $this->actingAs($kepala)->get(route('users.index'))->assertForbidden();
        $this->actingAs($kepala)->get(route('audit.index'))->assertOk();
    }

    public function test_siswa_tidak_boleh_membuka_laporan_dan_transaksi(): void
    {
        $siswa = $this->akun('SISWA');
        $this->actingAs($siswa)->get(route('laporan.index'))->assertForbidden();
        $this->actingAs($siswa)->get(route('peminjaman.index'))->assertForbidden();
    }

    public function test_akun_nonaktif_dikeluarkan(): void
    {
        $user = $this->akun('ADMIN');
        $user->update(['aktif' => false]);

        $this->actingAs($user)->get(route('dashboard'))->assertRedirect(route('login'));
    }
}
