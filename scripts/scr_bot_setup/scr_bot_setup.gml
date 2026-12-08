function scr_bot_setup_path() {
    return working_directory + "bot_setup.json";
}

function scr_bot_setup_load() {
    var _path = scr_bot_setup_path();
    if (!file_exists(_path)) return undefined;

    var _file = file_text_open_read(_path);
    if (_file == -1) return undefined;

    var _text = "";
    while (!file_text_eof(_file)) {
        _text += file_text_readln(_file) + "\n";
    }
    file_text_close(_file);

    if (string_length(_text) <= 0) return undefined;
    return json_parse(_text);
}

function scr_bot_setup_struct_to_map(_struct) {
    var _map = ds_map_create();
    if (!is_struct(_struct)) return _map;

    var _keys = variable_struct_get_names(_struct);
    for (var _i = 0; _i < array_length(_keys); _i++) {
        var _k = _keys[_i];
        ds_map_add(_map, _k, _struct[$ _k]);
    }
    return _map;
}

function scr_bot_setup_copy_array(_value) {
    var _out = [];
    if (!is_array(_value)) return _out;
    for (var _i = 0; _i < array_length(_value); _i++) {
        array_push(_out, _value[_i]);
    }
    return _out;
}

function scr_bot_setup_make_player(_player, _index) {
    var _name = variable_struct_exists(_player, "name") ? _player.name : "Bot " + string(_index + 1);

    var _inventory = ds_map_create();
    if (variable_struct_exists(_player, "inventory")) {
        _inventory = scr_bot_setup_struct_to_map(_player.inventory);
    }

    var _record = ds_map_create();
    if (variable_struct_exists(_player, "record")) {
        _record = scr_bot_setup_struct_to_map(_player.record);
    }

    var _baked = [];
    if (variable_struct_exists(_player, "baked_goods")) {
        _baked = scr_bot_setup_copy_array(_player.baked_goods);
    }

    var _asuransi = [];
    if (variable_struct_exists(_player, "asuransi")) {
        _asuransi = scr_bot_setup_copy_array(_player.asuransi);
    } else if (variable_global_exists("asuransi") && is_array(global.asuransi)) {
        for (var _i = 0; _i < array_length(global.asuransi); _i++) {
            var _a = global.asuransi[_i];
            array_push(_asuransi, {name: _a.name, harga: _a.harga, kondisi: false});
        }
    }

    return {
        name: _name,
        uang: variable_struct_exists(_player, "uang") ? _player.uang : 20,
        tabungan: variable_struct_exists(_player, "tabungan") ? _player.tabungan : 0,
        misi_T: variable_struct_exists(_player, "misi_T") ? _player.misi_T : -1,
        inventory: _inventory,
        record: _record,
        baked_goods: _baked,
        asuransi: _asuransi
    };
}

function scr_bot_setup_has(_setup, _key) {
    return is_struct(_setup) && variable_struct_exists(_setup, _key);
}

function scr_bot_array_contains(_array, _value) {
    if (!is_array(_array)) return false;
    for (var _i = 0; _i < array_length(_array); _i++) {
        if (_array[_i] == _value) return true;
    }
    return false;
}

function scr_bot_setup_validate(_setup) {
    var _errors = [];
    var _warnings = [];

    if (!is_struct(_setup)) {
        array_push(_errors, "Isi bot_setup.json harus berupa object JSON.");
        global.bot_setup_warnings = _warnings;
        return _errors;
    }

    var _required_arrays = ["bahan_baku", "recipes", "kebutuhan", "finansial", "resiko", "risk_sequence", "players"];
    for (var _r = 0; _r < array_length(_required_arrays); _r++) {
        var _key = _required_arrays[_r];
        if (!scr_bot_setup_has(_setup, _key)) {
            array_push(_errors, "Field '" + _key + "' wajib ada.");
        } else if (!is_array(_setup[$ _key])) {
            array_push(_errors, "Field '" + _key + "' harus berupa array.");
        } else if (array_length(_setup[$ _key]) <= 0) {
            array_push(_errors, "Field '" + _key + "' tidak boleh kosong.");
        }
    }

    var _bahan_names = [];
    if (scr_bot_setup_has(_setup, "bahan_baku") && is_array(_setup.bahan_baku)) {
        for (var _i = 0; _i < array_length(_setup.bahan_baku); _i++) {
            var _b = _setup.bahan_baku[_i];
            if (!is_struct(_b) || !variable_struct_exists(_b, "name") || !is_string(_b.name)) {
                array_push(_errors, "bahan_baku[" + string(_i) + "] harus punya name.");
                continue;
            }
            array_push(_bahan_names, _b.name);
            if (!variable_struct_exists(_b, "harga") || !is_real(_b.harga)) {
                array_push(_errors, "bahan_baku[" + string(_i) + "] harus punya harga angka.");
            }
        }
    }

    if (scr_bot_setup_has(_setup, "recipes") && is_array(_setup.recipes)) {
        for (var _i = 0; _i < array_length(_setup.recipes); _i++) {
            var _recipe = _setup.recipes[_i];
            if (!is_struct(_recipe) || !variable_struct_exists(_recipe, "name")) {
                array_push(_errors, "recipes[" + string(_i) + "] harus punya name.");
                continue;
            }
            if (!variable_struct_exists(_recipe, "required") || !is_array(_recipe.required)) {
                array_push(_errors, "Recipe '" + string(_recipe.name) + "' harus punya required array.");
                continue;
            }
            for (var _j = 0; _j < array_length(_recipe.required); _j++) {
                var _req = _recipe.required[_j];
                if (!is_struct(_req) || !variable_struct_exists(_req, "bahan")) {
                    array_push(_errors, "Recipe '" + string(_recipe.name) + "' punya required tanpa bahan.");
                    continue;
                }
                if (!scr_bot_array_contains(_bahan_names, _req.bahan)) {
                    array_push(_errors, "Recipe '" + string(_recipe.name) + "' memakai bahan tidak dikenal: " + string(_req.bahan));
                }
            }
        }
    }

    var _resiko_names = [];
    var _resiko_warna = {};
    if (scr_bot_setup_has(_setup, "resiko") && is_array(_setup.resiko)) {
        for (var _i = 0; _i < array_length(_setup.resiko); _i++) {
            var _card = _setup.resiko[_i];
            if (!is_struct(_card) || !variable_struct_exists(_card, "name") || !variable_struct_exists(_card, "warna")) {
                array_push(_errors, "resiko[" + string(_i) + "] harus punya name dan warna.");
                continue;
            }
            var _warna = string(_card.warna);
            if (!scr_bot_array_contains(["hijau", "merah", "pink", "kuning"], _warna)) {
                array_push(_errors, "resiko[" + string(_i) + "] warna tidak valid: " + _warna);
            }
            array_push(_resiko_names, _card.name);
            _resiko_warna[$ _warna] = true;

            if (_warna == "kuning" && _card.name == "Investasi emas") {
                array_push(_errors, "Kartu kuning 'Investasi emas' belum didukung bot versi ini; pilih 'Ulang tahun' atau 'Menang undian'.");
            }
        }
    }

    var _sequence_colors = {};
    if (scr_bot_setup_has(_setup, "risk_sequence") && is_array(_setup.risk_sequence)) {
        for (var _i = 0; _i < array_length(_setup.risk_sequence); _i++) {
            var _name = _setup.risk_sequence[_i];
            var _idx = scr_bot_setup_find_card_name(_setup.resiko, _name);
            if (_idx < 0) {
                array_push(_errors, "risk_sequence[" + string(_i) + "] tidak ada di resiko: " + string(_name));
            } else {
                _sequence_colors[$ _setup.resiko[_idx].warna] = true;
            }
        }
    }

    var _warna_list = ["hijau", "merah", "pink", "kuning"];
    for (var _i = 0; _i < array_length(_warna_list); _i++) {
        if (!variable_struct_exists(_sequence_colors, _warna_list[_i])) {
            array_push(_warnings, "risk_sequence belum punya kartu " + _warna_list[_i] + "; coverage test akan gagal untuk warna itu.");
        }
    }

    if (scr_bot_setup_has(_setup, "players") && is_array(_setup.players)) {
        for (var _i = 0; _i < array_length(_setup.players); _i++) {
            var _p = _setup.players[_i];
            if (!is_struct(_p)) {
                array_push(_errors, "players[" + string(_i) + "] harus object.");
                continue;
            }
            if (!variable_struct_exists(_p, "inventory") || !is_struct(_p.inventory)) {
                array_push(_errors, "players[" + string(_i) + "] harus punya inventory object.");
            }
            if (!variable_struct_exists(_p, "record") || !is_struct(_p.record)) {
                array_push(_errors, "players[" + string(_i) + "] harus punya record object.");
            }
        }
    }

    if (scr_bot_setup_has(_setup, "start") && is_struct(_setup.start)) {
        if (variable_struct_exists(_setup.start, "current_player")) {
            if (!is_real(_setup.start.current_player) || _setup.start.current_player < 0) {
                array_push(_errors, "start.current_player harus angka >= 0.");
            }
        }
    }

    global.bot_setup_warnings = _warnings;
    return _errors;
}

function scr_bot_setup_find_card_name(_cards, _name) {
    if (!is_array(_cards)) return -1;
    for (var _i = 0; _i < array_length(_cards); _i++) {
        var _card = _cards[_i];
        if (is_struct(_card) && variable_struct_exists(_card, "name") && _card.name == _name) return _i;
    }
    return -1;
}

function scr_bot_setup_apply_board(_setup) {
    if (scr_bot_setup_has(_setup, "bahan_baku")) global.bahan_baku = _setup.bahan_baku;
    if (scr_bot_setup_has(_setup, "recipes")) global.recipes = _setup.recipes;
    if (scr_bot_setup_has(_setup, "kebutuhan")) global.kebutuhan = _setup.kebutuhan;
    if (scr_bot_setup_has(_setup, "finansial")) global.Finansial = _setup.finansial;
    if (scr_bot_setup_has(_setup, "kerjalepas")) global.kerjalepas = _setup.kerjalepas;
    if (scr_bot_setup_has(_setup, "pinjaman")) global.pinjamanan = _setup.pinjaman;
    if (scr_bot_setup_has(_setup, "asuransi")) global.asuransi = _setup.asuransi;
    if (scr_bot_setup_has(_setup, "resiko")) global.Resiko = _setup.resiko;
    if (scr_bot_setup_has(_setup, "peduli_donasi")) global.peduli_donasi = _setup.peduli_donasi;
    if (scr_bot_setup_has(_setup, "dana_pensiun")) global.dana_pensiun = _setup.dana_pensiun;

    if (scr_bot_setup_has(_setup, "mode")) global.mode = _setup.mode;

    if (scr_bot_setup_has(_setup, "start") && is_struct(_setup.start)) {
        var _start = _setup.start;
        if (variable_struct_exists(_start, "day")) global.day = _start.day;
        if (variable_struct_exists(_start, "tanggal")) global.tanggal = _start.tanggal;
        if (variable_struct_exists(_start, "activity_points")) global.activity_points = _start.activity_points;
        if (variable_struct_exists(_start, "tampilan")) global.tampilan = _start.tampilan;
        if (variable_struct_exists(_start, "pekan")) global.pekan = _start.pekan;
        if (variable_struct_exists(_start, "harga_emas")) global.harga_emas = _start.harga_emas;
    }

    global.bot_risk_sequence = [];
    if (scr_bot_setup_has(_setup, "risk_sequence")) {
        global.bot_risk_sequence = scr_bot_setup_copy_array(_setup.risk_sequence);
    }
    global.bot_risk_cursor = 0;
    global.bot_setup_source = scr_bot_setup_path();
}

function scr_bot_setup_apply_players(_setup) {
    if (!scr_bot_setup_has(_setup, "players") || !is_array(_setup.players) || array_length(_setup.players) <= 0) {
        return false;
    }

    var _names = [];
    var _data = [];

    for (var _i = 0; _i < array_length(_setup.players); _i++) {
        var _player = scr_bot_setup_make_player(_setup.players[_i], _i);
        array_push(_names, _player.name);
        array_push(_data, _player);
    }

    global.player = _names;
    global.player_data = _data;

    global.current_player = 0;
    if (scr_bot_setup_has(_setup, "start") && is_struct(_setup.start) && variable_struct_exists(_setup.start, "current_player")) {
        global.current_player = floor(clamp(_setup.start.current_player, 0, array_length(_data) - 1));
    }

    return true;
}

function scr_bot_setup_load_and_apply() {
    global.bot_setup_loaded = false;
    global.bot_setup_errors = [];
    global.bot_setup_warnings = [];

    var _setup = scr_bot_setup_load();
    if (is_undefined(_setup)) {
        array_push(global.bot_setup_errors, "bot_setup.json tidak ditemukan atau tidak bisa dibaca: " + scr_bot_setup_path());
        return false;
    }

    global.bot_setup_errors = scr_bot_setup_validate(_setup);
    if (array_length(global.bot_setup_errors) > 0) return false;

    scr_bot_setup_apply_board(_setup);
    if (!scr_bot_setup_apply_players(_setup)) {
        array_push(global.bot_setup_errors, "players gagal diterapkan.");
        return false;
    }

    global.bot_setup_loaded = true;
    return true;
}

function scr_bot_risk_find(_name, _warna) {
    if (!variable_global_exists("Resiko") || !is_array(global.Resiko)) return -1;
    for (var _i = 0; _i < array_length(global.Resiko); _i++) {
        var _card = global.Resiko[_i];
        if (!is_struct(_card) || !variable_struct_exists(_card, "name")) continue;
        if (_card.name == _name && (!is_undefined(_warna) ? _card.warna == _warna : true)) return _i;
    }
    return -1;
}

function scr_bot_risk_first(_warna) {
    if (!variable_global_exists("Resiko") || !is_array(global.Resiko)) return -1;
    for (var _i = 0; _i < array_length(global.Resiko); _i++) {
        var _card = global.Resiko[_i];
        if (!is_struct(_card) || !variable_struct_exists(_card, "warna")) continue;
        if (_card.warna == _warna) return _i;
    }
    return -1;
}

function scr_bot_risk_next(_warna) {
    if (!variable_global_exists("Resiko") || !is_array(global.Resiko)) return -1;

    var _has_sequence = variable_global_exists("bot_risk_sequence") && is_array(global.bot_risk_sequence) && array_length(global.bot_risk_sequence) > 0;
    if (!_has_sequence) return scr_bot_risk_first(_warna);

    if (!variable_global_exists("bot_risk_cursor")) global.bot_risk_cursor = 0;

    for (var _i = global.bot_risk_cursor; _i < array_length(global.bot_risk_sequence); _i++) {
        var _idx = scr_bot_risk_find(global.bot_risk_sequence[_i], _warna);
        if (_idx >= 0) {
            global.bot_risk_cursor = _i + 1;
            return _idx;
        }
    }

    return -1;
}

function scr_bot_apply_kuning(_idx) {
    if (!variable_global_exists("Resiko") || !is_array(global.Resiko)) return false;
    if (_idx < 0 || _idx >= array_length(global.Resiko)) return false;

    var _card = global.Resiko[_idx];
    if (!variable_struct_exists(_card, "name")) return false;

    if (_card.name == "Menang undian") {
        global.Uang += _card.biaya;
        return true;
    }

    if (_card.name == "Ulang tahun") {
        global.Uang += array_length(global.player_data);
        for (var _i = 0; _i < array_length(global.player_data); _i++) {
            if (_i == global.current_player) {
                global.Uang -= 1;
            } else if (global.player_data[_i].uang > 0) {
                global.player_data[_i].uang -= 1;
            }
        }
        return true;
    }

    return false;
}
