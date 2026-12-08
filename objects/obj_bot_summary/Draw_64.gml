if (!variable_global_exists("bot_summary_active")) exit;
if (!global.bot_summary_active) exit;

var gui_w = display_get_gui_width();
var gui_h = display_get_gui_height();

var lines = global.bot_summary_lines;
var n = array_length(lines);

var nama_bot = (global.current_player < array_length(global.player)) ? global.player[global.current_player] : ("Bot " + string(global.current_player + 1));
var _summary_mode = variable_global_exists("bot_summary_mode") ? global.bot_summary_mode : "turn";
var title = (_summary_mode == "donasi") ? "Input Donasi Bot" : ("Giliran Bot Selesai: " + nama_bot);
if (_summary_mode == "investasi") title = "Investasi Emas " + nama_bot;
if (_summary_mode == "pensiun") title = "Hasil Dana Pensiun";

var footer = (_summary_mode == "donasi") ? "Klik untuk lanjut ke hari berikutnya" : "Klik untuk lanjut ke bot berikutnya";
if (_summary_mode == "investasi") footer = "Klik untuk lanjut ke pemain berikutnya";
if (_summary_mode == "pensiun") footer = "Klik untuk lanjut ke rekap";

draw_set_font(-1);

// ====== Hitung lebar panel dari teks terpanjang ======
var inner_pad = 30;
var _text_w = string_width(title);
for (var i = 0; i < n; i++){
    _text_w = max(_text_w, string_width("- " + string(lines[i])));
}
_text_w = max(_text_w, string_width(footer));
if (n == 0) _text_w = max(_text_w, string_width("- (tidak ada aksi)"));

var panel_w = _text_w + inner_pad * 2;
var max_panel_w = gui_w - 40;
if (panel_w > max_panel_w) panel_w = max_panel_w;

var inner_w = panel_w - inner_pad * 2;

// ====== Hitung tinggi panel dari tinggi teks (mendukung wrap) ======
var title_h  = string_height_ext(title, -1, inner_w);
var footer_h = string_height_ext(footer, -1, inner_w);

var line_gap = 10;
var lines_h = 0;
if (n > 0){
    for (var i = 0; i < n; i++){
        lines_h += string_height_ext("- " + string(lines[i]), -1, inner_w) + line_gap;
    }
} else {
    lines_h = string_height_ext("- (tidak ada aksi)", -1, inner_w) + line_gap;
}

var v_pad_top    = 18;
var v_pad_mid    = 16;
var v_pad_bottom = 18;
var panel_h = v_pad_top + title_h + v_pad_mid + lines_h + v_pad_mid + footer_h + v_pad_bottom;

// ====== Posisi tetap tengah ======
var panel_x = (gui_w - panel_w) / 2;
var panel_y = (gui_h - panel_h) / 2;

// latar gelap
draw_set_alpha(0.6);
draw_rectangle_color(0, 0, gui_w, gui_h, c_black, c_black, c_black, c_black, false);
draw_set_alpha(1);

// panel
draw_set_color(make_color_rgb(245,245,250));
draw_rectangle(panel_x, panel_y, panel_x + panel_w, panel_y + panel_h, false);
draw_set_color(c_black);
draw_rectangle(panel_x, panel_y, panel_x + panel_w, panel_y + panel_h, true);

// judul (tengah)
draw_set_halign(fa_center);
draw_set_valign(fa_top);
draw_set_color(c_black);
draw_text_ext(panel_x + panel_w/2, panel_y + v_pad_top, title, -1, inner_w);
draw_set_halign(fa_left);

// isi ringkasan
var ty = panel_y + v_pad_top + title_h + v_pad_mid;
if (n > 0){
    for (var i = 0; i < n; i++){
        draw_text_ext(panel_x + inner_pad, ty, "- " + string(lines[i]), -1, inner_w);
        ty += string_height_ext("- " + string(lines[i]), -1, inner_w) + line_gap;
    }
} else {
    draw_text_ext(panel_x + inner_pad, ty, "- (tidak ada aksi)", -1, inner_w);
}

// footer: klik untuk lanjut (tengah)
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_text_ext(panel_x + panel_w/2, panel_y + panel_h - v_pad_bottom - footer_h/2, footer, -1, inner_w);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
