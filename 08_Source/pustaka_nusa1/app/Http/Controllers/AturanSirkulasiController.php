<?php

namespace App\Http\Controllers;

use App\Models\AturanSirkulasi;
use Illuminate\Support\Facades\Auth;

class AturanSirkulasiController extends MasterController
{
    protected function config(): array
    {
        return [
            'model' => AturanSirkulasi::class,
            'route' => 'aturan-sirkulasi',
            'judul' => 'Aturan Sirkulasi',
            'tunggal' => 'Aturan sirkulasi',
            'icon' => 'settings',
            'deskripsi' => 'Masa pinjam, toleransi, dan tarif denda. Setiap peminjaman menyimpan aturan yang berlaku saat itu, jadi mengubah aturan tidak mengubah transaksi lama.',
            'search' => ['nama_aturan'],
            'order' => ['id_aturan_sirkulasi' => 'desc'],
            'default' => ['masa_pinjam_hari' => 7, 'hari_toleransi' => 0, 'maks_buku_pinjam' => 3, 'tarif_denda_per_hari' => 1000, 'denda_maksimal' => 50000, 'denda_rusak' => 25000, 'denda_hilang' => 75000, 'aktif' => true],
            'columns' => [
                ['label' => 'Nama aturan', 'value' => fn ($r) => $r->nama_aturan, 'strong' => true],
                ['label' => 'Masa pinjam', 'value' => fn ($r) => $r->masa_pinjam_hari.' hari'],
                ['label' => 'Toleransi', 'value' => fn ($r) => $r->hari_toleransi.' hari'],
                ['label' => 'Maks. buku', 'value' => fn ($r) => $r->maks_buku_pinjam],
                ['label' => 'Denda per hari', 'value' => fn ($r) => rupiah($r->tarif_denda_per_hari)],
                ['label' => 'Denda maksimal', 'value' => fn ($r) => rupiah($r->denda_maksimal)],
                ['label' => 'Status', 'badge' => fn ($r) => $r->aktif ? ['ok', 'Berlaku'] : ['muted', 'Nonaktif']],
            ],
            'fields' => [
                ['name' => 'nama_aturan', 'label' => 'Nama aturan', 'type' => 'text', 'rules' => 'required|string|max:100'],
                ['name' => 'masa_pinjam_hari', 'label' => 'Masa pinjam (hari)', 'type' => 'number', 'rules' => 'required|integer|min:1|max:90'],
                ['name' => 'hari_toleransi', 'label' => 'Toleransi keterlambatan (hari)', 'type' => 'number', 'rules' => 'required|integer|min:0|max:30', 'hint' => 'Terlambat dalam batas ini belum didenda.'],
                ['name' => 'maks_buku_pinjam', 'label' => 'Maksimal buku dipinjam sekaligus', 'type' => 'number', 'rules' => 'required|integer|min:1|max:20'],
                ['name' => 'tarif_denda_per_hari', 'label' => 'Tarif denda per hari (Rp)', 'type' => 'number', 'rules' => 'required|integer|min:0'],
                ['name' => 'denda_maksimal', 'label' => 'Denda keterlambatan maksimal (Rp)', 'type' => 'number', 'rules' => 'required|integer|min:0'],
                ['name' => 'denda_rusak', 'label' => 'Denda buku rusak berat (Rp)', 'type' => 'number', 'rules' => 'required|integer|min:0'],
                ['name' => 'denda_hilang', 'label' => 'Denda buku hilang (Rp)', 'type' => 'number', 'rules' => 'required|integer|min:0'],
                ['name' => 'aktif', 'label' => 'Jadikan aturan yang berlaku', 'type' => 'checkbox'],
            ],
        ];
    }

    protected function beforeSave(array $data, bool $baru): array
    {
        if ($baru) {
            $data['id_user'] = Auth::id();
        }

        return $data;
    }

    protected function afterSave($model): void
    {
        if ($model->aktif) {
            AturanSirkulasi::where('id_aturan_sirkulasi', '!=', $model->id_aturan_sirkulasi)->update(['aktif' => false]);
        }
    }
}
