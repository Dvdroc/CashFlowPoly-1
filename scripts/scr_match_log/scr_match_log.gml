function scr_ensure_log_state() {
    if (!variable_global_exists("session_id")) {
        global.session_id = "session_" + string(date_current_datetime());
    }
    if (!variable_global_exists("turn_index")) {
        global.turn_index = 0;
    }
    if (!variable_global_exists("match_logs")) {
        global.match_logs = array_create(0);
    }
    if (!variable_global_exists("match_events")) {
        global.match_events = array_create(0);
    }
    if (!variable_global_exists("action_context")) {
        global.action_context = undefined;
    }
}

function scr_clone_ds_map(_map) {
    var _copy = {};
    var _keys = ds_map_keys_to_array(_map);

    for (var i = 0; i < array_length(_keys); i++) {
        var _k = _keys[i];
        _copy[$ _k] = _map[? _k];
    }

    return _copy;
}

function scr_capture_player_state(_player_index) {
    var _data = global.player_data[_player_index];

    var _baked = [];
    if (is_array(_data.baked_goods)) {
        for (var i = 0; i < array_length(_data.baked_goods); i++) {
            var _b = _data.baked_goods[i];
            array_push(_baked, {
                name: _b.name,
                count: _b.count
            });
        }
    }

    var _asuransi = [];
    if (is_array(_data.asuransi)) {
        for (var i = 0; i < array_length(_data.asuransi); i++) {
            var _a = _data.asuransi[i];
            array_push(_asuransi, {
                name: _a.name,
                harga: _a.harga,
                kondisi: _a.kondisi
            });
        }
    }

    return {
        uang: _data.uang,
        tabungan: _data.tabungan,
        inventory: scr_clone_ds_map(_data.inventory),
        record: scr_clone_ds_map(_data.record),
        baked_goods: _baked,
        asuransi: _asuransi,
        misi_T: _data.misi_T
    };
}

function scr_capture_live_state(_player_index) {
    if (_player_index != global.current_player) {
        return scr_capture_player_state(_player_index);
    }

    var _baked = [];
    if (is_array(global.baked_goods)) {
        for (var i = 0; i < array_length(global.baked_goods); i++) {
            var _b = global.baked_goods[i];
            array_push(_baked, {
                name: _b.name,
                count: _b.count
            });
        }
    }

    var _asuransi = [];
    if (variable_global_exists("asuransi") && is_array(global.asuransi)) {
        for (var i = 0; i < array_length(global.asuransi); i++) {
            var _a = global.asuransi[i];
            array_push(_asuransi, {
                name: _a.name,
                harga: _a.harga,
                kondisi: _a.kondisi
            });
        }
    }

    return {
        uang: global.Uang,
        tabungan: global.tabungan,
        inventory: scr_clone_ds_map(global.inventory),
        record: scr_clone_ds_map(global.record),
        baked_goods: _baked,
        asuransi: _asuransi,
        misi_T: global.misi_T
    };
}

function scr_capture_public_state(_use_live) {
    if (is_undefined(_use_live)) _use_live = false;

    var _players = [];

    for (var i = 0; i < array_length(global.player); i++) {
        var _state = (_use_live && i == global.current_player) ? scr_capture_live_state(i) : scr_capture_player_state(i);
        array_push(_players, {
            player_index: i,
            player_name: global.player[i],
            uang: _state.uang,
            tabungan: _state.tabungan,
            inventory: _state.inventory,
            record: _state.record,
            baked_goods: _state.baked_goods,
            asuransi: _state.asuransi
        });
    }

    return _players;
}

function scr_log_event(_player_index, _type, _param, _success, _before, _after, _public_before, _public_after, _turn_index, _phase) {
    scr_ensure_log_state();

    if (is_undefined(_player_index)) _player_index = global.current_player;
    if (is_undefined(_turn_index)) _turn_index = global.turn_index;
    if (is_undefined(_phase)) _phase = global.tampilan;
    if (is_undefined(_param)) _param = {};
    if (is_undefined(_success)) _success = false;

    if (!is_array(global.player) || _player_index < 0 || _player_index >= array_length(global.player)) return;

    array_push(global.match_events, {
        session_id: global.session_id,
        event_index: array_length(global.match_events),
        turn_index: _turn_index,
        tanggal: global.tanggal,
        day: global.day,
        phase: _phase,
        activity_points: global.activity_points,
        mode: global.mode,
        player_index: _player_index,
        player_name: global.player[_player_index],
        action_type: _type,
        action_param: _param,
        success: _success,
        state_before: _before,
        state_after: _after,
        public_state_before: _public_before,
        public_state_after: _public_after
    });
}

function scr_action_begin(_player_index) {
    scr_ensure_log_state();

    if (is_undefined(_player_index)) _player_index = global.current_player;

    if (!is_array(global.player) || _player_index < 0 || _player_index >= array_length(global.player)) {
        global.action_context = undefined;
        return;
    }

    global.action_context = {
        player_index: _player_index,
        turn_index: global.turn_index,
        phase: global.tampilan,
        state_before: scr_capture_live_state(_player_index),
        public_before: scr_capture_public_state(true)
    };
}

function scr_action_end(_type, _param, _success) {
    if (!is_struct(global.action_context)) return;

    var _context = global.action_context;
    var _player_index = _context.player_index;
    var _before = _context.state_before;
    var _public_before = _context.public_before;
    var _turn_index = _context.turn_index;
    var _phase = _context.phase;
    var _after = scr_capture_live_state(_player_index);
    var _public_after = scr_capture_public_state(_player_index == global.current_player);

    scr_log_event(
        _player_index,
        _type,
        _param,
        _success,
        _before,
        _after,
        _public_before,
        _public_after,
        _turn_index,
        _phase
    );

    global.action_context = undefined;
}

function scr_action_cancel() {
    global.action_context = undefined;
}
