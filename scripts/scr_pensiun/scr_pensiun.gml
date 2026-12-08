function scr_pensiun(juara, pemain_list)
{
    var jumlah_pemain = array_length(pemain_list);
    var _before = array_create(jumlah_pemain);
    var _success = array_create(jumlah_pemain, false);

    for (var i = 0; i < jumlah_pemain; i++)
    {
        _before[i] = scr_capture_player_state(i);
    }

    var _public_before = scr_capture_public_state();

    for (var i = 0; i < jumlah_pemain; i++)
    {
        if (juara[i] > 0)
        {
            var index = juara[i] - 1;

            // rank di luar juara 1-3 (mis. peringkat 4) tidak dapat poin, lewati
            if (index < 0 || index >= array_length(global.dana_pensiun))
            {
                continue;
            }

            var nama_donasi = global.dana_pensiun[index].name;

            var record = global.player_data[i].record;

            if (ds_map_exists(record, nama_donasi))
            {
                record[? nama_donasi] += 1;
                _success[i] = true;
            }
        }
    }

    var _public_after = scr_capture_public_state();

    for (var i = 0; i < jumlah_pemain; i++)
    {
        scr_log_event(
            i,
            "pensiun",
            {juara: juara[i]},
            _success[i],
            _before[i],
            scr_capture_player_state(i),
            _public_before,
            _public_after,
            global.turn_index,
            global.tampilan
        );
    }

    global.rekap = true;
    scr_load_player();
}