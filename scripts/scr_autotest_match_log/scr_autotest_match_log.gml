function scr_autotest_check(_condition, _message) {
    if (_condition) {
        array_push(global.autotest_messages, "PASS: " + _message);
        show_debug_message("AUTOTEST PASS: " + _message);
    } else {
        global.autotest_failures += 1;
        array_push(global.autotest_messages, "FAIL: " + _message);
        show_debug_message("AUTOTEST FAIL: " + _message);
    }
}

function scr_autotest_make_player(_name, _uang) {
    var _inventory = ds_map_create();
    ds_map_add(_inventory, "Nasi", 0);
    ds_map_add(_inventory, "Sayur", 0);
    ds_map_add(_inventory, "Tahu", 0);
    ds_map_add(_inventory, "Telur", 0);
    ds_map_add(_inventory, "Daging", 0);
    ds_map_add(_inventory, "Emas", 1);
    ds_map_add(_inventory, "Pinjaman", 1);

    var _record = ds_map_create();
    ds_map_add(_record, "total belanja", 0);
    ds_map_add(_record, "total investasi", 0);
    ds_map_add(_record, "total donasi", 0);
    ds_map_add(_record, "donasi juara 1", 0);
    ds_map_add(_record, "pensiun juara 1", 0);
    ds_map_add(_record, "pensiun juara 2", 0);

    return {
        uang: _uang,
        tabungan: 0,
        inventory: _inventory,
        record: _record,
        baked_goods: [],
        asuransi: [{name: "beli asuransi", harga: 1, kondisi: true}],
        misi_T: -1
    };
}

function scr_autotest_load_player(_player_index) {
    var _data = global.player_data[_player_index];

    global.current_player = _player_index;
    global.Uang = _data.uang;
    global.tabungan = _data.tabungan;
    global.inventory = _data.inventory;
    global.record = _data.record;
    global.baked_goods = _data.baked_goods;
    global.asuransi = _data.asuransi;
    global.misi_T = _data.misi_T;
}

function scr_autotest_sync_player(_player_index) {
    var _data = global.player_data[_player_index];

    _data.uang = global.Uang;
    _data.tabungan = global.tabungan;
    _data.inventory = global.inventory;
    _data.record = global.record;
    _data.baked_goods = global.baked_goods;
    _data.asuransi = global.asuransi;
    _data.misi_T = global.misi_T;
}

function scr_autotest_match_log_run() {
    global.autotest_failures = 0;
    global.autotest_messages = [];

    global.player = ["Test A", "Test B", "Test C", "Test D"];
    global.player_data = [
        scr_autotest_make_player("Test A", 20),
        scr_autotest_make_player("Test B", 20),
        scr_autotest_make_player("Test C", 20),
        scr_autotest_make_player("Test D", 20)
    ];

    global.mode = "mahir";
    global.tampilan = 0;
    global.day = "senin";
    global.tanggal = 1;
    global.activity_points = 2;
    global.turn_index = 0;
    global.session_id = "autotest_session";
    global.match_logs = [];
    global.match_events = [];
    global.action_context = undefined;

    scr_autotest_load_player(0);

    scr_action_begin(0);
    global.Uang -= 3;
    global.inventory[? "Tahu"] += 1;
    global.record[? "total belanja"] += 3;
    scr_autotest_sync_player(0);
    scr_action_end("beli_bahan", {item: "Tahu", index: 2, harga: 3}, true);

    scr_autotest_check(array_length(global.match_events) == 1, "event 1 created");
    var _event_1 = global.match_events[0];
    scr_autotest_check(_event_1.session_id == "autotest_session", "event 1 session_id");
    scr_autotest_check(_event_1.event_index == 0, "event 1 event_index");
    scr_autotest_check(_event_1.player_index == 0, "event 1 player_index");
    scr_autotest_check(_event_1.player_name == "Test A", "event 1 player_name");
    scr_autotest_check(_event_1.action_type == "beli_bahan", "event 1 action_type");
    scr_autotest_check(_event_1.action_param.item == "Tahu", "event 1 action_param");
    scr_autotest_check(_event_1.success == true, "event 1 success");
    scr_autotest_check(_event_1.state_before.uang == 20, "event 1 state_before uang");
    scr_autotest_check(_event_1.state_after.uang == 17, "event 1 state_after uang");
    scr_autotest_check(_event_1.state_after.inventory[$ "Tahu"] == 1, "event 1 inventory Tahu");
    scr_autotest_check(_event_1.public_state_before[0].uang == 20, "event 1 public before");
    scr_autotest_check(_event_1.public_state_after[0].uang == 17, "event 1 public after");

    scr_autotest_load_player(1);

    scr_action_begin(1);
    global.Uang += 10;
    global.inventory[? "Emas"] += 1;
    global.record[? "total investasi"] += 1;
    scr_autotest_sync_player(1);
    scr_action_end("jual_emas", {harga: 5, jumlah: 1}, true);

    scr_autotest_check(array_length(global.match_events) == 2, "event 2 created");
    var _event_2 = global.match_events[1];
    scr_autotest_check(_event_2.event_index == 1, "event 2 event_index");
    scr_autotest_check(_event_2.player_index == 1, "event 2 player_index");
    scr_autotest_check(_event_2.action_type == "jual_emas", "event 2 action_type");
    scr_autotest_check(_event_2.state_before.uang == 20, "event 2 state_before uang");
    scr_autotest_check(_event_2.state_after.uang == 30, "event 2 state_after uang");
    scr_autotest_check(_event_2.state_after.inventory[$ "Emas"] == 2, "event 2 inventory Emas");
    scr_autotest_check(_event_2.public_state_after[0].uang == 17, "event 2 public player 0");
    scr_autotest_check(_event_2.public_state_after[1].uang == 30, "event 2 public player 1");

    scr_autotest_load_player(0);

    var _before_3 = scr_capture_player_state(0);
    var _public_before_3 = scr_capture_public_state();
    global.Uang -= 2;
    global.record[? "total donasi"] += 2;
    global.record[? "donasi juara 1"] += 1;
    scr_autotest_sync_player(0);
    var _after_3 = scr_capture_player_state(0);
    var _public_after_3 = scr_capture_public_state();
    scr_log_event(0, "donasi", {juara: 1, jumlah: 2}, true, _before_3, _after_3, _public_before_3, _public_after_3, global.turn_index, global.tampilan);

    scr_autotest_check(array_length(global.match_events) == 3, "event 3 created");
    var _event_3 = global.match_events[2];
    scr_autotest_check(_event_3.event_index == 2, "event 3 event_index");
    scr_autotest_check(_event_3.action_type == "donasi", "event 3 action_type");
    scr_autotest_check(_event_3.state_after.uang == 15, "event 3 state_after uang");
    scr_autotest_check(_event_3.state_after.record[$ "total donasi"] == 2, "event 3 record total donasi");
    scr_autotest_check(_event_3.public_state_after[0].record[$ "total donasi"] == 2, "event 3 public total donasi");

    scr_autotest_load_player(1);

    var _before_4 = scr_capture_player_state(1);
    var _public_before_4 = scr_capture_public_state();
    global.Uang += 5;
    global.record[? "pensiun juara 1"] += 1;
    scr_autotest_sync_player(1);
    var _after_4 = scr_capture_player_state(1);
    var _public_after_4 = scr_capture_public_state();
    scr_log_event(1, "pensiun", {juara: 1}, true, _before_4, _after_4, _public_before_4, _public_after_4, global.turn_index, global.tampilan);

    scr_autotest_check(array_length(global.match_events) == 4, "event 4 created");
    var _event_4 = global.match_events[3];
    scr_autotest_check(_event_4.event_index == 3, "event 4 event_index");
    scr_autotest_check(_event_4.action_type == "pensiun", "event 4 action_type");
    scr_autotest_check(_event_4.state_after.uang == 35, "event 4 state_after uang");
    scr_autotest_check(_event_4.state_after.record[$ "pensiun juara 1"] == 1, "event 4 record pensiun");

    global.turn_index = 7;
    var _action_types = [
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
    var _base_count = array_length(global.match_events);

    for (var _a = 0; _a < array_length(_action_types); _a++) {
        var _player_index = _a mod 4;
        scr_autotest_load_player(_player_index);
        scr_action_begin(_player_index);
        global.Uang += 1;
        scr_autotest_sync_player(_player_index);
        scr_action_end(_action_types[_a], {test_index: _a}, true);
    }

    scr_autotest_check(array_length(global.match_events) == _base_count + array_length(_action_types), "all action types logged");
    var _event_5 = global.match_events[4];
    scr_autotest_check(_event_5.turn_index == 7, "event 5 turn_index");
    scr_autotest_check(_event_5.tanggal == 1, "event 5 tanggal");
    scr_autotest_check(_event_5.day == "senin", "event 5 day");
    scr_autotest_check(_event_5.phase == 0, "event 5 phase");
    scr_autotest_check(_event_5.activity_points == 2, "event 5 activity_points");
    scr_autotest_check(_event_5.mode == "mahir", "event 5 mode");

    for (var _b = 0; _b < array_length(_action_types); _b++) {
        var _action_event = global.match_events[_base_count + _b];
        scr_autotest_check(_action_event.action_type == _action_types[_b], "action type " + _action_types[_b]);
    }

    global.turn_index = 0;
    var _event_count = array_length(global.match_events);
    scr_log_event(99, "invalid", {}, false, undefined, undefined, undefined, undefined, global.turn_index, global.tampilan);
    scr_autotest_check(array_length(global.match_events) == _event_count, "invalid player ignored");

    scr_action_begin(99);
    scr_action_end("invalid", {}, false);
    scr_autotest_check(array_length(global.match_events) == _event_count, "invalid action ignored");

    scr_action_begin(0);
    scr_action_cancel();
    scr_action_end("cancelled", {}, true);
    scr_autotest_check(array_length(global.match_events) == _event_count, "cancelled action ignored");

    var _required_fields = [
        "session_id",
        "event_index",
        "turn_index",
        "tanggal",
        "day",
        "phase",
        "activity_points",
        "mode",
        "player_index",
        "player_name",
        "action_type",
        "action_param",
        "success",
        "state_before",
        "state_after",
        "public_state_before",
        "public_state_after"
    ];

    for (var _i = 0; _i < array_length(global.match_events); _i++) {
        var _event = global.match_events[_i];
        for (var _k = 0; _k < array_length(_required_fields); _k++) {
            scr_autotest_check(variable_struct_exists(_event, _required_fields[_k]), "event " + string(_i) + " has " + _required_fields[_k]);
        }
    }

    var _json = json_stringify(global.match_events, true);
    scr_autotest_check(is_string(_json) && string_length(_json) > 10, "match_events JSON serializes");

    var _result = {
        ok: global.autotest_failures == 0,
        failures: global.autotest_failures,
        event_count: array_length(global.match_events),
        messages: global.autotest_messages,
        events: global.match_events
    };

    var _result_path = working_directory + "autotest_match_log_result.json";
    var _file = file_text_open_write(_result_path);

    if (_file != -1) {
        file_text_write_string(_file, json_stringify(_result, true));
        file_text_close(_file);
        show_debug_message("AUTOTEST result written: " + _result_path);
    } else {
        show_debug_message("AUTOTEST could not write result: " + _result_path);
    }

    if (global.autotest_failures == 0) {
        show_debug_message("AUTOTEST PASS: " + string(array_length(global.match_events)) + " events");
    } else {
        show_debug_message("AUTOTEST FAIL: " + string(global.autotest_failures) + " checks");
    }

    game_end();
}
