// ====== Rule-based baseline bot policy ======

function scr_bot_can_craft(_recipe_index){
    if (_recipe_index < 0 || _recipe_index >= array_length(global.recipes)) return false;
    var _req = global.recipes[_recipe_index].required;
    for (var i = 0; i < array_length(_req); i++){
        var _nama  = _req[i].bahan;
        var _butuh = _req[i].jumlah;
        var _have = ds_map_exists(global.inventory, _nama) ? global.inventory[? _nama] : 0;
        if (_have < _butuh) return false;
    }
    return true;
}

function scr_bot_find_bahan(_name){
    for (var i = 0; i < array_length(global.bahan_baku); i++){
        if (global.bahan_baku[i].name == _name) return i;
    }
    return -1;
}

function scr_bot_owned_kebutuhan(_name){
    return ds_map_exists(global.record, _name) && global.record[? _name] > 0;
}

// ====== Poin kebahagiaan: hitung set & pilih kebutuhan ======
function scr_bot_keb_counts(){
    var _c = [0, 0, 0]; // P, S, T
    for (var i = 0; i < array_length(global.kebutuhan); i++){
        var _it = global.kebutuhan[i];
        if (ds_map_exists(global.record, _it.name) && global.record[? _it.name] > 0){
            if (_it.type == "P") _c[0] += global.record[? _it.name];
            else if (_it.type == "S") _c[1] += global.record[? _it.name];
            else if (_it.type == "T") _c[2] += global.record[? _it.name];
        }
    }
    return _c;
}

function scr_bot_set_bonus(_c){
    var _sama = floor(_c[0] / 3) + floor(_c[1] / 3) + floor(_c[2] / 3);
    var _beda = min(_c[0], _c[1], _c[2]);
    return 2 * _sama + 4 * _beda;
}

function scr_bot_pick_kebutuhan(_uang, _reserve){
    var _board = scr_bot_board_list("kebutuhan");
    if (array_length(_board) <= 0) return -1;

    var _c = scr_bot_keb_counts();
    var _base = scr_bot_set_bonus(_c);

    // Misi: target T wajib sesuai gambar
    if (global.misi_T != -1){
        var _ti = global.misi_T + 4;
        var _nmT = global.kebutuhan[_ti].name;
        if (!scr_bot_owned_kebutuhan(_nmT)){
            var _idxT = scr_bot_board_index("kebutuhan", _nmT);
            if (_idxT >= 0 && _uang >= global.kebutuhan[_idxT].harga){
                return _idxT;
            }
        }
        // misi butuh minimal 1 P dan 1 S
        if (_c[0] == 0 || _c[1] == 0){
            var _needType = (_c[0] == 0) ? "P" : "S";
            for (var b = 0; b < array_length(_board); b++){
                var _bi = scr_bot_board_index("kebutuhan", _board[b]);
                if (_bi >= 0 && global.kebutuhan[_bi].type == _needType && _uang >= global.kebutuhan[_bi].harga){
                    return _bi;
                }
            }
        }
    }

    // Pilih nilai kebahagiaan terbaik (termasuk bonus set)
    var _best = -1;
    var _best_val = -1;
    for (var b = 0; b < array_length(_board); b++){
        var _bi = scr_bot_board_index("kebutuhan", _board[b]);
        if (_bi < 0) continue;

        var _it = global.kebutuhan[_bi];
        if (_uang - _it.harga < _reserve) continue;

        var _t = (_it.type == "P") ? 0 : ((_it.type == "S") ? 1 : 2);
        var _c2 = [_c[0], _c[1], _c[2]];
        _c2[_t] += 1;
        var _delta = scr_bot_set_bonus(_c2) - _base;

        var _val = (_it.kebahagiaan + _delta * 1.5) / max(1, _it.harga);
        if (_val > _best_val){
            _best_val = _val;
            _best = _bi;
        }
    }
    return _best;
}

// Pilih Tujuan Finansial terbaik yang bisa dibeli dari tabungan
function scr_bot_pick_finansial(){
    if (global.mode != "mahir") return -1;
    if (ds_map_exists(global.inventory, "Pinjaman") && global.inventory[? "Pinjaman"] > 0) return -1;

    var _best = -1;
    var _best_pts = -1;
    for (var i = 0; i < array_length(global.Finansial); i++){
        if (global.tabungan >= global.Finansial[i].harga && global.Finansial[i].kebahagiaan > _best_pts){
            _best_pts = global.Finansial[i].kebahagiaan;
            _best = i;
        }
    }
    return _best;
}

// ====== Daftar kartu board (5 slot per tipe) ======
function scr_bot_board_source(_cat){
    if (_cat == "resep") return global.recipes;
    if (_cat == "bahan") return global.bahan_baku;
    return global.kebutuhan;
}

function scr_bot_board_index(_cat, _name){
    var _src = scr_bot_board_source(_cat);
    for (var i = 0; i < array_length(_src); i++){
        if (_src[i].name == _name) return i;
    }
    return -1;
}

function scr_bot_board_list(_cat){
    var _out = [];

    if (variable_global_exists("board_slots") && is_struct(global.board_slots)){
        var _arr = global.board_slots[$ _cat];
        if (is_array(_arr)){
            for (var i = 0; i < array_length(_arr); i++){
                if (_arr[i] != "") array_push(_out, _arr[i]);
            }
            // board sudah ada: jangan fallback ke luar board walau kosong
            return _out;
        }
    }

    // fallback hanya kalau board belum dibuat sama sekali
    var _src = scr_bot_board_source(_cat);
    var _n = min(5, array_length(_src));
    for (var i = 0; i < _n; i++) array_push(_out, _src[i].name);
    return _out;
}

// Cek apakah kartu dengan nama itu masih tersedia di board
function scr_bot_board_available(_cat, _name){
    if (!variable_global_exists("board_slots") || !is_struct(global.board_slots)) return false;
    var _arr = global.board_slots[$ _cat];
    if (!is_array(_arr)) return false;
    for (var i = 0; i < array_length(_arr); i++){
        if (_arr[i] == _name) return true;
    }
    return false;
}

// Kalau kartu yang diambil ada di board, kosongkan slotnya & minta refill
function scr_board_consume(_cat, _name){
    if (!scr_donasi_has_bot()) return false; // tanpa bot: tidak pakai board
    if (!variable_global_exists("board_slots") || !is_struct(global.board_slots)) return false;

    var _arr = global.board_slots[$ _cat];
    if (!is_array(_arr)) return false;

    for (var i = 0; i < array_length(_arr); i++){
        if (_arr[i] == _name){
            _arr[i] = "";
            // tandai perlu refill; board baru ditampilkan di akhir giliran
            global.board_refill_pending = true;
            show_debug_message("BOARD CONSUME: " + _cat + " - " + _name);
            return true;
        }
    }
    return false;
}

// Tambahkan satu baris ringkasan giliran bot
function scr_bot_log(_text){
    if (!variable_global_exists("bot_turn_log")) global.bot_turn_log = [];
    array_push(global.bot_turn_log, _text);
}

function scr_bot_begin_turn_log(){
    if (!variable_global_exists("bot_log_owner")) global.bot_log_owner = -1;
    if (global.bot_log_owner != global.current_player){
        global.bot_turn_log = [];
        global.bot_log_owner = global.current_player;
    }
}

function scr_bot_pick_action(){
    var _uang = global.Uang;

    // DDA: peluang salah pilih (makin mudah jika pemain tertinggal)
    if (_uang > 4 && random(1) < scr_dda_get("mistake_chance")){
        return {type: "kerja_lepas", index: 0};
    }

    var _reserve = max(6, floor(_uang * 0.30));

    // 1) Kebutuhan untuk misi / poin kebahagiaan (prioritas utama)
    var _k = scr_bot_pick_kebutuhan(_uang, _reserve);
    if (_k >= 0) return {type: "beli_kebutuhan", index: _k};

    // 1b) Lunasi Pinjaman Syariah (mahir) bila cash masih aman ke depan
    if (global.mode == "mahir"){
        var _loan = ds_map_exists(global.inventory, "Pinjaman") ? global.inventory[? "Pinjaman"] : 0;
        if (_loan > 0){
            var _safety = max(8, floor(_uang * 0.25));
            // cukup untuk bayar 10 + sisa aman, atau mendekati akhir game
            if (_uang >= 10 + _safety || (global.tanggal >= 20 && _uang >= 10)){
                return {type: "pinjaman", index: 1}; // Bayar Pinjaman
            }
        }
    }

    // 2) Tujuan finansial (mahir) kalau tabungan cukup & tidak ada pinjaman
    var _fi = scr_bot_pick_finansial();
    if (_fi >= 0) return {type: "finansial", index: _fi};

    // 3) Jual masakan dari board (sumber uang untuk membiayai kebahagiaan)
    var _board_resep = scr_bot_board_list("resep");
    var _best = -1;
    var _best_harga = -1;
    for (var i = 0; i < array_length(_board_resep); i++){
        var _ri = scr_bot_board_index("resep", _board_resep[i]);
        if (_ri >= 0 && scr_bot_can_craft(_ri)){
            if (global.recipes[_ri].harga > _best_harga){
                _best_harga = global.recipes[_ri].harga;
                _best = _ri;
            }
        }
    }
    if (_best >= 0) return {type: "jual_makanan", index: _best};

    // 4) Beli bahan (board) untuk resep board yang hampir bisa dibuat
    var _board_bahan = scr_bot_board_list("bahan");
    var _target = -1;
    var _target_price = 999999;
    for (var r = 0; r < array_length(_board_resep); r++){
        var _ri2 = scr_bot_board_index("resep", _board_resep[r]);
        if (_ri2 < 0) continue;

        var _req = global.recipes[_ri2].required;
        var _missing = 0;
        var _miss_names = [];
        for (var k = 0; k < array_length(_req); k++){
            var _nm = _req[k].bahan;
            var _butuh = _req[k].jumlah;
            var _have = ds_map_exists(global.inventory, _nm) ? global.inventory[? _nm] : 0;
            if (_have < _butuh){
                _missing += (_butuh - _have);
                array_push(_miss_names, _nm);
            }
        }

        if (_missing > 0 && _missing <= 2){
            for (var m = 0; m < array_length(_miss_names); m++){
                var _nm2 = _miss_names[m];
                var _on_board = false;
                for (var bb = 0; bb < array_length(_board_bahan); bb++){
                    if (_board_bahan[bb] == _nm2){ _on_board = true; break; }
                }
                if (!_on_board) continue;

                var _bi = scr_bot_find_bahan(_nm2);
                if (_bi >= 0){
                    var _pr = global.bahan_baku[_bi].harga;
                    if (_pr < _target_price && _uang >= _pr + 2){
                        _target_price = _pr;
                        _target = _bi;
                    }
                }
            }
        }
    }
    if (_target >= 0) return {type: "beli_bahan", index: _target};

    // 5) Asuransi (mahir) kalau belum aktif
    if (global.mode == "mahir" && !global.asuransi[0].kondisi && _uang >= 5){
        return {type: "beli_asuransi", index: 0};
    }

    // 6) Menabung untuk tujuan finansial kalau uang berlebih
    if (global.mode == "mahir" && _uang > _reserve + 8){
        var _amt = min(_uang - _reserve, 10);
        if (_amt > 0) return {type: "menabung", index: _amt};
    }

    // 7) Uang menipis -> kerja lepas
    if (_uang <= 2) return {type: "kerja_lepas", index: 0};

    // 8) Fallback
    return {type: "kerja_lepas", index: 0};
}
// Akhir 1 aksi bot: kalau activity point habis, tampilkan ringkasan & tunggu klik
function scr_bot_finish_action(){
    // Board setup ditunda sampai akhir giliran bot (setelah aksi terakhir)
    if (global.board_refill_pending && global.activity_points <= 0){
        global.board_refill_mode = true;
        global.bot_pending_summary_lines = array_create(array_length(global.bot_turn_log));
        for (var i = 0; i < array_length(global.bot_turn_log); i++){
            global.bot_pending_summary_lines[i] = global.bot_turn_log[i];
        }
        global.bot_pending_summary_mode = "turn";
        global.board_refill_then = "summary";
        global.bot_act_at = current_time + 600;
        room_restart();
        return;
    }

    if (global.activity_points <= 0){
        global.bot_summary_lines = array_create(array_length(global.bot_turn_log));
        for (var i = 0; i < array_length(global.bot_turn_log); i++){
            global.bot_summary_lines[i] = global.bot_turn_log[i];
        }
        global.bot_summary_mode = "turn";
        global.bot_summary_active = true;
        global.uiblocking = true; // blok UI lain selama ringkasan tampil
        global.bot_act_at = current_time + 600; // jeda sebelum klik diterima
        return;
    }

    scr_save_player();
    global.bot_act_at = current_time + 1400;
    room_restart();
}

function scr_bot_execute_action(_act){
    var _typ = _act.type;
    var _idx = _act.index;
    var _param = {};
    var _ok = false;

    // Pengaman: aksi kartu hanya boleh kalau kartunya masih ada di board
    if (_typ == "jual_makanan" && !scr_bot_board_available("resep", global.recipes[_idx].name)){
        _typ = "kerja_lepas";
    } else if (_typ == "beli_bahan" && !scr_bot_board_available("bahan", global.bahan_baku[_idx].name)){
        _typ = "kerja_lepas";
    } else if (_typ == "beli_kebutuhan" && !scr_bot_board_available("kebutuhan", global.kebutuhan[_idx].name)){
        _typ = "kerja_lepas";
    }

    scr_action_begin();

    if (_typ == "jual_makanan"){
        _param = { recipe: global.recipes[_idx].name, index: _idx, harga: global.recipes[_idx].harga };
        _ok = _scr_jual_makanan(_idx);
        if (_ok){
            global.Uang += global.recipes[_idx].harga;
            scr_bot_log("Jual masakan: " + global.recipes[_idx].name + " (+" + string(global.recipes[_idx].harga) + ")");
            scr_board_consume("resep", global.recipes[_idx].name);
        }
    } else if (_typ == "beli_bahan"){
        _param = { item: global.bahan_baku[_idx].name, index: _idx, harga: global.bahan_baku[_idx].harga };
        _ok = _scr_beli_bahan(_idx);
        if (_ok){
            global.Uang -= global.bahan_baku[_idx].harga;
            scr_bot_log("Beli bahan: " + global.bahan_baku[_idx].name + " (-" + string(global.bahan_baku[_idx].harga) + ")");
            scr_board_consume("bahan", global.bahan_baku[_idx].name);
        }
    } else if (_typ == "kerja_lepas"){
        _param = { nama: "Kerja Lepas", upah: 1 };
        global.Uang += 1;
        global.record[? "Kerja lepas"] += 1;
        _ok = true;
        scr_bot_log("Kerja Lepas (+1)");
    } else if (_typ == "beli_kebutuhan"){
        _param = { item: global.kebutuhan[_idx].name, index: _idx, harga: global.kebutuhan[_idx].harga };
        _ok = _scr_beli_kebutuhan(_idx);
        if (_ok){
            global.Uang -= global.kebutuhan[_idx].harga;
            scr_bot_log("Beli kebutuhan: " + global.kebutuhan[_idx].name + " (-" + string(global.kebutuhan[_idx].harga) + ")");
            scr_board_consume("kebutuhan", global.kebutuhan[_idx].name);
        }
    } else if (_typ == "pinjaman"){
        _param = { item: global.pinjamanan[_idx].name, index: _idx, harga: global.pinjamanan[_idx].harga };
        _ok = _scr_pinjaman(_idx);
        if (_ok){
            global.Uang += global.pinjamanan[_idx].harga;
            scr_bot_log("Pinjaman (+" + string(global.pinjamanan[_idx].harga) + ")");
        }
    } else if (_typ == "beli_asuransi"){
        _param = { item: global.asuransi[_idx].name, index: _idx, harga: global.asuransi[_idx].harga };
        _ok = scr_beli_asuransi(_idx);
        if (_ok) scr_bot_log("Beli asuransi (-" + string(global.asuransi[_idx].harga) + ")");
    } else if (_typ == "finansial"){
        _param = { item: global.Finansial[_idx].name, index: _idx, harga: global.Finansial[_idx].harga };
        _ok = _scr_finansial(_idx);
        if (_ok){
            global.tabungan -= global.Finansial[_idx].harga;
            scr_bot_log("Tujuan finansial: " + global.Finansial[_idx].name + " (+" + string(global.Finansial[_idx].kebahagiaan) + " poin)");
        }
    } else if (_typ == "menabung"){
        var _amt = clamp(_idx, 0, global.Uang);
        global.Uang -= _amt;
        global.tabungan += _amt;
        _ok = (_amt > 0);
        _param = { jumlah: _amt };
        scr_bot_log("Menabung (" + string(_amt) + " koin)");
    }

    // Kalau aksi gagal, pastikan tetap dapat uang (kerja lepas) supaya tidak stuck
    if (!_ok){
        _typ = "kerja_lepas";
        _param = { nama: "Kerja Lepas", upah: 1 };
        global.Uang += 1;
        global.record[? "Kerja lepas"] += 1;
        _ok = true;
        scr_bot_log("Kerja Lepas (+1)");
    }

    scr_action_end(_typ, _param, _ok);

    global.activity_points -= 1;

    // Jual masakan di mode mahir memunculkan kartu risiko (tampilan 1)
    if (_typ == "jual_makanan" && global.mode == "mahir"){
        global.tampilan = 1;
        scr_save_player();
        global.uiblocking = true; // risiko diselesaikan bot, blok klik manual
        global.bot_act_at = current_time + 1200;
        room_restart();
        return;
    }

    scr_bot_finish_action();
}

function scr_bot_policy_kuning(_idx){
    var _card = global.Resiko[_idx];
    if (_card.name == "Investasi emas"){
        // buka sesi Investasi Emas: semua pemain beli/jual emas
        global.player_sebelumnya = global.current_player;
        global.tampilan = 2;
        scr_save_player();
        scr_investasi_begin();
        scr_bot_log("Risiko kuning: Investasi emas");
        return;
    }
    if (_card.name == "Menang undian"){
        global.Uang += _card.biaya;
        scr_bot_log("Risiko kuning: Menang undian (+" + string(_card.biaya) + ")");
    } else if (_card.name == "Ulang tahun"){
        global.Uang += array_length(global.player_data);
        for (var i = 0; i < array_length(global.player_data); i++){
            if (i == global.current_player){
                global.Uang -= 1;
            } else if (global.player_data[i].uang > 0){
                global.player_data[i].uang -= 1;
            }
        }
        scr_bot_log("Risiko kuning: Ulang tahun");
    } else {
        scr_bot_log("Risiko kuning: " + _card.name);
    }
}

// ====== Aksi bot pada hari Donasi (tampilan 3) ======
function scr_donasi_has_bot(){
    if (!variable_global_exists("player_is_bot") || !is_array(global.player_is_bot)) return false;
    for (var i = 0; i < array_length(global.player_is_bot); i++){
        if (global.player_is_bot[i]) return true;
    }
    return false;
}

function scr_donasi_has_human(){
    if (!variable_global_exists("player_is_bot") || !is_array(global.player_is_bot)) return true;
    for (var i = 0; i < array_length(global.player_is_bot); i++){
        if (!global.player_is_bot[i]) return true;
    }
    return false;
}

// Perhitungan donasi bot: agresif untuk menang, tapi sisakan uang untuk hari berikutnya.
// (Nanti akan diganti/diperkaya dengan data set.)
function scr_bot_donation_amount(_p){
    var uang = global.player_data[_p].uang;
    if (uang < 1) return 0;

    var reserve = max(3, floor(uang * scr_dda_get("donation_reserve"))); // cadangan uang untuk masa depan
    var available = uang - reserve;
    if (available < 1) return 1; // tetap ikut donasi minimal

    var amt = floor(available * scr_dda_get("donation_pct"));
    if (amt < 1) amt = 1;
    if (amt > uang - 1) amt = uang - 1; // jangan sampai uang habis total
    return amt;
}

// Ranking donasi otomatis: donasi terbanyak = juara 1; jika sama, index pemain lebih besar menang.
function scr_donasi_auto_rank(_donasi){
    var n = array_length(_donasi);
    var idx = array_create(n);
    for (var i = 0; i < n; i++) idx[i] = i;

    // selection sort: donasi desc, tie -> index desc
    for (var i = 0; i < n - 1; i++){
        for (var j = 0; j < n - 1 - i; j++){
            var a = idx[j];
            var b = idx[j + 1];
            var swap = false;
            if (_donasi[a] < _donasi[b]) swap = true;
            else if (_donasi[a] == _donasi[b] && a < b) swap = true;
            if (swap){
                idx[j] = b;
                idx[j + 1] = a;
            }
        }
    }

    var juara = array_create(n, 0);
    for (var k = 0; k < n; k++){
        juara[idx[k]] = k + 1; // 1..n
    }
    return juara;
}

// Total koin dana pensiun: sisa uang + tabungan + sisa kartu bahan (1 koin/kartu)
function scr_pensiun_total(_p){
    var d = global.player_data[_p];
    var total = d.uang + d.tabungan;

    for (var i = 0; i < array_length(global.bahan_baku); i++){
        var nm = global.bahan_baku[i].name;
        if (ds_map_exists(d.inventory, nm)){
            total += d.inventory[? nm];
        }
    }
    return total;
}

// Ranking dana pensiun otomatis: total koin terbanyak = juara 1; tie -> index lebih besar menang
function scr_pensiun_auto_rank(){
    var n = array_length(global.player);
    var nilai = array_create(n);
    for (var i = 0; i < n; i++) nilai[i] = scr_pensiun_total(i);

    var idx = array_create(n);
    for (var i = 0; i < n; i++) idx[i] = i;

    for (var i = 0; i < n - 1; i++){
        for (var j = 0; j < n - 1 - i; j++){
            var a = idx[j];
            var b = idx[j + 1];
            var swap = false;
            if (nilai[a] < nilai[b]) swap = true;
            else if (nilai[a] == nilai[b] && a < b) swap = true;
            if (swap){
                idx[j] = b;
                idx[j + 1] = a;
            }
        }
    }

    var juara = array_create(n, 0);
    for (var k = 0; k < n; k++){
        juara[idx[k]] = k + 1;
    }
    return juara;
}

// Ringkasan donasi bot (ditampilkan setelah donasi diproses)
function scr_bot_show_donasi_summary(_juara, _donasi){
    global.bot_summary_lines = [];

    for (var p = 0; p < array_length(global.player_is_bot); p++){
        if (global.player_is_bot[p]){
            var _rank = _juara[p];
            var _line = "Donasi " + global.player[p] + ": " + string(_donasi[p]) + " koin";
            if (_rank >= 1 && _rank <= 3) _line += " (juara " + string(_rank) + ")";
            else _line += " (tidak juara)";
            array_push(global.bot_summary_lines, _line);
        }
    }

    global.bot_summary_mode = "donasi";
    global.bot_summary_active = true;
    global.uiblocking = true;
    global.bot_act_at = current_time + 600;
}

// Layout UI donasi mode campuran (player + bot): hanya kolom input, tanpa tombol juara
function scr_donasi_mixed_layout(){
    var n = array_length(global.player);
    var col_w = 200;
    var spacing = 20;
    var pad = 20;
    var total = n * col_w + (n - 1) * spacing;
    var bw = total + pad * 2;
    var bh = 200;

    var gui_w = display_get_gui_width();
    var gui_h = display_get_gui_height();
    var bx = (gui_w - bw) / 2;
    var by = (gui_h - bh) / 2;

    var cols = [];
    var cy = by + 70;
    for (var i = 0; i < n; i++){
        var cx = bx + pad + i * (col_w + spacing);
        array_push(cols, { x1 : cx, y1 : cy, x2 : cx + col_w, y2 : cy + 60 });
    }

    return { bx : bx, by : by, bw : bw, bh : bh, cols : cols };
}

function scr_bot_play_donasi(){
    if (!instance_exists(Obj_donasiUI)) return;

    // Kalau tidak ada bot sama sekali, biarkan UI/para pemain yang mengurus
    if (!scr_donasi_has_bot()) return;

    with (Obj_donasiUI){
        for (var p = 0; p < array_length(pemain_list); p++){
            if (global.player_is_bot[p] && donasi[p] == -1){
                donasi[p] = scr_bot_donation_amount(p);
            }
        }

        // Kalau semua pemain sudah mengisi (dan semuanya bot), sistem yang proses.
        // Jika masih ada pemain manusia, biarkan UI yang memproses saat mereka selesai.
        if (scr_donasi_has_human()) return;

        var _semua = true;
        for (var i = 0; i < array_length(donasi); i++){
            if (donasi[i] == -1){ _semua = false; break; }
        }

        if (_semua){
            var _j = scr_donasi_auto_rank(donasi);
            scr_donasi(_j, pemain_list, donasi);
            scr_bot_show_donasi_summary(_j, donasi);
            global.tampilan = 0;
        }
    }
}

// ====== Aksi bot pada Investasi Emas (tampilan 2) ======
// Mulai sesi Investasi Emas: urutan pemain manusia dulu, baru bot
function scr_investasi_begin(){
    global.investasi_queue = [];

    if (variable_global_exists("player_is_bot") && is_array(global.player_is_bot)){
        for (var i = 0; i < array_length(global.player_is_bot); i++){
            if (!global.player_is_bot[i]) array_push(global.investasi_queue, i);
        }
        for (var i = 0; i < array_length(global.player_is_bot); i++){
            if (global.player_is_bot[i]) array_push(global.investasi_queue, i);
        }
    } else {
        for (var i = 0; i < array_length(global.player); i++) array_push(global.investasi_queue, i);
    }

    global.investasi_idx = 0;

    if (array_length(global.investasi_queue) > 0){
        global.current_player = global.investasi_queue[0];
        scr_load_player();
    }
}

// Lanjut ke pemain berikutnya dalam urutan investasi
function scr_investasi_next(){
    scr_save_player();

    global.investasi_idx += 1;

    if (global.investasi_idx >= array_length(global.investasi_queue)){
        // sesi selesai
        if (global.day != "sabtu"){
            if (global.activity_points <= 0){
                if (global.player_sebelumnya != array_length(global.player) - 1){
                    global.activity_points = 2;
                }
                global.current_player = global.player_sebelumnya;
                global.tampilan = 0;
                scr_load_player();
                scr_next_player();
            } else {
                global.current_player = global.player_sebelumnya;
                global.tampilan = 0;
                scr_load_player();
            }
        } else {
            global.tampilan = 0;
            global.activity_points = 0;
            global.current_player = 0;
            scr_load_player();
        }

        global.investasi_queue = [];
        global.investasi_idx = 0;
    } else {
        global.current_player = global.investasi_queue[global.investasi_idx];
        scr_load_player();
    }
}

function scr_bot_play_investasi(){
    if (current_time < global.bot_act_at) return;

    var _harga = global.harga_emas;
    var _emas = ds_map_exists(global.inventory, "Emas") ? global.inventory[? "Emas"] : 0;
    var _did = false;

    // Rule-based: beli kalau uang longgar & emas sedikit, selain itu jual kalau punya emas
    if (global.Uang >= _harga + scr_dda_get("invest_margin") && _emas < 2){
        var _qty = floor((global.Uang - 2) / _harga);
        if (_qty < 1) _qty = 1;
        if (_qty > scr_dda_get("invest_max_buy")) _qty = scr_dda_get("invest_max_buy");

        scr_action_begin();
        global.Uang -= _harga * _qty;
        global.inventory[? "Emas"] += _qty;
        scr_action_end("beli_emas", { harga: _harga, jumlah: _qty }, true);
        scr_bot_log("Investasi emas: beli " + string(_qty) + " @ harga " + string(_harga) + " (-" + string(_harga * _qty) + ")");
        _did = true;
    } else if (_emas > 0){
        var _qty2 = min(_emas, 2);
        scr_action_begin();
        global.inventory[? "Emas"] -= _qty2;
        global.Uang += _harga * _qty2;
        scr_action_end("jual_emas", { harga: _harga, jumlah: _qty2 }, true);
        scr_bot_log("Investasi emas: jual " + string(_qty2) + " @ harga " + string(_harga) + " (+" + string(_harga * _qty2) + ")");
        _did = true;
    }

    if (!_did){
        scr_bot_log("Investasi emas: tidak ada aksi (harga " + string(_harga) + ")");
    }

    // Tampilkan ringkasan bot, tunggu klik sebelum lanjut ke pemain berikutnya
    global.bot_summary_lines = array_create(array_length(global.bot_turn_log));
    for (var i = 0; i < array_length(global.bot_turn_log); i++){
        global.bot_summary_lines[i] = global.bot_turn_log[i];
    }
    global.bot_summary_mode = "investasi";
    global.bot_summary_active = true;
    global.uiblocking = true;
    global.bot_act_at = current_time + 600;
}

// Lanjut giliran setelah ringkasan investasi emas bot
function scr_bot_investasi_advance(){
    scr_investasi_next();

    global.bot_turn_log = [];
    global.bot_log_owner = global.current_player;
    global.bot_act_at = current_time + 1200;
    room_restart();
}

// ====== Keputusan asuransi bot untuk kartu risiko ======
// Bot hanya memutuskan: pakai asuransi atau tidak.
function scr_bot_wants_insurance(_biaya){
    if (!variable_global_exists("asuransi")) return false;
    if (!global.asuransi[0].kondisi) return false;
    // pakai asuransi kalau biaya cukup besar, supaya uang tidak habis
    return (_biaya >= scr_dda_get("insurance_threshold"));
}

// Terapkan efek kartu merah untuk giliran bot (auto putuskan asuransi tiap pemain)
function scr_bot_apply_merah(_biaya){
    var _used_names = "";

    for (var p = 0; p < array_length(global.player_data); p++){
        var _aktif = (p == global.current_player);
        var _asur  = _aktif ? global.asuransi[0] : global.player_data[p].asuransi[0];
        var _uang  = _aktif ? global.Uang : global.player_data[p].uang;
        if (_asur.kondisi && _uang > 0){
            _asur.kondisi = false;
            if (string_length(_used_names) > 0) _used_names += ", ";
            _used_names += global.player[p];
            continue;
        }
        if (_aktif){
            scr_bot_pay_or_raise(_biaya);
        } else {
            global.player_data[p].uang = max(0, global.player_data[p].uang - _biaya);
        }
    }

    if (string_length(_used_names) > 0){
        scr_bot_log("Kartu merah - pakai asuransi: " + _used_names);
    } else {
        scr_bot_log("Kartu merah - tidak ada yang pakai asuransi");
    }
}

// Bot mencari uang kalau tidak cukup: jual emas -> jual kebutuhan -> pinjaman darurat
function scr_bot_raise_funds(_need){
    // 1) Jual emas sesuai harga papan
    if (global.Uang < _need){
        while (global.Uang < _need && ds_map_exists(global.inventory, "Emas") && global.inventory[? "Emas"] > 0){
            global.inventory[? "Emas"] -= 1;
            global.Uang += global.harga_emas;
            scr_bot_log("Kekurangan uang: jual emas (+" + string(global.harga_emas) + ")");
        }
    }

    // 2) Jual aneka kebutuhan (setengah harga beli)
    if (global.Uang < _need){
        for (var i = 0; i < array_length(global.kebutuhan); i++){
            var _it = global.kebutuhan[i];
            var _nm = _it.name;
            while (global.Uang < _need && ds_map_exists(global.record, _nm) && global.record[? _nm] > 0){
                global.record[? _nm] -= 1;
                var _hj = floor(_it.harga / 2);
                global.Uang += _hj;
                scr_bot_log("Kekurangan uang: jual kebutuhan " + _nm + " (+" + string(_hj) + ")");
            }
            if (global.Uang >= _need) break;
        }
    }

    // 3) Pinjaman darurat (+10)
    if (global.Uang < _need){
        if (ds_map_exists(global.inventory, "Pinjaman")){
            global.inventory[? "Pinjaman"] += 1;
            global.Uang += 10;
            scr_bot_log("Kekurangan uang: pinjaman darurat (+10)");
        }
    }
}

// Bayar biaya risiko; kalau kurang, otomatis jalankan opsi "Player Kekurangan Uang"
function scr_bot_pay_or_raise(_payment){
    if (_payment <= 0) return;
    if (global.Uang < _payment){
        scr_bot_log("Uang tidak cukup -> opsi Player Kekurangan Uang");
        scr_bot_raise_funds(_payment);
    }
    global.Uang = max(0, global.Uang - _payment);
}

// Setelah kartu risiko (dipilih pemain) diterapkan pada giliran bot
function scr_bot_after_risk(){
    global.tampilan = 0;

    if (global.activity_points <= 0){
        // kalau ada kartu board yang diambil, tampilkan board dulu di akhir giliran
        if (global.board_refill_pending){
            global.board_refill_mode = true;
            global.bot_pending_summary_lines = array_create(array_length(global.bot_turn_log));
            for (var i = 0; i < array_length(global.bot_turn_log); i++){
                global.bot_pending_summary_lines[i] = global.bot_turn_log[i];
            }
            global.bot_pending_summary_mode = "turn";
            global.board_refill_then = "summary";
            global.bot_act_at = current_time + 600;
            room_restart();
            return;
        }

        global.bot_summary_lines = array_create(array_length(global.bot_turn_log));
        for (var i = 0; i < array_length(global.bot_turn_log); i++){
            global.bot_summary_lines[i] = global.bot_turn_log[i];
        }
        global.bot_summary_mode = "turn";
        global.bot_summary_active = true;
        global.uiblocking = true;
        global.bot_act_at = current_time + 600;
    } else {
        scr_save_player();
        global.bot_act_at = current_time + 1200;
        room_restart();
    }
}

function scr_bot_resolve_risk(){
    if (!variable_global_exists("Resiko") || !is_array(global.Resiko) || array_length(global.Resiko) == 0){
        global.tampilan = 0;
        return;
    }

    var _i = irandom(array_length(global.Resiko) - 1);
    var _kartu = global.Resiko[_i];
    var _biaya = variable_struct_exists(_kartu, "biaya") ? _kartu.biaya : 0;

    scr_action_begin();

    if (_kartu.warna == "hijau"){
        if (global.asuransi[0].kondisi && _biaya >= scr_dda_get("insurance_threshold")){
            global.asuransi[0].kondisi = false;
            scr_bot_log("Risiko: " + _kartu.name + " (ditangkal asuransi)");
        } else {
            global.Uang -= _biaya;
            scr_bot_log("Risiko: " + _kartu.name + " (-" + string(_biaya) + ")");
        }
        global.record[? "kartu hijau"] += 1;
    } else if (_kartu.warna == "merah"){
        for (var p = 0; p < array_length(global.player_data); p++){
            var _aktif = (p == global.current_player);
            var _asur  = _aktif ? global.asuransi[0] : global.player_data[p].asuransi[0];
            var _uang  = _aktif ? global.Uang : global.player_data[p].uang;
            if (_asur.kondisi && _uang > 0){
                _asur.kondisi = false;
                continue;
            }
            if (_aktif) global.Uang = max(0, global.Uang - _biaya);
            else global.player_data[p].uang = max(0, global.player_data[p].uang - _biaya);
        }
        scr_bot_log("Risiko: " + _kartu.name + " (-" + string(_biaya) + " semua pemain)");
        global.record[? "kartu merah"] += 1;
    } else if (_kartu.warna == "pink"){
        global.record[? "kartu pink"] += 1;
        scr_pink(_i);
        scr_bot_log("Risiko: " + _kartu.name + " (efek bahan)");
    } else if (_kartu.warna == "kuning"){
        global.record[? "kartu kuning"] += 1;
        scr_bot_policy_kuning(_i);
    }

    scr_action_end("kartu_" + _kartu.warna, { card: _kartu.name, index: _i, biaya: _biaya }, true);

    global.tampilan = 0;

    scr_bot_finish_action();
}

// Dipanggil saat pemain klik ringkasan giliran bot
function scr_bot_summary_next(){
    var _mode = variable_global_exists("bot_summary_mode") ? global.bot_summary_mode : "turn";

    global.bot_summary_active = false;
    global.uiblocking = false;
    global.bot_summary_mode = "turn";

    // Ringkasan donasi -> selesai, lanjut hari berikutnya
    if (_mode == "donasi"){
        global.bot_turn_log = [];
        global.tampilan = 0;
        global.activity_points = 0;
        global.current_player = 0;
        scr_load_player();
        global.bot_act_at = current_time + 1200;
        room_restart();
        return;
    }

    // Ringkasan investasi emas -> lanjut ke pemain berikutnya
    if (_mode == "investasi"){
        scr_bot_investasi_advance();
        return;
    }

    // Ringkasan hasil dana pensiun -> lanjut ke layar rekap
    if (_mode == "pensiun"){
        global.bot_turn_log = [];
        global.rekap = true;
        global.tampilan = 4;
        global.activity_points = 0;
        global.bot_act_at = current_time + 1200;
        room_restart();
        return;
    }

    if (global.activity_points <= 0){
        if (global.current_player < 3) global.activity_points = 2;
        scr_next_player();
    }

    global.bot_turn_log = [];
    global.bot_log_owner = global.current_player;
    global.bot_act_at = current_time + 1200;
    room_restart();
}

function scr_bot_policy_step(){
    if (!variable_global_exists("player_is_bot")) return;
    if (!is_array(global.player_is_bot)) return;
    if (!variable_global_exists("bot_act_at")) global.bot_act_at = 0;
    if (!variable_global_exists("bot_summary_active")) global.bot_summary_active = false;
    if (!variable_global_exists("board_ui_active")) global.board_ui_active = false;

    // update DDA (sekali per turn)
    scr_dda_update();

    // Board setup sedang tampil -> semua bot diam, turn berikutnya tertunda
    if (global.board_ui_active) return;

    // Ringkasan giliran terbuka -> tunggu klik pemain
    if (global.bot_summary_active) return;

    // Hari Donasi: bot ikut mengisi donasinya sendiri
    if (global.tampilan == 3){
        scr_bot_play_donasi();
        return;
    }

    // Hari Investasi Emas: hanya giliran bot yang diotomasi
    if (global.tampilan == 2){
        var _cp2 = global.current_player;
        if (_cp2 >= 0 && _cp2 < array_length(global.player_is_bot) && global.player_is_bot[_cp2]){
            global.uiblocking = true; // blok klik manual saat giliran bot
            scr_bot_begin_turn_log();
            scr_bot_play_investasi();
        }
        return;
    }

    var _cp = global.current_player;
    if (_cp < 0 || _cp >= array_length(global.player_is_bot)) return;
    if (!global.player_is_bot[_cp]) return;

    scr_bot_begin_turn_log();

    // Misi dipilih oleh pemain (acak, tidak boleh dipilih bot).
    // Jangan blokir UI supaya pemain bisa mengklik pilihan misi.
    if (instance_exists(obj_game_manager) && obj_game_manager.tampilkan_misi){
        return;
    }

    global.uiblocking = true; // selama giliran bot, input manual diblokir

    // Kartu risiko terbuka: kartu DIPILIH PEMAIN (acak), bot hanya menunggu.
    // Jangan blokir UI supaya pemain bisa memilih kartu.
    if (global.tampilan == 1){
        global.uiblocking = false;
        return;
    }

    if (global.tampilan != 0) return;

    // Narasi/dialog sedang tampil -> bot diam dulu, beri jeda setelah ditutup
    if (variable_global_exists("dialog_open") && global.dialog_open){
        global.bot_act_at = current_time + 800;
        return;
    }

    if (global.activity_points <= 0) return;
    if (current_time < global.bot_act_at) return;

    var _act = scr_bot_pick_action();
    scr_bot_execute_action(_act);
}
