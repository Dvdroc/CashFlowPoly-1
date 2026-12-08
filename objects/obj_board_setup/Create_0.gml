// ====== Setup Papan: 3 tipe x 5 slot ======
// resep = Jual Masakan / Resep, kebutuhan = Aneka Kebutuhan, bahan = Bahan Masakan

// Board setup hanya muncul kalau ada bot. Kalau semua pemain manusia, lewati.
var _has_bot = false;
if (variable_global_exists("player_is_bot") && is_array(global.player_is_bot)){
    for (var _b = 0; _b < array_length(global.player_is_bot); _b++){
        if (global.player_is_bot[_b]){ _has_bot = true; break; }
    }
}
if (!_has_bot){
    global.board_setup_done = true; // tandai selesai agar tidak dicoba lagi tiap restart
    instance_destroy();
    exit;
}

if (!variable_global_exists("board_setup_done")) global.board_setup_done = false;
if (!variable_global_exists("board_refill_mode")) global.board_refill_mode = false;

board_refill = (global.board_refill_mode == true);
board_active = board_refill || !global.board_setup_done;
if (!board_active) {
    instance_destroy();
    exit;
}

global.board_ui_active = true; // bot tidak boleh beraksi selama board tampil

depth = -9998; // tampil paling depan
ready = false;

// index kartu yang dipilih per tipe (5 slot)
sel_resep     = [0, 0, 0, 0, 0];
sel_kebutuhan = [0, 0, 0, 0, 0];
sel_bahan     = [0, 0, 0, 0, 0];

// hanya slot kosong yang boleh diubah saat refill
edit_resep     = [true, true, true, true, true];
edit_kebutuhan = [true, true, true, true, true];
edit_bahan     = [true, true, true, true, true];

// rect tombol, diisi saat ready
slot_rect = [];      // 3 x 5
arrow_left_rect = [];  // 3 x 5
arrow_right_rect = []; // 3 x 5
search_rect = [];    // 3 (kolom)
btn_selesai = { x1 : 0, y1 : 0, x2 : 0, y2 : 0 };

// picker / search
pending_idx = [-1, -1, -1]; // kartu terpilih per tipe (belum ditempel ke slot)
search_open = -1;           // tipe yang dropdown-nya terbuka
search_scroll = [0, 0, 0];  // offset item list per tipe
search_item_h = 28;
search_visible = 7;
hover_search = -1;
hover_item = -1;            // index item dropdown yang di-hover (dalam list tampil)

hover_arrow = -1; // index datar: idx*2 = kiri, idx*2+1 = kanan
hover_selesai = false;
