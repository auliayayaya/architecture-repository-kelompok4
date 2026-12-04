<?php

namespace App\Http\Controllers;

use App\Models\AuditLog;
use App\Models\Peran;
use App\Models\User;
use Illuminate\Database\QueryException;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/** CRUD akun staf (peran ADMIN dan KEPALA). Akun siswa dibuat lewat pendaftaran. */
class UserController extends Controller
{
    private function peranStaf()
    {
        return Peran::whereIn('kode_peran', ['ADMIN', 'KEPALA'])->orderBy('id_peran')->get();
    }

    private function queryStaf()
    {
        return User::with('peran')->whereHas('peran', fn ($q) => $q->whereIn('kode_peran', ['ADMIN', 'KEPALA']));
    }

    public function index(Request $request)
    {
        $users = $this->queryStaf()
            ->when($request->query('q'), fn ($q, $k) => $q->where(fn ($w) => $w->where('name', 'like', "%{$k}%")->orWhere('email', 'like', "%{$k}%")))
            ->when($request->query('peran'), fn ($q, $p) => $q->where('id_peran', $p))
            ->orderBy('id_peran')->orderBy('name')
            ->paginate(15)->withQueryString();

        return view('users.index', ['users' => $users, 'peran' => $this->peranStaf()]);
    }

    public function create()
    {
        return view('users.form', ['user' => new User(['aktif' => true]), 'peran' => $this->peranStaf()]);
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255', 'unique:users,email'],
            'no_hp' => ['nullable', 'string', 'max:20'],
            'id_peran' => ['required', Rule::in($this->peranStaf()->pluck('id_peran')->all())],
            'password' => ['required', 'string', 'min:8', 'confirmed'],
        ]);
        $data['aktif'] = $request->boolean('aktif');

        $user = User::create($data);
        AuditLog::catat('tambah', 'users', $user->id, 'Menambah akun '.$user->email);

        return redirect()->route('users.index')->with('sukses', 'Akun berhasil ditambahkan.');
    }

    public function edit(int $user)
    {
        $user = $this->queryStaf()->findOrFail($user);

        return view('users.form', ['user' => $user, 'peran' => $this->peranStaf()]);
    }

    public function update(Request $request, int $user)
    {
        $user = $this->queryStaf()->findOrFail($user);
        $diriSendiri = $user->id === $request->user()->id;

        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255', Rule::unique('users', 'email')->ignore($user->id)],
            'no_hp' => ['nullable', 'string', 'max:20'],
            'id_peran' => [$diriSendiri ? 'nullable' : 'required', Rule::in($this->peranStaf()->pluck('id_peran')->all())],
            'password' => ['nullable', 'string', 'min:8', 'confirmed'],
        ]);

        if ($diriSendiri) {
            // Admin tidak boleh menonaktifkan atau menurunkan perannya sendiri.
            $data['aktif'] = true;
            $data['id_peran'] = $user->id_peran;
        } else {
            $data['aktif'] = $request->boolean('aktif');
        }
        if (empty($data['password'])) {
            unset($data['password']);
        }

        $user->update($data);
        AuditLog::catat('ubah', 'users', $user->id, 'Mengubah akun '.$user->email);

        return redirect()->route('users.index')->with('sukses', 'Akun berhasil diperbarui.');
    }

    public function destroy(Request $request, int $user)
    {
        $user = $this->queryStaf()->findOrFail($user);

        if ($user->id === $request->user()->id) {
            return back()->with('galat', 'Anda tidak bisa menghapus akun Anda sendiri.');
        }

        try {
            $user->delete();
        } catch (QueryException) {
            return back()->with('galat', 'Akun ini sudah punya riwayat transaksi. Nonaktifkan saja akunnya.');
        }

        AuditLog::catat('hapus', 'users', $user->id, 'Menghapus akun '.$user->email);

        return redirect()->route('users.index')->with('sukses', 'Akun berhasil dihapus.');
    }
}
