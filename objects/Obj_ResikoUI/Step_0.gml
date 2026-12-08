if(visible){
	if(global.uiblocking) exit;
	var mx = device_mouse_x_to_gui(0);
	var my = device_mouse_y_to_gui(0);
	if(mode_ui == 0){
		var start_x = 100;
		var start_y = 200;

		var box_w = 270;
		var card_h = 28;

		var x_offset = 0;

		var warna_list = ["hijau","merah","pink","kuning"];

		for (var w = 0; w < array_length(warna_list); w++)
		{
			var warna = warna_list[w];

			var box_x = start_x + x_offset;
			var box_y = start_y;

			y = box_y + 30;

			for (var i=0;i<array_length(global.Resiko);i++)
			{
				var kartu = global.Resiko[i];

				if kartu.warna == warna
				{
					if (mouse_check_button_pressed(mb_left) && !(variable_global_exists("risk_settle_active") && global.risk_settle_active))
					{
						if point_in_rectangle(mx,my,box_x+5,y,box_x+box_w-5,y+card_h)
						{
							var _is_bot = false;
							if (variable_global_exists("player_is_bot") && is_array(global.player_is_bot)){
							    if (global.current_player >= 0 && global.current_player < array_length(global.player_is_bot)){
							        _is_bot = global.player_is_bot[global.current_player];
							    }
							}

							var _cp = global.current_player;
							var _payers = []; // {player, amount}

							if (kartu.warna == "hijau"){
							    var _cost = variable_struct_exists(kartu, "biaya") ? kartu.biaya : 0;
							    var _use_ins = false;
							    if (global.asuransi[0].kondisi){
							        if (_is_bot) _use_ins = scr_bot_wants_insurance(_cost);
							        else _use_ins = show_question("Gunakan kartu asuransi?");
							    }
							    if (_use_ins){
							        global.asuransi[0].kondisi = false;
							        if (_is_bot) scr_bot_log("Risiko: " + kartu.name + " (ditangkal asuransi)");
							    } else {
							        if (_is_bot) scr_bot_log("Risiko: " + kartu.name + " (-" + string(_cost) + ")");
							        array_push(_payers, { player: _cp, amount: _cost });
							    }
							    global.record[? "kartu hijau"] += 1;
							}
							else if (kartu.warna == "merah"){
							    var _cost2 = variable_struct_exists(kartu, "biaya") ? kartu.biaya : 0;
							    var _used_names = "";
							    for (var p = 0; p < array_length(global.player_data); p++){
							        var _aktif = (p == _cp);
							        var _asur = _aktif ? global.asuransi[0] : global.player_data[p].asuransi[0];
							        var _use_ins2 = false;
							        // Tanya pakai asuransi dulu (walau uang kurang), baru nanti
							        // kalau menolak / tidak punya asuransi -> buka player kekurangan uang
							        if (_asur.kondisi){
							            if (global.player_is_bot[p]){
							                // pemain bot: putuskan sendiri
							                _use_ins2 = true;
							            } else {
							                // pemain manusia yang kena kartu merah memilih sendiri
							                _use_ins2 = show_question(global.player[p] + ": gunakan kartu asuransi?");
							            }
							        }
							        if (_use_ins2){
							            _asur.kondisi = false;
							            if (string_length(_used_names) > 0) _used_names += ", ";
							            _used_names += global.player[p];
							        } else {
							            array_push(_payers, { player: p, amount: _cost2 });
							        }
							    }
							    global.record[? "kartu merah"] += 1;
							    if (_is_bot){
							        scr_bot_log("Risiko: " + kartu.name + " (-" + string(_cost2) + " semua pemain)");
							        if (string_length(_used_names) > 0) scr_bot_log("Kartu merah - pakai asuransi: " + _used_names);
							        else scr_bot_log("Kartu merah - tidak ada yang pakai asuransi");
							    }
							}
							else if (kartu.warna == "pink"){
							    global.record[? "kartu pink"] += 1;
							    scr_pink(i);
							    if (_is_bot) scr_bot_log("Risiko: " + kartu.name + " (efek bahan)");
							}
							else if (kartu.warna == "kuning"){
							    global.record[? "kartu kuning"] += 1;
							    if (_is_bot){
							        scr_bot_policy_kuning(i);
							        if (global.tampilan == 2){
							            exit; // sesi Investasi Emas dijalankan bot pada step berikutnya
							        }
							        scr_bot_after_risk();
							    } else {
							        // manusia: kalau ini aksi terakhir & ada slot board kosong, tampilkan refill setelah risiko
							        if (global.board_refill_pending && global.activity_points <= 0){
							            global.board_refill_mode = true;
							            global.board_refill_then = "continue";
							        }
							        scr_kuning(i); // sudah menangani lanjut giliran + restart
							    }
							    exit;
							}

							// Kartu hijau/merah/pink: bayar / cek kekurangan uang (semua pemain)
							var _settle_pending = scr_risk_pay_players(_payers);
							if (_settle_pending){
							    global.risk_settle_owner_is_bot = _is_bot;
							    global.uiblocking = false;
							    mode_ui = 2; // buka opsi "Player Kekurangan Uang" yang sudah ada
							    exit;
							}

							if (_is_bot){
							    scr_bot_after_risk();
							} else {
							    global.tampilan = 0;
							    // manusia: tampilkan refill board di akhir giliran bila ada slot kosong
							    if (global.board_refill_pending && global.activity_points <= 0){
							        global.board_refill_mode = true;
							        global.board_refill_then = "continue";
							    }
							    if (global.activity_points <= 0){
							        if (global.current_player < 3) global.activity_points = 2;
							        scr_next_player();
							    } else {
							        scr_save_player();
							    }
							    room_restart();
							}

							show_debug_message("Kartu dipilih: " + kartu.name);

							if variable_struct_exists(kartu,"biaya")
							{
								show_debug_message("Biaya: " + string(kartu.biaya));
							}
						}
					}

					y += card_h;
				}
			}

			x_offset += box_w + 25;
		}
	}

	if (mode_ui == 0){
		// ====== PANEL UTAMA: 1 tombol "Player Kekurangan Uang" ======
		btn_kurang_uang_hover = point_in_rectangle(mx, my, btn_kurang_uang_rect.x1, btn_kurang_uang_rect.y1, btn_kurang_uang_rect.x2, btn_kurang_uang_rect.y2);

		if (btn_kurang_uang_hover && mouse_check_button_pressed(mb_left)){
			show_debug_message("Tombol 'Player Kekurangan Uang' diklik");
			mode_ui = 2;
		}
	}
	else if (mode_ui == 1){
		// ====== SUB-PANEL JUAL EMAS ======
		emas_hover = -1;

		if (point_in_rectangle(mx, my, emas_harga_btn_minus.x1, emas_harga_btn_minus.y1, emas_harga_btn_minus.x2, emas_harga_btn_minus.y2)){
			emas_hover = 0;
			if (mouse_check_button_pressed(mb_left)){
				if (emas_harga_dummy > emas_harga_min) emas_harga_dummy -= 1;
			}
		}
		else if (point_in_rectangle(mx, my, emas_harga_btn_plus.x1, emas_harga_btn_plus.y1, emas_harga_btn_plus.x2, emas_harga_btn_plus.y2)){
			emas_hover = 1;
			if (mouse_check_button_pressed(mb_left)){
				if (emas_harga_dummy < emas_harga_max) emas_harga_dummy += 1;
			}
		}
		else if (point_in_rectangle(mx, my, emas_btn_minus.x1, emas_btn_minus.y1, emas_btn_minus.x2, emas_btn_minus.y2)){
			emas_hover = 2;
			if (mouse_check_button_pressed(mb_left)){
				if (emas_jumlah_jual > 1) emas_jumlah_jual -= 1;
			}
		}
		else if (point_in_rectangle(mx, my, emas_btn_plus.x1, emas_btn_plus.y1, emas_btn_plus.x2, emas_btn_plus.y2)){
			emas_hover = 3;
			if (mouse_check_button_pressed(mb_left)){
				emas_jumlah_jual += 1;
			}
		}
		else if (point_in_rectangle(mx, my, emas_btn_jual.x1, emas_btn_jual.y1, emas_btn_jual.x2, emas_btn_jual.y2)){
			emas_hover = 4;
			if (mouse_check_button_pressed(mb_left)){
				if(src_jual_emas(player_terpilih,emas_harga_dummy,emas_jumlah_jual)){
					if (player_terpilih == global.current_player) scr_load_player();
					show_debug_message("Jual emas ditekan, harga=" + string(emas_harga_dummy) + " jumlah=" + string(emas_jumlah_jual));
					mode_ui = return_mode_ui; // balik ke mode sebelumnya (0 atau 3)
				}
			}
		}
		else if (point_in_rectangle(mx, my, emas_btn_batal.x1, emas_btn_batal.y1, emas_btn_batal.x2, emas_btn_batal.y2)){
			emas_hover = 5;
			if (mouse_check_button_pressed(mb_left)){
				mode_ui = return_mode_ui;
			}
		}
	}
	else if (mode_ui == 2){
		// ====== DAFTAR PLAYER KEKURANGAN UANG ======
		player_list_hover = -1;

		for (var i = 0; i < array_length(player_list_rect); i++){
			var r = player_list_rect[i];

			if (point_in_rectangle(mx, my, r.x1, r.y1, r.x2, r.y2)){
				// Pemain bot tidak bisa diklik
				var _is_bot_player = false;
				if (variable_global_exists("player_is_bot") && is_array(global.player_is_bot)){
				    if (i >= 0 && i < array_length(global.player_is_bot)) _is_bot_player = global.player_is_bot[i];
				}

				if (!_is_bot_player){
					player_list_hover = i;

					if (mouse_check_button_pressed(mb_left)){
						player_terpilih = i;
						show_debug_message("Player dipilih: " + player_kurang_list[i]);
						mode_ui = 3;
					}
				}
			}
		}
	}
	else if (mode_ui == 3){
		// ====== MENU AKSI UNTUK PLAYER TERPILIH ======
		player_action_hover = -1;

		for (var i = 0; i < array_length(player_action_rect); i++){
			var r = player_action_rect[i];

			if (point_in_rectangle(mx, my, r.x1, r.y1, r.x2, r.y2)){
				player_action_hover = i;

				if (mouse_check_button_pressed(mb_left)){
					show_debug_message("Aksi player " + player_kurang_list[player_terpilih] + ": " + player_action_list[i]);

					if (i == 0){ // "Jual Kebutuhan"
						return_mode_ui = 3;
						mode_ui        = 4;
					}
					else if (i == 1){ // "Jual Emas"
						return_mode_ui   = 3;
						mode_ui          = 1;
						emas_jumlah_jual = 1;
					}
					else if (i == 2){ // "Pinjam Syariah"
						return_mode_ui = 3;
						mode_ui        = 5;
					}
				}
			}
		}

		// --- Tombol "Pilih Player Lain" ---
		if (point_in_rectangle(mx, my, player_action_nav_gantiplayer.x1, player_action_nav_gantiplayer.y1, player_action_nav_gantiplayer.x2, player_action_nav_gantiplayer.y2)){
			player_action_hover = 3;
			if (mouse_check_button_pressed(mb_left)){
				player_terpilih = -1;
				mode_ui = 2;
			}
		}

		// --- Tombol "Tutup" ---
		if (point_in_rectangle(mx, my, player_action_nav_tutup.x1, player_action_nav_tutup.y1, player_action_nav_tutup.x2, player_action_nav_tutup.y2)){
			player_action_hover = 4;
			if (mouse_check_button_pressed(mb_left)){
				show_debug_message("Menu ditutup");
				if (variable_global_exists("risk_settle_active") && global.risk_settle_active){
					// Tombol Tutup = pengecekan: baru bisa ditutup kalau uang sudah cukup
					if (scr_risk_settle_ready()){
						mode_ui = 0;
						scr_risk_settle_finish();
						exit;
					} else {
						show_debug_message("Tutup ditahan: uang masih kurang");
					}
				} else {
					mode_ui = 0;
				}
			}
		}
	}
	else if (mode_ui == 4){
		// ====== JUAL ANEKA KEBUTUHAN (dengan scroll) ======
		kebutuhan_hover = -1;

		// --- Hitung dulu total tinggi konten & jumlah item yg dimiliki ---
		var total_dimiliki = 0;
		for (var ki = 0; ki < array_length(global.kebutuhan); ki++){
			var nama_cek = global.kebutuhan[ki].name;
			if (ds_map_exists(global.record, nama_cek) && global.record[? nama_cek] > 0){
				total_dimiliki++;
			}
		}

		var total_content_h = total_dimiliki * (kebutuhan_row_h + kebutuhan_row_gap);
		var area_h = kebutuhan_content_y2 - kebutuhan_content_y1;

		kebutuhan_scroll_max = max(0, total_content_h - area_h);

		// --- Scroll pakai mouse wheel, hanya kalau mouse di dalam panel ---
		if (point_in_rectangle(mx, my, kebutuhan_panel_x, kebutuhan_panel_y, kebutuhan_panel_x + kebutuhan_panel_w, kebutuhan_panel_y + kebutuhan_panel_h)){
			if (mouse_wheel_up())   kebutuhan_scroll -= kebutuhan_scroll_speed;
			if (mouse_wheel_down()) kebutuhan_scroll += kebutuhan_scroll_speed;
		}

		kebutuhan_scroll = clamp(kebutuhan_scroll, 0, kebutuhan_scroll_max);

		// --- Loop item, cek klik hanya kalau row terlihat penuh di dalam area ---
		var row_y = kebutuhan_content_y1 - kebutuhan_scroll;
		var row_index = 0;

		for (var ki = 0; ki < array_length(global.kebutuhan); ki++){
			var item  = global.kebutuhan[ki];
			var nama  = item.name;

			if (!ds_map_exists(global.player_data[player_terpilih].record, nama)) continue;
			var jumlah = global.player_data[player_terpilih].record[? nama]
			if (jumlah <= 0) continue;

			var row_y1 = row_y;
			var row_y2 = row_y + kebutuhan_row_h;

			// hanya proses klik kalau row sepenuhnya berada di dalam area konten (tidak kepotong)
			var row_terlihat = (row_y1 >= kebutuhan_content_y1) && (row_y2 <= kebutuhan_content_y2);

			if (row_terlihat){
				if (point_in_rectangle(mx, my, kebutuhan_content_x1, row_y1, kebutuhan_content_x2, row_y2)){
					kebutuhan_hover = row_index;

					if (mouse_check_button_pressed(mb_left)){
						if(scr_jual_aneka_kebutuhan(player_terpilih,nama,item.harga)){
							if (player_terpilih == global.current_player) scr_load_player();
							show_debug_message("Jual kebutuhan diklik: " + nama + " (harga " + string(item.harga) + ")");
						}
					}
				}
			}

			row_y += kebutuhan_row_h + kebutuhan_row_gap;
			row_index++;
		}

		// Tombol Tutup
		if (point_in_rectangle(mx, my, kebutuhan_btn_tutup.x1, kebutuhan_btn_tutup.y1, kebutuhan_btn_tutup.x2, kebutuhan_btn_tutup.y2)){
			kebutuhan_hover = 999;
			if (mouse_check_button_pressed(mb_left)){
				kebutuhan_scroll = 0; // reset scroll biar rapi pas dibuka lagi nanti
				mode_ui = return_mode_ui;
			}
		}
	}
	else if (mode_ui == 5){
		// ====== NOTIFIKASI PINJAM SYARIAH ======
		pinjam_hover = -1;

		if (point_in_rectangle(mx, my, pinjam_btn_konfirmasi.x1, pinjam_btn_konfirmasi.y1, pinjam_btn_konfirmasi.x2, pinjam_btn_konfirmasi.y2)){
			pinjam_hover = 0;
			if (mouse_check_button_pressed(mb_left)){
				if(scr_pinjaman_darurat(player_terpilih)){
					if (player_terpilih == global.current_player) scr_load_player();
					show_debug_message("Pinjam Syariah dikonfirmasi");
					mode_ui = return_mode_ui;
				}
			}
		}
		else if (point_in_rectangle(mx, my, pinjam_btn_batal.x1, pinjam_btn_batal.y1, pinjam_btn_batal.x2, pinjam_btn_batal.y2)){
			pinjam_hover = 1;
			if (mouse_check_button_pressed(mb_left)){
				show_debug_message("Pinjam Syariah dibatalkan");
				mode_ui = return_mode_ui;
			}
		}
	}
}