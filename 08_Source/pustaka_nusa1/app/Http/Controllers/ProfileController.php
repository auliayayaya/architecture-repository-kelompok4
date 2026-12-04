<?php

namespace App\Http\Controllers;

use App\Models\AuditLog;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class ProfileController extends Controller
{
    public function show(Request $request)
    {
        $user = $request->user()->load('peran', 'anggota');
        $keanggotaan = $user->anggota?->keanggotaanAktif()->with(['kelas', 'tahunAjaran'])->first();

        return view('profil.show', compact('user', 'keanggotaan'));
    }

    public function update(Request $request)
    {
        $user = $request->user();

        $data = $request->validate([
            'name' => [$user->isSiswa() ? 'nullable' : 'required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255', Rule::unique('users', 'email')->ignore($user->id)],
            'no_hp' => ['nullable', 'string', 'max:20'],
            'alamat' => ['nullable', 'string', 'max:500'],
            'password_lama' => ['nullable', 'required_with:password', 'current_password'],
            'password' => ['nullable', 'string', 'min:8', 'confirmed'],
        ], [
            'password_lama.current_password' => 'Kata sandi lama tidak cocok.',
            'password_lama.required_with' => 'Isi kata sandi lama untuk mengganti kata sandi.',
        ]);

        $user->email = $data['email'];
        $user->no_hp = $data['no_hp'] ?? null;
        if (! $user->isSiswa()) {
            $user->name = $data['name'];
        }
        if (! empty($data['password'])) {
            $user->password = $data['password'];
        }
        $user->save();

        if ($user->anggota && array_key_exists('alamat', $data)) {
            $user->anggota->update(['alamat' => $data['alamat']]);
        }

        AuditLog::catat('ubah', 'users', $user->id, 'Memperbarui profil');

        return back()->with('sukses', 'Profil berhasil diperbarui.');
    }
}
