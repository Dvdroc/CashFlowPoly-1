function scr_autotest_match_count(_type, _amount) {
    if (is_undefined(_amount)) _amount = 1;
    if (!variable_struct_exists(global.autotest_match_counts, _type)) {
        global.autotest_match_counts[$ _type] = 0;
    }
    global.autotest_match_counts[$ _type] += _amount;
}

function scr_autotest_match_make_inventory() {
    var _inventory = ds_map_create();
    ds_map_add(_inventory, "Nasi", 10);
    ds_map_add(_inventory, "Sayur", 10);
    ds_map_add(_inventory, "Tahu", 10);
    ds_map_add(_inventory, "Telur", 10);
    ds_map_add(_inventory, "Daging", 10);
    ds_map_add(_inventory, "Emas", 2);
    ds_map_add(_inventory, "Pinjaman", 0);
    return _inventory;
}

function scr_autotest_match_make_record() {
    var _record = ds_map_create();

    ds_map_add(_record, "Sepatu", 0);
    ds_map_add(_record, "Buku", 0);
    ds_map_add(_record, "Jam tangan", 0);
    ds_map_add(_record, "Sepeda", 0);

    ds_map_add(_record, "Travelling", 0);
    ds_map_add(_record, "Rumah", 0);
    ds_map_add(_record, "Tv dan sofa", 0);
    ds_map_add(_record, "Kebun", 0);
    ds_map_add(_record, "Mobil", 0);

    ds_map_add(_record, "Kerja lepas", 0);
    ds_map_add(_record, "kartu hijau", 0);
    ds_map_add(_record, "kartu merah", 0);
    ds_map_add(_record, "kartu pink", 0);
    ds_map_add(_record, "kartu kuning", 0);

    ds_map_add(_record, "donasi juara 1", 0);
    ds_map_add(_record, "donasi juara 2", 0);
    ds_map_add(_record, "donasi juara 3", 0);
    ds_map_add(_record, "total donasi", 0);

    ds_map_add(_record, "pensiun juara 1", 0);
    ds_map_add(_record, "pensiun juara 2", 0);
    ds_map_add(_record, "pensiun juara 3", 0);

    return _record;
}

function scr_autotest_match_make_player(_name) {
    return {
        uang: 1000,
        tabungan: 200,
        inventory: scr_autotest_match_make_inventory(),
        record: scr_autotest_match_make_record(),
        baked_goods: [],
        asuransi: [{name: "beli asuransi", harga: 1, kondisi: false}],
        misi_T: 0
    };
}

function scr_autotest_match_setup() {
    global.autotest_failures = 0;
    global.autotest_messages = [];
    global.autotest_match_counts = {};

    global.bahan_baku = [
        {name: "Nasi", harga_dasar: 1, harga: 1},
        {name: "Sayur", harga_dasar: 2, harga: 2},
        {name: "Tahu", harga_dasar: 3, harga: 3},
        {name: "Telur", harga_dasar: 4, harga: 4},
        {name: "Daging", harga_dasar: 5, harga: 5}
    ];

    global.recipes = [
        {
            name: "Nasi Goreng",
            required: [
                {bahan: "Nasi", jumlah: 1},
                {bahan: "Telur", jumlah: 1}
            ],
            count: 1,
            harga: 10
        },
        {
            name: "Sate",
            required: [
                {bahan: "Daging", jumlah: 2},
                {bahan: "Nasi", jumlah: 1}
            ],
            count: 1,
            harga: 15
        }
    ];

    global.kebutuhan = [
        {name: "Sepatu", type: "P", harga: 2, kebahagiaan: 1},
        {name: "Buku", type: "P", harga: 2, kebahagiaan: 1},
        {name: "Jam tangan", type: "T", harga: 6, kebahagiaan: 5},
        {name: "Sepeda", type: "S", harga: 4, kebahagiaan: 3}
    ];

    global.Finansial = [
        {name: "Travelling", harga: 30, kebahagiaan: 28},
        {name: "Rumah", harga: 35, kebahagiaan: 35},
        {name: "Tv dan sofa", harga: 25, kebahagiaan: 20},
        {name: "Kebun", harga: 28, kebahagiaan: 25},
        {name: "Mobil", harga: 32, kebahagiaan: 32}
    ];

    global.kerjalepas = [{name: "Kerja Lepas", harga: 1}];

    global.pinjamanan = [
        {name: "Pinjaman", harga: 10, kebahagiaan: -15},
        {name: "Bayar Pinjaman", harga: -10, kebahagiaan: 0}
    ];

    global.asuransi = [{name: "beli asuransi", harga: 1, kondisi: false}];

    global.Resiko = [
        {name: "Wisuda kelulusan", biaya: 6, warna: "hijau"},
        {name: "Kecelakaan", biaya: 3, warna: "merah"},
        {name: "Sakit", biaya: 2, warna: "pink"},
        {name: "Menang undian", biaya: 5, warna: "kuning"}
    ];

    global.peduli_donasi = [
        {name: "donasi juara 1", kebahagiaan: 7},
        {name: "donasi juara 2", kebahagiaan: 5},
        {name: "donasi juara 3", kebahagiaan: 2}
    ];

    global.dana_pensiun = [
        {name: "pensiun juara 1", kebahagiaan: 5},
        {name: "pensiun juara 2", kebahagiaan: 3},
        {name: "pensiun juara 3", kebahagiaan: 1}
    ];

    global.player = ["Auto A", "Auto B", "Auto C", "Auto D"];
    global.player_data = [
        scr_autotest_match_make_player("Auto A"),
        scr_autotest_match_make_player("Auto B"),
        scr_autotest_match_make_player("Auto C"),
        scr_autotest_match_make_player("Auto D")
    ];

    global.story = {};
    global.quest_chain = {};
    global.nama_kelompok = "AUTOTEST";
    global.mode = "mahir";
    global.current_player = 0;
    global.turn_index = 0;
    global.activity_points = 2;
    global.tampilan = 0;
    global.day = "senin";
    global.tanggal = 1;
    global.pekan = 0;
    global.Uang = 0;
    global.tabungan = 0;
    global.misi_T = 0;
    global.inventory = ds_map_create();
    global.record = ds_map_create();
    global.baked_goods = [];
    global.resiko_aktif = [];
    global.harga_emas = 5;
    global.player_sebelumnya = 0;
    global.rekap = false;
    global.endgame = false;
    global.uiblocking = false;
    global.testing = false;
    global.session_id = "autotest_match_session";
    global.match_logs = [];
    global.match_events = [];
    global.action_context = undefined;

    var _bot_setup_loaded = scr_bot_setup_load_and_apply();
    if (variable_global_exists("bot_setup_errors")) {
        for (var _e = 0; _e < array_length(global.bot_setup_errors); _e++) {
            show_debug_message("BOT SETUP ERROR: " + global.bot_setup_errors[_e]);
        }
    }
    if (variable_global_exists("bot_setup_warnings")) {
        for (var _w = 0; _w < array_length(global.bot_setup_warnings); _w++) {
            show_debug_message("BOT SETUP WARNING: " + global.bot_setup_warnings[_w]);
        }
    }
    scr_autotest_check(_bot_setup_loaded, "bot setup loaded from bot_setup.json");
    scr_autotest_check(!variable_global_exists("bot_setup_errors") || array_length(global.bot_setup_errors) == 0, "bot setup valid");

    scr_load_player();

    scr_autotest_check(array_length(global.player_data) == 4, "match setup 4 players");
    scr_autotest_check(global.mode == "mahir", "match setup mode mahir");
    scr_autotest_check(global.tanggal == 1, "match setup tanggal 1");
}

function scr_autotest_match_advance_day() {
    global.activity_points = 2;

    if (global.day == "senin") {
        global.day = "selasa";
        global.tanggal += 1;
        global.tampilan = 0;
    } else if (global.day == "selasa") {
        global.day = "rabu";
        global.tanggal += 1;
        global.tampilan = 0;
    } else if (global.day == "rabu") {
        global.day = "kamis";
        global.tanggal += 1;
        global.tampilan = 0;
    } else if (global.day == "kamis") {
        global.day = "jumat";
        global.tanggal += 1;
        global.tampilan = 3;
    } else if (global.day == "jumat") {
        global.day = "sabtu";
        global.tanggal += 1;
        global.tampilan = 2;
    } else if (global.day == "sabtu") {
        global.day = "senin";
        global.tanggal += 2;
        global.tampilan = 0;
    }

    for (var _i = 0; _i < array_length(global.resiko_aktif); _i++) {
        global.resiko_aktif[_i].sisa_hari -= 1;
    }
}

function scr_autotest_match_finish_turn() {
    global.activity_points -= 1;

    if (global.activity_points <= 0) {
        if (global.current_player < 3) {
            global.activity_points = 2;
        }

        scr_next_player();

        if (global.current_player == 0 && global.activity_points <= 0) {
            scr_autotest_match_advance_day();
        }
    } else {
        scr_save_player();
    }
}

function scr_autotest_match_donation() {
    var _pemain = [0, 1, 2, 3];
    var _juara = [1, 2, 3, 2];
    var _donasi = [5, 5, 5, 5];

    for (var _i = 0; _i < array_length(global.player_data); _i++) {
        if (global.player_data[_i].uang < _donasi[_i]) {
            global.player_data[_i].uang += 10;
        }
    }

    scr_donasi(_juara, _pemain, _donasi);
    scr_autotest_match_count("donasi", 4);
}

function scr_autotest_match_investment() {
    for (var _i = 0; _i < array_length(global.player_data); _i++) {
        global.current_player = _i;
        scr_load_player();

        var _tipe = "";
        var _jumlah = 1;
        var _sukses = false;

        scr_action_begin(_i);

        if (_i mod 2 == 0) {
            _tipe = "beli_emas";
            _jumlah = 2;

            if (global.Uang >= global.harga_emas * _jumlah) {
                global.Uang -= global.harga_emas * _jumlah;
                global.inventory[? "Emas"] += _jumlah;
                _sukses = true;
            }
        } else {
            _tipe = "jual_emas";

            if (global.inventory[? "Emas"] >= _jumlah) {
                global.inventory[? "Emas"] -= _jumlah;
                global.Uang += global.harga_emas * _jumlah;
                _sukses = true;
            }
        }

        scr_action_end(_tipe, {harga: global.harga_emas, jumlah: _jumlah}, _sukses);
        scr_autotest_match_count(_tipe);
        scr_save_player();
    }

    global.current_player = 0;
    scr_load_player();
}

function scr_autotest_match_resolve_phase() {
    if (global.tampilan == 3) {
        scr_autotest_match_donation();
        global.activity_points = 0;
        scr_autotest_match_advance_day();
        return true;
    }

    if (global.tampilan == 2) {
        scr_autotest_match_investment();
        global.activity_points = 0;
        scr_autotest_match_advance_day();
        return true;
    }

    return false;
}

function scr_autotest_match_prepare_ingredients() {
    var _bahan = ["Nasi", "Sayur", "Tahu", "Telur", "Daging"];

    for (var _i = 0; _i < array_length(_bahan); _i++) {
        if (!ds_map_exists(global.inventory, _bahan[_i])) {
            ds_map_add(global.inventory, _bahan[_i], 10);
        } else {
            global.inventory[? _bahan[_i]] = max(global.inventory[? _bahan[_i]], 10);
        }
    }
}

function scr_autotest_match_prepare_risk() {
    global.asuransi[0].kondisi = false;

    for (var _i = 0; _i < array_length(global.player_data); _i++) {
        global.player_data[_i].asuransi[0].kondisi = false;
    }
}

function scr_autotest_match_do_coverage_action(_tipe) {
    var _aksi = _tipe;
    var _param = {};
    var _sukses = false;
    var _risk_index = -1;

    if (_tipe == "jual_makanan") scr_autotest_match_prepare_ingredients();
    if (_tipe == "finansial") global.tabungan = max(global.tabungan, 100);
    if (_tipe == "jual_kebutuhan") {
        global.record[? "Sepatu"] = max(global.record[? "Sepatu"], 1);
        global.player_data[global.current_player].record[? "Sepatu"] = max(global.player_data[global.current_player].record[? "Sepatu"], 1);
    }
    if (_tipe == "pinjaman_bayar") {
        global.inventory[? "Pinjaman"] = max(global.inventory[? "Pinjaman"], 1);
        global.Uang = max(global.Uang, 20);
    }
    if (_tipe == "beli_emas") global.Uang = max(global.Uang, global.harga_emas * 2);
    if (_tipe == "jual_emas") global.inventory[? "Emas"] = max(global.inventory[? "Emas"], 1);
    if (_tipe == "kartu_hijau" || _tipe == "kartu_merah" || _tipe == "kartu_pink" || _tipe == "kartu_kuning") {
        scr_autotest_match_prepare_risk();
    }

    scr_action_begin(global.current_player);

    if (_tipe == "beli_bahan") {
        _sukses = _scr_beli_bahan(0);
        if (_sukses) global.Uang -= global.bahan_baku[0].harga;
        _param = {item: global.bahan_baku[0].name, index: 0, harga: global.bahan_baku[0].harga};
    } else if (_tipe == "jual_makanan") {
        _sukses = _scr_jual_makanan(0);
        if (_sukses) global.Uang += global.recipes[0].harga;
        _param = {recipe: global.recipes[0].name, index: 0, harga: global.recipes[0].harga};
    } else if (_tipe == "kerja_lepas") {
        global.Uang += 1;
        global.record[? "Kerja lepas"] += 1;
        _sukses = true;
        _param = {nama: "Kerja Lepas", upah: 1};
    } else if (_tipe == "beli_kebutuhan") {
        _sukses = _scr_beli_kebutuhan(0);
        if (_sukses) global.Uang -= global.kebutuhan[0].harga;
        _param = {item: global.kebutuhan[0].name, index: 0, harga: global.kebutuhan[0].harga};
    } else if (_tipe == "jual_kebutuhan") {
        _sukses = scr_jual_aneka_kebutuhan(global.current_player, "Sepatu", global.kebutuhan[0].harga);
        if (_sukses) scr_load_player();
        _param = {item: "Sepatu", harga: global.kebutuhan[0].harga};
    } else if (_tipe == "finansial") {
        _sukses = _scr_finansial(0);
        if (_sukses) global.tabungan -= global.Finansial[0].harga;
        _param = {item: global.Finansial[0].name, index: 0, harga: global.Finansial[0].harga};
    } else if (_tipe == "pinjaman") {
        _sukses = _scr_pinjaman(0);
        if (_sukses) global.Uang += global.pinjamanan[0].harga;
        _param = {item: global.pinjamanan[0].name, index: 0, harga: global.pinjamanan[0].harga};
    } else if (_tipe == "pinjaman_bayar") {
        _aksi = "pinjaman";
        _sukses = _scr_pinjaman(1);
        if (_sukses) global.Uang += global.pinjamanan[1].harga;
        _param = {item: global.pinjamanan[1].name, index: 1, harga: global.pinjamanan[1].harga};
    } else if (_tipe == "kartu_hijau") {
        _risk_index = scr_bot_risk_next("hijau");
        if (_risk_index >= 0) {
            _sukses = scr_hijau(_risk_index);
            if (_sukses) {
                global.Uang -= global.Resiko[_risk_index].biaya;
                global.record[? "kartu hijau"] += 1;
            }
            _param = {card: global.Resiko[_risk_index].name, index: _risk_index, biaya: global.Resiko[_risk_index].biaya};
        }
    } else if (_tipe == "kartu_merah") {
        _risk_index = scr_bot_risk_next("merah");
        if (_risk_index >= 0) {
            scr_merah(_risk_index);
            global.record[? "kartu merah"] += 1;
            _sukses = true;
            _param = {card: global.Resiko[_risk_index].name, index: _risk_index, biaya: global.Resiko[_risk_index].biaya};
        }
    } else if (_tipe == "kartu_pink") {
        _risk_index = scr_bot_risk_next("pink");
        if (_risk_index >= 0) {
            scr_pink(_risk_index);
            global.record[? "kartu pink"] += 1;
            _sukses = true;
            _param = {card: global.Resiko[_risk_index].name, index: _risk_index, biaya: global.Resiko[_risk_index].biaya};
        }
    } else if (_tipe == "kartu_kuning") {
        _risk_index = scr_bot_risk_next("kuning");
        if (_risk_index >= 0) {
            _sukses = scr_bot_apply_kuning(_risk_index);
            if (_sukses) global.record[? "kartu kuning"] += 1;
            _param = {card: global.Resiko[_risk_index].name, index: _risk_index, biaya: global.Resiko[_risk_index].biaya};
        }
    } else if (_tipe == "beli_emas") {
        var _jumlah_beli = 2;
        if (global.Uang >= global.harga_emas * _jumlah_beli) {
            global.Uang -= global.harga_emas * _jumlah_beli;
            global.inventory[? "Emas"] += _jumlah_beli;
            _sukses = true;
        }
        _param = {harga: global.harga_emas, jumlah: _jumlah_beli};
    } else if (_tipe == "jual_emas") {
        var _jumlah_jual = 1;
        if (global.inventory[? "Emas"] >= _jumlah_jual) {
            global.inventory[? "Emas"] -= _jumlah_jual;
            global.Uang += global.harga_emas * _jumlah_jual;
            _sukses = true;
        }
        _param = {harga: global.harga_emas, jumlah: _jumlah_jual};
    } else if (_tipe == "pinjaman_darurat") {
        _sukses = scr_pinjaman_darurat(global.current_player);
        if (_sukses) scr_load_player();
        _param = {};
    } else if (_tipe == "beli_asuransi") {
        _sukses = scr_beli_asuransi(0);
        _param = {item: global.asuransi[0].name, index: 0, harga: global.asuransi[0].harga};
    }

    scr_action_end(_aksi, _param, _sukses);
    scr_autotest_check(_sukses, "coverage action " + _tipe + " succeeded");
    scr_autotest_match_count(_aksi);
    scr_autotest_match_finish_turn();
}

function scr_autotest_match_do_safe_action(_tipe) {
    var _sukses = false;
    var _param = {};

    if (_tipe == "jual_makanan") scr_autotest_match_prepare_ingredients();
    if (_tipe == "beli_bahan") global.Uang = max(global.Uang, global.bahan_baku[0].harga);

    scr_action_begin(global.current_player);

    if (_tipe == "kerja_lepas") {
        global.Uang += 1;
        global.record[? "Kerja lepas"] += 1;
        _sukses = true;
        _param = {nama: "Kerja Lepas", upah: 1};
    } else if (_tipe == "beli_bahan") {
        _sukses = _scr_beli_bahan(0);
        if (_sukses) global.Uang -= global.bahan_baku[0].harga;
        _param = {item: global.bahan_baku[0].name, index: 0, harga: global.bahan_baku[0].harga};
    } else if (_tipe == "jual_makanan") {
        _sukses = _scr_jual_makanan(0);
        if (_sukses) global.Uang += global.recipes[0].harga;
        _param = {recipe: global.recipes[0].name, index: 0, harga: global.recipes[0].harga};
    }

    scr_action_end(_tipe, _param, _sukses);
    scr_autotest_match_count(_tipe);
    scr_autotest_match_finish_turn();
}

function scr_autotest_match_save_and_validate() {
    save_game_to_slot(0);

    var _path = working_directory + "save/slot0.sav";
    var _file = file_text_open_read(_path);
    var _save = undefined;

    if (_file != -1) {
        var _text = "";
        while (!file_text_eof(_file)) {
            _text += file_text_readln(_file);
        }
        file_text_close(_file);

        _save = json_parse(_text);
    }

    scr_autotest_check(!is_undefined(_save), "match save file exists and parses");

    if (!is_undefined(_save)) {
        scr_autotest_check(variable_struct_exists(_save, "session_id"), "save has session_id");
        scr_autotest_check(variable_struct_exists(_save, "turn_index"), "save has turn_index");
        scr_autotest_check(variable_struct_exists(_save, "match_logs"), "save has match_logs");
        scr_autotest_check(variable_struct_exists(_save, "match_events"), "save has match_events");
        scr_autotest_check(variable_struct_exists(_save, "players"), "save has players");
        scr_autotest_check(array_length(_save.match_events) == array_length(global.match_events), "save match_events count matches");
        scr_autotest_check(array_length(_save.match_logs) > 0, "save match_logs not empty");
        scr_autotest_check(array_length(_save.players) == 4, "save has 4 players");
        scr_autotest_check(array_length(_save.match_logs) > 0 && variable_struct_exists(_save.match_logs[0], "tampilan"), "save snapshots have tampilan");
    }

    return _path;
}

function scr_autotest_match_play_run() {
    scr_autotest_match_setup();

    var _coverage = [
        "beli_bahan",
        "jual_makanan",
        "kerja_lepas",
        "beli_kebutuhan",
        "jual_kebutuhan",
        "finansial",
        "pinjaman",
        "pinjaman_bayar",
        "kartu_hijau",
        "kartu_merah",
        "kartu_pink",
        "kartu_kuning",
        "beli_emas",
        "jual_emas",
        "pinjaman_darurat",
        "beli_asuransi"
    ];

    for (var _c = 0; _c < array_length(_coverage); _c++) {
        while (scr_autotest_match_resolve_phase()) {
            if (global.tanggal > 25) break;
        }

        if (global.tanggal > 25) break;
        scr_autotest_match_do_coverage_action(_coverage[_c]);
    }

    var _safe_actions = ["kerja_lepas", "jual_makanan", "kerja_lepas", "beli_bahan"];
    var _safe_index = 0;
    var _guard = 0;

    while (global.tanggal <= 25 && _guard < 500) {
        _guard += 1;

        if (scr_autotest_match_resolve_phase()) continue;

        if (global.activity_points <= 0) {
            scr_autotest_match_advance_day();
            continue;
        }

        var _safe_type = _safe_actions[_safe_index mod array_length(_safe_actions)];
        _safe_index += 1;
        scr_autotest_match_do_safe_action(_safe_type);
    }

    global.endgame = true;
    global.tampilan = 3;
    global.activity_points = 0;

    scr_pensiun([1, 2, 3, 2], [0, 1, 2, 3]);
    scr_autotest_match_count("pensiun", 4);
    scr_save_player();

    var _save_path = scr_autotest_match_save_and_validate();

    var _required_actions = [
        "jual_makanan",
        "beli_bahan",
        "kerja_lepas",
        "beli_kebutuhan",
        "finansial",
        "pinjaman",
        "beli_asuransi",
        "kartu_hijau",
        "kartu_merah",
        "kartu_pink",
        "kartu_kuning",
        "beli_emas",
        "jual_emas",
        "jual_kebutuhan",
        "pinjaman_darurat",
        "donasi",
        "pensiun"
    ];

    for (var _r = 0; _r < array_length(_required_actions); _r++) {
        var _action_name = _required_actions[_r];
        var _count = variable_struct_exists(global.autotest_match_counts, _action_name) ? global.autotest_match_counts[$ _action_name] : 0;
        scr_autotest_check(_count > 0, "match covered " + _action_name);
    }

    scr_autotest_check(array_length(global.match_events) > 0, "match events not empty");
    scr_autotest_check(array_length(global.match_logs) > 0, "match logs not empty");
    scr_autotest_check(global.tanggal > 25, "match reached end date");
    scr_autotest_check(global.rekap, "match reached pension/endgame");

    var _result = {
        ok: global.autotest_failures == 0,
        failures: global.autotest_failures,
        match_event_count: array_length(global.match_events),
        match_snapshot_count: array_length(global.match_logs),
        final_tanggal: global.tanggal,
        final_day: global.day,
        action_counts: global.autotest_match_counts,
        setup_loaded: variable_global_exists("bot_setup_loaded") ? global.bot_setup_loaded : false,
        setup_source: variable_global_exists("bot_setup_source") ? global.bot_setup_source : "",
        risk_sequence: variable_global_exists("bot_risk_sequence") ? global.bot_risk_sequence : [],
        save_path: _save_path,
        messages: global.autotest_messages
    };

    var _result_path = working_directory + "autotest_match_play_result.json";
    var _file = file_text_open_write(_result_path);

    if (_file != -1) {
        file_text_write_string(_file, json_stringify(_result, true));
        file_text_close(_file);
        show_debug_message("AUTOTEST MATCH result written: " + _result_path);
    } else {
        show_debug_message("AUTOTEST MATCH could not write result: " + _result_path);
    }

    if (global.autotest_failures == 0) {
        show_debug_message("AUTOTEST MATCH PASS: " + string(array_length(global.match_events)) + " events");
    } else {
        show_debug_message("AUTOTEST MATCH FAIL: " + string(global.autotest_failures) + " checks");
    }

    game_end();
}
