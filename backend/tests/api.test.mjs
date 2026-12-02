/**
 * Skrip uji integrasi REST API CRUD Mahasiswa.
 * Jalankan backend terlebih dahulu, lalu: node tests/api.test.mjs
 */
const BASE_URL = process.env.API_URL ?? 'http://localhost:3000/api';
const npm = String(Date.now()).slice(-10);
let id;
let passed = 0;

function check(name, condition, detail = '') {
  if (condition) {
    passed += 1;
    console.log(`  PASS  ${name}`);
  } else {
    console.error(`  FAIL  ${name} ${detail}`);
    process.exitCode = 1;
  }
}

async function request(method, path, body) {
  const response = await fetch(`${BASE_URL}${path}`, {
    method,
    headers: body ? { 'Content-Type': 'application/json' } : undefined,
    body: body ? JSON.stringify(body) : undefined,
  });
  const json = await response.json().catch(() => null);
  return { status: response.status, json };
}

async function main() {
  console.log(`Menguji API di ${BASE_URL}\n`);

  // 1. Health check
  const health = await request('GET', '/health');
  check('GET /health mengembalikan 200', health.status === 200 && health.json.success === true);

  // 2. Daftar awal
  const initial = await request('GET', '/mahasiswa');
  check('GET /mahasiswa mengembalikan 200 + array', initial.status === 200 && Array.isArray(initial.json.data));

  // 3. Tambah data
  const payload = {
    npm,
    nama: 'Mahasiswa Uji Coba',
    jenisKelamin: 'Laki-laki',
    programStudi: 'Informatika',
    semester: 3,
  };
  const created = await request('POST', '/mahasiswa', payload);
  check('POST /mahasiswa membuat data (201)', created.status === 201 && created.json.data.npm === npm, JSON.stringify(created.json));
  id = created.json.data?.id;

  // 4. Duplikasi NPM
  const duplicate = await request('POST', '/mahasiswa', payload);
  check('POST /mahasiswa menolak NPM duplikat (409)', duplicate.status === 409);

  // 5. Validasi input
  const invalid = await request('POST', '/mahasiswa', { ...payload, npm: 'abc', semester: 99 });
  check('POST /mahasiswa menolak input tidak valid (400)', invalid.status === 400 && Array.isArray(invalid.json.errors));

  // 6. Detail
  const detail = await request('GET', `/mahasiswa/${id}`);
  check('GET /mahasiswa/:id mengembalikan detail', detail.status === 200 && detail.json.data.id === id);

  // 7. Ubah data
  const updated = await request('PUT', `/mahasiswa/${id}`, {
    ...payload,
    nama: 'Mahasiswa Diperbarui',
    jenisKelamin: 'Perempuan',
    semester: 5,
  });
  check(
    'PUT /mahasiswa/:id memperbarui data',
    updated.status === 200 && updated.json.data.nama === 'Mahasiswa Diperbarui' && updated.json.data.semester === 5,
  );

  // 8. Pencarian
  const search = await request('GET', `/mahasiswa?search=${npm}`);
  check('GET /mahasiswa?search= menemukan data', search.status === 200 && search.json.data.some((item) => item.id === id));

  // 9. Hapus data
  const deleted = await request('DELETE', `/mahasiswa/${id}`);
  check('DELETE /mahasiswa/:id menghapus data', deleted.status === 200 && deleted.json.data.id === id);

  // 10. Data yang sudah dihapus
  const missing = await request('GET', `/mahasiswa/${id}`);
  check('GET data terhapus mengembalikan 404', missing.status === 404);

  // 11. ID tidak valid
  const badId = await request('GET', '/mahasiswa/abc');
  check('GET id tidak valid mengembalikan 400', badId.status === 400);

  console.log(`\nSelesai: ${passed} pengujian lolos.`);
}

main().catch((error) => {
  console.error('Pengujian gagal dijalankan:', error.message);
  process.exit(1);
});
