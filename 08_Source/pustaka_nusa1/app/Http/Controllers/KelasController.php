<?php

namespace App\Http\Controllers;

use App\Models\Kelas;
use App\Models\TahunAjaran;
use Illuminate\Validation\Rule;

class KelasController extends MasterController
{
    protected function config(): array
    {
        return [
            'model' => Kelas::class,
            'route' => 'kelas',
            'judul' => 'Data Kelas',
            'tunggal' => 'Kelas',
            'icon' => 'users',
            'deskripsi' => 'Kelas dibuat per tahun ajaran, sehingga riwayat kelas siswa tetap tersimpan.',
            'search' => ['tingkat', 'jurusan'],
            'order' => ['id_tahun_ajaran' => 'desc', 'tingkat' => 'asc', 'jurusan' => 'asc', 'nomor_rombel' => 'asc'],
            'with' => ['tahunAjaran'],
            'withCount' => ['keanggotaan'],
            'columns' => [
                ['label' => 'Tahun ajaran', 'value' => fn ($r) => $r->tahunAjaran->kode_tahun_ajaran],
                ['label' => 'Tingkat', 'value' => fn ($r) => $r->tingkat],
                ['label' => 'Jurusan', 'value' => fn ($r) => $r->jurusan],
                ['label' => 'Rombel', 'value' => fn ($r) => $r->nomor_rombel],
                ['label' => 'Nama kelas', 'value' => fn ($r) => $r->nama_kelas, 'strong' => true],
                ['label' => 'Jumlah siswa', 'value' => fn ($r) => $r->keanggotaan_count],
            ],
            'fields' => [
                ['name' => 'id_tahun_ajaran', 'label' => 'Tahun ajaran', 'type' => 'select', 'rules' => 'required|exists:tahun_ajaran,id_tahun_ajaran',
                    'options' => fn () => TahunAjaran::orderByDesc('tanggal_mulai')->get()->mapWithKeys(fn ($t) => [$t->id_tahun_ajaran => $t->kode_tahun_ajaran.($t->aktif ? ' (aktif)' : '')])->all()],
                ['name' => 'tingkat', 'label' => 'Tingkat', 'type' => 'select', 'rules' => 'required|in:X,XI,XII', 'options' => fn () => ['X' => 'X', 'XI' => 'XI', 'XII' => 'XII']],
                ['name' => 'jurusan', 'label' => 'Jurusan', 'type' => 'select', 'rules' => 'required|in:IPA,IPS', 'options' => fn () => ['IPA' => 'IPA', 'IPS' => 'IPS']],
                ['name' => 'nomor_rombel', 'label' => 'Nomor rombel', 'type' => 'number', 'rules' => 'required|integer|min:1|max:20'],
            ],
        ];
    }

    protected function rules(?int $id): array
    {
        $rules = parent::rules($id);
        $rules['nomor_rombel'][] = Rule::unique('kelas', 'nomor_rombel')
            ->where('id_tahun_ajaran', request('id_tahun_ajaran'))
            ->where('tingkat', request('tingkat'))
            ->where('jurusan', request('jurusan'))
            ->ignore($id, 'id_kelas');

        return $rules;
    }
}
