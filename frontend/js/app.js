const $ = (s) => document.querySelector(s),
  $$ = (s) => document.querySelectorAll(s);
const page = document.body.dataset.page,
  API = "api/";
let csrf = "",
  produk = [],
  items = [];

const esc = (s) =>
  String(s ?? "").replace(
    /[&<>"']/g,
    (c) =>
      ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[
        c
      ],
  );
const tgl = (d) =>
  d
    ? new Date(String(d).slice(0, 10) + "T00:00").toLocaleDateString("id-ID", {
        day: "2-digit",
        month: "short",
        year: "numeric",
      })
    : "-";
const rp = (n) => "Rp " + Number(n || 0).toLocaleString("id-ID");
const hariIni = () => new Date().toLocaleDateString("sv-SE");
function toast(m, err) {
  const t = $("#toast");
  t.textContent = m;
  t.className = "toast" + (err ? " err" : "");
  t.hidden = false;
  setTimeout(() => (t.hidden = true), 3000);
}
async function api(file, { method = "GET", query = "", data } = {}) {
  const r = await fetch(API + file + query, {
    method,
    credentials: "same-origin",
    headers: { "Content-Type": "application/json", "X-CSRF-Token": csrf },
    body: data ? JSON.stringify(data) : undefined,
  });
  const j = await r.json().catch(() => null);
  if (j === null) throw new Error("Respons server tidak valid");
  if (r.status === 401 && page !== "login") location.href = "login";
  if (!r.ok) throw new Error(j.error || "Terjadi kesalahan");
  return j;
}
const run =
  (fn) =>
  async (...a) => {
    try {
      await fn(...a);
    } catch (e) {
      toast(e.message, true);
    }
  };
const opsi = (arr, v, t) =>
  arr
    .map(
      (x) =>
        `<option value="${x[v]}">${esc(typeof t === "function" ? t(x) : x[t])}</option>`,
    )
    .join("");
const baris = (arr, fn, kolom, kosong) =>
  arr.map(fn).join("") || `<tr><td colspan="${kolom}">${kosong}</td></tr>`;
const status = (b) =>
  b.sisa_hari < 0
    ? ["Kadaluarsa", "red"]
    : b.sisa_hari <= 7
      ? ["≤ 7 hari", "yellow"]
      : b.sisa_hari <= 30
        ? ["≤ 30 hari", "blue"]
        : ["Aman", ""];
async function masuk() {
  const me = await api("auth");
  csrf = me.csrf;
  $("#user").textContent = me.nama + " (" + me.jabatan + ")";
  document.body.style.visibility = "visible";
}

function renderNotif(d) {
  const li = [
    ...d.stok_menipis.map(
      (p) =>
        `<li class="n-stok"><b>Stok menipis</b> ${esc(p.nama)}: sisa ${p.stok} ${esc(p.satuan)} (min. ${p.stok_minimum})</li>`,
    ),
    ...d.kadaluarsa.map(
      (b) =>
        `<li class="n-exp"><b>${b.sisa_hari < 0 ? "Kadaluarsa" : "Segera kadaluarsa"}</b> ${esc(b.nama)}: ${b.sisa} ${esc(b.satuan)}, ${tgl(b.tanggal_kadaluarsa)}</li>`,
    ),
  ];
  $("#jml").textContent = li.length;
  $("#notif").innerHTML = li.length
    ? `<ul>${li.join("")}</ul>`
    : "<p>Tidak ada peringatan.</p>";
}
function renderItems() {
  $("#tb-item").innerHTML = baris(
    items,
    (i, n) =>
      `<tr><td>${esc(i.nama)}</td><td>${i.jumlah}</td><td>${rp(i.harga_beli)}</td><td>${tgl(i.tanggal_kadaluarsa)}</td><td>${rp(i.jumlah * i.harga_beli)}</td><td><button data-rm="${n}">×</button></td></tr>`,
    6,
    "Belum ada barang",
  );
  $("#tot-beli").textContent = rp(
    items.reduce((s, i) => s + i.jumlah * i.harga_beli, 0),
  );
}
function isiHarga() {
  const p = produk.find((x) => x.id == $("#sel-produk").value);
  if (p) $("#harga-beli").value = Math.round(p.harga_beli);
}

const views = {
  dashboard: async (d) => {
    $$("[data-k]").forEach(
      (e) => (e.textContent = d.ringkas[e.dataset.k] ?? 0),
    );
    $("#s-jual").textContent = rp(d.ringkas.penjualan_hari_ini);
    $("#tb-jual").innerHTML = baris(
      d.penjualan_terbaru,
      (s) =>
        `<tr><td>#${s.id}</td><td>${esc(s.waktu)}</td><td>${esc(s.kasir)}</td><td>${esc(s.metode)} / ${esc(s.saluran)}</td><td>${rp(s.total)}</td></tr>`,
      5,
      "Belum ada penjualan",
    );
    $("#tb-beli").innerHTML = baris(
      d.pembelian_terbaru,
      (b) =>
        `<tr><td>#${b.id}</td><td>${tgl(b.tanggal)}</td><td>${esc(b.pemasok)}</td><td>${b.total_barang}</td><td>${rp(b.total_harga)}</td></tr>`,
      5,
      "Belum ada pembelian",
    );
  },
  produk: async () => {
    produk = await api("produk", {
      query: "?q=" + encodeURIComponent($("#q").value),
    });
    $("#tb-produk").innerHTML = baris(
      produk,
      (p) =>
        `<tr class="${+p.stok <= +p.stok_minimum ? "low" : ""}"><td>${esc(p.kode)}</td><td>${esc(p.nama)}</td><td>${esc(p.kategori)}</td><td>${rp(p.harga_jual)}</td><td>${p.stok} ${esc(p.satuan)}${+p.stok_kadaluarsa ? ` <span class="tag red">+${p.stok_kadaluarsa} kadaluarsa</span>` : ""}</td><td>${p.stok_minimum}</td><td>${tgl(p.kadaluarsa_terdekat)}</td><td><button data-edit="${p.id}">Ubah</button> <button data-del="${p.id}">Hapus</button></td></tr>`,
      8,
      "Tidak ada produk",
    );
  },
  pembelian: async () => {
    const [pem, pr, daftar] = await Promise.all([
      api("pemasok"),
      api("produk", { query: "?q=" }),
      api("pembelian"),
    ]);
    produk = pr;
    $("#sel-pemasok").innerHTML =
      opsi(pem, "id", "nama") + '<option value="baru">+ Pemasok baru</option>';
    $("#sel-produk").innerHTML =
      opsi(pr, "id", "nama") || '<option value="">Belum ada produk</option>';
    $("#baru-wrap").hidden = $("#sel-pemasok").value !== "baru";
    isiHarga();
    renderItems();
    $("#tb-pembelian").innerHTML = baris(
      daftar,
      (b) =>
        `<tr><td>#${b.id}</td><td>${tgl(b.tanggal)}</td><td>${esc(b.pemasok)}</td><td>${b.total_barang}</td><td>${rp(b.total_harga)}</td></tr>`,
      5,
      "Belum ada pembelian",
    );
  },
  kadaluarsa: async () => {
    const [bs, pr, rusak] = await Promise.all([
      api("kadaluarsa"),
      api("produk", { query: "?q=" }),
      api("rusak"),
    ]);
    $("#tb-kad").innerHTML = baris(
      bs,
      (b) => {
        const [t, c] = status(b);
        return `<tr><td>${esc(b.nama)}</td><td>${b.sisa} ${esc(b.satuan)}</td><td>${tgl(b.tanggal_masuk)}</td><td>${tgl(b.tanggal_kadaluarsa)}</td><td><span class="tag ${c}">${t}</span></td><td>${b.sisa_hari < 0 ? `<button data-buang="${b.id}">Buang</button>` : ""}</td></tr>`;
      },
      6,
      "Belum ada batch dengan tanggal kadaluarsa. Isi tanggalnya saat mencatat pembelian.",
    );
    $("#sel-rusak").innerHTML =
      opsi(pr, "id", (p) => `${p.nama} (stok ${p.stok})`) ||
      '<option value="">Belum ada produk</option>';
    $("#tb-rusak").innerHTML = baris(
      rusak,
      (r) =>
        `<tr><td>${tgl(r.tanggal)}</td><td>${esc(r.nama)}</td><td>${r.jumlah}</td><td>${esc(r.alasan)}</td></tr>`,
      4,
      "Belum ada catatan",
    );
  },
};

const route = run(async () => {
  const k = views[location.hash.slice(1)]
    ? location.hash.slice(1)
    : "dashboard";
  $$("main section").forEach((s) => (s.hidden = s.id !== k));
  $$("nav a").forEach((a) => a.classList.toggle("on", a.hash === "#" + k));
  $("#judul").textContent = k;
  const d = await api("dashboard");
  renderNotif(d);
  await views[k](d);
});

async function init() {
  try {
    await masuk();
    $("#kat").innerHTML = opsi(await api("kategori"), "id", "nama");
  } catch {
    return;
  }
  $("#tgl-beli").value = hariIni();

  $("#logout").onclick = run(async () => {
    await api("auth", { method: "POST", query: "?act=logout" });
    location.href = "login";
  });
  $("#bell").onclick = () => ($("#notif").hidden = !$("#notif").hidden);

  $("#q").oninput = run(() => views.produk());
  $("#tambah").onclick = () => {
    $("#fp").reset();
    $("#fp").dataset.id = "";
    $("#dlg").showModal();
  };
  $("#batal").onclick = () => $("#dlg").close();
  $("#fp").onsubmit = run(async (e) => {
    e.preventDefault();
    const id = e.target.dataset.id;
    await api("produk", {
      method: id ? "PUT" : "POST",
      query: id ? "?id=" + id : "",
      data: Object.fromEntries(new FormData(e.target)),
    });
    $("#dlg").close();
    toast("Produk disimpan");
    route();
  });
  $("#tb-produk").onclick = run(async (e) => {
    const { edit, del } = e.target.dataset;
    if (edit) {
      const p = produk.find((x) => x.id == edit),
        f = $("#fp");
      f.dataset.id = edit;
      [
        "kode",
        "nama",
        "id_kategori",
        "satuan",
        "harga_beli",
        "harga_jual",
        "stok_minimum",
      ].forEach((k) => (f.elements[k].value = p[k]));
      $("#dlg").showModal();
    }
    if (del && confirm("Nonaktifkan produk ini?")) {
      await api("produk", { method: "DELETE", query: "?id=" + del });
      toast("Produk dinonaktifkan");
      route();
    }
  });

  $("#sel-produk").onchange = isiHarga;
  $("#sel-pemasok").onchange = () =>
    ($("#baru-wrap").hidden = $("#sel-pemasok").value !== "baru");
  $("#add-item").onclick = run(async () => {
    const p = produk.find((x) => x.id == $("#sel-produk").value),
      n = +$("#jml-beli").value,
      h = +$("#harga-beli").value;
    if (!p || !(n > 0) || !(h >= 0))
      throw new Error("Lengkapi produk, jumlah, dan harga beli");
    if (items.some((i) => i.id_produk == p.id))
      throw new Error(
        "Produk sudah ada di daftar. Hapus dulu untuk mengubahnya",
      );
    items.push({
      id_produk: +p.id,
      nama: p.nama,
      jumlah: n,
      harga_beli: h,
      tanggal_kadaluarsa: $("#exp-beli").value || null,
    });
    $("#jml-beli").value = "";
    $("#exp-beli").value = "";
    renderItems();
  });
  $("#tb-item").onclick = (e) => {
    if (e.target.dataset.rm) {
      items.splice(+e.target.dataset.rm, 1);
      renderItems();
    }
  };
  $("#simpan-beli").onclick = run(async () => {
    const baru = $("#sel-pemasok").value === "baru";
    await api("pembelian", {
      method: "POST",
      data: {
        tanggal: $("#tgl-beli").value,
        id_pemasok: baru ? 0 : +$("#sel-pemasok").value,
        pemasok_baru: baru
          ? { nama: $("#nm-pemasok").value, alamat: $("#al-pemasok").value }
          : null,
        items,
      },
    });
    items = [];
    $("#nm-pemasok").value = "";
    $("#al-pemasok").value = "";
    toast("Pembelian tersimpan, stok bertambah");
    route();
  });

  $("#f-rusak").onsubmit = run(async (e) => {
    e.preventDefault();
    await api("rusak", {
      method: "POST",
      data: Object.fromEntries(new FormData(e.target)),
    });
    e.target.reset();
    toast("Tercatat, stok berkurang");
    route();
  });
  $("#tb-kad").onclick = run(async (e) => {
    const id = e.target.dataset.buang;
    if (id && confirm("Buang batch kadaluarsa ini dari stok?")) {
      await api("kadaluarsa", { method: "POST", data: { id_batch: +id } });
      toast("Batch dibuang dari stok");
      route();
    }
  });
  addEventListener("hashchange", route);
  route();
}

async function initKasir() {
  try {
    await masuk();
  } catch {
    return;
  }
  let cart = {};
  const find = (id) => produk.find((p) => p.id == id);
  const total = () =>
    Object.entries(cart).reduce((s, [id, n]) => s + n * find(id).harga_jual, 0);
  const render = () => {
    const t = $("#q").value.toLowerCase(),
      cash = $("#metode").value === "Cash",
      tot = total(),
      kb = Number($("#uang").value || 0) - tot;
    $("#grid").innerHTML =
      produk
        .filter((p) => (p.nama + p.kode).toLowerCase().includes(t))
        .map(
          (p) =>
            `<button class="pcard" data-add="${p.id}" ${+p.stok < 1 ? "disabled" : ""}><b>${esc(p.nama)}</b><span>${rp(p.harga_jual)}</span><small>Stok ${p.stok} ${esc(p.satuan)}</small></button>`,
        )
        .join("") || "<p>Belum ada produk. Tambahkan di menu Produk.</p>";
    $("#cart").innerHTML =
      Object.keys(cart)
        .map(
          (id) =>
            `<li><span>${esc(find(id).nama)}<small>${rp(find(id).harga_jual)}</small></span><span class="qty"><button data-min="${id}">−</button>${cart[id]}<button data-plus="${id}">+</button></span><b>${rp(cart[id] * find(id).harga_jual)}</b></li>`,
        )
        .join("") || "<li>Keranjang kosong</li>";
    $("#total").textContent = rp(tot);
    $("#uang-wrap").hidden = !cash;
    $("#kembali").textContent =
      cash && tot
        ? kb >= 0
          ? "Kembalian " + rp(kb)
          : "Uang kurang " + rp(-kb)
        : "";
  };
  const muat = run(async () => {
    produk = await api("produk", { query: "?q=" });
    Object.keys(cart).forEach((id) => {
      if (!find(id)) delete cart[id];
    });
    render();
  });
  $("#grid").onclick = (e) => {
    const b = e.target.closest("[data-add]");
    if (!b) return;
    const id = b.dataset.add,
      p = find(id);
    if ((cart[id] || 0) >= +p.stok)
      return toast("Stok " + p.nama + " tidak cukup", true);
    cart[id] = (cart[id] || 0) + 1;
    render();
  };
  $("#cart").onclick = (e) => {
    const id = e.target.dataset.plus || e.target.dataset.min;
    if (!id) return;
    if (e.target.dataset.plus) {
      if (cart[id] >= +find(id).stok)
        return toast("Stok " + find(id).nama + " tidak cukup", true);
      cart[id]++;
    } else if (--cart[id] < 1) delete cart[id];
    render();
  };
  ["#q", "#uang", "#metode"].forEach((s) => ($(s).oninput = render));
  $("#bayar").onclick = run(async () => {
    const ids = Object.keys(cart),
      tot = total(),
      cash = $("#metode").value === "Cash",
      kb = Number($("#uang").value || 0) - tot;
    if (!ids.length) throw new Error("Keranjang masih kosong");
    if (cash && kb < 0) throw new Error("Uang yang diterima kurang");
    const r = await api("penjualan", {
      method: "POST",
      data: {
        metode: $("#metode").value,
        saluran: $("#saluran").value,
        items: ids.map((id) => ({ id_produk: +id, jumlah: cart[id] })),
      },
    });
    toast(
      "Transaksi #" +
        r.id +
        " berhasil. Total " +
        rp(r.total) +
        (cash ? ", kembalian " + rp(kb) : ""),
    );
    cart = {};
    $("#uang").value = "";
    await muat();
    const low = (await api("dashboard")).stok_menipis.filter((p) =>
      ids.includes(String(p.id)),
    );
    if (low.length)
      setTimeout(
        () =>
          toast(
            "Stok menipis: " +
              low.map((p) => p.nama + " (" + p.stok + ")").join(", "),
            true,
          ),
        3200,
      );
  });
  $("#logout").onclick = run(async () => {
    await api("auth", { method: "POST", query: "?act=logout" });
    location.href = "login";
  });
  muat();
}

if (page === "login") {
  $("#f").onsubmit = async (e) => {
    e.preventDefault();
    try {
      await api("auth", {
        method: "POST",
        query: "?act=login",
        data: Object.fromEntries(new FormData(e.target)),
      });
      location.href = "./";
    } catch (x) {
      $("#err").textContent = x.message;
    }
  };
} else if (page === "kasir") initKasir();
else init();
