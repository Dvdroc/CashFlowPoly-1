if (visible)
{
	// mode pensiun/akhir game tetap diproses walau ada UI yang memblokir
	if (global.uiblocking && !(global.tanggal > 25 || global.endgame == true)) exit;
    var mx = device_mouse_x_to_gui(0);
    var my = device_mouse_y_to_gui(0);

    //=========================================
    // MODE PENSIUN: juara dana pensiun otomatis (hanya kalau ada bot)
    //=========================================
    if ((global.tanggal > 25 || global.endgame == true) && scr_donasi_has_bot() && !(variable_global_exists("pensiun_done") && global.pensiun_done))
    {
        global.pensiun_done = true;
        global.rekap = true;
        global.uiblocking = false;
        global.board_ui_active = false;
        global.board_refill_mode = false;

        scr_save_player();

        var _juara_pensiun = scr_pensiun_auto_rank();
        scr_pensiun(_juara_pensiun, pemain_list);

        // adaptasi antar-permainan (level awal match berikutnya)
        scr_dda_postgame_update();

        // Ringkasan hasil dana pensiun (siapa juaranya)
        global.bot_summary_lines = [];
        for (var _p = 0; _p < array_length(pemain_list); _p++){
            var _total = scr_pensiun_total(_p);
            var _rank = _juara_pensiun[_p];
            var _line = pemain_list[_p] + ": total " + string(_total) + " koin";
            if (_rank >= 1 && _rank <= 3) _line += " -> Juara " + string(_rank);
            else _line += " -> tidak juara";
            array_push(global.bot_summary_lines, _line);
        }
        global.bot_summary_mode = "pensiun";
        global.bot_summary_active = true;
        global.uiblocking = true;
        global.bot_act_at = current_time + 600;

        // sembunyikan layar pensiun, tampilkan ringkasan dulu
        global.tampilan = 0;
        exit;
    }

    //=========================================
    // MODE CAMPURAN (player + bot): input donasi saja, juara otomatis
    //=========================================
    if (mixed_mode)
    {
        var _lay = scr_donasi_mixed_layout();
        var _cols = _lay.cols;

        // Klik kolom pemain manusia untuk mulai input (bot tidak bisa diklik)
        if (mouse_check_button_pressed(mb_left))
        {
            for (var p = 0; p < array_length(pemain_list); p++)
            {
                if (global.player_is_bot[p]) continue;
                var _r = _cols[p];
                if (point_in_rectangle(mx, my, _r.x1, _r.y1, _r.x2, _r.y2))
                {
                    input_player = p;
                    input_active = true;
                    keyboard_string = (donasi[p] == -1) ? "" : string(donasi[p]);
                    input_text = keyboard_string;
                    break;
                }
            }
        }

        // Input donasi (hanya untuk pemain manusia)
        if (input_active && input_player >= 0 && !global.player_is_bot[input_player])
        {
            input_text = keyboard_string;

            var clean = "";
            for (var i = 1; i <= string_length(input_text); i++)
            {
                var c = string_char_at(input_text, i);
                if (c >= "0" && c <= "9") clean += c;
            }
            input_text = clean;

            if (keyboard_check_pressed(vk_enter))
            {
                if (input_text != "")
                {
                    donasi[input_player] = real(input_text);
                    keyboard_string = "";
                    input_text = "";

                    // pindah ke pemain manusia berikutnya yang belum diisi
                    var _next = -1;
                    for (var q = 0; q < array_length(pemain_list); q++)
                    {
                        if (!global.player_is_bot[q] && donasi[q] == -1)
                        {
                            _next = q;
                            break;
                        }
                    }

                    if (_next >= 0)
                    {
                        input_player = _next;
                        input_active = true;
                        keyboard_string = "";
                    }
                    else
                    {
                        input_player = -1;
                        input_active = false;
                    }
                }
            }
        }

        // Selesai kalau semua (bot sudah otomatis) sudah terisi
        var _semua = true;
        for (var i = 0; i < array_length(donasi); i++)
        {
            if (donasi[i] == -1) { _semua = false; break; }
        }

        if (_semua)
        {
            var _j = scr_donasi_auto_rank(donasi);
            scr_donasi(_j, pemain_list, donasi);
            scr_bot_show_donasi_summary(_j, donasi);
            global.tampilan = 0;
        }

        exit;
    }

    //=========================================
    // PILIH JUARA
    //=========================================
    if (mouse_check_button_pressed(mb_left))
    {
        for (var p = 0; p < array_length(pemain_list); p++)
        {
            var px = ui_x + (p * 220);

            for (var j = 1; j <= 4; j++)
            {
                var bx1 = px + 20;
                var by1 = ui_y + 80 + (j * 40);
                var bx2 = bx1 + 160;
                var by2 = by1 + 35;

                if (point_in_rectangle(mx, my, bx1, by1, bx2, by2))
                {
                    if (global.tanggal <= 25 && global.endgame == false)
                    {
                        // Sudah selesai input donasi -> tidak boleh diubah lagi
                        if (donasi[p] != -1)
                            break;

                        // Sedang input pemain lain
                        if (input_active)
                        {
                            if (p != input_player)
                                break;
                        }
                        else
                        {
                            // Mulai input pemain ini
                            input_player = p;
                            input_text = "";
                            keyboard_string = "";
                            input_active = true;
                        }
                    }

                    // Selama belum Enter masih boleh ganti juara
                    juara[p] = j;
                    break;
                }
            }
        }
    }

    //=========================================
    // INPUT DONASI
    //=========================================
    if (input_active)
    {
        input_text = keyboard_string;

        var clean = "";

        for (var i = 1; i <= string_length(input_text); i++)
        {
            var c = string_char_at(input_text, i);

            if (c >= "0" && c <= "9")
                clean += c;
        }

        input_text = clean;

        if (keyboard_check_pressed(vk_enter))
        {
            if (input_text != "")
            {
                donasi[input_player] = real(input_text);

                keyboard_string = "";
                input_text = "";

                input_active = false;
                input_player = -1;

                //---------------------------------
                // Cek semua donasi
                //---------------------------------
                var semua_donasi = true;

                for (var i = 0; i < array_length(donasi); i++)
                {
                    if (donasi[i] == -1)
                    {
                        semua_donasi = false;
                        break;
                    }
                }

                //---------------------------------
                // Cek Juara 1,2,3
                //---------------------------------
                var j1 = false;
                var j2 = false;
                var j3 = false;

                for (var i = 0; i < array_length(juara); i++)
                {
                    if (juara[i] == 1) j1 = true;
                    if (juara[i] == 2) j2 = true;
                    if (juara[i] == 3) j3 = true;
                }

                //---------------------------------
                // Semua selesai
                //---------------------------------
                var _has_bot = scr_donasi_has_bot();
                if (semua_donasi && (_has_bot || (j1 && j2 && j3)))
                {
                    var _juara_final = _has_bot ? scr_donasi_auto_rank(donasi) : juara;

                    scr_donasi(_juara_final, pemain_list, donasi);

                    global.tampilan = 0;

                    if (_has_bot){
                        // tampilkan ringkasan input donasi bot, tunggu klik untuk lanjut
                        scr_bot_show_donasi_summary(_juara_final, donasi);
                    } else {
                        global.activity_points = 0;
                        room_restart();
                    }
                }
            }
        }
    }

    //=========================================
    // MODE PENSIUN (manual, kalau tidak ada bot)
    //=========================================
    if ((global.tanggal > 25 || global.endgame == true) && !scr_donasi_has_bot())
    {
        var j1 = false;
        var j2 = false;
        var j3 = false;

        for (var i = 0; i < array_length(juara); i++)
        {
            if (juara[i] == 1) j1 = true;
            if (juara[i] == 2) j2 = true;
            if (juara[i] == 3) j3 = true;
        }

        if (j1 && j2 && j3)
        {
            global.pensiun_done = true;
            global.rekap = true;
            scr_pensiun(juara, pemain_list);
            global.activity_points = 0;
            room_restart();
        }
    }

}