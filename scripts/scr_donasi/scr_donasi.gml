function scr_donasi(juara, pemain_list, donasi)
{
    scr_save_player();

    var _before = array_create(array_length(pemain_list));
    var _success = array_create(array_length(pemain_list), false);

    for (var i = 0; i < array_length(pemain_list); i++)
    {
        _before[i] = scr_capture_player_state(i);
    }

    var _public_before = scr_capture_public_state();

    for (var i = 0; i < array_length(pemain_list); i++)
    {
        var player = global.player_data[i];
		
		 if (donasi[i] > 0 && player.uang >= donasi[i])
		 {
			player.uang -= donasi[i];
            var index = juara[i] - 1;
			 // rank di luar juara 1-3 (mis. peringkat 4) tidak dapat poin, lewati
	        if (index < 0 || index >= array_length(global.peduli_donasi)) {
	            continue;
	        }
            var nama_donasi = global.peduli_donasi[index].name;

            var record = player.record;

            if (ds_map_exists(record, nama_donasi)){
                record[? nama_donasi] += 1
				record[? "total donasi"] += donasi[i]
				_success[i] = true;
			}
		 }
    }

    var _public_after = scr_capture_public_state();

    for (var i = 0; i < array_length(pemain_list); i++)
    {
        scr_log_event(
            i,
            "donasi",
            {juara: juara[i], jumlah: donasi[i]},
            _success[i],
            _before[i],
            scr_capture_player_state(i),
            _public_before,
            _public_after,
            global.turn_index,
            global.tampilan
        );
    }

    scr_load_player();
}