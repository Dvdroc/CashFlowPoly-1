function scr_next_player(){
	// simpan player sekarang
	scr_save_player();

	global.turn_index += 1;
	global.current_player++;

		if (global.current_player > 3)
		{
		    global.current_player = 0;
		}

	// load player berikutnya
	scr_load_player();

}