if (!board_active || !ready) exit;

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

// latar gelap
draw_set_alpha(0.72);
draw_rectangle_color(0, 0, display_get_gui_width(), display_get_gui_height(), c_black, c_black, c_black, c_black, false);
draw_set_alpha(1);

// panel
draw_set_color(make_color_rgb(245,245,250));
draw_rectangle(panel_x, panel_y, panel_x + panel_w, panel_y + panel_h, false);
draw_set_color(c_black);
draw_rectangle(panel_x, panel_y, panel_x + panel_w, panel_y + panel_h, true);

// judul
draw_set_halign(fa_center);
draw_set_color(c_black);
draw_text(panel_x + panel_w/2, panel_y + 18, "Setup Papan Permainan (5 Slot per Tipe)");
draw_set_halign(fa_left);

var _lists = [global.recipes, global.kebutuhan, global.bahan_baku];
var _sel   = [sel_resep, sel_kebutuhan, sel_bahan];
var _edit  = [edit_resep, edit_kebutuhan, edit_bahan];
var _judul = ["Jual Masakan / Resep", "Aneka Kebutuhan", "Bahan Masakan"];
var _warna = [make_color_rgb(255,225,150), make_color_rgb(180,225,255), make_color_rgb(190,240,190)];

var margin  = 25;
var col_gap = 20;
var col_w   = (panel_w - margin * 2 - col_gap * 2) / 3;

for (var t = 0; t < 3; t++){
    var cx = panel_x + margin + t * (col_w + col_gap);

    // header kolom
    draw_set_color(_warna[t]);
    draw_rectangle(cx, panel_y + 44, cx + col_w, panel_y + 72, false);
    draw_set_color(c_black);
    draw_rectangle(cx, panel_y + 44, cx + col_w, panel_y + 72, true);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(cx + col_w/2, panel_y + 58, _judul[t]);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    for (var s = 0; s < 5; s++){
        var idx  = t * 5 + s;
        var r    = slot_rect[idx];
        var _arr = _lists[t];
        var _is_empty = (_sel[t][s] < 0);
        var _editable = _edit[t][s];

        // kotak slot
        if (_is_empty) draw_set_color(make_color_rgb(255,235,205));
        else if (!_editable) draw_set_color(make_color_rgb(215,215,215));
        else draw_set_color(c_white);
        draw_rectangle(r.x1, r.y1, r.x2, r.y2, false);
        draw_set_color(c_black);
        draw_rectangle(r.x1, r.y1, r.x2, r.y2, true);

        // nomor slot
        draw_set_valign(fa_top);
        draw_set_color(c_gray);
        draw_text(r.x1 + 8, r.y1 + 6, "Slot " + string(s+1));

        if (_is_empty){
            draw_set_valign(fa_middle);
            draw_set_color(make_color_rgb(150,30,30));
            draw_text(r.x1 + 8, r.y1 + 34, "KARTU KOSONG");
            draw_set_color(c_gray);
            draw_text(r.x1 + 8, r.y1 + 54, "pilih pengganti");
            draw_set_valign(fa_top);
        } else {
            var _card = _arr[_sel[t][s]];
            draw_set_valign(fa_middle);
            draw_set_color(c_black);
            draw_text(r.x1 + 8, r.y1 + 30, _card.name);
            draw_text(r.x1 + 8, r.y1 + 52, "Harga: " + string(_card.harga));
            draw_set_valign(fa_top);
        }

        if (_editable){
            // panah kiri
            var al = arrow_left_rect[idx];
            var _hl = (hover_arrow == idx * 2);
            draw_set_color(_hl ? make_color_rgb(150,150,255) : make_color_rgb(220,220,255));
            draw_rectangle(al.x1, al.y1, al.x2, al.y2, false);
            draw_set_color(c_black);
            draw_rectangle(al.x1, al.y1, al.x2, al.y2, true);
            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);
            draw_text((al.x1+al.x2)/2, (al.y1+al.y2)/2, "<");

            // panah kanan
            var ar = arrow_right_rect[idx];
            var _hr = (hover_arrow == idx * 2 + 1);
            draw_set_color(_hr ? make_color_rgb(150,150,255) : make_color_rgb(220,220,255));
            draw_rectangle(ar.x1, ar.y1, ar.x2, ar.y2, false);
            draw_set_color(c_black);
            draw_rectangle(ar.x1, ar.y1, ar.x2, ar.y2, true);
            draw_text((ar.x1+ar.x2)/2, (ar.y1+ar.y2)/2, ">");

            draw_set_halign(fa_left);
            draw_set_valign(fa_top);
        }
    }
}

// tombol selesai
var warna_btn = make_color_rgb(160,220,160);
if (hover_selesai) warna_btn = merge_color(warna_btn, c_white, 0.4);
draw_set_color(warna_btn);
draw_rectangle(btn_selesai.x1, btn_selesai.y1, btn_selesai.x2, btn_selesai.y2, false);
draw_set_color(c_black);
draw_rectangle(btn_selesai.x1, btn_selesai.y1, btn_selesai.x2, btn_selesai.y2, true);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text((btn_selesai.x1+btn_selesai.x2)/2, (btn_selesai.y1+btn_selesai.y2)/2, "Simpan & Mulai");
draw_set_halign(fa_left);
draw_set_valign(fa_top);

// ====== Kotak search per tipe (di bawah slot) ======
for (var ts = 0; ts < 3; ts++){
    var _sr = search_rect[ts];
    var _is_open = (search_open == ts);
    var _hover = (hover_search == ts);

    var _warna_sr = make_color_rgb(255,255,255);
    if (_is_open) _warna_sr = make_color_rgb(255,255,200);
    else if (_hover) _warna_sr = make_color_rgb(235,240,255);

    draw_set_color(_warna_sr);
    draw_rectangle(_sr.x1, _sr.y1, _sr.x2, _sr.y2, false);
    draw_set_color(c_black);
    draw_rectangle(_sr.x1, _sr.y1, _sr.x2, _sr.y2, true);

    var _label;
    if (pending_idx[ts] >= 0){
        _label = "Pilih: " + _lists[ts][pending_idx[ts]].name;
    } else {
        _label = "Cari kartu... (klik)";
    }
    draw_set_valign(fa_middle);
    draw_text(_sr.x1 + 8, (_sr.y1+_sr.y2)/2, _label);
    draw_set_valign(fa_top);

    // ikon panah ke bawah di kanan
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_text(_sr.x2 - 14, (_sr.y1+_sr.y2)/2, "v");
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// ====== Dropdown list (kalau ada search terbuka) ======
if (search_open >= 0){
    var _t   = search_open;
    var _arr = _lists[_t];
    var _sr  = search_rect[_t];

    var _bottom = _sr.y1 - 4;
    var _top    = _bottom - search_visible * search_item_h;

    // latar list
    draw_set_color(make_color_rgb(250,250,255));
    draw_rectangle(_sr.x1, _top, _sr.x2, _bottom, false);
    draw_set_color(c_black);
    draw_rectangle(_sr.x1, _top, _sr.x2, _bottom, true);

    var _max_scroll = max(0, array_length(_arr) - search_visible);

    for (var vis = 0; vis < search_visible; vis++){
        var _idx = search_scroll[_t] + vis;
        if (_idx >= array_length(_arr)) break;

        var _iy1 = _top + vis * search_item_h;
        var _iy2 = _iy1 + search_item_h;

        var _warna_item = c_white;
        if (_idx == pending_idx[_t]) _warna_item = make_color_rgb(200,255,200);
        else if (hover_item == vis) _warna_item = make_color_rgb(215,225,255);

        draw_set_color(_warna_item);
        draw_rectangle(_sr.x1 + 2, _iy1 + 1, _sr.x2 - 2, _iy2 - 1, false);

        draw_set_color(c_black);
        draw_set_valign(fa_middle);
        draw_text(_sr.x1 + 8, (_iy1+_iy2)/2, _arr[_idx].name);
        draw_set_halign(fa_right);
        draw_text(_sr.x2 - 8, (_iy1+_iy2)/2, string(_arr[_idx].harga));
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
    }

    // scrollbar sederhana
    if (_max_scroll > 0){
        var _sb_x = _sr.x2 - 6;
        var _track_h = _bottom - _top;
        var _thumb_h = max(20, _track_h * (search_visible / array_length(_arr)));
        var _thumb_y = _top + (_track_h - _thumb_h) * (search_scroll[_t] / _max_scroll);
        draw_set_color(make_color_rgb(150,150,150));
        draw_rectangle(_sb_x, _thumb_y, _sb_x + 4, _thumb_y + _thumb_h, false);
    }
}
