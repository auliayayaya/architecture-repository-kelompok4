<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Models\Anggota;
use App\Models\AuditLog;
use App\Models\Peran;
use App\Models\User;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

/**
 * Pendaftaran akun siswa. NIS harus sudah terdaftar sebagai anggota
 * dan belum punya akun (anggota.id_user masih kosong).
 */
class RegisterController extends Controller
{
    public function create()
    {
        return view('auth.register');
    }

    public function store(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'nis' => ['required', 'string', 'max:20'],
            'email' => ['required', 'email', 'max:255', 'unique:users,email'],
            'no_hp' => ['nullable', 'string', 'max:20'],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ], [
            'email.unique' => 'Email ini sudah dipakai akun lain.',
            'password.min' => 'Kata sandi minimal 8 karakter.',
            'password.confirmed' => 'Konfirmasi kata sandi tidak sama.',
        ]);

        $anggota = Anggota::where('nis', trim($data['nis']))->whereNull('id_user')->first();

        if (! $anggota) {
            return back()
                ->withErrors(['nis' => 'NIS tidak ditemukan atau sudah memiliki akun. Hubungi petugas perpustakaan.'])
                ->onlyInput('nis', 'email', 'no_hp');
        }

        $user = DB::transaction(function () use ($data, $anggota) {
            $user = User::create([
                'id_peran' => Peran::where('kode_peran', 'SISWA')->value('id_peran'),
                'name' => $anggota->nama,
                'email' => $data['email'],
                'no_hp' => $data['no_hp'] ?? null,
                'password' => $data['password'],
                'aktif' => true,
            ]);

            $anggota->update(['id_user' => $user->id]);

            return $user;
        });

        AuditLog::catat('tambah', 'users', $user->id, 'Registrasi siswa NIS '.$anggota->nis, $user->id);

        Auth::login($user);
        $request->session()->regenerate();

        return redirect()->route('dashboard')->with('sukses', 'Akun berhasil dibuat. Selamat datang, '.$user->name.'!');
    }
}
