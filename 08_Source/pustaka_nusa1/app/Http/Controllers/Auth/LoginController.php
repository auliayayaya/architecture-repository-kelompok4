<?php

namespace App\Http\Controllers\Auth;

use App\Http\Controllers\Controller;
use App\Models\AuditLog;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class LoginController extends Controller
{
    public function create()
    {
        return view('auth.login');
    }

    public function store(Request $request): RedirectResponse
    {
        $kredensial = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required'],
        ]);

        // 'aktif' ikut diperiksa: akun nonaktif tidak bisa masuk.
        if (Auth::attempt($kredensial + ['aktif' => true], $request->boolean('ingat'))) {
            $request->session()->regenerate();
            AuditLog::catat('login', 'users', Auth::id(), 'Login berhasil');

            return redirect()->intended(route('dashboard'));
        }

        return back()
            ->withErrors(['email' => 'Email atau kata sandi salah, atau akun sedang dinonaktifkan.'])
            ->onlyInput('email');
    }

    public function destroy(Request $request): RedirectResponse
    {
        AuditLog::catat('logout', 'users', Auth::id(), 'Logout');

        Auth::logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('login');
    }
}
