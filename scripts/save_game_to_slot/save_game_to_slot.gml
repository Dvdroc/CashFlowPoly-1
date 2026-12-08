function save_game_to_slot(_slot) {
	scr_ensure_log_state();

	var _dir = working_directory + "save/";
	if (!directory_exists(_dir)) directory_create(_dir);
	var _path = _dir + "slot" + string(_slot) + ".sav";
	
    var nama = global.player;
    var all_players = [];

    for (var p = 0; p < array_length(nama); p++) {
        var data = global.player_data[p]; // <-- sesuaikan cara akses data tiap pemain

        // Clone inventory (ds_map -> struct, biar bisa di-JSON-kan)
        var inv_copy = {};
        var keys = ds_map_keys_to_array(data.inventory);
        for (var i = 0; i < array_length(keys); i++) {
            var k = keys[i];
            inv_copy[$ k] = data.inventory[? k];
        }

        // Clone record (ds_map -> struct)
        var rec_copy = {};
        var keys2 = ds_map_keys_to_array(data.record);
        for (var i = 0; i < array_length(keys2); i++) {
            var k = keys2[i];
            rec_copy[$ k] = data.record[? k];
        }

        // Clone baked_goods array
        var baked_copy = [];
        for (var i = 0; i < array_length(data.baked_goods); i++) {
            array_push(baked_copy, data.baked_goods[i]);
        }

        // Clone asuransi array
        var asur_copy = [];
        for (var i = 0; i < array_length(data.asuransi); i++) {
            array_push(asur_copy, data.asuransi[i]);
        }

        var snapshot = {
            "uang"        : data.uang,
            "tabungan"    : data.tabungan,
            "inventory"   : inv_copy,
            "record"      : rec_copy,
            "baked_goods" : baked_copy,
            "asuransi"    : asur_copy,
            "misi_T"      : data.misi_T
        };

        var player_entry = {
            "nama"         : nama[p],
            "player_state" : snapshot
        };

        array_push(all_players, player_entry);
    }

    // --- Data global (bukan per-pemain) ---
    var save_struct = {
        "slot_name"			: "Slot " + string(_slot),
        "save_date"			: date_datetime_string(date_current_datetime()),
        "room_name"			: room_get_name(room),
        "day"				: global.day,
        "tanggal"			: global.tanggal,
        "activity_points"	: global.activity_points,
        "tampilan"			: global.tampilan,
        "current_player"	: global.current_player,
		"mode"				: global.mode,
		"story_remaining"	: variable_struct_get_names(global.story),
		"rekap"				: global.rekap,
		"endgame"			: global.endgame,
		"nama_kelompok"		: global.nama_kelompok,
		"player_is_bot"		: variable_global_exists("player_is_bot") ? global.player_is_bot : [false, false, false, false],
		"bot_count"			: variable_global_exists("bot_count") ? global.bot_count : 0,
		"board_setup_done"	: variable_global_exists("board_setup_done") ? global.board_setup_done : false,
		"board_slots"		: variable_global_exists("board_slots") ? global.board_slots : {},
		"board_slot_indices" : variable_global_exists("board_slot_indices") ? global.board_slot_indices : {},
		"session_id"		: global.session_id,
		"turn_index"		: global.turn_index,
		"match_logs"		: global.match_logs,
		"match_events"		: global.match_events,
		"resiko_aktif"      : global.resiko_aktif,
		"harga_emas"        : variable_global_exists("harga_emas") ? global.harga_emas : 5,
		"player_sebelumnya" : variable_global_exists("player_sebelumnya") ? global.player_sebelumnya : 0,
        "players"			: all_players
    };

    var _json = json_stringify(save_struct, true);
    var _file = file_text_open_write(_path);
    file_text_write_string(_file, _json);
    file_text_close(_file);

    // Metadata ringan untuk menu save/load (tanpa parse file besar)
    var _meta_path = _dir + "slot" + string(_slot) + ".meta";
    var _meta = {
        room_name : save_struct.room_name,
        save_date : save_struct.save_date,
        mode      : save_struct.mode,
        tanggal   : save_struct.tanggal,
        day       : save_struct.day
    };
    var _mf = file_text_open_write(_meta_path);
    file_text_write_string(_mf, json_stringify(_meta, false));
    file_text_close(_mf);

	if(_slot != 0) show_message_popup("Game disimpan di Slot " + string(_slot));
}