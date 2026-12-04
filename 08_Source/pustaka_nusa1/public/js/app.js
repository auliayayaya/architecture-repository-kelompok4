/* SIMPUS SMANES - interaksi ringan tanpa dependensi */
(function () {
  var app = document.getElementById('app');

  // Sidebar pada layar kecil
  document.querySelectorAll('[data-sidebar-toggle]').forEach(function (el) {
    el.addEventListener('click', function () { app && app.classList.toggle('buka'); });
  });
  document.querySelectorAll('[data-sidebar-close]').forEach(function (el) {
    el.addEventListener('click', function () { app && app.classList.remove('buka'); });
  });

  // Baris input yang bisa ditambah (pengarang, kode eksemplar)
  document.querySelectorAll('[data-ulang]').forEach(function (wadah) {
    var daftar = wadah.querySelector('[data-ulang-daftar]');
    var tombol = wadah.querySelector('[data-ulang-tambah]');
    var maks = parseInt(wadah.getAttribute('data-ulang-maks') || '10', 10);

    function perbaruiHapus() {
      var baris = daftar.querySelectorAll('.baris-ulang');
      baris.forEach(function (b) {
        var h = b.querySelector('[data-ulang-hapus]');
        if (h) h.style.visibility = baris.length > 1 ? 'visible' : 'hidden';
      });
      if (tombol) tombol.style.display = baris.length >= maks ? 'none' : '';
    }

    if (tombol) {
      tombol.addEventListener('click', function () {
        var contoh = daftar.querySelector('.baris-ulang');
        var salin = contoh.cloneNode(true);
        var input = salin.querySelector('input');
        input.value = '';
        daftar.appendChild(salin);
        input.focus();
        perbaruiHapus();
      });
    }
    daftar.addEventListener('click', function (e) {
      var h = e.target.closest('[data-ulang-hapus]');
      if (!h) return;
      var baris = daftar.querySelectorAll('.baris-ulang');
      if (baris.length > 1) h.closest('.baris-ulang').remove();
      perbaruiHapus();
    });
    perbaruiHapus();
  });

  // Cover yang gagal dimuat diganti huruf awal judul
  document.querySelectorAll('.cover img').forEach(function (img) {
    img.addEventListener('error', function () { img.remove(); });
  });

  // Konfirmasi sebelum menghapus
  document.querySelectorAll('form[data-konfirmasi]').forEach(function (f) {
    f.addEventListener('submit', function (e) {
      if (!window.confirm(f.getAttribute('data-konfirmasi'))) e.preventDefault();
    });
  });
})();
