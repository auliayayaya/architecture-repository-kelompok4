@props(['action', 'pesan' => 'Hapus data ini? Tindakan ini tidak bisa dibatalkan.', 'label' => 'Hapus'])
<form method="POST" action="{{ $action }}" data-konfirmasi="{{ $pesan }}" style="display:inline">
    @csrf
    @method('DELETE')
    <button type="submit" class="btn btn-danger btn-sm"><x-icon name="trash" :size="14" /> {{ $label }}</button>
</form>
