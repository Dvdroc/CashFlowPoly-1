var panel_w = 200;
var panel_h = 310;
var spacing = 20;

var mx = device_mouse_x_to_gui(0);
var my = device_mouse_y_to_gui(0);

if (mixed_mode)
{
    var _lay = scr_donasi_mixed_layout();
    var _cols = _lay.cols;

    // background menyesuaikan isi (tidak kebesaran)
    draw_set_color(#5E3023);
    draw_rectangle(_lay.bx, _lay.by, _lay.bx + _lay.bw, _lay.by + _lay.bh, false);
    draw_set_colour(c_black);
    draw_rectangle(_lay.bx, _lay.by, _lay.bx + _lay.bw, _lay.by + _lay.bh, true);

    draw_set_halign(fa_center);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_text(_lay.bx + _lay.bw/2, _lay.by + 18, "Input Donasi Pemain (juara otomatis)");
    draw_set_halign(fa_left);

    for (var p = 0; p < array_length(pemain_list); p++)
    {
        var r = _cols[p];
        var _is_bot = global.player_is_bot[p];

        draw_set_halign(fa_center);
        draw_set_color(c_white);
        draw_text((r.x1 + r.x2)/2, r.y1 - 28, pemain_list[p]);

        var _warna_kol = _is_bot ? make_color_rgb(120,110,100) : make_color_rgb(90,70,55);
        if (!_is_bot && input_active && input_player == p) _warna_kol = make_color_rgb(150,105,60);

        draw_set_color(_warna_kol);
        draw_rectangle(r.x1, r.y1, r.x2, r.y2, false);
        draw_set_colour(c_black);
        draw_rectangle(r.x1, r.y1, r.x2, r.y2, true);

        draw_set_color(c_white);
        draw_set_valign(fa_middle);

        var _txt = "";
        if (_is_bot){
            _txt = (donasi[p] == -1) ? "..." : string(donasi[p]);
        } else {
            if (input_active && input_player == p) _txt = input_text;
            else _txt = (donasi[p] == -1) ? "" : string(donasi[p]);
        }
        draw_text((r.x1 + r.x2)/2, (r.y1 + r.y2)/2, _txt);
        draw_set_valign(fa_top);

        if (_is_bot){
            draw_text((r.x1 + r.x2)/2, r.y2 + 8, "Bot (otomatis)");
        } else {
            if (input_active && input_player == p) draw_text((r.x1 + r.x2)/2, r.y2 + 8, "ketik lalu Enter");
            else draw_text((r.x1 + r.x2)/2, r.y2 + 8, "klik untuk input");
        }

        draw_set_halign(fa_left);
    }
}
else
{
for(var p=0; p<array_length(pemain_list); p++){
    var px = ui_x + p * (panel_w + spacing);

    draw_set_color(#8B4513);
    draw_rectangle(px,ui_y,px+panel_w,ui_y+panel_h,false);
	draw_set_colour(c_black);
	draw_rectangle(px,ui_y,px+panel_w,ui_y+panel_h,true);
    draw_set_color(c_white);
    draw_set_halign(fa_center);
    draw_text(px + panel_w/2, ui_y + 20, pemain_list[p]);
	
	
    // tombol juara
	for (var j = 1; j <= 4; j++)
	{
	    var bx1 = px + 20;
	    var by1 = ui_y + 80 + (j * 40);
	    var bx2 = bx1 + 160;
	    var by2 = by1 + 35;

	    var hover = point_in_rectangle(mx, my, bx1, by1, bx2, by2);

	    if (juara[p] == j)
	        draw_set_color(#895737);
	    else if (hover)
	        draw_set_color(#C08552);
	    else
	        draw_set_color(#5E3023);

	    draw_rectangle(bx1, by1, bx2, by2, false);
		draw_set_colour(c_black);
		draw_rectangle(bx1, by1, bx2, by2, true);

	    draw_set_color(c_white);

	    if (j == 4)
	        draw_text((bx1+bx2)/2, by1+8, "TIDAK JUARA");
	    else
	        draw_text((bx1+bx2)/2, by1+8, "JUARA " + string(j));
	}

    // hasil
    draw_set_halign(fa_center);

    if (juara[p] != -1)
	{
	    var hasil;

	    switch (juara[p])
	    {
	        case 1: hasil = "Juara 1"; break;
	        case 2: hasil = "Juara 2"; break;
	        case 3: hasil = "Juara 3"; break;
	        case 4: hasil = "Tidak Juara"; break;
	    }

	    draw_text(
	        px + panel_w / 2,
	        ui_y + 280,
	        pemain_list[p] + " : " + hasil
	    );
	}
}
if (input_active)
{
    if (input_active)
{
    draw_set_halign(fa_center);
    draw_set_valign(fa_top);

    // kotak utama
    draw_set_color(#5E3023);
    draw_rectangle(x_donasi_posisi, y_donasi, x_donasi_posisi + x_donasi_lebar, y_donasi + y_donasi_lebar, false);
    draw_set_color(c_black);
    draw_rectangle(x_donasi_posisi, y_donasi, x_donasi_posisi + x_donasi_lebar, y_donasi + y_donasi_lebar, true);

    // label
    draw_set_color(c_white);
    draw_text(x_donasi_posisi + x_donasi_lebar / 2, y_donasi + 6, "Masukkan Donasi:");

    // kolom input terpisah di bawah label
    var _fx1 = x_donasi_posisi + 15;
    var _fy1 = y_donasi + 28;
    var _fx2 = x_donasi_posisi + x_donasi_lebar - 15;
    var _fy2 = y_donasi + y_donasi_lebar - 8;

    draw_set_color(#3A1D14);
    draw_rectangle(_fx1, _fy1, _fx2, _fy2, false);
    draw_set_color(c_black);
    draw_rectangle(_fx1, _fy1, _fx2, _fy2, true);

    draw_set_color(c_white);
    draw_text(x_donasi_posisi + x_donasi_lebar / 2, _fy1 + 4, input_text);
}
}
}
if (global.testing)
{
	var start_x = 150;
	var start_y = 50;
	var jarak_x = 300; // jarak antar player ke samping
	draw_set_color(c_dkgray);
	draw_rectangle(0,0, room_width, room_height,false)
	draw_set_color(c_white)
	for (var i = 0; i < array_length(global.player_data); i++)
	{
	    var data = global.player_data[i];
    
	    x = start_x + i * jarak_x;
	    y = start_y;

	    // === HEADER PLAYER ===
	    var status = (i == global.current_player) ? " (AKTIF)" : "";
		var nama_tampil = (i < array_length(global.player)) ? global.player[i] : ("Player " + string(i+1));
		draw_text(x, y, "=== " + string_upper(nama_tampil) + status + " ===");

	    // === INFO UTAMA ===
	    draw_text(x, y + 20, "Uang: " + string(data.uang));
	    draw_text(x, y + 40, "Tabungan: " + string(data.tabungan));
	    draw_text(x, y + 60, "Misi: " + string(data.misi_T));

	    // === INVENTORY ===
	    draw_text(x, y + 80, "Inventory:");

	    var keys_inv = ds_map_keys_to_array(data.inventory);

	    for (var k = 0; k < array_length(keys_inv); k++)
	    {
	        var key = keys_inv[k];
	        var val = data.inventory[? key];

	        draw_text(x, y + 100 + k * 15, key + ": " + string(val));
	    }

	    // === RECORD ===
	    var offset_record = 100 + array_length(keys_inv) * 15 + 20;
	    draw_text(x, y + offset_record, "Record:");

	    var keys_rec = ds_map_keys_to_array(data.record);

	    for (var j = 0; j < array_length(keys_rec); j++)
	    {
	        var key = keys_rec[j];
	        var val = data.record[? key];

	        draw_text(x, y + offset_record + 20 + j * 15, key + ": " + string(val));
	    }

	    // === BAKED GOODS ===
	    var offset_baked = offset_record + 20 + array_length(keys_rec) * 15 + 20;
	    draw_text(x, y + offset_baked, "Baked:");

	    for (var b = 0; b < array_length(data.baked_goods); b++)
	    {
	        draw_text(x, y + offset_baked + 20 + b * 15, string(data.baked_goods[b]));
	    }

	    // === ASURANSI ===
	    if (array_length(data.asuransi) > 0)
	    {
	        var offset_asuransi = offset_baked + 20 + array_length(data.baked_goods) * 15 + 20;
	        draw_text(x, y + offset_asuransi, "Asuransi:");

	        for (var a = 0; a < array_length(data.asuransi); a++)
	        {
	            draw_text(x, y + offset_asuransi + 20 + a * 15, string(data.asuransi[a].kondisi));
	        }
	    }
	}
}