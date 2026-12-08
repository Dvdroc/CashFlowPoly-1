if (!board_active) exit;

// Tunggu sampai data board dari obj_game_manager siap
if (!ready) {
    if (variable_global_exists("recipes") && variable_global_exists("bahan_baku") && variable_global_exists("kebutuhan")) {
        ready = true;

        // default: slot ke-i memakai kartu ke-i (kalau ada)
        for (var s = 0; s < 5; s++){
            sel_resep[s]     = (s < array_length(global.recipes))   ? s : 0;
            sel_kebutuhan[s] = (s < array_length(global.kebutuhan)) ? s : 0;
            sel_bahan[s]     = (s < array_length(global.bahan_baku))? s : 0;
        }

        // kalau refill: muat board yang ada; slot kosong ditandai -1 & bisa diubah
        if (board_refill && variable_global_exists("board_slots") && is_struct(global.board_slots)){
            var _cats = ["resep", "kebutuhan", "bahan"];
            var _selarrs = [sel_resep, sel_kebutuhan, sel_bahan];
            var _editarrs = [edit_resep, edit_kebutuhan, edit_bahan];

            for (var t = 0; t < 3; t++){
                var _names = global.board_slots[$ _cats[t]];
                if (is_array(_names)){
                    for (var s = 0; s < 5; s++){
                        if (s < array_length(_names) && _names[s] != ""){
                            var _ix = scr_bot_board_index(_cats[t], _names[s]);
                            if (_ix >= 0) _selarrs[t][s] = _ix;
                            _editarrs[t][s] = false; // slot terisi dikunci
                        } else {
                            _selarrs[t][s] = -1; // kartu kosong
                            _editarrs[t][s] = true;
                        }
                    }
                }
            }
        }



        // Hitung layout
        var gui_w = display_get_gui_width();
        var gui_h = display_get_gui_height();

        panel_w = min(gui_w - 40, 1040);
        panel_h = min(gui_h - 40, 640);
        panel_x = (gui_w - panel_w) / 2;
        panel_y = (gui_h - panel_h) / 2;

        var margin   = 25;
        var col_gap  = 20;
        var col_w    = (panel_w - margin * 2 - col_gap * 2) / 3;
        var slot_h   = 72;
        var slot_gap = 10;
        var rows_y   = panel_y + 80;

        slot_rect = [];
        arrow_left_rect = [];
        arrow_right_rect = [];

        for (var t = 0; t < 3; t++){
            var cx = panel_x + margin + t * (col_w + col_gap);

            for (var s = 0; s < 5; s++){
                var ry = rows_y + s * (slot_h + slot_gap);

                array_push(slot_rect, { x1 : cx, y1 : ry, x2 : cx + col_w, y2 : ry + slot_h });

                array_push(arrow_left_rect, {
                    x1 : cx + col_w - 64, y1 : ry + slot_h/2 - 15,
                    x2 : cx + col_w - 36, y2 : ry + slot_h/2 + 15
                });
                array_push(arrow_right_rect, {
                    x1 : cx + col_w - 32, y1 : ry + slot_h/2 - 15,
                    x2 : cx + col_w - 4,  y2 : ry + slot_h/2 + 15
                });
            }
        }

        btn_selesai = {
            x1 : panel_x + margin,
            y1 : panel_y + panel_h - 60,
            x2 : panel_x + panel_w - margin,
            y2 : panel_y + panel_h - 20
        };

        // kotak search di bawah tiap kolom (di atas tombol selesai)
        var sy1 = panel_y + panel_h - 118;
        var sy2 = sy1 + 38;

        search_rect = [];
        for (var t2 = 0; t2 < 3; t2++){
            var cx2 = panel_x + margin + t2 * (col_w + col_gap);
            array_push(search_rect, { x1 : cx2, y1 : sy1, x2 : cx2 + col_w, y2 : sy2 });
        }
    } else {
        exit;
    }
}

// Blok input game lain selama setup terbuka
global.uiblocking = true;

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

hover_arrow = -1;
hover_selesai = false;
hover_search = -1;
hover_item = -1;

// list & array per tipe
var _list = [global.recipes, global.kebutuhan, global.bahan_baku];
var _sel  = [sel_resep, sel_kebutuhan, sel_bahan];
var _edit = [edit_resep, edit_kebutuhan, edit_bahan];

// ====== Kalau ada dropdown search yang terbuka, proses itu dulu ======
if (search_open >= 0){
    var _t   = search_open;
    var _arr = _list[_t];
    var _sr  = search_rect[_t];

    var _list_w  = _sr.x2 - _sr.x1;
    var _bottom  = _sr.y1 - 4;
    var _top     = _bottom - search_visible * search_item_h;

    // wheel scroll kalau mouse di area list
    if (point_in_rectangle(mx, my, _sr.x1, _top, _sr.x2, _bottom)){
        if (mouse_wheel_up())   search_scroll[_t] -= 1;
        if (mouse_wheel_down()) search_scroll[_t] += 1;
    }
    var _max_scroll = max(0, array_length(_arr) - search_visible);
    search_scroll[_t] = clamp(search_scroll[_t], 0, _max_scroll);

    if (point_in_rectangle(mx, my, _sr.x1, _top, _sr.x2, _bottom)){
        hover_item = floor((my - _top) / search_item_h);
    }

    if (mouse_check_button_pressed(mb_left)){
        if (point_in_rectangle(mx, my, _sr.x1, _top, _sr.x2, _bottom)){
            var _rel = floor((my - _top) / search_item_h);
            var _item_index = search_scroll[_t] + _rel;
            if (_item_index >= 0 && _item_index < array_length(_arr)){
                pending_idx[_t] = _item_index;
                search_open = -1;
            }
        } else if (!point_in_rectangle(mx, my, _sr.x1, _sr.y1, _sr.x2, _sr.y2)){
            search_open = -1; // klik di luar dropdown menutup
        }
    }

    exit; // selama dropdown terbuka, jangan proses input lain
}

if (mouse_check_button_pressed(mb_left)){
    var _did_arrow = false;

    for (var t = 0; t < 3; t++){
        var _arr = _list[t];

        for (var s = 0; s < 5; s++){
            var idx = t * 5 + s;

            // hanya slot yang boleh diubah
            if (!_edit[t][s]) continue;

            // tombol panah kiri
            var al = arrow_left_rect[idx];
            if (point_in_rectangle(mx, my, al.x1, al.y1, al.x2, al.y2)){
                var _v = _sel[t][s] - 1;
                if (_v < 0) _v = array_length(_arr) - 1;
                _sel[t][s] = _v;
                _did_arrow = true;
                break;
            }

            // tombol panah kanan
            var ar = arrow_right_rect[idx];
            if (point_in_rectangle(mx, my, ar.x1, ar.y1, ar.x2, ar.y2)){
                var _v2 = _sel[t][s] + 1;
                if (_v2 >= array_length(_arr)) _v2 = 0;
                _sel[t][s] = _v2;
                _did_arrow = true;
                break;
            }
        }
    }

    // klik slot: kalau ada kartu pending untuk tipe ini, tempel ke slot itu
    if (!_did_arrow){
        for (var t3 = 0; t3 < 3; t3++){
            for (var s3 = 0; s3 < 5; s3++){
                var _r3 = slot_rect[t3 * 5 + s3];
                if (point_in_rectangle(mx, my, _r3.x1, _r3.y1, _r3.x2, _r3.y2)){
                    if (_edit[t3][s3] && pending_idx[t3] >= 0){
                        _sel[t3][s3] = pending_idx[t3];
                    }
                    s3 = 5; // keluar loop slot
                    t3 = 3; // keluar loop tipe
                }
            }
        }
    }

    // buka search kalau kotak search diklik
    for (var t4 = 0; t4 < 3; t4++){
        var _sr4 = search_rect[t4];
        if (point_in_rectangle(mx, my, _sr4.x1, _sr4.y1, _sr4.x2, _sr4.y2)){
            search_open = t4;
            search_scroll[t4] = 0;
        }
    }

    // tombol simpan & mulai
    if (point_in_rectangle(mx, my, btn_selesai.x1, btn_selesai.y1, btn_selesai.x2, btn_selesai.y2)){
        // pastikan slot kosong (yang bisa diubah) sudah diisi
        var _all_filled = true;
        for (var ct = 0; ct < 3; ct++){
            for (var cs = 0; cs < 5; cs++){
                if (_edit[ct][cs] && _sel[ct][cs] < 0){ _all_filled = false; break; }
            }
        }
        if (!_all_filled){
            show_debug_message("Board: masih ada slot kartu kosong.");
            exit;
        }

        // simpan index & nama ke global
        global.board_slot_indices = {
            resep     : [sel_resep[0], sel_resep[1], sel_resep[2], sel_resep[3], sel_resep[4]],
            kebutuhan : [sel_kebutuhan[0], sel_kebutuhan[1], sel_kebutuhan[2], sel_kebutuhan[3], sel_kebutuhan[4]],
            bahan     : [sel_bahan[0], sel_bahan[1], sel_bahan[2], sel_bahan[3], sel_bahan[4]]
        };

        var _names_resep     = array_create(5, "");
        var _names_kebutuhan = array_create(5, "");
        var _names_bahan     = array_create(5, "");

        for (var s = 0; s < 5; s++){
            var _sr = sel_resep[s];
            var _sk = sel_kebutuhan[s];
            var _sb = sel_bahan[s];

            if (_sr < 0) _sr = 0;
            if (_sk < 0) _sk = 0;
            if (_sb < 0) _sb = 0;

            _names_resep[s]     = global.recipes[_sr].name;
            _names_kebutuhan[s] = global.kebutuhan[_sk].name;
            _names_bahan[s]     = global.bahan_baku[_sb].name;
        }

        global.board_slots = {
            resep     : _names_resep,
            kebutuhan : _names_kebutuhan,
            bahan     : _names_bahan
        };

        global.board_setup_done = true;

        if (board_refill && variable_global_exists("board_refill_mode") && global.board_refill_mode){
            global.board_refill_mode = false;
            global.board_refill_pending = false;
            var _then = variable_global_exists("board_refill_then") ? global.board_refill_then : "";
            global.board_refill_then = "";

            if (_then == "risk"){
                global.tampilan = 1;
                global.uiblocking = false;
                global.bot_act_at = current_time + 900;
            } else if (_then == "summary"){
                global.bot_summary_lines = global.bot_pending_summary_lines;
                global.bot_summary_mode = global.bot_pending_summary_mode;
                global.bot_summary_active = true;
                global.uiblocking = true;
                global.bot_act_at = current_time + 600;
            } else {
                global.uiblocking = false;
                // mulai ulang room agar giliran/hari berikutnya diproses dengan benar
                global.board_ui_active = false;
                instance_destroy();
                room_restart();
                exit;
            }
        } else {
            global.uiblocking = false;
            global.board_refill_pending = false;
        }

        global.board_ui_active = false; // board ditutup, bot boleh lanjut / ringkasan muncul

        show_debug_message("BOARD SETUP: resep=" + string(_names_resep) + " | kebutuhan=" + string(_names_kebutuhan) + " | bahan=" + string(_names_bahan));

        board_active = false;
        instance_destroy();
        exit;
    }
}

// hover (untuk visual)
for (var t = 0; t < 3; t++){
    for (var s = 0; s < 5; s++){
        var idx = t * 5 + s;
        if (!_edit[t][s]) continue;
        if (point_in_rectangle(mx, my, arrow_left_rect[idx].x1, arrow_left_rect[idx].y1, arrow_left_rect[idx].x2, arrow_left_rect[idx].y2)){
            hover_arrow = idx * 2;
        } else if (point_in_rectangle(mx, my, arrow_right_rect[idx].x1, arrow_right_rect[idx].y1, arrow_right_rect[idx].x2, arrow_right_rect[idx].y2)){
            hover_arrow = idx * 2 + 1;
        }
    }
}
for (var t5 = 0; t5 < 3; t5++){
    var _shr = search_rect[t5];
    if (point_in_rectangle(mx, my, _shr.x1, _shr.y1, _shr.x2, _shr.y2)) hover_search = t5;
}
hover_selesai = point_in_rectangle(mx, my, btn_selesai.x1, btn_selesai.y1, btn_selesai.x2, btn_selesai.y2);
