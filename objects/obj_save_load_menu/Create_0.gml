depth = -10000; // menu save/load selalu paling depan
// --- State: apakah panel besar sedang terbuka ---
panel_open = false;

// --- Konfigurasi save ---
save_slot_count = 3;


// --- State UI panel ---
menu_mode      = "save";
selected_slot  = -1;
show_confirm   = false;
confirm_slot   = -1;
message_text   = "";
message_timer  = 0;

mouse_gui_x = 0;
mouse_gui_y = 0;

// --- Tombol titik tiga (selalu tampil, kanan atas) ---
btn_size = 40;
btn_x = display_get_gui_width() - btn_size - 16;
btn_y = 16;
btn_hover = false;

// --- Layout panel besar ---
panel_w   = 480;
panel_h   = 380;
panel_x   = (display_get_gui_width()  - panel_w) / 2;
panel_y   = (display_get_gui_height() - panel_h) / 2;

tab_w = panel_w / 3;
tab_h = 48;

slot_h    = 72;
slot_gap  = 10;
slot_top  = panel_y + tab_h + 20;

close_btn_size = 32;
close_x = panel_x + panel_w - close_btn_size - 10;
close_y = panel_y + 10;

// --- Warna ---
col_panel_bg   = make_color_rgb(30, 30, 40);
col_panel_bd   = make_color_rgb(80, 80, 100);
col_tab_active = make_color_rgb(70, 110, 200);
col_tab_idle   = make_color_rgb(50, 50, 65);
col_slot_bg    = make_color_rgb(45, 45, 60);
col_slot_hover = make_color_rgb(65, 65, 90);
col_slot_empty = make_color_rgb(38, 38, 50);
col_text       = c_white;
col_text_dim   = make_color_rgb(160, 160, 175);

col_btn_bg       = make_color_rgb(35, 35, 48);
col_btn_bg_hover = make_color_rgb(55, 55, 75);
col_btn_border   = make_color_rgb(90, 90, 115);
col_dots         = c_white;

function save_menu_layout() {
    panel_h = (menu_mode == "load") ? 400 : (menu_mode == "end" ? 260 : 320);
    panel_y = (display_get_gui_height() - panel_h) / 2;
    slot_top = panel_y + tab_h + 20;
    close_y = panel_y + 10;
}
function save_slot_matches_mode(_slot) {
    var _info = get_slot_info_cached(_slot);
    if (is_undefined(_info) || is_undefined(_info.mode)) return false;
    return (_info.mode == global.mode);
}

function save_slot_exists(_slot) {
    var _path = working_directory + "save/" + "slot" + string(_slot) + ".sav";
    return file_exists(_path);
}

function get_slot_info(_slot) {
    var _path = working_directory + "save/" + "slot" + string(_slot) + ".sav";
    if (!file_exists(_path)) return undefined;

    // baca cepat pakai buffer (lebih cepat dari file_text baris per baris)
    var _json = "";
    var _buf = buffer_load(_path);
    if (_buf >= 0) {
        _json = buffer_read(_buf, buffer_text);
        buffer_delete(_buf);
    }

    // fallback kalau buffer gagal
    if (string_length(_json) <= 0) {
        var _file = file_text_open_read(_path);
        while (!file_text_eof(_file)) {
            _json += file_text_readln(_file);
        }
        file_text_close(_file);
    }

    try {
        return json_parse(_json);
    } catch (_e) {
        return undefined;
    }
}


function _meta_extract(_s, _key){
    var _kp = string_pos("\"" + _key + "\"", _s);
    if (_kp <= 0) return undefined;
    var _rest = string_delete(_s, 1, _kp + string_length(_key) + 1);
    var _cp = string_pos(":", _rest);
    if (_cp <= 0) return undefined;
    _rest = string_delete(_rest, 1, _cp);
    while (string_length(_rest) > 0){
        var _c0 = string_char_at(_rest, 1);
        if (_c0 == " " || _c0 == "\t" || _c0 == "\r" || _c0 == "\n") _rest = string_delete(_rest, 1, 1);
        else break;
    }
    if (string_length(_rest) <= 0) return undefined;
    if (string_char_at(_rest, 1) == "\""){
        var _inner = string_delete(_rest, 1, 1);
        var _ep = string_pos("\"", _inner);
        if (_ep <= 0) return undefined;
        return string_copy(_inner, 1, _ep - 1);
    }
    var _i = 1;
    var _out = "";
    while (_i <= string_length(_rest)){
        var _ch = string_char_at(_rest, _i);
        if (_ch == "," || _ch == "}" || _ch == "\r" || _ch == "\n") break;
        _out += _ch;
        _i++;
    }
    return string_trim(_out);
}

function get_slot_meta(_slot){
    var _meta_path = working_directory + "save/" + "slot" + string(_slot) + ".meta";
    if (file_exists(_meta_path)){
        var _mf = file_text_open_read(_meta_path);
        var _ms = "";
        while (!file_text_eof(_mf)) _ms += file_text_readln(_mf);
        file_text_close(_mf);
        try { return json_parse(_ms); } catch (_e) { return undefined; }
    }

    // fallback untuk save lama: baca sebagian kecil file saja (tidak parse seluruh JSON)
    var _path = working_directory + "save/" + "slot" + string(_slot) + ".sav";
    if (!file_exists(_path)) return undefined;

    var _file = file_text_open_read(_path);
    var _part = "";
    var _guard = 0;
    while (!file_text_eof(_file) && _guard < 80){
        _part += file_text_readln(_file);
        _guard++;
    }
    file_text_close(_file);

    return {
        room_name : _meta_extract(_part, "room_name"),
        save_date : _meta_extract(_part, "save_date"),
        mode      : _meta_extract(_part, "mode")
    };
}
function delete_save_slot(_slot) {
    var _path = working_directory + "save/" + "slot" + string(_slot) + ".sav";
    if (file_exists(_path)) {
        file_delete(_path);
        show_message_popup("Slot " + string(_slot) + " dihapus");
    }
}

function show_message_popup(_text) {
    message_text  = _text;
    message_timer = room_speed * 2;
}

slot_cache = [];
cache_valid = false;

function refresh_slot_cache() {
    for (var _i = 0; _i <= save_slot_count; _i++) {
        var _full = get_slot_meta(_i);
        if (is_undefined(_full)) {
            slot_cache[_i] = undefined;
        } else {
            slot_cache[_i] = {
                room_name : variable_struct_exists(_full, "room_name") ? _full.room_name : "-",
                save_date : variable_struct_exists(_full, "save_date") ? _full.save_date : "-",
                mode      : variable_struct_exists(_full, "mode")      ? _full.mode      : undefined
            };
        }
    }
    cache_valid = true;
}

function get_slot_info_cached(_slot) {
    if (!cache_valid) refresh_slot_cache();
    return slot_cache[_slot];
}