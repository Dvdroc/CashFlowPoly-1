// ====== Settlement pembayaran kartu risiko (untuk semua pemain) ======

function scr_risk_money(_p){
    return (_p == global.current_player) ? global.Uang : global.player_data[_p].uang;
}

function scr_risk_add_money(_p, _v){
    if (_p == global.current_player) global.Uang += _v;
    else global.player_data[_p].uang += _v;
}

function scr_risk_inv(_p){
    return (_p == global.current_player) ? global.inventory : global.player_data[_p].inventory;
}

function scr_risk_rec(_p){
    return (_p == global.current_player) ? global.record : global.player_data[_p].record;
}

// Bot/pemain cari uang: jual emas -> jual kebutuhan -> pinjaman
function scr_risk_raise_funds(_p, _need){
    var _inv = scr_risk_inv(_p);
    var _rec = scr_risk_rec(_p);

    // 1) Jual emas
    var _n_emas = 0;
    var _tot_emas = 0;
    while (scr_risk_money(_p) < _need && ds_map_exists(_inv, "Emas") && _inv[? "Emas"] > 0){
        _inv[? "Emas"] -= 1;
        scr_risk_add_money(_p, global.harga_emas);
        _n_emas += 1;
        _tot_emas += global.harga_emas;
    }
    if (_n_emas > 0){
        scr_bot_log("Kekurangan uang: jual emas x" + string(_n_emas) + " (+" + string(_tot_emas) + ")");
    }

    // 2) Jual aneka kebutuhan (setengah harga)
    if (scr_risk_money(_p) < _need){
        for (var i = 0; i < array_length(global.kebutuhan); i++){
            var _nm = global.kebutuhan[i].name;
            var _cnt = 0;
            var _tot = 0;
            while (scr_risk_money(_p) < _need && ds_map_exists(_rec, _nm) && _rec[? _nm] > 0){
                _rec[? _nm] -= 1;
                var _hj = floor(global.kebutuhan[i].harga / 2);
                scr_risk_add_money(_p, _hj);
                _cnt += 1;
                _tot += _hj;
            }
            if (_cnt > 0){
                scr_bot_log("Kekurangan uang: jual kebutuhan " + _nm + " x" + string(_cnt) + " (+" + string(_tot) + ")");
            }
            if (scr_risk_money(_p) >= _need) break;
        }
    }

    // 3) Pinjaman darurat (+10)
    if (scr_risk_money(_p) < _need && ds_map_exists(_inv, "Pinjaman")){
        _inv[? "Pinjaman"] += 1;
        scr_risk_add_money(_p, 10);
        scr_bot_log("Kekurangan uang: pinjaman darurat (+10)");
    }
}

// Bayar daftar {player, amount}. Bot otomatis cari uang; manusia yang kurang masuk debt.
// return true kalau ada debt (perlu settlement UI).
function scr_risk_pay_players(_payers){
    var _debt = [];

    for (var i = 0; i < array_length(_payers); i++){
        var _p   = _payers[i].player;
        var _amt = _payers[i].amount;
        if (_amt <= 0) continue;

        if (global.player_is_bot[_p]){
            if (scr_risk_money(_p) < _amt){
                scr_bot_log("Uang tidak cukup -> opsi Player Kekurangan Uang");
                scr_risk_raise_funds(_p, _amt);
            }
            var _pay = min(scr_risk_money(_p), _amt);
            scr_risk_add_money(_p, -_pay);
        } else {
            if (scr_risk_money(_p) >= _amt){
                scr_risk_add_money(_p, -_amt);
            } else {
                array_push(_debt, { player: _p, amount: _amt });
            }
        }
    }

    if (array_length(_debt) > 0){
        global.risk_settle_debt = _debt;
        global.risk_settle_active = true;
        return true;
    }
    return false;
}

function scr_risk_settle_ready(){
    if (!variable_global_exists("risk_settle_debt")) return false;
    for (var i = 0; i < array_length(global.risk_settle_debt); i++){
        var d = global.risk_settle_debt[i];
        if (scr_risk_money(d.player) < d.amount) return false;
    }
    return true;
}

function scr_risk_settle_finish(){
    for (var i = 0; i < array_length(global.risk_settle_debt); i++){
        var d = global.risk_settle_debt[i];
        scr_risk_add_money(d.player, -d.amount);
    }

    global.risk_settle_debt = [];
    global.risk_settle_active = false;
    global.uiblocking = false;

    if (global.risk_settle_owner_is_bot){
        scr_bot_after_risk();
    } else {
        global.tampilan = 0;
        if (global.activity_points <= 0){
            if (global.current_player < 3) global.activity_points = 2;
            scr_next_player();
        } else {
            scr_save_player();
        }
        room_restart();
    }
}

// Aksi cepat settlement untuk 1 pemain
function scr_risk_settle_sell_gold(_p){
    var _inv = scr_risk_inv(_p);
    if (ds_map_exists(_inv, "Emas") && _inv[? "Emas"] > 0){
        _inv[? "Emas"] -= 1;
        scr_risk_add_money(_p, global.harga_emas);
        return true;
    }
    return false;
}

function scr_risk_settle_sell_kebutuhan(_p){
    var _rec = scr_risk_rec(_p);
    // jual yang paling murah dulu
    var _best = -1;
    var _best_harga = 999999;
    for (var i = 0; i < array_length(global.kebutuhan); i++){
        var _nm = global.kebutuhan[i].name;
        if (ds_map_exists(_rec, _nm) && _rec[? _nm] > 0){
            if (global.kebutuhan[i].harga < _best_harga){
                _best_harga = global.kebutuhan[i].harga;
                _best = i;
            }
        }
    }
    if (_best >= 0){
        var _nm2 = global.kebutuhan[_best].name;
        _rec[? _nm2] -= 1;
        scr_risk_add_money(_p, floor(global.kebutuhan[_best].harga / 2));
        return true;
    }
    return false;
}

function scr_risk_settle_pinjam(_p){
    var _inv = scr_risk_inv(_p);
    if (ds_map_exists(_inv, "Pinjaman")){
        _inv[? "Pinjaman"] += 1;
        scr_risk_add_money(_p, 10);
        return true;
    }
    return false;
}
