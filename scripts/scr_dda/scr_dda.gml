// ====== Dynamic Difficulty Adjustment (ringan) ======
// Level 1 = Mudah (bot lemah), 2 = Sedang, 3 = Sulit (bot kuat)

function scr_dda_player_points(_p){
    var d = global.player_data[_p];
    var rec = d.record;
    var inv = d.inventory;
    var total = 0;

    // Kebutuhan + hitung tipe untuk bonus set
    var cP = 0, cS = 0, cT = 0;
    for (var i = 0; i < array_length(global.kebutuhan); i++){
        var it = global.kebutuhan[i];
        if (ds_map_exists(rec, it.name) && rec[? it.name] > 0){
            var n = rec[? it.name];
            total += n * it.kebahagiaan;
            if (it.type == "P") cP += n;
            else if (it.type == "S") cS += n;
            else if (it.type == "T") cT += n;
        }
    }

    // Bonus set
    total += 2 * (floor(cP/3) + floor(cS/3) + floor(cT/3));
    total += 4 * min(cP, cS, cT);

    // Investasi emas
    var g = ds_map_exists(inv, "Emas") ? inv[? "Emas"] : 0;
    if (g >= 4) total += 12;
    else if (g == 3) total += 8;
    else if (g == 2) total += 5;
    else if (g == 1) total += 3;

    // Donasi
    for (var i = 0; i < array_length(global.peduli_donasi); i++){
        var nm = global.peduli_donasi[i].name;
        if (ds_map_exists(rec, nm) && rec[? nm] > 0) total += rec[? nm] * global.peduli_donasi[i].kebahagiaan;
    }

    // Dana pensiun
    for (var i = 0; i < array_length(global.dana_pensiun); i++){
        var nm = global.dana_pensiun[i].name;
        if (ds_map_exists(rec, nm) && rec[? nm] > 0) total += rec[? nm] * global.dana_pensiun[i].kebahagiaan;
    }

    // Tujuan finansial (mahir): hanya jika pinjaman lunas
    var pinj = ds_map_exists(inv, "Pinjaman") ? inv[? "Pinjaman"] : 0;
    if (global.mode != "mahir" || pinj <= 0){
        for (var i = 0; i < array_length(global.Finansial); i++){
            var nm = global.Finansial[i].name;
            if (ds_map_exists(rec, nm) && rec[? nm] > 0) total += rec[? nm] * global.Finansial[i].kebahagiaan;
        }
    }

    // Misi koleksi (penalti -10 jika gagal & misi sudah dipilih)
    if (d.misi_T >= 0){
        var targetT = global.kebutuhan[d.misi_T + 4].name;
        var okT = (ds_map_exists(rec, targetT) && rec[? targetT] > 0);
        var okPS = (cP > 0 && cS > 0);
        if (!(okT && okPS)) total -= 10;
    }

    // Minus pinjaman belum lunas
    total -= pinj * 15;

    return total;
}

function scr_dda_compute_score(){
    if (!variable_global_exists("player_is_bot") || !is_array(global.player_is_bot)) return 0;

    var sum_h = 0, n_h = 0, sum_b = 0, n_b = 0;
    for (var i = 0; i < array_length(global.player_is_bot); i++){
        var pts = scr_dda_player_points(i);
        if (global.player_is_bot[i]){ sum_b += pts; n_b++; }
        else { sum_h += pts; n_h++; }
    }
    if (n_h <= 0 || n_b <= 0) return 0; // DDA hanya saat campuran
    return (sum_h / n_h) - (sum_b / n_b);
}

function scr_dda_log_event(_text){
    if (!variable_global_exists("dda_log")) global.dda_log = [];
    array_push(global.dda_log, {
        turn: global.turn_index,
        tanggal: global.tanggal,
        level: global.dda_level,
        score: global.dda_score,
        msg: _text
    });

    show_debug_message("DDA: " + _text);

    var _f = file_text_open_append(working_directory + "dda_log.txt");
    if (_f != -1){
        file_text_write_string(_f, "tanggal " + string(global.tanggal) + " | turn " + string(global.turn_index)
            + " | level " + string(global.dda_level) + " | score " + string(global.dda_score) + " | " + _text);
        file_text_writeln(_f);
        file_text_close(_f);
    }
}

function scr_dda_update(){
    if (!variable_global_exists("dda_level")) global.dda_level = 2;
    if (!variable_global_exists("dda_score")) global.dda_score = 0;
    if (!variable_global_exists("dda_last_change_turn")) global.dda_last_change_turn = -999;
    if (!variable_global_exists("dda_turn_checked")) global.dda_turn_checked = -1;

    // sekali per turn
    if (global.dda_turn_checked == global.turn_index) return;
    global.dda_turn_checked = global.turn_index;

    global.dda_score = scr_dda_compute_score();

    var lvl = global.dda_level;
    var new_lvl = lvl;
    var s = global.dda_score;

    // Histeresis
    if (lvl == 2){
        if (s >= 25) new_lvl = 3;
        else if (s <= -25) new_lvl = 1;
    } else if (lvl == 3){
        if (s < 15) new_lvl = 2;
    } else if (lvl == 1){
        if (s > -15) new_lvl = 2;
    }

    if (new_lvl != lvl){
        // minimal 2 turn antar perubahan
        if (abs(global.turn_index - global.dda_last_change_turn) >= 2){
            global.dda_level = new_lvl;
            global.dda_last_change_turn = global.turn_index;
            scr_dda_log_event("Level berubah " + string(lvl) + " -> " + string(new_lvl));
        }
    }
}

// Parameter DDA per level
function scr_dda_get(_key){
    var lvl = variable_global_exists("dda_level") ? global.dda_level : 2;

    if (_key == "donation_reserve") return (lvl == 1) ? 0.45 : ((lvl == 3) ? 0.20 : 0.30);
    if (_key == "donation_pct")     return (lvl == 1) ? 0.50 : ((lvl == 3) ? 0.90 : 0.75);
    if (_key == "invest_margin")    return (lvl == 1) ? 4 : ((lvl == 3) ? 0 : 2);
    if (_key == "invest_max_buy")   return (lvl == 1) ? 1 : ((lvl == 3) ? 3 : 2);
    if (_key == "insurance_threshold") return (lvl == 1) ? 6 : ((lvl == 3) ? 2 : 4);
    if (_key == "mistake_chance")   return (lvl == 1) ? 0.20 : ((lvl == 3) ? 0.0 : 0.05);

    return 0;
}

// ====== Adaptasi antar-permainan (post-game) ======
function scr_dda_state_save(){
    if (!variable_global_exists("dda_carry")) global.dda_carry = 0;
    if (!variable_global_exists("dda_history")) global.dda_history = [];

    var _st = {
        carry: global.dda_carry,
        history: global.dda_history
    };

    var _f = file_text_open_write(working_directory + "dda_state.json");
    if (_f != -1){
        file_text_write_string(_f, json_stringify(_st, true));
        file_text_close(_f);
    }
}

function scr_dda_state_load(){
    global.dda_carry = 0;
    global.dda_history = [];

    var _p = working_directory + "dda_state.json";
    if (!file_exists(_p)) return;

    var _f = file_text_open_read(_p);
    var _s = "";
    while (!file_text_eof(_f)) _s += file_text_readln(_f);
    file_text_close(_f);

    try {
        var _st = json_parse(_s);
        if (variable_struct_exists(_st, "carry")) {
            global.dda_carry = clamp(_st.carry, -1, 1);
        }
        if (variable_struct_exists(_st, "history") && is_array(_st.history)) {
            global.dda_history = _st.history;
        }
    } catch (_e) {
        global.dda_carry = 0;
        global.dda_history = [];
    }
}

function scr_dda_apply_start_level(){
    if (!variable_global_exists("dda_carry")) global.dda_carry = 0;

    global.dda_level = clamp(2 + global.dda_carry, 1, 3);
    global.dda_score = 0;
    global.dda_last_change_turn = -999;
    global.dda_turn_checked = -1;
}

function scr_dda_postgame_update(){
    if (!variable_global_exists("player_is_bot") || !is_array(global.player_is_bot)) return;
    if (!variable_global_exists("dda_history")) global.dda_history = [];

    var _margin = scr_dda_compute_score(); // 0 kalau tidak campuran

    array_push(global.dda_history, _margin);
    while (array_length(global.dda_history) > 3){
        array_delete(global.dda_history, 0, 1);
    }

    var _sum = 0;
    for (var i = 0; i < array_length(global.dda_history); i++) _sum += global.dda_history[i];
    var _avg = (_sum / array_length(global.dda_history));

    var _carry = 0;
    if (_avg >= 20) _carry = 1;
    else if (_avg <= -20) _carry = -1;

    global.dda_carry = _carry;

    scr_dda_state_save();
    scr_dda_log_event("Post-game margin=" + string(_margin) + " avg=" + string(_avg) + " carry=" + string(_carry));
}